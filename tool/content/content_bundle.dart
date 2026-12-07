// Loading and shared helpers for the religious content JSON files.
//
// Used by tool/build_content.dart, tool/validate_content.dart and the
// content validation tests. Not part of the app bundle.
import 'dart:convert';
import 'dart:io';

/// Folder (relative to the package root) that holds the content files.
const String kContentDir = 'assets/content';

/// Audio manifest deliverable at the package root.
const String kAudioManifestPath = 'AUDIO_MANIFEST.json';

/// The review statuses of the Phase 3 verification workflow.
const List<String> kReviewStatuses = <String>[
  'draft',
  'source_verification_pending',
  'source_checked',
  'scholar_review_pending',
  'approved',
  'correction_required',
];

/// Status given to every record prepared with AI assistance.
const String kDefaultStatus = 'source_verification_pending';

Map<String, Object?> asMap(Object? value) =>
    value is Map ? value.cast<String, Object?>() : <String, Object?>{};

List<Object?> asList(Object? value) =>
    value is List ? value.cast<Object?>() : <Object?>[];

String? asString(Object? value) => value is String ? value : null;

/// One parsed content file.
class ContentFile {
  ContentFile(this.path, this.data);

  /// Path relative to [kContentDir], with forward slashes.
  final String path;
  final Map<String, Object?> data;

  List<Map<String, Object?>> get records =>
      asList(data['records']).map(asMap).toList();
}

/// All content files plus anything that failed to parse.
class ContentBundle {
  ContentBundle({
    required this.files,
    required this.parseErrors,
    this.audioManifest,
    this.pubspec = '',
  });

  final List<ContentFile> files;
  final Map<String, String> parseErrors;
  final Map<String, Object?>? audioManifest;
  final String pubspec;

  Iterable<Map<String, Object?>> get records =>
      files.expand((ContentFile f) => f.records);

  /// Loads every `*.json` under [kContentDir] in [root].
  static ContentBundle load(Directory root) {
    final Directory dir = Directory('${root.path}/$kContentDir');
    final List<ContentFile> files = <ContentFile>[];
    final Map<String, String> errors = <String, String>{};
    if (dir.existsSync()) {
      final List<File> jsonFiles =
          dir
              .listSync(recursive: true)
              .whereType<File>()
              .where((File f) => f.path.endsWith('.json'))
              .toList()
            ..sort((File a, File b) => a.path.compareTo(b.path));
      for (final File f in jsonFiles) {
        final String rel = f.path
            .replaceAll(r'\', '/')
            .split('$kContentDir/')
            .last;
        try {
          files.add(ContentFile(rel, asMap(jsonDecode(f.readAsStringSync()))));
        } on FormatException catch (e) {
          errors[rel] = e.message;
        }
      }
    }
    Map<String, Object?>? manifest;
    final File manifestFile = File('${root.path}/$kAudioManifestPath');
    if (manifestFile.existsSync()) {
      try {
        manifest = asMap(jsonDecode(manifestFile.readAsStringSync()));
      } on FormatException catch (e) {
        errors[kAudioManifestPath] = e.message;
      }
    }
    final File pubspec = File('${root.path}/pubspec.yaml');
    return ContentBundle(
      files: files,
      parseErrors: errors,
      audioManifest: manifest,
      pubspec: pubspec.existsSync() ? pubspec.readAsStringSync() : '',
    );
  }
}

/// Default verification block for a record drafted with AI assistance.
Map<String, Object?> defaultVerification() => <String, Object?>{
  'status': kDefaultStatus,
  'preparedBy': 'AI-assisted draft (Claude). Not a scholar. Not approved.',
  'preparedAt': '2026-12-07',
  'sourceCheckedBy': null,
  'sourceCheckedAt': null,
  'reviewer': null,
  'reviewerQualification': null,
  'approvedBy': <String>[],
  'approvalDate': null,
  'translationReview': <String, Object?>{
    'so': 'pending',
    'en': 'pending',
    'ar': 'pending',
  },
  'notes': null,
};

const JsonEncoder _encoder = JsonEncoder.withIndent('  ');

String encodeJson(Object? value) => '${_encoder.convert(value)}\n';
