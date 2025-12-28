import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';

enum DeviceTier {
  low, // < 4GB RAM (TinyLlama / No Image Gen)
  mid, // 4GB - 6GB RAM (Phi-3 / SD Turbo)
  high, // > 8GB RAM (Gemma 2B / SD 1.5)
}

class DevicePerformanceService {
  static final DevicePerformanceService _instance =
      DevicePerformanceService._internal();
  factory DevicePerformanceService() => _instance;
  DevicePerformanceService._internal();

  final DeviceInfoPlugin _deviceInfo = DeviceInfoPlugin();

  DeviceTier? _cachedTier;
  int? _totalRamMB;

  DeviceTier get currentTier => _cachedTier ?? DeviceTier.low;

  /// Detects device specs and assigns a performance tier.
  /// This MUST run at app startup.
  Future<void> initialize() async {
    try {
      if (Platform.isAndroid) {
        // Access via data map to avoid version conflicts/breaking changes
        final rawRam = _deviceInfo.androidInfo.then(
          (info) => info.data['totalMemory'] as int? ?? 0,
        );
        _totalRamMB = _parseTotalRam(await rawRam);
      } else if (Platform.isIOS) {
        // final iosInfo = await _deviceInfo.iosInfo;
        // RAM APIs are restricted on iOS. Robust implementations usually use FFI.
        // Assuming iPhone 11 (4GB) or newer for "Mid" as a safe baseline.
        _totalRamMB = 4096; // Fallback default for iOS for now
      }

      _assignTier();
      debugPrint(
        "📱 DEVICE PROFILED: RAM=$_totalRamMB MB -> TIER=${_cachedTier?.name.toUpperCase()}",
      );
    } catch (e) {
      debugPrint("⚠️ DEVICE PROFILING FAILED: $e");
      _cachedTier = DeviceTier.low; // Fail safe
    }
  }

  int _parseTotalRam(int totalBytes) {
    return (totalBytes / 1024 / 1024).round();
  }

  void _assignTier() {
    if (_totalRamMB == null) {
      _cachedTier = DeviceTier.low;
      return;
    }

    if (_totalRamMB! <= 3800) {
      // < 3.8 GB (Accounting for reserved OS memory)
      _cachedTier = DeviceTier.low;
    } else if (_totalRamMB! <= 5800) {
      // < 5.8 GB
      _cachedTier = DeviceTier.mid;
    } else {
      _cachedTier = DeviceTier.high;
    }
  }

  /// Returns the optimal model filename for the current device
  String getRecommendedChatModel() {
    switch (_cachedTier!) {
      case DeviceTier.low:
        return "tinyllama-1.1b-chat-v1.0.Q4_K_M.gguf"; // Smallest, fastest
      case DeviceTier.mid:
        return "phi-3-mini-4k-instruct.Q4_K_M.gguf"; // Balanced
      case DeviceTier.high:
        return "gemma-2b-it-q4_k_m.gguf"; // Best reasoning
    }
  }

  /// Returns true if device can handle local Stable Diffusion
  bool get canRunLocalImageGen {
    return _cachedTier != DeviceTier.low; // 4GB+ needed for quantized SD
  }
}
