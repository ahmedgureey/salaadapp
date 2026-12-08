import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/content/content_channel.dart';
import '../../../core/content/content_models.dart';
import '../../../core/content/preview/salah_preview.g.dart';

/// Record ids the Salah module relies on (assets/content/salah/).
abstract final class SalahIds {
  static const String module = 'salah.module';
  static const String topicIntro = 'salah.topic.intro';
  static const String topicObligation = 'salah.topic.obligation';
  static const String topicConditions = 'salah.topic.conditions';
  static const String topicPillars = 'salah.topic.pillars';
  static const String topicSunnah = 'salah.topic.sunnah';
  static const String topicTumaninah = 'salah.topic.tumaninah';
  static const String topicNullifiers = 'salah.topic.nullifiers';
  static const String topicDisliked = 'salah.topic.disliked';
  static const String topicSahw = 'salah.topic.sahw';
  static const String topicPrayers = 'salah.topic.prayers';
  static const String topicMistakes = 'salah.topic.mistakes';
  static const String itemTumaninah = 'salah.item.tumaninah';
  static const String sahwGuide = 'salah.guide.sahw';
  static const String actionQunut = 'salah.action.qunut';

  /// Prefix of the Phase 8 mistake records. They are referenced by the
  /// mistakes topic and by some illustrations but are not part of Phase 7.
  static const String mistakePrefix = 'salah.mistake.';

  /// Display order of the five prayers (by `prayerKey`).
  static const List<String> prayerOrder = <String>[
    'fajr',
    'dhuhr',
    'asr',
    'maghrib',
    'isha',
  ];
}

/// Recitation mode of a rak'ah, as stored on its recitation entries.
enum RecitationMode {
  aloud('aloud'),
  silent('silent');

  const RecitationMode(this.code);

  final String code;

  static RecitationMode? parse(Object? raw) {
    for (final RecitationMode m in values) {
      if (m.code == raw) return m;
    }
    return null;
  }
}

/// Which figure the illustrations show. Female variants are prepared in the
/// data model only: no female artwork exists yet, and male artwork is never
/// shown in its place (SALAH_ASSET_CHECKLIST.md).
enum SalahGender {
  male('male'),
  female('female');

  const SalahGender(this.code);

  final String code;

  static SalahGender parse(Object? raw) =>
      raw == SalahGender.female.code ? SalahGender.female : SalahGender.male;
}

/// One of the five prayers (type `prayer`).
class SalahPrayer extends ContentRecord {
  const SalahPrayer({
    required super.id,
    required super.title,
    required super.status,
    super.description,
    super.citationIds,
    required this.key,
    required this.rakahCount,
    required this.aloudRakahs,
    required this.sequenceId,
  });

  /// `fajr`, `dhuhr`, ... (also the route segment).
  final String key;
  final int rakahCount;

  /// Rak'ahs in which the recitation is aloud, as entered in the content.
  final List<int> aloudRakahs;
  final String? sequenceId;
}

/// A reusable action template (type `action`), e.g. ruku. Sequences refer
/// to actions; the actions hold the explanation, recitations and art links.
class SalahAction extends ContentRecord {
  const SalahAction({
    required super.id,
    required super.title,
    required super.status,
    super.description,
    super.citationIds,
    required this.ruling,
    this.minimum,
    this.complete,
    this.validity,
    this.movement,
    this.recitationIds = const <String>[],
    this.illustrationSpecId,
    this.requiresTumaninah = false,
  });

  final RulingKind ruling;
  final LocalizedText? minimum;
  final LocalizedText? complete;
  final LocalizedText? validity;
  final LocalizedText? movement;
  final List<String> recitationIds;
  final String? illustrationSpecId;

  /// The action is a place where tuma'ninah is a pillar (from the content:
  /// salah.item.tumaninah).
  final bool requiresTumaninah;
}

/// One step of a prayer: an action at a position (rak'ah, step). Fields the
/// entry does not override come from its action.
@immutable
class SalahEntry {
  const SalahEntry({
    required this.id,
    required this.status,
    required this.action,
    required this.prayerId,
    required this.rakah,
    required this.stepNumber,
    required this.stepInRakah,
    this.occurrenceNote,
    this.recitationMode,
    this._title,
    this._description,
    this._ruling,
    this._minimum,
    this._complete,
    this._validity,
    this._movement,
    this._recitationIds,
    this._citationIds,
  });

  final String id;
  final ContentStatus status;
  final SalahAction action;
  final String prayerId;
  final int rakah;
  final int stepNumber;
  final int stepInRakah;
  final LocalizedText? occurrenceNote;
  final RecitationMode? recitationMode;
  final LocalizedText? _title;
  final LocalizedText? _description;
  final RulingKind? _ruling;
  final LocalizedText? _minimum;
  final LocalizedText? _complete;
  final LocalizedText? _validity;
  final LocalizedText? _movement;
  final List<String>? _recitationIds;
  final List<String>? _citationIds;

  String get actionId => action.id;
  LocalizedText get title => _title ?? action.title;
  LocalizedText? get description => _description ?? action.description;
  RulingKind get ruling => _ruling ?? action.ruling;
  LocalizedText? get minimum => _minimum ?? action.minimum;
  LocalizedText? get complete => _complete ?? action.complete;
  LocalizedText? get validity => _validity ?? action.validity;
  LocalizedText? get movement => _movement ?? action.movement;
  List<String> get recitationIds => _recitationIds ?? action.recitationIds;
  List<String> get citationIds => _citationIds ?? action.citationIds;
  bool get requiresTumaninah => action.requiresTumaninah;
}

/// The ordered steps of one prayer, grouped by rak'ah.
@immutable
class SalahSequence {
  const SalahSequence({
    required this.id,
    required this.prayerId,
    required this.rakahCount,
    required this.rakahs,
    required this.complete,
  });

  final String id;
  final String prayerId;
  final int rakahCount;

  /// `rakahs[r - 1]` holds the entries of rak'ah r in order.
  final List<List<SalahEntry>> rakahs;

  /// False when any entry or action could not be resolved (e.g. not
  /// approved): such a sequence is never shown.
  final bool complete;

  List<SalahEntry> get entries => <SalahEntry>[
    for (final List<SalahEntry> r in rakahs) ...r,
  ];
}

/// All Salah content of one channel, with lookups.
@immutable
class SalahContent implements ContentLookup {
  const SalahContent._({
    required this.channel,
    required this._topics,
    required this._items,
    required this._prayers,
    required this._actions,
    required this._sequences,
    required this._guides,
    required this._steps,
    required this._recitations,
    required this._citations,
    required this._sources,
    required this.assets,
    required this._audio,
    required this.moduleTopicIds,
    required this.moduleGuideIds,
  });

  /// An empty release bundle (nothing approved yet).
  factory SalahContent.empty(ContentChannel channel) => SalahContent._(
    channel: channel,
    topics: const <String, WuduTopicRecord>{},
    items: const <String, WuduItem>{},
    prayers: const <String, SalahPrayer>{},
    actions: const <String, SalahAction>{},
    sequences: const <String, SalahSequence>{},
    guides: const <String, WuduGuide>{},
    steps: const <String, WuduStep>{},
    recitations: const <String, Recitation>{},
    citations: const <String, Citation>{},
    sources: const <String, SourceWork>{},
    assets: const <IllustrationAsset>[],
    audio: const <String, AudioEntry>{},
    moduleTopicIds: const <String>[],
    moduleGuideIds: const <String>[],
  );

  /// Parses a bundle written by tool/build_app_content.dart.
  ///
  /// In the [ContentChannel.release] channel every record that is not
  /// approved is dropped here as well (defence in depth, CI-06). A prayer
  /// sequence with a single unapproved entry is dropped as a whole, so an
  /// incomplete sequence can never be shown.
  factory SalahContent.parse(String source, ContentChannel channel) {
    final Map<String, Object?> root = asJsonMap(jsonDecode(source));
    final bool releaseOnly = channel == ContentChannel.release;
    bool keep(Object? r) =>
        !releaseOnly || ContentStatus.parse(r) == ContentStatus.approved;
    List<LocalizedText> texts(Object? raw) => <LocalizedText>[
      for (final Object? p in asJsonList(raw)) ?LocalizedText.parse(p),
    ];

    final Map<String, WuduTopicRecord> topics = <String, WuduTopicRecord>{};
    final Map<String, WuduItem> items = <String, WuduItem>{};
    final Map<String, SalahPrayer> prayers = <String, SalahPrayer>{};
    final Map<String, SalahAction> actions = <String, SalahAction>{};
    final Map<String, WuduGuide> guides = <String, WuduGuide>{};
    final Map<String, WuduStep> steps = <String, WuduStep>{};
    final List<Map<String, Object?>> rawSequences = <Map<String, Object?>>[];
    List<String> moduleTopics = const <String>[];
    List<String> moduleGuides = const <String>[];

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
        case 'module':
          moduleTopics = asStringList(r['topicIds']);
          moduleGuides = asStringList(r['guideIds']);
        case 'topic':
          topics[id] = WuduTopicRecord(
            id: id,
            title: title,
            status: status,
            description: description,
            citationIds: citations,
            itemIds: asStringList(r['itemIds']),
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
          );
        case 'prayer':
          final Object? key = r['prayerKey'];
          final Object? n = r['rakahCount'];
          if (key is! String || n is! int) continue;
          prayers[key] = SalahPrayer(
            id: id,
            title: title,
            status: status,
            description: description,
            citationIds: citations,
            key: key,
            rakahCount: n,
            aloudRakahs: asJsonList(
              asJsonMap(r['recitationMode'])['aloudRakahs'],
            ).whereType<int>().toList(growable: false),
            sequenceId: r['sequenceId'] as String?,
          );
        case 'action':
          actions[id] = SalahAction(
            id: id,
            title: title,
            status: status,
            description: description,
            citationIds: citations,
            ruling: RulingKind.parse(r['classification']),
            minimum: LocalizedText.parse(r['minimum']),
            complete: LocalizedText.parse(r['complete']),
            validity: LocalizedText.parse(r['validity']),
            movement: LocalizedText.parse(r['movement']),
            recitationIds: asStringList(r['recitationIds']),
            illustrationSpecId: r['illustrationSpecId'] as String?,
            requiresTumaninah: r['requiresTumaninah'] == true,
          );
        case 'sequence':
          rawSequences.add(r);
        case 'guide':
          guides[id] = WuduGuide(
            id: id,
            title: title,
            status: status,
            description: description,
            citationIds: citations,
            stepIds: asStringList(r['stepIds']),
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

    final Map<String, SalahSequence> sequences = <String, SalahSequence>{};
    for (final Map<String, Object?> r in rawSequences) {
      final String id = r['id']! as String;
      final Object? n = r['rakahCount'];
      bool complete = n is int;
      final List<List<SalahEntry>> rakahs = <List<SalahEntry>>[];
      for (final Object? rk in asJsonList(r['rakahs'])) {
        final List<SalahEntry> entries = <SalahEntry>[];
        for (final Object? raw in asJsonList(asJsonMap(rk)['entries'])) {
          final Map<String, Object?> e = asJsonMap(raw);
          final SalahAction? action = actions[e['actionId']];
          final Object? rakah = e['rakah'];
          final Object? step = e['stepNumber'];
          final Object? inRakah = e['stepInRakah'];
          if (!keep(raw) ||
              action == null ||
              e['id'] is! String ||
              rakah is! int ||
              step is! int ||
              inRakah is! int) {
            complete = false;
            continue;
          }
          entries.add(
            SalahEntry(
              id: e['id']! as String,
              status: ContentStatus.parse(e),
              action: action,
              prayerId: e['prayerId'] as String? ?? '',
              rakah: rakah,
              stepNumber: step,
              stepInRakah: inRakah,
              occurrenceNote: LocalizedText.parse(e['occurrenceNote']),
              recitationMode: RecitationMode.parse(e['recitationMode']),
              title: LocalizedText.parse(e['title']),
              description: LocalizedText.parse(e['description']),
              ruling: e.containsKey('classification')
                  ? RulingKind.parse(e['classification'])
                  : null,
              minimum: LocalizedText.parse(e['minimum']),
              complete: LocalizedText.parse(e['complete']),
              validity: LocalizedText.parse(e['validity']),
              movement: LocalizedText.parse(e['movement']),
              recitationIds: e.containsKey('recitationIds')
                  ? asStringList(e['recitationIds'])
                  : null,
              citationIds: e.containsKey('citationIds')
                  ? asStringList(e['citationIds'])
                  : null,
            ),
          );
        }
        rakahs.add(List<SalahEntry>.unmodifiable(entries));
      }
      if (n is int && rakahs.length != n) complete = false;
      sequences[id] = SalahSequence(
        id: id,
        prayerId: r['prayerId'] as String? ?? '',
        rakahCount: n is int ? n : rakahs.length,
        rakahs: List<List<SalahEntry>>.unmodifiable(rakahs),
        complete: complete,
      );
    }

    final Map<String, Recitation> recitations = <String, Recitation>{};
    for (final Object? raw in asJsonList(root['recitations'])) {
      if (!keep(raw)) continue;
      final Map<String, Object?> r = asJsonMap(raw);
      final String? id = r['id'] as String?;
      final LocalizedText? title = LocalizedText.parse(r['title']);
      final String? text = asJsonMap(r['arabic'])['text'] as String?;
      if (id == null || title == null || text == null || text.isEmpty) {
        continue;
      }
      recitations[id] = Recitation(
        id: id,
        title: title,
        status: ContentStatus.parse(r),
        citationIds: asStringList(r['citationIds']),
        arabic: text,
        isQuran: asJsonMap(r['arabic'])['isQuran'] == true,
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
            gender: a['gender'] as String?,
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

    return SalahContent._(
      channel: channel,
      topics: topics,
      items: items,
      prayers: prayers,
      actions: actions,
      sequences: sequences,
      guides: guides,
      steps: steps,
      recitations: recitations,
      citations: citations,
      sources: sources,
      assets: assets,
      audio: audio,
      moduleTopicIds: moduleTopics,
      moduleGuideIds: moduleGuides,
    );
  }

  static List<KhilafNote> _khilafOf(Map<String, Object?> r) => <KhilafNote>[
    for (final Object? k in asJsonList(r['khilaf']))
      if (LocalizedText.parse(asJsonMap(k)['summary'])
          case final LocalizedText s)
        KhilafNote(scope: asJsonMap(k)['scope'] as String? ?? '', summary: s),
  ];

  final ContentChannel channel;
  final Map<String, WuduTopicRecord> _topics;
  final Map<String, WuduItem> _items;
  final Map<String, SalahPrayer> _prayers;
  final Map<String, SalahAction> _actions;
  final Map<String, SalahSequence> _sequences;
  final Map<String, WuduGuide> _guides;
  final Map<String, WuduStep> _steps;
  final Map<String, Recitation> _recitations;
  final Map<String, Citation> _citations;
  final Map<String, SourceWork> _sources;
  final List<IllustrationAsset> assets;
  final Map<String, AudioEntry> _audio;
  final List<String> moduleTopicIds;
  final List<String> moduleGuideIds;

  @override
  bool get isPreview => channel == ContentChannel.preview;

  WuduTopicRecord? topic(String id) => _topics[id];
  WuduItem? item(String id) => _items[id];
  SalahAction? action(String id) => _actions[id];
  WuduStep? step(String id) => _steps[id];
  Recitation? recitation(String id) => _recitations[id];
  @override
  Citation? citation(String id) => _citations[id];
  @override
  SourceWork? source(String id) => _sources[id];

  /// Items of a topic in order; missing items are skipped.
  List<WuduItem> itemsOf(String topicId) => <WuduItem>[
    for (final String id in _topics[topicId]?.itemIds ?? const <String>[])
      ?_items[id],
  ];

  /// Items of several topics, in the given order.
  List<WuduItem> itemsOfAll(List<String> topicIds) => <WuduItem>[
    for (final String t in topicIds) ...itemsOf(t),
  ];

  List<Recitation> recitationsOf(List<String> ids) => <Recitation>[
    for (final String id in ids) ?_recitations[id],
  ];

  @override
  List<Citation> citationsOf(List<String> ids) => <Citation>[
    for (final String id in ids) ?_citations[id],
  ];

  @override
  AudioEntry? playableAudioFor(String recitationId) {
    final AudioEntry? e = _audio[recitationId];
    return e != null && e.playable ? e : null;
  }

  /// The prayers whose complete sequence is available, in prayer order.
  List<SalahPrayer> get prayers => <SalahPrayer>[
    for (final String k in SalahIds.prayerOrder)
      if (_prayers[k] case final SalahPrayer p when sequenceOf(k).isNotEmpty) p,
  ];

  SalahPrayer? prayer(String key) => _prayers[key];

  /// The prayer after [key] that has content, or null.
  SalahPrayer? nextPrayer(String key) {
    final List<SalahPrayer> list = prayers;
    final int i = list.indexWhere((SalahPrayer p) => p.key == key);
    return i >= 0 && i + 1 < list.length ? list[i + 1] : null;
  }

  /// The checked sequence of a prayer, or null when it is missing,
  /// incomplete or inconsistent with the prayer record.
  SalahSequence? _sequence(String key) {
    final SalahPrayer? p = _prayers[key];
    final SalahSequence? s = p?.sequenceId == null
        ? null
        : _sequences[p!.sequenceId];
    if (p == null || s == null || !s.complete) return null;
    if (s.prayerId != p.id || s.rakahCount != p.rakahCount) return null;
    if (s.rakahs.length != p.rakahCount) return null;
    return s;
  }

  /// Every step of a prayer in order (empty when withheld).
  List<SalahEntry> sequenceOf(String key) =>
      _sequence(key)?.entries ?? const <SalahEntry>[];

  /// Steps grouped by rak'ah (empty when withheld).
  List<List<SalahEntry>> rakahsOf(String key) =>
      _sequence(key)?.rakahs ?? const <List<SalahEntry>>[];

  /// Index in [sequenceOf] of the first step of rak'ah [rakah] (1-based).
  int firstIndexOfRakah(String key, int rakah) {
    final List<SalahEntry> all = sequenceOf(key);
    final int i = all.indexWhere((SalahEntry e) => e.rakah == rakah);
    return i < 0 ? 0 : i;
  }

  /// The Sujud al-Sahw guide steps in order; empty when any is missing.
  List<WuduStep> get sahwSteps {
    final WuduGuide? g = _guides[SalahIds.sahwGuide];
    if (g == null || g.stepIds.isEmpty) return const <WuduStep>[];
    final List<WuduStep> out = <WuduStep>[];
    for (final String id in g.stepIds) {
      final WuduStep? s = _steps[id];
      if (s == null) return const <WuduStep>[];
      out.add(s);
    }
    return List<WuduStep>.unmodifiable(out);
  }

  WuduGuide? get sahwGuide => _guides[SalahIds.sahwGuide];

  /// Every recitation used by the five prayers, in first-use order.
  List<Recitation> get prayerRecitations {
    final List<String> ids = <String>[];
    for (final String k in SalahIds.prayerOrder) {
      for (final SalahEntry e in sequenceOf(k)) {
        for (final String r in e.recitationIds) {
          if (!ids.contains(r)) ids.add(r);
        }
      }
    }
    return recitationsOf(ids);
  }

  /// Illustrations for a content id (an action, a Sahw step, ...): step
  /// artwork first, then detail views. Female learners get female artwork
  /// only; none exists yet, so the list is empty and the pending
  /// placeholder is shown instead of a male figure.
  List<IllustrationAsset> illustrationsFor(
    String contentId, {
    SalahGender gender = SalahGender.male,
  }) {
    bool matches(IllustrationAsset a) => switch (gender) {
      SalahGender.female => a.gender == SalahGender.female.code,
      SalahGender.male => a.gender == null || a.gender == SalahGender.male.code,
    };
    return <IllustrationAsset>[
      for (final String role in const <String>['step', 'detail'])
        for (final IllustrationAsset a in assets)
          if (a.role == role && a.contentIds.contains(contentId) && matches(a))
            a,
    ];
  }

  /// True when nothing can be shown (e.g. nothing approved yet).
  bool get isEmpty =>
      _topics.isEmpty && _items.isEmpty && prayers.isEmpty && _steps.isEmpty;

  /// Checks every relationship between module, topics, prayers, sequences,
  /// actions, recitations, illustrations, recordings and references.
  /// Returns one line per problem (empty when consistent). Phase 8 mistake
  /// ids are reported by [deferredIds], not as problems.
  List<String> validate() {
    final List<String> problems = <String>[];
    bool deferred(String id) => id.startsWith(SalahIds.mistakePrefix);
    void need(bool ok, String message) {
      if (!ok) problems.add(message);
    }

    void checkRecitations(String owner, List<String> ids) {
      for (final String r in ids) {
        need(_recitations.containsKey(r), '$owner: recitation $r missing');
      }
    }

    void checkCitations(String owner, List<String> ids) {
      for (final String c in ids) {
        final Citation? cit = _citations[c];
        need(cit != null, '$owner: citation $c missing');
        if (cit != null) {
          need(
            _sources.containsKey(cit.sourceId),
            '$c: source ${cit.sourceId} missing',
          );
        }
      }
    }

    for (final String t in moduleTopicIds) {
      need(_topics.containsKey(t), '${SalahIds.module}: topic $t missing');
    }
    for (final String g in moduleGuideIds) {
      need(_guides.containsKey(g), '${SalahIds.module}: guide $g missing');
    }
    final Set<String> prayerIds = <String>{
      for (final SalahPrayer p in _prayers.values) p.id,
    };
    for (final WuduTopicRecord t in _topics.values) {
      for (final String i in t.itemIds) {
        if (deferred(i)) continue;
        need(
          _items.containsKey(i) || prayerIds.contains(i),
          '${t.id}: item $i missing',
        );
      }
      checkCitations(t.id, t.citationIds);
    }
    for (final WuduItem i in _items.values) {
      checkRecitations(i.id, i.recitationIds);
      checkCitations(i.id, i.citationIds);
    }
    for (final SalahAction a in _actions.values) {
      checkRecitations(a.id, a.recitationIds);
      checkCitations(a.id, a.citationIds);
    }

    for (final String key in SalahIds.prayerOrder) {
      final SalahPrayer? p = _prayers[key];
      need(p != null, 'prayer $key missing');
      if (p == null) continue;
      checkCitations(p.id, p.citationIds);
      final SalahSequence? s = _sequences[p.sequenceId];
      need(s != null, '${p.id}: sequence ${p.sequenceId} missing');
      if (s == null) continue;
      need(s.complete, '${s.id}: unresolved entries');
      need(s.prayerId == p.id, '${s.id}: prayerId ${s.prayerId} != ${p.id}');
      need(
        s.rakahCount == p.rakahCount && s.rakahs.length == p.rakahCount,
        '${s.id}: ${s.rakahs.length} rak\'ahs, prayer says ${p.rakahCount}',
      );
      for (final int r in p.aloudRakahs) {
        need(r >= 1 && r <= p.rakahCount, '${p.id}: aloud rak\'ah $r invalid');
      }
      int expectedStep = 1;
      for (int r = 0; r < s.rakahs.length; r++) {
        final List<SalahEntry> rk = s.rakahs[r];
        need(rk.isNotEmpty, '${s.id}: rak\'ah ${r + 1} empty');
        for (int i = 0; i < rk.length; i++) {
          final SalahEntry e = rk[i];
          need(e.prayerId == p.id, '${e.id}: prayerId ${e.prayerId}');
          need(e.rakah == r + 1, '${e.id}: rakah ${e.rakah} != ${r + 1}');
          need(e.stepInRakah == i + 1, '${e.id}: stepInRakah ${e.stepInRakah}');
          need(
            e.stepNumber == expectedStep,
            '${e.id}: stepNumber ${e.stepNumber} != $expectedStep',
          );
          expectedStep++;
          checkRecitations(e.id, e.recitationIds);
          checkCitations(e.id, e.citationIds);
        }
      }
    }

    final WuduGuide? sahw = _guides[SalahIds.sahwGuide];
    need(sahw != null, '${SalahIds.sahwGuide} missing');
    if (sahw != null) {
      checkCitations(sahw.id, sahw.citationIds);
      for (int i = 0; i < sahw.stepIds.length; i++) {
        final WuduStep? st = _steps[sahw.stepIds[i]];
        need(st != null, '${sahw.id}: step ${sahw.stepIds[i]} missing');
        if (st == null) continue;
        need(st.stepNumber == i + 1, '${st.id}: stepNumber ${st.stepNumber}');
        checkRecitations(st.id, st.recitationIds);
        checkCitations(st.id, st.citationIds);
      }
    }

    for (final Recitation r in _recitations.values) {
      need(r.arabic.trim().isNotEmpty, '${r.id}: empty Arabic text');
      checkCitations(r.id, r.citationIds);
    }

    final Set<String> known = <String>{
      SalahIds.module,
      ..._topics.keys,
      ..._items.keys,
      ..._actions.keys,
      ..._guides.keys,
      ..._steps.keys,
      for (final SalahPrayer p in _prayers.values) p.id,
      for (final SalahSequence s in _sequences.values) ...<String>[
        s.id,
        for (final SalahEntry e in s.entries) e.id,
      ],
    };
    for (final IllustrationAsset a in assets) {
      for (final String c in a.contentIds) {
        if (deferred(c)) continue;
        need(known.contains(c), '${a.assetId}: content $c unknown');
      }
    }
    for (final AudioEntry e in _audio.values) {
      need(
        _recitations.containsKey(e.recitationId),
        '${e.audioId}: recitation ${e.recitationId} missing',
      );
    }
    return problems;
  }

  /// Phase 8 mistake ids referenced by Phase 7 records (not shown yet).
  Set<String> get deferredIds => <String>{
    for (final WuduTopicRecord t in _topics.values)
      for (final String i in t.itemIds)
        if (i.startsWith(SalahIds.mistakePrefix)) i,
    for (final IllustrationAsset a in assets)
      for (final String c in a.contentIds)
        if (c.startsWith(SalahIds.mistakePrefix)) c,
  };
}

/// Loads the Salah bundle for the active channel. No network, no database.
class SalahRepository {
  const SalahRepository({required this.bundle});

  static const String releaseAsset = 'assets/app_content/salah.json';

  final AssetBundle bundle;

  Future<SalahContent> load() async {
    // `kContentPreview` is a compile-time constant: without the define this
    // branch and the preview string are removed from the build.
    if (kContentPreview) {
      return SalahContent.parse(kSalahPreviewJson, ContentChannel.preview);
    }
    try {
      final String text = await bundle.loadString(releaseAsset);
      return SalahContent.parse(text, ContentChannel.release);
    } on FlutterError {
      return SalahContent.empty(ContentChannel.release);
    }
  }
}

final Provider<SalahRepository> salahRepositoryProvider =
    Provider<SalahRepository>((Ref ref) => SalahRepository(bundle: rootBundle));

/// Loaded once and cached for the app's lifetime.
final FutureProvider<SalahContent> salahContentProvider =
    FutureProvider<SalahContent>(
      (Ref ref) => ref.watch(salahRepositoryProvider).load(),
    );
