// Builds the derived religious content artefacts.
//
//   dart run tool/build_content.dart
//
// 1. Adds the default (unapproved) verification block to records missing one.
// 2. Generates salah/sequences/<prayer>.json from the action templates.
// 3. Writes AUDIO_MANIFEST.json, AUDIO_RECORDING_SCRIPT.md,
//    ILLUSTRATION_SPECIFICATIONS.md and CONTENT_APPROVAL_LOG.md.
// 4. Runs the validator and exits non-zero on errors.
import 'dart:io';

import 'content/content_bundle.dart';
import 'content/generator.dart';
import 'content/validator.dart';

void main() {
  final Directory root = Directory.current;
  ContentBundle bundle = ContentBundle.load(root);
  if (bundle.parseErrors.isNotEmpty) {
    bundle.parseErrors.forEach(
      (String p, String m) => stderr.writeln('$p: $m'),
    );
    exitCode = 1;
    return;
  }

  // 1. Verification blocks on authored files.
  for (final ContentFile f in bundle.files) {
    if (f.path.startsWith('salah/sequences/')) continue;
    bool changed = false;
    for (final Object? r in asList(f.data['records'])) {
      final Map<String, Object?> m = asMap(r);
      if (m['verification'] == null) {
        m['verification'] = defaultVerification();
        changed = true;
      }
    }
    if (changed) {
      File('${root.path}/$kContentDir/${f.path}')
          .writeAsStringSync(encodeJson(f.data));
      stdout.writeln('verification added: ${f.path}');
    }
  }

  // 2. Generated sequences.
  bundle = ContentBundle.load(root);
  buildSequences(bundle).forEach((String rel, Map<String, Object?> data) {
    final File out = File('${root.path}/$kContentDir/$rel');
    out.parent.createSync(recursive: true);
    out.writeAsStringSync(encodeJson(data));
    stdout.writeln('generated: $rel');
  });

  // 3. Manifest and documents.
  bundle = ContentBundle.load(root);
  final Map<String, Object?> manifest = buildAudioManifest(bundle);
  File('${root.path}/$kAudioManifestPath')
      .writeAsStringSync(encodeJson(manifest));
  File('${root.path}/AUDIO_RECORDING_SCRIPT.md')
      .writeAsStringSync(buildAudioScript(bundle, manifest));
  File('${root.path}/ILLUSTRATION_SPECIFICATIONS.md')
      .writeAsStringSync(buildIllustrationDoc(bundle));
  File('${root.path}/CONTENT_APPROVAL_LOG.md')
      .writeAsStringSync(buildApprovalLog(bundle));
  stdout.writeln('wrote manifest and documents');

  // 4. Validate.
  final ContentValidator v = ContentValidator(ContentBundle.load(root))..run();
  for (final ContentIssue i in v.issues) {
    stdout.writeln(i);
  }
  stdout.writeln(
    '${v.index.length} records, ${v.errors.length} errors, '
    '${v.issues.length - v.errors.length} warnings',
  );
  if (v.errors.isNotEmpty) exitCode = 1;
}
