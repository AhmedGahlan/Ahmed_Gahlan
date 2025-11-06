  // small interactions: mobile menu + avatar + contact form demo
    const hamb = document.getElementById('hamb');
    const mobileMenu = document.getElementById('mobileMenu');
    function toggleMenu(){
      const open = mobileMenu.style.display === 'flex';
      mobileMenu.style.display = open ? 'none' : 'flex';
      mobileMenu.setAttribute('aria-hidden', open ? 'true' : 'false');
    }
    hamb.addEventListener('click', toggleMenu);
    mobileMenu.addEventListener('click', (e)=>{
      if(e.target === mobileMenu) toggleMenu();
    });

    // set year
    document.getElementById('year').textContent = new Date().getFullYear();
    document.getElementById('year2').textContent = new Date().getFullYear();

    // demo avatar: ضع رابط صورتك هنا
    (function(){
      const avatar = document.getElementById('avatar');
      const imgUrl = 'https://via.placeholder.com/300'; // استبدل برابط صورتك
      avatar.innerHTML = '<img src="'+imgUrl+'" alt="avatar">';
      // روابط سريعة
      document.getElementById('link-gh').href = 'https://github.com/AhmedGahlan';
      document.getElementById('link-ln').href = 'https://www.linkedin.com/in/ahmed-gahlan';
    })();
    

   // تشغيل الكود بعد تحميل الصفحة
  document.addEventListener('DOMContentLoaded', function () {
    // تهيئة EmailJS باستخدام الـ Public Key
    emailjs.init("2MtR_Kfl-Juj_gYvm");

    const btn = document.getElementById('sendBtn');
    const status = document.getElementById('sendStatus');

    btn.addEventListener('click', function () {
      const name = document.getElementById('name').value.trim();
      const email = document.getElementById('email').value.trim();
      const msg = document.getElementById('msg').value.trim();

      // التحقق من المدخلات
      if (!name || !email || !msg) {
        status.style.color = '#fb9a0b';
        status.textContent = 'من فضلك املأ كل الحقول.';
        return;
      }

      // عرض حالة الإرسال
      status.style.color = 'var(--muted)';
      status.textContent = '⏳ جاري إرسال الرسالة...';
      btn.disabled = true;

      // إرسال الرسالة عبر EmailJS
      emailjs.send("service_0yu5g3l", "template_t4ipj96", {
        from_name: name,
        reply_to: email,
        message: msg
      })
      .then(function () {
        status.style.color = '#4caf50';
        status.textContent = '✅ تم إرسال الرسالة بنجاح! هتوصلك قريب إن شاء الله.';
        document.getElementById('name').value = '';
        document.getElementById('email').value = '';
        document.getElementById('msg').value = '';
        btn.disabled = false;
      })
      .catch(function (error) {
        console.error('EmailJS Error:', error);
        status.style.color = '#ff4444';
        status.textContent = '❌ حصل خطأ أثناء الإرسال. حاول مرة تانية.';
        btn.disabled = false;
      });
    });
  });

    // سكرول سلس 
    document.querySelectorAll('a[href^="#"]').forEach(anchor => {
    anchor.addEventListener('click', function(e) {
      e.preventDefault();
      document.querySelector(this.getAttribute('href')).scrollIntoView({
        behavior: 'smooth'
      });
    });
  });