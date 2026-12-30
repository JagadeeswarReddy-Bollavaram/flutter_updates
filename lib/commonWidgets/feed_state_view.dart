import 'package:flutter/material.dart';

/// Shared loading / error / empty scaffolding for feed pages.
class FeedStateView extends StatelessWidget {
  final bool loading;
  final String? error;
  final bool empty;
  final VoidCallback onRetry;
  final Widget child;

  const FeedStateView({
    required this.loading,
    required this.error,
    required this.empty,
    required this.onRetry,
    required this.child,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (error != null) {
      return _Message(
        icon: Icons.cloud_off,
        title: 'Something went wrong',
        subtitle: error!,
        onRetry: onRetry,
      );
    }
    if (empty) {
      return _Message(
        icon: Icons.inbox_outlined,
        title: 'Nothing here yet',
        subtitle: 'Pull to refresh or try again later.',
        onRetry: onRetry,
      );
    }
    return child;
  }
}

class _Message extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onRetry;

  const _Message({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: Theme.of(context).colorScheme.outline),
            const SizedBox(height: 16),
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
