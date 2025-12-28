import 'package:flutter_dotenv/flutter_dotenv.dart';

enum AppEnvironment { development, staging, production }

class EnvConfig {
  final AppEnvironment environment;
  final String apiUrl;
  final String aiKey;
  final String appwriteEndpoint;
  final String appwriteProjectId;
  final bool enableLogging;

  EnvConfig({
    required this.environment,
    required this.apiUrl,
    required this.aiKey,
    required this.appwriteEndpoint,
    required this.appwriteProjectId,
    this.enableLogging = true,
  });

  static late EnvConfig _instance;
  static EnvConfig get instance => _instance;

  static Future<void> init(AppEnvironment env) async {
    // defaults
    String endpoint = "https://fra.cloud.appwrite.io/v1";
    String projectId = "694a848e000ed6671554";
    String aiKey = "default_key";

    try {
      if (dotenv.env['APPWRITE_ENDPOINT'] != null) {
        endpoint = dotenv.env['APPWRITE_ENDPOINT']!;
      }
      if (dotenv.env['APPWRITE_PROJECT_ID'] != null) {
        projectId = dotenv.env['APPWRITE_PROJECT_ID']!;
      }
      if (dotenv.env['AI_API_KEY'] != null) {
        aiKey = dotenv.env['AI_API_KEY']!;
      }
    } catch (e) {
      // ignore
    }

    switch (env) {
      case AppEnvironment.development:
        _instance = EnvConfig(
          environment: AppEnvironment.development,
          apiUrl: "https://dev-api.lumo.io",
          aiKey: aiKey,
          appwriteEndpoint: endpoint,
          appwriteProjectId: projectId,
        );
        break;
      case AppEnvironment.staging:
        _instance = EnvConfig(
          environment: AppEnvironment.staging,
          apiUrl: "https://staging-api.lumo.io",
          aiKey: aiKey,
          appwriteEndpoint: endpoint,
          appwriteProjectId: projectId,
        );
        break;
      case AppEnvironment.production:
        _instance = EnvConfig(
          environment: AppEnvironment.production,
          apiUrl: "https://api.lumo.io",
          aiKey: aiKey,
          appwriteEndpoint: endpoint,
          appwriteProjectId: projectId,
          enableLogging: false,
        );
        break;
    }
  }
}
