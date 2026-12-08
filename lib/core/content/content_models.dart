import 'package:flutter/foundation.dart';

import '../theme/classification.dart';

Map<String, Object?> asJsonMap(Object? v) =>
    v is Map ? v.cast<String, Object?>() : <String, Object?>{};

List<Object?> asJsonList(Object? v) =>
    v is List ? v.cast<Object?>() : <Object?>[];

List<String> asStringList(Object? v) =>
    asJsonList(v).whereType<String>().toList(growable: false);

/// Text in the three app languages (so / en / ar).
@immutable
class LocalizedText {
  const LocalizedText(this.values);

  final Map<String, String> values;

  /// Returns null when [raw] is not a language map with at least one entry.
  static LocalizedText? parse(Object? raw) {
    if (raw is! Map) return null;
    final Map<String, String> v = <String, String>{
      for (final MapEntry<Object?, Object?> e in raw.entries)
        if (e.key is String &&
            const <String>{'so', 'en', 'ar'}.contains(e.key) &&
            e.value is String &&
            (e.value as String).trim().isNotEmpty)
          e.key! as String: e.value! as String,
    };
    return v.isEmpty ? null : LocalizedText(v);
  }

  bool has(String lang) => values.containsKey(lang);

  /// The text in [lang]; falls back to English, then Somali, then Arabic.
  String of(String lang) =>
      values[lang] ?? values['en'] ?? values['so'] ?? values.values.first;
}

/// Review workflow status (ISLAMIC_CONTENT.md, DATA_MODEL.md §4).
enum ContentStatus {
  draft('draft'),
  sourceVerificationPending('source_verification_pending'),
  sourceChecked('source_checked'),
  scholarReviewPending('scholar_review_pending'),
  approved('approved'),
  correctionRequired('correction_required');

  const ContentStatus(this.code);

  final String code;

  static ContentStatus parse(Object? record) {
    final Object? raw = asJsonMap(asJsonMap(record)['verification'])['status'];
    for (final ContentStatus s in values) {
      if (s.code == raw) return s;
    }
    return ContentStatus.draft;
  }
}

/// Religious classification as stored in the content JSON.
enum RulingKind {
  fard('fard'),
  sunnah('sunnah'),
  shart('shart'),
  naqid('naqid'),

  /// Salah (Phase 7): pillar, the two sunnah grades of the Shafi'i school,
  /// recommended and disliked acts.
  rukn('rukn'),
  sunnahAbad('sunnah_abad'),
  sunnahHayah('sunnah_hayah'),
  mustahabb('mustahabb'),
  makruh('makruh'),
  informational('informational');

  const RulingKind(this.code);

  final String code;

  static RulingKind parse(Object? raw) {
    for (final RulingKind k in values) {
      if (k.code == raw) return k;
    }
    return RulingKind.informational;
  }

  /// Badge category, or null when no badge is shown (informational).
  Classification? get badge => switch (this) {
    RulingKind.fard => Classification.obligatory,
    RulingKind.sunnah => Classification.sunnah,
    RulingKind.shart => Classification.condition,
    RulingKind.naqid => Classification.wuduNullifier,
    RulingKind.rukn => Classification.pillar,
    RulingKind.sunnahAbad => Classification.sunnahAbad,
    RulingKind.sunnahHayah => Classification.sunnahHayah,
    RulingKind.mustahabb => Classification.recommended,
    RulingKind.makruh => Classification.disliked,
    RulingKind.informational => null,
  };
}

/// A note on a difference of opinion (khilaf).
@immutable
class KhilafNote {
  const KhilafNote({required this.scope, required this.summary});

  final String scope;
  final LocalizedText summary;
}

/// Fields every content record shares.
@immutable
abstract class ContentRecord {
  const ContentRecord({
    required this.id,
    required this.title,
    required this.status,
    this.description,
    this.citationIds = const <String>[],
  });

  final String id;
  final LocalizedText title;
  final LocalizedText? description;
  final ContentStatus status;
  final List<String> citationIds;

  bool get isApproved => status == ContentStatus.approved;
}

class WuduGuide extends ContentRecord {
  const WuduGuide({
    required super.id,
    required super.title,
    required super.status,
    super.description,
    super.citationIds,
    required this.stepIds,
  });

  final List<String> stepIds;
}

class WuduTopicRecord extends ContentRecord {
  const WuduTopicRecord({
    required super.id,
    required super.title,
    required super.status,
    super.description,
    super.citationIds,
    required this.itemIds,
    this.principle,
  });

  final List<String> itemIds;

  /// A legal maxim the topic is built on (e.g. the doubts topic), shown
  /// with the Arabic wording and its translation.
  final LocalizedText? principle;
}

/// A topic item (definition, list of conditions, a nullifier, ...).
class WuduItem extends ContentRecord {
  const WuduItem({
    required super.id,
    required super.title,
    required super.status,
    super.description,
    super.citationIds,
    required this.ruling,
    this.points = const <LocalizedText>[],
    this.minimum,
    this.complete,
    this.recitationIds = const <String>[],
    this.khilaf = const <KhilafNote>[],
    this.conditions = const <LocalizedText>[],
    this.exceptions = const <LocalizedText>[],
    this.examples = const <LocalizedText>[],
  });

  final RulingKind ruling;
  final List<LocalizedText> points;
  final LocalizedText? minimum;
  final LocalizedText? complete;
  final List<String> recitationIds;
  final List<KhilafNote> khilaf;

  /// Structured qualifications (Phase 6 §11). Shown only when the content
  /// provides them; nothing is inferred from the description.
  final List<LocalizedText> conditions;
  final List<LocalizedText> exceptions;
  final List<LocalizedText> examples;
}

/// The Phase 6 classification groups of a Wudu mistake. A mistake can belong
/// to more than one group (e.g. correctable AND makruh); every group is
/// derived from the reviewed `verdict` and `classification` fields.
enum MistakeGroup {
  /// Affects the validity of Wudu (verdict `invalidating`).
  invalidating,

  /// Can be corrected under its conditions (verdict `correctable`).
  correctable,

  /// Departs from a sunnah without invalidating (classification `sunnah`).
  sunnah,

  /// Makruh practice (verdict `disliked_only` or classification `makruh`).
  disliked;

  Classification get badge => switch (this) {
    MistakeGroup.invalidating => Classification.invalidatingMistake,
    MistakeGroup.correctable => Classification.correctableMistake,
    MistakeGroup.sunnah => Classification.sunnah,
    MistakeGroup.disliked => Classification.disliked,
  };
}

/// Whether the Wudu stays valid after a mistake (content field
/// `remainsValid`).
enum Validity { yes, no, depends, unknown }

/// A common Wudu mistake (assets/content/mistakes/wudu_mistakes.json).
class WuduMistake extends ContentRecord {
  const WuduMistake({
    required super.id,
    required super.title,
    required super.status,
    super.description,
    super.citationIds,
    required this.category,
    required this.verdict,
    required this.classification,
    this.stepIds = const <String>[],
    this.correctMethod,
    this.incorrectMethod,
    this.consequence,
    this.correction,
    this.repetitionNote,
    this.intentionality,
    this.remainsValid = Validity.unknown,
    this.khilaf = const <KhilafNote>[],
  });

  /// Overview section (intention, face, arms, ...).
  final String category;

  /// Learning steps that link to this mistake.
  final List<String> stepIds;
  final String verdict;
  final String classification;
  final LocalizedText? correctMethod;
  final LocalizedText? incorrectMethod;

  /// Effect on the validity of Wudu.
  final LocalizedText? consequence;

  /// What must be done to correct it.
  final LocalizedText? correction;

  /// What has to be repeated (Wudu, prayers), if anything.
  final LocalizedText? repetitionNote;

  /// Difference between doing it on purpose, forgetting and not knowing.
  final LocalizedText? intentionality;
  final Validity remainsValid;
  final List<KhilafNote> khilaf;

  Set<MistakeGroup> get groups => <MistakeGroup>{
    if (verdict == 'invalidating') MistakeGroup.invalidating,
    if (verdict == 'correctable') MistakeGroup.correctable,
    if (classification == 'sunnah') MistakeGroup.sunnah,
    if (verdict == 'disliked_only' || classification == 'makruh')
      MistakeGroup.disliked,
  };
}

/// One step of the Wudu guide.
class WuduStep extends ContentRecord {
  const WuduStep({
    required super.id,
    required super.title,
    required super.status,
    super.description,
    super.citationIds,
    required this.stepNumber,
    required this.ruling,
    this.minimum,
    this.complete,
    this.validity,
    this.movement,
    this.recitationIds = const <String>[],
    this.khilaf = const <KhilafNote>[],
  });

  final int stepNumber;
  final RulingKind ruling;

  /// What the minimum valid form of this step requires.
  final LocalizedText? minimum;

  /// How the complete (sunnah) form is done.
  final LocalizedText? complete;

  /// What makes the step (and so the Wudu) invalid, incl. washing limits.
  final LocalizedText? validity;

  /// Description of the movement the illustration's arrows show.
  final LocalizedText? movement;
  final List<String> recitationIds;
  final List<KhilafNote> khilaf;
}

class Recitation extends ContentRecord {
  const Recitation({
    required super.id,
    required super.title,
    required super.status,
    super.citationIds,
    required this.arabic,
    required this.isQuran,
    this.translation,
    this.usage,
  });

  /// Original Arabic with diacritics, shown unchanged in every UI language.
  final String arabic;
  final bool isQuran;
  final LocalizedText? translation;
  final LocalizedText? usage;
}

class SourceWork extends ContentRecord {
  const SourceWork({
    required super.id,
    required super.title,
    required super.status,
    required this.kind,
    this.author,
  });

  final String kind;
  final LocalizedText? author;
}

class Citation {
  const Citation({
    required this.id,
    required this.sourceId,
    required this.locator,
    required this.status,
    this.topic,
    this.quote,
    this.gradingClaim,
    this.gradingBasis,
    this.locatorVerified = false,
  });

  final String id;
  final String sourceId;

  /// Raw locator: surah/ayah, book/chapter/hadithNumber, ...
  final Map<String, Object?> locator;
  final ContentStatus status;
  final String? topic;
  final String? quote;
  final String? gradingClaim;
  final String? gradingBasis;
  final bool locatorVerified;

  bool get isApproved => status == ContentStatus.approved;

  /// Language-neutral locator, e.g. `5:6` or `الطهارة · 101`.
  String get locatorLabel {
    final Object? surah = locator['surah'];
    if (surah != null) {
      final Object? from = locator['ayahFrom'];
      final Object? to = locator['ayahTo'];
      return to != null && to != from ? '$surah:$from–$to' : '$surah:$from';
    }
    return <Object?>[
      locator['book'],
      locator['chapter'],
      locator['hadithNumber'],
    ].whereType<String>().where((String s) => s.isNotEmpty).join(' · ');
  }
}

/// An illustration entry from ASSET_MANIFEST.json.
@immutable
class IllustrationAsset {
  const IllustrationAsset({
    required this.assetId,
    required this.filePath,
    required this.format,
    required this.role,
    required this.contentIds,
    required this.approved,
    required this.bundled,
    this.alt,
    this.pairWith,
    this.marker = 'none',
    this.gender,
  });

  final String assetId;
  final String filePath;
  final String format;
  final String role;
  final List<String> contentIds;
  final bool approved;
  final bool bundled;
  final LocalizedText? alt;

  /// The other half of a correct/incorrect comparison.
  final String? pairWith;

  /// Comparison marker: `check`, `cross`, `caution` or `none`.
  final String marker;

  /// `male`, `female` or null (not gender specific / male figure as drawn
  /// today). Female variants are never substituted with male artwork.
  final String? gender;

  /// Only approved, bundled artwork may be displayed (CI-08). Anything else
  /// shows the neutral pending placeholder; nothing is substituted.
  bool get displayable => approved && bundled;
}

/// A recording entry from AUDIO_MANIFEST.json.
@immutable
class AudioEntry {
  const AudioEntry({
    required this.audioId,
    required this.recitationId,
    required this.filePath,
    required this.recordingStatus,
  });

  final String audioId;
  final String recitationId;
  final String filePath;
  final String recordingStatus;

  /// Playback controls appear only for approved recordings (FR-AUD-03).
  bool get playable => recordingStatus == 'approved';
}

/// What the shared learning widgets (references, recitation audio, preview
/// banner) need from a module's content. Implemented by the Wudu and Salah
/// content classes.
abstract interface class ContentLookup {
  bool get isPreview;
  Citation? citation(String id);
  SourceWork? source(String id);
  List<Citation> citationsOf(List<String> ids);

  /// The approved recording for a recitation, or null (controls hidden).
  AudioEntry? playableAudioFor(String recitationId);
}
