import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/theme/app_theme.dart';
import 'logic/bloc/settings_bloc.dart';
import 'ui/screens/whatsapp_webview.dart';

void main() {
  // Required for accessing platform channels before runApp
  WidgetsFlutterBinding.ensureInitialized();
  
  // Set preferred orientations. We support landscape for a better 
  // desktop viewing experience on tablets/large phones.
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  runApp(const WhatsAppWebApp());
}

/// The root widget of the application.
/// It sets up the global [SettingsBloc] and configures the [MaterialApp].
class WhatsAppWebApp extends StatelessWidget {
  const WhatsAppWebApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SettingsBloc(),
      child: BlocSelector<SettingsBloc, SettingsState, ThemeMode>(
        selector: (state) => state.themeMode,
        builder: (context, themeMode) {
          return MaterialApp(
            title: 'WhatsApp Web Mobile',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeMode,
            home: const WhatsAppWebView(),
          );
        },
      ),
    );
  }
}
