import 'package:barosalaada/app/router/routes.dart';
import 'package:barosalaada/core/settings/app_settings.dart';
import 'package:barosalaada/core/settings/settings_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  testWidgets('first launch: splash → language → home in chosen language', (
    WidgetTester tester,
  ) async {
    final TestApp app = await pumpApp(
      tester,
      initial: Routes.splash,
      locale: null,
    );
    await tester.pump(const Duration(seconds: 2));
    await app.settle();

    // Default suggestion follows the device locale (en in tests).
    expect(find.text('Choose your language'), findsOneWidget);

    await tester.tap(find.text('العربية'));
    await app.settle();
    expect(find.text('اختر اللغة'), findsOneWidget);

    await tester.tap(find.text('متابعة'));
    await app.settle();
    expect(find.text('السلام عليكم'), findsOneWidget);
    expect(directionAt(tester, find.text('السلام عليكم')), TextDirection.rtl);
    expect(app.prefs.getString('pref.locale'), 'ar');
  });

  testWidgets('returning user skips language selection', (
    WidgetTester tester,
  ) async {
    final TestApp app = await pumpApp(tester, initial: Routes.splash);
    await tester.pump(const Duration(seconds: 2));
    await app.settle();
    expect(find.text('Assalaamu calaykum'), findsOneWidget);
  });

  testWidgets('without a language every route redirects to onboarding', (
    WidgetTester tester,
  ) async {
    final TestApp app = await pumpApp(tester, locale: null);
    expect(find.text('Choose your language'), findsOneWidget);
    await app.go(Routes.salah);
    expect(find.text('Choose your language'), findsOneWidget);
  });

  testWidgets('language switch applies at once, without restart', (
    WidgetTester tester,
  ) async {
    final TestApp app = await pumpApp(tester, initial: Routes.settingsLanguage);
    expect(find.text('Luqadda'), findsOneWidget);
    await tester.tap(find.text('English'));
    await app.settle();
    expect(find.text('Language'), findsOneWidget);
    await tester.tap(find.text('العربية'));
    await app.settle();
    expect(find.text('اللغة'), findsOneWidget);
    expect(directionAt(tester, find.text('اللغة')), TextDirection.rtl);
    expect(app.prefs.getString('pref.locale'), 'ar');
  });

  testWidgets('appearance switch changes theme and persists', (
    WidgetTester tester,
  ) async {
    final TestApp app = await pumpApp(
      tester,
      initial: Routes.settingsAppearance,
    );
    await tester.tap(find.text('Mugdi'));
    await app.settle();
    final BuildContext ctx = tester.element(find.text('Mugdi'));
    expect(Theme.of(ctx).brightness, Brightness.dark);
    expect(app.prefs.getString('pref.themeMode'), 'dark');
  });

  testWidgets('text size buttons scale text app-wide and persist', (
    WidgetTester tester,
  ) async {
    final TestApp app = await pumpApp(tester, initial: Routes.settingsTextSize);
    expect(find.text('100%'), findsOneWidget);
    await tester.tap(find.byTooltip('Qoraal ka weyn'));
    await app.settle();
    expect(find.text('105%'), findsOneWidget);
    final BuildContext ctx = tester.element(find.text('105%'));
    expect(MediaQuery.textScalerOf(ctx).scale(10), closeTo(10.5, 0.001));
    expect(app.prefs.getDouble('pref.textScale'), 1.05);
  });

  testWidgets('settings persist across a fresh app start', (
    WidgetTester tester,
  ) async {
    final TestApp app = await pumpApp(
      tester,
      locale: 'en',
      themeMode: 'dark',
      extraPrefs: <String, Object>{'pref.textScale': 1.3},
    );
    final AppSettings s = app.container.read(settingsProvider);
    expect(s.language, AppLanguage.english);
    expect(s.themeMode, ThemeMode.dark);
    expect(s.textScale, 1.3);
  });
}
