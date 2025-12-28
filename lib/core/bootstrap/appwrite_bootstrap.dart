import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import '../services/appwrite_service.dart';

class AppwriteBootstrap {
  static Future<void> startup() async {
    // Fire and forget - Do not block main()
    // ignore: unawaited_futures
    _initSequence();
  }

  static Future<void> _initSequence() async {
    try {
      final connectivity = await Connectivity().checkConnectivity();

      // connectivity_plus ^7.0.0 returns List<ConnectivityResult>
      final hasConnection = connectivity.any(
        (res) => res != ConnectivityResult.none,
      );

      if (hasConnection) {
        debugPrint("🌐 LUMO_BOOT: Online detected. Initializing Cloud Sync...");
        final service = AppwriteService();
        await service.initialize();

        // Secondary step: Establish session
        await service.createAnonymousSession();
      } else {
        debugPrint("📴 LUMO_BOOT: Offline mode. Cloud Sync skipped.");
      }
    } catch (e) {
      debugPrint("⚠️ LUMO_BOOT_ERROR: Bootstrap sequence interrupted: $e");
    }
  }
}
