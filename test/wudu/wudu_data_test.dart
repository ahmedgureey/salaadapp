import 'dart:convert';
import 'dart:io';

import 'package:barosalaada/core/content/content_channel.dart';
import 'package:barosalaada/core/content/content_models.dart';
import 'package:barosalaada/core/content/preview/wudu_preview.g.dart';
import 'package:barosalaada/features/wudu/data/wudu_progress.dart';
import 'package:barosalaada/features/wudu/data/wudu_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../tool/build_app_content.dart' as tool;

WuduContent _preview() =>
    WuduContent.parse(kWuduPreviewJson, ContentChannel.preview);

/// The preview bundle with every record marked approved, to simulate a
/// future reviewed release.
String _allApproved({Set<String> drop = const <String>{}}) {
  final Map<String, Object?> m =
      jsonDecode(kWuduPreviewJson) as Map<String, Object?>;
  for (final String key in <String>[
    'records',
    'recitations',
    'citations',
    'sources',
  ]) {
    m[key] = <Object?>[
      for (final Object? r in m[key]! as List<Object?>)
        if (!drop.contains((r! as Map<String, Object?>)['id']))
          <String, Object?>{
            ...r as Map<String, Object?>,
            'verification': <String, Object?>{'status': 'approved'},
          },
    ];
  }
  return jsonEncode(m);
}

class _MemoryBundle extends CachingAssetBundle {
  _MemoryBundle(this.files);

  final Map<String, String> files;

  @override
  Future<ByteData> load(String key) async {
    final String? v = files[key];
    if (v == null) throw FlutterError('missing $key');
    return ByteData.sublistView(utf8.encode(v));
  }
}

void main() {
  group('Wudu JSON parsing', () {
    test('preview bundle parses with titles in so/en/ar', () {
      final WuduContent c = _preview();
      expect(c.isEmpty, isFalse);
      final List<WuduStep> steps = c.sequence(WuduMode.complete);
      expect(steps, hasLength(11));
      for (final WuduStep s in steps) {
        expect(s.title.has('so'), isTrue, reason: s.id);
        expect(s.title.has('en'), isTrue, reason: s.id);
        expect(s.title.has('ar'), isTrue, reason: s.id);
        expect(s.status, isNot(ContentStatus.approved));
      }
    });

    test('LocalizedText falls back to English, ignores blanks', () {
      final LocalizedText t = LocalizedText.parse(<String, Object?>{
        'en': 'Face',
        'so': ' ',
        'xx': 'ignored',
      })!;
      expect(t.of('so'), 'Face');
      expect(t.has('so'), isFalse);
      expect(LocalizedText.parse('not a map'), isNull);
    });

    test('corrupt fields are skipped, not fatal', () {
      final WuduContent c = WuduContent.parse(
        jsonEncode(<String, Object?>{
          'records': <Object?>[
            <String, Object?>{'id': 'x', 'type': 'step'}, // no title/number
            42,
          ],
          'assets': <Object?>[
            <String, Object?>{'assetId': 1},
          ],
        }),
        ContentChannel.preview,
      );
      expect(c.isEmpty, isTrue);
      expect(c.assets, isEmpty);
    });
  });

  group('Step ordering and modes', () {
    test('complete mode follows the guide order', () {
      final WuduContent c = _preview();
      final List<String> guideOrder = c.guide(WuduIds.completeGuide)!.stepIds;
      final List<WuduStep> steps = c.sequence(WuduMode.complete);
      expect(steps.map((WuduStep s) => s.id).toList(), guideOrder);
      final List<int> numbers = steps
          .map((WuduStep s) => s.stepNumber)
          .toList();
      expect(numbers, List<int>.of(numbers)..sort());
    });

    test('essential mode = fard steps only, same order, no duplication', () {
      final WuduContent c = _preview();
      final List<WuduStep> essential = c.sequence(WuduMode.essential);
      expect(essential.map((WuduStep s) => s.id).toList(), <String>[
        'wudu.step.intention',
        'wudu.step.wash_face',
        'wudu.step.wash_arms',
        'wudu.step.wipe_head',
        'wudu.step.wash_feet',
      ]);
      expect(
        essential.every((WuduStep s) => s.ruling == RulingKind.fard),
        isTrue,
      );
      // Same objects as in complete mode: derived, not copied.
      final List<WuduStep> complete = c.sequence(WuduMode.complete);
      for (final WuduStep s in essential) {
        expect(complete.any((WuduStep o) => identical(o, s)), isTrue);
      }
    });

    test('a missing step withholds the whole sequence (no gaps)', () {
      final WuduContent c = WuduContent.parse(
        _allApproved(drop: <String>{'wudu.step.wipe_ears'}),
        ContentChannel.release,
      );
      expect(c.sequence(WuduMode.complete), isEmpty);
      expect(c.sequence(WuduMode.essential), isEmpty);
    });
  });

  group('Approval gating (CI-06)', () {
    test('release channel drops every unapproved record', () {
      final WuduContent c = WuduContent.parse(
        kWuduPreviewJson,
        ContentChannel.release,
      );
      expect(c.isEmpty, isTrue);
      expect(c.sequence(WuduMode.complete), isEmpty);
      expect(c.citation('cit.quran.5_6'), isNull);
      expect(c.recitation('recitation.wudu_dua_shahada'), isNull);
    });

    test('release channel keeps approved records', () {
      final WuduContent c = WuduContent.parse(
        _allApproved(),
        ContentChannel.release,
      );
      expect(c.sequence(WuduMode.complete), hasLength(11));
    });

    test('bundled release file contains no unapproved content', () {
      final Map<String, Object?> m = jsonDecode(
        File(tool.kReleasePath).readAsStringSync(),
      ) as Map<String, Object?>;
      expect(m['channel'], 'release');
      expect(tool.check(m, File('pubspec.yaml').readAsStringSync()), isEmpty);
      for (final String key in <String>[
        'records',
        'recitations',
        'citations',
        'sources',
      ]) {
        for (final Object? r in m[key]! as List<Object?>) {
          expect(
            ContentStatus.parse(r),
            ContentStatus.approved,
            reason: '$key ${(r! as Map<String, Object?>)['id']}',
          );
        }
      }
    });

    test('generated files are up to date with the content JSON', () {
      final Map<String, Object?> full = tool.buildFullBundle();
      const JsonEncoder enc = JsonEncoder.withIndent('  ');
      expect(
        File(tool.kReleasePath).readAsStringSync(),
        '${enc.convert(tool.releaseOnly(full))}\n',
      );
      expect(
        File(tool.kPreviewPath).readAsStringSync(),
        tool.previewDart(full),
      );
    });

    test('check() rejects unapproved records and raw draft registration', () {
      final List<String> errors = tool.check(<String, Object?>{
        'records': <Object?>[
          <String, Object?>{
            'id': 'wudu.step.x',
            'verification': <String, Object?>{'status': 'draft'},
          },
        ],
      }, '  assets:\n    - assets/content/wudu/\n');
      expect(errors.length, 3);
    });

    test('only the repository imports the preview data', () {
      final List<String> importers = <String>[
        for (final FileSystemEntity f in Directory(
          'lib',
        ).listSync(recursive: true))
          if (f is File &&
              f.path.endsWith('.dart') &&
              f.readAsStringSync().contains('wudu_preview.g.dart'))
            f.path.replaceAll(r'\', '/'),
      ];
      expect(importers, <String>[
        'lib/features/wudu/data/wudu_repository.dart',
      ]);
      // The import is used only behind the compile-time constant.
      final String repo = File(importers.single).readAsStringSync();
      expect(repo, contains('if (kContentPreview) {'));
      expect(kContentPreview, isFalse);
    });
  });

  group('Offline repository', () {
    test('loads the bundled release asset (no network)', () async {
      final WuduContent c = await WuduRepository(
        bundle: _MemoryBundle(<String, String>{
          WuduRepository.releaseAsset: _allApproved(),
        }),
      ).load();
      expect(c.channel, ContentChannel.release);
      expect(c.sequence(WuduMode.essential), hasLength(5));
    });

    test('missing asset gives empty content instead of a crash', () async {
      final WuduContent c = await WuduRepository(
        bundle: _MemoryBundle(<String, String>{}),
      ).load();
      expect(c.isEmpty, isTrue);
    });
  });

  group('Illustration and audio mapping', () {
    test('each step maps to its own manifest illustrations', () {
      final WuduContent c = _preview();
      expect(
        c
            .illustrationsFor('wudu.step.wash_arms')
            .map((IllustrationAsset a) => a.assetId),
        <String>['img.wudu.wash_right_arm', 'img.wudu.wash_left_arm'],
      );
      expect(
        c
            .illustrationsFor('wudu.step.wash_face')
            .map((IllustrationAsset a) => a.assetId),
        <String>['img.wudu.wash_face'],
      );
      // Comparison images are not step illustrations.
      expect(
        c
            .illustrationsFor('wudu.step.wash_face')
            .any((IllustrationAsset a) => a.role != 'step'),
        isFalse,
      );
      // Nothing is approved, so nothing may be drawn.
      expect(c.assets.any((IllustrationAsset a) => a.displayable), isFalse);
    });

    test('every step illustration has alt text in so/en/ar', () {
      final WuduContent c = _preview();
      for (final WuduStep s in c.sequence(WuduMode.complete)) {
        for (final IllustrationAsset a in c.illustrationsFor(s.id)) {
          for (final String lang in <String>['so', 'en', 'ar']) {
            expect(a.alt?.has(lang), isTrue, reason: '${a.assetId} $lang');
          }
        }
      }
    });

    test('no recording is playable until approved', () {
      final WuduContent c = _preview();
      expect(c.playableAudioFor('recitation.wudu_dua_shahada'), isNull);
      expect(c.playableAudioFor('recitation.bismillah_wudu'), isNull);
    });

    test('Arabic recitation text is kept exactly as in the source', () {
      final Map<String, Object?> src = jsonDecode(
        File('assets/content/recitations/recitations.json').readAsStringSync(),
      ) as Map<String, Object?>;
      final WuduContent c = _preview();
      for (final Object? r in src['records']! as List<Object?>) {
        final Map<String, Object?> m = r! as Map<String, Object?>;
        final Recitation? parsed = c.recitation(m['id']! as String);
        if (parsed == null) continue;
        expect(parsed.arabic, (m['arabic']! as Map<String, Object?>)['text']);
      }
    });

    test('citations resolve to their source', () {
      final WuduContent c = _preview();
      final Citation q = c.citation('cit.quran.5_6')!;
      expect(q.locatorLabel, '5:6');
      expect(c.source(q.sourceId), isNotNull);
      expect(q.locatorVerified, isFalse);
    });
  });

  group('Progress model', () {
    test('encode/decode round trip and corrupt values', () {
      const WuduProgress p = WuduProgress(
        lastIndex: 3,
        completedIds: <String>{'a', 'b'},
        finished: true,
      );
      final WuduProgress back = WuduProgress.decode(p.encode());
      expect(back.lastIndex, 3);
      expect(back.completedIds, <String>{'a', 'b'});
      expect(back.finished, isTrue);
      expect(WuduProgress.decode('{bad').lastIndex, 0);
      expect(WuduProgress.decode('[1]').isStarted, isFalse);
      expect(WuduProgress.decode('{"lastIndex":-4}').lastIndex, 0);
    });
  });
}
