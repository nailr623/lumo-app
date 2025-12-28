import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/lumo_design_system.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/settings_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text(
          'PROFILE',
          style: GoogleFonts.outfit(
            fontWeight: FontWeight.w900,
            letterSpacing: 2,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.white),
            onPressed: () => _showSettingsBottomSheet(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 20),
            // Profile Avatar
            Stack(
              children: [
                CircleAvatar(
                  radius: 60,
                  backgroundColor: LumoDesign.primary,
                  backgroundImage: user?.avatarUrl != null
                      ? NetworkImage(user!.avatarUrl!)
                      : null,
                  child: user?.avatarUrl == null
                      ? const Icon(Icons.person, size: 60, color: Colors.white)
                      : null,
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: GestureDetector(
                    onTap: () => _editAvatar(context),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: LumoDesign.primary,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.black, width: 3),
                      ),
                      child: const Icon(
                        Icons.camera_alt,
                        size: 18,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Username
            Text(
              user?.username ?? 'LUMO USER',
              style: GoogleFonts.outfit(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '@${user?.username ?? 'lumo_user'}',
              style: GoogleFonts.inter(fontSize: 14, color: Colors.white54),
            ),
            const SizedBox(height: 4),
            // User ID - Only shown on profile
            GestureDetector(
              onTap: () {
                if (user?.id != null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('User ID copied: ${user!.id}'),
                      backgroundColor: LumoDesign.primary,
                    ),
                  );
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.fingerprint,
                      size: 14,
                      color: Colors.white38,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'ID: ${user?.id ?? 'N/A'}',
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        color: Colors.white38,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Bio
            if (user?.bio != null && user!.bio!.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                user.bio!,
                style: GoogleFonts.inter(fontSize: 14, color: Colors.white70),
                textAlign: TextAlign.center,
              ),
            ],

            const SizedBox(height: 32),

            // Stats Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildStatItem('Posts', '0'),
                _buildStatItem('Friends', '0'),
                _buildStatItem('Likes', '0'),
              ],
            ),

            const SizedBox(height: 32),

            // Info Cards
            _buildInfoCard('AI Credits', '100', Icons.auto_awesome),
            const SizedBox(height: 12),
            _buildInfoCard('Membership', 'FREE', Icons.card_membership),
            const SizedBox(height: 12),
            _buildInfoCard('Account Status', 'Active', Icons.verified_user),

            const SizedBox(height: 32),

            // Action Buttons
            _buildActionButton(
              context,
              'Edit Profile',
              Icons.edit,
              () => context.push('/profile/edit'),
            ),
            const SizedBox(height: 12),
            _buildActionButton(
              context,
              'Privacy & Security',
              Icons.security,
              () => context.push('/profile/settings/Neuro Privacy'),
            ),
            const SizedBox(height: 12),
            _buildActionButton(
              context,
              'Help & Support',
              Icons.help_outline,
              () => context.push('/help'),
            ),
            const SizedBox(height: 12),
            _buildActionButton(
              context,
              'About LUMO',
              Icons.info_outline,
              () => context.push('/about'),
            ),

            const SizedBox(height: 32),

            // Logout Button
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _handleLogout(context),
                icon: const Icon(Icons.logout, color: Colors.redAccent),
                label: Text(
                  'LOGOUT',
                  style: GoogleFonts.outfit(
                    fontWeight: FontWeight.bold,
                    color: Colors.redAccent,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  side: const BorderSide(color: Colors.redAccent),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.outfit(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: GoogleFonts.inter(fontSize: 12, color: Colors.white54),
        ),
      ],
    );
  }

  Widget _buildInfoCard(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Row(
        children: [
          Icon(icon, color: LumoDesign.primary, size: 24),
          const SizedBox(width: 16),
          Text(
            label,
            style: GoogleFonts.inter(color: Colors.white54, fontSize: 14),
          ),
          const Spacer(),
          Text(
            value,
            style: GoogleFonts.outfit(
              color: LumoDesign.primary,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(
    BuildContext context,
    String label,
    IconData icon,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white70, size: 24),
            const SizedBox(width: 16),
            Text(
              label,
              style: GoogleFonts.inter(color: Colors.white, fontSize: 14),
            ),
            const Spacer(),
            const Icon(Icons.chevron_right, color: Colors.white38),
          ],
        ),
      ),
    );
  }

  void _showSettingsBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1A1A),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => const _SettingsBottomSheet(),
    );
  }

  void _editAvatar(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Avatar editing coming soon!'),
        backgroundColor: LumoDesign.primary,
      ),
    );
  }

  void _handleLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        title: Text(
          'Logout',
          style: GoogleFonts.outfit(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          'Are you sure you want to logout?',
          style: GoogleFonts.inter(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<AuthProvider>().logout();
              context.go('/login');
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}

class _SettingsBottomSheet extends StatefulWidget {
  const _SettingsBottomSheet();

  @override
  State<_SettingsBottomSheet> createState() => _SettingsBottomSheetState();
}

class _SettingsBottomSheetState extends State<_SettingsBottomSheet> {
  bool _notificationsEnabled = true;
  bool _soundEnabled = true;
  bool _vibrationEnabled = true;
  bool _showOnlineStatus = true;
  bool _allowMessages = true;
  bool _aiSuggestions = true;
  bool _offlineAI = false;

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();

    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) => Container(
        padding: const EdgeInsets.all(24),
        child: ListView(
          controller: scrollController,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'SETTINGS',
              style: GoogleFonts.outfit(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 24),

            // Theme Selection
            _buildSectionTitle('APPEARANCE'),
            const SizedBox(height: 12),
            Row(
              children: [
                _buildThemeOption(
                  context,
                  'System',
                  ThemeMode.system,
                  settings,
                ),
                const SizedBox(width: 12),
                _buildThemeOption(context, 'Dark', ThemeMode.dark, settings),
                const SizedBox(width: 12),
                _buildThemeOption(context, 'Light', ThemeMode.light, settings),
              ],
            ),
            const SizedBox(height: 24),

            // Language Selection
            _buildSectionTitle('LANGUAGE'),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildLangOption(context, 'English', 'en', settings),
                _buildLangOption(context, 'Türkçe', 'tr', settings),
                _buildLangOption(context, 'Español', 'es', settings),
                _buildLangOption(context, 'Français', 'fr', settings),
                _buildLangOption(context, 'Deutsch', 'de', settings),
                _buildLangOption(context, '日本語', 'ja', settings),
                _buildLangOption(context, '中文', 'zh', settings),
                _buildLangOption(context, 'العربية', 'ar', settings),
              ],
            ),
            const SizedBox(height: 24),

            // Notifications
            _buildSectionTitle('NOTIFICATIONS'),
            const SizedBox(height: 12),
            _buildSwitchTile(
              'Push Notifications',
              'Receive notifications for messages and updates',
              Icons.notifications_active,
              _notificationsEnabled,
              (val) => setState(() => _notificationsEnabled = val),
            ),
            _buildSwitchTile(
              'Sound',
              'Play sound for notifications',
              Icons.volume_up,
              _soundEnabled,
              (val) => setState(() => _soundEnabled = val),
            ),
            _buildSwitchTile(
              'Vibration',
              'Vibrate for notifications',
              Icons.vibration,
              _vibrationEnabled,
              (val) => setState(() => _vibrationEnabled = val),
            ),
            const SizedBox(height: 24),

            // Privacy
            _buildSectionTitle('PRIVACY'),
            const SizedBox(height: 12),
            _buildSwitchTile(
              'Show Online Status',
              'Let others see when you\'re online',
              Icons.circle,
              _showOnlineStatus,
              (val) => setState(() => _showOnlineStatus = val),
            ),
            _buildSwitchTile(
              'Allow Messages',
              'Receive messages from non-friends',
              Icons.message,
              _allowMessages,
              (val) => setState(() => _allowMessages = val),
            ),
            const SizedBox(height: 24),

            // AI Preferences
            _buildSectionTitle('AI PREFERENCES'),
            const SizedBox(height: 12),
            _buildSwitchTile(
              'AI Suggestions',
              'Get smart suggestions while chatting',
              Icons.auto_awesome,
              _aiSuggestions,
              (val) => setState(() => _aiSuggestions = val),
            ),
            _buildSwitchTile(
              'Offline AI Mode',
              'Use local AI when offline (uses more storage)',
              Icons.offline_bolt,
              _offlineAI,
              (val) {
                setState(() => _offlineAI = val);
                settings.toggleOfflineAI(val);
              },
            ),
            const SizedBox(height: 24),

            // Account & Security
            _buildSectionTitle('ACCOUNT & SECURITY'),
            const SizedBox(height: 12),
            _buildActionTile(
              'Change Password',
              Icons.lock,
              () => _showChangePasswordDialog(context),
            ),
            _buildActionTile(
              'Two-Factor Authentication',
              Icons.security,
              () => _show2FADialog(context),
            ),
            _buildActionTile(
              'Blocked Users',
              Icons.block,
              () => _showBlockedUsersDialog(context),
            ),
            _buildActionTile(
              'Download My Data',
              Icons.download,
              () => _downloadData(context),
            ),
            const SizedBox(height: 24),

            // Legal
            _buildSectionTitle('LEGAL'),
            const SizedBox(height: 12),
            _buildActionTile('Privacy Policy', Icons.privacy_tip, () {
              Navigator.pop(context);
              context.push('/privacy');
            }),
            _buildActionTile('Terms of Service', Icons.description, () {
              Navigator.pop(context);
              context.push('/terms');
            }),
            _buildActionTile('About LUMO', Icons.info, () {
              Navigator.pop(context);
              context.push('/about');
            }),
            const SizedBox(height: 24),

            // Danger Zone
            _buildSectionTitle('DANGER ZONE', color: Colors.redAccent),
            const SizedBox(height: 12),
            _buildActionTile(
              'Clear Cache',
              Icons.cleaning_services,
              () => _clearCache(context),
              color: Colors.orange,
            ),
            _buildActionTile(
              'Delete Account',
              Icons.delete_forever,
              () => _showDeleteAccountDialog(context),
              color: Colors.redAccent,
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, {Color? color}) {
    return Text(
      title,
      style: GoogleFonts.outfit(
        fontSize: 12,
        fontWeight: FontWeight.bold,
        color: color ?? LumoDesign.primary,
        letterSpacing: 1,
      ),
    );
  }

  Widget _buildSwitchTile(
    String title,
    String subtitle,
    IconData icon,
    bool value,
    Function(bool) onChanged,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white54, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.inter(color: Colors.white, fontSize: 14),
                ),
                Text(
                  subtitle,
                  style: GoogleFonts.inter(color: Colors.white38, fontSize: 11),
                ),
              ],
            ),
          ),
          Switch.adaptive(
            value: value,
            onChanged: onChanged,
            activeTrackColor: LumoDesign.primary,
            activeThumbColor: Colors.white,
          ),
        ],
      ),
    );
  }

  Widget _buildActionTile(
    String title,
    IconData icon,
    VoidCallback onTap, {
    Color? color,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.03),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: color ?? Colors.white54, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.inter(
                  color: color ?? Colors.white,
                  fontSize: 14,
                ),
              ),
            ),
            Icon(Icons.chevron_right, color: color ?? Colors.white38, size: 20),
          ],
        ),
      ),
    );
  }

  void _showChangePasswordDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        title: Text(
          'Change Password',
          style: GoogleFonts.outfit(color: Colors.white),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              obscureText: true,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Current Password',
                hintStyle: const TextStyle(color: Colors.white38),
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.05),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              obscureText: true,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'New Password',
                hintStyle: const TextStyle(color: Colors.white38),
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.05),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Password updated!'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: LumoDesign.primary,
            ),
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  void _show2FADialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        title: Text(
          'Two-Factor Authentication',
          style: GoogleFonts.outfit(color: Colors.white),
        ),
        content: Text(
          '2FA adds an extra layer of security to your account. Enable it to protect your account.',
          style: GoogleFonts.inter(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('2FA setup initiated!'),
                  backgroundColor: LumoDesign.primary,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: LumoDesign.primary,
            ),
            child: const Text('Enable'),
          ),
        ],
      ),
    );
  }

  void _showBlockedUsersDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        title: Text(
          'Blocked Users',
          style: GoogleFonts.outfit(color: Colors.white),
        ),
        content: Text(
          'You haven\'t blocked anyone yet.',
          style: GoogleFonts.inter(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _downloadData(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Preparing your data download...'),
        backgroundColor: LumoDesign.primary,
      ),
    );
  }

  void _clearCache(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        title: Text(
          'Clear Cache',
          style: GoogleFonts.outfit(color: Colors.white),
        ),
        content: Text(
          'This will clear all cached data. You may need to re-download some content.',
          style: GoogleFonts.inter(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Cache cleared!'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        title: Text(
          'Delete Account',
          style: GoogleFonts.outfit(color: Colors.redAccent),
        ),
        content: Text(
          'This action is irreversible. All your data will be permanently deleted.',
          style: GoogleFonts.inter(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Account deletion requested'),
                  backgroundColor: Colors.redAccent,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Widget _buildThemeOption(
    BuildContext context,
    String label,
    ThemeMode mode,
    SettingsProvider settings,
  ) {
    final isSelected = settings.themeMode == mode;
    return Expanded(
      child: GestureDetector(
        onTap: () => settings.setThemeMode(mode),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected
                ? LumoDesign.primary
                : Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected
                  ? LumoDesign.primary
                  : Colors.white.withValues(alpha: 0.1),
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              color: isSelected ? Colors.white : Colors.white70,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLangOption(
    BuildContext context,
    String label,
    String code,
    SettingsProvider settings,
  ) {
    final isSelected = settings.locale.languageCode == code;
    return GestureDetector(
      onTap: () => settings.setLocale(code),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? LumoDesign.primary
              : Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? LumoDesign.primary
                : Colors.white.withValues(alpha: 0.1),
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.inter(
            color: isSelected ? Colors.white : Colors.white70,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}
