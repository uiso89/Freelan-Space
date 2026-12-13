(() => {
  const toggle = document.querySelector('.language');
  const label = toggle.querySelector('span');
  toggle.addEventListener('click', () => {
    const malayalam = document.documentElement.lang !== 'ml';
    document.documentElement.lang = malayalam ? 'ml' : 'en';
    document.querySelectorAll('[data-en][data-ml]').forEach(element => {
      element.textContent = malayalam ? element.dataset.ml : element.dataset.en;
    });
    label.textContent = malayalam ? 'English' : 'മലയാളം';
    toggle.setAttribute('aria-label', malayalam ? 'Switch to English' : 'Switch to Malayalam');
    toggle.setAttribute('aria-pressed', String(malayalam));
  });
  document.querySelector('#year').textContent = String(new Date().getFullYear());
})();
