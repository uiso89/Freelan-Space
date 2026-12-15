(() => {
  const language = document.querySelector('.language select');
  const translatedElements = document.querySelectorAll('[data-en][data-ml]');
  const status = document.querySelector('#tips-status');
  const grid = document.querySelector('#tips-grid');
  const publicKey = 'sb_publishable_Ciel7R_rT_9L-2QslfhJGw_q6KEE3bf';
  const labels = {
    empty: {en: 'New tips will appear here soon.', ml: 'പുതിയ ടിപ്സുകൾ ഉടൻ ഇവിടെ കാണാം.', hi: 'नई टिप्स जल्द यहाँ दिखेंगी।', ta: 'புதிய குறிப்புகள் விரைவில் இங்கே தோன்றும்.', ar: 'ستظهر نصائح جديدة هنا قريباً.'},
    error: {en: 'Tips are temporarily unavailable. Please try again later.', ml: 'ടിപ്സുകൾ ഇപ്പോൾ ലഭ്യമല്ല. പിന്നീട് വീണ്ടും ശ്രമിക്കൂ.', hi: 'टिप्स अभी उपलब्ध नहीं हैं। बाद में फिर प्रयास करें।', ta: 'குறிப்புகள் இப்போது கிடைக்கவில்லை. பிறகு மீண்டும் முயற்சிக்கவும்.', ar: 'النصائح غير متاحة حالياً. يرجى المحاولة لاحقاً.'},
    link: {en: 'Read more ↗', ml: 'കൂടുതൽ വായിക്കൂ ↗', hi: 'और पढ़ें ↗', ta: 'மேலும் படிக்கவும் ↗', ar: 'اقرأ المزيد ↗'}
  };
  let tips = [];
  let state = 'loading';
  const translate = values => values[language.value] || values.en;
  function renderTips() {
    grid.replaceChildren();
    status.hidden = state === 'ready' && tips.length > 0;
    if (state === 'error') status.textContent = translate(labels.error);
    else if (state === 'ready' && !tips.length) status.textContent = translate(labels.empty);
    else if (state === 'loading') status.textContent = status.dataset[language.value] || status.dataset.en;
    tips.forEach(tip => {
      const card = document.createElement('article');
      card.className = 'tip-card';
      const tag = document.createElement('span');
      tag.className = 'tip-label';
      tag.textContent = 'Instagram';
      const title = document.createElement('h3');
      title.textContent = tip.title;
      const body = document.createElement('p');
      body.textContent = tip.body;
      card.append(tag, title, body);
      if (tip.source_url) {
        try {
          const url = new URL(tip.source_url);
          if (url.protocol === 'https:') {
            const link = document.createElement('a');
            link.href = url.href;
            link.target = '_blank';
            link.rel = 'noopener noreferrer';
            link.textContent = translate(labels.link);
            card.append(link);
          }
        } catch (_) { /* Ignore invalid links. */ }
      }
      grid.append(card);
    });
  }
  language.addEventListener('change', () => {
    const selected = language.value;
    document.documentElement.lang = selected;
    document.documentElement.dir = selected === 'ar' ? 'rtl' : 'ltr';
    translatedElements.forEach(element => {
      element.textContent = element.dataset[selected] || element.dataset.en;
    });
    renderTips();
  });
  document.querySelector('#year').textContent = String(new Date().getFullYear());
  fetch('https://stpxbshwdiupigymakfy.supabase.co/rest/v1/rpc/website_instagram_tips', {
    method: 'POST', headers: {apikey: publicKey, 'Content-Type': 'application/json'}, body: '{}'
  }).then(response => {
    if (!response.ok) throw new Error('Tips unavailable');
    return response.json();
  }).then(rows => {
    if (!Array.isArray(rows)) throw new Error('Invalid response');
    tips = rows.filter(row => typeof row.title === 'string' && typeof row.body === 'string');
    state = 'ready';
    renderTips();
  }).catch(() => { state = 'error'; renderTips(); });
})();
