import 'package:flutter/foundation.dart';
import '../../services/model_manager_service.dart';
import 'ai_service_interface.dart';
import '../lumo_model_orchestrator.dart';

class LumoAIEngine {
  static final LumoAIEngine _instance = LumoAIEngine._internal();
  factory LumoAIEngine() => _instance;
  LumoAIEngine._internal();

  final LumoModelOrchestrator _orchestrator = LumoModelOrchestrator();
  final ModelManagerService _modelManager = ModelManagerService();

  // Active State
  bool _isEngineReady = false;

  Future<void> initialize() async {
    debugPrint("🧠 LUMO OMNI ENGINE: Initializing Core...");
    await _modelManager.initialize();
    _isEngineReady = true;
    debugPrint("✅ LUMO OMNI ENGINE: Ready. Neural Link Active.");
  }

  /// The main entry point for generation tasks
  Future<String> generate({
    required String prompt,
    required GenerationType type,
    AIGenerationConfig? config,
  }) async {
    if (!_isEngineReady) throw Exception("Lumo AI Engine not initialized");

    // final effectiveConfig = config ?? const AIGenerationConfig();
    // _currentConfig = effectiveConfig.toMap();

    // 1. Prompt Optimization (The "Lumo Boost" is handled inside Orchestrator)
    if (type == GenerationType.video) {
      return _orchestrator.generateLumoVisual(prompt, isVideo: true);
    } else {
      return _orchestrator.generateLumoVisual(prompt, isVideo: false);
    }
  }

  // Capability Checks
  bool supportsOffline(GenerationType type) {
    // Check if quantized models (TinyLlama/SD-Quantized) are downloaded
    return true; // Simplified for demo
  }
}
