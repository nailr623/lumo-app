import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../core/theme/lumo_design_system.dart';
import '../../../core/providers/settings_provider.dart';
import '../../profile/presentation/language_settings_screen.dart';

class SmartControlsScreen extends StatelessWidget {
  const SmartControlsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<SettingsProvider>(context);
    final loc = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        title: Text(
          loc?.translate('settings') ?? 'Settings',
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Language Section
          _header(context, loc?.translate('language') ?? 'Language'),
          _tile(
            context,
            title: loc?.translate('choose_language') ?? 'Choose Language',
            icon: Icons.language,
            subtitle: _getLanguageName(settings.locale.languageCode),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (context) => const LanguageSettingsScreen(),
                ),
              );
            },
          ),

          const SizedBox(height: 10),

          // Theme Section
          _header(context, loc?.translate('theme') ?? 'Theme'),
          Container(
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: theme.dividerColor.withValues(alpha: 0.1),
              ),
            ),
            child: Column(
              children: [
                _themeRadio(
                  context,
                  settings,
                  'dark',
                  loc?.translate('dark_mode') ?? 'Dark Mode',
                ),
                const Divider(height: 1),
                _themeRadio(
                  context,
                  settings,
                  'light',
                  loc?.translate('light_mode') ?? 'Light Mode',
                ),
                const Divider(height: 1),
                _themeRadio(
                  context,
                  settings,
                  'system',
                  loc?.translate('system_default') ?? 'System Default',
                ),
              ],
            ),
          ),

          const SizedBox(height: 30),

          // AI & Experimental Section
          _header(context, "LUMO ENGINE (AI)"),
          SwitchListTile(
            title: Text(
              loc?.translate('offline_mode') ?? 'Offline AI Mode',
              style: TextStyle(
                color: theme.textTheme.bodyLarge?.color,
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: Text(
              "Run models on device RAM",
              style: TextStyle(
                color: theme.textTheme.bodyMedium?.color?.withValues(
                  alpha: 0.6,
                ),
              ),
            ),
            value: settings.offlineAI,
            activeThumbColor: LumoDesign.primary,
            onChanged: (v) => settings.toggleOfflineAI(v),
          ),

          const SizedBox(height: 10),

          // Tools Section
          _header(context, "SYSTEM TOOLS"),
          _tile(
            context,
            title: "System Diagnostics",
            icon: Icons.monitor_heart_outlined,
            subtitle: "Network, AI Core & Sync Health",
            onTap: () => context.push('/diagnostics'), // GoRouter extension
          ),

          const SizedBox(height: 40),

          // Dangerous Zone
          ElevatedButton(
            onPressed: () => _showResetDialog(context, settings),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.withValues(alpha: 0.1),
              foregroundColor: Colors.red,
              side: const BorderSide(color: Colors.red, width: 1),
              elevation: 0,
            ),
            child: Text(
              loc?.translate('reset_account') ?? 'Reset Data',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  String _getLanguageName(String code) {
    switch (code) {
      case 'en':
        return 'English';
      case 'tr':
        return 'Türkçe';
      case 'es':
        return 'Español';
      case 'fr':
        return 'Français';
      case 'de':
        return 'Deutsch';
      case 'it':
        return 'Italiano';
      case 'pt':
        return 'Português';
      case 'ru':
        return 'Русский';
      case 'ja':
        return '日本語';
      case 'zh':
        return '中文';
      case 'ar':
        return 'العربية';
      default:
        return code;
    }
  }

  Widget _header(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 12, top: 20),
      child: Text(
        text.toUpperCase(),
        style: GoogleFonts.outfit(
          color: LumoDesign.primary,
          fontWeight: FontWeight.bold,
          fontSize: 12,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _themeRadio(
    BuildContext context,
    SettingsProvider settings,
    String value,
    String label,
  ) {
    final theme = Theme.of(context);
    final currentVal = settings.themeMode == ThemeMode.dark
        ? 'dark'
        : (settings.themeMode == ThemeMode.light ? 'light' : 'system');

    return ListTile(
      title: Text(
        label,
        style: TextStyle(color: theme.textTheme.bodyLarge?.color),
      ),
      leading: Container(
        width: 20,
        height: 20,
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: currentVal == value
                ? LumoDesign.primary
                : theme.disabledColor,
            width: 2,
          ),
        ),
        child: currentVal == value
            ? Container(
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: LumoDesign.primary,
                ),
              )
            : null,
      ),
      onTap: () {
        ThemeMode mode = value == 'dark'
            ? ThemeMode.dark
            : (value == 'light' ? ThemeMode.light : ThemeMode.system);
        settings.setThemeMode(mode);
      },
    );
  }

  Widget _tile(
    BuildContext context, {
    required String title,
    required IconData icon,
    String? subtitle,
    VoidCallback? onTap,
  }) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.1)),
      ),
      child: ListTile(
        leading: Icon(icon, color: LumoDesign.primary),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: subtitle != null ? Text(subtitle) : null,
        trailing: const Icon(Icons.chevron_right, size: 20),
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  void _showResetDialog(BuildContext context, SettingsProvider settings) {
    final loc = AppLocalizations.of(context);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(loc?.translate('reset_account') ?? 'Reset Data'),
        content: const Text(
          "This will clear all local settings and data. This action cannot be undone.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(loc?.translate('cancel') ?? 'Cancel'),
          ),
          TextButton(
            onPressed: () {
              settings.clearAllData();
              Navigator.pop(ctx);
            },
            child: const Text(
              "RESET",
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
