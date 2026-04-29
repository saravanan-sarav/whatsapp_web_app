/// A collection of JavaScript snippets used for manipulating the WhatsApp Web interface.
class JsScripts {
  /// Returns the script to force the desktop layout and English language.
  static String get applyDesktopLayout => '''
    (function() {
      // Force English via Navigator API
      try {
        Object.defineProperty(navigator, 'language', { get: function() { return 'en-US'; } });
        Object.defineProperty(navigator, 'languages', { get: function() { return ['en-US', 'en']; } });
      } catch (e) {}

      // Set viewport to desktop width
      var meta = document.querySelector('meta[name="viewport"]');
      if (!meta) {
        meta = document.createElement('meta');
        meta.name = "viewport";
        document.getElementsByTagName('head')[0].appendChild(meta);
      }
      meta.content = "width=1280, initial-scale=1.0, maximum-scale=1.0, user-scalable=no";

      // Force minimum width on application container
      var style = document.getElementById('force-width-style');
      if (!style) {
        style = document.createElement('style');
        style.id = 'force-width-style';
        document.head.appendChild(style);
      }
      style.textContent = `
        html, body {
          min-width: 900px !important;
          width: 900px !important;
          overflow-x: auto !important;
          overflow-y: auto !important;
          position: relative !important;
        }
        #app {
          min-width: 900px !important;
        }
      `;
    })();
  ''';

  /// Returns the script to manage the virtual keyboard visibility.
  static String applyKeyboardRestriction(bool disabled) => '''
    (function() {
      window.keyboardDisabled = $disabled;
      if (window.keyboardDisabled && document.activeElement) {
        document.activeElement.blur();
      }
      if (window.keyboardHandlerSet) return;
      window.keyboardHandlerSet = true;
      window.addEventListener('focus', function(e) {
        if (window.keyboardDisabled && (e.target.tagName === 'INPUT' || e.target.tagName === 'TEXTAREA' || e.target.contentEditable === 'true')) {
          e.target.blur();
        }
      }, true);
    })();
  ''';

  /// Returns the script to lock/unlock horizontal scrolling.
  static String applyScrollLock(bool locked) => '''
    (function() {
      window.isScrollLocked = $locked;
      if (window.isScrollLocked) {
        window.lockedX = window.scrollX;
        
        // Disable horizontal bounce/overscroll
        document.documentElement.style.overscrollBehaviorX = 'none';
        document.body.style.overscrollBehaviorX = 'none';
        
        // Restrict touch interactions to vertical only
        document.documentElement.style.touchAction = 'pan-y';
        document.body.style.touchAction = 'pan-y';

        // Force snap-back to original horizontal position
        if (!window.scrollLockHandlerSet) {
          window.scrollLockHandlerSet = true;
          window.addEventListener('scroll', function() {
            if (window.isScrollLocked) {
              if (window.scrollX !== window.lockedX) {
                window.scrollTo(window.lockedX, window.scrollY);
              }
            }
          }, { passive: true });
        }
      } else {
        // Restore default browser behavior
        document.documentElement.style.overscrollBehaviorX = 'auto';
        document.body.style.overscrollBehaviorX = 'auto';
        document.documentElement.style.touchAction = 'auto';
        document.body.style.touchAction = 'auto';
      }
    })();
  ''';
}
