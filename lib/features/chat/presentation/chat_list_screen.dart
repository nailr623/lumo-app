import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/lumo_design_system.dart';
import '../../../core/services/friend_service.dart';
import '../../../core/providers/auth_provider.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final FriendService _friendService = FriendService();
  final TextEditingController _searchController = TextEditingController();
  
  List<Friend> _friends = [];
  List<FriendRequest> _requests = [];
  List<Friend> _searchResults = [];
  bool _isSearching = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _initializeService();
  }

  Future<void> _initializeService() async {
    final auth = context.read<AuthProvider>();
    if (auth.currentUser != null) {
      await _friendService.initialize(auth.currentUser!.id);
      _loadData();
      _listenToUpdates();
    }
    setState(() => _isLoading = false);
  }

  void _listenToUpdates() {
    _friendService.friends.listen((friends) {
      if (mounted) setState(() => _friends = friends);
    });
    _friendService.friendRequests.listen((requests) {
      if (mounted) setState(() => _requests = requests);
    });
  }

  Future<void> _loadData() async {
    await _friendService.loadFriends();
    await _friendService.loadFriendRequests();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverAppBar(
              backgroundColor: Colors.black,
              pinned: true,
              floating: true,
              centerTitle: false,
              title: Text(
                "MESSAGES",
                style: GoogleFonts.outfit(
                  fontWeight: FontWeight.w900,
                  fontSize: 20,
                  letterSpacing: 2,
                  color: Colors.white,
                ),
              ),
              actions: [
                Container(
                  margin: const EdgeInsets.only(right: 16),
                  child: ElevatedButton.icon(
                    onPressed: () => context.push('/random-video'),
                    icon: const Icon(Icons.bolt, size: 16),
                    label: const Text("MATCH"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: LumoDesign.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      textStyle: GoogleFonts.outfit(fontWeight: FontWeight.bold),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    ),
                  ),
                ),
              ],
              bottom: TabBar(
                controller: _tabController,
                indicatorColor: LumoDesign.primary,
                labelColor: Colors.white,
                unselectedLabelColor: Colors.grey,
                labelStyle: GoogleFonts.outfit(fontWeight: FontWeight.bold),
                tabs: [
                  Tab(text: "FRIENDS (${_friends.length})"),
                  Tab(text: "REQUESTS (${_requests.length})"),
                ],
              ),
            ),
          ];
        },
        body: _isLoading
            ? const Center(child: CircularProgressIndicator(color: LumoDesign.primary))
            : TabBarView(
                controller: _tabController,
                children: [_buildFriendsList(), _buildRequestsList()],
              ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showNewChatDialog(context),
        backgroundColor: LumoDesign.primary,
        child: const Icon(Icons.person_add, color: Colors.white),
      ),
    );
  }

  void _showNewChatDialog(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF1A1A1A),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          child: Container(
            padding: const EdgeInsets.all(24),
            constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.7),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2))),
                const SizedBox(height: 24),
                Text('FIND FRIENDS', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 2)),
                const SizedBox(height: 24),
                TextField(
                  controller: _searchController,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Search by username...',
                    hintStyle: const TextStyle(color: Colors.white38),
                    prefixIcon: const Icon(Icons.search, color: Colors.white54),
                    suffixIcon: _isSearching
                        ? const SizedBox(width: 20, height: 20, child: Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator(strokeWidth: 2, color: LumoDesign.primary)))
                        : IconButton(icon: const Icon(Icons.send, color: LumoDesign.primary), onPressed: () => _searchUsers(setModalState)),
                    filled: true,
                    fillColor: Colors.white.withValues(alpha: 0.05),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                  ),
                  onSubmitted: (_) => _searchUsers(setModalState),
                ),
                const SizedBox(height: 16),
                if (_searchResults.isNotEmpty)
                  Expanded(
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: _searchResults.length,
                      itemBuilder: (context, index) {
                        final user = _searchResults[index];
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.white10,
                            backgroundImage: user.avatarUrl != null ? NetworkImage(user.avatarUrl!) : null,
                            child: user.avatarUrl == null ? Text(user.username[0].toUpperCase(), style: const TextStyle(color: Colors.white70)) : null,
                          ),
                          title: Text(user.username, style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w500)),
                          subtitle: Text(user.isOnline ? 'Online' : 'Offline', style: TextStyle(color: user.isOnline ? Colors.greenAccent : Colors.white38, fontSize: 12)),
                          trailing: ElevatedButton(
                            onPressed: () => _sendFriendRequest(user, setModalState),
                            style: ElevatedButton.styleFrom(backgroundColor: LumoDesign.primary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
                            child: const Text('ADD'),
                          ),
                        );
                      },
                    ),
                  ),
                if (_searchResults.isEmpty && _searchController.text.isNotEmpty && !_isSearching)
                  Padding(
                    padding: const EdgeInsets.all(32),
                    child: Text('No users found', style: GoogleFonts.inter(color: Colors.white38)),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _searchUsers(StateSetter setModalState) async {
    if (_searchController.text.trim().isEmpty) return;
    setModalState(() => _isSearching = true);
    final results = await _friendService.searchUsers(_searchController.text.trim());
    setModalState(() {
      _searchResults = results;
      _isSearching = false;
    });
  }

  Future<void> _sendFriendRequest(Friend user, StateSetter setModalState) async {
    try {
      await _friendService.sendFriendRequest(user.userId, user.username);
      setModalState(() => _searchResults.remove(user));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Friend request sent to ${user.username}!'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to send request'), backgroundColor: Colors.redAccent),
        );
      }
    }
  }

  Widget _buildFriendsList() {
    if (_friends.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.people_outline, size: 64, color: Colors.white.withValues(alpha: 0.2)),
            const SizedBox(height: 16),
            Text('No friends yet', style: GoogleFonts.inter(color: Colors.white54, fontSize: 16)),
            const SizedBox(height: 8),
            Text('Add friends to start chatting!', style: GoogleFonts.inter(color: Colors.white38, fontSize: 14)),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => _showNewChatDialog(context),
              icon: const Icon(Icons.person_add),
              label: const Text('Find Friends'),
              style: ElevatedButton.styleFrom(backgroundColor: LumoDesign.primary),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      color: LumoDesign.primary,
      child: ListView.builder(
        padding: EdgeInsets.zero,
        itemCount: _friends.length,
        itemBuilder: (context, index) => _buildFriendTile(context, _friends[index]),
      ),
    );
  }

  Widget _buildFriendTile(BuildContext context, Friend friend) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      leading: Stack(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: Colors.white10,
            backgroundImage: friend.avatarUrl != null ? NetworkImage(friend.avatarUrl!) : null,
            child: friend.avatarUrl == null ? Text(friend.username[0].toUpperCase(), style: const TextStyle(color: Colors.white70, fontSize: 20)) : null,
          ),
          if (friend.isOnline)
            Positioned(
              bottom: 0, right: 0,
              child: Container(
                width: 14, height: 14,
                decoration: BoxDecoration(color: Colors.greenAccent, shape: BoxShape.circle, border: Border.all(color: Colors.black, width: 2)),
              ),
            ),
        ],
      ),
      title: Text(friend.username, style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w600)),
      subtitle: Text(
        friend.isOnline ? 'Online' : (friend.lastSeen != null ? 'Last seen ${_formatLastSeen(friend.lastSeen!)}' : 'Offline'),
        style: TextStyle(color: friend.isOnline ? Colors.greenAccent : Colors.white54, fontSize: 12),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.videocam_rounded, color: LumoDesign.primary),
            onPressed: () => _startVideoCall(context, friend),
          ),
        ],
      ),
      onTap: () => context.push('/chat/room/${friend.username}'),
    );
  }

  String _formatLastSeen(DateTime lastSeen) {
    final diff = DateTime.now().difference(lastSeen);
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  void _startVideoCall(BuildContext context, Friend friend) {
    if (!friend.isOnline) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${friend.username} is offline'), backgroundColor: Colors.orange),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Calling ${friend.username}...'), backgroundColor: LumoDesign.primary),
    );
    context.push('/video');
  }

  Widget _buildRequestsList() {
    if (_requests.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.person_add_disabled, size: 64, color: Colors.white.withValues(alpha: 0.2)),
            const SizedBox(height: 16),
            Text('No pending requests', style: GoogleFonts.inter(color: Colors.white54, fontSize: 16)),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      color: LumoDesign.primary,
      child: ListView.builder(
        padding: EdgeInsets.zero,
        itemCount: _requests.length,
        itemBuilder: (context, index) => _buildRequestTile(context, _requests[index]),
      ),
    );
  }

  Widget _buildRequestTile(BuildContext context, FriendRequest request) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      leading: CircleAvatar(
        radius: 28,
        backgroundColor: Colors.white10,
        backgroundImage: request.fromAvatarUrl != null ? NetworkImage(request.fromAvatarUrl!) : null,
        child: request.fromAvatarUrl == null ? Text(request.fromUsername[0].toUpperCase(), style: const TextStyle(color: Colors.white70, fontSize: 20)) : null,
      ),
      title: Text(request.fromUsername, style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w600)),
      subtitle: Text('Wants to be your friend', style: GoogleFonts.inter(color: Colors.white54, fontSize: 12)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.close, color: Colors.redAccent),
            onPressed: () => _rejectRequest(request),
          ),
          ElevatedButton(
            onPressed: () => _acceptRequest(request),
            style: ElevatedButton.styleFrom(backgroundColor: LumoDesign.primary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
            child: const Text("ACCEPT"),
          ),
        ],
      ),
    );
  }

  Future<void> _acceptRequest(FriendRequest request) async {
    try {
      await _friendService.acceptFriendRequest(request.requestId, request.fromUserId);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${request.fromUsername} is now your friend!'), backgroundColor: Colors.green),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to accept request'), backgroundColor: Colors.redAccent),
      );
    }
  }

  Future<void> _rejectRequest(FriendRequest request) async {
    try {
      await _friendService.rejectFriendRequest(request.requestId);
      setState(() => _requests.remove(request));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to reject request'), backgroundColor: Colors.redAccent),
      );
    }
  }
}
