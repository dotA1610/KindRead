import 'package:go_router/go_router.dart';
import '../../features/auth/screens/landing_screen.dart';
import '../../features/auth/screens/child_pin_screen.dart';
import '../../features/onboarding/screens/role_select_screen.dart';
import '../../features/child/screens/child_dashboard_screen.dart';
import '../../features/lessons/screens/reading_screen.dart';
import '../../features/lessons/screens/reading_lessons_screen.dart';
import '../../features/lessons/screens/writing_screen.dart';
import '../../features/lessons/screens/phonics_screen.dart';
import '../../features/lessons/screens/listen_learn_screen.dart';
import '../../features/lessons/screens/comprehension_screen.dart';
import '../../features/lessons/screens/reward_screen.dart';
import '../../features/accessibility/screens/accessibility_screen.dart';
import '../../features/parent/screens/parent_dashboard_screen.dart';
import '../../features/child/screens/achievements_screen.dart';
import '../../features/child/screens/my_progress_screen.dart';
import '../../features/child/screens/streak_screen.dart';

/// GoRouter — all app routes.
final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    // ── Auth ──
    GoRoute(path: '/', builder: (context, state) => const LandingScreen()),
    GoRoute(
      path: '/child-pin',
      builder: (context, state) => const ChildPinScreen(),
    ),
    GoRoute(
      path: '/role-select',
      builder: (context, state) => const RoleSelectScreen(),
    ),

    // ── Child ──
    GoRoute(
      path: '/child',
      builder: (context, state) => const ChildDashboardScreen(),
    ),
    GoRoute(
      path: '/child/reading',
      builder: (context, state) => const ReadingLessonsScreen(),
    ),
    GoRoute(
      path: '/child/writing',
      builder: (context, state) => const WritingScreen(),
    ),
    GoRoute(
      path: '/child/phonics',
      builder: (context, state) => const PhonicsScreen(),
    ),
    GoRoute(
      path: '/child/listen',
      builder: (context, state) => const ListenLearnScreen(),
    ),
    GoRoute(
      path: '/child/achievements',
      builder: (context, state) => const AchievementsScreen(),
    ),
    GoRoute(
      path: '/child/progress',
      builder: (context, state) => const MyProgressScreen(),
    ),
    GoRoute(
      path: '/child/streak',
      builder: (context, state) => const StreakScreen(),
    ),
    GoRoute(
      path: '/child/lesson/:lessonId',
      builder: (context, state) =>
          ReadingScreen(lessonId: state.pathParameters['lessonId']!),
    ),
    GoRoute(
      path: '/child/lesson/:lessonId/questions',
      builder: (context, state) =>
          ComprehensionScreen(lessonId: state.pathParameters['lessonId']!),
    ),
    GoRoute(
      path: '/child/reward',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>? ?? {};
        return RewardScreen(
          xp: extra['xp'] as int? ?? 20,
          stars: extra['stars'] as int? ?? 3,
          achievements:
              (extra['achievements'] as List<dynamic>?)?.cast<String>() ?? [],
        );
      },
    ),

    // ── Accessibility ──
    GoRoute(
      path: '/accessibility',
      builder: (context, state) => const AccessibilityScreen(),
    ),

    // ── Parent ──
    GoRoute(
      path: '/parent',
      builder: (context, state) => const ParentDashboardScreen(),
    ),
  ],
);
