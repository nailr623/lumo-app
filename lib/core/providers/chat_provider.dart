import 'dart:async';
import 'package:flutter/material.dart';
import '../state/lumo_state.dart';
import '../ai/hybrid_ai_manager.dart';
import '../services/real_chat_service.dart';
import 'package:appwrite/models.dart' as models;

enum MessageType { text, image, audio, video, system }

class LumoMessage {
  final String id;
  final String text;
  final String senderId;
  final bool isUser;
  final DateTime timestamp;
  final MessageType type;
  final String? mediaUrl;
  final List<String> readBy;

  LumoMessage({
    required this.id,
    required this.text,
    required this.senderId,
    required this.isUser,
    required this.timestamp,
    this.type = MessageType.text,
    this.mediaUrl,
    this.readBy = const [],
  });

  factory LumoMessage.fromAppwriteDoc(
    models.Document doc,
    String currentUserId,
  ) {
    final data = doc.data;
    return LumoMessage(
      id: doc.$id,
      text: (data['content'] as String?) ?? '',
      senderId: (data['sender_id'] as String?) ?? '',
      isUser: data['sender_id'] == currentUserId,
      timestamp:
          DateTime.tryParse((data['timestamp'] as String?) ?? '') ??
          DateTime.now(),
      type: _parseMessageType((data['type'] as String?)),
      mediaUrl: (data['media_url'] as String?),
      readBy: List<String>.from((data['read_by'] as Iterable?) ?? []),
    );
  }

  static MessageType _parseMessageType(String? type) {
    switch (type) {
      case 'image':
        return MessageType.image;
      case 'audio':
        return MessageType.audio;
      case 'video':
        return MessageType.video;
      case 'system':
        return MessageType.system;
      default:
        return MessageType.text;
    }
  }
}

class ChatProvider extends ChangeNotifier {
  final HybridAIManager _aiManager = HybridAIManager();
  final RealChatService _realChat = RealChatService();

  final List<LumoMessage> _messages = [];
  LumoState<List<LumoMessage>> _state = LumoState.success([]);

  // Realtime subscription
  StreamSubscription<models.Document>? _msgSubscription;

  List<LumoMessage> get messages => _messages;
  LumoState<List<LumoMessage>> get state => _state;

  ChatProvider() {
    _aiManager.initialize();
  }

  // --- AI Chat Logic (Compatibility with existing UI) ---

  void sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    final userMsg = LumoMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: text,
      senderId: 'user',
      isUser: true,
      timestamp: DateTime.now(),
    );
    _messages.insert(0, userMsg);
    _state = LumoState.loading();
    notifyListeners();

    try {
      final response = await _aiManager.chat(text);
      final aiMsg = LumoMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        text: response,
        senderId: 'ai',
        isUser: false,
        timestamp: DateTime.now(),
      );
      _messages.insert(0, aiMsg);
      _state = LumoState.success(_messages);
    } catch (e) {
      _state = LumoState.error("AI Core failed: $e");
    }
    notifyListeners();
  }

  // --- Real-time User Chat Logic ---

  Future<void> loadConversation(
    String conversationId,
    String currentUserId,
  ) async {
    _state = LumoState.loading();
    _messages.clear();
    notifyListeners();

    try {
      final docs = await _realChat.getMessages(conversationId: conversationId);
      final fetchedMessages = docs
          .map((doc) => LumoMessage.fromAppwriteDoc(doc, currentUserId))
          .toList();

      _messages.addAll(fetchedMessages);
      _state = LumoState.success(_messages);

      // Listen for new messages
      await _msgSubscription?.cancel();
      _realChat.listenToConversation(conversationId);
      _msgSubscription = _realChat.messages.listen((doc) {
        final newMsg = LumoMessage.fromAppwriteDoc(doc, currentUserId);
        // Avoid duplicates
        if (!_messages.any((m) => m.id == newMsg.id)) {
          _messages.insert(0, newMsg);
          notifyListeners();
        }
      });
    } catch (e) {
      _state = LumoState.error("Failed to load chat: $e");
    }
    notifyListeners();
  }

  Future<void> sendUserMessage({
    required String conversationId,
    required String senderId,
    required String content,
  }) async {
    try {
      await _realChat.sendMessage(
        conversationId: conversationId,
        senderId: senderId,
        content: content,
      );
    } catch (e) {
      debugPrint("❌ ChatProvider: Send failed - $e");
    }
  }

  @override
  void dispose() {
    _msgSubscription?.cancel();
    super.dispose();
  }

  void clearChat() {
    _messages.clear();
    _state = LumoState.success([]);
    notifyListeners();
  }
}
