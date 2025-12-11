const i18n = {
  zh: {
    badge: '会员专属',
    title: '手续费返还',
    desc: '通过链接注册已经获得 20% 自动返佣，这已经是平台最高比例。想要额外的 20%？请联系 K。',
    f_auto: '自动返还',
    f_bonus: '联系 K',
    f_total: '总计',
    f_note: '通过链接注册 = <strong>20% 自动到账</strong><br>想要额外 20%？注册后联系 K 发送 UID',
    b1: '点击下方链接注册（仅限新账号）',
    b2: '完成注册及 KYC 认证',
    b3: '联系 K 发送 UID → 获得额外 20%',
    o1: '点击下方链接注册（仅限新账号）',
    o2: '完成注册及 KYC 认证',
    o3: '联系 K → 调整返佣比例获得额外 20%',
    o_note: '⚠️ 请在浏览器中打开，不要在微信内打开',
    cta: '立即注册',
    n_title: '注意事项',
    n1: '必须是<span class="hl">全新账号</span>才能享受',
    n2: '新注册意味着全新 KYC，不是把以前的账号注销后用相同身份重新注册',
    n3: '如需使用已有 KYC 进行新注册，请<span class="hl">联系 K</span> 协助处理',
    m_title: '请在浏览器中打开',
    m_desc: '微信内置浏览器可能无法正常打开外部链接。',
    m1: '点击右上角「...」',
    m2: '选择「在浏览器中打开」',
    m3: '或复制下方链接',
    m_copy: '复制链接',
    m_close: '关闭',
    m_copied: '链接已复制！'
  },
  en: {
    badge: 'Member Exclusive',
    title: 'Commission Rebate',
    desc: 'Register via link to get 20% auto rebate — the maximum platform allows. Want an extra 20%? Contact K.',
    f_auto: 'Auto Rebate',
    f_bonus: 'Contact K',
    f_total: 'Total',
    f_note: 'Register via link = <strong>20% auto rebate</strong><br>Want extra 20%? Contact K with your UID',
    b1: 'Register via link below (new account only)',
    b2: 'Complete registration & KYC',
    b3: 'Contact K with UID → Get extra 20%',
    o1: 'Register via link below (new account only)',
    o2: 'Complete registration & KYC',
    o3: 'Contact K → Adjust ratio for extra 20%',
    o_note: '⚠️ Open in browser, not WeChat',
    cta: 'Register Now',
    n_title: 'Important',
    n1: 'Must be a <span class="hl">new account</span>',
    n2: 'New registration means fresh KYC, not re-registering with same identity',
    n3: 'Need to use existing KYC? <span class="hl">Contact K</span> for help',
    m_title: 'Open in Browser',
    m_desc: 'WeChat browser may not open external links properly.',
    m1: 'Tap "..." in top right',
    m2: 'Select "Open in Browser"',
    m3: 'Or copy link below',
    m_copy: 'Copy Link',
    m_close: 'Close',
    m_copied: 'Copied!'
  }
};

const sunIcon = '<svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="5"/><path d="M12 1v2M12 21v2M4.22 4.22l1.42 1.42M18.36 18.36l1.42 1.42M1 12h2M21 12h2M4.22 19.78l1.42-1.42M18.36 5.64l1.42-1.42"/></svg>';
const moonIcon = '<svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M21 12.79A9 9 0 1 1 11.21 3 7 7 0 0 0 21 12.79z"/></svg>';

const $ = selector => document.querySelector(selector);
const $$ = selector => document.querySelectorAll(selector);

const state = {
  lang: localStorage.getItem('lang') || 'zh',
  theme: document.documentElement.dataset.theme || (matchMedia('(prefers-color-scheme:dark)').matches ? 'dark' : 'light'),
  pendingLink: ''
};

const elements = {
  langBtn: $('#langToggle'),
  themeBtn: $('#themeToggle'),
  modal: $('#modal'),
  copyBtn: $('#copyBtn'),
  closeBtn: $('#closeBtn'),
  copyOk: $('#copyOk')
};

const isWechat = () => /MicroMessenger/i.test(navigator.userAgent);

function applyLang() {
  $$('[data-i18n]').forEach(el => {
    const key = el.dataset.i18n;
    if (i18n[state.lang][key]) {
      el.innerHTML = i18n[state.lang][key];
    }
  });
  document.documentElement.lang = state.lang === 'zh' ? 'zh' : 'en';
  elements.langBtn.textContent = state.lang === 'zh' ? 'EN' : '中';
}

function applyTheme() {
  document.documentElement.dataset.theme = state.theme;
  elements.themeBtn.innerHTML = state.theme === 'dark' ? sunIcon : moonIcon;
}

function showModal(link) {
  state.pendingLink = link;
  elements.modal.classList.add('active');
  elements.copyOk.classList.remove('show');
}

function hideModal() {
  elements.modal.classList.remove('active');
  elements.copyOk.classList.remove('show');
}

async function copy(text) {
  try {
    await navigator.clipboard.writeText(text);
  } catch {
    const textarea = document.createElement('textarea');
    textarea.value = text;
    document.body.appendChild(textarea);
    textarea.select();
    document.execCommand('copy');
    document.body.removeChild(textarea);
  }
  elements.copyOk.classList.add('show');
  setTimeout(() => elements.copyOk.classList.remove('show'), 2000);
}

function bindEvents() {
  elements.langBtn.addEventListener('click', () => {
    state.lang = state.lang === 'zh' ? 'en' : 'zh';
    localStorage.setItem('lang', state.lang);
    applyLang();
  });

  elements.themeBtn.addEventListener('click', () => {
    state.theme = state.theme === 'dark' ? 'light' : 'dark';
    localStorage.setItem('theme', state.theme);
    applyTheme();
  });

  $$('.okx-link').forEach(link => {
    link.addEventListener('click', event => {
      if (isWechat()) {
        event.preventDefault();
        showModal(link.href);
      }
    });
  });

  elements.copyBtn.addEventListener('click', () => copy(state.pendingLink));
  elements.closeBtn.addEventListener('click', hideModal);
  elements.modal.addEventListener('click', event => {
    if (event.target === elements.modal) hideModal();
  });

  const media = matchMedia('(prefers-color-scheme:dark)');
  media.addEventListener('change', event => {
    if (!localStorage.getItem('theme')) {
      state.theme = event.matches ? 'dark' : 'light';
      applyTheme();
    }
  });
}

applyLang();
applyTheme();
bindEvents();
