import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(MakhzaniApp(prefs: prefs));
}

const green = Color(0xFF3454D1);
const deep = Color(0xFF182653);
const paper = Color(0xFFF3F5FA);
const mint = Color(0xFFE7EDFF);
const ink = Color(0xFF182342);

class Product {
  Product(this.id, this.name, this.cost, this.price, this.qty);
  final String id;
  String name;
  double cost, price;
  int qty;
  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'cost': cost, 'price': price, 'qty': qty};
  factory Product.fromJson(Map<String, dynamic> j) => Product(j['id'] as String, j['name'] as String, (j['cost'] as num).toDouble(), (j['price'] as num).toDouble(), j['qty'] as int);
}
class Sale {
  Sale(this.name, this.qty, this.cost, this.price, this.date);
  final String name;
  final int qty;
  final double cost, price;
  final DateTime date;
  double get revenue => qty * price;
  double get profit => qty * (price - cost);
  Map<String, dynamic> toJson() => {'name': name,'qty': qty,'cost': cost,'price': price,'date': date.toIso8601String()};
  factory Sale.fromJson(Map<String, dynamic> j) => Sale(j['name'] as String,j['qty'] as int,(j['cost'] as num).toDouble(),(j['price'] as num).toDouble(),DateTime.parse(j['date'] as String));
}
String money(num n) => '${n.toStringAsFixed(n % 1 == 0 ? 0 : 2)} ج.م';
bool sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;
double revenue(Iterable<Sale> list) => list.fold(0.0, (a, s) => a+s.revenue);
double profit(Iterable<Sale> list) => list.fold(0.0, (a, s) => a+s.profit);

class MakhzaniApp extends StatelessWidget {
  const MakhzaniApp({super.key, required this.prefs});
  final SharedPreferences prefs;
  @override Widget build(BuildContext context) => MaterialApp(
    title: 'مخزني', debugShowCheckedModeBanner: false,
    theme: ThemeData(useMaterial3: true, colorScheme: ColorScheme.fromSeed(seedColor: green), scaffoldBackgroundColor: paper, appBarTheme: const AppBarTheme(backgroundColor: Colors.white, foregroundColor: ink, surfaceTintColor: Colors.transparent), inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()), filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(backgroundColor: green, foregroundColor: Colors.white, padding: const EdgeInsets.all(14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))))),
    builder: (context, child) => Directionality(textDirection: TextDirection.rtl, child: child!),
    home: StoreScreen(prefs: prefs),
  );
}

class StoreScreen extends StatefulWidget {
  const StoreScreen({super.key, required this.prefs});
  final SharedPreferences prefs;
  @override State<StoreScreen> createState() => _StoreScreenState();
}
class _StoreScreenState extends State<StoreScreen> {
  static const key = 'makhzani-data-v1';
  List<Product> products = [];
  List<Sale> sales = [];
  int page = 0;
  String query = '';

  @override void initState() {
    super.initState();
    try {
      final saved = widget.prefs.getString(key);
      if (saved == null) { seed(); return; }
      final data = jsonDecode(saved) as Map<String, dynamic>;
      products = (data['products'] as List).map((e) => Product.fromJson(Map<String,dynamic>.from(e as Map))).toList();
      sales = (data['sales'] as List).map((e) => Sale.fromJson(Map<String,dynamic>.from(e as Map))).toList();
    } catch (_) { seed(); }
  }
  void seed() {
    products = [Product('1','ماوس لاسلكي',95,150,18),Product('2','كابل Type-C',45,80,3),Product('3','لوحة مفاتيح',200,300,9),Product('4','سماعة رأس',150,240,2)];
    final now = DateTime.now();
    sales = [Sale('ماوس لاسلكي',2,95,150,now),Sale('لوحة مفاتيح',1,200,300,now),Sale('كابل Type-C',3,45,80,now)];
  }
  Future<void> save() async {
    try {
      await widget.prefs.setString(key, jsonEncode({'products': products.map((p)=>p.toJson()).toList(),'sales': sales.map((s)=>s.toJson()).toList()}));
    } catch (_) { if(mounted) notify('لم يتم الحفظ على الجهاز'); }
  }
  void notify(String message) { ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message), behavior: SnackBarBehavior.floating)); }
  Widget header(String title, String subtitle, [Widget? action]) => Padding(padding: const EdgeInsets.only(bottom: 16), child: Row(children: [
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontSize: 27,fontWeight: FontWeight.w900,color: ink)), Text(subtitle, style: const TextStyle(color: Color(0xFF63718B)))])), if(action!=null) action,
  ]));
  Widget panel(Widget child) => Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: Colors.white,borderRadius: BorderRadius.circular(14),border: Border.all(color: const Color(0xFFE0E5F0))),child: child);
  Widget totals(String title, Iterable<Sale> list) => Container(
    padding: const EdgeInsets.all(18),decoration: BoxDecoration(gradient: const LinearGradient(colors:[Color(0xFF263C9B),Color(0xFF5270E9)],begin:Alignment.topRight,end:Alignment.bottomLeft),borderRadius: BorderRadius.circular(19),boxShadow:const [BoxShadow(color:Color(0x263454D1),blurRadius:16,offset:Offset(0,6))]),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start,children: [
      Text(title, style: const TextStyle(color: Color(0xFFE2E9FF))),
      const SizedBox(height:8), Text(money(revenue(list)), style: const TextStyle(color: Colors.white,fontSize:36,fontWeight:FontWeight.w900)),
      const SizedBox(height:12),const Divider(color:Color(0xFF7186D6)),const SizedBox(height:8),
      Row(children:[Expanded(child: totalItem('عمليات البيع','${list.length}')), Expanded(child: totalItem('الربح الإجمالي',money(profit(list))))])
    ]),
  );
  Widget totalItem(String label,String value) => Column(crossAxisAlignment: CrossAxisAlignment.start,children:[Text(label,style:const TextStyle(color:Color(0xFFE2E9FF),fontSize:12)),Text(value,style:const TextStyle(color:Colors.white,fontSize:19,fontWeight:FontWeight.bold))]);
  Widget stat(String label,String value,{bool warn=false,IconData icon=Icons.inventory_2_outlined}) => Expanded(child:panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Container(width:34,height:34,decoration:BoxDecoration(color:warn?const Color(0xFFFFF0E7):mint,borderRadius:BorderRadius.circular(10)),child:Icon(warn?Icons.warning_amber:icon,size:20,color:warn?const Color(0xFFC75D1F):green)),const SizedBox(height:9),Text(label,style:const TextStyle(fontSize:12,color:Color(0xFF63718B))),const SizedBox(height:5),Text(value,style:TextStyle(fontSize:25,fontWeight:FontWeight.w900,color:warn?const Color(0xFFC75D1F):ink))])));
  Widget section(String text) => Padding(padding:const EdgeInsets.symmetric(vertical:14),child:Text(text,style:const TextStyle(fontSize:17,fontWeight:FontWeight.w800)));
  Widget saleRow(Sale s) => Padding(padding:const EdgeInsets.only(bottom:8),child:panel(Row(children:[
    const CircleAvatar(backgroundColor:mint,foregroundColor:green,child:Icon(Icons.receipt_long_outlined)),const SizedBox(width:10),
    Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(s.name,style:const TextStyle(fontWeight:FontWeight.w700)),Text('${s.qty} قطعة · ${s.date.day}/${s.date.month}',style:const TextStyle(fontSize:12,color:Color(0xFF63718B)))])),Text(money(s.revenue),style:const TextStyle(fontWeight:FontWeight.bold))
  ])));
  Widget productRow(Product p) => Padding(padding: const EdgeInsets.only(bottom:8),child:panel(Row(children:[
    const CircleAvatar(backgroundColor:mint,foregroundColor:green,child:Icon(Icons.inventory_2_outlined)),const SizedBox(width:10),
    Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(p.name,style:const TextStyle(fontWeight:FontWeight.w700)),Text('${money(p.price)} · ${p.qty} قطعة',style:TextStyle(fontSize:12,color:p.qty<=3?const Color(0xFFC75D1F):const Color(0xFF63718B)))])),
    TextButton(onPressed:()=>editProduct(p),child:const Text('تعديل'))
  ])));
  Widget empty(String text) => panel(Center(child:Text(text)));
  Widget home() {
    final today = sales.where((s)=>sameDay(s.date,DateTime.now())).toList();
    return ListView(padding:const EdgeInsets.all(16),children:[
      header('لوحة التحكم','نظرة سريعة على نشاط محلك', const Chip(avatar:Icon(Icons.calendar_today_outlined,size:16),label:Text('اليوم'))),
      totals('إجمالي المبيعات اليوم',today),const SizedBox(height:12),
      Row(children:[stat('المنتجات','${products.length}'),const SizedBox(width:10),stat('مخزون منخفض','${products.where((p)=>p.qty<=3).length}',warn:true)]),
      const SizedBox(height:14),
      Row(children:[Expanded(child:FilledButton.icon(onPressed:newSale,icon:const Icon(Icons.add_shopping_cart),label:const Text('بيع جديد'))),const SizedBox(width:10),Expanded(child:OutlinedButton.icon(onPressed:()=>editProduct(),icon:const Icon(Icons.add_box_outlined),label:const Text('منتج جديد')))]),
      section('المبيعات الأخيرة'),if(sales.isEmpty)empty('لا توجد مبيعات'),...sales.take(3).map(saleRow)
    ]);
  }
  Widget inventory() {
    final filtered=products.where((p)=>p.name.toLowerCase().contains(query.toLowerCase()));
    return ListView(padding:const EdgeInsets.all(16),children:[
      header('المخزون','تابع منتجاتك والكميات المتاحة',FilledButton(onPressed:()=>editProduct(),child:const Text('إضافة +'))),
      TextField(onChanged:(value)=>setState(()=>query=value),decoration:const InputDecoration(hintText:'ابحث عن منتج',prefixIcon:Icon(Icons.search),filled:true,fillColor:Colors.white)),
      const SizedBox(height:12),if(filtered.isEmpty)empty('لا توجد منتجات مطابقة'),...filtered.map(productRow)
    ]);
  }
  Widget salesPage()=>ListView(padding:const EdgeInsets.all(16),children:[
    header('المبيعات','سجل كل عملية بيع في محلك',FilledButton(onPressed:newSale,child:const Text('بيع +'))),
    if(sales.isEmpty)empty('لا توجد مبيعات'),...sales.map(saleRow)
  ]);
  Widget reports()=>ListView(padding:const EdgeInsets.all(16),children:[
    header('التقارير','أداء محلك بالأرقام'),totals('إجمالي المبيعات المسجلة',sales),const SizedBox(height:12),
    Row(children:[stat('قيمة المخزون بالتكلفة',money(products.fold(0.0,(a,p)=>a+p.cost*p.qty))),const SizedBox(width:10),stat('إجمالي القطع','${products.fold(0,(a,p)=>a+p.qty)}')]),
    section('المبيعات اليومية'),...List.generate(7,(i){final day=DateTime.now().subtract(Duration(days:i));final value=revenue(sales.where((s)=>sameDay(s.date,day)));return Padding(padding:const EdgeInsets.only(bottom:7),child:panel(Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[Text('${day.day}/${day.month}'),Text(money(value),style:const TextStyle(fontWeight:FontWeight.bold))])));}),
    section('بيانات تجريبية'),panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('يحفظ التطبيق البيانات محليًا على الجهاز فقط.'),TextButton(onPressed:reset,child:const Text('إعادة البيانات التجريبية'))])),
  ]);
  Future<void> editProduct([Product? p]) async {
    final result = await showModalBottomSheet<Product>(context:context,isScrollControlled:true,useSafeArea:true,builder:(context)=>ProductEditor(product:p));
    if(result==null||!mounted)return;
    setState((){if(p==null)products.insert(0,result);else{final i=products.indexWhere((x)=>x.id==p.id);if(i>=0)products[i]=result;}page=1;});
    await save();if(mounted)notify('تم حفظ المنتج');
  }
  Future<void> newSale() async {
    final available=products.where((p)=>p.qty>0).toList();if(available.isEmpty){notify('أضف منتجًا متاحًا أولًا');return;}
    final result=await showModalBottomSheet<SaleDraft>(context:context,isScrollControlled:true,useSafeArea:true,builder:(context)=>SaleEditor(products:available));
    if(result==null||!mounted)return;
    final matches=products.where((p)=>p.id==result.id);
    if(matches.isEmpty||result.qty>matches.first.qty){notify('الكمية المطلوبة غير متاحة');return;}
    final p=matches.first;
    setState((){p.qty-=result.qty;sales.insert(0,Sale(p.name,result.qty,p.cost,p.price,DateTime.now()));page=2;});
    await save();if(mounted)notify('تم تسجيل البيع وخصم الكمية');
  }
  Future<void> reset() async {
    final ok=await showDialog<bool>(context:context,builder:(context)=>AlertDialog(title:const Text('إعادة البيانات؟'),content:const Text('سيتم مسح التعديلات المحلية واستعادة البيانات التجريبية.'),actions:[TextButton(onPressed:()=>Navigator.pop(context,false),child:const Text('إلغاء')),FilledButton(onPressed:()=>Navigator.pop(context,true),child:const Text('تأكيد'))]));
    if(ok!=true||!mounted)return;setState(seed);await save();if(mounted)notify('تمت استعادة البيانات');
  }
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Row(children:[CircleAvatar(backgroundColor:green,foregroundColor:Colors.white,child:Icon(Icons.inventory_2_outlined,color:Colors.white)),SizedBox(width:10),Text('مخزني',style:TextStyle(fontWeight:FontWeight.w900))]),actions:const [Padding(padding:EdgeInsets.symmetric(horizontal:12),child:Chip(label:Text('تجريبي'),backgroundColor:mint))]),
    body:[home,inventory,salesPage,reports][page](),
    bottomNavigationBar:NavigationBar(backgroundColor:Colors.white,indicatorColor:mint,selectedIndex:page,onDestinationSelected:(value)=>setState(()=>page=value),destinations:const [
      NavigationDestination(icon:Icon(Icons.dashboard_outlined),selectedIcon:Icon(Icons.dashboard),label:'الرئيسية'),
      NavigationDestination(icon:Icon(Icons.inventory_2_outlined),label:'المخزون'),
      NavigationDestination(icon:Icon(Icons.receipt_long_outlined),label:'المبيعات'),
      NavigationDestination(icon:Icon(Icons.bar_chart_outlined),label:'التقارير'),
    ]),
  );
}
class ProductEditor extends StatefulWidget {
 const ProductEditor({super.key,this.product});final Product? product;
 @override State<ProductEditor> createState()=>_ProductEditorState();
}
class _ProductEditorState extends State<ProductEditor>{
 final form=GlobalKey<FormState>();late TextEditingController name,cost,price,qty;
 @override void initState(){super.initState();final p=widget.product;name=TextEditingController(text:p?.name??'');cost=TextEditingController(text:p?.cost.toString()??'');price=TextEditingController(text:p?.price.toString()??'');qty=TextEditingController(text:p?.qty.toString()??'');}
 @override void dispose(){for(final c in [name,cost,price,qty]){c.dispose();}super.dispose();}
 String? number(String? x,{bool positive=false,bool integer=false}){final n=double.tryParse(x??'');if(n==null||!n.isFinite||n<0||(positive&&n==0)||(integer&&n.truncateToDouble()!=n))return 'أدخل قيمة صحيحة';return null;}
 Widget field(String text,TextEditingController controller,String? Function(String?) validator,{bool numeric=false,bool integer=false})=>Padding(padding:const EdgeInsets.only(bottom:12),child:TextFormField(controller:controller,keyboardType:numeric?TextInputType.numberWithOptions(decimal:!integer):TextInputType.text,decoration:InputDecoration(labelText:text),validator:validator));
 @override Widget build(BuildContext context)=>Padding(padding:EdgeInsets.only(left:20,right:20,top:20,bottom:MediaQuery.of(context).viewInsets.bottom+20),child:SingleChildScrollView(child:Form(key:form,child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.stretch,children:[
   Text(widget.product==null?'إضافة منتج':'تعديل المنتج',style:const TextStyle(fontSize:23,fontWeight:FontWeight.w800)),const SizedBox(height:16),
   field('اسم المنتج',name,(x)=>x==null||x.trim().isEmpty?'أدخل الاسم':null),
   field('سعر الشراء',cost,(x)=>number(x),numeric:true),
   field('سعر البيع',price,(x)=>number(x,positive:true),numeric:true),
   field('الكمية',qty,(x)=>number(x,integer:true),numeric:true,integer:true),
   FilledButton(onPressed:(){if(form.currentState!.validate()){Navigator.pop(context,Product(widget.product?.id??DateTime.now().microsecondsSinceEpoch.toString(),name.text.trim(),double.parse(cost.text),double.parse(price.text),double.parse(qty.text).toInt()));}},child:const Text('حفظ المنتج'))
 ]))));
}
class SaleDraft { const SaleDraft(this.id,this.qty);final String id;final int qty; }
class SaleEditor extends StatefulWidget{
 const SaleEditor({super.key,required this.products});final List<Product> products;
 @override State<SaleEditor> createState()=>_SaleEditorState();
}
class _SaleEditorState extends State<SaleEditor>{
 final form=GlobalKey<FormState>();late Product selected;final qty=TextEditingController(text:'1');
 @override void initState(){super.initState();selected=widget.products.first;qty.addListener(refresh);}
 void refresh(){setState((){});}
 @override void dispose(){qty.removeListener(refresh);qty.dispose();super.dispose();}
 @override Widget build(BuildContext context)=>Padding(padding:EdgeInsets.only(left:20,right:20,top:20,bottom:MediaQuery.of(context).viewInsets.bottom+20),child:SingleChildScrollView(child:Form(key:form,child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.stretch,children:[
 const Text('تسجيل بيع',style:TextStyle(fontSize:23,fontWeight:FontWeight.w800)),const SizedBox(height:16),
 DropdownButtonFormField<Product>(value:selected,isExpanded:true,decoration:const InputDecoration(labelText:'المنتج'),items:widget.products.map((p)=>DropdownMenuItem(value:p,child:Text('${p.name} · ${p.qty} متاحة',overflow:TextOverflow.ellipsis))).toList(),onChanged:(p){if(p!=null)setState(()=>selected=p);}),
 const SizedBox(height:12),TextFormField(controller:qty,keyboardType:TextInputType.number,decoration:const InputDecoration(labelText:'الكمية'),validator:(x){final n=int.tryParse(x??'');return n==null||n<1||n>selected.qty?'الكمية غير متاحة':null;}),
 const SizedBox(height:12),Text('الإجمالي: ${money(selected.price*(int.tryParse(qty.text)??0))}',style:const TextStyle(fontWeight:FontWeight.bold,color:green)),const SizedBox(height:12),
 FilledButton(onPressed:(){if(form.currentState!.validate())Navigator.pop(context,SaleDraft(selected.id,int.parse(qty.text)));},child:const Text('تأكيد البيع'))
 ]))));
}