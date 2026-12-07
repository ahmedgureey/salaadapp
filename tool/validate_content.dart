// Validates the religious content without changing any file.
//
//   dart run tool/validate_content.dart
import 'dart:io';

import 'content/content_bundle.dart';
import 'content/validator.dart';

void main() {
  final ContentValidator v = ContentValidator(
    ContentBundle.load(Directory.current),
  )..run();
  for (final ContentIssue i in v.issues) {
    stdout.writeln(i);
  }
  stdout.writeln(
    '${v.index.length} records, ${v.errors.length} errors, '
    '${v.issues.length - v.errors.length} warnings',
  );
  if (v.errors.isNotEmpty) exitCode = 1;
}
