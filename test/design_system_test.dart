import 'dart:math' as math;

import 'package:barosalaada/core/settings/app_settings.dart';
import 'package:barosalaada/core/settings/preferences_service.dart';
import 'package:barosalaada/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

double _luminance(Color c) {
  double ch(double v) =>
      v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * ch(c.r) + 0.7152 * ch(c.g) + 0.0722 * ch(c.b);
}

double contrast(Color a, Color b) {
  final double la = _luminance(a);
  final double lb = _luminance(b);
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  group('WCAG AA contrast (NFR-A11Y-01)', () {
    for (final Brightness b in Brightness.values) {
      test('text pairs ≥ 4.5:1 in ${b.name} theme', () {
        final ColorScheme s = buildColorScheme(b);
        final AppSemanticColors x = b == Brightness.light
            ? AppSemanticColors.light
            : AppSemanticColors.dark;
        final Map<String, (Color, Color)> pairs = <String, (Color, Color)>{
          'onSurface/surface': (s.onSurface, s.surface),
          'onSurfaceVariant/surface': (s.onSurfaceVariant, s.surface),
          'onSurfaceVariant/surfaceContainerHighest': (
            s.onSurfaceVariant,
            s.surfaceContainerHighest,
          ),
          'onSurface/surfaceContainerLowest': (
            s.onSurface,
            s.surfaceContainerLowest,
          ),
          'onPrimary/primary': (s.onPrimary, s.primary),
          'onPrimaryContainer/primaryContainer': (
            s.onPrimaryContainer,
            s.primaryContainer,
          ),
          'onSecondary/secondary': (s.onSecondary, s.secondary),
          'onSecondaryContainer/secondaryContainer': (
            s.onSecondaryContainer,
            s.secondaryContainer,
          ),
          'onTertiaryContainer/tertiaryContainer': (
            s.onTertiaryContainer,
            s.tertiaryContainer,
          ),
          'onError/error': (s.onError, s.error),
          'onErrorContainer/errorContainer': (
            s.onErrorContainer,
            s.errorContainer,
          ),
          'primary/surface (links, labels)': (s.primary, s.surface),
          'onSuccessContainer/successContainer': (
            x.onSuccessContainer,
            x.successContainer,
          ),
          'onWarningContainer/warningContainer': (
            x.onWarningContainer,
            x.warningContainer,
          ),
          'onDevNotice/devNotice': (x.onDevNotice, x.devNotice),
        };
        pairs.forEach((String name, (Color, Color) p) {
          expect(
            contrast(p.$1, p.$2),
            greaterThanOrEqualTo(4.5),
            reason: '$name = ${contrast(p.$1, p.$2).toStringAsFixed(2)}',
          );
        });
      });

      test('non-text indicators ≥ 3:1 in ${b.name} theme', () {
        final ColorScheme s = buildColorScheme(b);
        final AppSemanticColors x = b == Brightness.light
            ? AppSemanticColors.light
            : AppSemanticColors.dark;
        expect(contrast(s.outline, s.surface), greaterThanOrEqualTo(3));
        expect(contrast(x.success, s.surface), greaterThanOrEqualTo(3));
        expect(contrast(s.error, s.surface), greaterThanOrEqualTo(3));
      });
    }
  });

  group('PreferencesService', () {
    Future<PreferencesService> make(Map<String, Object> values) async {
      SharedPreferences.setMockInitialValues(values);
      return PreferencesService(await SharedPreferences.getInstance());
    }

    test('defaults on first launch', () async {
      final AppSettings s = (await make(<String, Object>{})).load();
      expect(s.language, isNull);
      expect(s.themeMode, ThemeMode.system);
      expect(s.textScale, 1.0);
      expect(s.lastPosition, isNull);
    });

    test('round trip', () async {
      final PreferencesService p = await make(<String, Object>{});
      await p.saveLanguage(AppLanguage.somali);
      await p.saveThemeMode(ThemeMode.dark);
      await p.saveTextScale(1.25);
      await p.saveLastPosition(
        const LastPosition(route: '/wudu/guide/2', titleKey: 'wudu'),
      );
      final AppSettings s = p.load();
      expect(s.language, AppLanguage.somali);
      expect(s.themeMode, ThemeMode.dark);
      expect(s.textScale, 1.25);
      expect(s.lastPosition?.route, '/wudu/guide/2');
    });

    test('corrupt or out-of-range values fall back to defaults', () async {
      final AppSettings s = (await make(<String, Object>{
        'pref.locale': 'xx',
        'pref.themeMode': 42,
        'pref.textScale': 9.0,
        'pref.lastPosition': 'garbage',
      })).load();
      expect(s.language, isNull);
      expect(s.themeMode, ThemeMode.system);
      expect(s.textScale, 1.0);
      expect(s.lastPosition, isNull);
    });

    test('text scale is clamped when saved', () async {
      final PreferencesService p = await make(<String, Object>{});
      await p.saveTextScale(5);
      expect(p.load().textScale, 1.6);
    });
  });

  test('device locale suggestion', () {
    expect(AppLanguage.suggestFrom(const Locale('so')), AppLanguage.somali);
    expect(
      AppLanguage.suggestFrom(const Locale('ar', 'EG')),
      AppLanguage.arabic,
    );
    expect(AppLanguage.suggestFrom(const Locale('fr')), AppLanguage.english);
  });
}
