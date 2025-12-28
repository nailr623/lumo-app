import 'package:flutter/material.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import '../state/lumo_state.dart';
import '../services/webrtc_service.dart';

class VideoChatProvider extends ChangeNotifier {
  final WebRTCService _webRTCService = WebRTCService();

  LumoState<void> _state = LumoState.initial();
  CallStatus _callStatus = CallStatus.idle;

  LumoState<void> get state => _state;
  CallStatus get callStatus => _callStatus;

  Stream<MediaStream> get localStream => _webRTCService.localStream;
  Stream<MediaStream> get remoteStream => _webRTCService.remoteStream;

  VideoChatProvider() {
    _webRTCService.callStatus.listen((status) {
      _callStatus = status;
      notifyListeners();
    });
  }

  Future<String?> startCall(String receiverId, String callerId) async {
    _state = LumoState.loading();
    notifyListeners();

    try {
      final callId = await _webRTCService.initiateCall(
        callerId: callerId,
        receiverId: receiverId,
      );
      _state = LumoState.success(null);
      return callId;
    } catch (e) {
      _state = LumoState.error("Failed to start call: $e");
      notifyListeners();
      return null;
    }
  }

  Future<void> answerCall(String callId) async {
    _state = LumoState.loading();
    notifyListeners();

    try {
      await _webRTCService.answerCall(callId);
      _state = LumoState.success(null);
    } catch (e) {
      _state = LumoState.error("Failed to join call: $e");
    }
    notifyListeners();
  }

  Future<void> endCall() async {
    await _webRTCService.endCall();
    _state = LumoState.initial();
    notifyListeners();
  }

  void toggleMic() => _webRTCService.toggleMicrophone();
  void toggleCam() => _webRTCService.toggleCamera();
  void switchCam() => _webRTCService.switchCamera();

  @override
  void dispose() {
    _webRTCService.dispose();
    super.dispose();
  }
}
