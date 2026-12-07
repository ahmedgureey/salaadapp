import 'dart:convert';

import 'package:barosalaada/app/router/routes.dart';
import 'package:barosalaada/core/content/content_channel.dart';
import 'package:barosalaada/core/content/content_models.dart';
import 'package:barosalaada/core/content/preview/wudu_preview.g.dart';
import 'package:barosalaada/features/learning/illustration_view.dart';
import 'package:barosalaada/features/wudu/data/wudu_progress.dart';
import 'package:barosalaada/features/wudu/data/wudu_repository.dart';
import 'package:barosalaada/features/wudu/wudu_mistakes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

/// Tall enough that whole pages are built without scrolling.
const Size _tall = Size(400, 3200);
const Size _wide = Size(900, 3200);

String _so(String id) => previewWuduContent.mistake(id)!.title.of('so');

const String _elbows = 'wudu.mistake.elbows_missed';

void main() {
  group('Mistakes overview', () {
    testWidgets('categories, all 11 mistakes and group badges', (
      WidgetTester tester,
    ) async {
      await pumpApp(tester, size: _tall, initial: Routes.wuduMistakes);
      for (final String h in <String>[
        'Niyadda',
        'Dhaqidda wejiga',
        'Dhaqidda gacmaha ilaa xusulka',
        'Marsashada madaxa',
        'Dhaqidda lugaha',
        'Tartiibta (kala horraynta)',
        'Isticmaalka biyaha',
        'Waxyaabaha biyaha celiya',
        'Khaladaad kale',
      ]) {
        expect(find.text(h), findsOneWidget, reason: h);
      }
      // Categories without content are not shown as empty sections.
      expect(find.text('Dhaqidda calaacalaha'), findsNothing);
      for (final WuduMistake m in previewWuduContent.mistakes) {
        expect(find.text(m.title.of('so')), findsOneWidget, reason: m.id);
      }
      expect(find.textContaining('Qabyo AI ah'), findsOneWidget);
    });

    testWidgets('filter by group shows only that group', (
      WidgetTester tester,
    ) async {
      final TestApp app = await pumpApp(
        tester,
        size: _tall,
        initial: Routes.wuduMistakes,
      );
      await tester.tap(
        find.widgetWithText(FilterChip, 'Waxyaabaha makruuhka ah'),
      );
      await app.settle();
      expect(find.text(_so('wudu.mistake.wasting_water')), findsOneWidget);
      expect(find.text(_so('wudu.mistake.more_than_three')), findsOneWidget);
      expect(find.text(_so(_elbows)), findsNothing);

      await tester.tap(find.widgetWithText(FilterChip, 'Dhammaan'));
      await app.settle();
      expect(find.text(_so(_elbows)), findsOneWidget);
    });
  });

  group('Mistake detail', () {
    testWidgets('all ten required parts', (WidgetTester tester) async {
      final TestApp app = await pumpApp(
        tester,
        size: _tall,
        initial: Routes.wuduMistakes,
      );
      await tester.tap(find.text(_so(_elbows)));
      await app.settle();
      final WuduMistake m = previewWuduContent.mistake(_elbows)!;
      expect(find.text(m.title.of('so')), findsOneWidget); // 1 title
      expect(find.text('Khalad 1 / 11'), findsOneWidget);
      // 2-3 correct / incorrect: icon + word + method + placeholder.
      expect(find.text('Sax'), findsOneWidget);
      expect(find.text('Khalad'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle), findsOneWidget);
      expect(find.byIcon(Icons.cancel), findsOneWidget);
      expect(find.text(m.correctMethod!.of('so')), findsOneWidget);
      expect(find.text(m.incorrectMethod!.of('so')), findsOneWidget);
      expect(find.byType(PendingIllustration), findsNWidgets(2));
      // 4 classification.
      expect(
        find.text('Khaladaadka saameeya ansaxnimada weysada'),
        findsOneWidget,
      );
      // 5-8 explanation, method, effect, correction.
      expect(find.text('Sharaxaadda khaladka'), findsOneWidget);
      expect(
        find.text('Saamaynta ansaxnimada weysada: Weysadu ma ansaxdo'),
        findsOneWidget,
      );
      expect(find.text('Sixitaanka loo baahan yahay'), findsOneWidget);
      expect(find.text(m.correction!.of('so')), findsOneWidget);
      // 9 expandable references.
      expect(find.text('Tixraacyada (2)'), findsOneWidget);
      await tester.tap(find.text('Tixraacyada (2)'));
      await app.settle();
      expect(find.textContaining('5:6'), findsOneWidget);
      // 10 previous / next.
      expect(
        tester
            .widget<OutlinedButton>(
              find.widgetWithText(OutlinedButton, 'Khaladka hore'),
            )
            .onPressed,
        isNull,
      );
      await tester.tap(find.text('Khaladka xiga'));
      await app.settle();
      expect(find.text('Khalad 2 / 11'), findsOneWidget);
      // Replacing keeps the back stack: back returns to the overview.
      app.router.pop();
      await app.settle();
      expect(find.text('Niyadda'), findsOneWidget);
    });

    testWidgets('side by side on wide screens, stacked on phones', (
      WidgetTester tester,
    ) async {
      await pumpApp(
        tester,
        size: _wide,
        initial: Routes.wuduMistakeDetail(_elbows),
      );
      expect(
        find.byKey(const ValueKey<String>('comparison-side-by-side')),
        findsOneWidget,
      );
      await pumpApp(
        tester,
        size: _tall,
        initial: Routes.wuduMistakeDetail(_elbows),
      );
      expect(
        find.byKey(const ValueKey<String>('comparison-stacked')),
        findsOneWidget,
      );
    });

    testWidgets('makruh shows caution (icon + word), not a red cross', (
      WidgetTester tester,
    ) async {
      await pumpApp(
        tester,
        size: _tall,
        initial: Routes.wuduMistakeDetail('wudu.mistake.wasting_water'),
      );
      expect(find.text('Digniin'), findsOneWidget);
      expect(find.byIcon(Icons.error), findsOneWidget);
      expect(find.byIcon(Icons.cancel), findsNothing);
      expect(find.text('Waxyaabaha makruuhka ah'), findsOneWidget);
      expect(find.textContaining('Weysadu way ansaxdaa'), findsOneWidget);
    });

    testWidgets('no manifest art: text comparison only, no placeholder', (
      WidgetTester tester,
    ) async {
      await pumpApp(
        tester,
        size: _tall,
        initial: Routes.wuduMistakeDetail('wudu.mistake.order_changed'),
      );
      expect(find.text('Sax'), findsOneWidget);
      expect(find.text('Khalad'), findsOneWidget);
      expect(find.byType(PendingIllustration), findsNothing);
    });

    testWidgets('approved art with a missing file falls back safely', (
      WidgetTester tester,
    ) async {
      final Map<String, Object?> m =
          jsonDecode(kWuduPreviewJson) as Map<String, Object?>;
      for (final Object? a in m['assets']! as List<Object?>) {
        final Map<String, Object?> e = a! as Map<String, Object?>;
        if (e['assetId'] == 'img.wudu.mistake_elbow_correct') {
          e['approvalStatus'] = 'approved';
          e['bundled'] = true;
          e['filePath'] = 'assets/images/does_not_exist.webp';
        }
      }
      await pumpApp(
        tester,
        size: _tall,
        initial: Routes.wuduMistakeDetail(_elbows),
        wuduContent: WuduContent.parse(jsonEncode(m), ContentChannel.preview),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(PendingIllustration), findsNWidgets(2));
    });
  });

  group('Cross-module navigation', () {
    testWidgets('step → related mistake → back keeps step and progress', (
      WidgetTester tester,
    ) async {
      final TestApp app = await pumpApp(
        tester,
        size: _tall,
        initial: Routes.wuduLearnStep('complete', 5),
      );
      expect(find.text('Tallaabo 6 / 11'), findsOneWidget);
      expect(
        find.text('Khaladaadka caadiga ah ee tallaabadan'),
        findsOneWidget,
      );
      final String face = _so('wudu.mistake.face_incomplete');
      await tester.ensureVisible(find.text(face));
      await tester.tap(find.text(face));
      await app.settle();
      expect(find.byType(WuduMistakeDetailScreen), findsOneWidget);

      app.router.pop();
      await app.settle();
      expect(find.text('Tallaabo 6 / 11'), findsOneWidget);
      final WuduProgress p = WuduProgress.decode(
        app.prefs.getString('progress.wudu.complete'),
      );
      expect(p.lastIndex, 5);
    });

    testWidgets('steps without mistakes show no section', (
      WidgetTester tester,
    ) async {
      await pumpApp(
        tester,
        size: _tall,
        initial: Routes.wuduLearnStep('complete', 1),
      );
      expect(find.text('Khaladaadka caadiga ah ee tallaabadan'), findsNothing);
    });
  });

  group('Nullifiers, misconceptions, doubts', () {
    testWidgets('nullifiers: four items, exception text, related links', (
      WidgetTester tester,
    ) async {
      final TestApp app = await pumpApp(
        tester,
        size: _tall,
        initial: Routes.wuduNullifiers,
      );
      expect(find.text('Waxyaabaha Weysada Buriya'), findsWidgets);
      expect(find.text('Burisa weysada'), findsNWidgets(4));
      expect(find.textContaining('mumakkin'), findsOneWidget);
      expect(find.text('Waxyaabaha aan weysada jebin'), findsOneWidget);
      // Scroll the link clear of the bottom navigation bar, then open it.
      await tester.dragUntilVisible(
        find.text('Shakiga iyo hubaasha'),
        find.byType(Scrollable).first,
        const Offset(0, -200),
      );
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -300));
      await app.settle();
      await tester.tap(find.text('Shakiga iyo hubaasha'));
      await app.settle();
      const String maxim = 'الْيَقِينُ لَا يَزُولُ بِالشَّكِّ';
      expect(find.text(maxim), findsOneWidget);
      expect(directionAt(tester, find.text(maxim)), TextDirection.rtl);
      expect(find.text("Hubaal shaki kuma baaba'do."), findsOneWidget);
      expect(find.text(_so('wudu.mistake.waswas')), findsOneWidget);
    });

    testWidgets('things that do not break wudu, with scholarly difference', (
      WidgetTester tester,
    ) async {
      await pumpApp(tester, size: _tall, initial: Routes.wuduNonNullifiers);
      expect(find.text('Matag.'), findsOneWidget);
      expect(find.text('Timaha ama ciddiyaha oo la jaro.'), findsOneWidget);
      expect(find.text('Khilaaf culimo'), findsWidgets);
    });
  });

  group('Production (nothing approved)', () {
    testWidgets('every Phase 6 screen awaits approval', (
      WidgetTester tester,
    ) async {
      final TestApp app = await pumpApp(
        tester,
        initial: Routes.wuduMistakes,
        wuduContent: releaseWuduContent,
      );
      for (final String r in <String>[
        Routes.wuduMistakes,
        Routes.wuduMistakeDetail(_elbows),
        Routes.wuduNullifiers,
        Routes.wuduNonNullifiers,
        Routes.wuduDoubts,
      ]) {
        await app.go(r);
        expect(
          find.text('Wuxuu sugayaa ansixinta culimada'),
          findsOneWidget,
          reason: r,
        );
        expect(find.textContaining('Qabyo AI ah'), findsNothing, reason: r);
      }
    });
  });

  group('Localization, themes and text size', () {
    testWidgets('English labels; Arabic detail is RTL', (
      WidgetTester tester,
    ) async {
      await pumpApp(
        tester,
        locale: 'en',
        size: _tall,
        initial: Routes.wuduMistakeDetail(_elbows),
      );
      expect(find.text('Correct'), findsOneWidget);
      expect(find.text('Incorrect'), findsOneWidget);
      expect(find.text('Mistake 1 of 11'), findsOneWidget);

      await pumpApp(
        tester,
        locale: 'ar',
        size: _tall,
        initial: Routes.wuduMistakeDetail(_elbows),
      );
      final String title = previewWuduContent.mistake(_elbows)!.title.of('ar');
      expect(find.text(title), findsOneWidget);
      expect(directionAt(tester, find.text(title)), TextDirection.rtl);
      expect(find.text('صحيح'), findsOneWidget);
    });

    for (final String theme in <String>['light', 'dark']) {
      testWidgets('Phase 6 screens render in $theme mode', (
        WidgetTester tester,
      ) async {
        final TestApp app = await pumpApp(
          tester,
          themeMode: theme,
          initial: Routes.wuduMistakes,
        );
        for (final String r in <String>[
          Routes.wuduMistakes,
          Routes.wuduMistakeDetail(_elbows),
          Routes.wuduMistakeDetail('wudu.mistake.wasting_water'),
          Routes.wuduNullifiers,
          Routes.wuduDoubts,
        ]) {
          await app.go(r);
          expect(tester.takeException(), isNull, reason: r);
        }
      });
    }

    testWidgets('max text size on a small phone: no overflow', (
      WidgetTester tester,
    ) async {
      final TestApp app = await pumpApp(
        tester,
        size: const Size(320, 640),
        extraPrefs: <String, Object>{'pref.textScale': 1.6},
        initial: Routes.wuduMistakes,
      );
      for (final String r in <String>[
        Routes.wuduMistakes,
        for (final WuduMistake m in previewWuduContent.mistakes)
          Routes.wuduMistakeDetail(m.id),
        Routes.wuduNullifiers,
        Routes.wuduNonNullifiers,
        Routes.wuduDoubts,
      ]) {
        await app.go(r);
        expect(tester.takeException(), isNull, reason: r);
      }
    });
  });
}
