import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart' as models;
import 'appwrite_service.dart';
import '../config/appwrite_config.dart';

enum FriendRequestStatus {
  pending,
  accepted,
  rejected,
  blocked,
}

enum UserPresence {
  online,
  offline,
  away,
}

class Friend {
  final String userId;
  final String username;
  final String? avatarUrl;
  final UserPresence presence;
  final DateTime? lastSeen;
  final bool isOnline;

  Friend({
    required this.userId,
    required this.username,
    this.avatarUrl,
    this.presence = UserPresence.offline,
    this.lastSeen,
    this.isOnline = false,
  });

  factory Friend.fromDocument(models.Document doc) {
    final data = doc.data;
    return Friend(
      userId: (data['user_id'] ?? doc.$id) as String,
      username: (data['username'] ?? 'Unknown') as String,
      avatarUrl: data['avatar_url'] as String?,
      presence: UserPresence.values.firstWhere(
        (e) => e.name == data['presence'],
        orElse: () => UserPresence.offline,
      ),
      lastSeen: data['last_seen'] != null
          ? DateTime.parse(data['last_seen'] as String)
          : null,
      isOnline: (data['is_online'] ?? false) as bool,
    );
  }
}

class FriendRequest {
  final String requestId;
  final String fromUserId;
  final String toUserId;
  final String fromUsername;
  final String? fromAvatarUrl;
  final FriendRequestStatus status;
  final DateTime createdAt;

  FriendRequest({
    required this.requestId,
    required this.fromUserId,
    required this.toUserId,
    required this.fromUsername,
    this.fromAvatarUrl,
    required this.status,
    required this.createdAt,
  });

  factory FriendRequest.fromDocument(models.Document doc) {
    final data = doc.data;
    return FriendRequest(
      requestId: doc.$id,
      fromUserId: data['from_user_id'] as String,
      toUserId: data['to_user_id'] as String,
      fromUsername: (data['from_username'] ?? 'Unknown') as String,
      fromAvatarUrl: data['from_avatar_url'] as String?,
      status: FriendRequestStatus.values.firstWhere(
        (e) => e.name == data['status'],
        orElse: () => FriendRequestStatus.pending,
      ),
      createdAt: DateTime.parse(data['created_at'] as String),
    );
  }
}

/// Friend Service - Manages friends and presence
/// Production-ready with Appwrite Realtime
class FriendService {
  static final FriendService _instance = FriendService._internal();
  factory FriendService() => _instance;
  FriendService._internal();

  final _appwrite = AppwriteService();
  
  RealtimeSubscription? _presenceSubscription;
  RealtimeSubscription? _friendRequestSubscription;
  
  final _friendsController = StreamController<List<Friend>>.broadcast();
  final _requestsController = StreamController<List<FriendRequest>>.broadcast();
  final _presenceController = StreamController<Map<String, UserPresence>>.broadcast();

  Stream<List<Friend>> get friends => _friendsController.stream;
  Stream<List<FriendRequest>> get friendRequests => _requestsController.stream;
  Stream<Map<String, UserPresence>> get presenceUpdates => _presenceController.stream;

  String? _currentUserId;
  Timer? _presenceTimer;

  /// Initialize friend service
  Future<void> initialize(String userId) async {
    _currentUserId = userId;
    
    // Start presence heartbeat
    await _updatePresence(UserPresence.online);
    _startPresenceHeartbeat();

    // Subscribe to friend requests
    await _subscribeFriendRequests();

    // Subscribe to presence updates
    await _subscribePresence();

    debugPrint('👥 Friend Service initialized for user: $userId');
  }

  /// Send friend request
  Future<void> sendFriendRequest(String targetUserId, String targetUsername) async {
    try {
      final requestId = _generateId();
      final now = DateTime.now().toIso8601String();

      // Get current user info
      final currentUser = await _appwrite.databases.getDocument(
        databaseId: AppwriteConfig.databaseId,
        collectionId: AppwriteConfig.usersCollectionId,
        documentId: _currentUserId!,
      );

      await _appwrite.databases.createDocument(
        databaseId: AppwriteConfig.databaseId,
        collectionId: AppwriteConfig.friendRequestsCollectionId,
        documentId: requestId,
        data: {
          'request_id': requestId,
          'from_user_id': _currentUserId,
          'to_user_id': targetUserId,
          'from_username': currentUser.data['username'],
          'from_avatar_url': currentUser.data['avatar_url'],
          'to_username': targetUsername,
          'status': FriendRequestStatus.pending.name,
          'created_at': now,
        },
      );

      debugPrint('✅ Friend request sent to: $targetUsername');
    } catch (e) {
      debugPrint('❌ Failed to send friend request: $e');
      rethrow;
    }
  }

  /// Accept friend request
  Future<void> acceptFriendRequest(String requestId, String fromUserId) async {
    try {
      // Update request status
      await _appwrite.databases.updateDocument(
        databaseId: AppwriteConfig.databaseId,
        collectionId: AppwriteConfig.friendRequestsCollectionId,
        documentId: requestId,
        data: {'status': FriendRequestStatus.accepted.name},
      );

      // Create friendship (bidirectional)
      final friendshipId1 = _generateId();
      final friendshipId2 = _generateId();
      final now = DateTime.now().toIso8601String();

      // User 1 -> User 2
      await _appwrite.databases.createDocument(
        databaseId: AppwriteConfig.databaseId,
        collectionId: AppwriteConfig.friendsCollectionId,
        documentId: friendshipId1,
        data: {
          'user_id': _currentUserId,
          'friend_id': fromUserId,
          'created_at': now,
        },
      );

      // User 2 -> User 1
      await _appwrite.databases.createDocument(
        databaseId: AppwriteConfig.databaseId,
        collectionId: AppwriteConfig.friendsCollectionId,
        documentId: friendshipId2,
        data: {
          'user_id': fromUserId,
          'friend_id': _currentUserId,
          'created_at': now,
        },
      );

      debugPrint('✅ Friend request accepted');
      
      // Refresh friends list
      await loadFriends();
    } catch (e) {
      debugPrint('❌ Failed to accept friend request: $e');
      rethrow;
    }
  }

  /// Reject friend request
  Future<void> rejectFriendRequest(String requestId) async {
    try {
      await _appwrite.databases.updateDocument(
        databaseId: AppwriteConfig.databaseId,
        collectionId: AppwriteConfig.friendRequestsCollectionId,
        documentId: requestId,
        data: {'status': FriendRequestStatus.rejected.name},
      );

      debugPrint('✅ Friend request rejected');
    } catch (e) {
      debugPrint('❌ Failed to reject friend request: $e');
      rethrow;
    }
  }

  /// Remove friend
  Future<void> removeFriend(String friendId) async {
    try {
      // Find and delete both friendship documents
      final friendships = await _appwrite.databases.listDocuments(
        databaseId: AppwriteConfig.databaseId,
        collectionId: AppwriteConfig.friendsCollectionId,
        queries: [
          Query.or([
            Query.and([
              Query.equal('user_id', _currentUserId!),
              Query.equal('friend_id', friendId),
            ]),
            Query.and([
              Query.equal('user_id', friendId),
              Query.equal('friend_id', _currentUserId!),
            ]),
          ]),
        ],
      );

      for (final doc in friendships.documents) {
        await _appwrite.databases.deleteDocument(
          databaseId: AppwriteConfig.databaseId,
          collectionId: AppwriteConfig.friendsCollectionId,
          documentId: doc.$id,
        );
      }

      debugPrint('✅ Friend removed');
      await loadFriends();
    } catch (e) {
      debugPrint('❌ Failed to remove friend: $e');
      rethrow;
    }
  }

  /// Block user
  Future<void> blockUser(String userId) async {
    try {
      final blockId = _generateId();
      final now = DateTime.now().toIso8601String();

      await _appwrite.databases.createDocument(
        databaseId: AppwriteConfig.databaseId,
        collectionId: AppwriteConfig.blockedUsersCollectionId,
        documentId: blockId,
        data: {
          'user_id': _currentUserId,
          'blocked_user_id': userId,
          'created_at': now,
        },
      );

      // Remove friendship if exists
      await removeFriend(userId);

      debugPrint('✅ User blocked');
    } catch (e) {
      debugPrint('❌ Failed to block user: $e');
      rethrow;
    }
  }

  /// Load friends list
  Future<void> loadFriends() async {
    try {
      final friendships = await _appwrite.databases.listDocuments(
        databaseId: AppwriteConfig.databaseId,
        collectionId: AppwriteConfig.friendsCollectionId,
        queries: [
          Query.equal('user_id', _currentUserId!),
          Query.limit(100),
        ],
      );

      final List<Friend> friendsList = [];

      for (final doc in friendships.documents) {
        final friendId = doc.data['friend_id'] as String;
        
        // Get friend details
        try {
          final friendDoc = await _appwrite.databases.getDocument(
            databaseId: AppwriteConfig.databaseId,
            collectionId: AppwriteConfig.usersCollectionId,
            documentId: friendId,
          );

          friendsList.add(Friend.fromDocument(friendDoc));
        } catch (e) {
          debugPrint('⚠️ Failed to load friend $friendId: $e');
        }
      }

      _friendsController.add(friendsList);
      debugPrint('✅ Loaded ${friendsList.length} friends');
    } catch (e) {
      debugPrint('❌ Failed to load friends: $e');
      _friendsController.add([]);
    }
  }

  /// Load friend requests
  Future<void> loadFriendRequests() async {
    try {
      final requests = await _appwrite.databases.listDocuments(
        databaseId: AppwriteConfig.databaseId,
        collectionId: AppwriteConfig.friendRequestsCollectionId,
        queries: [
          Query.equal('to_user_id', _currentUserId!),
          Query.equal('status', FriendRequestStatus.pending.name),
          Query.orderDesc('created_at'),
          Query.limit(50),
        ],
      );

      final requestsList = requests.documents
          .map((doc) => FriendRequest.fromDocument(doc))
          .toList();

      _requestsController.add(requestsList);
      debugPrint('✅ Loaded ${requestsList.length} friend requests');
    } catch (e) {
      debugPrint('❌ Failed to load friend requests: $e');
      _requestsController.add([]);
    }
  }

  /// Update user presence
  Future<void> _updatePresence(UserPresence presence) async {
    if (_currentUserId == null) return;

    try {
      await _appwrite.databases.updateDocument(
        databaseId: AppwriteConfig.databaseId,
        collectionId: AppwriteConfig.usersCollectionId,
        documentId: _currentUserId!,
        data: {
          'presence': presence.name,
          'is_online': presence == UserPresence.online,
          'last_seen': DateTime.now().toIso8601String(),
        },
      );
    } catch (e) {
      debugPrint('⚠️ Failed to update presence: $e');
    }
  }

  /// Start presence heartbeat
  void _startPresenceHeartbeat() {
    _presenceTimer?.cancel();
    _presenceTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      _updatePresence(UserPresence.online);
    });
  }

  /// Subscribe to friend requests
  Future<void> _subscribeFriendRequests() async {
    try {
      _friendRequestSubscription = _appwrite.realtime.subscribe([
        'databases.${AppwriteConfig.databaseId}.collections.${AppwriteConfig.friendRequestsCollectionId}.documents'
      ]);

      _friendRequestSubscription!.stream.listen((event) {
        if (event.payload['to_user_id'] == _currentUserId) {
          loadFriendRequests();
        }
      });

      debugPrint('✅ Subscribed to friend requests');
    } catch (e) {
      debugPrint('⚠️ Failed to subscribe to friend requests: $e');
    }
  }

  /// Subscribe to presence updates
  Future<void> _subscribePresence() async {
    try {
      _presenceSubscription = _appwrite.realtime.subscribe([
        'databases.${AppwriteConfig.databaseId}.collections.${AppwriteConfig.usersCollectionId}.documents'
      ]);

      _presenceSubscription!.stream.listen((event) {
        final userId = event.payload['\$id'] as String;
        final presenceName = event.payload['presence'] as String?;
        final presence = UserPresence.values.firstWhere(
          (e) => e.name == presenceName,
          orElse: () => UserPresence.offline,
        );

        _presenceController.add({userId: presence});
      });

      debugPrint('✅ Subscribed to presence updates');
    } catch (e) {
      debugPrint('⚠️ Failed to subscribe to presence: $e');
    }
  }

  /// Search users
  Future<List<Friend>> searchUsers(String query) async {
    try {
      final results = await _appwrite.databases.listDocuments(
        databaseId: AppwriteConfig.databaseId,
        collectionId: AppwriteConfig.usersCollectionId,
        queries: [
          Query.search('username', query),
          Query.limit(20),
        ],
      );

      return results.documents
          .where((doc) => doc.$id != _currentUserId)
          .map((doc) => Friend.fromDocument(doc))
          .toList();
    } catch (e) {
      debugPrint('❌ Failed to search users: $e');
      return [];
    }
  }

  /// Check if users are friends
  Future<bool> areFriends(String userId) async {
    try {
      final friendships = await _appwrite.databases.listDocuments(
        databaseId: AppwriteConfig.databaseId,
        collectionId: AppwriteConfig.friendsCollectionId,
        queries: [
          Query.equal('user_id', _currentUserId!),
          Query.equal('friend_id', userId),
          Query.limit(1),
        ],
      );

      return friendships.documents.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  /// Generate unique ID
  String _generateId() {
    return DateTime.now().millisecondsSinceEpoch.toString() +
        (DateTime.now().microsecond % 1000).toString();
  }

  /// Dispose
  Future<void> dispose() async {
    _presenceTimer?.cancel();
    await _updatePresence(UserPresence.offline);
    await _presenceSubscription?.close();
    await _friendRequestSubscription?.close();
    await _friendsController.close();
    await _requestsController.close();
    await _presenceController.close();
  }
}
