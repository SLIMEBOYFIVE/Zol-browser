// InputInjector.js – loaded at document start
// Provides helpers that the native side can also call via evaluateJavaScript.
// Many Flash games listen on window / document; we make sure events reach them.

(function () {
  if (window.__zolInputInstalled) return;
  window.__zolInputInstalled = true;

  window.zolInjectKey = function (key, code, keyCode, down) {
    const type = down ? "keydown" : "keyup";
    const opts = {
      key: key,
      code: code,
      keyCode: keyCode,
      which: keyCode,
      bubbles: true,
      cancelable: true
    };
    const ev = new KeyboardEvent(type, opts);
    document.dispatchEvent(ev);
    window.dispatchEvent(ev);
    if (document.activeElement && document.activeElement !== document.body) {
      document.activeElement.dispatchEvent(ev);
    }
  };

  window.zolInjectMouse = function (type, x, y, button) {
    button = button || 0;
    const el = document.elementFromPoint(x, y) || document.body;
    const ev = new MouseEvent(type, {
      clientX: x,
      clientY: y,
      button: button,
      buttons: type === "mousedown" ? 1 : 0,
      bubbles: true,
      cancelable: true,
      view: window
    });
    el.dispatchEvent(ev);
  };

  console.log("[Zol] InputInjector ready");
})();
