// RuffleInjector.js – runs at document end
// Attempts to load the bundled Ruffle player and polyfill <object>/<embed> Flash tags.

(function () {
  if (window.__zolRuffleInstalled) return;
  window.__zolRuffleInstalled = true;

  function loadRuffle() {
    // Try to use a bundled copy first (served via a custom scheme or base64 – for simplicity
    // we fall back to the official CDN / jsDelivr nightly so the feature works out of the box).
    // For production you should bundle ruffle.js + ruffle.wasm and load from the app bundle
    // via a WKURLSchemeHandler or by injecting the script content.

    const script = document.createElement("script");
    script.src = "https://unpkg.com/@ruffle-rs/ruffle";
    script.async = true;
    script.onload = function () {
      console.log("[Zol] Ruffle loaded");
      if (window.RufflePlayer) {
        window.RufflePlayer = window.RufflePlayer || {};
        const ruffle = window.RufflePlayer.newest();
        // Auto-polyfill is on by default in recent builds
      }
    };
    script.onerror = function () {
      console.warn("[Zol] Failed to load Ruffle from CDN – place local files in Resources/Ruffle");
    };
    document.head.appendChild(script);
  }

  // Only inject if the page looks like it has Flash or the user forced it
  const hasFlash =
    document.querySelector('object[type*="flash"], object[data*=".swf"], embed[src*=".swf"], embed[type*="flash"]') ||
    document.querySelector('script[src*="swfobject"]');

  if (hasFlash || window.location.search.indexOf("zol_force_ruffle=1") !== -1) {
    loadRuffle();
  }

  // Expose a manual trigger
  window.zolLoadRuffle = loadRuffle;
})();
