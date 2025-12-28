import 'dart:async';
import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:http/http.dart' as http;

/// Connection state enum
enum GlobalConnectionState { stable, weak, offline }

/// Network type enum
enum NetworkType { wifi, mobile, ethernet, none }

/// Connection metrics data class
class ConnectionMetrics {
  final int latencyMs;
  final double bandwidth;
  final String qualityDescription;
  final DateTime timestamp;

  const ConnectionMetrics({
    required this.latencyMs,
    required this.bandwidth,
    required this.qualityDescription,
    required this.timestamp,
  });

  factory ConnectionMetrics.empty() {
    return ConnectionMetrics(
      latencyMs: 0,
      bandwidth: 0.0,
      qualityDescription: 'Unknown',
      timestamp: DateTime.now(),
    );
  }
}

/// Global connection engine that monitors network status and quality
class GlobalConnectionEngine extends ChangeNotifier {
  final Connectivity _connectivity = Connectivity();
  Timer? _healthCheckTimer;
  Timer? _metricsTimer;

  // State
  GlobalConnectionState _state = GlobalConnectionState.offline;
  NetworkType _networkType = NetworkType.none;
  bool _isOnline = false;
  bool _isStable = false;
  ConnectionMetrics _metrics = ConnectionMetrics.empty();
  DateTime? _lastStateChange;

  // Statistics
  int _totalStateChanges = 0;
  int _totalHealthChecks = 0;
  int _failedHealthChecks = 0;
  final List<int> _latencyHistory = [];
  final List<GlobalConnectionState> _stateHistory = [];

  // Configuration
  static const Duration _healthCheckInterval = Duration(seconds: 30);
  static const Duration _metricsInterval = Duration(seconds: 10);
  static const int _maxHistorySize = 100;
  static const String _healthCheckUrl = 'https://www.google.com';
  static const int _stableLatencyThreshold = 200; // ms
  static const int _weakLatencyThreshold = 500; // ms

  // Getters
  GlobalConnectionState get state => _state;
  NetworkType get networkType => _networkType;
  bool get isOnline => _isOnline;
  bool get isStable => _isStable;
  ConnectionMetrics get metrics => _metrics;
  DateTime? get lastStateChange => _lastStateChange;
  Duration? get timeSinceLastChange => _lastStateChange != null
      ? DateTime.now().difference(_lastStateChange!)
      : null;

  /// Initialize the connection engine
  Future<void> initialize() async {
    debugPrint('🌐 Initializing GlobalConnectionEngine...');

    // Check initial connectivity
    await _updateConnectivity();

    // Listen to connectivity changes
    _connectivity.onConnectivityChanged.listen(_onConnectivityChanged);

    // Start periodic health checks
    _startHealthChecks();

    // Start periodic metrics collection
    _startMetricsCollection();

    debugPrint('✅ GlobalConnectionEngine initialized');
  }

  /// Dispose resources
  @override
  void dispose() {
    _healthCheckTimer?.cancel();
    _metricsTimer?.cancel();
    super.dispose();
  }

  /// Force an immediate connection check
  Future<void> checkNow() async {
    debugPrint('🔄 Manual connection check requested');
    await _updateConnectivity();
    await _performHealthCheck();
  }

  /// Get current status as a map
  Map<String, dynamic> getCurrentStatus() {
    return {
      'state': _state.name,
      'networkType': _networkType.name,
      'isOnline': _isOnline,
      'isStable': _isStable,
      'latencyMs': _metrics.latencyMs,
      'bandwidth': _metrics.bandwidth,
      'quality': _metrics.qualityDescription,
      'lastStateChange': _lastStateChange?.toIso8601String(),
      'timeSinceLastChange': timeSinceLastChange?.inSeconds,
    };
  }

  /// Get statistics
  Map<String, dynamic> getStatistics() {
    return {
      'totalStateChanges': _totalStateChanges,
      'totalHealthChecks': _totalHealthChecks,
      'failedHealthChecks': _failedHealthChecks,
      'healthCheckSuccessRate': _totalHealthChecks > 0
          ? (_totalHealthChecks - _failedHealthChecks) / _totalHealthChecks
          : 0.0,
      'averageLatency': getAverageLatency(),
      'stabilityRate': getStabilityRate(),
    };
  }

  /// Get average latency from history
  double? getAverageLatency() {
    if (_latencyHistory.isEmpty) return null;
    return _latencyHistory.reduce((a, b) => a + b) / _latencyHistory.length;
  }

  /// Get stability rate (percentage of time in stable state)
  double getStabilityRate() {
    if (_stateHistory.isEmpty) return 0.0;
    final stableCount = _stateHistory
        .where((s) => s == GlobalConnectionState.stable)
        .length;
    return stableCount / _stateHistory.length;
  }

  // Private methods

  void _onConnectivityChanged(List<ConnectivityResult> results) {
    _updateConnectivity();
  }

  Future<void> _updateConnectivity() async {
    final results = await _connectivity.checkConnectivity();

    // Determine network type
    final oldNetworkType = _networkType;
    if (results.contains(ConnectivityResult.wifi)) {
      _networkType = NetworkType.wifi;
    } else if (results.contains(ConnectivityResult.mobile)) {
      _networkType = NetworkType.mobile;
    } else if (results.contains(ConnectivityResult.ethernet)) {
      _networkType = NetworkType.ethernet;
    } else {
      _networkType = NetworkType.none;
    }

    // Determine online status
    final wasOnline = _isOnline;
    _isOnline = _networkType != NetworkType.none;

    if (wasOnline != _isOnline || oldNetworkType != _networkType) {
      debugPrint(
        '📡 Network changed: ${_networkType.name}, online: $_isOnline',
      );

      if (_isOnline) {
        // Perform immediate health check when coming online
        await _performHealthCheck();
      } else {
        _updateState(GlobalConnectionState.offline);
      }
    }
  }

  void _startHealthChecks() {
    _healthCheckTimer?.cancel();
    _healthCheckTimer = Timer.periodic(_healthCheckInterval, (_) {
      if (_isOnline) {
        _performHealthCheck();
      }
    });
  }

  void _startMetricsCollection() {
    _metricsTimer?.cancel();
    _metricsTimer = Timer.periodic(_metricsInterval, (_) {
      if (_isOnline) {
        _collectMetrics();
      }
    });
  }

  Future<void> _performHealthCheck() async {
    _totalHealthChecks++;

    try {
      final stopwatch = Stopwatch()..start();
      final response = await http
          .get(Uri.parse(_healthCheckUrl))
          .timeout(const Duration(seconds: 5));
      stopwatch.stop();

      if (response.statusCode == 200) {
        final latency = stopwatch.elapsedMilliseconds;
        _recordLatency(latency);

        // Determine state based on latency
        if (latency < _stableLatencyThreshold) {
          _updateState(GlobalConnectionState.stable);
          _isStable = true;
        } else if (latency < _weakLatencyThreshold) {
          _updateState(GlobalConnectionState.weak);
          _isStable = false;
        } else {
          _updateState(GlobalConnectionState.weak);
          _isStable = false;
        }
      } else {
        _failedHealthChecks++;
        _updateState(GlobalConnectionState.weak);
        _isStable = false;
      }
    } catch (e) {
      _failedHealthChecks++;
      debugPrint('❌ Health check failed: $e');

      // If we're supposedly online but health check fails, mark as weak
      if (_isOnline) {
        _updateState(GlobalConnectionState.weak);
        _isStable = false;
      } else {
        _updateState(GlobalConnectionState.offline);
        _isStable = false;
      }
    }
  }

  Future<void> _collectMetrics() async {
    try {
      final stopwatch = Stopwatch()..start();
      final response = await http
          .get(Uri.parse(_healthCheckUrl))
          .timeout(const Duration(seconds: 5));
      stopwatch.stop();

      if (response.statusCode == 200) {
        final latency = stopwatch.elapsedMilliseconds;
        final bandwidth = _estimateBandwidth(
          response.contentLength ?? 0,
          latency,
        );
        final quality = _getQualityDescription(latency);

        _metrics = ConnectionMetrics(
          latencyMs: latency,
          bandwidth: bandwidth,
          qualityDescription: quality,
          timestamp: DateTime.now(),
        );

        notifyListeners();
      }
    } catch (e) {
      debugPrint('⚠️ Metrics collection failed: $e');
    }
  }

  void _recordLatency(int latency) {
    _latencyHistory.add(latency);
    if (_latencyHistory.length > _maxHistorySize) {
      _latencyHistory.removeAt(0);
    }
  }

  void _updateState(GlobalConnectionState newState) {
    if (_state != newState) {
      final oldState = _state;
      _state = newState;
      _lastStateChange = DateTime.now();
      _totalStateChanges++;

      _stateHistory.add(newState);
      if (_stateHistory.length > _maxHistorySize) {
        _stateHistory.removeAt(0);
      }

      debugPrint(
        '🔄 Connection state changed: ${oldState.name} → ${newState.name}',
      );
      notifyListeners();
    }
  }

  double _estimateBandwidth(int bytes, int latencyMs) {
    if (latencyMs == 0) return 0.0;
    // Simple bandwidth estimation: bytes per second to Mbps
    final bytesPerSecond = (bytes / latencyMs) * 1000;
    final mbps = (bytesPerSecond * 8) / 1000000; // Convert to Mbps
    return mbps;
  }

  String _getQualityDescription(int latency) {
    if (latency < 50) return 'Excellent';
    if (latency < 100) return 'Very Good';
    if (latency < 200) return 'Good';
    if (latency < 300) return 'Fair';
    if (latency < 500) return 'Poor';
    return 'Very Poor';
  }
}
