// Generates derived content from the authored JSON:
// - the five prayer sequences (salah/sequences/*.json),
// - AUDIO_MANIFEST.json, AUDIO_RECORDING_SCRIPT.md,
// - ILLUSTRATION_SPECIFICATIONS.md, CONTENT_APPROVAL_LOG.md.
//
// The per-rak'ah rules below are the ones documented in
// RELIGIOUS_VERIFICATION_REPORT.md. They are checked independently by the
// validator. Scholars review the generated output, not this code.
import 'content_bundle.dart';

typedef L10n = Map<String, Object?>;

L10n _t(String so, String en, String ar) => <String, Object?>{
  'so': so,
  'en': en,
  'ar': ar,
};

final L10n _noteStandFirst = _t(
  'Qiblada u jeed oo toos u istaag.',
  'Stand upright facing the qiblah.',
  'قم منتصبًا مستقبل القبلة.',
);
final L10n _noteRise = _t(
  'Ka kac adigoo leh «Allaahu akbar».',
  'Rise for the next rak\'ah saying «Allahu akbar».',
  'قم للركعة التالية مكبّرًا.',
);
final L10n _noteRiseFromTashahhud = _t(
  'Ka kac tashahhudka koowaad adigoo leh «Allaahu akbar»; gacmaha kor u qaad (sunno).',
  'Rise from the first tashahhud saying «Allahu akbar», raising the hands (sunnah).',
  'قم من التشهد الأول مكبّرًا رافعًا يديك (سنة).',
);
final L10n _noteAloud = _t(
  'Rakcadan waxaa sunno ah in kor loo akhriyo (imaamka iyo qofka keligii tukanaya).',
  'In this rak\'ah it is sunnah to recite aloud (imam and one praying alone).',
  'يسن الجهر في هذه الركعة للإمام والمنفرد.',
);
final L10n _noteSilent = _t(
  'Rakcadan hoos ayaa loo akhriyaa.',
  'In this rak\'ah the recitation is silent.',
  'يسر بالقراءة في هذه الركعة.',
);
final L10n _noteTawarrukFajr = _t(
  'Madhabka Shaaficiga, tawarruk ayaa sunno ah fadhiga dambe ee salaad kasta, xitaa Subaxda.',
  'In the Shafi\'i school, tawarruk is sunnah in the final sitting of every prayer, including Fajr.',
  'يسن التورك في القعود الأخير من كل صلاة حتى الصبح عند الشافعية.',
);
final L10n _noteQunut = _t(
  'Qunuudka: rakcadda labaad ee Subaxda oo keliya, i\'tidaalka kadib.',
  'Qunut: only in the second rak\'ah of Fajr, after i\'tidal.',
  'القنوت في اعتدال الركعة الثانية من الصبح فقط.',
);

/// One planned entry: action id + optional occurrence note / recitation mode.
class PlannedAction {
  PlannedAction(this.actionId, {this.note, this.mode});
  final String actionId;
  final L10n? note;
  final String? mode;
}

/// The ordered actions of rak'ah [r] of a prayer with [n] rak'ahs.
List<PlannedAction> planRakah({
  required String prayerKey,
  required int r,
  required int n,
  required List<int> aloud,
}) {
  final String mode = aloud.contains(r) ? 'aloud' : 'silent';
  final L10n modeNote = mode == 'aloud' ? _noteAloud : _noteSilent;
  final List<PlannedAction> p = <PlannedAction>[];
  if (r == 1) {
    p.add(PlannedAction('salah.action.qiyam', note: _noteStandFirst));
    p.add(PlannedAction('salah.action.niyyah'));
    p.add(PlannedAction('salah.action.takbiratul_ihram'));
    p.add(PlannedAction('salah.action.istiftah'));
  } else {
    final bool afterFirstTashahhud = r == 3 && n > 2;
    p.add(
      PlannedAction(
        'salah.action.qiyam',
        note: afterFirstTashahhud ? _noteRiseFromTashahhud : _noteRise,
      ),
    );
  }
  p.add(PlannedAction('salah.action.taawwudh'));
  p.add(PlannedAction('salah.action.fatiha', note: modeNote, mode: mode));
  p.add(PlannedAction('salah.action.ameen', mode: mode));
  if (r <= 2) {
    p.add(PlannedAction('salah.action.surah', note: modeNote, mode: mode));
  }
  p.add(PlannedAction('salah.action.ruku'));
  p.add(PlannedAction('salah.action.itidal'));
  if (prayerKey == 'fajr' && r == 2) {
    p.add(PlannedAction('salah.action.qunut', note: _noteQunut));
  }
  p.add(PlannedAction('salah.action.sujud_first'));
  p.add(PlannedAction('salah.action.jalsa_between'));
  p.add(PlannedAction('salah.action.sujud_second'));
  if (r == n) {
    p.add(
      PlannedAction(
        'salah.action.final_sitting',
        note: prayerKey == 'fajr' ? _noteTawarrukFajr : null,
      ),
    );
    p.add(PlannedAction('salah.action.final_tashahhud'));
    p.add(PlannedAction('salah.action.salawat_final'));
    p.add(PlannedAction('salah.action.final_dua'));
    p.add(PlannedAction('salah.action.taslim_first'));
    p.add(PlannedAction('salah.action.taslim_second'));
  } else if (r == 2) {
    p.add(PlannedAction('salah.action.first_tashahhud'));
  } else {
    p.add(PlannedAction('salah.action.jalsat_istiraha'));
  }
  return p;
}

const List<String> _copiedFields = <String>[
  'title',
  'description',
  'classification',
  'madhhabPosition',
  'minimum',
  'complete',
  'validity',
  'movement',
  'recitationIds',
  'illustrationSpecId',
  'citationIds',
];

/// Builds the sequence files: relative path → file JSON.
Map<String, Map<String, Object?>> buildSequences(ContentBundle bundle) {
  final Map<String, Map<String, Object?>> actions =
      <String, Map<String, Object?>>{};
  final List<Map<String, Object?>> prayers = <Map<String, Object?>>[];
  for (final Map<String, Object?> r in bundle.records) {
    if (r['type'] == 'action') actions[r['id']! as String] = r;
    if (r['type'] == 'prayer') prayers.add(r);
  }
  final Map<String, Map<String, Object?>> out =
      <String, Map<String, Object?>>{};
  for (final Map<String, Object?> prayer in prayers) {
    final String key = prayer['prayerKey']! as String;
    final int n = prayer['rakahCount']! as int;
    final List<int> aloud = asList(
      asMap(prayer['recitationMode'])['aloudRakahs'],
    ).cast<int>();
    int step = 0;
    final List<Map<String, Object?>> rakahs = <Map<String, Object?>>[];
    for (int r = 1; r <= n; r++) {
      final List<Map<String, Object?>> entries = <Map<String, Object?>>[];
      final List<PlannedAction> plan = planRakah(
        prayerKey: key,
        r: r,
        n: n,
        aloud: aloud,
      );
      for (int i = 0; i < plan.length; i++) {
        step++;
        final PlannedAction pl = plan[i];
        final Map<String, Object?> action = actions[pl.actionId]!;
        final Map<String, Object?> e = <String, Object?>{
          'id': 'salah.$key.r$r.e${(i + 1).toString().padLeft(2, '0')}',
          'type': 'sequence_entry',
          'actionId': pl.actionId,
          'moduleId': 'salah.module',
          'prayerId': prayer['id'],
          'rakah': r,
          'stepNumber': step,
          'stepInRakah': i + 1,
        };
        for (final String f in _copiedFields) {
          e[f] = action[f];
        }
        e['occurrenceNote'] = pl.note;
        if (pl.mode != null) e['recitationMode'] = pl.mode;
        e['illustrationId'] = null;
        e['audioId'] = null;
        e['verification'] = defaultVerification();
        entries.add(e);
      }
      rakahs.add(<String, Object?>{'index': r, 'entries': entries});
    }
    final Map<String, Object?> seq = <String, Object?>{
      'id': prayer['sequenceId'],
      'type': 'sequence',
      'moduleId': 'salah.module',
      'prayerId': prayer['id'],
      'rakahCount': n,
      'title': prayer['title'],
      'description': prayer['description'],
      'classification': 'informational',
      'madhhabPosition': 'mutamad',
      'citationIds': prayer['citationIds'],
      'rakahs': rakahs,
      'verification': defaultVerification(),
    };
    out['salah/sequences/$key.json'] = <String, Object?>{
      'schemaVersion': 1,
      'file': 'salah/sequences/$key',
      'generated': 'GENERATED by tool/build_content.dart from salah/salah_actions.json and salah/salah_topics.json. Do not edit by hand.',
      'records': <Object?>[seq],
    };
  }
  return out;
}

/// Collects every record id (including nested sequence entries) that
/// references each recitation.
Map<String, List<String>> recitationUsage(
  Iterable<Map<String, Object?>> records,
) {
  final Map<String, List<String>> usage = <String, List<String>>{};
  void visit(Map<String, Object?> r) {
    for (final Object? id in asList(r['recitationIds'])) {
      usage
          .putIfAbsent(id! as String, () => <String>[])
          .add(r['id']! as String);
    }
    for (final Object? rk in asList(r['rakahs'])) {
      for (final Object? e in asList(asMap(rk)['entries'])) {
        visit(asMap(e));
      }
    }
  }

  records.forEach(visit);
  return usage;
}

Map<String, Object?> buildAudioManifest(ContentBundle bundle) {
  final Map<String, List<String>> usage = recitationUsage(bundle.records);
  final List<Map<String, Object?>> entries = <Map<String, Object?>>[];
  for (final Map<String, Object?> r in bundle.records) {
    if (r['type'] != 'recitation') continue;
    final String id = r['id']! as String;
    final String slug = id.substring('recitation.'.length);
    entries.add(<String, Object?>{
      'audioId': 'aud.recitation.$slug',
      'recitationId': id,
      'arabicText': asMap(r['arabic'])['text'],
      'category': r['category'],
      'isQuran': asMap(r['arabic'])['isQuran'],
      'suggestedFilename': 'assets/audio/recitations/$slug.m4a',
      'associatedSteps': usage[id] ?? <String>[],
      'recordingStatus': 'not_recorded',
      'verificationStatus': kDefaultStatus,
      'reciter': null,
      'durationMs': null,
      'fileSha256': null,
    });
  }
  return <String, Object?>{
    'schemaVersion': 1,
    'generated': 'GENERATED by tool/build_content.dart. No recordings exist yet. recordingStatus stays not_recorded until a qualified reciter provides a file and it is reviewed.',
    'audio': entries,
  };
}

String _l(Object? v, String lang) => asString(asMap(v)[lang]) ?? '';

String buildAudioScript(ContentBundle bundle, Map<String, Object?> manifest) {
  final Map<String, Map<String, Object?>> recs = <String, Map<String, Object?>>{
    for (final Map<String, Object?> r in bundle.records)
      if (r['type'] == 'recitation') r['id']! as String: r,
  };
  final StringBuffer b = StringBuffer()
    ..writeln(
      '# Barosalaada — Qoraalka Duubista Codka (Audio Recording Script)',
    )
    ..writeln()
    ..writeln(
      '> **Faylkan si toos ah ayaa loo soo saaray** (`dart run tool/build_content.dart`). Ha gacanta ku beddelin; beddel `assets/content/recitations/recitations.json`.',
    )
    ..writeln(
      '> **Xaalad:** Cod ma jiro weli. Wax cod macmal ah lama samayn. Duub kasta waa inuu sameeyo qaari\' u qalma, kadibna culimo dib u eegaan (tajwiid + ruqsad).',
    )
    ..writeln()
    ..writeln('## Tilmaamaha duubista')
    ..writeln()
    ..writeln(
      '- Qiraa\'ada: Xafs can Caasim (ilaa culimadu wax kale go\'aamiyaan).',
    )
    ..writeln(
      '- Qol aamusan, makarafoon hal meel ah; ha isticmaalin muusig ama dhawaq kale.',
    )
    ..writeln(
      '- Qaab: AAC-LC (m4a), mono, 48–64 kbps; aamusnaan 0.5 ilbiriqsi bilowga iyo dhammaadka.',
    )
    ..writeln(
      '- Akhris kasta si gaar ah u duub, magaca faylka ee hoos ku qoran isticmaal.',
    )
    ..writeln(
      '- Beddelaadyada (variants) si gaar ah ayaa loo duubayaa; ha isku darin.',
    )
    ..writeln(
      '- Akhrisyada salaadda ee hoos loo akhriyo waxaa loo duubayaa si cad oo deggan, waxbarasho awgeed.',
    )
    ..writeln()
    ..writeln('## Liiska akhrisyada (${asList(manifest['audio']).length})')
    ..writeln();
  for (final Object? a in asList(manifest['audio'])) {
    final Map<String, Object?> e = asMap(a);
    final Map<String, Object?> r = recs[e['recitationId']]!;
    b
      ..writeln('### `${e['audioId']}` — ${_l(r['title'], 'so')}')
      ..writeln()
      ..writeln('| Goob | Qiime |')
      ..writeln('|---|---|')
      ..writeln('| Akhriska (recitation ID) | `${e['recitationId']}` |')
      ..writeln(
        '| Nooca | ${e['category']}${e['isQuran'] == true ? ' (Qur\'aan)' : ''} |',
      )
      ..writeln('| Magaca faylka | `${e['suggestedFilename']}` |')
      ..writeln(
        '| Tallaabooyinka isticmaala | ${asList(e['associatedSteps']).length} |',
      )
      ..writeln('| Xaaladda duubista | ${e['recordingStatus']} |')
      ..writeln('| Xaaladda hubinta | ${e['verificationStatus']} |')
      ..writeln()
      ..writeln('<div dir="rtl" lang="ar">')
      ..writeln()
      ..writeln('> ${e['arabicText']}')
      ..writeln()
      ..writeln('</div>')
      ..writeln();
    final String aloud = _l(r['recitedAloud'], 'so');
    if (aloud.isNotEmpty) b.writeln('*Akhriska salaadda:* $aloud\n');
  }
  return b.toString();
}

String buildIllustrationDoc(ContentBundle bundle) {
  final List<Map<String, Object?>> specs = bundle.records
      .where((Map<String, Object?> r) => r['type'] == 'illustration_spec')
      .toList();
  final StringBuffer b = StringBuffer()
    ..writeln(
      '# Barosalaada — Tilmaamaha Sawirrada (Illustration Specifications)',
    )
    ..writeln()
    ..writeln(
      '> **Faylkan si toos ah ayaa loo soo saaray** (`dart run tool/build_content.dart`) laga soo bilaabo `assets/content/illustrations/illustration_specs.json`.',
    )
    ..writeln(
      '> **Wajiga 4 ayaa loo diyaariyay.** Sawir kama-dambays ah lama samayn. Sawir kasta culimo ayaa ansixin doona ka hor isticmaalka.',
    )
    ..writeln()
    ..writeln('## Xeerarka guud ee qaabka')
    ..writeln()
    ..writeln(
      '1. **Qaab:** SVG fidsan (flat vector), 4:3, margin 6 %, qoraal ma leh (`<text>` ma jiro).',
    )
    ..writeln(
      '2. **Qofka:** muuqaal fudud oo xishood leh, dhar dabool buuxa leh. Faahfaahinta wejiga (indho, af) waa la yareeyaa ama waa laga tagaa — go\'aanka kama dambaysta ah waxaa leh culimada (D-11).',
    )
    ..writeln(
      '3. **Midig iyo bidix** waa inay cad yihiin; sawirka **waligiis lama rogo** (RTL ma saameeyo).',
    )
    ..writeln(
      '4. **Fallaadhaha:** hal qaab iyo hal midab (`#arrow` token) oo ku filan iftiinka iyo mugdiga labadaba. Tirsiga (1, 2, 3) wuxuu muujinayaa kala horreynta.',
    )
    ..writeln(
      '5. **Sax / Khalad:** lammaanaha waxay wadaagaan kamarad iyo qaab isku mid ah; waxay ku kala duwan yihiin oo keliya qodobka la barayo. Sax = ✓, Khalad = ✗ (midab keliya kuma tiirsana).',
    )
    ..writeln(
      '6. **Waqtiyada:** qof ma jiro. Bari had iyo jeer waa bidix, galbeed waa midig.',
    )
    ..writeln(
      '7. **Dumarka iyo ragga (D-04):** halka qaabku ku kala duwan yahay (tusaale sujuudda), sawir gaar ah ayaa loo baahan yahay.',
    )
    ..writeln()
    ..writeln('## Tilmaamaha (${specs.length})')
    ..writeln();
  const Map<String, String> labels = <String, String>{
    'subject': 'Mawduuca',
    'posture': 'Qaabka jirka',
    'hands': 'Gacmaha iyo faraha',
    'bodyParts': 'Xubnaha khuseeya',
    'movement': 'Jihada dhaqdhaqaaqa',
    'arrows': 'Fallaadhaha',
    'camera': 'Xagasha kamaradda',
    'incorrectPosture': 'Qaabka khaldan ee caadiga ah',
    'religiousRequirements': 'Shuruudaha diiniga ah ee la muujinayo',
    'audience': 'Dhagaystayaasha',
    'pairWith': 'Lammaanaha',
  };
  for (final Map<String, Object?> s in specs) {
    b
      ..writeln('### `${s['id']}`')
      ..writeln()
      ..writeln('| Goob | Faahfaahin |')
      ..writeln('|---|---|')
      ..writeln('| Doorka | ${s['role']} |');
    labels.forEach((String k, String label) {
      final Object? v = s[k];
      if (v != null) b.writeln('| $label | $v |');
    });
    b.writeln();
  }
  return b.toString();
}

String buildApprovalLog(ContentBundle bundle) {
  final StringBuffer b = StringBuffer()
    ..writeln(
      '# Barosalaada — Diiwaanka Ansixinta Nuxurka (Content Approval Log)',
    )
    ..writeln()
    ..writeln(
      '> **Faylkan si toos ah ayaa loo soo saaray** (`dart run tool/build_content.dart`) laga soo bilaabo goobaha `verification` ee JSON-ka. Si loo ansixiyo, culimadu waxay beddelaan JSON-ka (status, reviewer, approvedBy, approvalDate), kadibna tool-ka ayaa dib loo socodsiiyaa.',
    )
    ..writeln(
      '> **Xusuusin:** Wax nuxur ah oo AI uu diyaariyay lagama dhigi karo "approved". Ansixintu waxay u baahan tahay magaca culimo dhab ah iyo taariikh.',
    )
    ..writeln();
  final Map<String, int> counts = <String, int>{};
  final List<List<String>> rows = <List<String>>[];
  int entryCount = 0;
  for (final ContentFile f in bundle.files) {
    for (final Map<String, Object?> r in f.records) {
      final Map<String, Object?> v = asMap(r['verification']);
      final String status = asString(v['status']) ?? '—';
      counts[status] = (counts[status] ?? 0) + 1;
      for (final Object? rk in asList(r['rakahs'])) {
        entryCount += asList(asMap(rk)['entries']).length;
      }
      rows.add(<String>[
        '`${r['id']}`',
        '${r['type']}',
        f.path,
        status,
        asString(v['reviewer']) ?? '—',
        asList(v['approvedBy']).isEmpty
            ? '—'
            : asList(v['approvedBy']).join(', '),
        asString(v['approvalDate']) ?? '—',
      ]);
    }
  }
  b
    ..writeln('## Koobid')
    ..writeln()
    ..writeln('| Xaalad | Tirada diiwaannada |')
    ..writeln('|---|---|');
  counts.forEach((String k, int v) => b.writeln('| $k | $v |'));
  b
    ..writeln()
    ..writeln(
      'Sidoo kale: $entryCount tallaabo rakcadeed (sequence entries) oo ku jira 5-ta salaadood, mid kasta leh xaalad u gaar ah.',
    )
    ..writeln()
    ..writeln('## Diiwaannada')
    ..writeln()
    ..writeln(
      '| ID | Nooca | Faylka | Xaalad | Dib-u-eegaha | Ansixiyay | Taariikh |',
    )
    ..writeln('|---|---|---|---|---|---|---|');
  for (final List<String> row in rows) {
    b.writeln('| ${row.join(' | ')} |');
  }
  b
    ..writeln()
    ..writeln('## Taariikhda isbeddellada')
    ..writeln()
    ..writeln('| Taariikh | Qofka | Isbeddel |')
    ..writeln('|---|---|---|')
    ..writeln(
      '| 2026-12-07 | AI-assisted draft (Claude) | Qabyo koowaad; dhammaan diiwaannada: source_verification_pending. Ma jiro mid la ansixiyay. |',
    );
  return b.toString();
}
