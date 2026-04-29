import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/theme/app_theme.dart';
import 'logic/bloc/settings_bloc.dart';
import 'ui/screens/whatsapp_webview.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Lock orientation to portrait if preferred, or allow both
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  runApp(const WhatsAppWebApp());
}

class WhatsAppWebApp extends StatelessWidget {
  const WhatsAppWebApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SettingsBloc(),
      child: MaterialApp(
        title: 'WhatsApp Web Mobile',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        // Using Builder here ensures that we are watching the state *inside* MaterialApp
        home: Builder(
          builder: (context) {
            // This watch will only rebuild the home widget when state changes,
            // not the entire MaterialApp.
            context.watch<SettingsBloc>(); 
            return const WhatsAppWebView();
          },
        ),
      ),
    );
  }
}
