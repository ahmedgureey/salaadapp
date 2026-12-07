import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/content/content_bundle.dart';
import '../../tool/content/validator.dart';

ContentBundle _real() => ContentBundle.load(Directory.current);

/// Deep copy of the real bundle so a test can break one thing.
ContentBundle _copy({String? pubspec, Map<String, Object?>? manifest}) {
  final ContentBundle b = _real();
  return ContentBundle(
    files: b.files
        .map(
          (ContentFile f) =>
              ContentFile(f.path, asMap(jsonDecode(jsonEncode(f.data)))),
        )
        .toList(),
    parseErrors: Map<String, String>.of(b.parseErrors),
    audioManifest: manifest ?? asMap(jsonDecode(jsonEncode(b.audioManifest))),
    pubspec: pubspec ?? b.pubspec,
  );
}

Map<String, Object?> _record(ContentBundle b, String id) {
  for (final ContentFile f in b.files) {
    for (final Map<String, Object?> r in f.records) {
      if (r['id'] == id) return r;
      for (final Object? rk in asList(r['rakahs'])) {
        for (final Object? e in asList(asMap(rk)['entries'])) {
          if (asMap(e)['id'] == id) return asMap(e);
        }
      }
    }
  }
  throw StateError('no record $id');
}

Set<String> _codes(ContentBundle b) =>
    (ContentValidator(b)..run()).errors.map((ContentIssue i) => i.code).toSet();

void main() {
  test('real content has no validation errors', () {
    final ContentValidator v = ContentValidator(_real())..run();
    expect(v.errors.map((ContentIssue i) => '$i'), isEmpty);
    expect(v.index.length, greaterThan(300));
  });

  test('content is not bundled in the app (nothing is approved)', () {
    final ContentBundle b = _real();
    expect(b.pubspec.contains('assets/content'), isFalse);
    expect(
      b.records.every(
        (Map<String, Object?> r) =>
            asMap(r['verification'])['status'] != 'approved',
      ),
      isTrue,
    );
  });

  test('every prayer has the expected rak\'ah count', () {
    final ContentBundle b = _real();
    const Map<String, int> counts = <String, int>{
      'fajr': 2,
      'dhuhr': 4,
      'asr': 4,
      'maghrib': 3,
      'isha': 4,
    };
    counts.forEach((String k, int n) {
      expect(asList(_record(b, 'salah.sequence.$k')['rakahs']).length, n);
    });
  });

  test('detects a duplicate id', () {
    final ContentBundle b = _copy();
    final Map<String, Object?> r = _record(b, 'wudu.step.wash_face');
    asList(b.files.first.data['records']).add(<String, Object?>{...r});
    expect(_codes(b), contains('duplicate_id'));
  });

  test('detects a missing translation', () {
    final ContentBundle b = _copy();
    asMap(_record(b, 'wudu.step.wash_face')['title']).remove('so');
    expect(_codes(b), contains('missing_translation'));
  });

  test('detects a missing source', () {
    final ContentBundle b = _copy();
    _record(b, 'wudu.step.wash_face')['citationIds'] = <String>[];
    expect(_codes(b), contains('missing_source'));
  });

  test('detects a broken reference', () {
    final ContentBundle b = _copy();
    _record(b, 'wudu.step.wash_face')['citationIds'] = <String>[
      'cit.bukhari.does_not_exist',
    ];
    expect(_codes(b), contains('broken_reference'));
  });

  test('detects an invalid classification', () {
    final ContentBundle b = _copy();
    _record(b, 'wudu.step.wash_face')['classification'] = 'wajib';
    expect(_codes(b), contains('invalid_classification'));
  });

  test('detects a missing recitation in the audio manifest', () {
    final ContentBundle b = _copy(
      manifest: <String, Object?>{'audio': <Object?>[]},
    );
    expect(_codes(b), contains('missing_recitation'));
  });

  test('detects a wrong rak\'ah sequence', () {
    final ContentBundle b = _copy();
    final Map<String, Object?> seq = _record(b, 'salah.sequence.dhuhr');
    final List<Object?> rakahs = asList(seq['rakahs']);
    // Move the first tashahhud from rak'ah 2 to rak'ah 3.
    final List<Object?> r2 = asList(asMap(rakahs[1])['entries']);
    final Object? tash = r2.firstWhere(
      (Object? e) => asMap(e)['actionId'] == 'salah.action.first_tashahhud',
    );
    r2.remove(tash);
    asList(asMap(rakahs[2])['entries']).add(tash);
    expect(_codes(b), contains('rakah_sequence'));
  });

  test('detects a wrong recitation mode', () {
    final ContentBundle b = _copy();
    final Map<String, Object?> e =
        asList(
              asMap(
                asList(_record(b, 'salah.sequence.dhuhr')['rakahs']).first,
              )['entries'],
            )
            .map(asMap)
            .firstWhere(
              (Map<String, Object?> e) =>
                  e['actionId'] == 'salah.action.fatiha',
            );
    e['recitationMode'] = 'aloud';
    expect(_codes(b), contains('rakah_sequence'));
  });

  test('blocks unapproved content in a production bundle', () {
    final ContentBundle b = _copy(
      pubspec: 'flutter:\n  assets:\n    - assets/content/\n',
    );
    expect(_codes(b), contains('unapproved_in_production'));
  });

  test('refuses AI as approver', () {
    final ContentBundle b = _copy();
    final Map<String, Object?> v = asMap(
      _record(b, 'wudu.step.wash_face')['verification'],
    );
    v['status'] = 'approved';
    v['approvedBy'] = <String>['Claude AI'];
    v['approvalDate'] = '2026-12-07';
    v['reviewer'] = 'Claude AI';
    expect(_codes(b), contains('ai_approval'));
  });

  test('reports invalid JSON', () {
    final ContentBundle b = ContentBundle(
      files: <ContentFile>[],
      parseErrors: <String, String>{'x.json': 'Unexpected character'},
    );
    expect(_codes(b), contains('invalid_json'));
  });
}
