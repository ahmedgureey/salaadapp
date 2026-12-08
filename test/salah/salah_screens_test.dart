import 'package:barosalaada/app/router/routes.dart';
import 'package:barosalaada/core/settings/app_settings.dart';
import 'package:barosalaada/core/settings/settings_controller.dart';
import 'package:barosalaada/features/learning/audio_controls.dart';
import 'package:barosalaada/features/learning/illustration_view.dart';
import 'package:barosalaada/features/salah/data/salah_progress.dart';
import 'package:barosalaada/features/salah/data/salah_repository.dart';
import 'package:barosalaada/features/wudu/wudu_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

/// Tall enough that whole pages are built without scrolling.
const Size _tall = Size(400, 2600);

/// Index of [action] in rak'ah [rakah] of [prayer] in the flat sequence.
int _indexOf(String prayer, int rakah, String action) => previewSalahContent
    .sequenceOf(prayer)
    .indexWhere(
      (SalahEntry e) =>
          e.rakah == rakah && e.actionId == 'salah.action.$action',
    );

void main() {
  group('Overview', () {
    testWidgets('lists the eight Somali sections of the brief', (
      WidgetTester tester,
    ) async {
      await pumpApp(tester, size: _tall, initial: Routes.salah);
      for (final String label in <String>[
        'Hordhaca Salaadda',
        'Shuruudaha Salaadda',
        'Arkaanta Salaadda',
        'Sunnada Salaadda',
        'Sida Loo Tukado',
        'Khaladaadka Salaadda',
        'Waxyaabaha Salaadda Buriya',
        'Sujuudda Sahwiga',
      ]) {
        expect(find.text(label), findsOneWidget, reason: label);
      }
    });

    testWidgets('conditions show obligation and validity from the bundle', (
      WidgetTester tester,
    ) async {
      await pumpApp(tester, size: _tall, initial: Routes.salahConditions);
      const String lang = 'so';
      for (final String id in <String>[
        SalahIds.topicObligation,
        SalahIds.topicConditions,
      ]) {
        expect(
          find.text(previewSalahContent.topic(id)!.title.of(lang)),
          findsOneWidget,
        );
      }
      expect(find.textContaining('Qabyo AI ah'), findsWidgets);
    });

    testWidgets('mistakes are a navigation entry only (Phase 8)', (
      WidgetTester tester,
    ) async {
      final TestApp app = await pumpApp(tester, initial: Routes.salah);
      await tester.tap(find.text('Khaladaadka Salaadda'));
      await app.settle();
      expect(find.textContaining('marxaladda xigta'), findsOneWidget);
    });
  });

  group('Prayer selection', () {
    testWidgets('five prayers with rak\'ah count, intro, start and rak\'ah', (
      WidgetTester tester,
    ) async {
      await pumpApp(tester, size: _tall, initial: Routes.salahPrayers);
      for (final SalahPrayer p in previewSalahContent.prayers) {
        expect(find.text(p.title.of('so')), findsOneWidget);
        expect(find.text(p.description!.of('so')), findsWidgets);
      }
      expect(find.text('2 rakcadood'), findsOneWidget);
      expect(find.text('3 rakcadood'), findsOneWidget);
      expect(find.text('4 rakcadood'), findsNWidgets(3));
      expect(find.text('Bilow'), findsNWidgets(5));
      expect(find.text('Dooro rakcada'), findsNWidgets(5));
    });

    testWidgets('saved progress turns Start into Continue', (
      WidgetTester tester,
    ) async {
      await pumpApp(
        tester,
        size: _tall,
        initial: Routes.salahPrayers,
        extraPrefs: <String, Object>{
          SalahProgressController.keyFor('asr'): const SalahProgress(
            lastIndex: 7,
          ).encode(),
        },
      );
      expect(find.text('Ka sii wad tallaabo 8'), findsOneWidget);
      expect(find.text('Bilow'), findsNWidgets(4));
    });
  });

  group('Instructional screen', () {
    testWidgets('header shows prayer, rak\'ah, step and progress', (
      WidgetTester tester,
    ) async {
      await pumpApp(tester, size: _tall, initial: Routes.prayerGuide('fajr'));
      expect(find.text('Salaadda Subax'), findsOneWidget);
      expect(find.text('Rakcada 1 ee 2 · Tallaabada 1 ee 14'), findsOneWidget);
      expect(find.text('Tallaabo 1 / 31'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsWidgets);
      expect(find.byType(IllustrationView), findsOneWidget);
      expect(find.text('Hore'), findsOneWidget);
      expect(find.text('Xiga'), findsOneWidget);
    });

    testWidgets('qunut appears in Fajr rak\'ah 2 as sunnah ab\'ad', (
      WidgetTester tester,
    ) async {
      final int i = _indexOf('fajr', 2, 'qunut');
      await pumpApp(
        tester,
        size: _tall,
        initial: Routes.prayerGuide('fajr', i),
      );
      expect(find.text('Rakcada 2 ee 2 · Tallaabada 8 ee 17'), findsOneWidget);
      expect(find.text("Sunne (ab'aad) · سنة بعض"), findsOneWidget);
      expect(
        find.text(previewSalahContent.recitation('recitation.qunut')!.arabic),
        findsOneWidget,
      );
    });

    testWidgets('ruku shows pillar badge and the tuma\'ninah note', (
      WidgetTester tester,
    ) async {
      await pumpApp(
        tester,
        size: _tall,
        initial: Routes.prayerGuide('dhuhr', _indexOf('dhuhr', 3, 'ruku')),
      );
      expect(find.text('Rukun · ركن'), findsOneWidget);
      expect(
        find.text('Halkan degganaan (tumaniino) waa waajib'),
        findsOneWidget,
      );
    });

    testWidgets('aloud and silent recitation follow the data', (
      WidgetTester tester,
    ) async {
      final TestApp app = await pumpApp(
        tester,
        size: _tall,
        initial: Routes.prayerGuide(
          'maghrib',
          _indexOf('maghrib', 1, 'fatiha'),
        ),
      );
      expect(find.text('Kor baa loo akhriyaa'), findsOneWidget);
      await app.go(
        Routes.prayerGuide('maghrib', _indexOf('maghrib', 3, 'fatiha')),
      );
      expect(find.text('Hoos baa loo akhriyaa'), findsOneWidget);
    });

    testWidgets('Arabic stays RTL with exact text; audio hidden', (
      WidgetTester tester,
    ) async {
      await pumpApp(
        tester,
        size: _tall,
        locale: 'en',
        initial: Routes.prayerGuide('isha', _indexOf('isha', 1, 'fatiha')),
      );
      final String fatiha = previewSalahContent
          .recitation('recitation.fatiha')!
          .arabic;
      final Finder arabic = find.text(fatiha);
      expect(arabic, findsOneWidget);
      expect(directionAt(tester, arabic), TextDirection.rtl);
      expect(find.byType(RecitationBlock), findsOneWidget);
      // No approved recording exists, so no audio bar is shown.
      expect(find.byTooltip('Play'), findsNothing);
      expect(find.byType(AudioPlayerControls), findsNothing);
    });

    testWidgets('rak\'ah chips jump directly to a rak\'ah', (
      WidgetTester tester,
    ) async {
      final TestApp app = await pumpApp(
        tester,
        size: _tall,
        initial: Routes.prayerGuide('isha'),
      );
      await tester.tap(find.widgetWithText(ChoiceChip, 'Rakcada 4'));
      await app.settle();
      expect(find.text('Rakcada 4 ee 4 · Tallaabada 1 ee 15'), findsOneWidget);
    });

    testWidgets('step list on the overview opens that step', (
      WidgetTester tester,
    ) async {
      final TestApp app = await pumpApp(
        tester,
        size: _tall,
        initial: Routes.prayer('fajr'),
      );
      await tester.tap(find.text('Rakcada 2'));
      await app.settle();
      await tester.tap(find.text('20'));
      await app.settle();
      expect(find.text('Tallaabo 20 / 31'), findsOneWidget);
    });

    testWidgets('female figure shows the pending notice, not a man', (
      WidgetTester tester,
    ) async {
      final TestApp app = await pumpApp(
        tester,
        size: _tall,
        initial: Routes.prayer('asr'),
      );
      await tester.tap(find.text('Naag'));
      await app.settle();
      expect(
        find.textContaining('Sawirada haweenka weli lama diyaarin'),
        findsOneWidget,
      );
      expect(app.prefs.getString(SalahGenderController.key), 'female');
      await app.go(Routes.prayerGuide('asr', _indexOf('asr', 1, 'ruku')));
      expect(
        find.bySemanticsLabel(RegExp('Sawirada haweenka weli lama diyaarin')),
        findsOneWidget,
      );
    });
  });

  group('Progress and completion', () {
    testWidgets('Next records progress; it survives a language change', (
      WidgetTester tester,
    ) async {
      final TestApp app = await pumpApp(
        tester,
        size: _tall,
        initial: Routes.prayerGuide('dhuhr'),
      );
      await tester.tap(find.text('Xiga'));
      await app.settle();
      await tester.tap(find.text('Xiga'));
      await app.settle();
      final SalahProgress p = app.container
          .read(salahProgressProvider.notifier)
          .of('dhuhr');
      expect(p.lastIndex, 2);
      expect(p.completedIds, hasLength(2));
      await app.container
          .read(settingsProvider.notifier)
          .setLanguage(AppLanguage.english);
      await app.settle();
      expect(
        SalahProgress.decode(
          app.prefs.getString(SalahProgressController.keyFor('dhuhr')),
        ).lastIndex,
        2,
      );
      await app.go(Routes.salahPrayers);
      expect(find.text('Continue at step 3'), findsOneWidget);
    });

    testWidgets('restart clears only that prayer', (WidgetTester tester) async {
      final TestApp app = await pumpApp(
        tester,
        size: _tall,
        initial: Routes.prayer('maghrib'),
        extraPrefs: <String, Object>{
          SalahProgressController.keyFor('maghrib'): const SalahProgress(
            lastIndex: 5,
          ).encode(),
          SalahProgressController.keyFor('fajr'): const SalahProgress(
            lastIndex: 3,
          ).encode(),
          'pref.themeMode': 'dark',
        },
      );
      await tester.tap(find.text('Dib u bilow'));
      await app.settle();
      expect(
        app.prefs.getString(SalahProgressController.keyFor('maghrib')),
        isNull,
      );
      expect(
        app.prefs.getString(SalahProgressController.keyFor('fajr')),
        isNotNull,
      );
      expect(app.prefs.getString('pref.themeMode'), 'dark');
    });

    testWidgets('finishing opens a learning-only completion screen', (
      WidgetTester tester,
    ) async {
      final int last = previewSalahContent.sequenceOf('fajr').length - 1;
      final TestApp app = await pumpApp(
        tester,
        size: _tall,
        initial: Routes.prayerGuide('fajr', last),
      );
      await tester.tap(find.text('Dhammee'));
      await app.settle();
      expect(
        find.text('Waad dhammaysay casharka Salaadda Subax'),
        findsOneWidget,
      );
      expect(find.textContaining('waa barasho oo keliya'), findsOneWidget);
      expect(find.text('Ku celi casharkan'), findsOneWidget);
      expect(find.text('Dooro salaad kale'), findsOneWidget);
      expect(find.text('Ku noqo Hoyga'), findsOneWidget);
      expect(
        app.container.read(salahProgressProvider.notifier).of('fajr').finished,
        isTrue,
      );
      await tester.tap(find.text('Dooro salaad kale'));
      await app.settle();
      expect(find.text('Salaadda Subax'), findsOneWidget);
    });
  });

  group('Sujud al-Sahw', () {
    testWidgets('introduction and guide', (WidgetTester tester) async {
      final TestApp app = await pumpApp(
        tester,
        size: _tall,
        initial: Routes.salahSahw,
      );
      for (final String id
          in previewSalahContent.topic(SalahIds.topicSahw)!.itemIds) {
        expect(
          find.text(previewSalahContent.item(id)!.title.of('so')),
          findsOneWidget,
        );
      }
      await tester.ensureVisible(find.text('Sida loo sameeyo'));
      await app.settle();
      await tester.tap(find.text('Sida loo sameeyo'));
      await app.settle();
      expect(
        find.text('Tallaabo 1 / ${previewSalahContent.sahwSteps.length}'),
        findsOneWidget,
      );
    });
  });

  group('Production (nothing approved)', () {
    testWidgets('every Salah content screen shows awaiting approval', (
      WidgetTester tester,
    ) async {
      final TestApp app = await pumpApp(
        tester,
        initial: Routes.salahPrayers,
        salahContent: releaseSalahContent,
      );
      for (final String route in <String>[
        Routes.salahIntro,
        Routes.salahConditions,
        Routes.salahPillars,
        Routes.salahSunnah,
        Routes.salahNullifiers,
        Routes.salahPrayers,
        Routes.prayer('fajr'),
        Routes.prayerRakahs('isha'),
        Routes.prayerGuide('dhuhr', 3),
        Routes.prayerDone('asr'),
        Routes.salahRecitations,
        Routes.salahQunut,
        Routes.salahSahw,
        Routes.salahSahwGuide(),
      ]) {
        await app.go(route);
        expect(find.byType(ContentPendingState), findsOneWidget, reason: route);
        expect(find.textContaining('Qabyo AI ah'), findsNothing, reason: route);
      }
    });
  });
}
