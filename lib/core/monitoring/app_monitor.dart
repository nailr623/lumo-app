import 'package:flutter/foundation.dart';
import '../error/error_reporter.dart';

/// Application monitoring and analytics
class AppMonitor {
  static final AppMonitor _instance = AppMonitor._internal();
  factory AppMonitor() => _instance;
  AppMonitor._internal();

  final Map<String, int> _eventCounts = {};
  final Map<String, DateTime> _eventTimestamps = {};
  final List<PerformanceMetric> _performanceMetrics = [];

  /// Track an event
  void trackEvent(String eventName, {Map<String, dynamic>? parameters}) {
    if (!kReleaseMode) {
      debugPrint('📊 EVENT: $eventName ${parameters ?? ""}');
    }

    _eventCounts[eventName] = (_eventCounts[eventName] ?? 0) + 1;
    _eventTimestamps[eventName] = DateTime.now();

    // In production, send to analytics service (Firebase, Mixpanel, etc.)
    // Example: FirebaseAnalytics.instance.logEvent(name: eventName, parameters: parameters);
  }

  /// Track screen view
  void trackScreen(String screenName) {
    trackEvent('screen_view', parameters: {'screen_name': screenName});
  }

  /// Track user action
  void trackAction(String action, {String? category, String? label}) {
    trackEvent('user_action', parameters: {
      'action': action,
      if (category != null) 'category': category,
      if (label != null) 'label': label,
    });
  }

  /// Track performance metric
  void trackPerformance(String operation, Duration duration) {
    final metric = PerformanceMetric(
      operation: operation,
      duration: duration,
      timestamp: DateTime.now(),
    );

    _performanceMetrics.add(metric);

    // Keep only last 100 metrics
    if (_performanceMetrics.length > 100) {
      _performanceMetrics.removeAt(0);
    }

    if (!kReleaseMode) {
      debugPrint('⏱️ PERFORMANCE: $operation took ${duration.inMilliseconds}ms');
    }

    // Alert if operation is slow
    if (duration.inSeconds > 5) {
      debugPrint('⚠️ SLOW OPERATION: $operation took ${duration.inSeconds}s');
    }
  }

  /// Track error
  void trackError(Object error, StackTrace? stackTrace, {String? context}) {
    ErrorReporter.report(error, stackTrace ?? StackTrace.current);
    
    trackEvent('error_occurred', parameters: {
      'error_type': error.runtimeType.toString(),
      if (context != null) 'context': context,
    });
  }

  /// Get event count
  int getEventCount(String eventName) {
    return _eventCounts[eventName] ?? 0;
  }

  /// Get average performance for operation
  Duration? getAveragePerformance(String operation) {
    final metrics = _performanceMetrics
        .where((m) => m.operation == operation)
        .toList();

    if (metrics.isEmpty) return null;

    final totalMs = metrics.fold<int>(
      0,
      (sum, m) => sum + m.duration.inMilliseconds,
    );

    return Duration(milliseconds: totalMs ~/ metrics.length);
  }

  /// Get app health report
  Map<String, dynamic> getHealthReport() {
    return {
      'total_events': _eventCounts.values.fold<int>(0, (sum, count) => sum + count),
      'unique_events': _eventCounts.length,
      'performance_metrics': _performanceMetrics.length,
      'most_common_event': _getMostCommonEvent(),
      'slowest_operation': _getSlowestOperation(),
    };
  }

  String? _getMostCommonEvent() {
    if (_eventCounts.isEmpty) return null;
    
    return _eventCounts.entries
        .reduce((a, b) => a.value > b.value ? a : b)
        .key;
  }

  String? _getSlowestOperation() {
    if (_performanceMetrics.isEmpty) return null;
    
    return _performanceMetrics
        .reduce((a, b) => a.duration > b.duration ? a : b)
        .operation;
  }

  /// Clear all metrics (for testing)
  void clear() {
    _eventCounts.clear();
    _eventTimestamps.clear();
    _performanceMetrics.clear();
  }
}

/// Performance metric data class
class PerformanceMetric {
  final String operation;
  final Duration duration;
  final DateTime timestamp;

  PerformanceMetric({
    required this.operation,
    required this.duration,
    required this.timestamp,
  });
}

/// Helper extension for easy performance tracking
extension PerformanceTracking<T> on Future<T> Function() {
  Future<T> trackPerformance(String operation) async {
    final stopwatch = Stopwatch()..start();
    try {
      final result = await this();
      stopwatch.stop();
      AppMonitor().trackPerformance(operation, stopwatch.elapsed);
      return result;
    } catch (e) {
      stopwatch.stop();
      AppMonitor().trackPerformance('$operation (failed)', stopwatch.elapsed);
      rethrow;
    }
  }
}
