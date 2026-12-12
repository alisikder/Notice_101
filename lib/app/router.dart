import 'package:go_router/go_router.dart';
import 'package:notice101/features/notices/presentation/pages/notices_page.dart';

/// Application router configuration.
///
/// Only a single notices route is registered. There is no separate
/// notice-detail route; notices expand in place on the same screen.
final GoRouter router = GoRouter(
  routes: [
    GoRoute(path: '/', redirect: (context, state) => '/notices'),
    GoRoute(path: '/notices', builder: (context, state) => const NoticesPage()),
  ],
);
