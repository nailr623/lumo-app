import 'package:appwrite/appwrite.dart';
import '../config/env_config.dart';

/// Lazy-initialized Appwrite client to prevent initialization order issues
class AppwriteClient {
  static Client? _client;

  static Client get instance {
    _client ??= Client()
          .setEndpoint(EnvConfig.instance.appwriteEndpoint)
          .setProject(EnvConfig.instance.appwriteProjectId)
          .setSelfSigned(status: true);
    return _client!;
  }

  static void reset() {
    _client = null;
  }
}

// Backward compatibility
Client get client => AppwriteClient.instance;
