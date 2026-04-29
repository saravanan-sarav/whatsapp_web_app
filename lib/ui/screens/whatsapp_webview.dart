import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../../logic/bloc/settings_bloc.dart';
import '../widgets/app_drawer.dart';

/// A screen that hosts the WhatsApp Web interface using a [WebViewWidget].
/// It handles complex interactions like forcing desktop layout, managing
/// horizontal scroll locking, and controlling virtual keyboard visibility.
class WhatsAppWebView extends StatefulWidget {
  const WhatsAppWebView({super.key});

  @override
  State<WhatsAppWebView> createState() => _WhatsAppWebViewState();
}

class _WhatsAppWebViewState extends State<WhatsAppWebView> {
  WebViewController? _controller;
  bool _isLoading = true;
  bool _hasLoadedOnce = false;

  @override
  void initState() {
    super.initState();
    _initializeController();
  }

  /// Initializes the [WebViewController] with specific desktop settings.
  void _initializeController() {
    if (_controller != null) return;

    // We use a standard Windows Chrome User-Agent to ensure WhatsApp Web 
    // serves the full desktop version instead of the mobile redirect.
    const String desktopUserAgent =
        'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/122.0.0.0 Safari/537.36';

    // Forcing the 'en' path parameter and Accept-Language header helps 
    // keep the interface in English regardless of the user's location.
    const String langCode = 'en';
    final String initialUrl = 'https://web.whatsapp.com/$langCode';

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setUserAgent(desktopUserAgent)
      ..setBackgroundColor(const Color(0x00000000))
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (String url) {
            // Only show loading for the very first load or major redirects
            if (!_hasLoadedOnce) {
              setState(() => _isLoading = true);
            }
          },
          onPageFinished: (String url) {
            if (mounted) {
              setState(() {
                _isLoading = false;
                _hasLoadedOnce = true;
              });

              // We inject JS after the page finishes loading.
              // A small delay (300ms) ensures the DOM is stable enough 
              // to receive our style overrides and event listeners.
              Future.delayed(const Duration(milliseconds: 300), () {
                if (mounted) {
                  _applyDesktopLayout();
                  _applyKeyboardRestriction();
                  _applyScrollLock();
                }
              });
            }
          },
        ),
      )
      ..loadRequest(
        Uri.parse(initialUrl),
        headers: {'Accept-Language': 'en-US,en;q=0.9'},
      );
  }

  /// Injects JavaScript to simulate a desktop environment.
  /// 1. Overrides navigator.language to force English.
  /// 2. Sets a static viewport width (1280px) to prevent mobile scaling.
  /// 3. Forces a minimum width on the body to maintain the multi-column layout.
  void _applyDesktopLayout() {
    _controller?.runJavaScript('''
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
    ''');
  }

  /// Manages the visibility of the virtual keyboard.
  /// If disabled, it blurs any active input element and intercepts focus events 
  /// to prevent the OS keyboard from popping up during navigation.
  void _applyKeyboardRestriction() {
    final state = context.read<SettingsBloc>().state;
    final bool disabled = !state.isKeyboardEnabled;

    _controller?.runJavaScript('window.keyboardDisabled = $disabled;');

    if (disabled) {
      FocusScope.of(context).unfocus();
      _controller?.runJavaScript(
        'if (document.activeElement) document.activeElement.blur();',
      );
    }

    _controller?.runJavaScript('''
      (function() {
        if (window.keyboardHandlerSet) return;
        window.keyboardHandlerSet = true;
        window.addEventListener('focus', function(e) {
          if (window.keyboardDisabled && (e.target.tagName === 'INPUT' || e.target.tagName === 'TEXTAREA' || e.target.contentEditable === 'true')) {
            e.target.blur();
          }
        }, true);
      })();
    ''');
  }

  /// Locks the horizontal scroll to prevent horizontal jitter.
  /// 1. Sets overscroll-behavior to none to stop "rubber-banding".
  /// 2. Restricts touch-action to vertical panning only.
  /// 3. Adds a high-frequency scroll listener to snap back to X=0 if moved.
  void _applyScrollLock() {
    final state = context.read<SettingsBloc>().state;
    final bool locked = state.isScrollLocked;

    _controller?.runJavaScript('''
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
    ''');
  }

  final GlobalKey _webViewKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    return BlocListener<SettingsBloc, SettingsState>(
      listenWhen: (previous, current) =>
          previous.isKeyboardEnabled != current.isKeyboardEnabled ||
          previous.isScrollLocked != current.isScrollLocked,
      listener: (context, state) {
        _applyKeyboardRestriction();
        _applyScrollLock();
      },
      child: Scaffold(
        drawer: const AppDrawer(),
        appBar: AppBar(
          title: const Text('WhatsApp Web Mobile'),
          actions: [
            BlocBuilder<SettingsBloc, SettingsState>(
              builder: (context, state) {
                return IconButton(
                  icon: Icon(
                    state.isKeyboardEnabled
                        ? Icons.keyboard
                        : Icons.keyboard_hide,
                    color: state.isKeyboardEnabled
                        ? Colors.white
                        : Colors.orangeAccent,
                  ),
                  onPressed: () {
                    context.read<SettingsBloc>().add(ToggleKeyboard());
                  },
                );
              },
            ),
            BlocBuilder<SettingsBloc, SettingsState>(
              builder: (context, state) {
                return IconButton(
                  icon: Icon(
                    state.isScrollLocked ? Icons.lock : Icons.lock_open,
                    color: state.isScrollLocked
                        ? Colors.orangeAccent
                        : Colors.white,
                  ),
                  tooltip: 'Lock Horizontal Scroll',
                  onPressed: () {
                    context.read<SettingsBloc>().add(ToggleScrollLock());
                  },
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () => _controller?.reload(),
            ),
          ],
        ),
        body: Stack(
          children: [
            if (_controller != null)
              WebViewWidget(key: _webViewKey, controller: _controller!),
            if (_isLoading) const Center(child: CircularProgressIndicator()),
          ],
        ),
      ),
    );
  }
}
