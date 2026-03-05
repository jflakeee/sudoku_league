/**
 * Google AdSense integration module.
 *
 * Manages ad slot initialisation and refresh on screen transitions.
 * In PWA standalone mode, ads are hidden by default.
 *
 * @module utils/ads
 */

/** Ad slot IDs used in the app. */
const AD_SLOTS = ['ad-main', 'ad-complete', 'ad-profile'];

/** Whether we're running as an installed PWA. */
const isStandalone =
  window.matchMedia('(display-mode: standalone)').matches ||
  window.navigator.standalone === true;

/**
 * Initialise ads on page load.
 * Hides ad containers in standalone PWA mode.
 */
export function initAds() {
  if (isStandalone) {
    AD_SLOTS.forEach(id => {
      const el = document.getElementById(id);
      if (el) el.style.display = 'none';
    });
    return;
  }

  // Push initial ads if adsbygoogle is available
  try {
    AD_SLOTS.forEach(() => {
      (window.adsbygoogle = window.adsbygoogle || []).push({});
    });
  } catch { /* adsbygoogle not loaded yet — ignore */ }
}

/**
 * Refresh a specific ad slot when its screen becomes visible.
 *
 * @param {string} slotId - The DOM id of the ad container (e.g. 'ad-main').
 */
export function refreshAd(slotId) {
  if (isStandalone) return;

  const el = document.getElementById(slotId);
  if (!el) return;

  // Only refresh if the ad container is in the active screen
  const screen = el.closest('.screen');
  if (!screen || !screen.classList.contains('active')) return;

  try {
    (window.adsbygoogle = window.adsbygoogle || []).push({});
  } catch { /* ignore */ }
}
