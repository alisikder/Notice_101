import 'package:flutter/material.dart';

/// Skeleton loading placeholder matching the card layout.
///
/// Real implementation is built in Phase 6.
class NoticeSkeleton extends StatelessWidget {
  const NoticeSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink();
  }
}
