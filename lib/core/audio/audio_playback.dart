import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/learning/audio_controls.dart';

/// Low-level offline player for one bundled audio file.
///
/// No engine ships yet: no recording has been approved (AUDIO_MANIFEST.json,
/// recordingStatus `not_recorded`), so adding a native audio plugin now would
/// only add an unused dependency. When the first recording is approved, an
/// implementation (e.g. over just_audio with bundled assets) is provided
/// through [audioEngineFactoryProvider]; the UI and lifecycle below do not
/// change.
abstract class AudioEngine {
  /// Loads [assetPath] and returns its duration. Throws if it is missing.
  Future<Duration> load(String assetPath);
  Future<void> play();
  Future<void> pause();
  Future<void> seekToStart();
  Future<void> stop();
  Future<void> dispose();

  /// Current playback position, reported while playing.
  Stream<Duration> get positions;

  /// Emits once each time playback reaches the end.
  Stream<void> get completions;
}

typedef AudioEngineFactory = AudioEngine Function();

/// Null means "no engine": every recording is treated as unavailable and the
/// controls stay hidden (graceful handling of missing audio).
final Provider<AudioEngineFactory?> audioEngineFactoryProvider =
    Provider<AudioEngineFactory?>((Ref ref) => null);

/// Makes sure only one recording plays at a time (no overlapping audio).
class AudioCoordinator {
  EngineAudioController? _active;

  @visibleForTesting
  EngineAudioController? get active => _active;

  Future<void> _activate(EngineAudioController c) async {
    final EngineAudioController? previous = _active;
    _active = c;
    if (previous != null && !identical(previous, c)) await previous.pause();
  }

  void _release(EngineAudioController c) {
    if (identical(_active, c)) _active = null;
  }

  /// Stops whatever is playing, e.g. when leaving a screen.
  Future<void> stopAll() async => _active?.stop();
}

final Provider<AudioCoordinator> audioCoordinatorProvider =
    Provider<AudioCoordinator>((Ref ref) => AudioCoordinator());

/// [AudioPlaybackController] over an [AudioEngine]. Created by the screen
/// that shows the controls and disposed with it, which stops playback
/// automatically when the user leaves.
class EngineAudioController extends AudioPlaybackController {
  EngineAudioController({
    required this.assetPath,
    required this._engine,
    required this._coordinator,
  }) {
    _positionSub = _engine.positions.listen((Duration p) {
      _position = p;
      notifyListeners();
    });
    _completeSub = _engine.completions.listen((_) {
      _position = _duration;
      _set(AudioPlaybackStatus.completed);
    });
    unawaited(_load());
  }

  final String assetPath;
  final AudioEngine _engine;
  final AudioCoordinator _coordinator;
  late final StreamSubscription<Duration> _positionSub;
  late final StreamSubscription<void> _completeSub;

  AudioPlaybackStatus _status = AudioPlaybackStatus.loading;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  bool _disposed = false;

  @override
  AudioPlaybackStatus get status => _status;
  @override
  Duration get position => _position;
  @override
  Duration get duration => _duration;

  void _set(AudioPlaybackStatus s) {
    if (_disposed) return;
    _status = s;
    notifyListeners();
  }

  Future<void> _load() async {
    try {
      _duration = await _engine.load(assetPath);
      _set(AudioPlaybackStatus.ready);
    } on Object {
      // Missing or unreadable file: hide the controls instead of failing.
      _set(AudioPlaybackStatus.unavailable);
    }
  }

  bool get _usable =>
      !_disposed &&
      _status != AudioPlaybackStatus.unavailable &&
      _status != AudioPlaybackStatus.loading;

  @override
  Future<void> play() async {
    if (!_usable) return;
    await _coordinator._activate(this);
    if (_status == AudioPlaybackStatus.completed) {
      await _engine.seekToStart();
      _position = Duration.zero;
    }
    try {
      await _engine.play();
      _set(AudioPlaybackStatus.playing);
    } on Object {
      _set(AudioPlaybackStatus.error);
    }
  }

  @override
  Future<void> pause() async {
    if (_status != AudioPlaybackStatus.playing) return;
    await _engine.pause();
    _set(AudioPlaybackStatus.paused);
  }

  @override
  Future<void> replay() async {
    if (!_usable) return;
    await _engine.seekToStart();
    _position = Duration.zero;
    _status = AudioPlaybackStatus.ready;
    await play();
  }

  Future<void> stop() async {
    if (_disposed) return;
    await _engine.stop();
    _position = Duration.zero;
    if (_status == AudioPlaybackStatus.playing ||
        _status == AudioPlaybackStatus.paused) {
      _set(AudioPlaybackStatus.ready);
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _coordinator._release(this);
    unawaited(_positionSub.cancel());
    unawaited(_completeSub.cancel());
    unawaited(_engine.stop().whenComplete(_engine.dispose));
    super.dispose();
  }
}
