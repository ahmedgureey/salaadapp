// Builds ASSET_MANIFEST.json and the generated Phase 4 documents
// (ILLUSTRATION_INVENTORY.md, MISSING_ASSETS.md, ILLUSTRATION_PROMPTS.md)
// from the inventory.
import 'dart:io';

import '../content/content_bundle.dart';
import 'asset_validator.dart';
import 'inventory.dart';

const Map<String, String?> _moduleIds = <String, String?>{
  'wudu': 'wudu.module',
  'salah': 'salah.module',
  'times': 'times.module',
  'character': null,
  'icon': null,
};

String markerOf(AssetSpec a) {
  if (a.role == 'comparison_correct') return 'check';
  if (a.role == 'comparison_incorrect' || a.role == 'explainer') {
    return a.verdict == 'invalidating' ? 'cross' : 'caution';
  }
  return 'none';
}

bool _religiousNa(AssetSpec a) => const <String>{
  'ui_icon',
  'arrow_system',
  'character_reference',
}.contains(a.category);

/// Manifest built from the inventory and the files on disk. Review fields
/// already present in [previous] are kept, so reviewers' entries survive a
/// rebuild.
Map<String, Object?> buildAssetManifest(
  Directory root,
  List<AssetSpec> assets, {
  Map<String, Object?>? previous,
  Set<String> aiChecked = const <String>{},
}) {
  final Map<String, Map<String, Object?>> prev = <String, Map<String, Object?>>{
    for (final Object? e in asList(previous?['assets']))
      '${asMap(e)['assetId']}': asMap(e),
  };
  final List<String> registered = pubspecAssets(
    File('${root.path}/pubspec.yaml').readAsStringSync(),
  );
  final List<Map<String, Object?>> out = <Map<String, Object?>>[];
  for (final AssetSpec a in assets) {
    final File f = File('${root.path}/${a.path}');
    final bool exists = f.existsSync();
    final Map<String, Object?> p = prev[a.id] ?? <String, Object?>{};
    out.add(<String, Object?>{
      'assetId': a.id,
      'fileName': a.path.split('/').last,
      'filePath': a.path,
      'format': a.isSvg ? 'svg' : 'webp',
      'moduleId': _moduleIds[a.module],
      'contentIds': a.contentIds,
      'illustrationSpecId': a.specId,
      'category': a.category,
      'role': a.role,
      'pairWith': a.pairWith,
      'verdict': a.verdict,
      'marker': markerOf(a),
      'width': a.width,
      'height': a.height,
      'aspectRatio':
          '${a.width ~/ _gcd(a.width, a.height)}:${a.height ~/ _gcd(a.width, a.height)}',
      'fileSizeBytes': exists ? f.lengthSync() : null,
      'alt': <String, String>{'so': a.so, 'en': a.en, 'ar': a.ar},
      'altReview':
          p['altReview'] ??
          <String, String>{'so': 'pending', 'en': 'pending', 'ar': 'pending'},
      'generationStatus': exists ? 'generated' : 'missing',
      'generator': exists && a.isSvg
          ? 'hand-coded SVG (tool/assets/svg_kit.dart), no AI image model'
          : null,
      'aiVisualSelfCheck': aiChecked.contains(a.id) && exists ? 'passed' : null,
      'visualReviewStatus': p['visualReviewStatus'] ?? 'pending',
      'religiousReviewStatus':
          p['religiousReviewStatus'] ??
          (_religiousNa(a) ? 'not_applicable' : 'pending'),
      'approvalStatus': p['approvalStatus'] ?? 'not_approved',
      'review':
          p['review'] ??
          <String, Object?>{
            'visualReviewer': null,
            'religiousReviewer': null,
            'approvedBy': null,
            'approvalDate': null,
            'notes': null,
          },
      'mirrorInRtl': false,
      'shipsInApp': a.ships,
      'bundled': isRegistered(a.path, registered),
      'note': a.note,
    });
  }
  return <String, Object?>{
    'schemaVersion': 1,
    'generatedBy': 'dart run tool/build_assets.dart',
    'notice':
        'Nothing here is approved. aiVisualSelfCheck is an automated/AI '
        'inspection, NOT a human visual or scholarly review.',
    'assets': out,
  };
}

int _gcd(int a, int b) => b == 0 ? a : _gcd(b, a % b);

String _batch(AssetSpec a) => switch (a.category) {
  'character_reference' => '0 — Tixraac jilaha (marka hore)',
  'wudu_step' => '1 — Tallaabooyinka weysada',
  'wudu_mistake' => '2 — Khaladaadka weysada',
  'salah_step' => '3 — Tallaabooyinka salaadda',
  'salah_detail' => '4 — Faahfaahinta salaadda',
  'salah_mistake' => '5 — Khaladaadka salaadda',
  _ => '—',
};

const Map<String, String> _categoryTitle = <String, String>{
  'character_reference': 'Tixraaca jilaha',
  'wudu_step': 'Tallaabooyinka weysada',
  'wudu_mistake': 'Isbarbardhigga khaladaadka weysada',
  'wudu_explainer': 'Sawir-sharaxeedka weysada',
  'salah_step': 'Tallaabooyinka salaadda',
  'salah_detail': 'Faahfaahinta salaadda (dhow)',
  'salah_mistake': 'Isbarbardhigga khaladaadka salaadda',
  'salah_explainer': 'Sawir-sharaxeedka salaadda',
  'prayer_time': 'Waqtiyada salaadda',
  'arrow_system': 'Nidaamka fallaadhaha (tixraac)',
  'ui_icon': 'Fallaadhaha iyo calaamadaha',
};

String _kb(Object? bytes) =>
    bytes == null ? '—' : '${((bytes as int) / 1024).toStringAsFixed(1)} KB';

String buildInventoryDoc(
  List<AssetSpec> assets,
  Map<String, Object?> manifest,
) {
  final Map<String, Map<String, Object?>> m = <String, Map<String, Object?>>{
    for (final Object? e in asList(manifest['assets']))
      '${asMap(e)['assetId']}': asMap(e),
  };
  final int generated = m.values
      .where((Map<String, Object?> e) => e['generationStatus'] == 'generated')
      .length;
  final StringBuffer b = StringBuffer()
    ..writeln('# Barosalaada — Liiska Sawirrada (Illustration Inventory)')
    ..writeln()
    ..writeln(
      '> **Faylkan si toos ah ayaa loo soo saaray** (`dart run tool/build_assets.dart`) laga soo bilaabo `tool/assets/inventory.dart`. Ha gacanta ku beddelin.',
    )
    ..writeln(
      '> **Xaalad:** hal sawir lama ansixin. "Diyaar" macnaheedu waa in faylku jiro oo keliya.',
    )
    ..writeln()
    ..writeln('| Wadar | Diyaar (SVG) | Maqan (WebP) | La xannibay |')
    ..writeln('|---|---|---|---|')
    ..writeln(
      '| ${assets.length} | $generated | ${assets.length - generated} | ${kBlocked.length} |',
    )
    ..writeln();
  for (final String cat in _categoryTitle.keys) {
    final List<AssetSpec> list = assets
        .where((AssetSpec a) => a.category == cat)
        .toList();
    if (list.isEmpty) continue;
    b
      ..writeln('## ${_categoryTitle[cat]} (${list.length})')
      ..writeln()
      ..writeln(
        '| ID | Fayl | Nuxurka la xiriira | Calaamad | Xaalad | Cabbir | Fiiro |',
      )
      ..writeln('|---|---|---|---|---|---|---|');
    for (final AssetSpec a in list) {
      final Map<String, Object?> e = m[a.id]!;
      b.writeln(
        '| `${a.id}` | `${a.path.split('/').last}` | ${a.contentIds.map((String c) => '`$c`').join('<br>')} '
        '| ${e['marker']} | ${e['generationStatus'] == 'generated' ? '✅ diyaar' : '⏳ maqan'} '
        '| ${_kb(e['fileSizeBytes'])} | ${a.note ?? ''} |',
      );
    }
    b.writeln();
  }
  b
    ..writeln('## Isbarbardhigyada la xannibay (${kBlocked.length})')
    ..writeln()
    ..writeln('| Codsiga | Sababta |')
    ..writeln('|---|---|');
  for (final Map<String, String> x in kBlocked) {
    b.writeln('| ${x['request']} | ${x['reason']} |');
  }
  return b.toString();
}

String buildMissingDoc(List<AssetSpec> assets, Map<String, Object?> manifest) {
  final List<Map<String, Object?>> missing = asList(manifest['assets'])
      .map(asMap)
      .where((Map<String, Object?> e) => e['generationStatus'] == 'missing')
      .toList();
  final Map<String, AssetSpec> byId = <String, AssetSpec>{
    for (final AssetSpec a in assets) a.id: a,
  };
  final StringBuffer b = StringBuffer()
    ..writeln('# Barosalaada — Sawirrada Maqan (Missing Assets)')
    ..writeln()
    ..writeln(
      '> **Faylkan si toos ah ayaa loo soo saaray** (`dart run tool/build_assets.dart`).',
    )
    ..writeln()
    ..writeln(
      '**${missing.length} sawir** ayaa maqan. Dhammaantood waa sawirro qof (WebP) ah. Lama samayn sababtoo ah:',
    )
    ..writeln()
    ..writeln(
      '1. **Go\'aanka milkiilaha (2026-12-07):** sawirrada qofka leh waxaa lagu samaynayaa **AI** (go\'aankii hore ee sawir-qaadaha waa la beddelay; CI-08 waa la cusboonaysiiyay). Qabyada AI waxay ku jiraan `art_drafts/ai/` (`art_drafts/AI_DRAFT_LOG.md`), app-kana ma galaan ilaa dib-u-eegis muuqaal iyo culimo.',
    )
    ..writeln(
      '2. Credit-ka sawir-samaynta waa dhammaaday (2/73 qabyo ayaa la sameeyay). Marka faylasha la keeno, ku dhig meelaha hoose oo orod `dart run tool/build_assets.dart`.',
    )
    ..writeln()
    ..writeln(
      'Sawir kasta wuxuu leeyahay brief buuxa oo ku jira `ILLUSTRATION_PROMPTS.md`. Ilaa sawirka la helo oo la ansixiyo, app-ku wuxuu muujinayaa guddiga dhexdhexaadka ah ee "Sawirka waa la diyaarinayaa" (FR-LRN-15).',
    )
    ..writeln()
    ..writeln('| # | ID | Meesha faylka | Dufcad | Cabbir |')
    ..writeln('|---|---|---|---|---|');
  int i = 0;
  for (final Map<String, Object?> e in missing) {
    final AssetSpec a = byId['${e['assetId']}']!;
    b.writeln(
      '| ${++i} | `${a.id}` | `${a.path}` | ${_batch(a)} | ${a.width}×${a.height} |',
    );
  }
  b
    ..writeln()
    ..writeln('## La xannibay (sugaya nuxur la hubiyay)')
    ..writeln()
    ..writeln('| Codsiga | Sababta |')
    ..writeln('|---|---|');
  for (final Map<String, String> x in kBlocked) {
    b.writeln('| ${x['request']} | ${x['reason']} |');
  }
  return b.toString();
}

const String kStyleBlock =
    'STYLE: modern educational illustration, clean semi-realistic rendering, '
    'natural human anatomy and proportions, soft even studio light from the '
    'upper left, gentle shadows only, minimal plain warm-neutral background '
    '(#F1ECE3) with at most a simple floor line or prayer mat, crisp clean '
    'edges, high detail on hands, fingers, feet and joints, 4:3 landscape, '
    '1440x1080. No text, letters, numbers, calligraphy, logos, watermarks or '
    'decorative patterns.';

const String kCharacterBlock =
    'CHARACTER (identical in every image): the same adult Muslim man, about '
    '35, medium-brown skin, short neat black beard, short black hair, calm '
    'neutral expression with simplified facial features, average build; plain '
    'off-white ankle-length long-sleeved thobe (#EDE6D8), plain white knitted '
    'kufi, barefoot. Same face, beard, body proportions, clothing colours and '
    'lighting as the master reference images.';

const String kArrowBlock =
    'ARROWS AND MARKS: correct movement = solid green #1B7A4A arrow with a thin '
    'white outline; incorrect = red #B3261E; caution = amber #8A5300. Straight '
    'arrows for direction, curved arrows for rotation, dashed curved arrow for '
    'wiping. Highlight zones: soft translucent gold #F5BF6B (~35%) with a thin '
    'dashed amber outline. Arrows and highlights never cover hands, fingers, '
    'feet or joints.';

const String kNegativeBlock =
    'AVOID: extra, missing or fused fingers or toes; twisted or impossible '
    'joints; left and right hands swapped; mirrored image; cartoon '
    'exaggeration; heavy or dramatic shadows; background clutter; any text; '
    'religious symbols or calligraphy; tight or revealing clothing; anything '
    'between navel and knee uncovered; other people.';

String buildPromptsDoc(List<AssetSpec> assets) {
  final StringBuffer b = StringBuffer()
    ..writeln('# Barosalaada — Brief-ka Sawir-qaadaha (Illustration Prompts)')
    ..writeln()
    ..writeln(
      '> **Faylkan si toos ah ayaa loo soo saaray** (`dart run tool/build_assets.dart`) laga soo bilaabo `tool/assets/inventory.dart`.',
    )
    ..writeln(
      '> Qeexidda muuqaal kasta (SCENE) waa Ingiriisi si sawir-qaade kasta u fahmo; sharaxaadda dukumeentiguna waa Soomaali.',
    )
    ..writeln(
      '> **Go\'aan (2026-12-07):** sawirrada waxaa lagu samaynayaa **AI** (CI-08 waa la cusboonaysiiyay); prompt-yada hoose ayaa la isticmaalayaa. Sawir kasta waa in dib-u-eege muuqaal ah iyo culimo ay ansixiyaan ka hor inta aan app-ka lagu darin.',
    )
    ..writeln()
    ..writeln('## Sida loo isticmaalo')
    ..writeln()
    ..writeln(
      '1. Samee **Dufcadda 0** marka hore: `character_master_reference.webp` iyo `character_hands_feet_reference.webp` (`MASTER_CHARACTER_GUIDE.md`). Culimada iyo milkiilaha ha ansixiyaan ka hor intaan sawirrada kale la bilaabin; kadib labadaba u isticmaal tixraac sawir kasta.',
    )
    ..writeln(
      '2. Sawir kasta = **STYLE + CHARACTER + ARROWS + SCENE + AVOID** (hoos). Qaybaha wadaagga ah waa isku mid sawir kasta; SCENE ayaa sawirka u gaar ah. Fallaadhaha iyo calaamadaha: `assets/images/icons/` iyo `assets/images/reference/arrow_system_sheet.svg`.',
    )
    ..writeln(
      '3. Isbarbardhigyada (sax/khalad): sawirka saxda ah marka hore, kadib kan khaldan oo leh isla kaamirada, booska iyo iftiinka.',
    )
    ..writeln(
      '4. **Waligaa ha rogin (mirror)** sawir midig/bidix — mid kasta si gaar ah u samee.',
    )
    ..writeln(
      '5. Sawir kasta: hubi faraha (5), lugaha, midig/bidix, xuduudaha dhaqidda — kadib `VISUAL_VERIFICATION_REPORT.md` raac. Ku kaydi WebP (tayada 85, ≤1440 px) magaca saxda ah.',
    )
    ..writeln(
      '6. Keen: master (PNG ama vector, 2048 px) + WebP app-ka. Kadib orod `dart run tool/build_assets.dart` — manifest-ku si toos ah ayuu u cusboonaysiinayaa.',
    )
    ..writeln()
    ..writeln(
      '**Dufcadaha:** 0 tixraac (2) → 1 weysada (15) → 2 khaladaadka weysada (16) → 3 salaadda (20) → 4 faahfaahin (8) → 5 khaladaadka salaadda (10). Dufcad kasta dib-u-eegis ayay maraysaa ka hor tan xigta.',
    )
    ..writeln()
    ..writeln('## Qaybaha wadaagga ah')
    ..writeln()
    ..writeln('```text')
    ..writeln(kStyleBlock)
    ..writeln('```')
    ..writeln()
    ..writeln('```text')
    ..writeln(kCharacterBlock)
    ..writeln('```')
    ..writeln()
    ..writeln('```text')
    ..writeln(kArrowBlock)
    ..writeln('```')
    ..writeln()
    ..writeln('```text')
    ..writeln(kNegativeBlock)
    ..writeln('```')
    ..writeln();
  String? lastCat;
  for (final AssetSpec a in assets.where((AssetSpec a) => !a.isSvg)) {
    if (a.category != lastCat) {
      b
        ..writeln('## Dufcad ${_batch(a)}')
        ..writeln();
      lastCat = a.category;
    }
    final bool isRef = a.category == 'character_reference';
    b
      ..writeln('### `${a.path.split('/').last}`')
      ..writeln()
      ..writeln('- **ID:** `${a.id}` · **Meesha:** `${a.path}`')
      ..writeln(
        '- **Nuxurka:** ${a.contentIds.isEmpty ? '—' : a.contentIds.map((String c) => '`$c`').join(', ')}${a.specId != null ? ' · **Spec:** `${a.specId}`' : ''}',
      )
      ..writeln(
        '- **Tixraac:** ${isRef ? 'midna (kani waa tixraaca)' : '`character_master_reference.webp`, `character_hands_feet_reference.webp`${a.pairWith != null && a.role == 'comparison_incorrect' ? ', iyo sawirka saxda ah ee lammaanaha' : ''}'}',
      )
      ..writeln(
        '- **Calaamad:** ${markerOf(a)}${a.note != null ? ' · **Fiiro:** ${a.note}' : ''}',
      )
      ..writeln()
      ..writeln('```text')
      ..writeln('SCENE: ${a.scene}')
      ..writeln('```')
      ..writeln();
  }
  return b.toString();
}
