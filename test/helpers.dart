import 'package:barosalaada/app/app.dart';
import 'package:barosalaada/app/router/app_router.dart';
import 'package:barosalaada/app/router/routes.dart';
import 'package:barosalaada/core/content/content_channel.dart';
import 'package:barosalaada/core/content/preview/salah_preview.g.dart';
import 'package:barosalaada/core/content/preview/wudu_preview.g.dart';
import 'package:barosalaada/core/settings/settings_controller.dart';
import 'package:barosalaada/features/salah/data/salah_repository.dart';
import 'package:barosalaada/features/wudu/data/wudu_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Every concrete route in the app, used to prove there are no broken
/// routes or dead ends.
final List<String> allRoutes = <String>[
  Routes.home,
  Routes.mistakes,
  Routes.references,
  Routes.referenceDetail('src.dev_1'),
  Routes.wudu,
  Routes.wuduIntro,
  Routes.wuduConditions,
  Routes.wuduObligatory,
  Routes.wuduSunnah,
  Routes.wuduGuide(),
  Routes.wuduGuide(3),
  Routes.wuduLearn,
  Routes.wuduLearnStep('essential'),
  Routes.wuduLearnStep('complete', 5),
  Routes.wuduLearnDone('complete'),
  Routes.referenceDetail('cit.quran.5_6'),
  Routes.wuduMistakes,
  Routes.wuduCompare,
  Routes.wuduCompareDetail('wudu.comparison.dev_1'),
  Routes.wuduNullifiers,
  Routes.wuduNonNullifiers,
  Routes.wuduDoubts,
  Routes.wuduMistakeDetail('wudu.mistake.elbows_missed'),
  Routes.wuduMistakeDetail('wudu.mistake.wasting_water'),
  Routes.wuduDua,
  Routes.salah,
  Routes.salahIntro,
  Routes.salahConditions,
  Routes.salahPillars,
  Routes.salahSunnah,
  Routes.salahPrayers,
  for (final String p in <String>[
    'fajr',
    'dhuhr',
    'asr',
    'maghrib',
    'isha',
  ]) ...<String>[
    Routes.prayer(p),
    Routes.prayerRakahs(p),
    Routes.prayerGuide(p),
    Routes.timeDetail(p),
  ],
  Routes.salahRecitations,
  Routes.salahQunut,
  Routes.salahMistakes,
  Routes.salahCompare,
  Routes.salahCompareDetail('salah.comparison.dev_2'),
  Routes.salahNullifiers,
  for (final String p in <String>['fajr', 'maghrib']) Routes.prayerDone(p),
  Routes.prayerGuide('dhuhr', 40),
  Routes.salahSahw,
  Routes.salahSahwGuide(),
  Routes.times,
  Routes.settings,
  Routes.settingsLanguage,
  Routes.settingsAppearance,
  Routes.settingsTextSize,
  Routes.settingsAbout,
  Routes.settingsGallery,
];

class TestApp {
  TestApp(this.tester, this.container, this.prefs);

  final WidgetTester tester;
  final ProviderContainer container;
  final SharedPreferences prefs;

  GoRouter get router => container.read(routerProvider);

  Future<void> go(String location) async {
    router.go(location);
    await settle();
  }

  /// Pumps long enough for page transitions without waiting on endless
  /// animations (indeterminate progress indicators).
  Future<void> settle() async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
  }
}

Future<TestApp> pumpApp(
  WidgetTester tester, {
  String initial = Routes.home,
  String? locale = 'so',
  String? themeMode,
  Size size = const Size(400, 860),
  double systemTextScale = 1.0,
  Map<String, Object> extraPrefs = const <String, Object>{},
  WuduContent? wuduContent,
  SalahContent? salahContent,
  List<Override> overrides = const <Override>[],
}) async {
  SharedPreferences.setMockInitialValues(<String, Object>{
    'pref.locale': ?locale,
    'pref.themeMode': ?themeMode,
    ...extraPrefs,
  });
  final SharedPreferences prefs = await SharedPreferences.getInstance();

  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  tester.platformDispatcher.textScaleFactorTestValue = systemTextScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

  final ProviderContainer container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      initialLocationProvider.overrideWithValue(initial),
      wuduContentProvider.overrideWith(
        (Ref ref) async => wuduContent ?? previewWuduContent,
      ),
      salahContentProvider.overrideWith(
        (Ref ref) async => salahContent ?? previewSalahContent,
      ),
      ...overrides,
    ],
  );
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const BarosalaadaApp(),
    ),
  );
  final TestApp app = TestApp(tester, container, prefs);
  await app.settle();
  return app;
}

/// The unapproved preview bundle, parsed once. Tests use it so that the
/// Wudu screens have content; production builds never contain it.
final WuduContent previewWuduContent = WuduContent.parse(
  kWuduPreviewJson,
  ContentChannel.preview,
);

/// What a production build shows today (nothing approved).
final WuduContent releaseWuduContent = WuduContent.empty(
  ContentChannel.release,
);

/// The unapproved Salah preview bundle (tests only).
final SalahContent previewSalahContent = SalahContent.parse(
  kSalahPreviewJson,
  ContentChannel.preview,
);

/// What a production build shows today for Salah (nothing approved).
final SalahContent releaseSalahContent = SalahContent.empty(
  ContentChannel.release,
);

TextDirection directionAt(WidgetTester tester, Finder finder) =>
    Directionality.of(tester.element(finder));
