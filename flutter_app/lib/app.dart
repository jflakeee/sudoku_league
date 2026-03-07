import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'core/theme/app_theme.dart';
import 'features/main_menu/main_menu_screen.dart';
import 'features/mode_select/mode_select_screen.dart';
import 'features/game/game_screen.dart';
import 'features/complete/complete_screen.dart';
import 'features/daily/daily_screen.dart';
import 'features/profile/profile_screen.dart';
import 'features/stats/stats_screen.dart';
import 'features/awards/awards_screen.dart';
import 'features/settings/settings_screen.dart';
import 'features/history/history_screen.dart';
import 'features/tutorial/tutorial_screen.dart';
import 'features/print/print_screen.dart';
import 'features/missions/mission_screen.dart';
import 'features/ranking/ranking_screen.dart';
import 'features/relay/relay_screen.dart';
import 'features/tutorial/variant_tutorial_screen.dart';
import 'features/strategy/strategy_guide_screen.dart';
import 'features/season/season_screen.dart';
import 'features/collection/collection_screen.dart';
import 'features/battle_pass/battle_pass_screen.dart';
import 'shared/widgets/shell_scaffold.dart';

// Theme provider
final themeNameProvider = StateProvider<String>((ref) => 'default');
final darkModeProvider = StateProvider<String>((ref) => 'auto'); // auto, light, dark
final localeProvider = StateProvider<Locale>((ref) => const Locale('ko'));

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return ShellScaffold(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            navigatorKey: _shellNavigatorKey,
            routes: [
              GoRoute(
                path: '/',
                builder: (context, state) => const MainMenuScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/daily',
                builder: (context, state) => const DailyScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/mode-select',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return ModeSelectScreen(
            forPrint: extra?['forPrint'] ?? false,
          );
        },
      ),
      GoRoute(
        path: '/game',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return GameScreen(params: extra ?? {});
        },
      ),
      GoRoute(
        path: '/complete',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return CompleteScreen(result: extra ?? {});
        },
      ),
      GoRoute(
        path: '/stats',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const StatsScreen(),
      ),
      GoRoute(
        path: '/awards',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const AwardsScreen(),
      ),
      GoRoute(
        path: '/settings',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/history',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const HistoryScreen(),
      ),
      GoRoute(
        path: '/tutorial',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const TutorialScreen(),
      ),
      GoRoute(
        path: '/print',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return PrintScreen(params: extra ?? {});
        },
      ),
      GoRoute(
        path: '/missions',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const MissionScreen(),
      ),
      GoRoute(
        path: '/ranking',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const RankingScreen(),
      ),
      GoRoute(
        path: '/relay',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const RelayScreen(),
      ),
      GoRoute(
        path: '/variant-tutorial',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return VariantTutorialScreen(
            variantKey: extra?['variant'] as String? ?? 'diagonal',
          );
        },
      ),
      GoRoute(
        path: '/strategy-guide',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const StrategyGuideScreen(),
      ),
      GoRoute(
        path: '/season',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const SeasonScreen(),
      ),
      GoRoute(
        path: '/collection',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const CollectionScreen(),
      ),
      GoRoute(
        path: '/battle-pass',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const BattlePassScreen(),
      ),
    ],
  );
});

class SudokuLeagueApp extends ConsumerWidget {
  const SudokuLeagueApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeName = ref.watch(themeNameProvider);
    final darkModeSetting = ref.watch(darkModeProvider);
    final locale = ref.watch(localeProvider);
    final router = ref.watch(routerProvider);

    ThemeMode themeMode;
    switch (darkModeSetting) {
      case 'light':
        themeMode = ThemeMode.light;
        break;
      case 'dark':
        themeMode = ThemeMode.dark;
        break;
      default:
        themeMode = ThemeMode.system;
    }

    return MaterialApp.router(
      title: 'Sudoku League',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.buildTheme(themeName, Brightness.light),
      darkTheme: AppTheme.buildTheme(themeName, Brightness.dark),
      themeMode: themeMode,
      locale: locale,
      supportedLocales: const [Locale('ko'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: router,
    );
  }
}
