import 'dart:async';
import 'package:flutter/foundation.dart';
import 'appwrite_service.dart';
import 'package:appwrite/appwrite.dart';
import '../config/appwrite_config.dart';
import 'package:appwrite/models.dart' as models;

/// Real Chat Service - Handles user-to-user messaging via Appwrite
/// NO AI, NO MOCKS - Pure backend communication
class RealChatService {
  static final RealChatService _instance = RealChatService._internal();
  factory RealChatService() => _instance;
  RealChatService._internal();

  final _appwrite = AppwriteService();
  RealtimeSubscription? _messageSubscription;
  RealtimeSubscription? _userStatusSubscription;

  final _messageStreamController =
      StreamController<models.Document>.broadcast();
  final _typingController = StreamController<Map<String, dynamic>>.broadcast();

  Stream<models.Document> get messages => _messageStreamController.stream;
  Stream<Map<String, dynamic>> get typingIndicators => _typingController.stream;

  /// Create a new conversation between users
  Future<String> createConversation({
    required List<String> participantIds,
    String type = 'direct',
  }) async {
    try {
      final conversationId = _generateId();
      final now = DateTime.now().toIso8601String();

      await _appwrite.databases.createDocument(
        databaseId: AppwriteConfig.databaseId,
        collectionId: AppwriteConfig.conversationsCollectionId,
        documentId: conversationId,
        data: {
          'conversation_id': conversationId,
          'participants': participantIds,
          'type': type,
          'updated_at': now,
        },
      );

      debugPrint('💬 Conversation created: $conversationId');
      return conversationId;
    } catch (e) {
      debugPrint('❌ Failed to create conversation: $e');
      rethrow;
    }
  }

  /// Send a message in a conversation
  Future<void> sendMessage({
    required String conversationId,
    required String senderId,
    required String content,
    String type = 'text',
    String? mediaUrl,
  }) async {
    try {
      final messageId = _generateId();
      final now = DateTime.now().toIso8601String();

      await _appwrite.databases.createDocument(
        databaseId: AppwriteConfig.databaseId,
        collectionId: AppwriteConfig.messagesCollectionId,
        documentId: messageId,
        data: {
          'message_id': messageId,
          'conversation_id': conversationId,
          'sender_id': senderId,
          'content': content,
          'type': type,
          'media_url': mediaUrl,
          'timestamp': now,
          'read_by': [senderId], // Sender has read their own message
          'edited': false,
        },
      );

      // Update conversation last_message
      await _appwrite.databases.updateDocument(
        databaseId: AppwriteConfig.databaseId,
        collectionId: AppwriteConfig.conversationsCollectionId,
        documentId: conversationId,
        data: {
          'last_message': content,
          'last_message_time': now,
          'updated_at': now,
        },
      );

      debugPrint('✅ Message sent: $messageId');
    } catch (e) {
      debugPrint('❌ Failed to send message: $e');
      rethrow;
    }
  }

  /// Listen to messages in a conversation (Realtime)
  void listenToConversation(String conversationId) {
    try {
      _messageSubscription?.close();

      const channel =
          'databases.${AppwriteConfig.databaseId}.collections.${AppwriteConfig.messagesCollectionId}.documents';

      _messageSubscription = _appwrite.realtime.subscribe([channel]);

      _messageSubscription!.stream.listen((response) {
        if (response.events.isNotEmpty) {
          final event = response.events.first;

          // Only process messages for this conversation
          if (event.contains('create') || event.contains('update')) {
            final doc = response.payload;
            if (doc['conversation_id'] == conversationId) {
              _messageStreamController.add(models.Document.fromMap(doc));
            }
          }
        }
      });

      debugPrint('👂 Listening to conversation: $conversationId');
    } catch (e) {
      debugPrint('❌ Failed to listen to conversation: $e');
    }
  }

  /// Mark message as read
  Future<void> markAsRead({
    required String messageId,
    required String userId,
  }) async {
    try {
      // Get current message to append to read_by array
      final message = await _appwrite.databases.getDocument(
        databaseId: AppwriteConfig.databaseId,
        collectionId: AppwriteConfig.messagesCollectionId,
        documentId: messageId,
      );

      final readByData = message.data['read_by'];
      List<String> readBy = readByData != null
          ? List<String>.from(readByData as List)
          : [];

      if (!readBy.contains(userId)) {
        readBy.add(userId);

        await _appwrite.databases.updateDocument(
          databaseId: AppwriteConfig.databaseId,
          collectionId: AppwriteConfig.messagesCollectionId,
          documentId: messageId,
          data: {'read_by': readBy},
        );
      }
    } catch (e) {
      debugPrint('❌ Failed to mark as read: $e');
    }
  }

  /// Get conversation messages (paginated)
  Future<List<models.Document>> getMessages({
    required String conversationId,
    int limit = 50,
    String? lastMessageId,
  }) async {
    try {
      final response = await _appwrite.databases.listDocuments(
        databaseId: AppwriteConfig.databaseId,
        collectionId: AppwriteConfig.messagesCollectionId,
        queries: [
          Query.equal('conversation_id', conversationId),
          Query.limit(limit),
          Query.orderDesc('timestamp'),
        ],
      );

      return response.documents;
    } catch (e) {
      debugPrint('❌ Failed to get messages: $e');
      return [];
    }
  }

  /// Get user conversations
  Future<List<models.Document>> getUserConversations(String userId) async {
    try {
      final response = await _appwrite.databases.listDocuments(
        databaseId: AppwriteConfig.databaseId,
        collectionId: AppwriteConfig.conversationsCollectionId,
        queries: [
          Query.search('participants', userId),
          Query.orderDesc('updated_at'),
        ],
      );

      return response.documents;
    } catch (e) {
      debugPrint('❌ Failed to get conversations: $e');
      return [];
    }
  }

  /// Send typing indicator
  Future<void> sendTypingIndicator({
    required String conversationId,
    required String userId,
    required bool isTyping,
  }) async {
    // Emit typing event via Realtime
    _typingController.add({
      'conversation_id': conversationId,
      'user_id': userId,
      'is_typing': isTyping,
    });
  }

  /// Upload media file to Appwrite Storage
  Future<String> uploadMedia({
    required String filePath,
    required String fileName,
  }) async {
    try {
      final file = await _appwrite.storage.createFile(
        bucketId: AppwriteConfig.chatMediaBucketId,
        fileId: _generateId(),
        file: InputFile.fromPath(path: filePath, filename: fileName),
      );

      // Generate public URL
      final url = _appwrite.storage.getFileView(
        bucketId: AppwriteConfig.chatMediaBucketId,
        fileId: file.$id,
      );

      debugPrint('📎 Media uploaded: ${file.$id}');
      return url.toString();
    } catch (e) {
      debugPrint('❌ Failed to upload media: $e');
      rethrow;
    }
  }

  /// Clean up resources
  void dispose() {
    _messageSubscription?.close();
    _userStatusSubscription?.close();
    _messageStreamController.close();
    _typingController.close();
  }

  String _generateId() {
    return DateTime.now().millisecondsSinceEpoch.toString() +
        (1000 + (DateTime.now().microsecond % 9000)).toString();
  }
}
