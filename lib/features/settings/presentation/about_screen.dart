import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:go_router/go_router.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  PackageInfo? _packageInfo;

  @override
  void initState() {
    super.initState();
    _loadPackageInfo();
  }

  Future<void> _loadPackageInfo() async {
    final info = await PackageInfo.fromPlatform();
    setState(() {
      _packageInfo = info;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('About LUMO'),
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // App Icon
          Center(
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.chat_bubble_outline,
                size: 50,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 24),

          // App Name & Version
          Text(
            'LUMO',
            style: Theme.of(context).textTheme.headlineMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Version ${_packageInfo?.version ?? "..."} (${_packageInfo?.buildNumber ?? "..."})',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey,
                ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Freedom-First Social Platform',
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),

          // Legal Links
          _buildSection(
            context,
            title: 'Legal',
            children: [
              _buildListTile(
                context,
                icon: Icons.privacy_tip_outlined,
                title: 'Privacy Policy',
                onTap: () => context.push('/privacy'),
              ),
              _buildListTile(
                context,
                icon: Icons.description_outlined,
                title: 'Terms of Service',
                onTap: () => context.push('/terms'),
              ),
              _buildListTile(
                context,
                icon: Icons.code,
                title: 'Open Source Licenses',
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: 'LUMO',
                  applicationVersion: _packageInfo?.version ?? '...',
                  applicationIcon: const Icon(Icons.chat_bubble_outline),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Contact
          _buildSection(
            context,
            title: 'Contact',
            children: [
              _buildListTile(
                context,
                icon: Icons.email_outlined,
                title: 'Email Support',
                subtitle: 'support@lumo.app',
                onTap: () {
                  // Launch email
                },
              ),
              _buildListTile(
                context,
                icon: Icons.bug_report_outlined,
                title: 'Report a Bug',
                onTap: () {
                  // Open bug report form
                },
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Credits
          _buildSection(
            context,
            title: 'Credits',
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Built with Flutter\n'
                  'Powered by Appwrite\n'
                  'AI by llama.cpp\n\n'
                  '© 2025 LUMO Team',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey,
                      ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSection(
    BuildContext context, {
    required String title,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: Theme.of(context).primaryColor,
                  fontWeight: FontWeight.bold,
                ),
          ),
        ),
        Card(
          margin: EdgeInsets.zero,
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildListTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: subtitle != null ? Text(subtitle) : null,
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}
