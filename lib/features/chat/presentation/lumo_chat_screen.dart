import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/lumo_design_system.dart';
import '../../../core/localization/app_localizations.dart';
import 'chat_room_screen.dart';

class LumoChatScreen extends StatefulWidget {
  const LumoChatScreen({super.key});

  @override
  State<LumoChatScreen> createState() => _LumoChatScreenState();
}

class _LumoChatScreenState extends State<LumoChatScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _navigateToChat(String name) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (context) => ChatRoomScreen(userName: name),
      ),
    );
  }

  void _showNewMessageSheet() {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: theme.scaffoldBackgroundColor,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            _chatActionTile(
              context,
              Icons.person_add_alt_1_rounded,
              loc?.translate('new_direct_message') ?? "New Direct Message",
              onTap: () {
                Navigator.pop(context);
                _showUserSelectionSheet(
                  loc?.translate('start_conversation') ?? "Start Conversation",
                );
              },
            ),
            _chatActionTile(
              context,
              Icons.groups_rounded,
              loc?.translate('create_new_group') ?? "Create New Group",
              onTap: () {
                Navigator.pop(context);
                _showCreateSetupSheet(
                  loc?.translate('setup_group_name') ?? "Setup Group Name",
                );
              },
            ),
            _chatActionTile(
              context,
              Icons.forum_rounded,
              loc?.translate('create_new_channel') ?? "Create New Channel",
              onTap: () {
                Navigator.pop(context);
                _showCreateSetupSheet(
                  loc?.translate('setup_channel_name') ?? "Setup Channel Name",
                );
              },
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  void _showUserSelectionSheet(String title) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: theme.scaffoldBackgroundColor,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              title,
              style: GoogleFonts.outfit(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: theme.textTheme.titleLarge?.color,
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              decoration: InputDecoration(
                hintText: loc?.translate('search_users') ?? "Search users...",
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: theme.dividerColor.withValues(alpha: 0.1),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: ListView.builder(
                itemCount: 10,
                itemBuilder: (context, index) {
                  final name =
                      "${loc?.translate('chat') ?? "User"} ${index + 1}";
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: LumoDesign.primary.withValues(
                        alpha: 0.2,
                      ),
                      child: Text(
                        name[0],
                        style: const TextStyle(color: LumoDesign.primary),
                      ),
                    ),
                    title: Text(
                      name,
                      style: TextStyle(color: theme.textTheme.bodyLarge?.color),
                    ),
                    subtitle: Text(
                      "@username_${index + 1}",
                      style: TextStyle(
                        color: theme.textTheme.bodyMedium?.color?.withValues(
                          alpha: 0.5,
                        ),
                      ),
                    ),
                    onTap: () {
                      Navigator.pop(context);
                      _navigateToChat(name);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showCreateSetupSheet(String label) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context);
    final controller = TextEditingController();
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: theme.scaffoldBackgroundColor,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 20,
          right: 20,
          top: 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: GoogleFonts.outfit(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: theme.textTheme.titleLarge?.color,
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: controller,
              autofocus: true,
              style: TextStyle(color: theme.textTheme.bodyLarge?.color),
              decoration: InputDecoration(
                labelText: label,
                hintText: loc?.translate('enter_name') ?? "Enter name...",
                filled: true,
                fillColor: theme.dividerColor.withValues(alpha: 0.1),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: LumoDesign.primary,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                onPressed: () {
                  if (controller.text.isNotEmpty) {
                    Navigator.pop(context);
                    _navigateToChat(controller.text);
                  }
                },
                child: Text(
                  loc?.translate('continue') ?? "Continue",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 20,
                    backgroundColor: LumoDesign.primary,
                    child: Icon(Icons.person, color: Colors.white),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    loc?.translate('chats') ?? "Chats",
                    style: GoogleFonts.outfit(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      color: theme.textTheme.titleLarge?.color,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: Icon(Icons.camera_alt, color: theme.iconTheme.color),
                    onPressed: () {
                      showModalBottomSheet<void>(
                        context: context,
                        backgroundColor: theme.scaffoldBackgroundColor,
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(20),
                          ),
                        ),
                        builder: (context) => Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const SizedBox(height: 12),
                            Container(
                              width: 40,
                              height: 4,
                              decoration: BoxDecoration(
                                color: Colors.white24,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                            const SizedBox(height: 20),
                            _chatActionTile(
                              context,
                              Icons.camera_rounded,
                              loc?.translate('capture_memory') ??
                                  "Capture Memory",
                            ),
                            _chatActionTile(
                              context,
                              Icons.photo_library_rounded,
                              loc?.translate('choose_gallery') ??
                                  "Choose from Gallery",
                            ),
                            const SizedBox(height: 30),
                          ],
                        ),
                      );
                    },
                  ),
                  IconButton(
                    icon: Icon(Icons.edit_square, color: theme.iconTheme.color),
                    onPressed: _showNewMessageSheet,
                  ),
                ],
              ),
            ),

            // Search Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: theme.dividerColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(25),
                ),
                child: TextField(
                  controller: _searchController,
                  style: TextStyle(color: theme.textTheme.bodyLarge?.color),
                  decoration: InputDecoration(
                    hintText: loc?.translate('search') ?? "Search",
                    hintStyle: TextStyle(
                      color: theme.textTheme.bodyMedium?.color?.withValues(
                        alpha: 0.5,
                      ),
                    ),
                    border: InputBorder.none,
                    icon: Icon(
                      Icons.search,
                      color: theme.iconTheme.color?.withValues(alpha: 0.5),
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Tabs
            TabBar(
              controller: _tabController,
              indicatorColor: LumoDesign.primary,
              labelColor: LumoDesign.primary,
              unselectedLabelColor: theme.textTheme.bodyMedium?.color
                  ?.withValues(alpha: 0.5),
              labelStyle: GoogleFonts.inter(
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
              tabs: [
                Tab(text: loc?.translate('all_caps') ?? "ALL"),
                Tab(text: loc?.translate('friends_caps') ?? "FRIENDS"),
                Tab(text: loc?.translate('groups_caps') ?? "GROUPS"),
              ],
            ),

            // Chat List
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildChatList(),
                  _buildChatList(),
                  _buildChatList(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChatList() {
    final loc = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return ListView.builder(
      itemCount: 20,
      itemBuilder: (context, index) {
        final hasStory = index % 3 == 0;
        final isOnline = index % 2 == 0;
        final unreadCount = index % 4 == 0 ? index + 1 : 0;
        final name = "${loc?.translate('chat') ?? "User"} ${index + 1}";

        return ListTile(
          leading: Stack(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: hasStory
                      ? const LinearGradient(
                          colors: [
                            Color(0xFFFD1D1D),
                            Color(0xFFE1306C),
                            Color(0xFFC13584),
                          ],
                        )
                      : null,
                  border: hasStory
                      ? Border.all(
                          color: theme.scaffoldBackgroundColor,
                          width: 3,
                        )
                      : null,
                ),
                child: CircleAvatar(
                  radius: hasStory ? 25 : 28,
                  backgroundColor: LumoDesign.primary.withValues(alpha: 0.3),
                  child: Text(
                    String.fromCharCode(65 + index),
                    style: TextStyle(
                      color: theme.textTheme.bodyLarge?.color,
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                ),
              ),
              if (isOnline)
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      color: Colors.green,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: theme.scaffoldBackgroundColor,
                        width: 2,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          title: Row(
            children: [
              Expanded(
                child: Text(
                  name,
                  style: TextStyle(
                    color: theme.textTheme.bodyLarge?.color,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              Text(
                "${index + 1}m",
                style: TextStyle(
                  color: theme.textTheme.bodyMedium?.color?.withValues(
                    alpha: 0.4,
                  ),
                  fontSize: 12,
                ),
              ),
            ],
          ),
          subtitle: Row(
            children: [
              if (index % 5 == 0)
                Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: Icon(
                    Icons.photo_camera,
                    size: 14,
                    color: theme.iconTheme.color?.withValues(alpha: 0.5),
                  ),
                ),
              Expanded(
                child: Text(
                  index % 5 == 0
                      ? loc?.translate('sent_a_photo') ?? "Sent a photo"
                      : "Hey! Check out this amazing LUMO AI creation...",
                  style: TextStyle(
                    color: unreadCount > 0
                        ? theme.textTheme.bodyLarge?.color
                        : theme.textTheme.bodyMedium?.color?.withValues(
                            alpha: 0.6,
                          ),
                    fontSize: 14,
                    fontWeight: unreadCount > 0
                        ? FontWeight.w600
                        : FontWeight.normal,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          trailing: unreadCount > 0
              ? Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                    color: LumoDesign.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    "$unreadCount",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                )
              : null,
          onTap: () => _navigateToChat(name),
        );
      },
    );
  }

  Widget _chatActionTile(
    BuildContext context,
    IconData icon,
    String title, {
    VoidCallback? onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: LumoDesign.primary),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
      ),
      onTap: onTap ?? () => Navigator.pop(context),
    );
  }
}
