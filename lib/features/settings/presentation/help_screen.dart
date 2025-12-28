import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/localization/app_localizations.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  Future<bool> _launchURL(String url) async {
    try {
      final uri = Uri.parse(url);
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      debugPrint('Error launching URL: $e');
      return false;
    }
  }

  Future<bool> _sendEmail(String email) async {
    try {
      final uri = Uri(scheme: 'mailto', path: email);
      return await launchUrl(uri);
    } catch (e) {
      debugPrint('Error launching email: $e');
      return false;
    }
  }

  Future<bool> _makePhoneCall(String phoneNumber) async {
    try {
      final uri = Uri(scheme: 'tel', path: phoneNumber);
      return await launchUrl(uri);
    } catch (e) {
      debugPrint('Error launching phone dialer: $e');
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.helpTitle)),
      body: ListView(
        children: [
          // FAQ Section
          _buildSectionTitle(context, l10n.helpFAQ),
          _buildFAQItem(context, l10n.helpFAQQuestion1, l10n.helpFAQAnswer1),
          _buildFAQItem(context, l10n.helpFAQQuestion2, l10n.helpFAQAnswer2),
          _buildFAQItem(context, l10n.helpFAQQuestion3, l10n.helpFAQAnswer3),
          _buildFAQItem(context, l10n.helpFAQQuestion4, l10n.helpFAQAnswer4),
          _buildFAQItem(context, l10n.helpFAQQuestion5, l10n.helpFAQAnswer5),

          const Divider(height: 32),

          // Contact Section
          _buildSectionTitle(context, l10n.helpContact),
          ListTile(
            leading: const Icon(Icons.email_outlined),
            title: Text(l10n.helpEmailUs),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              final success = await _sendEmail('support@lumo.app');
              if (!success && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Could not open email app')),
                );
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.phone_outlined),
            title: Text(l10n.helpCallUs),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              final success = await _makePhoneCall('+18005866277');
              if (!success && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Could not open phone dialer')),
                );
              }
            },
          ),

          const Divider(height: 32),

          // Resources Section
          _buildSectionTitle(context, 'Resources'),
          ListTile(
            leading: const Icon(Icons.bug_report_outlined),
            title: Text(l10n.helpReportBug),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              // TODO: Navigate to bug report form
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Bug report form coming soon!')),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.lightbulb_outline),
            title: Text(l10n.helpFeatureRequest),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              // TODO: Navigate to feature request form
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Feature request form coming soon!'),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.book_outlined),
            title: Text(l10n.helpDocumentation),
            trailing: const Icon(Icons.open_in_new),
            onTap: () async {
              final success = await _launchURL('https://docs.lumo.app');
              if (!success && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Could not open documentation')),
                );
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.forum_outlined),
            title: Text(l10n.helpCommunity),
            trailing: const Icon(Icons.open_in_new),
            onTap: () async {
              final success = await _launchURL('https://community.lumo.app');
              if (!success && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Could not open community page'),
                  ),
                );
              }
            },
          ),

          const SizedBox(height: 32),

          // App Info
          Center(
            child: Column(
              children: [
                Icon(
                  Icons.help_outline,
                  size: 64,
                  color: theme.colorScheme.primary.withValues(alpha: 0.5),
                ),
                const SizedBox(height: 16),
                Text(
                  'Lumo Chat',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Version 2.0.0-alpha.1',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }

  Widget _buildFAQItem(BuildContext context, String question, String answer) {
    return ExpansionTile(
      title: Text(
        question,
        style: const TextStyle(fontWeight: FontWeight.w500),
      ),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Text(
            answer,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}
