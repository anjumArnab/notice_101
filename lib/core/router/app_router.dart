import 'package:go_router/go_router.dart';
import 'package:notice_101/features/notices/presentation/screens/notices_screen.dart';

/// Named routes used by the app.
abstract final class AppRoutes {
  static const String notices = '/notices';
}

final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.notices,
  routes: <RouteBase>[
    GoRoute(
      path: AppRoutes.notices,
      name: 'notices',
      builder: (context, state) => const NoticesScreen(),
    ),
  ],
);
