import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/app_tokens.dart';
import 'app_settings.dart';

/// Reads and writes UI preferences on the device (DATA_MODEL.md §13).
/// No personal data is stored (NFR-PRIV-01).
class PreferencesService {
  PreferencesService(this._prefs);

  final SharedPreferences _prefs;

  static const String kLocale = 'pref.locale';
  static const String kThemeMode = 'pref.themeMode';
  static const String kTextScale = 'pref.textScale';
  static const String kLastPosition = 'pref.lastPosition';
  static const String kSchemaVersion = 'pref.schemaVersion';
  static const int schemaVersion = 1;

  AppSettings load() {
    return AppSettings(
      language: AppLanguage.fromCode(_safeString(kLocale)),
      themeMode: _parseThemeMode(_safeString(kThemeMode)),
      textScale: _parseTextScale(),
      lastPosition: LastPosition.decode(_safeString(kLastPosition)),
    );
  }

  Future<void> saveLanguage(AppLanguage language) async {
    await _prefs.setString(kLocale, language.code);
    await _prefs.setInt(kSchemaVersion, schemaVersion);
  }

  Future<void> saveThemeMode(ThemeMode mode) =>
      _prefs.setString(kThemeMode, mode.name);

  Future<void> saveTextScale(double scale) => _prefs.setDouble(
    kTextScale,
    scale.clamp(kMinAppTextScale, kMaxAppTextScale),
  );

  Future<void> saveLastPosition(LastPosition? position) async {
    if (position == null) {
      await _prefs.remove(kLastPosition);
    } else {
      await _prefs.setString(kLastPosition, position.encode());
    }
  }

  String? _safeString(String key) {
    final Object? raw = _prefs.get(key);
    if (raw == null || raw is String) return raw as String?;
    debugPrint('PreferencesService: ignoring corrupt value for $key');
    return null;
  }

  ThemeMode _parseThemeMode(String? raw) {
    for (final ThemeMode m in ThemeMode.values) {
      if (m.name == raw) return m;
    }
    return ThemeMode.system;
  }

  double _parseTextScale() {
    final Object? raw = _prefs.get(kTextScale);
    if (raw is double && raw >= kMinAppTextScale && raw <= kMaxAppTextScale) {
      return raw;
    }
    if (raw != null) {
      debugPrint('PreferencesService: resetting invalid text scale');
    }
    return 1.0;
  }
}
