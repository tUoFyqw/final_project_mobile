import 'package:flutter/material.dart';

/// A small reusable widget for the three "nothing to show" situations:
/// still loading, something went wrong, or the list is simply empty.
///
/// Writing it once stops the same Column being copied into every screen.
class StatusView extends StatelessWidget {
  final IconData icon;
  final String message;

  /// Shown under the message, e.g. the error text. Optional.
  final String? details;

  /// When given, a "Try again" button appears. Optional.
  final VoidCallback? onRetry;

  const StatusView({
    super.key,
    required this.icon,
    required this.message,
    this.details,
    this.onRetry,
  });

  /// Named constructor for the spinner, so screens can write
  /// `const StatusView.loading()`.
  const StatusView.loading({super.key})
      : icon = Icons.hourglass_empty,
        message = 'Loading...',
        details = null,
        onRetry = null;

  @override
  Widget build(BuildContext context) {
    final bool isLoading = onRetry == null && message == 'Loading...';

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Ternary operator: spinner while loading, icon otherwise.
            isLoading
                ? const CircularProgressIndicator()
                : Icon(icon, size: 56, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            if (details != null) ...[
              const SizedBox(height: 8),
              Text(
                details!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey),
              ),
            ],
            if (onRetry != null) ...[
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Try again'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
