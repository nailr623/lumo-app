import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'signaling_service.dart';

enum CallState {
  idle,
  calling,
  ringing,
  connecting,
  connected,
  ended,
  error,
}

/// WebRTC Manager - Production-ready implementation
/// Handles peer-to-peer video calls with proper error handling
class WebRTCManager {
  static final WebRTCManager _instance = WebRTCManager._internal();
  factory WebRTCManager() => _instance;
  WebRTCManager._internal();

  final SignalingService _signaling = SignalingService();

  RTCPeerConnection? _peerConnection;
  MediaStream? _localStream;
  MediaStream? _remoteStream;

  final _localStreamController = StreamController<MediaStream>.broadcast();
  final _remoteStreamController = StreamController<MediaStream>.broadcast();
  final _callStateController = StreamController<CallState>.broadcast();

  Stream<MediaStream> get localStream => _localStreamController.stream;
  Stream<MediaStream> get remoteStream => _remoteStreamController.stream;
  Stream<CallState> get callState => _callStateController.stream;

  CallState _currentState = CallState.idle;
  CallState get currentState => _currentState;

  String? _currentPeerId;
  bool _isMicMuted = false;
  bool _isCameraOff = false;

  // ICE Servers configuration - FREE STUN/TURN servers
  final Map<String, dynamic> _iceServers = {
    'iceServers': [
      // Google STUN servers (free, unlimited)
      {'urls': 'stun:stun.l.google.com:19302'},
      {'urls': 'stun:stun1.l.google.com:19302'},
      {'urls': 'stun:stun2.l.google.com:19302'},
      {'urls': 'stun:stun3.l.google.com:19302'},
      {'urls': 'stun:stun4.l.google.com:19302'},
      
      // Cloudflare STUN (free, unlimited)
      {'urls': 'stun:stun.cloudflare.com:3478'},
      
      // Twilio STUN (free)
      {'urls': 'stun:global.stun.twilio.com:3478'},
      
      // Open Relay TURN servers (FREE - metered.ca)
      // These are production-ready free TURN servers
      {
        'urls': 'turn:openrelay.metered.ca:80',
        'username': 'openrelayproject',
        'credential': 'openrelayproject',
      },
      {
        'urls': 'turn:openrelay.metered.ca:443',
        'username': 'openrelayproject',
        'credential': 'openrelayproject',
      },
      {
        'urls': 'turn:openrelay.metered.ca:443?transport=tcp',
        'username': 'openrelayproject',
        'credential': 'openrelayproject',
      },
    ],
  };

  final Map<String, dynamic> _mediaConstraints = {
    'audio': true,
    'video': {
      'facingMode': 'user',
      'width': {'ideal': 1280, 'max': 1920},
      'height': {'ideal': 720, 'max': 1080},
      'frameRate': {'ideal': 30, 'max': 60},
    },
  };

  /// Initialize WebRTC Manager
  Future<void> initialize(String userId) async {
    try {
      debugPrint('🚀 Initializing WebRTC Manager for user: $userId');

      // Connect to signaling server
      await _signaling.connect(userId);

      // Listen to signaling messages
      _signaling.messages.listen(_handleSignalingMessage);

      debugPrint('✅ WebRTC Manager initialized');
    } catch (e) {
      debugPrint('❌ Failed to initialize WebRTC Manager: $e');
      _updateState(CallState.error);
      rethrow;
    }
  }

  /// Start a call to another user
  Future<void> startCall(String targetUserId) async {
    try {
      debugPrint('📞 Starting call to: $targetUserId');
      _updateState(CallState.calling);
      _currentPeerId = targetUserId;

      // Get local media stream
      await _getLocalStream();

      // Create peer connection
      await _createPeerConnection();

      // Create and send offer
      final offer = await _peerConnection!.createOffer();
      await _peerConnection!.setLocalDescription(offer);

      _signaling.sendOffer(targetUserId, offer.sdp!);

      debugPrint('✅ Offer sent to: $targetUserId');
    } catch (e) {
      debugPrint('❌ Failed to start call: $e');
      _updateState(CallState.error);
      await endCall();
      rethrow;
    }
  }

  /// Answer an incoming call
  Future<void> answerCall(String callerId) async {
    try {
      debugPrint('📞 Answering call from: $callerId');
      _updateState(CallState.connecting);
      _currentPeerId = callerId;

      // Get local media stream
      await _getLocalStream();

      // Peer connection should already be created from offer
      // If not, create it now
      if (_peerConnection == null) {
        await _createPeerConnection();
      }

      // Create and send answer
      final answer = await _peerConnection!.createAnswer();
      await _peerConnection!.setLocalDescription(answer);

      _signaling.sendAnswer(callerId, answer.sdp!);
      _signaling.sendCallResponse(callerId, true);

      debugPrint('✅ Answer sent to: $callerId');
    } catch (e) {
      debugPrint('❌ Failed to answer call: $e');
      _updateState(CallState.error);
      await endCall();
      rethrow;
    }
  }

  /// Reject an incoming call
  Future<void> rejectCall(String callerId) async {
    try {
      _signaling.sendCallResponse(callerId, false);
      await _cleanup();
      debugPrint('📵 Call rejected from: $callerId');
    } catch (e) {
      debugPrint('❌ Failed to reject call: $e');
    }
  }

  /// End the current call
  Future<void> endCall() async {
    try {
      if (_currentPeerId != null) {
        _signaling.sendEndCall(_currentPeerId!);
      }
      await _cleanup();
      debugPrint('📴 Call ended');
    } catch (e) {
      debugPrint('❌ Failed to end call: $e');
    }
  }

  /// Toggle microphone
  void toggleMicrophone() {
    if (_localStream == null) return;

    final audioTracks = _localStream!.getAudioTracks();
    if (audioTracks.isNotEmpty) {
      _isMicMuted = !_isMicMuted;
      audioTracks.first.enabled = !_isMicMuted;
      debugPrint('🎤 Microphone ${_isMicMuted ? "muted" : "unmuted"}');
    }
  }

  /// Toggle camera
  void toggleCamera() {
    if (_localStream == null) return;

    final videoTracks = _localStream!.getVideoTracks();
    if (videoTracks.isNotEmpty) {
      _isCameraOff = !_isCameraOff;
      videoTracks.first.enabled = !_isCameraOff;
      debugPrint('📹 Camera ${_isCameraOff ? "off" : "on"}');
    }
  }

  /// Switch camera (front/back)
  Future<void> switchCamera() async {
    if (_localStream == null) return;

    final videoTracks = _localStream!.getVideoTracks();
    if (videoTracks.isNotEmpty) {
      await Helper.switchCamera(videoTracks.first);
      debugPrint('🔄 Camera switched');
    }
  }

  /// Get local media stream
  Future<void> _getLocalStream() async {
    try {
      _localStream = await navigator.mediaDevices.getUserMedia(
        _mediaConstraints,
      );
      _localStreamController.add(_localStream!);
      debugPrint('✅ Local stream acquired');
    } catch (e) {
      debugPrint('❌ Failed to get local stream: $e');
      rethrow;
    }
  }

  /// Create peer connection
  Future<void> _createPeerConnection() async {
    try {
      _peerConnection = await createPeerConnection(_iceServers);

      // Add local stream tracks
      if (_localStream != null) {
        _localStream!.getTracks().forEach((track) {
          _peerConnection!.addTrack(track, _localStream!);
        });
      }

      // Handle ICE candidates
      _peerConnection!.onIceCandidate = (RTCIceCandidate candidate) {
        if (_currentPeerId != null && candidate.candidate != null) {
          _signaling.sendIceCandidate(
            _currentPeerId!,
            candidate.candidate!,
            candidate.sdpMid,
            candidate.sdpMLineIndex,
          );
        }
      };

      // Handle remote stream
      _peerConnection!.onTrack = (RTCTrackEvent event) {
        if (event.streams.isNotEmpty) {
          _remoteStream = event.streams[0];
          _remoteStreamController.add(_remoteStream!);
          _updateState(CallState.connected);
          debugPrint('✅ Remote stream received');
        }
      };

      // Handle connection state changes
      _peerConnection!.onConnectionState = (RTCPeerConnectionState state) {
        debugPrint('🔌 Connection state: $state');
        
        switch (state) {
          case RTCPeerConnectionState.RTCPeerConnectionStateConnected:
            _updateState(CallState.connected);
            break;
          case RTCPeerConnectionState.RTCPeerConnectionStateDisconnected:
          case RTCPeerConnectionState.RTCPeerConnectionStateFailed:
          case RTCPeerConnectionState.RTCPeerConnectionStateClosed:
            _updateState(CallState.ended);
            _cleanup();
            break;
          default:
            break;
        }
      };

      debugPrint('✅ Peer connection created');
    } catch (e) {
      debugPrint('❌ Failed to create peer connection: $e');
      rethrow;
    }
  }

  /// Handle signaling messages
  Future<void> _handleSignalingMessage(Map<String, dynamic> message) async {
    final type = message['type'] as String;
    final from = message['from'] as String?;

    try {
      switch (type) {
        case 'call-request':
          _updateState(CallState.ringing);
          _currentPeerId = from;
          debugPrint('📞 Incoming call from: $from');
          break;

        case 'call-response':
          final accepted = message['accepted'] as bool;
          if (!accepted) {
            debugPrint('📵 Call rejected by: $from');
            await _cleanup();
          }
          break;

        case 'offer':
          if (_peerConnection == null) {
            await _createPeerConnection();
          }
          
          final sdp = message['sdp'] as String;
          await _peerConnection!.setRemoteDescription(
            RTCSessionDescription(sdp, 'offer'),
          );
          debugPrint('✅ Offer received from: $from');
          break;

        case 'answer':
          final sdp = message['sdp'] as String;
          await _peerConnection!.setRemoteDescription(
            RTCSessionDescription(sdp, 'answer'),
          );
          debugPrint('✅ Answer received from: $from');
          break;

        case 'ice-candidate':
          final candidate = RTCIceCandidate(
            message['candidate'] as String?,
            message['sdpMid'] as String?,
            message['sdpMLineIndex'] as int?,
          );
          await _peerConnection?.addCandidate(candidate);
          debugPrint('✅ ICE candidate added from: $from');
          break;

        case 'end-call':
          debugPrint('📴 Call ended by: $from');
          await _cleanup();
          break;

        default:
          debugPrint('⚠️ Unknown message type: $type');
      }
    } catch (e) {
      debugPrint('❌ Error handling signaling message: $e');
    }
  }

  /// Update call state
  void _updateState(CallState state) {
    _currentState = state;
    _callStateController.add(state);
    debugPrint('📊 Call state: $state');
  }

  /// Cleanup resources
  Future<void> _cleanup() async {
    _localStream?.dispose();
    _remoteStream?.dispose();
    await _peerConnection?.close();

    _localStream = null;
    _remoteStream = null;
    _peerConnection = null;
    _currentPeerId = null;
    _isMicMuted = false;
    _isCameraOff = false;

    _updateState(CallState.idle);
  }

  /// Dispose all resources
  Future<void> dispose() async {
    await _cleanup();
    await _signaling.disconnect();
    await _localStreamController.close();
    await _remoteStreamController.close();
    await _callStateController.close();
  }
}
