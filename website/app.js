(() => {
  const language = document.querySelector('.language select');
  const translatedElements = document.querySelectorAll('[data-en][data-ml]');
  const status = document.querySelector('#tips-status');
  const grid = document.querySelector('#tips-grid');
  const publicKey = 'sb_publishable_Ciel7R_rT_9L-2QslfhJGw_q6KEE3bf';
  const labels = {
    empty: {en: 'New tips will appear here soon.', ml: 'പുതിയ ടിപ്സുകൾ ഉടൻ ഇവിടെ കാണാം.', hi: 'नई टिप्स जल्द यहाँ दिखेंगी।', ta: 'புதிய குறிப்புகள் விரைவில் இங்கே தோன்றும்.', ar: 'ستظهر نصائح جديدة هنا قريباً.'},
    error: {en: 'Tips are temporarily unavailable. Please try again later.', ml: 'ടിപ്സുകൾ ഇപ്പോൾ ലഭ്യമല്ല. പിന്നീട് വീണ്ടും ശ്രമിക്കൂ.', hi: 'टिप्स अभी उपलब्ध नहीं हैं। बाद में फिर प्रयास करें।', ta: 'குறிப்புகள் இப்போது கிடைக்கவில்லை. பிறகு மீண்டும் முயற்சிக்கவும்.', ar: 'النصائح غير متاحة حالياً. يرجى المحاولة لاحقاً.'},
    link: {en: 'Read more ↗', ml: 'കൂടുതൽ വായിക്കൂ ↗', hi: 'और पढ़ें ↗', ta: 'மேலும் படிக்கவும் ↗', ar: 'اقرأ المزيد ↗'},
    instagram: {en: 'View on Instagram ↗', ml: 'Instagram-ൽ കാണൂ ↗', hi: 'Instagram पर देखें ↗', ta: 'Instagram-ல் பார்க்கவும் ↗', ar: 'شاهد على Instagram ↗'},
    youtube: {en: 'Watch on YouTube ↗', ml: 'YouTube-ൽ കാണൂ ↗', hi: 'YouTube पर देखें ↗', ta: 'YouTube-ல் பார்க்கவும் ↗', ar: 'شاهد على YouTube ↗'}
  };
  let tips = [];
  let state = 'loading';
  const translate = values => values[language.value] || values.en;

  // Only build embeds from known hosts and validated IDs, never from arbitrary URLs.
  function embedFor(url) {
    if (url.username || url.password || url.port) return null;
    const host = url.hostname.toLowerCase();
    const path = url.pathname.split('/').filter(Boolean);
    if (['instagram.com', 'www.instagram.com', 'm.instagram.com'].includes(host) &&
        path.length === 2 && ['reel', 'reels'].includes(path[0]) && /^[A-Za-z0-9_-]+$/.test(path[1])) {
      return {platform: 'instagram', src: `https://www.instagram.com/reel/${path[1]}/embed/`};
    }
    let id;
    if (host === 'youtu.be' && path.length === 1) id = path[0];
    if (['youtube.com', 'www.youtube.com', 'm.youtube.com'].includes(host)) {
      if (path.length === 1 && path[0] === 'watch') id = url.searchParams.get('v');
      else if (path.length === 2 && ['shorts', 'embed'].includes(path[0])) id = path[1];
    }
    if (id && /^[A-Za-z0-9_-]{11}$/.test(id)) {
      return {platform: 'youtube', src: `https://www.youtube-nocookie.com/embed/${id}?playsinline=1`};
    }
    return null;
  }

  function updateTipText() {
    if (!grid) return;
    status.hidden = state === 'ready' && tips.length > 0;
    if (state === 'error') status.textContent = translate(labels.error);
    else if (state === 'ready' && !tips.length) status.textContent = translate(labels.empty);
    else if (state === 'loading') status.textContent = status.dataset[language.value] || status.dataset.en;
    grid.querySelectorAll('[data-link-label]').forEach(link => {
      link.textContent = translate(labels[link.dataset.linkLabel]);
    });
  }

  function renderTips() {
    grid.replaceChildren();
    tips.forEach(tip => {
      const card = document.createElement('article');
      card.className = 'tip-card';
      const tag = document.createElement('span');
      tag.className = 'tip-label';
      const title = document.createElement('h2');
      title.textContent = tip.title;
      const body = document.createElement('p');
      body.textContent = tip.body;
      let url;
      try {
        const parsed = new URL(tip.source_url);
        if (parsed.protocol === 'https:') url = parsed;
      } catch (_) { /* Ignore missing or invalid links. */ }
      const embed = url && embedFor(url);
      tag.textContent = embed && embed.platform === 'youtube' ? 'YouTube' : 'Instagram';
      card.append(tag, title, body);
      if (embed) {
        const frame = document.createElement('iframe');
        frame.className = `tip-embed tip-embed-${embed.platform}`;
        frame.src = embed.src;
        frame.title = `${tip.title} (${tag.textContent})`;
        frame.loading = 'lazy';
        frame.allow = 'encrypted-media; picture-in-picture; web-share';
        frame.allowFullscreen = true;
        card.append(frame);
      }
      if (url) {
        const link = document.createElement('a');
        link.href = url.href;
        link.target = '_blank';
        link.rel = 'noopener noreferrer';
        link.dataset.linkLabel = embed ? embed.platform : 'link';
        card.append(link);
      }
      grid.append(card);
    });
    updateTipText();
  }

  function applyLanguage() {
    const selected = language.value;
    document.documentElement.lang = selected;
    document.documentElement.dir = selected === 'ar' ? 'rtl' : 'ltr';
    translatedElements.forEach(element => {
      element.textContent = element.dataset[selected] || element.dataset.en;
    });
    updateTipText();
  }
  try {
    const savedLanguage = sessionStorage.getItem('freelan-language');
    if (Array.from(language.options).some(option => option.value === savedLanguage)) language.value = savedLanguage;
  } catch (_) { /* The site still works if storage is unavailable. */ }
  language.addEventListener('change', () => {
    try { sessionStorage.setItem('freelan-language', language.value); } catch (_) { /* Ignore storage errors. */ }
    applyLanguage();
  });
  applyLanguage();
  document.querySelector('#year').textContent = String(new Date().getFullYear());
  if (!grid) return;
  fetch('https://stpxbshwdiupigymakfy.supabase.co/rest/v1/rpc/website_instagram_tips', {
    method: 'POST', headers: {apikey: publicKey, 'Content-Type': 'application/json'}, body: '{}'
  }).then(response => {
    if (!response.ok) throw new Error('Tips unavailable');
    return response.json();
  }).then(rows => {
    if (!Array.isArray(rows)) throw new Error('Invalid response');
    tips = rows.filter(row => row && typeof row.title === 'string' && typeof row.body === 'string');
    state = 'ready';
    renderTips();
  }).catch(() => { state = 'error'; updateTipText(); });
})();
