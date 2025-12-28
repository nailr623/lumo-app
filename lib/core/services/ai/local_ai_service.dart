import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:llama_cpp_dart/llama_cpp_dart.dart';
import '../device_performance_service.dart';

/// The Bridge between Flutter UI and REAL Native AI Runtime (via FFI).
class LocalAIService {
  final DevicePerformanceService _deviceService;

  Llama? _llamaProcessor;
  bool _isModelLoaded = false;
  String? _loadedModelPath;

  static final LocalAIService _instance = LocalAIService._internal();
  factory LocalAIService() => _instance;
  LocalAIService._internal() : _deviceService = DevicePerformanceService();

  bool get isReady => _isModelLoaded;

  /// Loads the optimal model for this device.
  /// [modelPath] must be the absolute path to the .gguf file.
  Future<bool> loadModel(String modelPath) async {
    if (_isModelLoaded && _loadedModelPath == modelPath) return true;

    try {
      debugPrint("🧠 CORE: Loading Llama Model via FFI: $modelPath");

      // Check if file exists
      final file = File(modelPath);
      if (!await file.exists()) {
        debugPrint("⛔ CORE ERROR: Model file not found: $modelPath");
        return false;
      }

      // Initialize Llama Processor with error handling
      try {
        _llamaProcessor = Llama(modelPath, ModelParams());
      } catch (e) {
        debugPrint("⛔ CORE ERROR: Failed to initialize Llama: $e");
        debugPrint("💡 TIP: llama_cpp_dart may not work on all devices. Consider using cloud AI as fallback.");
        return false;
      }

      // We can configure context params based on device tier
      final contextSize = _deviceService.currentTier == DeviceTier.low
          ? 1024
          : 2048;

      _isModelLoaded = true;
      _loadedModelPath = modelPath;

      debugPrint("🧠 CORE: Model Loaded Successfully. Context: $contextSize");
      return true;
    } catch (e) {
      debugPrint("⛔ CORE ERROR: Failed to load model: $e");
      _isModelLoaded = false;
      return false;
    }
  }

  /// Sends a prompt to the local engine and returns the response.
  Stream<String> generateTextStream(String prompt) async* {
    if (!_isModelLoaded || _llamaProcessor == null) {
      yield "System: AI Model not loaded. Please download a model first.";
      return;
    }

    try {
      debugPrint("🧠 CORE: Inference Start -> $prompt");

      // Type-safe stream handling
      final dynamic processor = _llamaProcessor;
      if (processor == null) {
        yield "Error: Model processor is null";
        return;
      }

      try {
        final stream = processor.prompt(prompt) as Stream<String>;
        await for (final token in stream) {
          yield token;
        }
      } catch (e) {
        debugPrint("⛔ CORE ERROR: Stream error: $e");
        yield " [Error: Failed to generate response. $e] ";
      }
    } catch (e) {
      debugPrint("⛔ CORE ERROR: Inference Interrupted: $e");
      yield " [System Error: $e] ";
    }
  }

  /// Non-streaming convenience method
  Future<String> generateText(String prompt) async {
    if (!_isModelLoaded || _llamaProcessor == null) {
      return "Error: AI not loaded.";
    }

    final buffer = StringBuffer();
    await for (final chunk in generateTextStream(prompt)) {
      buffer.write(chunk);
    }
    return buffer.toString();
  }

  /// Unloads model to free RAM
  Future<void> stopEngine() async {
    try {
      _llamaProcessor?.dispose();
      _llamaProcessor = null;
      _isModelLoaded = false;
      debugPrint("🧠 CORE: Engine Stopped & Memory Freed");
    } catch (e) {
      debugPrint("⚠️ CORE: Error stopping engine: $e");
    }
  }
}
