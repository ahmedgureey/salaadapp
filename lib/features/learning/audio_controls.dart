import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/l10n/l10n_ext.dart';
import '../../core/theme/app_tokens.dart';

enum AudioPlaybackStatus {
  /// No approved recording: controls are hidden (FR-AUD-03).
  unavailable,
  loading,
  ready,
  playing,
  paused,
  completed,
  error,
}

/// Playback contract the UI depends on. The real offline implementation
/// (just_audio over bundled assets) arrives in the audio phase; Phase 2 ships
/// only the UI and a silent simulator for the design gallery.
abstract class AudioPlaybackController extends ChangeNotifier {
  AudioPlaybackStatus get status;
  Duration get position;
  Duration get duration;

  Future<void> play();
  Future<void> pause();
  Future<void> replay();
}

/// Offline audio controls: play / pause / replay, progress, loading and
/// error states. Renders nothing when [controller] is null or unavailable.
class AudioPlayerControls extends StatelessWidget {
  const AudioPlayerControls({super.key, required this.controller});

  final AudioPlaybackController? controller;

  @override
  Widget build(BuildContext context) {
    final AudioPlaybackController? c = controller;
    if (c == null) return const SizedBox.shrink();
    return ListenableBuilder(
      listenable: c,
      builder: (BuildContext context, _) {
        if (c.status == AudioPlaybackStatus.unavailable) {
          return const SizedBox.shrink();
        }
        return _AudioBar(controller: c);
      },
    );
  }
}

class _AudioBar extends StatelessWidget {
  const _AudioBar({required this.controller});

  final AudioPlaybackController controller;

  @override
  Widget build(BuildContext context) {
    final ColorScheme s = Theme.of(context).colorScheme;
    final TextTheme t = Theme.of(context).textTheme;
    final l = context.l10n;
    final AudioPlaybackStatus st = controller.status;
    final int total = controller.duration.inMilliseconds;
    final double progress = total == 0
        ? 0
        : (controller.position.inMilliseconds / total).clamp(0.0, 1.0);

    final Widget mainButton = switch (st) {
      AudioPlaybackStatus.loading => const SizedBox(
        width: kMinTouchTarget,
        height: kMinTouchTarget,
        child: Padding(
          padding: EdgeInsets.all(12),
          child: CircularProgressIndicator(strokeWidth: 2.5),
        ),
      ),
      AudioPlaybackStatus.playing => IconButton.filled(
        tooltip: l.audioPause,
        onPressed: controller.pause,
        icon: const Icon(Icons.pause_rounded),
      ),
      AudioPlaybackStatus.completed => IconButton.filled(
        tooltip: l.audioReplay,
        onPressed: controller.replay,
        icon: const Icon(Icons.replay_rounded),
      ),
      AudioPlaybackStatus.error => IconButton.filledTonal(
        tooltip: l.audioReplay,
        onPressed: controller.replay,
        icon: const Icon(Icons.replay_rounded),
      ),
      _ => IconButton.filled(
        tooltip: l.audioPlay,
        onPressed: controller.play,
        icon: const Icon(Icons.play_arrow_rounded),
      ),
    };

    final String label = switch (st) {
      AudioPlaybackStatus.loading => l.audioLoading,
      AudioPlaybackStatus.error => l.audioError,
      AudioPlaybackStatus.playing => l.audioPause,
      AudioPlaybackStatus.completed => l.audioReplay,
      _ => l.audioPlay,
    };

    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.xs,
        AppSpacing.xs,
        AppSpacing.md,
        AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: s.surfaceContainer,
        borderRadius: AppRadius.mdAll,
      ),
      child: Row(
        children: <Widget>[
          mainButton,
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  label,
                  style: t.labelLarge?.copyWith(
                    color: st == AudioPlaybackStatus.error
                        ? s.error
                        : s.onSurface,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Semantics(
                  value: '${(progress * 100).round()}%',
                  child: LinearProgressIndicator(
                    value: st == AudioPlaybackStatus.loading ? null : progress,
                    borderRadius: AppRadius.smAll,
                  ),
                ),
              ],
            ),
          ),
          if (st == AudioPlaybackStatus.playing ||
              st == AudioPlaybackStatus.paused) ...<Widget>[
            const SizedBox(width: AppSpacing.xs),
            IconButton(
              tooltip: l.audioReplay,
              onPressed: controller.replay,
              icon: const Icon(Icons.replay_rounded),
            ),
          ],
          const SizedBox(width: AppSpacing.xs),
          Text(
            _format(
              st == AudioPlaybackStatus.ready
                  ? controller.duration
                  : controller.position,
            ),
            style: t.labelMedium?.copyWith(color: s.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  static String _format(Duration d) {
    final int m = d.inMinutes;
    final int sec = d.inSeconds % 60;
    return '$m:${sec.toString().padLeft(2, '0')}';
  }
}

/// SILENT simulator used only by the design gallery to show every control
/// state. It produces no sound and is never used for real content.
class SimulatedAudioController extends AudioPlaybackController {
  SimulatedAudioController({
    AudioPlaybackStatus initial = AudioPlaybackStatus.ready,
    this.duration = const Duration(seconds: 6),
  }) : _status = initial;

  AudioPlaybackStatus _status;
  Duration _position = Duration.zero;
  Timer? _timer;

  @override
  final Duration duration;

  @override
  AudioPlaybackStatus get status => _status;

  @override
  Duration get position => _position;

  @override
  Future<void> play() async {
    if (_status == AudioPlaybackStatus.completed) _position = Duration.zero;
    _status = AudioPlaybackStatus.playing;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 200), (_) {
      _position += const Duration(milliseconds: 200);
      if (_position >= duration) {
        _position = duration;
        _status = AudioPlaybackStatus.completed;
        _timer?.cancel();
      }
      notifyListeners();
    });
    notifyListeners();
  }

  @override
  Future<void> pause() async {
    _timer?.cancel();
    _status = AudioPlaybackStatus.paused;
    notifyListeners();
  }

  @override
  Future<void> replay() async {
    _position = Duration.zero;
    await play();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
