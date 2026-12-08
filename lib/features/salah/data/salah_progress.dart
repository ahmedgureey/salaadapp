import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/settings/settings_controller.dart';
import '../../wudu/data/wudu_progress.dart';
import 'salah_repository.dart';

/// Local learning progress of one prayer: same shape as the Wudu progress
/// (last step, steps passed with Next, finished).
typedef SalahProgress = WuduProgress;

final NotifierProvider<SalahProgressController, Map<String, SalahProgress>>
salahProgressProvider =
    NotifierProvider<SalahProgressController, Map<String, SalahProgress>>(
      SalahProgressController.new,
    );

/// Saves progress per prayer on the device. Restarting a prayer clears only
/// that prayer; language, theme and text size live in [settingsProvider] and
/// are never touched here, so progress survives a language change.
class SalahProgressController extends Notifier<Map<String, SalahProgress>> {
  static String keyFor(String prayerKey) => 'progress.salah.$prayerKey';

  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  @override
  Map<String, SalahProgress> build() => <String, SalahProgress>{
    for (final String k in SalahIds.prayerOrder)
      k: SalahProgress.decode(_readString(keyFor(k))),
  };

  String? _readString(String key) {
    final Object? v = _prefs.get(key);
    return v is String ? v : null;
  }

  SalahProgress of(String prayerKey) =>
      state[prayerKey] ?? const SalahProgress();

  Future<void> _save(String prayerKey, SalahProgress p) async {
    state = <String, SalahProgress>{...state, prayerKey: p};
    await _prefs.setString(keyFor(prayerKey), p.encode());
  }

  Future<void> visit(String prayerKey, int index) async {
    final SalahProgress p = of(prayerKey);
    if (p.lastIndex == index) return;
    await _save(prayerKey, p.copyWith(lastIndex: index));
  }

  Future<void> markCompleted(String prayerKey, String entryId) async {
    final SalahProgress p = of(prayerKey);
    if (p.completedIds.contains(entryId)) return;
    await _save(
      prayerKey,
      p.copyWith(completedIds: <String>{...p.completedIds, entryId}),
    );
  }

  Future<void> finish(String prayerKey, Iterable<String> entryIds) => _save(
    prayerKey,
    of(prayerKey).copyWith(
      completedIds: <String>{...of(prayerKey).completedIds, ...entryIds},
      finished: true,
      lastIndex: 0,
    ),
  );

  Future<void> restart(String prayerKey) async {
    state = <String, SalahProgress>{...state, prayerKey: const SalahProgress()};
    await _prefs.remove(keyFor(prayerKey));
  }
}

final NotifierProvider<SalahGenderController, SalahGender> salahGenderProvider =
    NotifierProvider<SalahGenderController, SalahGender>(
      SalahGenderController.new,
    );

/// Which figure the learner wants in the illustrations (stored locally).
class SalahGenderController extends Notifier<SalahGender> {
  static const String key = 'pref.salah.gender';

  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  @override
  SalahGender build() => SalahGender.parse(_prefs.get(key));

  Future<void> set(SalahGender g) async {
    state = g;
    await _prefs.setString(key, g.code);
  }
}
