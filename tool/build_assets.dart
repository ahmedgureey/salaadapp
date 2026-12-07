// Builds the Phase 4 illustration assets and their documentation.
//
//   dart run tool/build_assets.dart
//
// 1. Writes the hand-coded SVGs (arrows, markers, prayer-time scenes,
//    explanatory graphics) into assets/images/.
// 2. Writes ASSET_MANIFEST.json (keeping existing review fields),
//    ILLUSTRATION_INVENTORY.md, MISSING_ASSETS.md, ILLUSTRATION_PROMPTS.md.
// 3. Validates assets and manifest; exits non-zero on errors.
//
// Raster (WebP) illustrations are NOT generated here: they are placed in
// their folders by the illustrator and picked up by the next run.
import 'dart:convert';
import 'dart:io';

import 'assets/asset_docs.dart';
import 'assets/asset_validator.dart';
import 'assets/inventory.dart';
import 'assets/svg_kit.dart';
import 'content/content_bundle.dart';
import 'content/validator.dart';

/// SVGs visually inspected (light and dark preview) during Phase 4.
const Set<String> kAiChecked = <String>{
  'img.salah.explain_tumaninah',
  'img.salah.explain_recitation',
  'img.wudu.explain_intention',
  'img.times.day_arc',
  'img.times.false_dawn',
  'img.times.true_dawn',
  'img.times.isfar',
  'img.times.sunrise',
  'img.times.dhuhr_before_zawal',
  'img.times.zawal',
  'img.times.dhuhr_shadow_growing',
  'img.times.shadow_equal',
  'img.times.shadow_double',
  'img.times.yellowing',
  'img.times.sunset_touching',
  'img.times.sunset',
  'img.times.red_twilight',
  'img.times.twilight_gone',
  'img.times.night',
  'img.icon.arrow_system_sheet',
  'img.icon.arrow_straight',
  'img.icon.arrow_curved',
  'img.icon.arrow_wash',
  'img.icon.arrow_wipe',
  'img.icon.arrow_raise',
  'img.icon.arrow_lower',
  'img.icon.arrow_bend',
  'img.icon.arrow_head_turn',
  'img.icon.arrow_incorrect',
  'img.icon.marker_correct',
  'img.icon.marker_incorrect',
  'img.icon.marker_caution',
  'img.icon.highlight_zone',
};

void main() {
  final Directory root = Directory.current;

  // 1. SVG artwork.
  final Map<String, String> svgs = <String, String>{
    ...buildIcons(),
    'arrow_system_sheet': buildArrowSheet(),
    ...buildPrayerTimeScenes(),
    ...buildExplainers(),
  };
  int written = 0;
  for (final AssetSpec a in kAssets.where((AssetSpec a) => a.isSvg)) {
    final String key = a.path.split('/').last.replaceAll('.svg', '');
    final String? svg = svgs.remove(key);
    if (svg == null) {
      stderr.writeln('no SVG builder for ${a.path}');
      exitCode = 1;
      continue;
    }
    final File f = File('${root.path}/${a.path}');
    f.parent.createSync(recursive: true);
    f.writeAsStringSync(svg);
    written++;
  }
  if (svgs.isNotEmpty) {
    stderr.writeln('SVG builders without inventory entry: ${svgs.keys}');
    exitCode = 1;
  }
  // Empty raster folders, so the structure exists before artwork arrives.
  for (final AssetSpec a in kAssets) {
    File('${root.path}/${a.path}').parent.createSync(recursive: true);
  }

  // 2. Manifest and documents.
  final File manifestFile = File('${root.path}/$kAssetManifestPath');
  final Map<String, Object?>? previous = manifestFile.existsSync()
      ? asMap(jsonDecode(manifestFile.readAsStringSync()))
      : null;
  final Map<String, Object?> manifest = buildAssetManifest(
    root,
    kAssets,
    previous: previous,
    aiChecked: kAiChecked,
  );
  manifestFile.writeAsStringSync(encodeJson(manifest));
  File('${root.path}/ILLUSTRATION_INVENTORY.md')
      .writeAsStringSync(buildInventoryDoc(kAssets, manifest));
  File('${root.path}/MISSING_ASSETS.md')
      .writeAsStringSync(buildMissingDoc(kAssets, manifest));
  File('${root.path}/ILLUSTRATION_PROMPTS.md')
      .writeAsStringSync(buildPromptsDoc(kAssets));

  // 3. Validate.
  final AssetValidator v = AssetValidator(root, kAssets, manifest: manifest)
    ..run();
  for (final ContentIssue i in v.issues) {
    stdout.writeln(i);
  }
  final List<Map<String, Object?>> entries = asList(manifest['assets'])
      .map(asMap)
      .toList();
  final int svgBytes = entries
      .where((Map<String, Object?> e) => e['fileSizeBytes'] != null)
      .fold(
        0,
        (int s, Map<String, Object?> e) => s + (e['fileSizeBytes']! as int),
      );
  final int missing = entries
      .where((Map<String, Object?> e) => e['generationStatus'] == 'missing')
      .length;
  stdout.writeln(
    '${kAssets.length} assets: $written SVG written '
    '(${(svgBytes / 1024).toStringAsFixed(1)} KB), $missing raster missing, '
    '${kBlocked.length} blocked; ${v.errors.length} errors',
  );
  if (v.errors.isNotEmpty) exitCode = 1;
}
