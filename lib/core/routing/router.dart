import 'package:go_router/go_router.dart';

import '../../features/timeline/presentation/crisis_screen.dart';
import '../../features/timeline/presentation/timeline_screen.dart';

final appRouter = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const TimelineScreen(),
    ),
    GoRoute(
      path: '/crisis',
      builder: (context, state) => const CrisisScreen(),
    ),
  ],
);
