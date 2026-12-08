import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/settings/app_settings.dart';
import '../../core/settings/settings_controller.dart';
import '../../features/home/home_screen.dart';
import '../../features/mistakes/mistakes_screen.dart';
import '../../features/onboarding/language_selection_screen.dart';
import '../../features/onboarding/splash_screen.dart';
import '../../features/prayer_times/times_screens.dart';
import '../../features/references/references_screens.dart';
import '../../features/salah/salah_screens.dart';
import '../../features/settings/design_gallery_screen.dart';
import '../../features/settings/settings_screens.dart';
import '../../features/wudu/data/wudu_repository.dart';
import '../../features/wudu/wudu_learning.dart';
import '../../features/wudu/wudu_mistakes.dart';
import '../../features/wudu/wudu_screens.dart';
import '../not_found_screen.dart';
import 'app_shell.dart';
import 'routes.dart';

/// Overridable in tests to open the app at any route.
final Provider<String> initialLocationProvider = Provider<String>(
  (Ref ref) => Routes.splash,
);

final Provider<GoRouter> routerProvider = Provider<GoRouter>((Ref ref) {
  final GlobalKey<NavigatorState> rootKey = GlobalKey<NavigatorState>(
    debugLabel: 'root',
  );

  // Re-run redirects when the language choice changes (onboarding gate),
  // without rebuilding the router (which would reset navigation).
  final ValueNotifier<AppLanguage?> languageChanged =
      ValueNotifier<AppLanguage?>(ref.read(settingsProvider).language);
  ref.listen<AppSettings>(
    settingsProvider,
    (AppSettings? _, AppSettings next) => languageChanged.value = next.language,
  );
  ref.onDispose(languageChanged.dispose);

  int intParam(GoRouterState s, String name) =>
      int.tryParse(s.pathParameters[name] ?? '') ?? 0;

  final GoRouter router = GoRouter(
    navigatorKey: rootKey,
    initialLocation: ref.read(initialLocationProvider),
    refreshListenable: languageChanged,
    debugLogDiagnostics: false,
    redirect: (BuildContext context, GoRouterState state) {
      final bool chosen = ref.read(settingsProvider).hasChosenLanguage;
      final String loc = state.matchedLocation;
      if (loc == Routes.splash) return null;
      if (!chosen && loc != Routes.language) return Routes.language;
      if (chosen && loc == Routes.language) return Routes.home;
      return null;
    },
    errorBuilder: (BuildContext context, GoRouterState state) =>
        const NotFoundScreen(),
    routes: <RouteBase>[
      GoRoute(path: Routes.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(
        path: Routes.language,
        builder: (_, _) => const LanguageSelectionScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, _, StatefulNavigationShell shell) =>
            AppShell(navigationShell: shell),
        branches: <StatefulShellBranch>[
          // ---- Home tab ----
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(path: Routes.home, builder: (_, _) => const HomeScreen()),
              GoRoute(
                path: Routes.mistakes,
                builder: (_, _) => const MistakesHubScreen(),
              ),
              GoRoute(
                path: Routes.references,
                builder: (_, _) => const ReferencesScreen(),
                routes: <RouteBase>[
                  GoRoute(
                    path: ':id',
                    // Root navigator: references are opened from full-screen
                    // learning pages too; pushing a shell page on top of a
                    // root page would duplicate the shell's page key.
                    parentNavigatorKey: rootKey,
                    builder: (_, GoRouterState s) =>
                        ReferenceDetailScreen(id: s.pathParameters['id']!),
                  ),
                ],
              ),
            ],
          ),
          // ---- Wudu tab ----
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: Routes.wudu,
                builder: (_, _) => const WuduHubScreen(),
                routes: <RouteBase>[
                  for (final WuduTopic topic in WuduTopic.values)
                    GoRoute(
                      path: topic.segment,
                      builder: (_, _) => WuduTopicScreen(topic: topic),
                    ),
                  GoRoute(
                    path: 'mistakes',
                    builder: (_, _) => const WuduMistakesScreen(),
                    routes: <RouteBase>[
                      GoRoute(
                        path: ':id',
                        // Root navigator: opened from learning steps too.
                        parentNavigatorKey: rootKey,
                        builder: (_, GoRouterState s) =>
                            WuduMistakeDetailScreen(
                              id: s.pathParameters['id']!,
                            ),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'compare',
                    builder: (_, _) => const WuduComparisonListScreen(),
                    routes: <RouteBase>[
                      GoRoute(
                        path: ':id',
                        builder: (_, GoRouterState s) =>
                            WuduComparisonDetailScreen(
                              id: s.pathParameters['id']!,
                            ),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'dua',
                    builder: (_, _) => const WuduDuaScreen(),
                  ),
                  GoRoute(
                    path: 'learn',
                    builder: (_, GoRouterState s) => WuduLearnScreen(
                      initialMode:
                          WuduMode.fromSegment(s.uri.queryParameters['mode']) ??
                          WuduMode.complete,
                    ),
                    routes: <RouteBase>[
                      GoRoute(
                        path: ':mode/done',
                        parentNavigatorKey: rootKey,
                        redirect: (_, GoRouterState s) =>
                            WuduMode.fromSegment(s.pathParameters['mode']) ==
                                null
                            ? Routes.wuduLearn
                            : null,
                        builder: (_, GoRouterState s) => WuduCompletionScreen(
                          mode: WuduMode.fromSegment(s.pathParameters['mode'])!,
                        ),
                      ),
                      GoRoute(
                        path: ':mode/:step',
                        parentNavigatorKey: rootKey,
                        redirect: (_, GoRouterState s) =>
                            WuduMode.fromSegment(s.pathParameters['mode']) ==
                                null
                            ? Routes.wuduLearn
                            : null,
                        builder: (_, GoRouterState s) => WuduStepScreen(
                          mode: WuduMode.fromSegment(s.pathParameters['mode'])!,
                          initialStep: intParam(s, 'step'),
                        ),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'guide/:step',
                    redirect: (_, GoRouterState s) => Routes.wuduLearnStep(
                      WuduMode.complete.segment,
                      intParam(s, 'step'),
                    ),
                  ),
                ],
              ),
            ],
          ),
          // ---- Salah tab ----
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: Routes.salah,
                builder: (_, _) => const SalahHubScreen(),
                routes: <RouteBase>[
                  for (final SalahTopic topic in SalahTopic.values)
                    GoRoute(
                      path: topic.segment,
                      builder: (_, _) => SalahTopicScreen(topic: topic),
                    ),
                  GoRoute(
                    path: 'recitations',
                    builder: (_, _) => const RecitationsScreen(),
                  ),
                  GoRoute(
                    path: 'mistakes',
                    builder: (_, _) => const SalahMistakesPendingScreen(),
                  ),
                  GoRoute(
                    path: 'qunut',
                    builder: (_, _) => const QunutScreen(),
                  ),
                  GoRoute(
                    path: 'compare',
                    builder: (_, _) => const SalahComparisonListScreen(),
                    routes: <RouteBase>[
                      GoRoute(
                        path: ':id',
                        builder: (_, GoRouterState s) =>
                            SalahComparisonDetailScreen(
                              id: s.pathParameters['id']!,
                            ),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'sahw',
                    builder: (_, _) => const SahwScreen(),
                    routes: <RouteBase>[
                      GoRoute(
                        path: 'guide/:step',
                        parentNavigatorKey: rootKey,
                        builder: (_, GoRouterState s) =>
                            SahwGuideScreen(initialStep: intParam(s, 'step')),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'prayers',
                    builder: (_, _) => const PrayerListScreen(),
                    routes: <RouteBase>[
                      GoRoute(
                        path: ':prayer',
                        builder: (_, GoRouterState s) => PrayerOverviewScreen(
                          prayerId: s.pathParameters['prayer']!,
                        ),
                        routes: <RouteBase>[
                          GoRoute(
                            path: 'rakah',
                            builder: (_, GoRouterState s) =>
                                RakahSelectionScreen(
                                  prayerId: s.pathParameters['prayer']!,
                                ),
                          ),
                          GoRoute(
                            path: 'done',
                            parentNavigatorKey: rootKey,
                            builder: (_, GoRouterState s) =>
                                PrayerCompletionScreen(
                                  prayerId: s.pathParameters['prayer']!,
                                ),
                          ),
                          GoRoute(
                            path: 'guide/:step',
                            parentNavigatorKey: rootKey,
                            builder: (_, GoRouterState s) => PrayerGuideScreen(
                              prayerId: s.pathParameters['prayer']!,
                              initialStep: intParam(s, 'step'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          // ---- Prayer Times tab ----
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: Routes.times,
                builder: (_, _) => const TimesOverviewScreen(),
                routes: <RouteBase>[
                  GoRoute(
                    path: ':prayer',
                    builder: (_, GoRouterState s) =>
                        TimeDetailScreen(prayerId: s.pathParameters['prayer']!),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      // ---- Settings (full screen, no bottom bar) ----
      GoRoute(
        path: Routes.settings,
        parentNavigatorKey: rootKey,
        builder: (_, _) => const SettingsScreen(),
        routes: <RouteBase>[
          GoRoute(
            path: 'language',
            builder: (_, _) => const LanguageSettingsScreen(),
          ),
          GoRoute(
            path: 'appearance',
            builder: (_, _) => const AppearanceSettingsScreen(),
          ),
          GoRoute(
            path: 'text-size',
            builder: (_, _) => const TextSizeSettingsScreen(),
          ),
          GoRoute(path: 'about', builder: (_, _) => const AboutScreen()),
          GoRoute(
            path: 'gallery',
            builder: (_, _) => kDebugMode
                ? const DesignGalleryScreen()
                : const NotFoundScreen(),
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
