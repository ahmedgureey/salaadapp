import 'dart:async';
import 'dart:convert';

import 'package:barosalaada/app/router/routes.dart';
import 'package:barosalaada/core/audio/audio_playback.dart';
import 'package:barosalaada/core/content/content_channel.dart';
import 'package:barosalaada/core/content/preview/wudu_preview.g.dart';
import 'package:barosalaada/features/learning/audio_controls.dart';
import 'package:barosalaada/features/wudu/data/wudu_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

/// Silent engine that records calls (no real audio in tests).
class FakeEngine implements AudioEngine {
  FakeEngine({this.missing = false});

  final bool missing;
  final List<String> calls = <String>[];
  final StreamController<Duration> _pos =
      StreamController<Duration>.broadcast();
  final StreamController<void> _done = StreamController<void>.broadcast();

  void emitComplete() => _done.add(null);

  @override
  Future<Duration> load(String assetPath) async {
    calls.add('load:$assetPath');
    if (missing) throw StateError('no file');
    return const Duration(seconds: 4);
  }

  @override
  Future<void> play() async => calls.add('play');
  @override
  Future<void> pause() async => calls.add('pause');
  @override
  Future<void> seekToStart() async => calls.add('seek');
  @override
  Future<void> stop() async => calls.add('stop');
  @override
  Future<void> dispose() async => calls.add('dispose');
  @override
  Stream<Duration> get positions => _pos.stream;
  @override
  Stream<void> get completions => _done.stream;
}

Future<void> _settleMicrotasks() => Future<void>.delayed(Duration.zero);

void main() {
  group('EngineAudioController', () {
    test('play, pause, replay and completion', () async {
      final FakeEngine e = FakeEngine();
      final EngineAudioController c = EngineAudioController(
        assetPath: 'a.m4a',
        engine: e,
        coordinator: AudioCoordinator(),
      );
      expect(c.status, AudioPlaybackStatus.loading);
      await _settleMicrotasks();
      expect(c.status, AudioPlaybackStatus.ready);
      expect(c.duration, const Duration(seconds: 4));

      await c.play();
      expect(c.status, AudioPlaybackStatus.playing);
      await c.pause();
      expect(c.status, AudioPlaybackStatus.paused);
      await c.replay();
      expect(c.status, AudioPlaybackStatus.playing);
      expect(e.calls, containsAllInOrder(<String>['seek', 'play']));

      e.emitComplete();
      await _settleMicrotasks();
      expect(c.status, AudioPlaybackStatus.completed);
      expect(c.position, c.duration);
      c.dispose();
    });

    test('missing recording hides the controls (unavailable)', () async {
      final EngineAudioController c = EngineAudioController(
        assetPath: 'missing.m4a',
        engine: FakeEngine(missing: true),
        coordinator: AudioCoordinator(),
      );
      await _settleMicrotasks();
      expect(c.status, AudioPlaybackStatus.unavailable);
      await c.play();
      expect(c.status, AudioPlaybackStatus.unavailable);
      c.dispose();
    });

    test('only one recording plays at a time', () async {
      final AudioCoordinator coord = AudioCoordinator();
      final FakeEngine e1 = FakeEngine();
      final FakeEngine e2 = FakeEngine();
      final EngineAudioController a = EngineAudioController(
        assetPath: 'a',
        engine: e1,
        coordinator: coord,
      );
      final EngineAudioController b = EngineAudioController(
        assetPath: 'b',
        engine: e2,
        coordinator: coord,
      );
      await _settleMicrotasks();
      await a.play();
      await b.play();
      expect(a.status, AudioPlaybackStatus.paused);
      expect(b.status, AudioPlaybackStatus.playing);
      expect(coord.active, same(b));
      await coord.stopAll();
      expect(b.status, AudioPlaybackStatus.ready);
      a.dispose();
      b.dispose();
    });

    test('dispose stops playback (leaving the screen)', () async {
      final FakeEngine e = FakeEngine();
      final EngineAudioController c = EngineAudioController(
        assetPath: 'a',
        engine: e,
        coordinator: AudioCoordinator(),
      );
      await _settleMicrotasks();
      await c.play();
      c.dispose();
      await _settleMicrotasks();
      expect(e.calls, containsAllInOrder(<String>['play', 'stop', 'dispose']));
    });
  });

  group('Audio on Wudu screens', () {
    testWidgets('no controls while no recording is approved', (
      WidgetTester tester,
    ) async {
      final TestApp app = await pumpApp(
        tester,
        initial: Routes.wuduDua,
        overrides: [
          audioEngineFactoryProvider.overrideWithValue(FakeEngine.new),
        ],
      );
      await app.settle();
      expect(find.byType(AudioPlayerControls), findsNothing);
      expect(find.byTooltip('Dhageyso'), findsNothing);
    });

    testWidgets('approved recording shows controls; leaving stops it', (
      WidgetTester tester,
    ) async {
      final Map<String, Object?> m =
          jsonDecode(kWuduPreviewJson) as Map<String, Object?>;
      m['audio'] = <Object?>[
        for (final Object? a in m['audio']! as List<Object?>)
          <String, Object?>{
            ...a! as Map<String, Object?>,
            'recordingStatus': 'approved',
          },
      ];
      final List<FakeEngine> engines = <FakeEngine>[];
      final TestApp app = await pumpApp(
        tester,
        initial: Routes.wuduDua,
        wuduContent: WuduContent.parse(jsonEncode(m), ContentChannel.preview),
        overrides: [
          audioEngineFactoryProvider.overrideWithValue(() {
            final FakeEngine e = FakeEngine();
            engines.add(e);
            return e;
          }),
        ],
      );
      await app.settle();
      expect(find.byType(AudioPlayerControls), findsNWidgets(2));
      expect(engines, hasLength(2));

      final Finder play = find.byIcon(Icons.play_arrow_rounded).first;
      await tester.ensureVisible(play);
      await app.settle();
      await tester.tap(play, warnIfMissed: true);
      await app.settle();
      expect(
        engines.map((FakeEngine e) => e.calls.toString()).join(),
        contains('play'),
      );

      await app.go(Routes.wudu);
      expect(engines.first.calls, contains('stop'));
      expect(engines.first.calls, contains('dispose'));
    });
  });
}
