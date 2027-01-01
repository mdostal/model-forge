// Site motion, from the dostal-tools motion kit (assets/motion-kit.js): the theme spreads from the theme
// button (dark-mode wipe, also on the "t" shortcut), the hero's PREFLIGHT PASS check draws itself once,
// the "44 tests passing" figure rolls up from 0 once when it is on screen, and sections that start below
// the fold rise into place once. Every effect has a still end state; none runs under
// prefers-reduced-motion or <html data-motion="reduce">. Without this script the page shows the same end state.
import { themeWipe, odometer, drawCheck, whenVisible, reducedMotion } from './motion-kit.js';

const KEY = 'model-forge-theme', root = document.documentElement, order = ['auto', 'light', 'dark'];
const mode = () => root.getAttribute('data-theme') || 'auto';
document.querySelectorAll('[data-theme-btn]').forEach((btn) => {
  const label = (m) => { const l = btn.querySelector('.lbl'); if (l) l.textContent = `Theme: ${m}`; btn.setAttribute('aria-label', `Colour theme: ${m}. Change theme`); };
  label(mode());
  btn.addEventListener('click', (event) => {
    const next = order[(order.indexOf(mode()) + 1) % order.length];
    // apply changes the theme synchronously: the wipe snapshots the page before and after it.
    themeWipe(() => (next === 'auto' ? root.removeAttribute('data-theme') : root.setAttribute('data-theme', next)), { from: event });
    try { next === 'auto' ? localStorage.removeItem(KEY) : localStorage.setItem(KEY, next); } catch {}
    label(next);
  });
});

const still = reducedMotion();

// Hero: the preflight gate passed, so its check draws once.
const heroCheck = document.getElementById('hero-pass-check');
if (heroCheck) {
  if (still) drawCheck(heroCheck);
  else requestAnimationFrame(() => requestAnimationFrame(() => drawCheck(heroCheck)));
}

// One headline figure rolls up once, when it is on screen. Screen readers get the real number up front.
if (!still) {
  document.querySelectorAll('[data-roll-from]').forEach((el) => {
    const to = el.textContent.trim(), from = el.getAttribute('data-roll-from');
    odometer(el, from, { from });
    el.querySelector('.mk-sr').textContent = to;
    whenVisible(el, () => odometer(el, to), { threshold: 0.6 });
  });
}

// Scroll reveal: only what starts below the fold, so nothing on the first screen ever blinks out.
if (!still) {
  const below = [...document.querySelectorAll('[data-reveal]')].filter((el) => el.getBoundingClientRect().top > innerHeight);
  below.forEach((el) => el.classList.add('rv-wait'));
  below.forEach((el) => whenVisible(el, () => el.classList.replace('rv-wait', 'rv-in'), { threshold: 0.08 }));
  // Anything still waiting when the page is printed shows at once.
  addEventListener('beforeprint', () => below.forEach((el) => el.classList.remove('rv-wait')));
}
