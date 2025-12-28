import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/lumo_design_system.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/providers/profile_provider.dart';
import '../../../core/providers/auth_provider.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _usernameController;
  late final TextEditingController _bioController;
  late final TextEditingController _websiteController;
  late final TextEditingController _emailController;

  @override
  void initState() {
    super.initState();
    final profile = context.read<ProfileProvider>().state.data;

    _nameController = TextEditingController(text: profile?.fullName ?? '');
    _usernameController = TextEditingController(
      text: profile?.username ?? '@username',
    );
    _bioController = TextEditingController(
      text:
          profile?.bio ??
          '🎨 AI Creator | ✨ LUMO User\n💫 Creating amazing content',
    );
    _websiteController = TextEditingController(text: 'lumo.ai');
    _emailController = TextEditingController(text: 'user@lumo.ai');
  }

  Future<void> _saveProfile() async {
    // Show loading
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Saving profile...'),
        duration: Duration(seconds: 1),
      ),
    );

    final auth = context.read<AuthProvider>();
    final profileProvider = context.read<ProfileProvider>();
    final currentProfile = profileProvider.state.data;

    if (currentProfile == null || auth.currentUser == null) return;

    final updatedProfile = currentProfile.copyWith(
      fullName: _nameController.text,
      username: _usernameController.text,
      bio: _bioController.text,
    );

    // 1. Update Collection Profile
    await profileProvider.updateProfile(updatedProfile);

    // 2. Update Auth Account (Account Name/Prefs)
    final success = await auth.updateProfile(
      fullName: _nameController.text,
      username: _usernameController.text,
      bio: _bioController.text,
    );

    if (success && mounted) {
      // 3. Refresh fresh data
      await profileProvider.loadProfile(auth.currentUser!.id);

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile updated successfully!'),
            backgroundColor: LumoDesign.primary,
          ),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to update profile. Please try again.'),
            backgroundColor: LumoDesign.error,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _bioController.dispose();
    _websiteController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.close, color: theme.iconTheme.color),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          loc?.translate('edit_profile') ?? 'Edit Profile',
          style: GoogleFonts.inter(
            color: theme.textTheme.titleLarge?.color,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          TextButton(
            onPressed: _saveProfile,
            child: Text(
              loc?.translate('save') ?? 'Save',
              style: GoogleFonts.inter(
                color: LumoDesign.primary,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Profile Photo
            Stack(
              children: [
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFFFD1D1D),
                        Color(0xFFE1306C),
                        Color(0xFFC13584),
                      ],
                    ),
                    border: Border.all(
                      color: theme.scaffoldBackgroundColor,
                      width: 4,
                    ),
                  ),
                  child: const Center(
                    child: Icon(Icons.person, size: 60, color: Colors.white),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: LumoDesign.primary,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: theme.scaffoldBackgroundColor,
                        width: 3,
                      ),
                    ),
                    child: const Icon(
                      Icons.camera_alt,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),

            _buildTextField(
              context,
              controller: _nameController,
              label: loc?.translate('name') ?? 'Name',
              icon: Icons.person_outline,
            ),
            const SizedBox(height: 20),

            _buildTextField(
              context,
              controller: _usernameController,
              label: loc?.translate('username') ?? 'Username',
              icon: Icons.alternate_email,
            ),
            const SizedBox(height: 20),

            _buildTextField(
              context,
              controller: _bioController,
              label: loc?.translate('bio') ?? 'Bio',
              icon: Icons.description_outlined,
              maxLines: 4,
            ),
            const SizedBox(height: 20),

            _buildTextField(
              context,
              controller: _websiteController,
              label: loc?.translate('website') ?? 'Website',
              icon: Icons.link,
            ),
            const SizedBox(height: 20),

            _buildTextField(
              context,
              controller: _emailController,
              label: loc?.translate('email') ?? 'Email',
              icon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 32),

            // Only Birthday option left
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.dividerColor.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: theme.dividerColor.withValues(alpha: 0.1),
                ),
              ),
              child: Column(
                children: [
                  _buildOptionTile(
                    context,
                    icon: Icons.cake_outlined,
                    title: loc?.translate('birthday') ?? 'Birthday',
                    subtitle: 'January 1, 2000',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(
    BuildContext context, {
    required TextEditingController controller,
    required String label,
    required IconData icon,
    int maxLines = 1,
    TextInputType? keyboardType,
  }) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: theme.dividerColor.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.1)),
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        cursorColor: LumoDesign.primary,
        style: TextStyle(
          color: theme.textTheme.bodyLarge?.color,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(
            color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.6),
            fontSize: 14,
          ),
          floatingLabelStyle: const TextStyle(
            color: LumoDesign.primary,
            fontSize: 14,
          ),
          prefixIcon: Icon(icon, color: LumoDesign.primary, size: 22),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(20),
          filled: false,
        ),
      ),
    );
  }

  Widget _buildOptionTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    final theme = Theme.of(context);
    return ListTile(
      leading: Icon(icon, color: LumoDesign.primary),
      title: Text(
        title,
        style: TextStyle(
          color: theme.textTheme.bodyLarge?.color,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.6),
          fontSize: 14,
        ),
      ),
      trailing: const Icon(Icons.chevron_right, color: Colors.white54),
      onTap: () {},
    );
  }
}
