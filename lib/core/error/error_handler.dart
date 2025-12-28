import 'package:flutter/material.dart';

class LumoErrorHandler {
  static void handle(Object error, StackTrace? stackTrace) {
    debugPrint("🚨 LUMO_ERROR_CAPTURE: $error");
    if (stackTrace != null) {
      debugPrint("📖 STACKTRACE: $stackTrace");
    }
  }

  static Widget getErrorWidget(
    BuildContext context,
    String message,
    VoidCallback onRetry, {
    String buttonText = "RESTORE LINK",
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.warning_amber_rounded,
              color: Colors.orange,
              size: 64,
            ),
            const SizedBox(height: 16),
            const Text(
              "CORE ANOMALY",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.redAccent,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton(onPressed: onRetry, child: Text(buttonText)),
          ],
        ),
      ),
    );
  }
}
