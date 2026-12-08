import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/content/content_channel.dart';
import '../../../core/content/content_models.dart';
import '../../../core/content/preview/wudu_preview.g.dart';

/// The two learning modes (Phase 5 §6). Both are derived from the same
/// guide record; nothing is duplicated.
enum WuduMode {
  /// Only the obligatory (fard) acts: the minimum valid Wudu.
  essential('essential'),

  /// Obligatory and sunnah acts in the approved order.
  complete('complete');

  const WuduMode(this.segment);

  final String segment;

  static WuduMode? fromSegment(String? s) {
    for (final WuduMode m in values) {
      if (m.segment == s) return m;
    }
    return null;
  }
}

/// Record ids the module relies on.
abstract final class WuduIds {
  static const String module = 'wudu.module';
  static const String completeGuide = 'wudu.guide.complete';
  static const String minimumGuide = 'wudu.guide.minimum';
  static const String topicIntro = 'wudu.topic.intro';
  static const String topicConditions = 'wudu.topic.conditions';
  static const String topicObligatory = 'wudu.topic.obligatory';
  static const String topicSunnah = 'wudu.topic.sunnah';
  static const String topicDua = 'wudu.topic.dua_after';
  static const String duaItem = 'wudu.item.dua_after';
  static const String topicMistakes = 'wudu.topic.mistakes';
  static const String topicNullifiers = 'wudu.topic.nullifiers';
  static const String topicNonNullifiers = 'wudu.topic.non_nullifiers';
  static const String topicDoubts = 'wudu.topic.doubts';
  static const String mistakeWaswas = 'wudu.mistake.waswas';
}

/// Overview sections of the mistakes screen, in display order (Phase 6 §2).
const List<String> kWuduMistakeCategories = <String>[
  'intention',
  'hands',
  'face',
  'arms',
  'head',
  'feet',
  'sequence',
  'boundaries',
  'water_usage',
  'water_blocking',
  'other',
];

/// The illustrations of one mistake: a correct/incorrect pair and any
/// explainer. Every field is null/empty when the manifest has no entry;
/// nothing is substituted.
@immutable
class MistakeArt {
  const MistakeArt({this.correct, this.incorrect, this.explainers = const []});

  final IllustrationAsset? correct;
  final IllustrationAsset? incorrect;
  final List<IllustrationAsset> explainers;

  bool get hasPair => correct != null || incorrect != null;
}

/// All Wudu content of one channel, with lookups.
@immutable
class WuduContent implements ContentLookup {
  const WuduContent._({
    required this.channel,
    required this._guides,
    required this._topics,
    required this._items,
    required this._steps,
    required this._mistakes,
    required this._recitations,
    required this._citations,
    required this._sources,
    required this.assets,
    required this._audio,
  });

  /// An empty release bundle (nothing approved yet).
  factory WuduContent.empty(ContentChannel channel) => WuduContent._(
    channel: channel,
    guides: const <String, WuduGuide>{},
    topics: const <String, WuduTopicRecord>{},
    items: const <String, WuduItem>{},
    steps: const <String, WuduStep>{},
    mistakes: const <String, WuduMistake>{},
    recitations: const <String, Recitation>{},
    citations: const <String, Citation>{},
    sources: const <String, SourceWork>{},
    assets: const <IllustrationAsset>[],
    audio: const <String, AudioEntry>{},
  );

  /// Parses a bundle written by tool/build_app_content.dart.
  ///
  /// In the [ContentChannel.release] channel every record that is not
  /// approved is dropped here as well, so a mis-built bundle still cannot
  /// show unapproved content (defence in depth, CI-06).
  factory WuduContent.parse(String source, ContentChannel channel) {
    final Map<String, Object?> root = asJsonMap(jsonDecode(source));
    final bool releaseOnly = channel == ContentChannel.release;
    bool keep(Object? r) =>
        !releaseOnly || ContentStatus.parse(r) == ContentStatus.approved;

    final Map<String, WuduGuide> guides = <String, WuduGuide>{};
    final Map<String, WuduTopicRecord> topics = <String, WuduTopicRecord>{};
    final Map<String, WuduItem> items = <String, WuduItem>{};
    final Map<String, WuduStep> steps = <String, WuduStep>{};
    final Map<String, WuduMistake> mistakes = <String, WuduMistake>{};
    List<LocalizedText> texts(Object? raw) => <LocalizedText>[
      for (final Object? p in asJsonList(raw)) ?LocalizedText.parse(p),
    ];

    for (final Object? raw in asJsonList(root['records'])) {
      if (!keep(raw)) continue;
      final Map<String, Object?> r = asJsonMap(raw);
      final String? id = r['id'] as String?;
      final LocalizedText? title = LocalizedText.parse(r['title']);
      if (id == null || title == null) continue;
      final ContentStatus status = ContentStatus.parse(r);
      final LocalizedText? description = LocalizedText.parse(r['description']);
      final List<String> citations = asStringList(r['citationIds']);
      switch (r['type']) {
        case 'guide':
          guides[id] = WuduGuide(
            id: id,
            title: title,
            status: status,
            description: description,
            citationIds: citations,
            stepIds: asStringList(r['stepIds']),
          );
        case 'topic':
          topics[id] = WuduTopicRecord(
            id: id,
            title: title,
            status: status,
            description: description,
            citationIds: citations,
            itemIds: asStringList(r['itemIds']),
            principle: LocalizedText.parse(r['principle']),
          );
        case 'item':
          items[id] = WuduItem(
            id: id,
            title: title,
            status: status,
            description: description,
            citationIds: citations,
            ruling: RulingKind.parse(r['classification']),
            points: texts(r['points']),
            minimum: LocalizedText.parse(r['minimum']),
            complete: LocalizedText.parse(r['complete']),
            recitationIds: asStringList(r['recitationIds']),
            khilaf: _khilafOf(r),
            conditions: texts(r['conditions']),
            exceptions: texts(r['exceptions']),
            examples: texts(r['examples']),
          );
        case 'mistake':
          mistakes[id] = WuduMistake(
            id: id,
            title: title,
            status: status,
            description: description,
            citationIds: citations,
            category: r['category'] as String? ?? 'other',
            stepIds: asStringList(r['stepIds']),
            verdict: r['verdict'] as String? ?? '',
            classification: r['classification'] as String? ?? '',
            correctMethod: LocalizedText.parse(r['correctMethod']),
            incorrectMethod: LocalizedText.parse(r['incorrectMethod']),
            consequence: LocalizedText.parse(r['consequence']),
            correction: LocalizedText.parse(r['correction']),
            repetitionNote: LocalizedText.parse(
              asJsonMap(r['repetitionRequired'])['note'],
            ),
            intentionality: LocalizedText.parse(r['intentionality']),
            remainsValid: switch (r['remainsValid']) {
              'yes' => Validity.yes,
              'no' => Validity.no,
              'depends' => Validity.depends,
              _ => Validity.unknown,
            },
            khilaf: _khilafOf(r),
          );
        case 'step':
          final Object? n = r['stepNumber'];
          if (n is! int) continue;
          steps[id] = WuduStep(
            id: id,
            title: title,
            status: status,
            description: description,
            citationIds: citations,
            stepNumber: n,
            ruling: RulingKind.parse(r['classification']),
            minimum: LocalizedText.parse(r['minimum']),
            complete: LocalizedText.parse(r['complete']),
            validity: LocalizedText.parse(r['validity']),
            movement: LocalizedText.parse(r['movement']),
            recitationIds: asStringList(r['recitationIds']),
            khilaf: _khilafOf(r),
          );
      }
    }

    final Map<String, Recitation> recitations = <String, Recitation>{};
    for (final Object? raw in asJsonList(root['recitations'])) {
      if (!keep(raw)) continue;
      final Map<String, Object?> r = asJsonMap(raw);
      final String? id = r['id'] as String?;
      final LocalizedText? title = LocalizedText.parse(r['title']);
      final Map<String, Object?> ar = asJsonMap(r['arabic']);
      final String? text = ar['text'] as String?;
      if (id == null || title == null || text == null || text.isEmpty) {
        continue;
      }
      recitations[id] = Recitation(
        id: id,
        title: title,
        status: ContentStatus.parse(r),
        citationIds: asStringList(r['citationIds']),
        arabic: text,
        isQuran: ar['isQuran'] == true,
        translation: LocalizedText.parse(r['translation']),
        usage: LocalizedText.parse(r['usage']),
      );
    }

    final Map<String, Citation> citations = <String, Citation>{};
    for (final Object? raw in asJsonList(root['citations'])) {
      if (!keep(raw)) continue;
      final Map<String, Object?> r = asJsonMap(raw);
      final String? id = r['id'] as String?;
      final String? sourceId = r['sourceId'] as String?;
      if (id == null || sourceId == null) continue;
      final Map<String, Object?> grading = asJsonMap(r['grading']);
      citations[id] = Citation(
        id: id,
        sourceId: sourceId,
        locator: asJsonMap(r['locator']),
        status: ContentStatus.parse(r),
        topic: r['topic'] as String?,
        quote: r['quote'] as String?,
        gradingClaim: grading['claim'] as String?,
        gradingBasis: grading['basis'] as String?,
        locatorVerified: r['locatorStatus'] == 'verified',
      );
    }

    final Map<String, SourceWork> sources = <String, SourceWork>{};
    for (final Object? raw in asJsonList(root['sources'])) {
      if (!keep(raw)) continue;
      final Map<String, Object?> r = asJsonMap(raw);
      final String? id = r['id'] as String?;
      final LocalizedText? title = LocalizedText.parse(r['title']);
      if (id == null || title == null) continue;
      sources[id] = SourceWork(
        id: id,
        title: title,
        status: ContentStatus.parse(r),
        kind: r['kind'] as String? ?? '',
        author: LocalizedText.parse(r['author']),
      );
    }

    final List<IllustrationAsset> assets = <IllustrationAsset>[
      for (final Object? raw in asJsonList(root['assets']))
        if (asJsonMap(raw) case final Map<String, Object?> a
            when a['assetId'] is String && a['filePath'] is String)
          IllustrationAsset(
            assetId: a['assetId']! as String,
            filePath: a['filePath']! as String,
            format: a['format'] as String? ?? '',
            role: a['role'] as String? ?? '',
            contentIds: asStringList(a['contentIds']),
            approved: a['approvalStatus'] == 'approved',
            bundled: a['bundled'] == true,
            alt: LocalizedText.parse(a['alt']),
            pairWith: a['pairWith'] as String?,
            marker: a['marker'] as String? ?? 'none',
          ),
    ];

    final Map<String, AudioEntry> audio = <String, AudioEntry>{
      for (final Object? raw in asJsonList(root['audio']))
        if (asJsonMap(raw) case final Map<String, Object?> a
            when a['recitationId'] is String && a['filePath'] is String)
          a['recitationId']! as String: AudioEntry(
            audioId: a['audioId'] as String? ?? '',
            recitationId: a['recitationId']! as String,
            filePath: a['filePath']! as String,
            recordingStatus: a['recordingStatus'] as String? ?? 'not_recorded',
          ),
    };

    return WuduContent._(
      channel: channel,
      guides: guides,
      topics: topics,
      items: items,
      steps: steps,
      mistakes: mistakes,
      recitations: recitations,
      citations: citations,
      sources: sources,
      assets: assets,
      audio: audio,
    );
  }

  static List<KhilafNote> _khilafOf(Map<String, Object?> r) => <KhilafNote>[
    for (final Object? k in asJsonList(r['khilaf']))
      if (LocalizedText.parse(asJsonMap(k)['summary'])
          case final LocalizedText s)
        KhilafNote(scope: asJsonMap(k)['scope'] as String? ?? '', summary: s),
  ];

  final ContentChannel channel;
  final Map<String, WuduGuide> _guides;
  final Map<String, WuduTopicRecord> _topics;
  final Map<String, WuduItem> _items;
  final Map<String, WuduStep> _steps;
  final Map<String, WuduMistake> _mistakes;
  final Map<String, Recitation> _recitations;
  final Map<String, Citation> _citations;
  final Map<String, SourceWork> _sources;
  final List<IllustrationAsset> assets;
  final Map<String, AudioEntry> _audio;

  @override
  bool get isPreview => channel == ContentChannel.preview;

  WuduGuide? guide(String id) => _guides[id];
  WuduTopicRecord? topic(String id) => _topics[id];
  WuduItem? item(String id) => _items[id];
  WuduStep? step(String id) => _steps[id];
  WuduMistake? mistake(String id) => _mistakes[id];

  /// Every mistake in reading order: the mistakes topic's order first, then
  /// any mistake the topic does not list (so none is hidden).
  List<WuduMistake> get mistakes {
    final List<String> order =
        _topics[WuduIds.topicMistakes]?.itemIds ?? const <String>[];
    return <WuduMistake>[
      for (final String id in order) ?_mistakes[id],
      for (final WuduMistake m in _mistakes.values)
        if (!order.contains(m.id)) m,
    ];
  }

  /// Mistakes linked to a learning step (Phase 6 §12).
  List<WuduMistake> mistakesForStep(String stepId) => <WuduMistake>[
    for (final WuduMistake m in mistakes)
      if (m.stepIds.contains(stepId)) m,
  ];

  /// The correct/incorrect illustrations and explainers of a mistake.
  MistakeArt artFor(String mistakeId) {
    IllustrationAsset? find(String role) {
      for (final IllustrationAsset a in assets) {
        if (a.role == role && a.contentIds.contains(mistakeId)) return a;
      }
      return null;
    }

    return MistakeArt(
      correct: find('comparison_correct'),
      incorrect: find('comparison_incorrect'),
      explainers: <IllustrationAsset>[
        for (final IllustrationAsset a in assets)
          if (a.role == 'explainer' && a.contentIds.contains(mistakeId)) a,
      ],
    );
  }

  Recitation? recitation(String id) => _recitations[id];
  @override
  Citation? citation(String id) => _citations[id];
  @override
  SourceWork? source(String id) => _sources[id];

  /// Guide record that describes [mode] (title and description).
  WuduGuide? guideFor(WuduMode mode) => switch (mode) {
    WuduMode.complete => _guides[WuduIds.completeGuide],
    WuduMode.essential => _guides[WuduIds.minimumGuide],
  };

  /// The ordered steps for [mode].
  ///
  /// The order always comes from the complete guide. Essential mode keeps
  /// only the steps classified `fard`. If the guide references a step that is
  /// missing (e.g. not approved yet), the whole sequence is withheld rather
  /// than shown with gaps.
  List<WuduStep> sequence(WuduMode mode) {
    final WuduGuide? g = _guides[WuduIds.completeGuide];
    if (g == null || g.stepIds.isEmpty) return const <WuduStep>[];
    final List<WuduStep> all = <WuduStep>[];
    for (final String id in g.stepIds) {
      final WuduStep? s = _steps[id];
      if (s == null) return const <WuduStep>[];
      all.add(s);
    }
    return switch (mode) {
      WuduMode.complete => List<WuduStep>.unmodifiable(all),
      WuduMode.essential => List<WuduStep>.unmodifiable(
        all.where((WuduStep s) => s.ruling == RulingKind.fard),
      ),
    };
  }

  /// Items of a topic in order; missing items are skipped.
  List<WuduItem> itemsOf(String topicId) => <WuduItem>[
    for (final String id in _topics[topicId]?.itemIds ?? const <String>[])
      ?_items[id],
  ];

  List<Recitation> recitationsOf(List<String> ids) => <Recitation>[
    for (final String id in ids) ?_recitations[id],
  ];

  @override
  List<Citation> citationsOf(List<String> ids) => <Citation>[
    for (final String id in ids) ?_citations[id],
  ];

  /// Step illustrations for [contentId], in manifest order.
  List<IllustrationAsset> illustrationsFor(String contentId) =>
      <IllustrationAsset>[
        for (final IllustrationAsset a in assets)
          if (a.role == 'step' && a.contentIds.contains(contentId)) a,
      ];

  /// The approved recording for a recitation, or null (controls hidden).
  @override
  AudioEntry? playableAudioFor(String recitationId) {
    final AudioEntry? e = _audio[recitationId];
    return e != null && e.playable ? e : null;
  }

  /// True when nothing can be shown (e.g. nothing approved yet).
  bool get isEmpty =>
      _guides.isEmpty && _topics.isEmpty && _steps.isEmpty && _mistakes.isEmpty;
}

/// Loads the Wudu bundle for the active channel. No network, no database.
class WuduRepository {
  const WuduRepository({required this.bundle});

  static const String releaseAsset = 'assets/app_content/wudu.json';

  final AssetBundle bundle;

  Future<WuduContent> load() async {
    // `kContentPreview` is a compile-time constant: without the define this
    // branch and the preview string are removed from the build.
    if (kContentPreview) {
      return WuduContent.parse(kWuduPreviewJson, ContentChannel.preview);
    }
    try {
      final String text = await bundle.loadString(releaseAsset);
      return WuduContent.parse(text, ContentChannel.release);
    } on FlutterError {
      return WuduContent.empty(ContentChannel.release);
    }
  }
}

final Provider<WuduRepository> wuduRepositoryProvider =
    Provider<WuduRepository>((Ref ref) => WuduRepository(bundle: rootBundle));

/// Loaded once and cached for the app's lifetime.
final FutureProvider<WuduContent> wuduContentProvider =
    FutureProvider<WuduContent>(
      (Ref ref) => ref.watch(wuduRepositoryProvider).load(),
    );
