import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_settings.dart';
import 'preferences_service.dart';

/// Overridden in `bootstrap.dart` (and in tests) with a real instance.
final Provider<SharedPreferences> sharedPreferencesProvider =
    Provider<SharedPreferences>(
      (Ref ref) => throw UnimplementedError(
        'sharedPreferencesProvider must be overridden',
      ),
    );

final Provider<PreferencesService> preferencesServiceProvider =
    Provider<PreferencesService>(
      (Ref ref) => PreferencesService(ref.watch(sharedPreferencesProvider)),
    );

final NotifierProvider<SettingsController, AppSettings> settingsProvider =
    NotifierProvider<SettingsController, AppSettings>(SettingsController.new);

/// Single source of truth for user preferences. [MaterialApp] watches it, so
/// language, theme and text size change at once without a restart
/// (FR-SET-02..06).
class SettingsController extends Notifier<AppSettings> {
  PreferencesService get _service => ref.read(preferencesServiceProvider);

  @override
  AppSettings build() => ref.read(preferencesServiceProvider).load();

  Future<void> setLanguage(AppLanguage language) async {
    state = state.copyWith(language: language);
    await _service.saveLanguage(language);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await _service.saveThemeMode(mode);
  }

  Future<void> setTextScale(double scale) async {
    state = state.copyWith(textScale: scale);
    await _service.saveTextScale(scale);
  }

  Future<void> setLastPosition(LastPosition? position) async {
    if (position == state.lastPosition) return;
    state = position == null
        ? state.copyWith(clearLastPosition: true)
        : state.copyWith(lastPosition: position);
    await _service.saveLastPosition(position);
  }
}
