import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

class NetworkStatusService extends ChangeNotifier {
  final Connectivity _connectivity = Connectivity();
  bool _isOffline = false;

  bool get isOffline => _isOffline;

  void initialize() {
    _connectivity.onConnectivityChanged.listen((results) {
      final wasOffline = _isOffline;
      _isOffline = results.every((res) => res == ConnectivityResult.none);

      if (wasOffline != _isOffline) {
        notifyListeners();
        if (_isOffline) {
          debugPrint("🚫 OFFLINE MODE ACTIVE");
        } else {
          debugPrint("🌐 NETWORK RESTORED");
        }
      }
    });
  }
}
