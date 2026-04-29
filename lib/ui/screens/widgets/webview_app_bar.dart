import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../logic/bloc/settings_bloc.dart';

/// A custom AppBar tailored for the WhatsAppWebView with integrated settings toggles.
class WebViewAppBar extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback onRefresh;

  const WebViewAppBar({super.key, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: const Text('WhatsApp Web Mobile'),
      actions: [
        // Toggle Keyboard Button
        BlocSelector<SettingsBloc, SettingsState, bool>(
          selector: (state) => state.isKeyboardEnabled,
          builder: (context, isKeyboardEnabled) {
            return IconButton(
              icon: Icon(
                isKeyboardEnabled ? Icons.keyboard : Icons.keyboard_hide,
                color: isKeyboardEnabled ? Colors.white : Colors.orangeAccent,
              ),
              tooltip: isKeyboardEnabled ? 'Keyboard Enabled' : 'Keyboard Restricted',
              onPressed: () {
                context.read<SettingsBloc>().add(ToggleKeyboard());
              },
            );
          },
        ),
        
        // Toggle Scroll Lock Button
        BlocSelector<SettingsBloc, SettingsState, bool>(
          selector: (state) => state.isScrollLocked,
          builder: (context, isScrollLocked) {
            return IconButton(
              icon: Icon(
                isScrollLocked ? Icons.lock : Icons.lock_open,
                color: isScrollLocked ? Colors.orangeAccent : Colors.white,
              ),
              tooltip: isScrollLocked ? 'Scroll Locked' : 'Scroll Unlocked',
              onPressed: () {
                context.read<SettingsBloc>().add(ToggleScrollLock());
              },
            );
          },
        ),
        
        // Refresh Button
        IconButton(
          icon: const Icon(Icons.refresh),
          tooltip: 'Refresh Page',
          onPressed: onRefresh,
        ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
