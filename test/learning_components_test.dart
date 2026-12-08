import 'package:barosalaada/app/router/routes.dart';
import 'package:barosalaada/core/settings/settings_controller.dart';
import 'package:barosalaada/features/learning/audio_controls.dart';
import 'package:barosalaada/features/learning/illustration_view.dart';
import 'package:barosalaada/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  group('Step viewer', () {
    testWidgets('previous/next/finish, progress and last position', (
      WidgetTester tester,
    ) async {
      final TestApp app = await pumpApp(tester, initial: Routes.wuduGuide());
      expect(find.text('Tallaabo 1 / 11'), findsOneWidget);

      final Finder prev = find.widgetWithText(OutlinedButton, 'Hore');
      expect(tester.widget<OutlinedButton>(prev).onPressed, isNull);

      await tester.tap(find.text('Xiga'));
      await app.settle();
      expect(find.text('Tallaabo 2 / 11'), findsOneWidget);
      expect(
        app.container.read(settingsProvider).lastPosition?.route,
        Routes.wuduLearnStep('complete', 1),
      );

      for (int i = 0; i < 9; i++) {
        await tester.tap(find.text('Xiga'));
        await app.settle();
      }
      expect(find.text('Tallaabo 11 / 11'), findsOneWidget);
      await tester.tap(find.text('Dhammee'));
      await app.settle();
      expect(find.text('Waad dhammaysay casharka weysada'), findsOneWidget);
      expect(app.container.read(settingsProvider).lastPosition, isNull);
    });

    testWidgets('swipe moves between steps', (WidgetTester tester) async {
      final TestApp app = await pumpApp(tester, initial: Routes.wuduGuide());
      await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
      await app.settle();
      expect(find.text('Tallaabo 2 / 11'), findsOneWidget);
    });

    testWidgets('RTL: swipe follows reading direction', (
      WidgetTester tester,
    ) async {
      final TestApp app = await pumpApp(
        tester,
        locale: 'ar',
        initial: Routes.wuduGuide(),
      );
      await tester.fling(find.byType(PageView), const Offset(300, 0), 1000);
      await app.settle();
      expect(find.text('الخطوة 2 من 11'), findsOneWidget);
    });

    testWidgets('rak\'ah selection opens the guide at that rak\'ah', (
      WidgetTester tester,
    ) async {
      final TestApp app = await pumpApp(
        tester,
        initial: Routes.prayerRakahs('maghrib'),
      );
      await tester.tap(find.text('Rakcada 3'));
      await app.settle();
      expect(find.text('Rakcada 3 ee 3 · Tallaabada 1 ee 15'), findsOneWidget);
      expect(find.text('Tallaabo 26 / 40'), findsOneWidget);
    });

    testWidgets('continue card on Home reopens the saved step', (
      WidgetTester tester,
    ) async {
      final TestApp app = await pumpApp(
        tester,
        extraPrefs: <String, Object>{
          'pref.lastPosition': 'asr|${Routes.prayerGuide('asr', 4)}',
        },
      );
      expect(find.text('Ka sii wad halkii aad joogtay'), findsOneWidget);
      await tester.tap(find.text('Ka sii wad halkii aad joogtay'));
      await app.settle();
      expect(find.text('Tallaabo 5 / 50'), findsOneWidget);
    });
  });

  testWidgets('illustrations are never mirrored in RTL', (
    WidgetTester tester,
  ) async {
    final TestApp app = await pumpApp(
      tester,
      locale: 'ar',
      initial: Routes.wuduGuide(),
    );
    await app.settle();
    final Finder frame = find.byType(IllustrationView);
    expect(frame, findsWidgets);
    final Finder inner = find.descendant(
      of: frame.first,
      matching: find.byType(PendingIllustration),
    );
    // The artwork layer is forced LTR; only the placeholder's text is RTL.
    expect(directionAt(tester, inner), TextDirection.ltr);
    // No horizontal flip anywhere inside the frame.
    for (final Transform t in tester.widgetList<Transform>(
      find.descendant(of: frame.first, matching: find.byType(Transform)),
    )) {
      expect(t.transform.storage[0], greaterThan(0));
    }
  });

  testWidgets('comparison marks correct/incorrect with icon and text', (
    WidgetTester tester,
  ) async {
    await pumpApp(
      tester,
      initial: Routes.wuduCompareDetail('wudu.comparison.dev_1'),
    );
    expect(find.text('Sax'), findsOneWidget);
    expect(find.text('Khalad'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    expect(find.byIcon(Icons.cancel), findsOneWidget);
    expect(find.text('Saameynta diiniga ah'), findsOneWidget);
  });

  group('Audio controls', () {
    Widget host(AudioPlaybackController? c) => MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: AudioPlayerControls(controller: c)),
    );

    testWidgets('hidden when no verified recording exists', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(host(null));
      expect(find.byType(IconButton), findsNothing);
      final SimulatedAudioController c = SimulatedAudioController(
        initial: AudioPlaybackStatus.unavailable,
      );
      addTearDown(c.dispose);
      await tester.pumpWidget(host(c));
      expect(find.byType(IconButton), findsNothing);
    });

    testWidgets('play → pause → completed → replay', (
      WidgetTester tester,
    ) async {
      final SimulatedAudioController c = SimulatedAudioController(
        duration: const Duration(seconds: 1),
      );
      addTearDown(c.dispose);
      await tester.pumpWidget(host(c));
      await tester.tap(find.byTooltip('Listen'));
      await tester.pump();
      expect(find.byTooltip('Pause'), findsOneWidget);
      await tester.tap(find.byTooltip('Pause'));
      await tester.pump();
      expect(c.status, AudioPlaybackStatus.paused);
      await tester.tap(find.byTooltip('Listen'));
      await tester.pump(const Duration(seconds: 2));
      expect(c.status, AudioPlaybackStatus.completed);
      expect(find.byTooltip('Replay'), findsOneWidget);
    });

    testWidgets('loading and error states render', (WidgetTester tester) async {
      final SimulatedAudioController loading = SimulatedAudioController(
        initial: AudioPlaybackStatus.loading,
      );
      final SimulatedAudioController error = SimulatedAudioController(
        initial: AudioPlaybackStatus.error,
      );
      addTearDown(loading.dispose);
      addTearDown(error.dispose);
      await tester.pumpWidget(host(loading));
      expect(find.text('Loading…'), findsOneWidget);
      await tester.pumpWidget(host(error));
      expect(find.text('Audio could not be played'), findsOneWidget);
    });
  });
}
