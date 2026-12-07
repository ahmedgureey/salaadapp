// Structural checks for the illustration assets and ASSET_MANIFEST.json.
//
// Like the content validator, this proves consistency only. Anatomy, posture
// and religious correctness need human visual and scholarly review.
import 'dart:io';
import 'dart:typed_data';

import '../content/content_bundle.dart';
import '../content/validator.dart';
import 'inventory.dart';

const String kAssetManifestPath = 'ASSET_MANIFEST.json';

const Set<String> kGenerationStatuses = <String>{'generated', 'missing'};
const Set<String> kReviewStatuses = <String>{
  'pending',
  'approved',
  'correction_required',
  'not_applicable',
};

const Map<String, String> kFolderByCategory = <String, String>{
  'character_reference': 'assets/images/characters/',
  'wudu_step': 'assets/images/wudu/steps/',
  'wudu_mistake': 'assets/images/wudu/mistakes/',
  'wudu_explainer': 'assets/images/wudu/mistakes/',
  'salah_step': 'assets/images/salah/steps/',
  'salah_detail': 'assets/images/salah/details/',
  'salah_mistake': 'assets/images/salah/mistakes/',
  'salah_explainer': 'assets/images/salah/mistakes/',
  'prayer_time': 'assets/images/prayer_times/',
  'arrow_system': 'assets/images/reference/',
  'ui_icon': 'assets/images/icons/',
};

final RegExp _idPattern = RegExp(r'^[a-z][a-z0-9]*(\.[a-z0-9_]+){1,4}$');
final RegExp _fileName = RegExp(r'^[a-z0-9_]+\.(webp|svg)$');

/// Width/height of a WebP file, or null if the header is not WebP.
(int, int)? webpSize(Uint8List b) {
  String tag(int o) => String.fromCharCodes(b.sublist(o, o + 4));
  if (b.length < 30 || tag(0) != 'RIFF' || tag(8) != 'WEBP') return null;
  final ByteData d = ByteData.sublistView(b);
  switch (tag(12)) {
    case 'VP8X':
      return (
        1 + (b[24] | b[25] << 8 | b[26] << 16),
        1 + (b[27] | b[28] << 8 | b[29] << 16),
      );
    case 'VP8 ':
      return (
        d.getUint16(26, Endian.little) & 0x3fff,
        d.getUint16(28, Endian.little) & 0x3fff,
      );
    case 'VP8L':
      final int v = d.getUint32(21, Endian.little);
      return (1 + (v & 0x3fff), 1 + ((v >> 14) & 0x3fff));
  }
  return null;
}

/// Asset paths registered under `flutter: assets:` in pubspec.yaml.
List<String> pubspecAssets(String pubspec) => RegExp(
  r'^\s*-\s*(assets/images/[^\s#]*)',
  multiLine: true,
).allMatches(pubspec).map((RegExpMatch m) => m.group(1)!).toList();

bool isRegistered(String path, List<String> registered) => registered.any(
  (String r) => r.endsWith('/') ? path.startsWith(r) : path == r,
);

class AssetValidator {
  AssetValidator(this.root, this.assets, {this.manifest, String? pubspec})
    : pubspec = pubspec ?? File('${root.path}/pubspec.yaml').readAsStringSync();

  final Directory root;
  final List<AssetSpec> assets;
  final Map<String, Object?>? manifest;
  final String pubspec;
  final List<ContentIssue> issues = <ContentIssue>[];

  List<ContentIssue> get errors =>
      issues.where((ContentIssue i) => i.isError).toList();

  void _err(String code, String id, String msg) =>
      issues.add(ContentIssue(code, id, msg));

  File fileOf(AssetSpec a) => File('${root.path}/${a.path}');

  List<ContentIssue> run() {
    final ContentValidator content = ContentValidator(ContentBundle.load(root))
      ..run();
    final Map<String, Map<String, Object?>> index = content.index;
    final Map<String, AssetSpec> byId = <String, AssetSpec>{};
    final Set<String> paths = <String>{};
    final Map<String, String> bytesSeen = <String, String>{};
    final List<String> registered = pubspecAssets(pubspec);

    for (final AssetSpec a in assets) {
      if (!_idPattern.hasMatch(a.id)) _err('bad_id', a.id, 'id format invalid');
      if (byId.containsKey(a.id)) {
        _err('duplicate_id', a.id, 'duplicate asset id');
      }
      byId[a.id] = a;
      if (!paths.add(a.path)) {
        _err('duplicate_path', a.id, 'path used twice: ${a.path}');
      }
      final String name = a.path.split('/').last;
      if (!_fileName.hasMatch(name)) {
        _err('bad_filename', a.id, 'filename must be lower_snake .webp/.svg');
      }
      final String? folder = kFolderByCategory[a.category];
      if (folder == null) {
        _err('bad_category', a.id, 'unknown category ${a.category}');
      } else if (!a.path.startsWith(folder)) {
        _err('bad_folder', a.id, 'expected under $folder');
      }
      for (final String l in <String>[a.so, a.en, a.ar]) {
        if (l.trim().isEmpty) _err('missing_alt', a.id, 'alt text missing');
      }
      for (final String c in a.contentIds) {
        if (!index.containsKey(c)) {
          _err('broken_reference', a.id, 'content $c does not exist');
        }
      }
      if (a.specId != null && !index.containsKey(a.specId)) {
        _err('broken_reference', a.id, 'spec ${a.specId} does not exist');
      }
      if (a.category.endsWith('_mistake') && a.contentIds.isEmpty) {
        _err('broken_reference', a.id, 'comparison without content link');
      }
      // The comparison marker must follow the verified verdict.
      final bool hasMarker =
          a.role.startsWith('comparison') || a.role == 'explainer';
      if (hasMarker && a.verdict == null) {
        _err('verdict_mismatch', a.id, 'comparison/explainer needs a verdict');
      }
      for (final String c in hasMarker ? a.contentIds : const <String>[]) {
        final Map<String, Object?>? r = index[c];
        if (r != null && r['type'] == 'mistake' && r['verdict'] != a.verdict) {
          _err(
            'verdict_mismatch',
            a.id,
            'verdict ${a.verdict} ≠ $c (${r['verdict']})',
          );
        }
      }
      if (!a.isSvg && (a.scene == null || a.scene!.trim().isEmpty)) {
        _err(
          'missing_prompt',
          a.id,
          'raster asset without a generation prompt',
        );
      }

      // Files on disk.
      final File f = fileOf(a);
      if (f.existsSync()) {
        final Uint8List bytes = f.readAsBytesSync();
        final String key =
            '${bytes.length}:${String.fromCharCodes(bytes.take(64))}${String.fromCharCodes(bytes.skip(bytes.length ~/ 2).take(64))}';
        if (bytesSeen.containsKey(key) &&
            _same(bytes, fileOf(byId[bytesSeen[key]]!).readAsBytesSync())) {
          _err('duplicate_asset', a.id, 'identical to ${bytesSeen[key]}');
        }
        bytesSeen[key] = a.id;
        if (a.isSvg) {
          _checkSvg(a, String.fromCharCodes(bytes));
        } else {
          final (int, int)? size = webpSize(bytes);
          if (size == null) {
            _err('bad_image', a.id, 'not a valid WebP file');
          } else if (size.$1 / size.$2 - a.width / a.height > 0.01 ||
              a.width / a.height - size.$1 / size.$2 > 0.01) {
            _err(
              'bad_image',
              a.id,
              'aspect ratio ${size.$1}x${size.$2} differs from ${a.width}x${a.height}',
            );
          } else if (size.$1 > 1440 || size.$2 > 1440) {
            _err('bad_image', a.id, 'exceeds 1440 px (NFR-PERF-04)');
          }
        }
      } else if (a.isSvg) {
        _err('missing_file', a.id, 'generated SVG missing: ${a.path}');
      }

      // Production gating.
      if (isRegistered(a.path, registered)) {
        if (!f.existsSync()) {
          _err('missing_file', a.id, 'registered in pubspec but missing');
        }
        if (!a.ships) {
          _err(
            'unapproved_in_production',
            a.id,
            'reference material must not be bundled',
          );
        }
        final String approval =
            _manifestEntry(a.id)?['approvalStatus'] as String? ??
            'not_approved';
        if (a.category != 'ui_icon' && approval != 'approved') {
          _err(
            'unapproved_in_production',
            a.id,
            'bundled in pubspec.yaml but not approved',
          );
        }
      }
    }

    for (final AssetSpec a in assets) {
      if (a.pairWith != null) {
        final AssetSpec? other = byId[a.pairWith];
        if (other == null) {
          _err('broken_reference', a.id, 'pairWith ${a.pairWith} missing');
        } else if (other.pairWith != a.id) {
          _err('broken_reference', a.id, 'pair is not reciprocal');
        }
      }
    }
    for (final String r in registered) {
      final FileSystemEntity e = r.endsWith('/')
          ? Directory('${root.path}/$r')
          : File('${root.path}/$r');
      if (!e.existsSync()) {
        _err('missing_file', r, 'pubspec registers a path that does not exist');
      }
    }
    _checkManifest(byId);
    return issues;
  }

  bool _same(Uint8List a, Uint8List b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  void _checkSvg(AssetSpec a, String svg) {
    if (!svg.trimLeft().startsWith('<svg') ||
        !svg.trimRight().endsWith('</svg>')) {
      _err('bad_svg', a.id, 'not a standalone <svg> document');
    }
    final RegExpMatch? vb = RegExp(r'viewBox="0 0 (\d+) (\d+)"')
        .firstMatch(svg);
    if (vb == null ||
        int.parse(vb.group(1)!) != a.width ||
        int.parse(vb.group(2)!) != a.height) {
      _err('bad_svg', a.id, 'viewBox must be 0 0 ${a.width} ${a.height}');
    }
    for (final String banned in <String>[
      '<text',
      '<image',
      '<marker',
      'stroke-dasharray',
      '<script',
      'href="http',
    ]) {
      if (svg.contains(banned)) _err('bad_svg', a.id, 'contains $banned');
    }
    final int open = RegExp(r'<(g|defs|linearGradient|radialGradient)[\s>]')
        .allMatches(svg)
        .length;
    final int close = RegExp(r'</(g|defs|linearGradient|radialGradient)>')
        .allMatches(svg)
        .length;
    if (open != close) _err('bad_svg', a.id, 'unbalanced container tags');
    for (final RegExpMatch m in RegExp(r'url\(#([\w-]+)\)').allMatches(svg)) {
      if (!svg.contains('id="${m.group(1)}"')) {
        _err('bad_svg', a.id, 'undefined paint #${m.group(1)}');
      }
    }
  }

  Map<String, Object?>? _manifestEntry(String id) {
    for (final Object? e in asList(manifest?['assets'])) {
      if (asMap(e)['assetId'] == id) return asMap(e);
    }
    return null;
  }

  void _checkManifest(Map<String, AssetSpec> byId) {
    if (manifest == null) {
      _err('manifest', kAssetManifestPath, 'asset manifest missing');
      return;
    }
    final Set<String> seen = <String>{};
    for (final Object? e in asList(manifest!['assets'])) {
      final Map<String, Object?> m = asMap(e);
      final String id = '${m['assetId']}';
      if (!seen.add(id)) _err('duplicate_id', id, 'listed twice in manifest');
      final AssetSpec? a = byId[id];
      if (a == null) {
        _err('manifest', id, 'manifest entry not in inventory');
        continue;
      }
      if (m['filePath'] != a.path) _err('manifest', id, 'filePath out of date');
      final File f = fileOf(a);
      final String gen = '${m['generationStatus']}';
      if (!kGenerationStatuses.contains(gen)) {
        _err('manifest', id, 'bad generationStatus');
      }
      if ((gen == 'generated') != f.existsSync()) {
        _err(
          'manifest',
          id,
          'generationStatus "$gen" does not match the file on disk',
        );
      }
      if (f.existsSync() && m['fileSizeBytes'] != f.lengthSync()) {
        _err('manifest', id, 'fileSizeBytes out of date');
      }
      for (final String k in <String>[
        'visualReviewStatus',
        'religiousReviewStatus',
      ]) {
        if (!kReviewStatuses.contains(m[k])) _err('manifest', id, '$k invalid');
      }
      if (m['mirrorInRtl'] != false) {
        _err('manifest', id, 'mirrorInRtl must be false (FR-LRN-14)');
      }
      if (m['approvalStatus'] == 'approved') {
        final Map<String, Object?> rv = asMap(m['review']);
        final String who = '${rv['approvedBy']}'.toLowerCase();
        if (m['visualReviewStatus'] != 'approved' ||
            (m['religiousReviewStatus'] != 'approved' &&
                m['religiousReviewStatus'] != 'not_applicable') ||
            rv['approvalDate'] == null ||
            who == 'null' ||
            RegExp(r'\b(ai|claude|gpt|model)\b').hasMatch(who)) {
          _err(
            'ai_approval',
            id,
            'approval needs human visual + religious review, approver and date',
          );
        }
      }
      final Map<String, Object?> alt = asMap(m['alt']);
      for (final String l in <String>['so', 'en', 'ar']) {
        if ((asString(alt[l]) ?? '').isEmpty) {
          _err('missing_alt', id, 'alt.$l missing in manifest');
        }
      }
    }
    for (final String id in byId.keys) {
      if (!seen.contains(id)) {
        _err('manifest', id, 'inventory asset missing from manifest');
      }
    }
  }
}
