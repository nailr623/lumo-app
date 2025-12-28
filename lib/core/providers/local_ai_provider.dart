import 'package:flutter/material.dart';
import '../services/model_manager_service.dart';
import '../services/ai/local_ai_service.dart';
import '../state/lumo_state.dart';

class LocalAIProvider extends ChangeNotifier {
  final ModelManagerService _modelManager = ModelManagerService();
  final LocalAIService _aiService = LocalAIService();

  LumoState<void> _state = LumoState.initial();
  double _downloadProgress = 0.0;
  AIModel? _activeModel;

  LumoState<void> get state => _state;
  double get downloadProgress => _downloadProgress;
  AIModel get activeModel => _activeModel ?? _modelManager.activeModel;
  bool get isModelLoaded => _aiService.isReady;

  LocalAIProvider() {
    _init();
  }

  Future<void> _init() async {
    await _modelManager.initialize();
    _activeModel = _modelManager.activeModel;
    notifyListeners();
  }

  Future<void> downloadModel() async {
    _state = LumoState.loading();
    _downloadProgress = 0.0;
    notifyListeners();

    try {
      await _modelManager.downloadModel(
        onProgress: (p) {
          _downloadProgress = p;
          notifyListeners();
        },
      );
      _state = LumoState.success(null);
    } catch (e) {
      _state = LumoState.error("Failed to download model: $e");
    }
    notifyListeners();
  }

  Future<void> loadActiveModel() async {
    if (_activeModel == null) return;

    _state = LumoState.loading();
    notifyListeners();

    try {
      // In a real scenario, filename would be a full path
      await _aiService.loadModel(
        _activeModel!.filename,
      ); // Path resolving needed in Service
      _state = LumoState.success(null);
    } catch (e) {
      _state = LumoState.error("Failed to load AI core: $e");
    }
    notifyListeners();
  }

  Future<void> switchModel(AIModel model) async {
    if (_activeModel == model) return;

    try {
      await _modelManager.setActiveModel(model);
      _activeModel = model;
      // Initialize new model load
      await loadActiveModel();
    } catch (e) {
      _state = LumoState.error("Failed to switch model: $e");
      notifyListeners();
    }
  }
}
