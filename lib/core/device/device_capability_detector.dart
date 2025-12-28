import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:device_info_plus/device_info_plus.dart';

/// Device Capability Detection for cross-platform compatibility
class DeviceCapabilityDetector {
  static final DeviceCapabilityDetector _instance =
      DeviceCapabilityDetector._internal();
  factory DeviceCapabilityDetector() => _instance;
  DeviceCapabilityDetector._internal();

  final DeviceInfoPlugin _deviceInfo = DeviceInfoPlugin();

  bool _isInitialized = false;
  String? _deviceModel;
  String? _gpuRenderer;
  String? _cpuArchitecture;
  bool _supportsVulkan = false;
  bool _supportsOpenGLES3 = false;

  /// Initialize device capability detection
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      if (Platform.isAndroid) {
        final androidInfo = await _deviceInfo.androidInfo;
        _deviceModel = androidInfo.model;
        _cpuArchitecture = androidInfo.supportedAbis.first;

        // Detect GPU capabilities
        _detectGPUCapabilities(androidInfo);

        debugPrint(
          "📱 Device: ${androidInfo.manufacturer} ${androidInfo.model}",
        );
        debugPrint("🔧 CPU: $_cpuArchitecture");
        debugPrint("🎮 GPU: $_gpuRenderer");
        debugPrint(
          "⚡ Vulkan: $_supportsVulkan, OpenGL ES3: $_supportsOpenGLES3",
        );
      } else if (Platform.isIOS) {
        final iosInfo = await _deviceInfo.iosInfo;
        _deviceModel = iosInfo.model;
        _cpuArchitecture = iosInfo.utsname.machine;

        // iOS uses Metal
        _supportsVulkan = false; // iOS uses Metal, not Vulkan
        _supportsOpenGLES3 = true; // All modern iOS devices support OpenGL ES 3
        _gpuRenderer = "Apple GPU (Metal)";

        debugPrint("📱 Device: Apple ${iosInfo.model}");
        debugPrint("🔧 CPU: $_cpuArchitecture");
        debugPrint("🎮 GPU: $_gpuRenderer");
      }

      _isInitialized = true;
    } catch (e) {
      debugPrint("⚠️ Device capability detection failed: $e");
      _setFallbackCapabilities();
    }
  }

  void _detectGPUCapabilities(AndroidDeviceInfo info) {
    // Common GPU vendors and their capabilities
    final manufacturer = info.manufacturer.toLowerCase();

    // Qualcomm Adreno GPUs
    if (manufacturer.contains('qualcomm') ||
        manufacturer.contains('xiaomi') ||
        manufacturer.contains('oppo') ||
        manufacturer.contains('vivo') ||
        manufacturer.contains('oneplus')) {
      _gpuRenderer = "Qualcomm Adreno";
      _supportsVulkan = true; // Modern Adreno GPUs support Vulkan
      _supportsOpenGLES3 = true;
    }
    // ARM Mali GPUs
    else if (manufacturer.contains('samsung') ||
        manufacturer.contains('mediatek')) {
      _gpuRenderer = "ARM Mali";
      _supportsVulkan = true;
      _supportsOpenGLES3 = true;
    }
    // NVIDIA Tegra
    else if (manufacturer.contains('nvidia')) {
      _gpuRenderer = "NVIDIA Tegra";
      _supportsVulkan = true;
      _supportsOpenGLES3 = true;
    }
    // PowerVR (older devices)
    else if (manufacturer.contains('imagination')) {
      _gpuRenderer = "PowerVR";
      _supportsVulkan = false; // Older PowerVR may not support Vulkan
      _supportsOpenGLES3 = true;
    }
    // Default fallback
    else {
      _gpuRenderer = "Unknown GPU";
      _supportsVulkan = info.version.sdkInt >= 24; // Android 7.0+
      _supportsOpenGLES3 = info.version.sdkInt >= 18; // Android 4.3+
    }
  }

  void _setFallbackCapabilities() {
    _deviceModel = "Unknown";
    _cpuArchitecture = "Unknown";
    _gpuRenderer = "Unknown";
    _supportsVulkan = false;
    _supportsOpenGLES3 = true; // Safe fallback
    _isInitialized = true;
  }

  // Getters
  String get deviceModel => _deviceModel ?? "Unknown";
  String get gpuRenderer => _gpuRenderer ?? "Unknown";
  String get cpuArchitecture => _cpuArchitecture ?? "Unknown";
  bool get supportsVulkan => _supportsVulkan;
  bool get supportsOpenGLES3 => _supportsOpenGLES3;
  bool get isInitialized => _isInitialized;

  /// Get recommended rendering backend
  String get recommendedBackend {
    if (_supportsVulkan) return "Impeller (Vulkan)";
    if (_supportsOpenGLES3) return "Skia (OpenGL ES 3)";
    return "Skia (OpenGL ES 2)";
  }

  /// Check if device can run AI models efficiently
  bool get canRunAIModels {
    // High-end GPUs can accelerate AI workloads
    if (_gpuRenderer != null) {
      final gpu = _gpuRenderer!.toLowerCase();
      // Adreno 600+ series, Mali G-series, or newer
      return gpu.contains('adreno') ||
          gpu.contains('mali') ||
          gpu.contains('tegra') ||
          gpu.contains('apple');
    }
    return false; // Fallback to CPU-only
  }

  /// Get device performance tier
  DevicePerformanceTier get performanceTier {
    if (!_isInitialized) return DevicePerformanceTier.low;

    // Based on GPU and CPU
    if (_supportsVulkan && canRunAIModels) {
      return DevicePerformanceTier.high;
    } else if (_supportsOpenGLES3) {
      return DevicePerformanceTier.medium;
    }
    return DevicePerformanceTier.low;
  }

  /// Get device capabilities summary
  Map<String, dynamic> getCapabilitiesSummary() {
    return {
      'device': _deviceModel,
      'cpu': _cpuArchitecture,
      'gpu': _gpuRenderer,
      'vulkan': _supportsVulkan,
      'openglES3': _supportsOpenGLES3,
      'recommendedBackend': recommendedBackend,
      'canRunAI': canRunAIModels,
      'performanceTier': performanceTier.toString(),
    };
  }
}

enum DevicePerformanceTier {
  low, // Basic OpenGL ES 2, CPU-only AI
  medium, // OpenGL ES 3, limited GPU acceleration
  high, // Vulkan, full GPU acceleration for AI
}
