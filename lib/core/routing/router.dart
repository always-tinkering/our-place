import 'package:go_router/go_router.dart';

import '../../features/gratitude/presentation/gratitude_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/timeline/presentation/crisis_screen.dart';
import '../../features/timeline/presentation/entry_detail_screen.dart';
import '../../features/timeline/presentation/timeline_screen.dart';
import '../../shared/widgets/app_shell.dart';

final appRouter = GoRouter(
  routes: [
    ShellRoute(
      builder: (context, state, child) {
        final index = _shellIndex(state.matchedLocation);
        return AppShell(currentIndex: index, child: child);
      },
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const TimelineScreen(),
        ),
        GoRoute(
          path: '/gratitude',
          builder: (context, state) => const GratitudeScreen(),
        ),
        GoRoute(
          path: '/settings',
          builder: (context, state) => const SettingsScreen(),
        ),
      ],
    ),
    // Full-screen routes outside the shell
    GoRoute(
      path: '/crisis',
      builder: (context, state) => const CrisisScreen(),
    ),
    GoRoute(
      path: '/entry/:id',
      builder: (context, state) =>
          EntryDetailScreen(entryId: state.pathParameters['id']!),
    ),
  ],
);

int _shellIndex(String location) {
  if (location.startsWith('/gratitude')) return 1;
  if (location.startsWith('/settings')) return 2;
  return 0;
}
