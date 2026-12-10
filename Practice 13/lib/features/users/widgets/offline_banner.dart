import 'package:flutter/material.dart';

class OfflineBanner extends StatelessWidget {
  const OfflineBanner({required this.onRetry, super.key});

  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return MaterialBanner(
      content: const Text('Saved data · no connection'),
      leading: const Icon(Icons.cloud_off_outlined),
      actions: [TextButton(onPressed: onRetry, child: const Text('Retry'))],
    );
  }
}
