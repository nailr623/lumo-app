import 'package:connectivity_plus/connectivity_plus.dart';

class NetworkDetector {
  final Connectivity _connectivity = Connectivity();

  Future<bool> get isOnline async {
    final result = await _connectivity.checkConnectivity();
    return result.contains(ConnectivityResult.mobile) ||
        result.contains(ConnectivityResult.wifi);
  }

  Stream<bool> get onConnectivityChanged {
    return _connectivity.onConnectivityChanged.map((results) {
      return results.contains(ConnectivityResult.mobile) ||
          results.contains(ConnectivityResult.wifi);
    });
  }

  Future<String> getConnectionType() async {
    final result = await _connectivity.checkConnectivity();
    if (result.contains(ConnectivityResult.wifi)) return 'wifi';
    if (result.contains(ConnectivityResult.mobile)) return 'mobile';
    return 'none';
  }

  Future<bool> isFastConnection() async {
    final type = await getConnectionType();
    return type == 'wifi'; // Assume wifi is fast
  }

  void dispose() {
    // Cleanup if needed
  }
}
