import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:app/core/services/appwrite_service.dart';
import 'package:app/core/services/database_service.dart';
import 'package:app/core/services/impl/auth_service_impl.dart';
import 'package:appwrite/appwrite.dart';
import 'package:flutter/foundation.dart';
import 'dart:math';
import 'package:app/core/config/env_config.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  final appwriteService = AppwriteService();
  final authService = LumoAuthService();
  final databaseService = DatabaseService();

  group('Auth & Database Diagnostic Test', () {
    setUpAll(() async {
      await EnvConfig.init(AppEnvironment.production);
      await appwriteService.initialize();
      debugPrint('🔌 Appwrite Initialized');
    });

    testWidgets('1. Test Server Connectivity', (tester) async {
      try {
        // Just verify we can fetch account (will fail with 401 if valid, or connection error if not)
        // This implicitly tests connection to server
        await appwriteService.account.get();
        debugPrint('✅ Server Connectivity: OK (Logged In)');
      } on AppwriteException catch (e) {
        if (e.code == 401) {
          debugPrint(
            '✅ Server Connectivity: OK (Reached Server, but failed as expected 401)',
          );
        } else {
          debugPrint(
            '⚠️ Server Connectivity Check Warning: [${e.code}] ${e.message}',
          );
        }
      } catch (e) {
        debugPrint('❌ Server Connectivity FAILED: $e');
      }
    });

    testWidgets('2. Attempt Complete Registration Flow', (tester) async {
      final randomId = Random().nextInt(10000);
      final email = 'test_user_$randomId@example.com';
      const password = 'password123';
      final name = 'Test User $randomId';

      debugPrint('🚀 Starting Registration Test for $email');

      try {
        // Step 1: Create Account
        final user = await authService.register(
          email: email,
          password: password,
          username: 'user_$randomId',
          fullName: name,
        );
        debugPrint(
          '✅ Step 1: Account Created & Logged In (ID: ${user.user!.id})',
        );

        // Step 2: Verify Profile in Database (Already done in register, but let's verify fetch)
        final profile = await databaseService.getUserProfile(user.user!.id);
        if (profile != null) {
          debugPrint('✅ Step 2: Database Profile Found (ID: ${profile.$id})');
        } else {
          debugPrint('❌ Step 2: Database Profile NOT Found (Null)');
        }
      } on AppwriteException catch (e) {
        debugPrint('❌ APPWRITE ERROR: [${e.code}] ${e.message} (${e.type})');
        if (e.code == 401) {
          debugPrint('-> Check Permissions: Does this user have access?');
        }
        if (e.code == 409) debugPrint('-> Conflict: User already exists.');
        if (e.code == 404) {
          debugPrint('-> Not Found: Check Database/Collection IDs.');
        }
      } catch (e) {
        debugPrint('❌ UNKNOWN ERROR: $e');
      }
    });

    testWidgets('3. Test Password Reset Request', (tester) async {
      const email = 'test_reset@example.com';
      debugPrint('🚀 Testing Password Reset for $email');
      try {
        await authService.resetPassword(email);
        debugPrint('✅ Password Reset Email Sent');
      } on AppwriteException catch (e) {
        debugPrint('❌ APPWRITE ERROR (Reset): [${e.code}] ${e.message}');
      } catch (e) {
        debugPrint('❌ UNKNOWN ERROR (Reset): $e');
      }
    });
  });
}
