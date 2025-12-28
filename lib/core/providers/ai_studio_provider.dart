import 'package:flutter/material.dart';
import '../state/lumo_state.dart';
import '../services/ai_studio_interface.dart';
import '../services/impl/ai_service_impl.dart';
import '../state/result.dart'; // Import Result for typing

class AIStudioProvider extends ChangeNotifier {
  final LumoAIService _service = LumoAIService();
  LumoState<AIGenerationResult> _state = LumoState.initial();

  LumoState<AIGenerationResult> get state => _state;

  Future<void> generate(String prompt, String type, bool useOffline) async {
    _state = LumoState.loading();
    notifyListeners();

    try {
      Result<AIGenerationResult> result;
      if (type == 'image') {
        result = await _service.generateImage(prompt, useOffline: useOffline);
      } else {
        result = await _service.generateVideo(prompt, useOffline: useOffline);
      }

      if (result.isSuccess) {
        _state = LumoState.success(result.data!);
      } else {
        _state = LumoState.error(result.error ?? "GENERATION_FAILED");
      }
    } catch (e) {
      _state = LumoState.error(e.toString());
    }

    notifyListeners();
  }

  void reset() {
    _state = LumoState.initial();
    notifyListeners();
  }
}
