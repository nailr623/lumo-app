import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'signaling_service.dart';
import 'webrtc_manager.dart';

enum MatchState {
  idle,
  searching,
  matched,
  connected,
  ended,
}

/// Random Match Service - Azar/Ome TV style
/// Handles random user matching for video chat
class RandomMatchService {
  static final RandomMatchService _instance = RandomMatchService._internal();
  factory RandomMatchService() => _instance;
  RandomMatchService._internal();

  final SignalingService _signaling = SignalingService();
  final WebRTCManager _webrtc = WebRTCManager();

  final _matchStateController = StreamController<MatchState>.broadcast();
  final _partnerInfoController = StreamController<Map<String, dynamic>>.broadcast();

  Stream<MatchState> get matchState => _matchStateController.stream;
  Stream<Map<String, dynamic>> get partnerInfo => _partnerInfoController.stream;

  MatchState _currentState = MatchState.idle;
  MatchState get currentState => _currentState;

  String? _currentPartnerId;
  String? _myUserId;
  bool _isInitiator = false;

  /// Initialize the service
  Future<void> initialize(String userId, {String? gender, String? country}) async {
    try {
      debugPrint('🚀 Initializing Random Match Service for: $userId');
      _myUserId = userId;

      // Connect to signaling server with metadata
      await _signaling.connect(userId, gender: gender, country: country);

      // Initialize WebRTC
      await _webrtc.initialize(userId);

      // Listen to signaling messages
      _signaling.messages.listen(_handleSignalingMessage);

      // Listen to WebRTC state
      _webrtc.callState.listen((state) {
        if (state == CallState.connected) {
          _updateState(MatchState.connected);
        } else if (state == CallState.ended || state == CallState.error) {
          _updateState(MatchState.ended);
        }
      });

      debugPrint('✅ Random Match Service initialized');
    } catch (e) {
      debugPrint('❌ Failed to initialize Random Match Service: $e');
      rethrow;
    }
  }

  /// Start searching for a random match
  Future<void> findMatch() async {
    try {
      debugPrint('🔍 Searching for random match...');
      _updateState(MatchState.searching);

      // Send find-match request to server
      _signaling.sendMessage({
        'type': 'find-match',
        'from': _myUserId,
      });
    } catch (e) {
      debugPrint('❌ Failed to find match: $e');
      _updateState(MatchState.idle);
      rethrow;
    }
  }

  /// Cancel current search
  Future<void> cancelSearch() async {
    try {
      debugPrint('❌ Cancelling search...');

      _signaling.sendMessage({
        'type': 'cancel-search',
        'from': _myUserId,
      });

      _updateState(MatchState.idle);
    } catch (e) {
      debugPrint('❌ Failed to cancel search: $e');
    }
  }

  /// Skip to next match (like Azar/Ome TV)
  Future<void> nextMatch() async {
    try {
      debugPrint('⏭️ Finding next match...');

      // End current call
      await _webrtc.endCall();

      // Request new match
      _signaling.sendMessage({
        'type': 'next-match',
        'from': _myUserId,
      });

      _updateState(MatchState.searching);
    } catch (e) {
      debugPrint('❌ Failed to find next match: $e');
      _updateState(MatchState.idle);
    }
  }

  /// End current match
  Future<void> endMatch() async {
    try {
      debugPrint('📴 Ending match...');

      // End WebRTC call
      await _webrtc.endCall();

      // Notify server
      _signaling.sendMessage({
        'type': 'end-call',
        'from': _myUserId,
      });

      _currentPartnerId = null;
      _updateState(MatchState.idle);
    } catch (e) {
      debugPrint('❌ Failed to end match: $e');
    }
  }

  /// Handle signaling messages
  Future<void> _handleSignalingMessage(Map<String, dynamic> message) async {
    final type = message['type'] as String;

    try {
      switch (type) {
        case 'searching':
          // Still searching, update queue position
          final position = message['queuePosition'] as int?;
          debugPrint('🔍 Searching... Queue position: $position');
          break;

        case 'match-found':
          // Match found!
          _currentPartnerId = message['partnerId'] as String;
          _isInitiator = message['initiator'] as bool;

          debugPrint('🎉 Match found! Partner: $_currentPartnerId (Initiator: $_isInitiator)');
          _updateState(MatchState.matched);

          // Emit partner info (can be enhanced with real data)
          _partnerInfoController.add({
            'partnerId': _currentPartnerId,
            'name': 'Anonymous',
            'country': 'Unknown',
          });

          // Start WebRTC call
          if (_isInitiator) {
            // Wait a bit for both peers to be ready
            await Future<void>.delayed(const Duration(milliseconds: 500));
            await _webrtc.startCall(_currentPartnerId!);
          }
          break;

        case 'partner-next':
          // Partner moved to next match
          debugPrint('⏭️ Partner moved to next match');
          await _webrtc.endCall();
          _updateState(MatchState.ended);
          break;

        case 'partner-disconnected':
          // Partner disconnected
          debugPrint('👋 Partner disconnected');
          await _webrtc.endCall();
          _updateState(MatchState.ended);
          break;

        case 'call-ended':
          // Call ended by partner
          debugPrint('📴 Call ended by partner');
          await _webrtc.endCall();
          _updateState(MatchState.ended);
          break;

        case 'error':
          // Error occurred
          final errorMsg = message['message'] as String?;
          debugPrint('❌ Error: $errorMsg');
          _updateState(MatchState.ended);
          break;

        default:
          // Let WebRTC manager handle other messages
          break;
      }
    } catch (e) {
      debugPrint('❌ Error handling signaling message: $e');
    }
  }

  /// Update match state
  void _updateState(MatchState state) {
    _currentState = state;
    _matchStateController.add(state);
    debugPrint('📊 Match state: $state');
  }

  /// Get WebRTC streams
  Stream<MediaStream> get localStream => _webrtc.localStream;
  Stream<MediaStream> get remoteStream => _webrtc.remoteStream;

  /// WebRTC controls
  void toggleMicrophone() => _webrtc.toggleMicrophone();
  void toggleCamera() => _webrtc.toggleCamera();
  Future<void> switchCamera() => _webrtc.switchCamera();

  /// Dispose
  Future<void> dispose() async {
    await _webrtc.dispose();
    await _signaling.disconnect();
    await _matchStateController.close();
    await _partnerInfoController.close();
  }
}
