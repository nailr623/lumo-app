import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/model_manager_service.dart';
import '../../../core/services/device_performance_service.dart';
import '../../../core/theme/lumo_design_system.dart';
import '../../../core/providers/local_ai_provider.dart';

class ModelDownloadScreen extends StatefulWidget {
  final String nextRoute;

  const ModelDownloadScreen({super.key, required this.nextRoute});

  @override
  State<ModelDownloadScreen> createState() => _ModelDownloadScreenState();
}

class _ModelDownloadScreenState extends State<ModelDownloadScreen> {
  // Logic State
  double _progress = 0.0;

  String? _error;
  String _statusMessage = "Initializing AI Brain...";

  // Using a simplified local stream controller for UI updates to avoid setState spam if we wanted
  // But here setState with throttle is fine.

  @override
  void initState() {
    super.initState();
    // Auto-start download on mount if not already present
    // We defer slightly to ensure build context is ready
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startDownload();
    });
  }

  Future<void> _startDownload() async {
    final modelManager = context.read<ModelManagerService>();
    final deviceService = context.read<DevicePerformanceService>();

    setState(() {
      _error = null;
      _statusMessage =
          "Downloading ${deviceService.getRecommendedChatModel()}...";
    });

    try {
      await modelManager.downloadModel(
        onProgress: (double p) {
          if (!mounted) return;
          setState(() {
            _progress = p;
            _statusMessage =
                "Downloading Core: ${(p * 100).toStringAsFixed(0)}%";
          });
        },
      );

      if (!mounted) return;

      setState(() {
        _progress = 1.0;
        _statusMessage = "Loading Neural Engine...";
      });

      // Load model into RAM explicitly
      final localAI = context.read<LocalAIProvider>();
      await localAI.loadActiveModel();

      if (mounted) {
        context.go(widget.nextRoute);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = "Download Failed. Check Internet.";
        _statusMessage = "Error: $e";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      // Prevent back navigation during critical setup
      body: PopScope(
        canPop: false,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.psychology_alt_rounded,
                  size: 64,
                  color: LumoDesign.primary,
                ),
                const SizedBox(height: 32),
                Text(
                  "SETTING UP AI ENGINE",
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2,
                    fontSize: 16,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  "LUMO runs locally on your device.\nWe are downloading the optimized brain model for your hardware.\nThis happens only once.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 48),

                // Progress Bar
                if (_error == null) ...[
                  LinearProgressIndicator(
                    value: _progress,
                    backgroundColor: theme.colorScheme.surfaceContainerHighest,
                    color: LumoDesign.primary,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _statusMessage,
                    style: const TextStyle(
                      color: LumoDesign.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ],

                // Error State
                if (_error != null) ...[
                  const Icon(
                    Icons.error_outline_rounded,
                    color: LumoDesign.error,
                    size: 40,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _error!,
                    style: const TextStyle(
                      color: LumoDesign.error,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: _startDownload,
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text("RETRY DOWNLOAD"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.colorScheme.surface,
                      foregroundColor: theme.colorScheme.onSurface,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
