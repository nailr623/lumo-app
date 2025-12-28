import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/lumo_design_system.dart';
import '../../../core/providers/settings_provider.dart';
import '../../../core/localization/app_localizations.dart';

class LanguageSettingsScreen extends StatelessWidget {
  const LanguageSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<SettingsProvider>(context);
    final loc = AppLocalizations.of(context);
    final theme = Theme.of(context);

    final List<Map<String, String>> languages = [
      {'name': 'English', 'code': 'en', 'flag': '🇺🇸'},
      {'name': 'Türkçe', 'code': 'tr', 'flag': '🇹🇷'},
      {'name': 'Español', 'code': 'es', 'flag': '🇪🇸'},
      {'name': 'Français', 'code': 'fr', 'flag': '🇫🇷'},
      {'name': 'Deutsch', 'code': 'de', 'flag': '🇩🇪'},
      {'name': 'Italiano', 'code': 'it', 'flag': '🇮🇹'},
      {'name': 'Português', 'code': 'pt', 'flag': '🇵🇹'},
      {'name': 'Русский', 'code': 'ru', 'flag': '🇷🇺'},
      {'name': '日本語', 'code': 'ja', 'flag': '🇯🇵'},
      {'name': '中文', 'code': 'zh', 'flag': '🇨🇳'},
      {'name': 'العربية', 'code': 'ar', 'flag': '🇸🇦'},
    ];

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        title: Text(
          loc?.translate('language') ?? 'Language',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        itemCount: languages.length,
        itemBuilder: (context, index) {
          final lang = languages[index];
          final isSelected = settings.locale.languageCode == lang['code'];

          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: isSelected
                  ? LumoDesign.primary.withValues(alpha: 0.08)
                  : theme.cardColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isSelected
                    ? LumoDesign.primary
                    : theme.dividerColor.withValues(alpha: 0.05),
                width: isSelected ? 2 : 1,
              ),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 4,
              ),
              leading: Text(
                lang['flag']!,
                style: const TextStyle(fontSize: 24),
              ),
              title: Text(
                lang['name']!,
                style: TextStyle(
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  fontSize: 16,
                ),
              ),
              trailing: isSelected
                  ? const Icon(
                      Icons.check_circle_rounded,
                      color: LumoDesign.primary,
                    )
                  : null,
              onTap: () {
                // Instant update
                settings.setLocale(lang['code']!);
                // Feedback
                ScaffoldMessenger.of(context).clearSnackBars();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(loc?.translate('save_success') ?? 'Success!'),
                    duration: const Duration(seconds: 1),
                    backgroundColor: LumoDesign.primary,
                    behavior: SnackBarBehavior.floating,
                    width: 200,
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
