// Automated checks for the religious content JSON.
//
// These checks catch structural mistakes only. They are NOT a substitute for
// verification by qualified scholars.
import 'content_bundle.dart';

class ContentIssue {
  ContentIssue(this.code, this.id, this.message, {this.isError = true});

  final String code;
  final String id;
  final String message;
  final bool isError;

  @override
  String toString() => '${isError ? 'ERROR' : 'WARN '} [$code] $id: $message';
}

const Set<String> kClassifications = <String>{
  'rukn',
  'fard',
  'shart',
  'sunnah_muakkadah',
  'sunnah_abad',
  'sunnah_hayah',
  'sunnah',
  'mustahabb',
  'adab',
  'makruh',
  'haram',
  'naqid',
  'mubtil',
  'informational',
};
const Set<String> kMadhhabPositions = <String>{
  'mutamad',
  'qawl_marjuh',
  'ittifaq',
  'not_applicable',
};
const Set<String> kVerdicts = <String>{
  'invalidating',
  'correctable',
  'disliked_only',
};
const Set<String> kSahw = <String>{
  'recommended',
  'if_forgetful',
  'not_prescribed',
  'not_applicable',
};
const Set<String> kTriState = <String>{'yes', 'no', 'depends'};

/// Overview sections of the Wudu mistakes screen (Phase 6 §2).
const Set<String> kWuduMistakeCategories = <String>{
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
};
const Set<String> kTypes = <String>{
  'source',
  'citation',
  'recitation',
  'module',
  'topic',
  'item',
  'step',
  'guide',
  'action',
  'prayer',
  'sequence',
  'sequence_entry',
  'mistake',
  'time_window',
  'time_phase',
  'illustration_spec',
};

/// Record types whose rulings need at least one citation.
const Set<String> _rulingTypes = <String>{
  'item',
  'step',
  'action',
  'mistake',
  'recitation',
  'time_window',
  'time_phase',
  'prayer',
  'sequence_entry',
};

/// Actions that cannot exist without their recitation.
const Set<String> _actionsNeedingRecitation = <String>{
  'salah.action.takbiratul_ihram',
  'salah.action.fatiha',
  'salah.action.final_tashahhud',
  'salah.action.salawat_final',
  'salah.action.taslim_first',
};

final RegExp _idPattern = RegExp(r'^[a-z][a-z0-9]*(\.[a-z0-9_]+){1,4}$');
final RegExp _latin = RegExp('[A-Za-z]');
final RegExp _clock = RegExp(r'\b\d{1,2}:\d{2}\b');

/// Reference fields: name → whether it holds a list.
const Map<String, bool> _refFields = <String, bool>{
  'moduleId': false,
  'citationIds': true,
  'recitationIds': true,
  'illustrationSpecId': false,
  'illustrationSpecIds': true,
  'relatedIds': true,
  'stepIds': true,
  'itemIds': true,
  'topicIds': true,
  'guideIds': true,
  'windowIds': true,
  'prayerId': false,
  'sequenceId': false,
  'timeWindowId': false,
  'startPhaseId': false,
  'endPhaseId': false,
  'fromPhaseId': false,
  'toPhaseId': false,
  'actionId': false,
  'sourceId': false,
  'pairWith': false,
};

/// Keys whose value is an L10n object that needs so/en/ar.
const Set<String> _l10nKeys = <String>{
  'title',
  'description',
  'minimum',
  'complete',
  'validity',
  'movement',
  'occurrenceNote',
  'usage',
  'recitedAloud',
  'correctMethod',
  'incorrectMethod',
  'consequence',
  'correction',
  'intentionality',
  'summary',
  'label',
  'explanation',
  'note',
  'author',
};

class ContentValidator {
  ContentValidator(this.bundle);

  final ContentBundle bundle;
  final List<ContentIssue> issues = <ContentIssue>[];
  final Map<String, Map<String, Object?>> index =
      <String, Map<String, Object?>>{};

  List<ContentIssue> get errors =>
      issues.where((ContentIssue i) => i.isError).toList();

  void _err(String code, String id, String msg) =>
      issues.add(ContentIssue(code, id, msg));
  void _warn(String code, String id, String msg) =>
      issues.add(ContentIssue(code, id, msg, isError: false));

  List<ContentIssue> run() {
    bundle.parseErrors.forEach(
      (String path, String msg) => _err('invalid_json', path, msg),
    );
    _buildIndex();
    for (final Map<String, Object?> r in index.values) {
      _checkRecord(r);
    }
    _checkSequences();
    _checkGuides();
    _checkAudioManifest();
    _checkProduction();
    return issues;
  }

  void _addToIndex(Map<String, Object?> r, String file) {
    final String? id = asString(r['id']);
    if (id == null) {
      _err('missing_id', file, 'record without id');
      return;
    }
    if (!_idPattern.hasMatch(id)) _err('bad_id', id, 'id format invalid');
    if (index.containsKey(id)) {
      _err('duplicate_id', id, 'id used more than once ($file)');
    }
    index[id] = r;
    for (final Object? rk in asList(r['rakahs'])) {
      for (final Object? e in asList(asMap(rk)['entries'])) {
        _addToIndex(asMap(e), file);
      }
    }
  }

  void _buildIndex() {
    for (final ContentFile f in bundle.files) {
      if (f.data['schemaVersion'] != 1) {
        _err('schema_version', f.path, 'schemaVersion must be 1');
      }
      for (final Map<String, Object?> r in f.records) {
        _addToIndex(r, f.path);
      }
    }
  }

  void _checkL10n(String id, String key, Object? value) {
    if (value == null) return;
    final Map<String, Object?> m = asMap(value);
    if (m.isEmpty) {
      _err('missing_translation', id, '$key is not a translation object');
      return;
    }
    for (final String lang in <String>['so', 'en', 'ar']) {
      final String? s = asString(m[lang]);
      if (s == null || s.trim().isEmpty) {
        _err('missing_translation', id, '$key.$lang missing');
      }
    }
  }

  void _walkL10n(String id, Object? node) {
    if (node is Map) {
      final Map<String, Object?> m = node.cast<String, Object?>();
      m.forEach((String k, Object? v) {
        if (k == 'verification' || k == 'rakahs') return;
        if (_l10nKeys.contains(k) && v is Map) {
          _checkL10n(id, k, v);
        } else if (k == 'translation') {
          final Map<String, Object?> t = asMap(v);
          for (final String lang in <String>['so', 'en']) {
            if ((asString(t[lang]) ?? '').trim().isEmpty) {
              _err('missing_translation', id, 'translation.$lang missing');
            }
          }
          if (t['needsHumanReview'] != true &&
              asMap(index[id]?['verification'])['status'] != 'approved') {
            _err(
              'translation_flag',
              id,
              'translation must be flagged needsHumanReview',
            );
          }
        } else {
          _walkL10n(id, v);
        }
      });
    } else if (node is List) {
      for (final Object? e in node) {
        if (e is Map && e.containsKey('so') && !e.containsKey('id')) {
          _checkL10n(id, 'list item', e);
        } else {
          _walkL10n(id, e);
        }
      }
    }
  }

  void _checkRef(String id, String field, Object? value) {
    final String? target = asString(value);
    if (target == null) return;
    if (!index.containsKey(target)) {
      _err('broken_reference', id, '$field → $target does not exist');
    }
  }

  void _checkRecord(Map<String, Object?> r) {
    final String id = r['id']! as String;
    final String? type = asString(r['type']);
    if (type == null || !kTypes.contains(type)) {
      _err('bad_type', id, 'unknown type $type');
      return;
    }

    // Verification block.
    final Map<String, Object?> v = asMap(r['verification']);
    final String? status = asString(v['status']);
    if (status == null || !kReviewStatuses.contains(status)) {
      _err('bad_status', id, 'verification.status missing or invalid');
    }
    if (status == 'approved') {
      final List<Object?> by = asList(v['approvedBy']);
      if (by.isEmpty || asString(v['approvalDate']) == null) {
        _err(
          'approval_incomplete',
          id,
          'approved without approvedBy/approvalDate',
        );
      }
      if (by.any(
        (Object? n) =>
            '$n'.toLowerCase().contains(RegExp('ai|claude|gpt|model')),
      )) {
        _err('ai_approval', id, 'AI cannot be recorded as approver');
      }
      if (asString(v['reviewer']) == null) {
        _err('approval_incomplete', id, 'approved without reviewer');
      }
    }

    // Enums.
    final String? cls = asString(r['classification']);
    if (r.containsKey('classification') &&
        (cls == null || !kClassifications.contains(cls))) {
      _err(
        'invalid_classification',
        id,
        'classification "$cls" is not allowed',
      );
    }
    final String? mp = asString(r['madhhabPosition']);
    if (r.containsKey('madhhabPosition') &&
        (mp == null || !kMadhhabPositions.contains(mp))) {
      _err(
        'invalid_classification',
        id,
        'madhhabPosition "$mp" is not allowed',
      );
    }
    if (type == 'mistake') {
      if (!kVerdicts.contains(r['verdict'])) {
        _err('invalid_classification', id, 'mistake verdict invalid');
      }
      if (!kSahw.contains(r['sujudSahw'])) {
        _err('invalid_classification', id, 'sujudSahw invalid');
      }
      if (!kTriState.contains(r['remainsValid'])) {
        _err('invalid_classification', id, 'remainsValid invalid');
      }
      if (!kTriState.contains(asMap(r['repetitionRequired'])['value'])) {
        _err('invalid_classification', id, 'repetitionRequired invalid');
      }
      for (final String k in <String>[
        'correctMethod',
        'incorrectMethod',
        'consequence',
        'correction',
      ]) {
        if (r[k] == null) _err('missing_field', id, '$k required for mistakes');
      }
      if (id.startsWith('wudu.') && r['sujudSahw'] != 'not_applicable') {
        _err(
          'invalid_classification',
          id,
          'sujud al-sahw cannot apply to wudu',
        );
      }
      // Phase 6 navigation metadata (not rulings): overview category and
      // the learning steps that link to this mistake.
      if (id.startsWith('wudu.')) {
        if (!kWuduMistakeCategories.contains(r['category'])) {
          _err('missing_field', id, 'category missing or not allowed');
        }
        for (final String s in asList(r['stepIds']).whereType<String>()) {
          if (index[s]?['type'] != 'step') {
            _err('broken_reference', id, 'stepIds → $s is not a step');
          }
        }
      }
    }

    // Titles and translations.
    if (type == 'illustration_spec') {
      // Internal production brief (Somali); needs a subject, not a title.
      if (r['subject'] == null) _err('missing_field', id, 'subject missing');
    } else if (type != 'citation' && r['title'] == null) {
      _err('missing_translation', id, 'title missing');
    }
    _walkL10n(id, r);

    // Sources.
    if (_rulingTypes.contains(type) &&
        cls != 'informational' &&
        asList(r['citationIds']).isEmpty) {
      _err('missing_source', id, 'ruling without any citation');
    }
    if (type == 'citation') {
      final Map<String, Object?> loc = asMap(r['locator']);
      if (loc.isEmpty) _err('missing_source', id, 'citation without locator');
      if (asString(loc['page']) != null && r['locatorStatus'] != 'verified') {
        _warn('unverified_page', id, 'page number present but unverified');
      }
      final Map<String, Object?>? src = index[r['sourceId']];
      if (src != null &&
          src['kind'] == 'hadith_collection' &&
          r['grading'] == null) {
        _err('missing_grading', id, 'hadith citation without grading');
      }
    }

    // References.
    _refFields.forEach((String field, bool isList) {
      if (!r.containsKey(field)) return;
      if (isList) {
        for (final Object? x in asList(r[field])) {
          _checkRef(id, field, x);
        }
      } else {
        _checkRef(id, field, r[field]);
      }
    });
    for (final Object? seg in asList(r['segments'])) {
      _checkRef(id, 'segments.fromPhaseId', asMap(seg)['fromPhaseId']);
      _checkRef(id, 'segments.toPhaseId', asMap(seg)['toPhaseId']);
    }
    for (final String f in <String>['illustrationId', 'audioId']) {
      if (r[f] != null) {
        _err(
          'broken_reference',
          id,
          '$f must be null until a reviewed asset exists',
        );
      }
    }

    // Recitations.
    if (type == 'recitation') {
      final Map<String, Object?> ar = asMap(r['arabic']);
      final String text = asString(ar['text']) ?? '';
      if (text.isEmpty) _err('missing_recitation', id, 'arabic.text missing');
      if (_latin.hasMatch(text)) {
        _err('arabic_text', id, 'arabic.text contains Latin letters');
      }
      if (ar['isQuran'] == true && ar['quranRef'] == null) {
        _err('arabic_text', id, 'Qur\'anic text without quranRef');
      }
    }
    if ((type == 'action' || type == 'sequence_entry') &&
        _actionsNeedingRecitation.contains(
          type == 'action' ? id : r['actionId'],
        ) &&
        asList(r['recitationIds']).isEmpty) {
      _err('missing_recitation', id, 'this action needs its recitation id');
    }

    // Prayer times: no clock times anywhere.
    if (id.startsWith('times.') && _clock.hasMatch(r.toString())) {
      _err(
        'clock_time',
        id,
        'prayer-time content must not contain clock times',
      );
    }
  }

  List<String> _actionsOf(Map<String, Object?> rakah) =>
      asList(rakah['entries'])
          .map((Object? e) => asMap(e)['actionId']! as String)
          .toList();

  void _checkSequences() {
    final Map<String, Map<String, Object?>> prayers =
        <String, Map<String, Object?>>{
          for (final Map<String, Object?> r in index.values)
            if (r['type'] == 'prayer') r['id']! as String: r,
        };
    final Set<String> seen = <String>{};
    for (final Map<String, Object?> seq in index.values.where(
      (Map<String, Object?> r) => r['type'] == 'sequence',
    )) {
      final String id = seq['id']! as String;
      final Map<String, Object?>? prayer = prayers[seq['prayerId']];
      if (prayer == null) continue;
      seen.add(prayer['id']! as String);
      if (prayer['sequenceId'] != id) {
        _err('rakah_sequence', id, 'prayer.sequenceId does not point here');
      }
      final int n = prayer['rakahCount']! as int;
      final String key = prayer['prayerKey']! as String;
      final List<int> aloud = asList(
        asMap(prayer['recitationMode'])['aloudRakahs'],
      ).cast<int>();
      final List<Map<String, Object?>> rakahs = asList(seq['rakahs'])
          .map(asMap)
          .toList();
      if (rakahs.length != n || seq['rakahCount'] != n) {
        _err(
          'rakah_sequence',
          id,
          'expected $n rak\'ahs, found ${rakahs.length}',
        );
        continue;
      }
      int expectedStep = 0;
      for (int i = 0; i < n; i++) {
        final int r = i + 1;
        final Map<String, Object?> rk = rakahs[i];
        final String where = '$id r$r';
        if (rk['index'] != r) {
          _err('rakah_sequence', where, 'index out of order');
        }
        final List<String> a = _actionsOf(rk);
        bool has(String s) => a.contains('salah.action.$s');
        int pos(String s) => a.indexOf('salah.action.$s');
        void must(bool cond, String msg) {
          if (!cond) _err('rakah_sequence', where, msg);
        }

        const List<String> core = <String>[
          'qiyam',
          'fatiha',
          'ruku',
          'itidal',
          'sujud_first',
          'jalsa_between',
          'sujud_second',
        ];
        for (final String c in core) {
          must(
            a.where((String x) => x == 'salah.action.$c').length == 1,
            '$c must appear exactly once',
          );
        }
        for (int k = 1; k < core.length; k++) {
          must(
            pos(core[k - 1]) < pos(core[k]),
            '${core[k - 1]} must come before ${core[k]}',
          );
        }
        must(has('niyyah') == (r == 1), 'niyyah only in rak\'ah 1');
        must(
          has('takbiratul_ihram') == (r == 1),
          'opening takbir only in rak\'ah 1',
        );
        must(
          !has('istiftah') || r == 1,
          'opening supplication only in rak\'ah 1',
        );
        must(!has('surah') || r <= 2, 'surah only in the first two rak\'ahs');
        must(
          has('qunut') == (key == 'fajr' && r == 2),
          'qunut only in the second rak\'ah of Fajr',
        );
        if (has('qunut')) {
          must(
            pos('itidal') < pos('qunut') && pos('qunut') < pos('sujud_first'),
            'qunut must be in i\'tidal',
          );
        }
        must(
          has('first_tashahhud') == (r == 2 && n > 2),
          'first tashahhud only after rak\'ah 2 of 3/4-rak\'ah prayers',
        );
        for (final String f in <String>[
          'final_sitting',
          'final_tashahhud',
          'salawat_final',
          'taslim_first',
        ]) {
          must(has(f) == (r == n), '$f only in the last rak\'ah');
        }
        if (r == n) {
          must(
            pos('final_tashahhud') < pos('salawat_final') &&
                pos('salawat_final') < pos('taslim_first'),
            'final tashahhud → salawat → taslim order',
          );
          must(
            a.last.startsWith('salah.action.taslim'),
            'prayer must end with taslim',
          );
        }
        must(
          !has('jalsat_istiraha') || (r != n && !(r == 2 && n > 2)),
          'sitting of rest not before a tashahhud',
        );
        for (final Object? e in asList(rk['entries'])) {
          final Map<String, Object?> em = asMap(e);
          expectedStep++;
          if (em['stepNumber'] != expectedStep) {
            _err(
              'rakah_sequence',
              em['id']! as String,
              'stepNumber not sequential',
            );
          }
          if (em['rakah'] != r || em['prayerId'] != prayer['id']) {
            _err(
              'rakah_sequence',
              em['id']! as String,
              'rakah/prayerId mismatch',
            );
          }
          if (em['actionId'] == 'salah.action.fatiha') {
            final String want = aloud.contains(r) ? 'aloud' : 'silent';
            if (em['recitationMode'] != want) {
              _err(
                'rakah_sequence',
                em['id']! as String,
                'recitationMode should be $want',
              );
            }
          }
        }
      }
    }
    for (final String p in prayers.keys) {
      if (!seen.contains(p)) _err('rakah_sequence', p, 'no sequence generated');
    }
  }

  void _checkGuides() {
    for (final Map<String, Object?> g in index.values.where(
      (Map<String, Object?> r) => r['type'] == 'guide',
    )) {
      int last = 0;
      for (final Object? s in asList(g['stepIds'])) {
        final int n = (index[s]?['stepNumber'] as int?) ?? 0;
        if (n <= last) {
          _err('step_order', g['id']! as String, '$s is out of order');
        }
        last = n;
      }
    }
  }

  void _checkAudioManifest() {
    final Map<String, Object?>? m = bundle.audioManifest;
    final Set<String> recitations = index.values
        .where((Map<String, Object?> r) => r['type'] == 'recitation')
        .map((Map<String, Object?> r) => r['id']! as String)
        .toSet();
    if (m == null) {
      _err('missing_recitation', kAudioManifestPath, 'audio manifest missing');
      return;
    }
    final Set<String> listed = <String>{};
    for (final Object? a in asList(m['audio'])) {
      final Map<String, Object?> e = asMap(a);
      final String rid = asString(e['recitationId']) ?? '';
      listed.add(rid);
      if (!recitations.contains(rid)) {
        _err(
          'missing_recitation',
          '${e['audioId']}',
          'recitation $rid does not exist',
        );
      }
      if (e['recordingStatus'] != 'not_recorded' && e['fileSha256'] == null) {
        _err('audio', '${e['audioId']}', 'recorded audio needs a file hash');
      }
    }
    for (final String r in recitations.difference(listed)) {
      _err('missing_recitation', r, 'not in the audio manifest');
    }
  }

  /// Content must not ship in a build unless every bundled record is approved.
  void _checkProduction() {
    final bool bundled = RegExp(
      r'^\s*-\s*assets/content',
      multiLine: true,
    ).hasMatch(bundle.pubspec);
    if (!bundled) return;
    for (final Map<String, Object?> r in index.values) {
      if (asMap(r['verification'])['status'] != 'approved') {
        _err(
          'unapproved_in_production',
          r['id']! as String,
          'assets/content is bundled in pubspec.yaml but this record is not approved',
        );
      }
    }
  }
}
