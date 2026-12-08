import 'dart:convert';
import 'dart:io';

import 'package:barosalaada/core/content/content_channel.dart';
import 'package:barosalaada/core/content/content_models.dart';
import 'package:barosalaada/core/content/preview/salah_preview.g.dart';
import 'package:barosalaada/features/salah/data/salah_repository.dart';
import 'package:flutter_test/flutter_test.dart';

/// Phase 7 data rules. The expected structure is restated here from
/// RELIGIOUS_VERIFICATION_REPORT.md, independently of the generator.
final SalahContent preview = SalahContent.parse(
  kSalahPreviewJson,
  ContentChannel.preview,
);

const String _a = 'salah.action.';

List<String> _actions(List<SalahEntry> rakah) =>
    rakah.map((SalahEntry e) => e.actionId.substring(_a.length)).toList();

/// Returns a copy of [json] in which every `verification.status` is
/// approved, except for the records whose id is in [keepPending].
String _approveAll(String json, {Set<String> keepPending = const {}}) {
  Object? walk(Object? v) {
    if (v is List) return v.map(walk).toList();
    if (v is Map) {
      final Map<String, Object?> m = <String, Object?>{
        for (final MapEntry<Object?, Object?> e in v.entries)
          e.key! as String: walk(e.value),
      };
      if (m['verification'] is Map && !keepPending.contains(m['id'])) {
        m['verification'] = <String, Object?>{
          ...(m['verification']! as Map<String, Object?>),
          'status': 'approved',
        };
      }
      return m;
    }
    return v;
  }

  return jsonEncode(walk(jsonDecode(json)));
}

void main() {
  group('Repository and relationships', () {
    test('every relationship resolves', () {
      expect(preview.validate(), isEmpty);
    });

    test('only Phase 8 mistake ids are deferred', () {
      expect(preview.deferredIds, isNotEmpty);
      expect(
        preview.deferredIds.every((String i) => i.startsWith('salah.mistake.')),
        isTrue,
      );
    });

    test('entries take their text from the action unless overridden', () {
      for (final SalahPrayer p in preview.prayers) {
        for (final SalahEntry e in preview.sequenceOf(p.key)) {
          expect(e.title.values, isNotEmpty);
          expect(e.citationIds, isNotEmpty, reason: e.id);
        }
      }
      final SalahEntry ruku = preview
          .sequenceOf('isha')
          .firstWhere((SalahEntry e) => e.actionId == '${_a}ruku');
      expect(ruku.title.of('en'), preview.action('${_a}ruku')!.title.of('en'));
    });

    test('the app bundle keeps actions separate from sequences', () {
      final Map<String, Object?> root =
          jsonDecode(kSalahPreviewJson) as Map<String, Object?>;
      final List<Object?> records = root['records']! as List<Object?>;
      final Map<String, Object?> fajr =
          records.firstWhere(
                (Object? r) => (r! as Map)['id'] == 'salah.sequence.fajr',
              )!
              as Map<String, Object?>;
      final Map<String, Object?> first =
          ((fajr['rakahs']! as List).first as Map)['entries'].first
              as Map<String, Object?>;
      expect(first.containsKey('actionId'), isTrue);
      expect(first.containsKey('description'), isFalse);
      expect(first.containsKey('recitationIds'), isFalse);
    });
  });

  group('The five prayers (17 rak\'ahs)', () {
    test('order and rak\'ah counts', () {
      expect(preview.prayers.map((SalahPrayer p) => p.key), <String>[
        'fajr',
        'dhuhr',
        'asr',
        'maghrib',
        'isha',
      ]);
      final Map<String, int> counts = <String, int>{
        for (final SalahPrayer p in preview.prayers) p.key: p.rakahCount,
      };
      expect(counts, <String, int>{
        'fajr': 2,
        'dhuhr': 4,
        'asr': 4,
        'maghrib': 3,
        'isha': 4,
      });
      int total = 0;
      for (final SalahPrayer p in preview.prayers) {
        expect(preview.rakahsOf(p.key).length, p.rakahCount);
        total += preview.rakahsOf(p.key).length;
      }
      expect(total, 17);
    });

    test('every rak\'ah has the pillars in order', () {
      for (final SalahPrayer p in preview.prayers) {
        for (final List<SalahEntry> rk in preview.rakahsOf(p.key)) {
          final List<String> a = _actions(rk);
          expect(a.first, 'qiyam', reason: '${p.key} ${rk.first.rakah}');
          expect(a.where((String x) => x == 'fatiha').length, 1);
          final List<int> order = <String>[
            'fatiha',
            'ruku',
            'itidal',
            'sujud_first',
            'jalsa_between',
            'sujud_second',
          ].map(a.indexOf).toList();
          expect(order.every((int i) => i >= 0), isTrue);
          for (int i = 1; i < order.length; i++) {
            expect(order[i], greaterThan(order[i - 1]));
          }
        }
      }
    });

    test('opening only in rak\'ah 1; intention has no spoken formula', () {
      for (final SalahPrayer p in preview.prayers) {
        final List<List<SalahEntry>> rk = preview.rakahsOf(p.key);
        expect(_actions(rk.first).sublist(0, 4), <String>[
          'qiyam',
          'niyyah',
          'takbiratul_ihram',
          'istiftah',
        ]);
        for (final List<SalahEntry> later in rk.skip(1)) {
          expect(_actions(later), isNot(contains('niyyah')));
          expect(_actions(later), isNot(contains('takbiratul_ihram')));
        }
      }
      final SalahAction niyyah = preview.action('${_a}niyyah')!;
      expect(niyyah.recitationIds, isEmpty);
      expect(niyyah.ruling, RulingKind.rukn);
    });

    test('surah only in the first two rak\'ahs', () {
      for (final SalahPrayer p in preview.prayers) {
        for (final List<SalahEntry> rk in preview.rakahsOf(p.key)) {
          expect(
            _actions(rk).contains('surah'),
            rk.first.rakah <= 2,
            reason: '${p.key} r${rk.first.rakah}',
          );
        }
      }
    });

    test('qunut: Fajr, second rak\'ah, right after i\'tidal, nowhere else', () {
      int found = 0;
      for (final SalahPrayer p in preview.prayers) {
        for (final List<SalahEntry> rk in preview.rakahsOf(p.key)) {
          final List<String> a = _actions(rk);
          if (!a.contains('qunut')) continue;
          found++;
          expect(p.key, 'fajr');
          expect(rk.first.rakah, 2);
          expect(a.indexOf('qunut'), a.indexOf('itidal') + 1);
          expect(a.indexOf('sujud_first'), a.indexOf('qunut') + 1);
        }
      }
      expect(found, 1);
      expect(preview.action('${_a}qunut')!.ruling, RulingKind.sunnahAbad);
    });

    test('first tashahhud after rak\'ah 2 of 3- and 4-rak\'ah prayers', () {
      for (final SalahPrayer p in preview.prayers) {
        final List<List<SalahEntry>> rk = preview.rakahsOf(p.key);
        for (final List<SalahEntry> r in rk) {
          final bool expected = r.first.rakah == 2 && p.rakahCount > 2;
          expect(
            _actions(r).contains('first_tashahhud'),
            expected,
            reason: '${p.key} r${r.first.rakah}',
          );
          if (expected) expect(_actions(r).last, 'first_tashahhud');
        }
      }
      expect(
        preview.action('${_a}first_tashahhud')!.ruling,
        RulingKind.sunnahAbad,
      );
    });

    test('final sitting, tashahhud, salawat and taslim close the prayer', () {
      for (final SalahPrayer p in preview.prayers) {
        final List<List<SalahEntry>> rk = preview.rakahsOf(p.key);
        for (final List<SalahEntry> r in rk) {
          final List<String> a = _actions(r);
          final bool last = r.first.rakah == p.rakahCount;
          expect(a.contains('final_tashahhud'), last);
          if (!last) continue;
          expect(a.sublist(a.indexOf('sujud_second') + 1), <String>[
            'final_sitting',
            'final_tashahhud',
            'salawat_final',
            'final_dua',
            'taslim_first',
            'taslim_second',
          ]);
        }
      }
      expect(preview.action('${_a}taslim_first')!.ruling, RulingKind.rukn);
      expect(
        preview.action('${_a}taslim_second')!.ruling,
        RulingKind.sunnahHayah,
      );
    });

    test('aloud / silent recitation follows each prayer\'s record', () {
      const Map<String, List<int>> aloud = <String, List<int>>{
        'fajr': <int>[1, 2],
        'dhuhr': <int>[],
        'asr': <int>[],
        'maghrib': <int>[1, 2],
        'isha': <int>[1, 2],
      };
      for (final SalahPrayer p in preview.prayers) {
        expect(p.aloudRakahs, aloud[p.key]);
        for (final List<SalahEntry> rk in preview.rakahsOf(p.key)) {
          final SalahEntry fatiha = rk.firstWhere(
            (SalahEntry e) => e.actionId == '${_a}fatiha',
          );
          expect(
            fatiha.recitationMode,
            aloud[p.key]!.contains(fatiha.rakah)
                ? RecitationMode.aloud
                : RecitationMode.silent,
            reason: fatiha.id,
          );
        }
      }
    });

    test('tuma\'ninah is marked exactly at its four places', () {
      final Set<String> marked = <String>{
        for (final SalahPrayer p in preview.prayers)
          for (final SalahEntry e in preview.sequenceOf(p.key))
            if (e.requiresTumaninah) e.actionId.substring(_a.length),
      };
      expect(marked, <String>{
        'ruku',
        'itidal',
        'sujud_first',
        'jalsa_between',
        'sujud_second',
      });
      expect(preview.item(SalahIds.itemTumaninah), isNotNull);
    });

    test('classifications use the Shafi\'i categories', () {
      for (final SalahPrayer p in preview.prayers) {
        for (final SalahEntry e in preview.sequenceOf(p.key)) {
          expect(
            <RulingKind>[
              RulingKind.rukn,
              RulingKind.sunnahAbad,
              RulingKind.sunnahHayah,
            ],
            contains(e.ruling),
            reason: e.id,
          );
          expect(e.ruling.badge, isNotNull);
        }
      }
    });
  });

  group('Recitations', () {
    final Map<String, String> source = <String, String>{
      for (final Object? r
          in (jsonDecode(
                File('assets/content/recitations/recitations.json')
                    .readAsStringSync(),
              ) as Map<String, Object?>)['records']!
              as List<Object?>)
        (r! as Map)['id']! as String:
            ((r as Map)['arabic']! as Map)['text']! as String,
    };

    test('Arabic texts are exactly the reviewed source, with diacritics', () {
      final RegExp harakat = RegExp('[ً-ْ]');
      expect(preview.prayerRecitations, isNotEmpty);
      for (final Recitation r in preview.prayerRecitations) {
        expect(r.arabic, source[r.id], reason: r.id);
        expect(harakat.hasMatch(r.arabic), isTrue, reason: r.id);
      }
    });
  });

  group('Illustrations and audio', () {
    test('artwork is linked to actions and reused across prayers', () {
      final List<IllustrationAsset> sujud = preview.illustrationsFor(
        '${_a}sujud_second',
      );
      expect(
        sujud.map((IllustrationAsset a) => a.assetId),
        contains('img.salah.sujud'),
      );
      expect(
        preview
            .illustrationsFor('${_a}sujud_first')
            .map((IllustrationAsset a) => a.assetId),
        contains('img.salah.sujud'),
      );
      // Not approved yet: nothing may be displayed.
      expect(preview.assets.any((IllustrationAsset a) => a.displayable), false);
    });

    test('female figure: no artwork, never a male substitute', () {
      for (final SalahAction a in <String>[
        'qiyam',
        'ruku',
        'sujud_first',
      ].map((String k) => preview.action('$_a$k')!)) {
        expect(preview.illustrationsFor(a.id), isNotEmpty);
        expect(
          preview.illustrationsFor(a.id, gender: SalahGender.female),
          isEmpty,
        );
      }
    });

    test('no recording is playable (none recorded or approved)', () {
      for (final Recitation r in preview.prayerRecitations) {
        expect(preview.playableAudioFor(r.id), isNull, reason: r.id);
      }
    });
  });

  group('Production gating', () {
    test('the release bundle contains no unapproved record', () {
      final Map<String, Object?> release = jsonDecode(
        File('assets/app_content/salah.json').readAsStringSync(),
      ) as Map<String, Object?>;
      expect(release['channel'], 'release');
      for (final String k in <String>[
        'records',
        'recitations',
        'citations',
        'sources',
        'assets',
        'audio',
      ]) {
        expect(release[k], isEmpty, reason: k);
      }
    });

    test('parsing drafts in the release channel shows nothing', () {
      final SalahContent r = SalahContent.parse(
        kSalahPreviewJson,
        ContentChannel.release,
      );
      expect(r.isEmpty, isTrue);
      expect(r.prayers, isEmpty);
      expect(r.sahwSteps, isEmpty);
    });

    test('an approved sequence with one unapproved entry is withheld', () {
      final SalahContent all = SalahContent.parse(
        _approveAll(kSalahPreviewJson),
        ContentChannel.release,
      );
      expect(all.prayers.length, 5);
      expect(all.validate(), isEmpty);

      final SalahContent gap = SalahContent.parse(
        _approveAll(
          kSalahPreviewJson,
          keepPending: <String>{'salah.maghrib.r2.e05'},
        ),
        ContentChannel.release,
      );
      expect(gap.sequenceOf('maghrib'), isEmpty);
      expect(
        gap.prayers.map((SalahPrayer p) => p.key),
        isNot(contains('maghrib')),
      );
      expect(gap.sequenceOf('fajr'), isNotEmpty);
    });

    test('an unapproved action withholds every sequence that uses it', () {
      final SalahContent c = SalahContent.parse(
        _approveAll(kSalahPreviewJson, keepPending: <String>{'${_a}qunut'}),
        ContentChannel.release,
      );
      expect(c.sequenceOf('fajr'), isEmpty);
      expect(c.sequenceOf('dhuhr'), isNotEmpty);
    });
  });
}
