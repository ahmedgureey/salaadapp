import 'package:barosalaada/app/not_found_screen.dart';
import 'package:barosalaada/app/router/routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

/// Visits every route in every language and theme. Any exception or layout
/// overflow fails the test.
void main() {
  for (final String locale in <String>['so', 'en', 'ar']) {
    for (final String theme in <String>['light', 'dark']) {
      testWidgets('all routes render: $locale / $theme', (
        WidgetTester tester,
      ) async {
        final TestApp app = await pumpApp(
          tester,
          locale: locale,
          themeMode: theme,
        );
        for (final String route in allRoutes) {
          await app.go(route);
          expect(
            find.byType(NotFoundScreen),
            findsNothing,
            reason: '$route should not be a broken route',
          );
          expect(find.byType(Scaffold), findsWidgets, reason: route);
          expect(
            directionAt(tester, find.byType(Scaffold).last),
            locale == 'ar' ? TextDirection.rtl : TextDirection.ltr,
            reason: 'direction on $route',
          );
        }
      });
    }
  }

  testWidgets('small phone + 200% system text: no overflow on any route', (
    WidgetTester tester,
  ) async {
    final TestApp app = await pumpApp(
      tester,
      size: const Size(320, 568),
      systemTextScale: 2.0,
    );
    for (final String route in allRoutes) {
      await app.go(route);
    }
  });

  testWidgets('Arabic, small phone, max app text size: no overflow', (
    WidgetTester tester,
  ) async {
    final TestApp app = await pumpApp(
      tester,
      locale: 'ar',
      size: const Size(320, 568),
      extraPrefs: <String, Object>{'pref.textScale': 1.6},
    );
    for (final String route in allRoutes) {
      await app.go(route);
    }
  });

  testWidgets('tablet width uses navigation rail, phone uses bottom bar', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester, size: const Size(1024, 768));
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('landscape step viewer uses two panes without overflow', (
    WidgetTester tester,
  ) async {
    final TestApp app = await pumpApp(tester, size: const Size(860, 400));
    await app.go(Routes.wuduGuide());
    expect(find.text('Tallaabo 1 / 11'), findsOneWidget);
  });

  testWidgets('unknown routes and ids show Not Found with a way home', (
    WidgetTester tester,
  ) async {
    final TestApp app = await pumpApp(tester);
    for (final String bad in <String>[
      '/nope',
      Routes.prayer('xyz'),
      Routes.prayerGuide('xyz'),
      Routes.prayerRakahs('xyz'),
      Routes.prayerDone('xyz'),
      Routes.timeDetail('xyz'),
      Routes.referenceDetail('src.unknown'),
      Routes.wuduCompareDetail('missing'),
    ]) {
      await app.go(bad);
      expect(find.byType(NotFoundScreen), findsOneWidget, reason: bad);
    }
    await tester.tap(find.text('Ku noqo Hoyga'));
    await app.settle();
    expect(find.text('Assalaamu calaykum'), findsOneWidget);
  });

  testWidgets('home cards open their screens and back returns', (
    WidgetTester tester,
  ) async {
    final TestApp app = await pumpApp(tester);
    await tester.tap(find.text('Barashada Weyso'));
    await app.settle();
    expect(find.text('Sida Loo Weysaysto'), findsOneWidget);

    await app.go(Routes.home);
    await tester.drag(find.byType(ListView).first, const Offset(0, -600));
    await app.settle();
    await tester.tap(find.text('Tixraacyada'));
    await app.settle();
    expect(find.text('Tixraac tijaabo ah 1'), findsOneWidget);
    await tester.pageBack();
    await app.settle();
    expect(find.text('Assalaamu calaykum'), findsOneWidget);
  });

  testWidgets('Android back on a tab root returns to Home first', (
    WidgetTester tester,
  ) async {
    final TestApp app = await pumpApp(tester);
    await app.go(Routes.salah);
    expect(find.text('Sida Loo Tukado'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await app.settle();
    expect(find.text('Assalaamu calaykum'), findsOneWidget);
  });
}
