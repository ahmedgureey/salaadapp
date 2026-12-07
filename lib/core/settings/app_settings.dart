import 'package:flutter/material.dart';

/// Languages supported by the app (REQUIREMENTS.md §2.1).
enum AppLanguage {
  somali('so'),
  english('en'),
  arabic('ar');

  const AppLanguage(this.code);

  final String code;

  Locale get locale => Locale(code);

  bool get isRtl => this == AppLanguage.arabic;

  /// Name of the language written in its own script (FR-ONB-02).
  String get nativeName => switch (this) {
    AppLanguage.somali => 'Soomaali',
    AppLanguage.english => 'English',
    AppLanguage.arabic => 'العربية',
  };

  static AppLanguage? fromCode(String? code) {
    for (final AppLanguage l in values) {
      if (l.code == code) return l;
    }
    return null;
  }

  /// Suggested default from the device locale (FR-ONB-04).
  static AppLanguage suggestFrom(Locale deviceLocale) =>
      fromCode(deviceLocale.languageCode) ?? AppLanguage.english;
}

/// Where the user last stopped inside a step guide (FR-HOME-02).
@immutable
class LastPosition {
  const LastPosition({required this.route, required this.titleKey});

  /// Route that reopens the guide at the saved step.
  final String route;

  /// Identifier the UI turns into a localized label (e.g. `wudu`, `fajr`).
  final String titleKey;

  String encode() => '$titleKey|$route';

  static LastPosition? decode(String? raw) {
    if (raw == null) return null;
    final int i = raw.indexOf('|');
    if (i <= 0 || i == raw.length - 1) return null;
    final String route = raw.substring(i + 1);
    if (!route.startsWith('/')) return null;
    return LastPosition(titleKey: raw.substring(0, i), route: route);
  }

  @override
  bool operator ==(Object other) =>
      other is LastPosition &&
      other.route == route &&
      other.titleKey == titleKey;

  @override
  int get hashCode => Object.hash(route, titleKey);
}

@immutable
class AppSettings {
  const AppSettings({
    this.language,
    this.themeMode = ThemeMode.system,
    this.textScale = 1.0,
    this.lastPosition,
  });

  /// `null` until the user has picked a language on first launch.
  final AppLanguage? language;
  final ThemeMode themeMode;

  /// In-app text size multiplier (FR-SET-04).
  final double textScale;
  final LastPosition? lastPosition;

  bool get hasChosenLanguage => language != null;

  AppSettings copyWith({
    AppLanguage? language,
    ThemeMode? themeMode,
    double? textScale,
    LastPosition? lastPosition,
    bool clearLastPosition = false,
  }) {
    return AppSettings(
      language: language ?? this.language,
      themeMode: themeMode ?? this.themeMode,
      textScale: textScale ?? this.textScale,
      lastPosition: clearLastPosition
          ? null
          : (lastPosition ?? this.lastPosition),
    );
  }
}
