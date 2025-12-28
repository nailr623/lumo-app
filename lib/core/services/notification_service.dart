import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart' as models;
import 'appwrite_service.dart';
import '../config/appwrite_config.dart';

enum NotificationType {
  friendRequest,
  friendAccepted,
  like,
  comment,
  mention,
  message,
  videoCall,
  system,
}

class AppNotification {
  final String notificationId;
  final String userId;
  final NotificationType type;
  final String title;
  final String body;
  final Map<String, dynamic>? data;
  final bool isRead;
  final DateTime createdAt;

  AppNotification({
    required this.notificationId,
    required this.userId,
    required this.type,
    required this.title,
    required this.body,
    this.data,
    this.isRead = false,
    required this.createdAt,
  });

  factory AppNotification.fromDocument(models.Document doc) {
    final data = doc.data;
    return AppNotification(
      notificationId: doc.$id,
      userId: data['user_id'] as String,
      type: NotificationType.values.firstWhere(
        (e) => e.name == data['type'],
        orElse: () => NotificationType.system,
      ),
      title: data['title'] as String,
      body: data['body'] as String,
      data: data['data'] as Map<String, dynamic>?,
      isRead: (data['is_read'] ?? false) as bool,
      createdAt: DateTime.parse(data['created_at'] as String),
    );
  }
}

/// Notification Service - Manages in-app notifications
/// Real-time notification system with Appwrite
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final _appwrite = AppwriteService();
  
  RealtimeSubscription? _notificationSubscription;
  
  final _notificationsController = StreamController<List<AppNotification>>.broadcast();
  final _newNotificationController = StreamController<AppNotification>.broadcast();
  final _unreadCountController = StreamController<int>.broadcast();

  Stream<List<AppNotification>> get notifications => _notificationsController.stream;
  Stream<AppNotification> get newNotification => _newNotificationController.stream;
  Stream<int> get unreadCount => _unreadCountController.stream;

  String? _currentUserId;
  final List<AppNotification> _cachedNotifications = [];
  int _unreadCount = 0;

  /// Initialize notification service
  Future<void> initialize(String userId) async {
    _currentUserId = userId;
    
    // Subscribe to notifications
    await _subscribeNotifications();

    // Load initial notifications
    await loadNotifications();

    debugPrint('🔔 Notification Service initialized for user: $userId');
  }

  /// Send notification
  Future<void> sendNotification({
    required String targetUserId,
    required NotificationType type,
    required String title,
    required String body,
    Map<String, dynamic>? data,
  }) async {
    try {
      final notificationId = _generateId();
      final now = DateTime.now().toIso8601String();

      await _appwrite.databases.createDocument(
        databaseId: AppwriteConfig.databaseId,
        collectionId: AppwriteConfig.notificationsCollectionId,
        documentId: notificationId,
        data: {
          'notification_id': notificationId,
          'user_id': targetUserId,
          'type': type.name,
          'title': title,
          'body': body,
          'data': data,
          'is_read': false,
          'created_at': now,
        },
      );

      debugPrint('✅ Notification sent to: $targetUserId');
    } catch (e) {
      debugPrint('❌ Failed to send notification: $e');
    }
  }

  /// Load notifications
  Future<void> loadNotifications({bool refresh = false}) async {
    try {
      if (refresh) {
        _cachedNotifications.clear();
      }

      final notifications = await _appwrite.databases.listDocuments(
        databaseId: AppwriteConfig.databaseId,
        collectionId: AppwriteConfig.notificationsCollectionId,
        queries: [
          Query.equal('user_id', _currentUserId!),
          Query.orderDesc('created_at'),
          Query.limit(50),
        ],
      );

      final notificationsList = notifications.documents
          .map((doc) => AppNotification.fromDocument(doc))
          .toList();

      _cachedNotifications.clear();
      _cachedNotifications.addAll(notificationsList);
      _notificationsController.add(_cachedNotifications);

      // Update unread count
      _unreadCount = _cachedNotifications.where((n) => !n.isRead).length;
      _unreadCountController.add(_unreadCount);

      debugPrint('✅ Loaded ${notificationsList.length} notifications ($_unreadCount unread)');
    } catch (e) {
      debugPrint('❌ Failed to load notifications: $e');
      _notificationsController.add(_cachedNotifications);
    }
  }

  /// Mark notification as read
  Future<void> markAsRead(String notificationId) async {
    try {
      await _appwrite.databases.updateDocument(
        databaseId: AppwriteConfig.databaseId,
        collectionId: AppwriteConfig.notificationsCollectionId,
        documentId: notificationId,
        data: {'is_read': true},
      );

      // Update local cache
      final index = _cachedNotifications.indexWhere((n) => n.notificationId == notificationId);
      if (index != -1 && !_cachedNotifications[index].isRead) {
        _unreadCount--;
        _unreadCountController.add(_unreadCount);
      }

      debugPrint('✅ Notification marked as read: $notificationId');
    } catch (e) {
      debugPrint('❌ Failed to mark notification as read: $e');
    }
  }

  /// Mark all as read
  Future<void> markAllAsRead() async {
    try {
      for (final notification in _cachedNotifications.where((n) => !n.isRead)) {
        await markAsRead(notification.notificationId);
      }

      _unreadCount = 0;
      _unreadCountController.add(0);

      debugPrint('✅ All notifications marked as read');
    } catch (e) {
      debugPrint('❌ Failed to mark all as read: $e');
    }
  }

  /// Delete notification
  Future<void> deleteNotification(String notificationId) async {
    try {
      await _appwrite.databases.deleteDocument(
        databaseId: AppwriteConfig.databaseId,
        collectionId: AppwriteConfig.notificationsCollectionId,
        documentId: notificationId,
      );

      _cachedNotifications.removeWhere((n) => n.notificationId == notificationId);
      _notificationsController.add(_cachedNotifications);

      debugPrint('✅ Notification deleted: $notificationId');
    } catch (e) {
      debugPrint('❌ Failed to delete notification: $e');
    }
  }

  /// Clear all notifications
  Future<void> clearAll() async {
    try {
      for (final notification in _cachedNotifications) {
        await deleteNotification(notification.notificationId);
      }

      _cachedNotifications.clear();
      _notificationsController.add([]);
      _unreadCount = 0;
      _unreadCountController.add(0);

      debugPrint('✅ All notifications cleared');
    } catch (e) {
      debugPrint('❌ Failed to clear notifications: $e');
    }
  }

  /// Subscribe to notifications
  Future<void> _subscribeNotifications() async {
    try {
      _notificationSubscription = _appwrite.realtime.subscribe([
        'databases.${AppwriteConfig.databaseId}.collections.${AppwriteConfig.notificationsCollectionId}.documents'
      ]);

      _notificationSubscription!.stream.listen((event) {
        if (event.payload['user_id'] == _currentUserId) {
          final notification = AppNotification.fromDocument(
            models.Document.fromMap(event.payload),
          );

          _cachedNotifications.insert(0, notification);
          _notificationsController.add(_cachedNotifications);
          _newNotificationController.add(notification);

          if (!notification.isRead) {
            _unreadCount++;
            _unreadCountController.add(_unreadCount);
          }

          debugPrint('🔔 New notification: ${notification.title}');
        }
      });

      debugPrint('✅ Subscribed to notifications');
    } catch (e) {
      debugPrint('⚠️ Failed to subscribe to notifications: $e');
    }
  }

  /// Helper: Send friend request notification
  Future<void> sendFriendRequestNotification(String targetUserId, String fromUsername) async {
    await sendNotification(
      targetUserId: targetUserId,
      type: NotificationType.friendRequest,
      title: 'New Friend Request',
      body: '$fromUsername sent you a friend request',
      data: {'from_user_id': _currentUserId},
    );
  }

  /// Helper: Send friend accepted notification
  Future<void> sendFriendAcceptedNotification(String targetUserId, String username) async {
    await sendNotification(
      targetUserId: targetUserId,
      type: NotificationType.friendAccepted,
      title: 'Friend Request Accepted',
      body: '$username accepted your friend request',
      data: {'user_id': _currentUserId},
    );
  }

  /// Helper: Send like notification
  Future<void> sendLikeNotification(String targetUserId, String username, String postId) async {
    await sendNotification(
      targetUserId: targetUserId,
      type: NotificationType.like,
      title: 'New Like',
      body: '$username liked your post',
      data: {'post_id': postId, 'user_id': _currentUserId},
    );
  }

  /// Helper: Send comment notification
  Future<void> sendCommentNotification(String targetUserId, String username, String postId) async {
    await sendNotification(
      targetUserId: targetUserId,
      type: NotificationType.comment,
      title: 'New Comment',
      body: '$username commented on your post',
      data: {'post_id': postId, 'user_id': _currentUserId},
    );
  }

  /// Helper: Send message notification
  Future<void> sendMessageNotification(String targetUserId, String username) async {
    await sendNotification(
      targetUserId: targetUserId,
      type: NotificationType.message,
      title: 'New Message',
      body: '$username sent you a message',
      data: {'user_id': _currentUserId},
    );
  }

  /// Helper: Send video call notification
  Future<void> sendVideoCallNotification(String targetUserId, String username) async {
    await sendNotification(
      targetUserId: targetUserId,
      type: NotificationType.videoCall,
      title: 'Incoming Video Call',
      body: '$username is calling you',
      data: {'user_id': _currentUserId},
    );
  }

  /// Generate unique ID
  String _generateId() {
    return DateTime.now().millisecondsSinceEpoch.toString() +
        (DateTime.now().microsecond % 1000).toString();
  }

  /// Get unread count
  int get currentUnreadCount => _unreadCount;

  /// Dispose
  Future<void> dispose() async {
    await _notificationSubscription?.close();
    await _notificationsController.close();
    await _newNotificationController.close();
    await _unreadCountController.close();
  }
}
