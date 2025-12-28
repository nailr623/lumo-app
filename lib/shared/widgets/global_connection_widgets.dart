import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/services/global_connection_engine.dart';

/// Calm, clear connection indicator for app bar
class GlobalConnectionIndicator extends StatelessWidget {
  final bool showWhenStable;
  final bool compact;

  const GlobalConnectionIndicator({
    super.key,
    this.showWhenStable = false,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<GlobalConnectionEngine>(
      builder: (context, engine, child) {
        // Hide when stable unless explicitly shown
        if (engine.isStable && !showWhenStable) {
          return const SizedBox.shrink();
        }

        return AnimatedOpacity(
          opacity: engine.isStable ? 0.6 : 1.0,
          duration: const Duration(milliseconds: 300),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 8 : 12,
              vertical: compact ? 4 : 6,
            ),
            decoration: BoxDecoration(
              color: _getBackgroundColor(engine.state),
              borderRadius: BorderRadius.circular(compact ? 12 : 16),
              border: Border.all(
                color: _getBorderColor(engine.state),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildIcon(engine.state, compact),
                if (!compact) ...[
                  const SizedBox(width: 6),
                  Text(
                    _getStateText(engine.state),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _getTextColor(engine.state),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${engine.metrics.latencyMs}ms',
                    style: TextStyle(
                      fontSize: 10,
                      color: _getTextColor(engine.state).withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildIcon(GlobalConnectionState state, bool compact) {
    IconData icon;
    Color color;

    switch (state) {
      case GlobalConnectionState.stable:
        icon = Icons.wifi;
        color = Colors.green.shade700;
        break;
      case GlobalConnectionState.weak:
        icon = Icons.wifi_2_bar;
        color = Colors.orange.shade700;
        break;
      case GlobalConnectionState.offline:
        icon = Icons.wifi_off;
        color = Colors.red.shade700;
        break;
    }

    return Icon(icon, size: compact ? 14 : 16, color: color);
  }

  Color _getBackgroundColor(GlobalConnectionState state) {
    switch (state) {
      case GlobalConnectionState.stable:
        return Colors.green.shade50;
      case GlobalConnectionState.weak:
        return Colors.orange.shade50;
      case GlobalConnectionState.offline:
        return Colors.red.shade50;
    }
  }

  Color _getBorderColor(GlobalConnectionState state) {
    switch (state) {
      case GlobalConnectionState.stable:
        return Colors.green.shade200;
      case GlobalConnectionState.weak:
        return Colors.orange.shade200;
      case GlobalConnectionState.offline:
        return Colors.red.shade200;
    }
  }

  Color _getTextColor(GlobalConnectionState state) {
    switch (state) {
      case GlobalConnectionState.stable:
        return Colors.green.shade900;
      case GlobalConnectionState.weak:
        return Colors.orange.shade900;
      case GlobalConnectionState.offline:
        return Colors.red.shade900;
    }
  }

  String _getStateText(GlobalConnectionState state) {
    switch (state) {
      case GlobalConnectionState.stable:
        return 'Online';
      case GlobalConnectionState.weak:
        return 'Slow';
      case GlobalConnectionState.offline:
        return 'Offline';
    }
  }
}

/// Calm banner that appears when connection changes
class GlobalConnectionBanner extends StatefulWidget {
  const GlobalConnectionBanner({super.key});

  @override
  State<GlobalConnectionBanner> createState() => _GlobalConnectionBannerState();
}

class _GlobalConnectionBannerState extends State<GlobalConnectionBanner>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _slideAnimation;
  bool _isVisible = false;
  GlobalConnectionState? _lastState;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _slideAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _showBanner() {
    setState(() => _isVisible = true);
    _controller.forward();

    // Auto-hide after 3 seconds
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        _controller.reverse().then((_) {
          if (mounted) {
            setState(() => _isVisible = false);
          }
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<GlobalConnectionEngine>(
      builder: (context, engine, child) {
        // Show banner on state change
        if (_lastState != null && _lastState != engine.state) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _showBanner();
          });
        }
        _lastState = engine.state;

        if (!_isVisible) {
          return const SizedBox.shrink();
        }

        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, -1),
            end: Offset.zero,
          ).animate(_slideAnimation),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: _getBackgroundColor(engine.state),
              border: Border(
                bottom: BorderSide(
                  color: _getBorderColor(engine.state),
                  width: 2,
                ),
              ),
            ),
            child: Row(
              children: [
                _buildIcon(engine.state),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _getTitle(engine.state),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: _getTextColor(engine.state),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _getMessage(engine.state, engine.metrics),
                        style: TextStyle(
                          fontSize: 12,
                          color: _getTextColor(
                            engine.state,
                          ).withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(
                    Icons.close,
                    size: 18,
                    color: _getTextColor(engine.state),
                  ),
                  onPressed: () {
                    _controller.reverse().then((_) {
                      if (mounted) {
                        setState(() => _isVisible = false);
                      }
                    });
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildIcon(GlobalConnectionState state) {
    IconData icon;
    Color color;

    switch (state) {
      case GlobalConnectionState.stable:
        icon = Icons.check_circle;
        color = Colors.green.shade700;
        break;
      case GlobalConnectionState.weak:
        icon = Icons.warning_amber;
        color = Colors.orange.shade700;
        break;
      case GlobalConnectionState.offline:
        icon = Icons.cloud_off;
        color = Colors.red.shade700;
        break;
    }

    return Icon(icon, size: 24, color: color);
  }

  Color _getBackgroundColor(GlobalConnectionState state) {
    switch (state) {
      case GlobalConnectionState.stable:
        return Colors.green.shade50;
      case GlobalConnectionState.weak:
        return Colors.orange.shade50;
      case GlobalConnectionState.offline:
        return Colors.red.shade50;
    }
  }

  Color _getBorderColor(GlobalConnectionState state) {
    switch (state) {
      case GlobalConnectionState.stable:
        return Colors.green.shade300;
      case GlobalConnectionState.weak:
        return Colors.orange.shade300;
      case GlobalConnectionState.offline:
        return Colors.red.shade300;
    }
  }

  Color _getTextColor(GlobalConnectionState state) {
    switch (state) {
      case GlobalConnectionState.stable:
        return Colors.green.shade900;
      case GlobalConnectionState.weak:
        return Colors.orange.shade900;
      case GlobalConnectionState.offline:
        return Colors.red.shade900;
    }
  }

  String _getTitle(GlobalConnectionState state) {
    switch (state) {
      case GlobalConnectionState.stable:
        return 'Connection Restored';
      case GlobalConnectionState.weak:
        return 'Slow Connection';
      case GlobalConnectionState.offline:
        return 'No Connection';
    }
  }

  String _getMessage(GlobalConnectionState state, ConnectionMetrics? metrics) {
    switch (state) {
      case GlobalConnectionState.stable:
        return 'You\'re back online. All features available.';
      case GlobalConnectionState.weak:
        final latency = metrics?.latencyMs ?? 0;
        return 'Connection is slow (${latency}ms). Some features may be delayed.';
      case GlobalConnectionState.offline:
        return 'You\'re offline. Changes will sync when connection is restored.';
    }
  }
}

/// Subtle connection quality indicator (dot)
class ConnectionQualityDot extends StatelessWidget {
  final double size;

  const ConnectionQualityDot({super.key, this.size = 8});

  @override
  Widget build(BuildContext context) {
    return Consumer<GlobalConnectionEngine>(
      builder: (context, engine, child) {
        return Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _getColor(engine.state),
            boxShadow: [
              BoxShadow(
                color: _getColor(engine.state).withValues(alpha: 0.5),
                blurRadius: 4,
                spreadRadius: 1,
              ),
            ],
          ),
        );
      },
    );
  }

  Color _getColor(GlobalConnectionState state) {
    switch (state) {
      case GlobalConnectionState.stable:
        return Colors.green;
      case GlobalConnectionState.weak:
        return Colors.orange;
      case GlobalConnectionState.offline:
        return Colors.red;
    }
  }
}

/// Connection status page for debugging
class ConnectionStatusPage extends StatelessWidget {
  const ConnectionStatusPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Connection Status'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<GlobalConnectionEngine>().checkNow();
            },
          ),
        ],
      ),
      body: Consumer<GlobalConnectionEngine>(
        builder: (context, engine, child) {
          final stats = engine.getStatistics();
          final status = engine.getCurrentStatus();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildStatusCard(engine),
              const SizedBox(height: 16),
              _buildMetricsCard(engine),
              const SizedBox(height: 16),
              _buildStatisticsCard(stats),
              const SizedBox(height: 16),
              _buildDebugInfo(status),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStatusCard(GlobalConnectionEngine engine) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                ConnectionQualityDot(size: 12),
                SizedBox(width: 8),
                Text(
                  'Current Status',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildRow('State', engine.state.name.toUpperCase()),
            _buildRow('Network Type', engine.networkType.name),
            _buildRow('Online', engine.isOnline ? 'Yes' : 'No'),
            if (engine.lastStateChange != null)
              _buildRow(
                'Last Change',
                _formatDuration(engine.timeSinceLastChange!),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricsCard(GlobalConnectionEngine engine) {
    final metrics = engine.metrics;
    // metrics is non-nullable in the class, but can be logically "empty" if not initialized
    // However, if the field is Check 'metrics' definition in engine.

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Connection Metrics',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildRow('Latency', '${metrics.latencyMs}ms'),
            _buildRow(
              'Bandwidth',
              '${metrics.bandwidth.toStringAsFixed(1)} Mbps',
            ),
            _buildRow('Quality', metrics.qualityDescription),
            _buildRow(
              'Average Latency',
              '${engine.getAverageLatency() ?? 0}ms',
            ),
            _buildRow(
              'Stability',
              '${(engine.getStabilityRate() * 100).toStringAsFixed(1)}%',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatisticsCard(Map<String, dynamic> stats) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Statistics',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildRow('State Changes', '${stats['totalStateChanges']}'),
            _buildRow('Health Checks', '${stats['totalHealthChecks']}'),
            _buildRow('Failed Checks', '${stats['failedHealthChecks']}'),
            _buildRow(
              'Success Rate',
              '${(stats['healthCheckSuccessRate'] * 100).toStringAsFixed(1)}%',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDebugInfo(Map<String, dynamic> status) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Debug Info',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Text(
              status.toString(),
              style: const TextStyle(fontSize: 12, fontFamily: 'monospace'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  String _formatDuration(Duration duration) {
    if (duration.inSeconds < 60) return '${duration.inSeconds}s ago';
    if (duration.inMinutes < 60) return '${duration.inMinutes}m ago';
    return '${duration.inHours}h ago';
  }
}
