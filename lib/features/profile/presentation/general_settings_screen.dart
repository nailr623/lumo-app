import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/lumo_design_system.dart';
import '../../../../core/providers/settings_provider.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../../core/services/appwrite_service.dart';

class GeneralSettingsScreen extends StatefulWidget {
  final String category;
  const GeneralSettingsScreen({super.key, required this.category});

  @override
  State<GeneralSettingsScreen> createState() => _GeneralSettingsScreenState();
}

class _GeneralSettingsScreenState extends State<GeneralSettingsScreen> {
  bool _isPinging = false;
  String? _pingResult;

  Future<void> _handlePing() async {
    setState(() {
      _isPinging = true;
      _pingResult = null;
    });

    final success = await AppwriteService().testConnection();

    if (mounted) {
      setState(() {
        _isPinging = false;
        _pingResult = success ? "CONNECTION_ESTABLISHED" : "CONNECTION_FAILED";
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_pingResult!),
          backgroundColor: success ? Colors.green : Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<SettingsProvider>(context);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: LumoColors.background,
      appBar: AppBar(
        title: Text(
          widget.category.toUpperCase(),
          style: const TextStyle(
            fontWeight: FontWeight.w900,
            letterSpacing: 2,
            fontSize: 16,
          ),
        ),
        backgroundColor: LumoColors.background,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        physics: const BouncingScrollPhysics(),
        children: [
          if (widget.category == 'Neuro Privacy')
            ..._privacyItems(settings, l10n),
          if (widget.category == 'Signal Alerts')
            ..._alertItems(settings, l10n),
          if (widget.category == 'Language') ..._languageItems(settings, l10n),
        ],
      ),
    );
  }

  List<Widget> _privacyItems(SettingsProvider settings, AppLocalizations l10n) {
    return [
      _sectionHeader("PRIVACY CONTROLS"),
      _switchTile(
        "GHOST MODE",
        "Hide your presence from the network",
        false,
        (v) {},
      ),
      _switchTile("BIOMETRIC LOCK", "Secure your identity link", true, (v) {}),
      _switchTile(
        "INCOGNITO SYNC",
        "Do not log neural interactions",
        false,
        (v) {},
      ),
      const SizedBox(height: 24),
      _sectionHeader("CLOUD CONNECTIVITY"),
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: LumoColors.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: LumoColors.surfaceHighlight),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "APPWRITE CORE VERIFICATION",
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              "Verify your link to the neural cloud project.",
              style: TextStyle(color: Colors.white38, fontSize: 10),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: _isPinging ? null : _handlePing,
                icon: _isPinging
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.black,
                        ),
                      )
                    : const Icon(Icons.bolt_rounded, size: 18),
                label: Text(_isPinging ? "PINGING..." : "SEND A PING"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: LumoColors.primary,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            if (_pingResult != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Center(
                  child: Text(
                    _pingResult!,
                    style: TextStyle(
                      color: _pingResult == "CONNECTION_ESTABLISHED"
                          ? Colors.greenAccent
                          : Colors.redAccent,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    ];
  }

  List<Widget> _alertItems(SettingsProvider settings, AppLocalizations l10n) {
    return [
      _sectionHeader("ALERT PARAMETERS"),
      _switchTile(
        "NEURAL NOTIFICATIONS",
        "Receive real-time pulses",
        true,
        (v) {},
      ),
      _switchTile(
        "MENTION ALERTS",
        "Notify when tagged in rooms",
        true,
        (v) {},
      ),
    ];
  }

  List<Widget> _languageItems(
    SettingsProvider settings,
    AppLocalizations l10n,
  ) {
    return [
      _sectionHeader(l10n.language.toUpperCase()),
      _langTile("ENGLISH", "en", settings),
      _langTile("TÜRKÇE", "tr", settings),
    ];
  }

  Widget _sectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16, top: 8),
      child: Text(
        title,
        style: const TextStyle(
          color: LumoColors.primary,
          fontSize: 10,
          fontWeight: FontWeight.bold,
          letterSpacing: 2,
        ),
      ),
    );
  }

  Widget _switchTile(
    String title,
    String subtitle,
    bool value,
    void Function(bool) onChanged,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: LumoColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: LumoColors.surfaceHighlight),
      ),
      child: SwitchListTile(
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(color: Colors.white38, fontSize: 10),
        ),
        value: value,
        onChanged: onChanged,
        // ignore: deprecated_member_use
        activeColor: LumoColors.primary,
      ),
    );
  }

  Widget _langTile(String title, String code, SettingsProvider settings) {
    bool isSelected = settings.locale.languageCode == code;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isSelected
            ? LumoColors.primary.withAlpha((255 * 0.05).toInt())
            : LumoColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isSelected ? LumoColors.primary : LumoColors.surfaceHighlight,
        ),
      ),
      child: ListTile(
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        trailing: isSelected
            ? const Icon(Icons.check_circle_rounded, color: LumoColors.primary)
            : null,
        onTap: () => settings.setLocale(code),
      ),
    );
  }
}
