import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart' as models;
import 'appwrite_service.dart';
import '../config/appwrite_config.dart';

enum PostType {
  image,
  video,
  text,
  aiGenerated,
}

class Post {
  final String postId;
  final String userId;
  final String username;
  final String? userAvatarUrl;
  final String? content;
  final List<String> mediaUrls;
  final PostType type;
  final int likes;
  final int comments;
  final int shares;
  final bool isLiked;
  final DateTime createdAt;
  final Map<String, dynamic>? aiMetadata;

  Post({
    required this.postId,
    required this.userId,
    required this.username,
    this.userAvatarUrl,
    this.content,
    this.mediaUrls = const [],
    required this.type,
    this.likes = 0,
    this.comments = 0,
    this.shares = 0,
    this.isLiked = false,
    required this.createdAt,
    this.aiMetadata,
  });

  factory Post.fromDocument(models.Document doc, {bool isLiked = false}) {
    final data = doc.data;
    return Post(
      postId: doc.$id,
      userId: data['user_id'] as String,
      username: (data['username'] ?? 'Unknown') as String,
      userAvatarUrl: data['user_avatar_url'] as String?,
      content: data['content'] as String?,
      mediaUrls: (data['media_urls'] as List<dynamic>?)?.cast<String>() ?? [],
      type: PostType.values.firstWhere(
        (e) => e.name == data['type'],
        orElse: () => PostType.text,
      ),
      likes: (data['likes'] ?? 0) as int,
      comments: (data['comments'] ?? 0) as int,
      shares: (data['shares'] ?? 0) as int,
      isLiked: isLiked,
      createdAt: DateTime.parse(data['created_at'] as String),
      aiMetadata: data['ai_metadata'] as Map<String, dynamic>?,
    );
  }

  Post copyWith({bool? isLiked, int? likes}) {
    return Post(
      postId: postId,
      userId: userId,
      username: username,
      userAvatarUrl: userAvatarUrl,
      content: content,
      mediaUrls: mediaUrls,
      type: type,
      likes: likes ?? this.likes,
      comments: comments,
      shares: shares,
      isLiked: isLiked ?? this.isLiked,
      createdAt: createdAt,
      aiMetadata: aiMetadata,
    );
  }
}

class Comment {
  final String commentId;
  final String postId;
  final String userId;
  final String username;
  final String? userAvatarUrl;
  final String content;
  final int likes;
  final bool isLiked;
  final DateTime createdAt;

  Comment({
    required this.commentId,
    required this.postId,
    required this.userId,
    required this.username,
    this.userAvatarUrl,
    required this.content,
    this.likes = 0,
    this.isLiked = false,
    required this.createdAt,
  });

  factory Comment.fromDocument(models.Document doc, {bool isLiked = false}) {
    final data = doc.data;
    return Comment(
      commentId: doc.$id,
      postId: data['post_id'] as String,
      userId: data['user_id'] as String,
      username: (data['username'] ?? 'Unknown') as String,
      userAvatarUrl: data['user_avatar_url'] as String?,
      content: data['content'] as String,
      likes: (data['likes'] ?? 0) as int,
      isLiked: isLiked,
      createdAt: DateTime.parse(data['created_at'] as String),
    );
  }
}

/// Feed Service - Manages social feed posts
/// Instagram/TikTok-inspired feed system
class FeedService {
  static final FeedService _instance = FeedService._internal();
  factory FeedService() => _instance;
  FeedService._internal();

  final _appwrite = AppwriteService();
  
  RealtimeSubscription? _feedSubscription;
  
  final _feedController = StreamController<List<Post>>.broadcast();
  final _postUpdateController = StreamController<Post>.broadcast();

  Stream<List<Post>> get feed => _feedController.stream;
  Stream<Post> get postUpdates => _postUpdateController.stream;

  String? _currentUserId;
  final List<Post> _cachedPosts = [];
  String? _lastPostId;

  /// Initialize feed service
  Future<void> initialize(String userId) async {
    _currentUserId = userId;
    
    // Subscribe to feed updates
    await _subscribeFeed();

    debugPrint('📰 Feed Service initialized for user: $userId');
  }

  /// Create post
  Future<Post> createPost({
    required String content,
    List<String> mediaUrls = const [],
    PostType type = PostType.text,
    Map<String, dynamic>? aiMetadata,
  }) async {
    try {
      final postId = _generateId();
      final now = DateTime.now().toIso8601String();

      // Get current user info
      final currentUser = await _appwrite.databases.getDocument(
        databaseId: AppwriteConfig.databaseId,
        collectionId: AppwriteConfig.usersCollectionId,
        documentId: _currentUserId!,
      );

      final doc = await _appwrite.databases.createDocument(
        databaseId: AppwriteConfig.databaseId,
        collectionId: AppwriteConfig.postsCollectionId,
        documentId: postId,
        data: {
          'post_id': postId,
          'user_id': _currentUserId,
          'username': currentUser.data['username'],
          'user_avatar_url': currentUser.data['avatar_url'],
          'content': content,
          'media_urls': mediaUrls,
          'type': type.name,
          'likes': 0,
          'comments': 0,
          'shares': 0,
          'created_at': now,
          'ai_metadata': aiMetadata,
        },
      );

      debugPrint('✅ Post created: $postId');
      
      final post = Post.fromDocument(doc);
      _cachedPosts.insert(0, post);
      _feedController.add(_cachedPosts);
      
      return post;
    } catch (e) {
      debugPrint('❌ Failed to create post: $e');
      rethrow;
    }
  }

  /// Upload media for post
  Future<String> uploadMedia(String filePath, {bool isVideo = false}) async {
    try {
      final file = await _appwrite.storage.createFile(
        bucketId: AppwriteConfig.postMediaBucketId,
        fileId: _generateId(),
        file: InputFile.fromPath(path: filePath),
      );

      final url = _appwrite.storage.getFileView(
        bucketId: AppwriteConfig.postMediaBucketId,
        fileId: file.$id,
      ).toString();

      debugPrint('✅ Media uploaded: ${file.$id}');
      return url;
    } catch (e) {
      debugPrint('❌ Failed to upload media: $e');
      rethrow;
    }
  }

  /// Load feed (paginated)
  Future<void> loadFeed({bool refresh = false}) async {
    try {
      if (refresh) {
        _cachedPosts.clear();
        _lastPostId = null;
      }

      final queries = [
        Query.orderDesc('created_at'),
        Query.limit(20),
      ];

      if (_lastPostId != null) {
        queries.add(Query.cursorAfter(_lastPostId!));
      }

      final posts = await _appwrite.databases.listDocuments(
        databaseId: AppwriteConfig.databaseId,
        collectionId: AppwriteConfig.postsCollectionId,
        queries: queries,
      );

      // Get liked posts
      final likedPosts = await _getLikedPostIds();

      final newPosts = posts.documents.map((doc) {
        return Post.fromDocument(doc, isLiked: likedPosts.contains(doc.$id));
      }).toList();

      if (newPosts.isNotEmpty) {
        _lastPostId = newPosts.last.postId;
        _cachedPosts.addAll(newPosts);
      }

      _feedController.add(_cachedPosts);
      debugPrint('✅ Loaded ${newPosts.length} posts (total: ${_cachedPosts.length})');
    } catch (e) {
      debugPrint('❌ Failed to load feed: $e');
      _feedController.add(_cachedPosts);
    }
  }

  /// Like post
  Future<void> likePost(String postId) async {
    try {
      // Create like document
      final likeId = _generateId();
      await _appwrite.databases.createDocument(
        databaseId: AppwriteConfig.databaseId,
        collectionId: AppwriteConfig.likesCollectionId,
        documentId: likeId,
        data: {
          'user_id': _currentUserId,
          'post_id': postId,
          'created_at': DateTime.now().toIso8601String(),
        },
      );

      // Increment like count
      final post = await _appwrite.databases.getDocument(
        databaseId: AppwriteConfig.databaseId,
        collectionId: AppwriteConfig.postsCollectionId,
        documentId: postId,
      );

      await _appwrite.databases.updateDocument(
        databaseId: AppwriteConfig.databaseId,
        collectionId: AppwriteConfig.postsCollectionId,
        documentId: postId,
        data: {'likes': (post.data['likes'] ?? 0) + 1},
      );

      // Update local cache
      final index = _cachedPosts.indexWhere((p) => p.postId == postId);
      if (index != -1) {
        _cachedPosts[index] = _cachedPosts[index].copyWith(
          isLiked: true,
          likes: _cachedPosts[index].likes + 1,
        );
        _postUpdateController.add(_cachedPosts[index]);
      }

      debugPrint('✅ Post liked: $postId');
    } catch (e) {
      debugPrint('❌ Failed to like post: $e');
      rethrow;
    }
  }

  /// Unlike post
  Future<void> unlikePost(String postId) async {
    try {
      // Find and delete like document
      final likes = await _appwrite.databases.listDocuments(
        databaseId: AppwriteConfig.databaseId,
        collectionId: AppwriteConfig.likesCollectionId,
        queries: [
          Query.equal('user_id', _currentUserId!),
          Query.equal('post_id', postId),
          Query.limit(1),
        ],
      );

      if (likes.documents.isNotEmpty) {
        await _appwrite.databases.deleteDocument(
          databaseId: AppwriteConfig.databaseId,
          collectionId: AppwriteConfig.likesCollectionId,
          documentId: likes.documents.first.$id,
        );

        // Decrement like count
        final post = await _appwrite.databases.getDocument(
          databaseId: AppwriteConfig.databaseId,
          collectionId: AppwriteConfig.postsCollectionId,
          documentId: postId,
        );

        await _appwrite.databases.updateDocument(
          databaseId: AppwriteConfig.databaseId,
          collectionId: AppwriteConfig.postsCollectionId,
          documentId: postId,
          data: {'likes': (post.data['likes'] ?? 1) - 1},
        );

        // Update local cache
        final index = _cachedPosts.indexWhere((p) => p.postId == postId);
        if (index != -1) {
          _cachedPosts[index] = _cachedPosts[index].copyWith(
            isLiked: false,
            likes: _cachedPosts[index].likes - 1,
          );
          _postUpdateController.add(_cachedPosts[index]);
        }

        debugPrint('✅ Post unliked: $postId');
      }
    } catch (e) {
      debugPrint('❌ Failed to unlike post: $e');
      rethrow;
    }
  }

  /// Add comment
  Future<Comment> addComment(String postId, String content) async {
    try {
      final commentId = _generateId();
      final now = DateTime.now().toIso8601String();

      // Get current user info
      final currentUser = await _appwrite.databases.getDocument(
        databaseId: AppwriteConfig.databaseId,
        collectionId: AppwriteConfig.usersCollectionId,
        documentId: _currentUserId!,
      );

      final doc = await _appwrite.databases.createDocument(
        databaseId: AppwriteConfig.databaseId,
        collectionId: AppwriteConfig.commentsCollectionId,
        documentId: commentId,
        data: {
          'comment_id': commentId,
          'post_id': postId,
          'user_id': _currentUserId,
          'username': currentUser.data['username'],
          'user_avatar_url': currentUser.data['avatar_url'],
          'content': content,
          'likes': 0,
          'created_at': now,
        },
      );

      // Increment comment count
      final post = await _appwrite.databases.getDocument(
        databaseId: AppwriteConfig.databaseId,
        collectionId: AppwriteConfig.postsCollectionId,
        documentId: postId,
      );

      await _appwrite.databases.updateDocument(
        databaseId: AppwriteConfig.databaseId,
        collectionId: AppwriteConfig.postsCollectionId,
        documentId: postId,
        data: {'comments': (post.data['comments'] ?? 0) + 1},
      );

      debugPrint('✅ Comment added to post: $postId');
      return Comment.fromDocument(doc);
    } catch (e) {
      debugPrint('❌ Failed to add comment: $e');
      rethrow;
    }
  }

  /// Load comments for post
  Future<List<Comment>> loadComments(String postId) async {
    try {
      final comments = await _appwrite.databases.listDocuments(
        databaseId: AppwriteConfig.databaseId,
        collectionId: AppwriteConfig.commentsCollectionId,
        queries: [
          Query.equal('post_id', postId),
          Query.orderDesc('created_at'),
          Query.limit(50),
        ],
      );

      // Get liked comments
      final likedComments = await _getLikedCommentIds(postId);

      return comments.documents.map((doc) {
        return Comment.fromDocument(doc, isLiked: likedComments.contains(doc.$id));
      }).toList();
    } catch (e) {
      debugPrint('❌ Failed to load comments: $e');
      return [];
    }
  }

  /// Delete post
  Future<void> deletePost(String postId) async {
    try {
      await _appwrite.databases.deleteDocument(
        databaseId: AppwriteConfig.databaseId,
        collectionId: AppwriteConfig.postsCollectionId,
        documentId: postId,
      );

      _cachedPosts.removeWhere((p) => p.postId == postId);
      _feedController.add(_cachedPosts);

      debugPrint('✅ Post deleted: $postId');
    } catch (e) {
      debugPrint('❌ Failed to delete post: $e');
      rethrow;
    }
  }

  /// Get liked post IDs
  Future<Set<String>> _getLikedPostIds() async {
    try {
      final likes = await _appwrite.databases.listDocuments(
        databaseId: AppwriteConfig.databaseId,
        collectionId: AppwriteConfig.likesCollectionId,
        queries: [
          Query.equal('user_id', _currentUserId!),
          Query.limit(1000),
        ],
      );

      return likes.documents.map((doc) => doc.data['post_id'] as String).toSet();
    } catch (e) {
      return {};
    }
  }

  /// Get liked comment IDs
  Future<Set<String>> _getLikedCommentIds(String postId) async {
    try {
      final likes = await _appwrite.databases.listDocuments(
        databaseId: AppwriteConfig.databaseId,
        collectionId: AppwriteConfig.commentLikesCollectionId,
        queries: [
          Query.equal('user_id', _currentUserId!),
          Query.limit(1000),
        ],
      );

      return likes.documents.map((doc) => doc.data['comment_id'] as String).toSet();
    } catch (e) {
      return {};
    }
  }

  /// Subscribe to feed updates
  Future<void> _subscribeFeed() async {
    try {
      _feedSubscription = _appwrite.realtime.subscribe([
        'databases.${AppwriteConfig.databaseId}.collections.${AppwriteConfig.postsCollectionId}.documents'
      ]);

      _feedSubscription!.stream.listen((event) {
        // Reload feed on new posts
        loadFeed(refresh: true);
      });

      debugPrint('✅ Subscribed to feed updates');
    } catch (e) {
      debugPrint('⚠️ Failed to subscribe to feed: $e');
    }
  }

  /// Generate unique ID
  String _generateId() {
    return DateTime.now().millisecondsSinceEpoch.toString() +
        (DateTime.now().microsecond % 1000).toString();
  }

  /// Dispose
  Future<void> dispose() async {
    await _feedSubscription?.close();
    await _feedController.close();
    await _postUpdateController.close();
  }
}
