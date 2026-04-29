import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../../logic/bloc/settings_bloc.dart';
import '../widgets/app_drawer.dart';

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

  void _initializeController() {
    if (_controller != null) return;

    // Standard Desktop User-Agent
    const String desktopUserAgent =
        'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/122.0.0.0 Safari/537.36';

    // WhatsApp Web specific language URL pattern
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

              // Adding a small delay prevents the WebView from
              // re-rendering too aggressively and triggering a reload.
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

  void _applyDesktopLayout() {
    // Force a wider layout and English language
    _controller?.runJavaScript('''
      (function() {
        // 1. Force English via Navigator
        try {
          Object.defineProperty(navigator, 'language', { get: function() { return 'en-US'; } });
          Object.defineProperty(navigator, 'languages', { get: function() { return ['en-US', 'en']; } });
        } catch (e) {}

        // 2. Viewport setup
        var meta = document.querySelector('meta[name="viewport"]');
        if (!meta) {
          meta = document.createElement('meta');
          meta.name = "viewport";
          document.getElementsByTagName('head')[0].appendChild(meta);
        }
        meta.content = "width=1280, initial-scale=1.0, maximum-scale=1.0, user-scalable=no";

        // 2. CSS Force Width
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

  void _applyScrollLock() {
    final state = context.read<SettingsBloc>().state;
    final bool locked = state.isScrollLocked;

    _controller?.runJavaScript('''
      (function() {
        window.isScrollLocked = $locked;
        if (window.isScrollLocked) {
          window.lockedX = window.scrollX;
          
          // 1. Disable horizontal "Rubber Band" bounce effect
          document.documentElement.style.overscrollBehaviorX = 'none';
          document.body.style.overscrollBehaviorX = 'none';
          
          // 2. Disable horizontal touch panning
          document.documentElement.style.touchAction = 'pan-y';
          document.body.style.touchAction = 'pan-y';

          // 3. High-frequency scroll correction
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
          // Restore defaults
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
