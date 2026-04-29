import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../../core/constants/js_scripts.dart';
import '../../logic/bloc/settings_bloc.dart';
import '../widgets/app_drawer.dart';
import 'widgets/webview_app_bar.dart';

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

    // Forcing the 'en' path parameter helps keep the interface in English.
    const String langCode = 'en';
    final String initialUrl = 'https://web.whatsapp.com/$langCode';

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setUserAgent(desktopUserAgent)
      ..setBackgroundColor(const Color(0x00000000))
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (String url) {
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

              // Apply custom optimizations after DOM is stable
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
  void _applyDesktopLayout() {
    _controller?.runJavaScript(JsScripts.applyDesktopLayout);
  }

  /// Manages the visibility of the virtual keyboard.
  void _applyKeyboardRestriction() {
    final state = context.read<SettingsBloc>().state;
    _controller?.runJavaScript(
      JsScripts.applyKeyboardRestriction(!state.isKeyboardEnabled),
    );
  }

  /// Locks the horizontal scroll to prevent horizontal jitter.
  void _applyScrollLock() {
    final state = context.read<SettingsBloc>().state;
    _controller?.runJavaScript(
      JsScripts.applyScrollLock(state.isScrollLocked),
    );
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
        appBar: WebViewAppBar(
          onRefresh: () => _controller?.reload(),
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
