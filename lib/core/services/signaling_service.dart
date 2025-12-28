import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:web_socket_channel/status.dart' as status;
import '../config/infrastructure_config.dart';

/// Signaling Service for WebRTC
/// Handles WebSocket communication for call signaling
class SignalingService {
  static final SignalingService _instance = SignalingService._internal();
  factory SignalingService() => _instance;
  SignalingService._internal();

  WebSocketChannel? _channel;
  String? _userId;
  bool _isConnected = false;

  final _messageController = StreamController<Map<String, dynamic>>.broadcast();
  final _connectionController = StreamController<bool>.broadcast();

  Stream<Map<String, dynamic>> get messages => _messageController.stream;
  Stream<bool> get connectionStatus => _connectionController.stream;
  bool get isConnected => _isConnected;

  /// Connect to signaling server
  /// For production, replace with your WebSocket server URL
  Future<void> connect(String userId, {String? gender, String? country}) async {
    if (_isConnected) {
      debugPrint('⚠️ Already connected to signaling server');
      return;
    }

    try {
      _userId = userId;

      // TODO: Replace with your actual signaling server URL
      // For now, using a mock URL - you need to deploy a signaling server
      final wsUrl = _getSignalingServerUrl();

      debugPrint('🔌 Connecting to signaling server: $wsUrl');

      _channel = WebSocketChannel.connect(Uri.parse(wsUrl));

      // Send registration message with metadata
      _send({
        'type': 'register',
        'userId': userId,
        'gender': gender ?? 'any',
        'country': country ?? 'unknown',
      });

      // Listen to messages
      _channel!.stream.listen(
        (message) {
          try {
            final data = jsonDecode(message as String) as Map<String, dynamic>;
            debugPrint('📨 Received: ${data['type']}');
            _messageController.add(data);
          } catch (e) {
            debugPrint('❌ Failed to parse message: $e');
          }
        },
        onDone: () {
          debugPrint('🔌 WebSocket connection closed');
          _handleDisconnect();
        },
        onError: (Object error) {
          debugPrint('❌ WebSocket error: $error');
          _handleDisconnect();
        },
      );

      _isConnected = true;
      _connectionController.add(true);
      debugPrint('✅ Connected to signaling server');
    } catch (e) {
      debugPrint('❌ Failed to connect to signaling server: $e');
      _handleDisconnect();
      rethrow;
    }
  }

  /// Send offer to peer
  void sendOffer(String targetUserId, String sdp) {
    _send({'type': 'offer', 'from': _userId, 'to': targetUserId, 'sdp': sdp});
  }

  /// Send answer to peer
  void sendAnswer(String targetUserId, String sdp) {
    _send({'type': 'answer', 'from': _userId, 'to': targetUserId, 'sdp': sdp});
  }

  /// Send ICE candidate to peer
  void sendIceCandidate(
    String targetUserId,
    String candidate,
    String? sdpMid,
    int? sdpMLineIndex,
  ) {
    _send({
      'type': 'ice-candidate',
      'from': _userId,
      'to': targetUserId,
      'candidate': candidate,
      'sdpMid': sdpMid,
      'sdpMLineIndex': sdpMLineIndex,
    });
  }

  /// Send call request
  void sendCallRequest(String targetUserId) {
    _send({'type': 'call-request', 'from': _userId, 'to': targetUserId});
  }

  /// Send call response (accept/reject)
  void sendCallResponse(String targetUserId, bool accepted) {
    _send({
      'type': 'call-response',
      'from': _userId,
      'to': targetUserId,
      'accepted': accepted,
    });
  }

  /// Send end call signal
  void sendEndCall(String targetUserId) {
    _send({'type': 'end-call', 'from': _userId, 'to': targetUserId});
  }

  /// Send generic message (public for RandomMatchService)
  void sendMessage(Map<String, dynamic> message) {
    _send(message);
  }

  /// Send generic message (internal)
  void _send(Map<String, dynamic> message) {
    if (!_isConnected || _channel == null) {
      debugPrint('⚠️ Cannot send message: Not connected');
      return;
    }

    try {
      final jsonMessage = jsonEncode(message);
      _channel!.sink.add(jsonMessage);
      debugPrint('📤 Sent: ${message['type']}');
    } catch (e) {
      debugPrint('❌ Failed to send message: $e');
    }
  }

  /// Handle disconnection
  void _handleDisconnect() {
    _isConnected = false;
    _connectionController.add(false);
    _channel = null;
  }

  /// Disconnect from signaling server
  Future<void> disconnect() async {
    if (!_isConnected) return;

    try {
      await _channel?.sink.close(status.goingAway);
      _handleDisconnect();
      debugPrint('👋 Disconnected from signaling server');
    } catch (e) {
      debugPrint('❌ Error disconnecting: $e');
    }
  }

  /// Dispose resources
  void dispose() {
    disconnect();
    _messageController.close();
    _connectionController.close();
  }

  /// Get signaling server URL
  /// Uses centralized infrastructure configuration
  String _getSignalingServerUrl() {
    return InfrastructureConfig.signalingServerUrl;
  }
}
