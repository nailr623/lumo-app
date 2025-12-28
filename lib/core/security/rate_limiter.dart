import 'dart:collection';

/// Simple rate limiter to prevent abuse
class RateLimiter {
  final int maxAttempts;
  final Duration window;
  final Map<String, Queue<DateTime>> _attempts = {};

  RateLimiter({
    required this.maxAttempts,
    required this.window,
  });

  /// Check if action is allowed for given key (e.g., user ID, IP)
  bool isAllowed(String key) {
    final now = DateTime.now();
    
    // Get or create attempt queue for this key
    final queue = _attempts.putIfAbsent(key, () => Queue<DateTime>());
    
    // Remove old attempts outside the window
    while (queue.isNotEmpty && now.difference(queue.first) > window) {
      queue.removeFirst();
    }
    
    // Check if under limit
    if (queue.length >= maxAttempts) {
      return false;
    }
    
    // Record this attempt
    queue.add(now);
    return true;
  }

  /// Get remaining attempts for key
  int getRemainingAttempts(String key) {
    final now = DateTime.now();
    final queue = _attempts[key];
    
    if (queue == null) return maxAttempts;
    
    // Remove old attempts
    while (queue.isNotEmpty && now.difference(queue.first) > window) {
      queue.removeFirst();
    }
    
    return maxAttempts - queue.length;
  }

  /// Get time until next attempt is allowed
  Duration? getTimeUntilNextAttempt(String key) {
    final queue = _attempts[key];
    if (queue == null || queue.length < maxAttempts) return null;
    
    final oldestAttempt = queue.first;
    final resetTime = oldestAttempt.add(window);
    final now = DateTime.now();
    
    if (resetTime.isBefore(now)) return null;
    
    return resetTime.difference(now);
  }

  /// Clear attempts for a key (e.g., after successful action)
  void clear(String key) {
    _attempts.remove(key);
  }

  /// Clear all attempts
  void clearAll() {
    _attempts.clear();
  }
}

/// Global rate limiters
class GlobalRateLimiters {
  static final login = RateLimiter(
    maxAttempts: 5,
    window: const Duration(hours: 1),
  );

  static final apiCall = RateLimiter(
    maxAttempts: 60,
    window: const Duration(minutes: 1),
  );

  static final messagePost = RateLimiter(
    maxAttempts: 30,
    window: const Duration(minutes: 1),
  );

  static final fileUpload = RateLimiter(
    maxAttempts: 10,
    window: const Duration(minutes: 5),
  );
}
