import 'dart:io';

import 'package:barosalaada/core/content/content_channel.dart';
import 'package:barosalaada/core/content/content_models.dart';
import 'package:barosalaada/core/content/preview/salah_draft_art.g.dart';
import 'package:barosalaada/core/content/preview/wudu_draft_art.g.dart';
import 'package:barosalaada/features/salah/data/salah_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

void main() {
  group('Code-drawn SVG drafts (preview only)', () {
    test('every Salah draft belongs to a male, unapproved Salah asset', () {
      final Map<String, IllustrationAsset> byId = <String, IllustrationAsset>{
        for (final IllustrationAsset a in previewSalahContent.assets)
          a.assetId: a,
      };
      expect(kSalahDraftSvg, hasLength(31));
      for (final String id in kSalahDraftSvg.keys) {
        final IllustrationAsset? a = byId[id];
        expect(a, isNotNull, reason: '$id has no manifest asset');
        expect(a!.approved, isFalse, reason: '$id must stay a draft');
        expect(a.gender, isNot('female'), reason: '$id is a male figure');
      }
    });

    test('every prayer step and sahw step has a male draft', () {
      final SalahContent c = previewSalahContent;
      bool drawn(String contentId) => c
          .illustrationsFor(contentId)
          .any((IllustrationAsset a) => kSalahDraftSvg.containsKey(a.assetId));
      final Set<String> missing = <String>{
        for (final SalahPrayer p in c.prayers)
          for (final SalahEntry e in c.sequenceOf(p.key))
            if (!drawn(e.actionId)) e.actionId,
        for (final WuduStep s in c.sahwSteps)
          if (!drawn(s.id)) s.id,
      };
      expect(missing, isEmpty);
    });

    test('drafts never stand in for the female view', () {
      for (final String actionId in <String>[
        'salah.action.ruku',
        'salah.action.sujud_first',
      ]) {
        final List<IllustrationAsset> female = previewSalahContent
            .illustrationsFor(actionId, gender: SalahGender.female);
        expect(
          female.where(
            (IllustrationAsset a) => kSalahDraftSvg[a.assetId] != null,
          ),
          isEmpty,
        );
      }
    });

    test('drafts use only the safe SVG subset', () {
      final RegExp banned = RegExp(
        r'<text|<image|<marker|stroke-dasharray|<script',
      );
      for (final MapEntry<String, String> e in <MapEntry<String, String>>[
        ...kWuduDraftSvg.entries,
        ...kSalahDraftSvg.entries,
      ]) {
        expect(e.value, startsWith('<svg'), reason: e.key);
        expect(banned.hasMatch(e.value), isFalse, reason: e.key);
      }
    });

    test('drafts are read only behind the preview flag', () {
      final String widget = File('lib/features/wudu/wudu_widgets.dart')
          .readAsStringSync();
      expect(widget, contains('if (!kContentPreview) return null;'));
      expect(kContentPreview, isFalse);
      final String pubspec = File('pubspec.yaml').readAsStringSync();
      expect(pubspec, isNot(contains('art_drafts')));
    });
  });
}
