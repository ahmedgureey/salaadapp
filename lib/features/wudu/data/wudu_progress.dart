import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/settings/settings_controller.dart';
import 'wudu_repository.dart';

/// Local learning progress for one mode (stored on the device only).
@immutable
class WuduProgress {
  const WuduProgress({
    this.lastIndex = 0,
    this.completedIds = const <String>{},
    this.finished = false,
  });

  /// Step the learner was last on (0-based).
  final int lastIndex;

  /// Steps the learner moved past with "Next".
  final Set<String> completedIds;

  /// True once the completion screen was reached.
  final bool finished;

  bool get isStarted => lastIndex > 0 || completedIds.isNotEmpty || finished;

  WuduProgress copyWith({
    int? lastIndex,
    Set<String>? completedIds,
    bool? finished,
  }) => WuduProgress(
    lastIndex: lastIndex ?? this.lastIndex,
    completedIds: completedIds ?? this.completedIds,
    finished: finished ?? this.finished,
  );

  String encode() => jsonEncode(<String, Object>{
    'lastIndex': lastIndex,
    'completed': completedIds.toList()..sort(),
    'finished': finished,
  });

  /// Tolerates missing or corrupt values (returns a fresh progress).
  static WuduProgress decode(String? raw) {
    if (raw == null) return const WuduProgress();
    try {
      final Object? m = jsonDecode(raw);
      if (m is! Map) return const WuduProgress();
      final Object? i = m['lastIndex'];
      final Object? c = m['completed'];
      return WuduProgress(
        lastIndex: i is int && i >= 0 ? i : 0,
        completedIds: c is List ? c.whereType<String>().toSet() : <String>{},
        finished: m['finished'] == true,
      );
    } on FormatException {
      return const WuduProgress();
    }
  }
}

final NotifierProvider<WuduProgressController, Map<WuduMode, WuduProgress>>
wuduProgressProvider =
    NotifierProvider<WuduProgressController, Map<WuduMode, WuduProgress>>(
      WuduProgressController.new,
    );

/// Saves progress per mode. Restarting clears only the mode's progress;
/// language, theme and text size live in [settingsProvider] and are never
/// touched here.
class WuduProgressController extends Notifier<Map<WuduMode, WuduProgress>> {
  static String keyFor(WuduMode mode) => 'progress.wudu.${mode.segment}';

  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  @override
  Map<WuduMode, WuduProgress> build() => <WuduMode, WuduProgress>{
    for (final WuduMode m in WuduMode.values)
      m: WuduProgress.decode(_readString(keyFor(m))),
  };

  String? _readString(String key) {
    final Object? v = _prefs.get(key);
    return v is String ? v : null;
  }

  WuduProgress of(WuduMode mode) => state[mode] ?? const WuduProgress();

  Future<void> _save(WuduMode mode, WuduProgress p) async {
    state = <WuduMode, WuduProgress>{...state, mode: p};
    await _prefs.setString(keyFor(mode), p.encode());
  }

  Future<void> visit(WuduMode mode, int index) async {
    final WuduProgress p = of(mode);
    if (p.lastIndex == index) return;
    await _save(mode, p.copyWith(lastIndex: index));
  }

  Future<void> markCompleted(WuduMode mode, String stepId) async {
    final WuduProgress p = of(mode);
    if (p.completedIds.contains(stepId)) return;
    await _save(
      mode,
      p.copyWith(completedIds: <String>{...p.completedIds, stepId}),
    );
  }

  Future<void> finish(WuduMode mode, Iterable<String> stepIds) => _save(
    mode,
    of(mode).copyWith(
      completedIds: <String>{...of(mode).completedIds, ...stepIds},
      finished: true,
      lastIndex: 0,
    ),
  );

  Future<void> restart(WuduMode mode) async {
    state = <WuduMode, WuduProgress>{...state, mode: const WuduProgress()};
    await _prefs.remove(keyFor(mode));
  }
}
