import 'dart:convert';
import 'dart:io';

import 'package:barosalaada/core/content/content_channel.dart';
import 'package:barosalaada/core/content/content_models.dart';
import 'package:barosalaada/core/content/preview/wudu_preview.g.dart';
import 'package:barosalaada/features/wudu/data/wudu_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

/// Phase 6 data tests: mistakes, comparison art, nullifiers and doubts.
void main() {
  final WuduContent c = previewWuduContent;

  group('Mistakes JSON', () {
    test('11 mistakes in the order of the mistakes topic', () {
      final List<String> order = c.topic(WuduIds.topicMistakes)!.itemIds;
      expect(c.mistakes.map((WuduMistake m) => m.id).toList(), order);
      expect(c.mistakes, hasLength(11));
    });

    test('every mistake has the Phase 6 fields in so/en/ar', () {
      for (final WuduMistake m in c.mistakes) {
        expect(kWuduMistakeCategories, contains(m.category), reason: m.id);
        expect(
          <String>{'invalidating', 'correctable', 'disliked_only'},
          contains(m.verdict),
          reason: m.id,
        );
        for (final LocalizedText? t in <LocalizedText?>[
          m.title,
          m.description,
          m.correctMethod,
          m.incorrectMethod,
          m.consequence,
          m.correction,
        ]) {
          expect(t, isNotNull, reason: m.id);
          for (final String lang in <String>['so', 'en', 'ar']) {
            expect(t!.has(lang), isTrue, reason: '${m.id} $lang');
          }
        }
        expect(m.remainsValid, isNot(Validity.unknown), reason: m.id);
        expect(m.isApproved, isFalse, reason: 'AI draft, never approved');
      }
    });

    test('every reference resolves to a citation and its source', () {
      for (final WuduMistake m in c.mistakes) {
        expect(m.citationIds, isNotEmpty, reason: m.id);
        for (final String id in m.citationIds) {
          final Citation? cit = c.citation(id);
          expect(cit, isNotNull, reason: '${m.id} → $id');
          expect(c.source(cit!.sourceId), isNotNull, reason: id);
        }
      }
    });

    test('step links point to real learning steps', () {
      for (final WuduMistake m in c.mistakes) {
        for (final String s in m.stepIds) {
          expect(c.step(s), isNotNull, reason: '${m.id} → $s');
        }
      }
    });
  });

  group('Classification', () {
    WuduMistake m(String id) => c.mistake(id)!;

    test('groups follow verdict and classification', () {
      expect(m('wudu.mistake.elbows_missed').groups, <MistakeGroup>{
        MistakeGroup.invalidating,
      });
      expect(m('wudu.mistake.spoken_niyyah_required').groups, <MistakeGroup>{
        MistakeGroup.correctable,
      });
      expect(m('wudu.mistake.more_than_three').groups, <MistakeGroup>{
        MistakeGroup.disliked,
      });
      expect(m('wudu.mistake.wasting_water').groups, <MistakeGroup>{
        MistakeGroup.disliked,
      });
    });

    test('makruh and sunnah matters are never invalidating', () {
      for (final WuduMistake x in c.mistakes) {
        if (x.classification == 'makruh' || x.classification == 'sunnah') {
          expect(
            x.groups,
            isNot(contains(MistakeGroup.invalidating)),
            reason: x.id,
          );
          expect(x.remainsValid, isNot(Validity.no), reason: x.id);
        }
      }
    });

    test('groups are not exclusive (correctable + makruh)', () {
      const WuduMistake both = WuduMistake(
        id: 'x',
        title: LocalizedText(<String, String>{'en': 'x'}),
        status: ContentStatus.draft,
        category: 'other',
        verdict: 'correctable',
        classification: 'makruh',
      );
      expect(both.groups, <MistakeGroup>{
        MistakeGroup.correctable,
        MistakeGroup.disliked,
      });
    });
  });

  group('Correct / incorrect illustration mapping', () {
    test('pairs map to their mistake and to each other', () {
      final Map<String, String> expected = <String, String>{
        'wudu.mistake.face_incomplete': 'face',
        'wudu.mistake.elbows_missed': 'elbow',
        'wudu.mistake.heels_dry': 'heel',
        'wudu.mistake.head_not_wiped': 'head',
        'wudu.mistake.barrier': 'barrier',
        'wudu.mistake.wasting_water': 'water',
      };
      expected.forEach((String id, String key) {
        final MistakeArt art = c.artFor(id);
        expect(art.correct?.assetId, 'img.wudu.mistake_${key}_correct');
        expect(art.incorrect?.assetId, 'img.wudu.mistake_${key}_incorrect');
        expect(art.correct!.pairWith, art.incorrect!.assetId);
        expect(art.correct!.marker, 'check');
        expect(art.correct!.alt!.has('so'), isTrue);
        expect(art.incorrect!.alt!.has('ar'), isTrue);
      });
    });

    test('makruh water use is marked caution, not a red cross', () {
      expect(
        c.artFor('wudu.mistake.wasting_water').incorrect!.marker,
        'caution',
      );
      expect(c.artFor('wudu.mistake.elbows_missed').incorrect!.marker, 'cross');
    });

    test('no unrelated art is substituted', () {
      // The arm/ankle pairs illustrate steps, not a listed mistake.
      for (final WuduMistake m in c.mistakes) {
        final MistakeArt art = c.artFor(m.id);
        for (final IllustrationAsset? a in <IllustrationAsset?>[
          art.correct,
          art.incorrect,
        ]) {
          if (a == null) continue;
          expect(a.contentIds, contains(m.id));
          expect(a.assetId, isNot(contains('mistake_arm')));
          expect(a.assetId, isNot(contains('mistake_ankle')));
        }
      }
      final MistakeArt order = c.artFor('wudu.mistake.order_changed');
      expect(order.hasPair, isFalse);
      expect(order.explainers, isEmpty);
      expect(
        c
            .artFor('wudu.mistake.spoken_niyyah_required')
            .explainers
            .single
            .assetId,
        'img.wudu.explain_intention',
      );
    });

    test('nothing is displayable until approved and bundled', () {
      for (final WuduMistake m in c.mistakes) {
        final MistakeArt art = c.artFor(m.id);
        expect(art.correct?.displayable ?? false, isFalse);
        expect(art.incorrect?.displayable ?? false, isFalse);
      }
    });
  });

  group('Cross-module links', () {
    test('steps list their mistakes', () {
      List<String> ids(String step) =>
          c.mistakesForStep(step).map((WuduMistake m) => m.id).toList();
      expect(ids('wudu.step.wash_face'), <String>[
        'wudu.mistake.face_incomplete',
      ]);
      expect(ids('wudu.step.wash_arms'), <String>[
        'wudu.mistake.elbows_missed',
      ]);
      expect(ids('wudu.step.wash_feet'), <String>['wudu.mistake.heels_dry']);
      expect(ids('wudu.step.wipe_head'), <String>[
        'wudu.mistake.head_not_wiped',
      ]);
      expect(ids('wudu.step.bismillah'), isEmpty);
    });
  });

  group('Nullifiers, misconceptions and doubts', () {
    test('four nullifiers, each a naqid with references', () {
      final List<WuduItem> n = c.itemsOf(WuduIds.topicNullifiers);
      expect(n, hasLength(4));
      for (final WuduItem i in n) {
        expect(i.ruling, RulingKind.naqid, reason: i.id);
        expect(i.citationIds, isNotEmpty, reason: i.id);
      }
    });

    test('exceptions are kept in the text (sleep is not oversimplified)', () {
      final WuduItem sleep = c.item('wudu.item.nullifier_loss_of_mind')!;
      expect(sleep.description!.of('en'), contains('exception'));
      expect(sleep.description!.of('so'), contains('mumakkin'));
    });

    test('structured conditions, exceptions and examples parse', () {
      final Map<String, Object?> m =
          jsonDecode(kWuduPreviewJson) as Map<String, Object?>;
      final List<Object?> records = m['records']! as List<Object?>;
      final Map<String, Object?> r = records
          .cast<Map<String, Object?>>()
          .firstWhere(
            (Map<String, Object?> r) =>
                r['id'] == 'wudu.item.nullifier_skin_contact',
          );
      r['conditions'] = <Object?>[
        <String, String>{'en': 'c1'},
      ];
      r['exceptions'] = <Object?>[
        <String, String>{'en': 'e1'},
        <String, String>{'en': 'e2'},
      ];
      r['examples'] = <Object?>['not a language map'];
      final WuduItem i = WuduContent.parse(
        jsonEncode(m),
        ContentChannel.preview,
      ).item('wudu.item.nullifier_skin_contact')!;
      expect(i.conditions.single.of('en'), 'c1');
      expect(i.exceptions, hasLength(2));
      expect(i.examples, isEmpty);
    });

    test('misconceptions and doubt items exist with references', () {
      expect(c.itemsOf(WuduIds.topicNonNullifiers), isNotEmpty);
      expect(c.itemsOf(WuduIds.topicDoubts), hasLength(2));
      final WuduItem camel = c.item('wudu.item.camel_meat')!;
      expect(
        camel.khilaf.map((KhilafNote k) => k.scope),
        containsAll(<String>['within_shafii', 'between_madhahib']),
      );
    });

    test('the doubts maxim keeps its exact Arabic diacritics', () {
      expect(
        c.topic(WuduIds.topicDoubts)!.principle!.values['ar'],
        'الْيَقِينُ لَا يَزُولُ بِالشَّكِّ',
      );
    });
  });

  group('Exclusion of unapproved content', () {
    test('the release channel drops every unapproved mistake', () {
      final WuduContent release = WuduContent.parse(
        kWuduPreviewJson,
        ContentChannel.release,
      );
      expect(release.mistakes, isEmpty);
      expect(release.itemsOf(WuduIds.topicNullifiers), isEmpty);
    });

    test('the release bundle file holds no unapproved mistake', () {
      final Map<String, Object?> b = jsonDecode(
        File('assets/app_content/wudu.json').readAsStringSync(),
      ) as Map<String, Object?>;
      expect(
        (b['records']! as List<Object?>).where(
          (Object? r) => (r! as Map<String, Object?>)['type'] == 'mistake',
        ),
        isEmpty,
      );
    });

    test('authored metadata matches the app categories', () {
      final Map<String, Object?> raw = jsonDecode(
        File('assets/content/mistakes/wudu_mistakes.json').readAsStringSync(),
      ) as Map<String, Object?>;
      for (final Object? r in raw['records']! as List<Object?>) {
        final Map<String, Object?> m = r! as Map<String, Object?>;
        expect(
          kWuduMistakeCategories,
          contains(m['category']),
          reason: m['id'] as String?,
        );
        expect(m['stepIds'], isA<List<Object?>>(), reason: m['id'] as String?);
      }
    });
  });
}
