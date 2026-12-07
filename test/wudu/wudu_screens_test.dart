import 'dart:convert';

import 'package:barosalaada/app/router/routes.dart';
import 'package:barosalaada/core/content/content_channel.dart';
import 'package:barosalaada/core/content/preview/wudu_preview.g.dart';
import 'package:barosalaada/core/settings/app_settings.dart';
import 'package:barosalaada/core/settings/settings_controller.dart';
import 'package:barosalaada/features/learning/illustration_view.dart';
import 'package:barosalaada/features/wudu/data/wudu_progress.dart';
import 'package:barosalaada/features/wudu/data/wudu_repository.dart';
import 'package:barosalaada/features/wudu/wudu_learning.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

/// Tall enough that whole pages are built without scrolling.
const Size _tall = Size(400, 2400);

Future<void> _next(WidgetTester tester, TestApp app) async {
  await tester.tap(find.text('Xiga'));
  await app.settle();
}

void main() {
  group('Overview', () {
    testWidgets('lists the eight Somali sections', (WidgetTester tester) async {
      final TestApp app = await pumpApp(
        tester,
        size: _tall,
        initial: Routes.wudu,
      );
      for (final String label in <String>[
        'Hordhaca Weysada',
        'Shuruudaha Weysada',
        'Faralka Weysada',
        'Sunnada Weysada',
        'Sida Loo Weysaysto',
        'Khaladaadka Weysada',
        'Waxyaabaha Weysada Buriya',
        'Ducada Weysada Kadib',
      ]) {
        expect(find.text(label), findsOneWidget, reason: label);
      }
      await tester.tap(find.text('Ducada Weysada Kadib'));
      await app.settle();
      expect(find.textContaining('أَشْهَدُ'), findsOneWidget);
    });

    testWidgets('topics read the content bundle with a preview banner', (
      WidgetTester tester,
    ) async {
      await pumpApp(tester, initial: Routes.wuduConditions);
      expect(find.text('Shuruudaha weysada'), findsOneWidget);
      expect(find.text('Shardi · شرط'), findsOneWidget);
      expect(find.textContaining('Qabyo AI ah'), findsOneWidget);
    });
  });

  group('Production (nothing approved)', () {
    testWidgets('every content screen shows the awaiting-approval state', (
      WidgetTester tester,
    ) async {
      final TestApp app = await pumpApp(
        tester,
        initial: Routes.wuduLearn,
        wuduContent: releaseWuduContent,
      );
      for (final String route in <String>[
        Routes.wuduLearn,
        Routes.wuduLearnStep('complete'),
        Routes.wuduLearnStep('essential', 2),
        Routes.wuduLearnDone('complete'),
        Routes.wuduIntro,
        Routes.wuduConditions,
        Routes.wuduObligatory,
        Routes.wuduSunnah,
        Routes.wuduDua,
      ]) {
        await app.go(route);
        expect(
          find.text('Wuxuu sugayaa ansixinta culimada'),
          findsOneWidget,
          reason: route,
        );
        expect(find.textContaining('Qabyo AI ah'), findsNothing);
        expect(find.byType(WuduStepPage), findsNothing);
      }
    });
  });

  group('Learning modes and navigation', () {
    testWidgets('essential mode: 5 obligatory steps, minimum shown', (
      WidgetTester tester,
    ) async {
      final TestApp app = await pumpApp(
        tester,
        size: _tall,
        initial: Routes.wuduLearnStep('essential'),
      );
      expect(find.text('Tallaabo 1 / 5'), findsOneWidget);
      expect(find.text('Niyadda'), findsOneWidget);
      expect(find.text('Faral · فرض'), findsOneWidget);
      expect(find.text('Waxa waajibka ah (ugu yar)'), findsOneWidget);
      expect(find.text('Sida dhammaystiran'), findsNothing);
      await _next(tester, app);
      expect(find.text('Tallaabo 2 / 5'), findsOneWidget);
      expect(find.text('Dhaqidda wejiga'), findsOneWidget);
      await tester.tap(find.text('Hore'));
      await app.settle();
      expect(find.text('Tallaabo 1 / 5'), findsOneWidget);
    });

    testWidgets('complete mode labels sunnah steps as Sunno', (
      WidgetTester tester,
    ) async {
      final TestApp app = await pumpApp(
        tester,
        size: _tall,
        initial: Routes.wuduLearnStep('complete', 1),
      );
      expect(find.text('Tallaabo 2 / 11'), findsOneWidget);
      expect(find.text('Sunno · سنة'), findsOneWidget);
      expect(find.text('Sida dhammaystiran'), findsOneWidget);
      // Bismillah carries its Arabic text.
      expect(find.textContaining('بِسْمِ'), findsOneWidget);
      await app.settle();
    });

    testWidgets('direct step selection from the step list', (
      WidgetTester tester,
    ) async {
      final TestApp app = await pumpApp(
        tester,
        size: _tall,
        initial: Routes.wuduLearn,
      );
      expect(find.text('Weyso: Faral iyo Sunno'), findsOneWidget);
      await tester.tap(find.text('Dhaqidda wejiga'));
      await app.settle();
      expect(find.text('Tallaabo 6 / 11'), findsOneWidget);
    });

    testWidgets('mode switch changes the step list', (
      WidgetTester tester,
    ) async {
      final TestApp app = await pumpApp(
        tester,
        size: _tall,
        initial: Routes.wuduLearn,
      );
      expect(find.text('Tallaabooyinka · 11 tallaabo'), findsOneWidget);
      await tester.tap(find.text('Weyso: Faralka'));
      await app.settle();
      expect(find.text('Tallaabooyinka · 5 tallaabo'), findsOneWidget);
    });
  });

  group('Progress', () {
    testWidgets('saved locally; continue from the last step', (
      WidgetTester tester,
    ) async {
      final TestApp app = await pumpApp(
        tester,
        initial: Routes.wuduLearnStep('complete'),
      );
      await _next(tester, app);
      await _next(tester, app);
      final WuduProgress p = WuduProgress.decode(
        app.prefs.getString('progress.wudu.complete'),
      );
      expect(p.lastIndex, 2);
      expect(p.completedIds, <String>{
        'wudu.step.intention',
        'wudu.step.bismillah',
      });
      expect(
        app.container.read(settingsProvider).lastPosition?.route,
        Routes.wuduLearnStep('complete', 2),
      );

      await app.go(Routes.wuduLearn);
      expect(find.text('Ka sii wad tallaabo 3'), findsOneWidget);
      await tester.tap(find.text('Ka sii wad tallaabo 3'));
      await app.settle();
      expect(find.text('Tallaabo 3 / 11'), findsOneWidget);
    });

    testWidgets('restart clears progress but keeps preferences', (
      WidgetTester tester,
    ) async {
      final TestApp app = await pumpApp(
        tester,
        size: _tall,
        initial: Routes.wuduLearn,
        themeMode: 'dark',
        extraPrefs: <String, Object>{
          'pref.textScale': 1.3,
          'progress.wudu.complete': const WuduProgress(
            lastIndex: 4,
            completedIds: <String>{'wudu.step.intention'},
          ).encode(),
        },
      );
      expect(find.text('Ka sii wad tallaabo 5'), findsOneWidget);
      await tester.tap(find.text('Dib u bilow'));
      await app.settle();
      expect(find.text('Bilow'), findsOneWidget);
      expect(app.prefs.getString('progress.wudu.complete'), isNull);
      expect(app.prefs.getString('pref.locale'), 'so');
      expect(app.prefs.getString('pref.themeMode'), 'dark');
      expect(app.prefs.getDouble('pref.textScale'), 1.3);
    });

    testWidgets('finish opens the completion screen with disclaimer', (
      WidgetTester tester,
    ) async {
      final TestApp app = await pumpApp(
        tester,
        size: _tall,
        initial: Routes.wuduLearnStep('essential', 4),
      );
      expect(find.text('Tallaabo 5 / 5'), findsOneWidget);
      await tester.tap(find.text('Dhammee'));
      await app.settle();
      expect(find.text('Waad dhammaysay casharka weysada'), findsOneWidget);
      expect(find.textContaining('Ma caddaynayo'), findsOneWidget);
      expect(
        WuduProgress.decode(app.prefs.getString('progress.wudu.essential'))
            .finished,
        isTrue,
      );
      expect(app.container.read(settingsProvider).lastPosition, isNull);

      await tester.tap(find.text('Ku celi casharka weysada'));
      await app.settle();
      expect(find.text('Tallaabo 1 / 5'), findsOneWidget);
    });

    testWidgets('completion links to Salah and Home', (
      WidgetTester tester,
    ) async {
      final TestApp app = await pumpApp(
        tester,
        size: _tall,
        initial: Routes.wuduLearnDone('complete'),
      );
      await tester.ensureVisible(find.text('U gudub barashada salaadda'));
      await app.settle();
      await tester.tap(find.text('U gudub barashada salaadda'));
      await app.settle();
      expect(
        app.router.routerDelegate.currentConfiguration.uri.path,
        Routes.salah,
      );
    });
  });

  group('Illustrations and references', () {
    testWidgets('pending placeholder with manifest alt text; chooser', (
      WidgetTester tester,
    ) async {
      final TestApp app = await pumpApp(
        tester,
        initial: Routes.wuduLearnStep('essential', 2),
      );
      expect(find.text('Dhaqidda gacmaha iyo xusulladooda'), findsOneWidget);
      expect(find.byType(PendingIllustration), findsOneWidget);
      expect(find.byType(ChoiceChip), findsNWidgets(2));
      final IllustrationView v = tester.widget(find.byType(IllustrationView));
      expect(v.semanticLabel, contains('Gacanta midig'));
      await tester.tap(find.widgetWithText(ChoiceChip, '2'));
      await app.settle();
      expect(
        tester
            .widget<IllustrationView>(find.byType(IllustrationView))
            .semanticLabel,
        contains('Gacanta bidix'),
      );
    });

    testWidgets('approved, bundled artwork is drawn (never mirrored)', (
      WidgetTester tester,
    ) async {
      final Map<String, Object?> m =
          jsonDecode(kWuduPreviewJson) as Map<String, Object?>;
      m['assets'] = <Object?>[
        <String, Object?>{
          'assetId': 'img.test',
          'filePath': 'assets/images/icons/marker_correct.svg',
          'format': 'svg',
          'role': 'step',
          'contentIds': <String>['wudu.step.wash_face'],
          'approvalStatus': 'approved',
          'bundled': true,
        },
      ];
      await pumpApp(
        tester,
        locale: 'ar',
        initial: Routes.wuduLearnStep('essential', 1),
        wuduContent: WuduContent.parse(jsonEncode(m), ContentChannel.preview),
      );
      expect(find.byType(SvgPicture), findsOneWidget);
      expect(find.byType(PendingIllustration), findsNothing);
      expect(directionAt(tester, find.byType(SvgPicture)), TextDirection.ltr);
    });

    testWidgets('expandable reference opens the citation details', (
      WidgetTester tester,
    ) async {
      final TestApp app = await pumpApp(
        tester,
        size: _tall,
        initial: Routes.wuduLearnStep('essential', 1),
      );
      await tester.tap(find.text('Tixraacyada (3)'));
      await app.settle();
      await tester.tap(find.textContaining('5:6'));
      await app.settle();
      expect(find.text('cit.quran.5_6'), findsOneWidget);
      expect(
        find.text('Lama xaqiijin (waa in tifaftire hubiyaa)'),
        findsOneWidget,
      );
    });
  });

  group('Localization, themes and text size', () {
    testWidgets('language switch updates step text; Arabic is RTL', (
      WidgetTester tester,
    ) async {
      final TestApp app = await pumpApp(
        tester,
        locale: 'en',
        initial: Routes.wuduLearnStep('essential'),
      );
      expect(find.text('Intention'), findsOneWidget);
      expect(find.text('Obligatory · فرض'), findsOneWidget);

      await app.container
          .read(settingsProvider.notifier)
          .setLanguage(AppLanguage.arabic);
      await app.settle();
      expect(find.text('النية'), findsOneWidget);
      // In Arabic the badge shows the term itself, without duplication.
      expect(find.text('فرض'), findsOneWidget);
      expect(directionAt(tester, find.text('النية')), TextDirection.rtl);
    });

    testWidgets('Arabic recitation keeps its exact diacritics in every UI', (
      WidgetTester tester,
    ) async {
      const String shahada =
          'أَشْهَدُ أَنْ لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، وَأَشْهَدُ أَنَّ مُحَمَّدًا عَبْدُهُ وَرَسُولُهُ';
      for (final String lang in <String>['so', 'en', 'ar']) {
        await pumpApp(tester, locale: lang, initial: Routes.wuduDua);
        expect(find.text(shahada), findsOneWidget, reason: lang);
        expect(directionAt(tester, find.text(shahada)), TextDirection.rtl);
      }
    });

    for (final String theme in <String>['light', 'dark']) {
      testWidgets('step and completion render in $theme mode', (
        WidgetTester tester,
      ) async {
        final TestApp app = await pumpApp(
          tester,
          themeMode: theme,
          initial: Routes.wuduLearnStep('complete', 10),
        );
        expect(tester.takeException(), isNull);
        await app.go(Routes.wuduLearnDone('complete'));
        expect(tester.takeException(), isNull);
        expect(find.text('Waad dhammaysay casharka weysada'), findsOneWidget);
      });
    }

    testWidgets('max text size on a small phone: no overflow', (
      WidgetTester tester,
    ) async {
      final TestApp app = await pumpApp(
        tester,
        size: const Size(320, 640),
        extraPrefs: <String, Object>{'pref.textScale': 1.6},
        initial: Routes.wuduLearn,
      );
      for (final String r in <String>[
        Routes.wuduLearn,
        for (int i = 0; i < 11; i++) Routes.wuduLearnStep('complete', i),
        Routes.wuduLearnDone('essential'),
      ]) {
        await app.go(r);
        expect(tester.takeException(), isNull, reason: r);
      }
    });
  });
}
