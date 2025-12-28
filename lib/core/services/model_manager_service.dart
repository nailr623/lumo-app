import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';
import 'package:dio/dio.dart';

enum AIModel {
  llama2('Llama 2 (7B)', 'llama-2-7b-chat.Q4_K_M.gguf', 4096),
  phi3('Phi-3 Mini', 'phi3-mini-4k-instruct.gguf', 2400),
  tinyLlama('TinyLlama (1.1B)', 'tinyllama-1.1b-chat.Q4_K_M.gguf', 600);

  final String displayName;
  final String filename;
  final int minRamMb;

  const AIModel(this.displayName, this.filename, this.minRamMb);
}

class ModelManagerService {
  static final ModelManagerService _instance = ModelManagerService._internal();
  factory ModelManagerService() => _instance;
  ModelManagerService._internal();

  AIModel _activeModel = AIModel.tinyLlama; // Default to lightweight

  AIModel get activeModel => _activeModel;

  /// Check which models are physically available on disk
  Future<List<AIModel>> getAvailableModels() async {
    final available = <AIModel>[];
    for (var model in AIModel.values) {
      final exists = await _checkModelExists(model.filename);
      if (exists) {
        available.add(model);
      }
    }
    return available;
  }

  Future<bool> _checkModelExists(String filename) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final modelPath = '${dir.path}/models/$filename';
      final file = File(modelPath);
      final exists = await file.exists();
      debugPrint('📁 Model check: $filename -> ${exists ? "EXISTS" : "NOT FOUND"}');
      return exists;
    } catch (e) {
      debugPrint('⚠️ Error checking model: $e');
      return false;
    }
  }

  Future<void> setActiveModel(AIModel model) async {
    debugPrint("🧠 Switching Active AI Model to: ${model.displayName}");
    _activeModel = model;

    // Persist preference
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('selected_ai_model', model.name);
  }

  /// Download the model with progress tracking
  Future<void> downloadModel({
    required void Function(double) onProgress,
  }) async {
    final model = _activeModel;
    final filename = model.filename;
    
    // Check if already exists
    final exists = await _checkModelExists(filename);
    if (exists) {
      debugPrint("✅ Model already exists: $filename");
      onProgress(1.0);
      return;
    }

    try {
      debugPrint("⬇️ Starting Model Download: $filename");
      
      final dir = await getApplicationDocumentsDirectory();
      final modelsDir = Directory('${dir.path}/models');
      
      // Create models directory if it doesn't exist
      if (!await modelsDir.exists()) {
        await modelsDir.create(recursive: true);
      }
      
      final savePath = '${modelsDir.path}/$filename';
      
      // Model URLs (Hugging Face)
      final modelUrls = {
        'tinyllama-1.1b-chat-v1.0.Q4_K_M.gguf': 
            'https://huggingface.co/TheBloke/TinyLlama-1.1B-Chat-v1.0-GGUF/resolve/main/tinyllama-1.1b-chat-v1.0.Q4_K_M.gguf',
        'phi-3-mini-4k-instruct.Q4_K_M.gguf':
            'https://huggingface.co/microsoft/Phi-3-mini-4k-instruct-gguf/resolve/main/Phi-3-mini-4k-instruct-q4.gguf',
        'phi3-mini-4k-instruct.gguf':
            'https://huggingface.co/microsoft/Phi-3-mini-4k-instruct-gguf/resolve/main/Phi-3-mini-4k-instruct-q4.gguf',
      };
      
      final url = modelUrls[filename];
      
      if (url == null) {
        throw Exception('Model URL not found for: $filename');
      }
      
      final dio = Dio();
      
      await dio.download(
        url,
        savePath,
        onReceiveProgress: (received, total) {
          if (total != -1) {
            final progress = received / total;
            onProgress(progress);
            debugPrint('⬇️ Download progress: ${(progress * 100).toStringAsFixed(1)}%');
          }
        },
      );
      
      debugPrint("✅ Model Download Complete: $filename");
      
    } catch (e) {
      debugPrint("❌ Model Download Failed: $e");
      rethrow;
    }
  }

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('selected_ai_model');
    if (saved != null) {
      try {
        _activeModel = AIModel.values.firstWhere((e) => e.name == saved);
      } catch (e) {
        _activeModel = AIModel.tinyLlama;
      }
    }
  }
}
