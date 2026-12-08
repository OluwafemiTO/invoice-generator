import 'package:flutter/material.dart';

import '../core/core.dart';
import 'app_button.dart';

/// A spinner in the middle of the space it is given.
class LoadingPanel extends StatelessWidget {
  const LoadingPanel({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox(
        height: 240,
        child: Center(
          child: SizedBox(width: 28, height: 28, child: CircularProgressIndicator(strokeWidth: 3)),
        ),
      );
}

/// A message with a "Try again" button, for when something failed to load.
class ErrorPanel extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;
  const ErrorPanel({super.key, required this.message, this.onRetry});

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.cloud_off_outlined, size: 32, color: p.muted),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center, style: sans(14, c: p.text)),
          if (onRetry != null) ...[
            const SizedBox(height: 16),
            AppButton('Try again', style: AppButtonStyle.primary, onPressed: onRetry!),
          ],
        ],
      ),
    );
  }
}

/// A red message box above a form.
class ErrorBanner extends StatelessWidget {
  final String message;
  const ErrorBanner(this.message, {super.key});

  @override
  Widget build(BuildContext context) {
    final red = Theme.of(context).colorScheme.error;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: red.withOpacity(.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(message, style: sans(13, c: red)),
    );
  }
}