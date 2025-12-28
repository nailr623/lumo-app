import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../core/providers/feed_provider.dart';
import '../../../core/theme/lumo_design_system.dart';

class SocialFeedScreen extends StatefulWidget {
  const SocialFeedScreen({super.key});

  @override
  State<SocialFeedScreen> createState() => _SocialFeedScreenState();
}

class _SocialFeedScreenState extends State<SocialFeedScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Consumer<FeedProvider>(
        builder: (context, feedProvider, child) {
          final items = feedProvider.items;

          return Stack(
            children: [
              // Main Feed (TikTok/Reels Style)
              if (items.isEmpty)
                _buildEmptyFeed(context)
              else
                PageView.builder(
                  controller: _pageController,
                  scrollDirection: Axis.vertical,
                  itemCount: items.length,
                  onPageChanged: (index) => setState(() => _currentPage = index),
                  itemBuilder: (context, index) {
                    return _buildFeedItem(context, items[index], feedProvider);
                  },
                ),

              // Top Bar
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: _buildTopBar(context),
              ),

              // Stories (only on first page)
              if (_currentPage == 0)
                Positioned(
                  top: 100,
                  left: 0,
                  right: 0,
                  child: SizedBox(
                    height: 100,
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      scrollDirection: Axis.horizontal,
                      itemCount: 8,
                      itemBuilder: (context, index) {
                        if (index == 0) return _buildMyStory(context);
                        return _buildUserStory(index);
                      },
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 10,
        left: 20,
        right: 20,
        bottom: 10,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.black.withValues(alpha: 0.8),
            Colors.transparent,
          ],
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            "LUMO",
            style: GoogleFonts.outfit(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: 3,
            ),
          ),
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_outlined, color: Colors.white, size: 28),
                onPressed: () => _showNotifications(context),
              ),
              IconButton(
                icon: const Icon(Icons.search, color: Colors.white, size: 28),
                onPressed: () => _showSearch(context),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyFeed(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.photo_library_outlined,
            size: 80,
            color: Colors.white.withValues(alpha: 0.2),
          ),
          const SizedBox(height: 24),
          Text(
            "Your feed is empty",
            style: GoogleFonts.outfit(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Create something amazing with AI Studio!",
            style: GoogleFonts.inter(color: Colors.white54, fontSize: 14),
          ),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: () => context.push('/studio'),
            icon: const Icon(Icons.auto_awesome),
            label: const Text("Open AI Studio"),
            style: ElevatedButton.styleFrom(
              backgroundColor: LumoDesign.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMyStory(BuildContext context) {
    return GestureDetector(
      onTap: () => _createStory(context),
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white24, width: 2),
            ),
            child: const CircleAvatar(
              radius: 28,
              backgroundColor: Color(0xFF333333),
              child: Icon(Icons.add, color: Colors.white),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            "Your Story",
            style: GoogleFonts.inter(color: Colors.white, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _buildUserStory(int index) {
    return GestureDetector(
      onTap: () => _viewStory(index),
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.all(2),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [LumoDesign.primary, Color(0xFFFF0080)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: CircleAvatar(
              radius: 28,
              backgroundColor: Colors.black,
              child: CircleAvatar(
                radius: 26,
                backgroundImage: NetworkImage(
                  'https://i.pravatar.cc/150?img=$index',
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            "User $index",
            style: GoogleFonts.inter(color: Colors.white, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _buildFeedItem(BuildContext context, FeedItem item, FeedProvider provider) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Content
        GestureDetector(
          onDoubleTap: () {
            provider.toggleLike(item.id);
            _showLikeAnimation(context);
          },
          child: CachedNetworkImage(
            imageUrl: item.contentUrl ?? 'https://picsum.photos/800/1600?random=${item.id}',
            fit: BoxFit.cover,
            placeholder: (context, url) => Container(
              color: Colors.black,
              child: const Center(
                child: CircularProgressIndicator(color: LumoDesign.primary),
              ),
            ),
            errorWidget: (context, url, error) => Container(
              color: Colors.black,
              child: const Center(
                child: Icon(Icons.broken_image, color: Colors.white24, size: 64),
              ),
            ),
          ),
        ),

        // Gradient Overlay
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withValues(alpha: 0.3),
                Colors.transparent,
                Colors.transparent,
                Colors.black.withValues(alpha: 0.7),
              ],
              stops: const [0.0, 0.2, 0.6, 1.0],
            ),
          ),
        ),

        // Right Side Actions
        Positioned(
          right: 12,
          bottom: 100,
          child: Column(
            children: [
              _buildActionButton(
                icon: item.isLiked ? Icons.favorite : Icons.favorite_border,
                label: '${item.likes}',
                color: item.isLiked ? Colors.redAccent : Colors.white,
                onTap: () => provider.toggleLike(item.id),
              ),
              const SizedBox(height: 20),
              _buildActionButton(
                icon: Icons.chat_bubble_outline,
                label: '${item.comments}',
                color: Colors.white,
                onTap: () => _showComments(context, item),
              ),
              const SizedBox(height: 20),
              _buildActionButton(
                icon: Icons.share_outlined,
                label: 'Share',
                color: Colors.white,
                onTap: () => _sharePost(context, item),
              ),
              const SizedBox(height: 20),
              _buildActionButton(
                icon: Icons.bookmark_border,
                label: 'Save',
                color: Colors.white,
                onTap: () => _savePost(context, item),
              ),
              const SizedBox(height: 20),
              _buildProfileAvatar(item),
            ],
          ),
        ),

        // Bottom Info
        Positioned(
          left: 16,
          right: 80,
          bottom: 100,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    "@${item.username}",
                    style: GoogleFonts.outfit(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () => _followUser(context, item.username),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.white),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        'Follow',
                        style: GoogleFonts.inter(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                item.caption,
                style: GoogleFonts.inter(color: Colors.white, fontSize: 14),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.auto_awesome, color: LumoDesign.primary, size: 14),
                  const SizedBox(width: 4),
                  Text(
                    "AI Generated • LUMO Studio",
                    style: GoogleFonts.inter(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 4),
          Text(
            label,
            style: GoogleFonts.inter(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileAvatar(FeedItem item) {
    return GestureDetector(
      onTap: () => _viewProfile(item.userId),
      child: Container(
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: LumoDesign.primary, width: 2),
        ),
        child: CircleAvatar(
          radius: 20,
          backgroundColor: Colors.white12,
          backgroundImage: item.userAvatar != null ? NetworkImage(item.userAvatar!) : null,
          child: item.userAvatar == null
              ? const Icon(Icons.person, color: Colors.white54, size: 20)
              : null,
        ),
      ),
    )
        .animate(onPlay: (c) => c.repeat())
        .rotate(duration: 8.seconds, curve: Curves.linear);
  }

  void _showNotifications(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1A1A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'NOTIFICATIONS',
              style: GoogleFonts.outfit(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 24),
            const Icon(Icons.notifications_none, size: 64, color: Colors.white24),
            const SizedBox(height: 16),
            Text(
              'No new notifications',
              style: GoogleFonts.inter(color: Colors.white54),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  void _showSearch(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1A1A),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                autofocus: true,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Search users, tags, content...',
                  hintStyle: const TextStyle(color: Colors.white38),
                  prefixIcon: const Icon(Icons.search, color: Colors.white54),
                  filled: true,
                  fillColor: Colors.white.withValues(alpha: 0.05),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  void _createStory(BuildContext context) {
    context.push('/studio');
  }

  void _viewStory(int index) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Viewing User $index\'s story'),
        backgroundColor: LumoDesign.primary,
      ),
    );
  }

  void _showLikeAnimation(BuildContext context) {
    // Could add a heart animation overlay here
  }

  void _showComments(BuildContext context, FeedItem item) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1A1A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        height: 400,
        child: Column(
          children: [
            Text(
              'COMMENTS',
              style: GoogleFonts.outfit(
                fontSize: 16,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Center(
                child: Text(
                  'No comments yet.\nBe the first to comment!',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(color: Colors.white54),
                ),
              ),
            ),
            TextField(
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Add a comment...',
                hintStyle: const TextStyle(color: Colors.white38),
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.05),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.send, color: LumoDesign.primary),
                  onPressed: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Comment posted!'),
                        backgroundColor: LumoDesign.primary,
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _sharePost(BuildContext context, FeedItem item) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Share link copied!'),
        backgroundColor: LumoDesign.primary,
      ),
    );
  }

  void _savePost(BuildContext context, FeedItem item) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Post saved to collection!'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _followUser(BuildContext context, String username) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Following @$username'),
        backgroundColor: LumoDesign.primary,
      ),
    );
  }

  void _viewProfile(String userId) {
    // Navigate to user profile
  }
}
