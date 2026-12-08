// Builds the Wudu content bundle the app reads at runtime (Phase 5).
//
//   dart run tool/build_app_content.dart          # write + check
//   dart run tool/build_app_content.dart --check  # check only (CI)
//
// Two outputs, one schema:
//
// * assets/app_content/wudu.json (RELEASE): only records whose
//   verification.status is `approved`, assets whose approvalStatus is
//   `approved` and that are bundled, and audio whose recordingStatus is
//   `approved`. This file is registered in pubspec.yaml. Today nothing is
//   approved, so its record list is empty and production builds show the
//   "awaiting scholarly review" state.
//
// * lib/core/content/preview/wudu_preview.g.dart (PREVIEW): every Wudu
//   record, unapproved drafts included, as a const string. The app reads it
//   ONLY when compiled with --dart-define=BAROSALAADA_CONTENT_PREVIEW=true;
//   otherwise the constant is unreachable and is tree-shaken out of release
//   builds. Every preview screen shows a "not approved" banner.
import 'dart:convert';
import 'dart:io';

const String kReleasePath = 'assets/app_content/wudu.json';
const String kPreviewPath = 'lib/core/content/preview/wudu_preview.g.dart';
const String kModuleId = 'wudu.module';
const String kDraftArtPath = 'lib/core/content/preview/wudu_draft_art.g.dart';
const String kDraftArtDir = 'art_drafts/ai';
const String kDraftReviewPath = 'art_drafts/ai/review.json';
const String kDraftSvgDir = 'art_drafts/svg';

Map<String, Object?> _map(Object? v) =>
    v is Map ? v.cast<String, Object?>() : <String, Object?>{};
List<Object?> _list(Object? v) => v is List ? v.cast<Object?>() : <Object?>[];

List<Map<String, Object?>> _records(String rel) {
  final Object? data = jsonDecode(
    File('assets/content/$rel').readAsStringSync(),
  );
  return _list(_map(data)['records']).map(_map).toList();
}

String _status(Map<String, Object?> r) =>
    _map(r['verification'])['status'] as String? ?? 'draft';

/// Collects every Wudu record plus the recitations, citations and sources
/// they reference, the Wudu illustration entries of ASSET_MANIFEST.json and
/// the matching AUDIO_MANIFEST.json entries.
Map<String, Object?> buildFullBundle() {
  final List<Map<String, Object?>> wudu = <Map<String, Object?>>[
    ..._records('wudu/wudu_topics.json'),
    ..._records('wudu/wudu_steps.json'),
    ..._records('mistakes/wudu_mistakes.json'),
  ].where((Map<String, Object?> r) => r['moduleId'] == kModuleId).toList();

  final Set<String> recitationIds = <String>{};
  final Set<String> citationIds = <String>{};
  void collect(Map<String, Object?> r) {
    recitationIds.addAll(_list(r['recitationIds']).whereType<String>());
    citationIds.addAll(_list(r['citationIds']).whereType<String>());
  }

  wudu.forEach(collect);
  final List<Map<String, Object?>> recitations = _records(
    'recitations/recitations.json',
  ).where((Map<String, Object?> r) => recitationIds.contains(r['id'])).toList();
  recitations.forEach(collect);
  final List<Map<String, Object?>> citations = _records(
    'references/citations.json',
  ).where((Map<String, Object?> r) => citationIds.contains(r['id'])).toList();
  final Set<String> sourceIds = citations
      .map((Map<String, Object?> c) => c['sourceId'])
      .whereType<String>()
      .toSet();
  final List<Map<String, Object?>> sources = _records('references/sources.json')
      .where((Map<String, Object?> r) => sourceIds.contains(r['id']))
      .toList();

  final List<Map<String, Object?>> assets = <Map<String, Object?>>[
    for (final Map<String, Object?> a in _list(
      _map(
        jsonDecode(File('ASSET_MANIFEST.json').readAsStringSync()),
      )['assets'],
    ).map(_map))
      if (a['moduleId'] == kModuleId)
        <String, Object?>{
          for (final String k in const <String>[
            'assetId',
            'filePath',
            'format',
            'contentIds',
            'role',
            'pairWith',
            'verdict',
            'marker',
            'width',
            'height',
            'alt',
            'approvalStatus',
            'bundled',
            'generationStatus',
          ])
            k: a[k],
        },
  ];

  final List<Map<String, Object?>> audio = <Map<String, Object?>>[
    for (final Map<String, Object?> e in _list(
      _map(jsonDecode(File('AUDIO_MANIFEST.json').readAsStringSync()))['audio'],
    ).map(_map))
      if (recitationIds.contains(e['recitationId']))
        <String, Object?>{
          'audioId': e['audioId'],
          'recitationId': e['recitationId'],
          'filePath': e['suggestedFilename'],
          'recordingStatus': e['recordingStatus'] ?? 'not_recorded',
        },
  ];

  return <String, Object?>{
    'schemaVersion': 1,
    'moduleId': kModuleId,
    'generatedBy': 'dart run tool/build_app_content.dart',
    'records': wudu,
    'recitations': recitations,
    'citations': citations,
    'sources': sources,
    'assets': assets,
    'audio': audio,
  };
}

/// Keeps only approved material (the production bundle).
Map<String, Object?> releaseOnly(Map<String, Object?> full) {
  bool ok(Object? r) => _status(_map(r)) == 'approved';
  return <String, Object?>{
    ...full,
    'channel': 'release',
    'records': _list(full['records']).where(ok).toList(),
    'recitations': _list(full['recitations']).where(ok).toList(),
    'citations': _list(full['citations']).where(ok).toList(),
    'sources': _list(full['sources']).where(ok).toList(),
    'assets': _list(full['assets'])
        .where(
          (Object? a) =>
              _map(a)['approvalStatus'] == 'approved' &&
              _map(a)['bundled'] == true,
        )
        .toList(),
    'audio': _list(full['audio'])
        .where((Object? a) => _map(a)['recordingStatus'] == 'approved')
        .toList(),
  };
}

String previewDart(Map<String, Object?> full) {
  final String json = jsonEncode(<String, Object?>{
    ...full,
    'channel': 'preview',
  });
  if (json.contains("'''")) {
    throw StateError('content contains triple quotes; cannot embed');
  }
  return '''
// GENERATED by tool/build_app_content.dart. Do not edit.
//
// DEVELOPMENT PREVIEW ONLY: unapproved AI-assisted drafts. Read only when the
// app is compiled with --dart-define=BAROSALAADA_CONTENT_PREVIEW=true (see
// lib/core/content/content_channel.dart); tree-shaken from other builds.
// ignore_for_file: lines_longer_than_80_chars
const String kWuduPreviewJson =
    r\'\'\'$json\'\'\';
''';
}

/// Unapproved draft artwork (AI or human) dropped into [kDraftArtDir],
/// matched to Wudu manifest assets by file name (`wudu_wash_face.png` →
/// `img.wudu.wash_face`). Embedded as base64 in a PREVIEW-ONLY constant,
/// so it never reaches release builds. [kDraftReviewPath] may mark a draft
/// `rejected`; the preview then labels it as such.
String draftArtDart(Map<String, Object?> full) {
  final Map<String, String> idByStem = <String, String>{
    for (final Object? a in _list(full['assets']))
      _stem(_map(a)['filePath']! as String): _map(a)['assetId']! as String,
  };
  final Directory dir = Directory(kDraftArtDir);
  final List<File> files = dir.existsSync()
      ? (dir
            .listSync()
            .whereType<File>()
            .where(
              (File f) => RegExp(
                r'\.(png|jpe?g|webp)$',
                caseSensitive: false,
              ).hasMatch(f.path),
            )
            .toList()
          ..sort((File a, File b) => a.path.compareTo(b.path)))
      : <File>[];
  final File reviewFile = File(kDraftReviewPath);
  final Map<String, Object?> review = reviewFile.existsSync()
      ? _map(jsonDecode(reviewFile.readAsStringSync()))
      : <String, Object?>{};
  final StringBuffer art = StringBuffer();
  final List<String> rejectedIds = <String>[];
  for (final File f in files) {
    final String stem = _stem(f.path);
    final String? id = idByStem[stem];
    if (id == null) continue;
    // One entry per line: the shape `dart format` keeps for long strings.
    art.writeln("  '$id': '${base64Encode(f.readAsBytesSync())}',");
    if (_map(review[stem])['status'] == 'rejected') rejectedIds.add(id);
  }
  // Short sets stay on one line, long ones get one element per line, as
  // `dart format` would write them.
  const String setHead = 'const Set<String> kWuduRejectedDraftArt = <String>{';
  final String oneLine = rejectedIds.map((String i) => "'$i'").join(', ');
  final StringBuffer rejected = StringBuffer();
  if (rejectedIds.isNotEmpty && setHead.length + oneLine.length + 2 > 80) {
    for (final String i in rejectedIds) {
      rejected.writeln("  '$i',");
    }
  }
  final String rejectedBody = rejected.isEmpty ? oneLine : '\n$rejected';

  // Code-drawn SVG drafts (art_drafts/svg/), matched the same way.
  final Directory svgDir = Directory(kDraftSvgDir);
  final List<File> svgFiles = svgDir.existsSync()
      ? (svgDir
            .listSync()
            .whereType<File>()
            .where((File f) => f.path.toLowerCase().endsWith('.svg'))
            .toList()
          ..sort((File a, File b) => a.path.compareTo(b.path)))
      : <File>[];
  final StringBuffer svg = StringBuffer();
  for (final File f in svgFiles) {
    final String? id = idByStem[_stem(f.path)];
    if (id == null) continue;
    final String text = f.readAsStringSync().replaceAll('\r\n', '\n').trim();
    if (text.contains("'''")) {
      throw StateError('${f.path} contains triple quotes; cannot embed');
    }
    svg.writeln("  '$id': r'''$text''',");
  }
  return '''
// GENERATED by tool/build_app_content.dart from art_drafts/. Do not edit.
//
// DEVELOPMENT PREVIEW ONLY: unapproved draft illustrations. Read only when
// compiled with --dart-define=BAROSALAADA_CONTENT_PREVIEW=true; tree-shaken
// from other builds. Never bundled, never shown in release.
// ignore_for_file: lines_longer_than_80_chars
const Map<String, String> kWuduDraftArt = <String, String>{${_body(art)}};

$setHead$rejectedBody};

/// Code-drawn SVG drafts (art_drafts/svg/) by asset id.
const Map<String, String> kWuduDraftSvg = <String, String>{${_body(svg)}};
''';
}

String _body(StringBuffer b) => b.isEmpty ? '' : '\n$b';

String _stem(String path) {
  final String name = path.replaceAll(r'\', '/').split('/').last;
  final int dot = name.lastIndexOf('.');
  return dot < 0 ? name : name.substring(0, dot);
}

/// Problems that must fail the build.
List<String> check(Map<String, Object?> release, String pubspec) {
  final List<String> errors = <String>[];
  for (final String key in const <String>[
    'records',
    'recitations',
    'citations',
    'sources',
  ]) {
    for (final Object? r in _list(release[key])) {
      if (_status(_map(r)) != 'approved') {
        errors.add('$kReleasePath: unapproved $key ${_map(r)['id']}');
      }
    }
  }
  if (!pubspec.contains('- assets/app_content/')) {
    errors.add('pubspec.yaml must register assets/app_content/');
  }
  if (RegExp(
    r'^\s*-\s*(path:\s*)?assets/content',
    multiLine: true,
  ).hasMatch(pubspec)) {
    errors.add('pubspec.yaml must not register raw assets/content drafts');
  }
  return errors;
}

void main(List<String> args) {
  final bool checkOnly = args.contains('--check');
  final Map<String, Object?> full = buildFullBundle();
  final Map<String, Object?> release = releaseOnly(full);
  const JsonEncoder enc = JsonEncoder.withIndent('  ');
  final String releaseText = '${enc.convert(release)}\n';
  final String previewText = previewDart(full);
  final String draftText = draftArtDart(full);

  if (!checkOnly) {
    File(kReleasePath)
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(releaseText);
    File(kPreviewPath)
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(previewText);
    File(kDraftArtPath).writeAsStringSync(draftText);
  } else {
    for (final (String path, String text) in <(String, String)>[
      (kReleasePath, releaseText),
      (kPreviewPath, previewText),
      (kDraftArtPath, draftText),
    ]) {
      final File f = File(path);
      if (!f.existsSync() || f.readAsStringSync() != text) {
        stderr.writeln(
          '$path is stale: run dart run tool/build_app_content.dart',
        );
        exitCode = 1;
      }
    }
  }

  final List<String> errors = check(
    jsonDecode(File(kReleasePath).readAsStringSync()) as Map<String, Object?>,
    File('pubspec.yaml').readAsStringSync(),
  );
  errors.forEach(stderr.writeln);
  if (errors.isNotEmpty) exitCode = 1;
  stdout.writeln(
    'wudu bundle: ${_list(full['records']).length} records '
    '(${_list(release['records']).length} approved), '
    '${_list(full['recitations']).length} recitations, '
    '${_list(full['citations']).length} citations, '
    '${_list(full['assets']).length} assets, '
    '${_list(full['audio']).length} audio entries; '
    '${errors.length} errors',
  );
}
