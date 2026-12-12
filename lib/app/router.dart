import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Application router configuration.
///
/// Only a single notices route is registered. There is no separate
/// notice-detail route; notices expand in place on the same screen.
final GoRouter router = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      redirect: (context, state) => '/notices',
    ),
    GoRoute(
      path: '/notices',
      builder: (context, state) => const NoticesPagePlaceholder(),
    ),
  ],
);

/// Temporary placeholder page used during Phase 1 scaffolding.
///
/// Replaced by the real notices screen in Phase 6.
class NoticesPagePlaceholder extends StatelessWidget {
  const NoticesPagePlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Text('Notices screen'),
      ),
    );
  }
}
