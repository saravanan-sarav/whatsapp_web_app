import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../../logic/bloc/settings_bloc.dart';
import '../../core/theme/app_theme.dart';

/// The main navigation drawer for the application.
/// It provides access to theme toggles, about information, and version details.
class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          _buildHeader(context),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _buildThemeToggle(context),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: const Text('About'),
                  onTap: () {
                    showAboutDialog(
                      context: context,
                      applicationName: 'WhatsApp Web',
                      applicationVersion: '1.0.0',
                      applicationIcon: Image.asset(
                        'assets/icon/app_icon.png',
                        width: 50,
                        height: 50,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          _buildVersionInfo(),
        ],
      ),
    );
  }

  /// Builds the top section of the drawer with branding and gradients.
  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(top: 60, bottom: 30, left: 20, right: 20),
      decoration: BoxDecoration(
        color: theme.primaryColor,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            theme.primaryColor,
            AppTheme.secondaryEmerald,
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(
                'assets/icon/app_icon.png',
                width: 60,
                height: 60,
              ),
            ),
          ),
          const SizedBox(height: 15),
          const Text(
            'WhatsApp Web',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Text(
            'Desktop Experience on Mobile',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  /// Builds a toggle switch for switching between light and dark themes.
  Widget _buildThemeToggle(BuildContext context) {
    return BlocBuilder<SettingsBloc, SettingsState>(
      builder: (context, state) {
        final isDarkMode = state.themeMode == ThemeMode.dark;
        return SwitchListTile(
          title: const Text('Dark Mode'),
          subtitle: Text(isDarkMode ? 'Deep emerald theme' : 'Classic teal theme'),
          secondary: Icon(isDarkMode ? Icons.dark_mode : Icons.light_mode),
          value: isDarkMode,
          onChanged: (value) {
            context.read<SettingsBloc>().add(ToggleTheme());
          },
        );
      },
    );
  }

  /// Displays the current application version and build number at the bottom.
  Widget _buildVersionInfo() {
    return FutureBuilder<PackageInfo>(
      future: PackageInfo.fromPlatform(),
      builder: (context, snapshot) {
        final version = snapshot.data?.version ?? '...';
        final buildNumber = snapshot.data?.buildNumber ?? '';
        return Padding(
          padding: const EdgeInsets.all(20.0),
          child: Text(
            'Version $version ($buildNumber)',
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
        );
      },
    );
  }
}
