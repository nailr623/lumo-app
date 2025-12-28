import 'dart:async';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../config/env_config.dart';
import '../error/error_reporter.dart';
import '../services/appwrite_service.dart';
import '../services/device_performance_service.dart';
import '../services/network_status_service.dart';
import '../providers/settings_provider.dart';
import '../providers/auth_provider.dart';

class AppBootstrap {
  static Future<BootstrapResult> init() async {
    // 1. Setup Error Reporting
    ErrorReporter.initialize();

    // 2. Storage & Config
    await Hive.initFlutter();

    try {
      await dotenv.load(fileName: ".env");
    } catch (e) {
      debugPrint("⚠️ No .env file found. Using defaults.");
    }

    await EnvConfig.init(AppEnvironment.production);

    // 3. Early Services
    final devicePerfService = DevicePerformanceService();
    await devicePerfService.initialize();

    final settingsProvider = SettingsProvider();
    final appwriteService = AppwriteService();
    final networkStatusService = NetworkStatusService();
    networkStatusService.initialize();

    // 4. Parallel Initialization with better error handling
    try {
      await Future.wait<void>([
        // NotificationService needs user ID, will be initialized after login
        settingsProvider.load(),
        appwriteService.initialize(),
      ]).timeout(
        const Duration(seconds: 5),
        onTimeout: () {
          debugPrint("⚠️ Service initialization timed out - continuing anyway");
          return <void>[];
        },
      );
    } catch (e) {
      debugPrint("⚠️ Service initialization error: $e");
      ErrorReporter.report(e, StackTrace.current);
      // Continue anyway - app can work in offline mode
    }

    // 5. Appwrite Connection Test (fire-and-forget)
    // ignore: unawaited_futures
    _startConnectionTest(appwriteService);

    // 6. Auth Initialization with better error handling
    final authProvider = AuthProvider();
    try {
      // ignore: unawaited_futures
      await authProvider.initialize().timeout(
        const Duration(seconds: 4),
        onTimeout: () {
          debugPrint("⚠️ Auth init timed out - continuing with offline mode");
        },
      );
    } catch (e) {
      debugPrint("⚠️ Auth initialization error: $e");
      ErrorReporter.report(e, StackTrace.current);
    }

    return BootstrapResult(
      settingsProvider: settingsProvider,
      authProvider: authProvider,
      networkStatusService: networkStatusService,
      devicePerformanceService: devicePerfService,
    );
  }

  static void _startConnectionTest(AppwriteService service) {
    // Fire-and-forget connection test
    service
        .testConnection()
        .then((connected) {
          if (connected) {
            debugPrint("✅ LUMO: Database online");
          } else {
            debugPrint("⚠️ LUMO: Database offline");
          }
        })
        .catchError((Object e) {
          ErrorReporter.report(e, StackTrace.current);
        })
        .ignore(); // Explicitly ignore the future
  }
}

class BootstrapResult {
  final SettingsProvider settingsProvider;
  final AuthProvider authProvider;
  final NetworkStatusService networkStatusService;
  final DevicePerformanceService devicePerformanceService;

  BootstrapResult({
    required this.settingsProvider,
    required this.authProvider,
    required this.networkStatusService,
    required this.devicePerformanceService,
  });
}
