(() => {
  const language = document.querySelector('.language select');
  const translatedElements = document.querySelectorAll('[data-en][data-ml]');

  language.addEventListener('change', () => {
    const selected = language.value;
    document.documentElement.lang = selected;
    document.documentElement.dir = selected === 'ar' ? 'rtl' : 'ltr';
    translatedElements.forEach(element => {
      element.textContent = element.dataset[selected] || element.dataset.en;
    });
  });

  document.querySelector('#year').textContent = String(new Date().getFullYear());
})();
