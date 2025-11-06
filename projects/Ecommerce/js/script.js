const products = [
  {id:'1', name:'Classic White Shirt', price:120, img:'https://images.unsplash.com/photo-1541099649105-f69ad21f3246?auto=format&fit=crop&w=800&q=80'},
  {id:'2', name:'Black Leather Jacket', price:450, img:'https://i5.walmartimages.com/seo/Leather-Puffer-Jacket-Black-Men-Winter-Leather-Jacket-Biker-Motorcycle-Zipper-Long-Sleeve-Coat-Top-Blouses-Winter-Jackets-for-Men_624e79af-24c6-4a61-90fe-c8e8861d35b0_1.ba4e80f6f3304d9c4df50e306912bd01.jpeg'},
  {id:'3', name:'Casual Denim Jeans', price:250, img:'https://m.media-amazon.com/images/I/81+iQ6m0GVL._AC_UY1100_.jpg'},
  {id:'4', name:'Elegant Long Dress', price:600, img:'https://images.unsplash.com/photo-1521572163474-6864f9cf17ab?auto=format&fit=crop&w=800&q=80'},
  {id:'5', name:'Grey Sweater', price:180, img:'https://images.unsplash.com/photo-1539109136881-3be0616acf4b?auto=format&fit=crop&w=800&q=80'},
  {id:'6', name:'Luxury Coat', price:700, img:'https://www.wisconline.co.uk/images/webp/T05-min.webp'}
];

const productList = document.getElementById('product-list');
const cartBtn = document.getElementById('cart-btn');
const cartModal = document.getElementById('cart-modal');
const closeCart = document.getElementById('close-cart');
const cartItemsDiv = document.getElementById('cart-items');
const cartTotal = document.getElementById('cart-total');
const cartCount = document.getElementById('cart-count');

let cart = JSON.parse(localStorage.getItem('cart')) || [];

function renderProducts(){
  products.forEach(p=>{
    const div = document.createElement('div');
    div.className='product';
    div.innerHTML=`
      <img src="${p.img}" alt="${p.name}">
      <div class="product-info">
        <h4>${p.name}</h4>
        <span>$${p.price}</span><br>
        <button class="btn" onclick="addToCart('${p.id}')">Add to Cart</button>
      </div>`;
    productList.appendChild(div);
  });
}
renderProducts();

function saveCart(){
  localStorage.setItem('cart', JSON.stringify(cart));
  updateCart();
}

function addToCart(id){
  const existing = cart.find(i=>i.id===id);
  if(existing) existing.qty++;
  else cart.push({id, qty:1});
  saveCart();
}

function updateCart(){
  cartItemsDiv.innerHTML='';
  let total=0;
  let count=0;
  if(cart.length===0){
    cartItemsDiv.innerHTML='<p>Your cart is empty.</p>';
  } else {
    cart.forEach(item=>{
      const p = products.find(x=>x.id===item.id);
      total += p.price * item.qty;
      count += item.qty;
      const div=document.createElement('div');
      div.className='cart-item';
      div.innerHTML=`
        <img src="${p.img}" alt="">
        <div style="flex:1">
          <strong>${p.name}</strong><br>$${p.price} × ${item.qty}
        </div>
        <button onclick="removeItem('${item.id}')">✕</button>
      `;
      cartItemsDiv.appendChild(div);
    });
  }
  cartTotal.textContent=total.toFixed(2);
  cartCount.textContent=count;
}
function removeItem(id){
  cart = cart.filter(i=>i.id!==id);
  saveCart();
}

cartBtn.addEventListener('click',()=>cartModal.classList.add('active'));
closeCart.addEventListener('click',()=>cartModal.classList.remove('active'));
updateCart();
