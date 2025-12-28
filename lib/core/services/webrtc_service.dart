import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'appwrite_service.dart';
import 'package:appwrite/appwrite.dart';
import '../config/appwrite_config.dart';

enum CallStatus { idle, calling, ringing, connecting, connected, ended }

/// WebRTC Service - Handles real P2P video calling
/// Uses Appwrite for signaling
class WebRTCService {
  static final WebRTCService _instance = WebRTCService._internal();
  factory WebRTCService() => _instance;
  WebRTCService._internal();

  final _appwrite = AppwriteService();

  RTCPeerConnection? _peerConnection;
  MediaStream? _localStream;
  MediaStream? _remoteStream;
  RealtimeSubscription? _callSubscription;

  final _localStreamController = StreamController<MediaStream>.broadcast();
  final _remoteStreamController = StreamController<MediaStream>.broadcast();
  final _callStatusController = StreamController<CallStatus>.broadcast();

  Stream<MediaStream> get localStream => _localStreamController.stream;
  Stream<MediaStream> get remoteStream => _remoteStreamController.stream;
  Stream<CallStatus> get callStatus => _callStatusController.stream;

  String? _currentCallId;
  CallStatus _status = CallStatus.idle;

  /// Get current call status synchronously
  CallStatus get currentStatus => _status;

  // ICE Servers Configuration
  final Map<String, dynamic> _iceServers = {
    'iceServers': [
      {'urls': 'stun:stun.l.google.com:19302'},
      {'urls': 'stun:stun1.l.google.com:19302'},
      // Add TURN server if needed
      // {
      //   'urls': 'turn:your-turn-server.com:3478',
      //   'username': 'username',
      //   'credential': 'password'
      // },
    ],
  };

  final Map<String, dynamic> _mediaConstraints = {
    'audio': true,
    'video': {
      'facingMode': 'user',
      'width': {'ideal': 1280},
      'height': {'ideal': 720},
    },
  };

  /// Initiate a call to another user
  Future<String> initiateCall({
    required String callerId,
    required String receiverId,
  }) async {
    try {
      _updateStatus(CallStatus.calling);

      // Create call document in Appwrite
      final callId = _generateId();
      final now = DateTime.now().toIso8601String();

      await _appwrite.databases.createDocument(
        databaseId: AppwriteConfig.databaseId,
        collectionId: AppwriteConfig.callsCollectionId,
        documentId: callId,
        data: {
          'call_id': callId,
          'caller_id': callerId,
          'receiver_id': receiverId,
          'status': 'ringing',
          'created_at': now,
        },
      );

      _currentCallId = callId;

      // Get local media stream
      _localStream = await navigator.mediaDevices.getUserMedia(
        _mediaConstraints,
      );
      _localStreamController.add(_localStream!);

      // Create peer connection
      _peerConnection = await createPeerConnection(_iceServers);

      // Add local stream to peer connection
      _localStream!.getTracks().forEach((track) {
        _peerConnection!.addTrack(track, _localStream!);
      });

      // Set up ICE candidate handler
      _peerConnection!.onIceCandidate = (RTCIceCandidate candidate) async {
        await _addIceCandidate(callId, candidate, true);
      };

      // Set up remote stream handler
      _peerConnection!.onTrack = (RTCTrackEvent event) {
        if (event.streams.isNotEmpty) {
          _remoteStream = event.streams[0];
          _remoteStreamController.add(_remoteStream!);
        }
      };

      // Create and set local offer
      final offer = await _peerConnection!.createOffer();
      await _peerConnection!.setLocalDescription(offer);

      // Save offer to Appwrite
      await _appwrite.databases.updateDocument(
        databaseId: AppwriteConfig.databaseId,
        collectionId: AppwriteConfig.callsCollectionId,
        documentId: callId,
        data: {'offer': offer.sdp},
      );

      // Listen for answer
      _listenToCallSignaling(callId);

      debugPrint('📞 Call initiated: $callId');
      return callId;
    } catch (e) {
      debugPrint('❌ Failed to initiate call: $e');
      _updateStatus(CallStatus.ended);
      rethrow;
    }
  }

  /// Answer an incoming call
  Future<void> answerCall(String callId) async {
    try {
      _updateStatus(CallStatus.connecting);
      _currentCallId = callId;

      final call = await _appwrite.databases.getDocument(
        databaseId: AppwriteConfig.databaseId,
        collectionId: AppwriteConfig.callsCollectionId,
        documentId: callId,
      );

      // Get local media stream
      _localStream = await navigator.mediaDevices.getUserMedia(
        _mediaConstraints,
      );
      _localStreamController.add(_localStream!);

      // Create peer connection
      _peerConnection = await createPeerConnection(_iceServers);

      // Add local stream
      _localStream!.getTracks().forEach((track) {
        _peerConnection!.addTrack(track, _localStream!);
      });

      // Set up handlers
      _peerConnection!.onIceCandidate = (RTCIceCandidate candidate) async {
        await _addIceCandidate(callId, candidate, false);
      };

      _peerConnection!.onTrack = (RTCTrackEvent event) {
        if (event.streams.isNotEmpty) {
          _remoteStream = event.streams[0];
          _remoteStreamController.add(_remoteStream!);
          _updateStatus(CallStatus.connected);
        }
      };

      // Set remote description (offer)
      if (call.data['offer'] != null) {
        await _peerConnection!.setRemoteDescription(
          RTCSessionDescription(call.data['offer'] as String, 'offer'),
        );
      }

      // Create and set answer
      final answer = await _peerConnection!.createAnswer();
      await _peerConnection!.setLocalDescription(answer);

      // Save answer to Appwrite
      await _appwrite.databases.updateDocument(
        databaseId: 'lumo_db',
        collectionId: 'video_calls',
        documentId: callId,
        data: {
          'answer': answer.sdp,
          'status': 'active',
          'answered_at': DateTime.now().toIso8601String(),
        },
      );

      // Apply ICE candidates from caller
      if (call.data['ice_candidates_caller'] != null) {
        final callerCandidates =
            call.data['ice_candidates_caller'] as List<dynamic>;
        for (var candidateData in callerCandidates) {
          final data = candidateData as Map<String, dynamic>;
          final candidate = RTCIceCandidate(
            data['candidate'] as String?,
            data['sdpMid'] as String?,
            data['sdpMLineIndex'] as int?,
          );
          await _peerConnection!.addCandidate(candidate);
        }
      }

      _listenToCallSignaling(callId);
      debugPrint('✅ Call answered: $callId');
    } catch (e) {
      debugPrint('❌ Failed to answer call: $e');
      await rejectCall(callId);
      rethrow;
    }
  }

  /// Reject an incoming call
  Future<void> rejectCall(String callId) async {
    try {
      await _appwrite.databases.updateDocument(
        databaseId: AppwriteConfig.databaseId,
        collectionId: AppwriteConfig.callsCollectionId,
        documentId: callId,
        data: {
          'status': 'rejected',
          'ended_at': DateTime.now().toIso8601String(),
        },
      );

      _cleanup();
      debugPrint('📵 Call rejected: $callId');
    } catch (e) {
      debugPrint('❌ Failed to reject call: $e');
    }
  }

  /// End an active call
  Future<void> endCall() async {
    if (_currentCallId == null) return;

    try {
      await _appwrite.databases.updateDocument(
        databaseId: AppwriteConfig.databaseId,
        collectionId: AppwriteConfig.callsCollectionId,
        documentId: _currentCallId!,
        data: {'status': 'ended', 'ended_at': DateTime.now().toIso8601String()},
      );

      _cleanup();
      debugPrint('📴 Call ended: $_currentCallId');
    } catch (e) {
      debugPrint('❌ Failed to end call: $e');
    }
  }

  /// Listen to call signaling (offer/answer/ICE candidates)
  void _listenToCallSignaling(String callId) {
    _callSubscription?.close();

    final channel =
        'databases.${AppwriteConfig.databaseId}.collections.${AppwriteConfig.callsCollectionId}.documents.$callId';
    _callSubscription = _appwrite.realtime.subscribe([channel]);

    _callSubscription!.stream.listen((response) async {
      final data = response.payload;

      // Handle answer (for caller)
      final remoteDesc = await _peerConnection?.getRemoteDescription();
      if (data['answer'] != null && remoteDesc == null) {
        await _peerConnection!.setRemoteDescription(
          RTCSessionDescription(data['answer'] as String, 'answer'),
        );
        _updateStatus(CallStatus.connected);
      }

      // Handle ICE candidates from receiver
      if (data['ice_candidates_receiver'] != null) {
        final receiverCandidates =
            data['ice_candidates_receiver'] as List<dynamic>;
        for (var candidateData in receiverCandidates) {
          final candidateMap = candidateData as Map<String, dynamic>;
          final candidate = RTCIceCandidate(
            candidateMap['candidate'] as String?,
            candidateMap['sdpMid'] as String?,
            candidateMap['sdpMLineIndex'] as int?,
          );
          await _peerConnection!.addCandidate(candidate);
        }
      }

      // Handle call status changes
      if (data['status'] == 'ended' || data['status'] == 'rejected') {
        _cleanup();
      }
    });
  }

  /// Add ICE candidate to Appwrite
  Future<void> _addIceCandidate(
    String callId,
    RTCIceCandidate candidate,
    bool isCaller,
  ) async {
    try {
      final call = await _appwrite.databases.getDocument(
        databaseId: AppwriteConfig.databaseId,
        collectionId: AppwriteConfig.callsCollectionId,
        documentId: callId,
      );

      final field = isCaller
          ? 'ice_candidates_caller'
          : 'ice_candidates_receiver';
      final fieldData = call.data[field];
      List<Map<String, dynamic>> candidates = fieldData != null
          ? List<Map<String, dynamic>>.from(fieldData as List<dynamic>)
          : [];

      candidates.add({
        'candidate': candidate.candidate,
        'sdpMid': candidate.sdpMid,
        'sdpMLineIndex': candidate.sdpMLineIndex,
      });

      await _appwrite.databases.updateDocument(
        databaseId: AppwriteConfig.databaseId,
        collectionId: AppwriteConfig.callsCollectionId,
        documentId: callId,
        data: {field: candidates},
      );
    } catch (e) {
      debugPrint('❌ Failed to add ICE candidate: $e');
    }
  }

  /// Toggle microphone
  void toggleMicrophone() {
    if (_localStream != null) {
      final audioTrack = _localStream!.getAudioTracks().first;
      audioTrack.enabled = !audioTrack.enabled;
    }
  }

  /// Toggle camera
  void toggleCamera() {
    if (_localStream != null) {
      final videoTrack = _localStream!.getVideoTracks().first;
      videoTrack.enabled = !videoTrack.enabled;
    }
  }

  /// Switch camera (front/back)
  Future<void> switchCamera() async {
    if (_localStream != null) {
      final videoTrack = _localStream!.getVideoTracks().first;
      await Helper.switchCamera(videoTrack);
    }
  }

  /// Update call status
  void _updateStatus(CallStatus status) {
    _status = status;
    _callStatusController.add(status);
  }

  /// Cleanup resources
  void _cleanup() {
    _localStream?.dispose();
    _remoteStream?.dispose();
    _peerConnection?.close();
    _callSubscription?.close();

    _localStream = null;
    _remoteStream = null;
    _peerConnection = null;
    _currentCallId = null;

    _updateStatus(CallStatus.ended);
  }

  /// Dispose all resources
  void dispose() {
    _cleanup();
    _localStreamController.close();
    _remoteStreamController.close();
    _callStatusController.close();
  }

  String _generateId() {
    return DateTime.now().millisecondsSinceEpoch.toString() +
        (1000 + (DateTime.now().microsecond % 9000)).toString();
  }
}
