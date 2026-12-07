# Barosalaada — Data Model

> **Status:** Phase 1 planning document · **Version:** 0.1 · **Date:** 2026-12-07
> **Companion documents:** [REQUIREMENTS.md](REQUIREMENTS.md) · [SCREEN_FLOW.md](SCREEN_FLOW.md) · [IMPLEMENTATION_ROADMAP.md](IMPLEMENTATION_ROADMAP.md)

This document defines the local JSON content format, how the records connect, the ID scheme, the audio and illustration registries, the content verification workflow and the validation rules.

> **Important:** every example below uses the literal marker `<<PENDING_SCHOLAR_INPUT>>` (or neutral placeholder slugs) where religious text, citations or classifications would go. This is deliberate (CI-04). No example is a religious statement.

---

## 1. Principles

1. **Everything lives on the device.** Content is UTF-8 JSON under `assets/content/`, loaded with `rootBundle`. There is no database (REQUIREMENTS §7).
2. **Stable IDs connect everything.** Content, illustrations, audio, sources and translations reference each other only through IDs, never through file paths inside content records.
3. **One record, all languages.** Every translatable field is a `LocalizedText` map, so a translation sits next to its original and is covered by the same approval hash.
4. **Verification travels with the content.** Every religious record has a `verification` block. Release builds ignore anything not `approved`.
5. **UI text is separate from content.** Button labels, settings and other UI text live in ARB files (`lib/l10n/app_{so,en,ar}.arb`), not in content JSON.
6. **Machine-checked.** `tool/validate_content.dart` enforces every rule in §11. CI and release builds depend on it.

---

## 2. Content ID scheme

### 2.1 Format

```
<namespace>.<type>.<slug>[.<variant>]
regex: ^[a-z][a-z0-9]*(\.[a-z0-9_]+){1,4}$
```

| Namespace | Types | Examples |
|---|---|---|
| `wudu` | `module`, `topic`, `item`, `step`, `guide`, `comparison` | `wudu.module`, `wudu.topic.intro`, `wudu.guide.main`, `wudu.step.<slug>` |
| `salah` | `module`, `topic`, `item`, `step`, `sequence`, `guide`, `prayer`, `comparison` | `salah.prayer.fajr`, `salah.sequence.fajr`, `salah.step.<slug>`, `salah.guide.sahw` |
| `times` | `module`, `window`, `phase` | `times.window.asr`, `times.phase.<slug>` |
| `recitation` | (slug only) | `recitation.<slug>` |
| `src` | (slug only) | `src.<slug>` (source registry) |
| `ill` | `<module>.<slug>[.<variant>]` | `ill.wudu.<slug>.main`, `ill.salah.<slug>.incorrect` |
| `aud` | `<targetSlug>[.<variant>]` | `aud.recitation.<slug>`, `aud.salah.step.<slug>` |

Module-level and topic IDs match the screen inventory in [SCREEN_FLOW.md §2](SCREEN_FLOW.md#2-screen-inventory) (`wudu.topic.intro`, `wudu.topic.conditions`, `wudu.topic.obligatory`, `wudu.topic.sunnah`, `wudu.topic.mistakes`, `wudu.topic.comparisons`, `wudu.topic.nullifiers`, `wudu.topic.dua_after`, `salah.topic.intro`, `salah.topic.conditions`, `salah.topic.pillars`, `salah.topic.sunnah`, `salah.topic.prayers`, `salah.topic.qunut`, `salah.topic.mistakes`, `salah.topic.nullifiers`, `salah.topic.sahw`, `times.window.{fajr,dhuhr,asr,maghrib,isha}`).

### 2.2 ID rules

- IDs are **permanent**. Once an ID has been `approved` it is never renamed or reused. To retire one, set `"deprecated": true` and add a `replacedBy` field.
- Slugs are English, `snake_case`, descriptive and neutral, for example `step_03`; no rulings are encoded in IDs.
- An ID is unique across **all** files (the validator builds one global index).
- Asset file names come from their registry ID: `ill.wudu.step_03.main` → `assets/illustrations/wudu/step_03.main.svg`. The registry still stores the path explicitly, so the validator can check it.

---

## 3. Shared types

### 3.1 Notation
Schemas are written in compact JSON-Schema style. `?` marks an optional field. Types: `string`, `int`, `bool`, `ID<T>` (an ID that must resolve to a record of type T), `L10n` (§3.2), `enum:Name` (§4).

### 3.2 `LocalizedText` (L10n)
```jsonc
{ "so": "string", "en": "string", "ar": "string" }
```
- `ar` is the Arabic **explanation** text, which is not the same as the original Arabic religious text (§3.3).
- All three keys are required in `approved` records. In `draft` records a key may hold `<<PENDING_SCHOLAR_INPUT>>`.
- Fallback when displayed: current locale → `en` → `ar` (NFR-L10N-05).

### 3.3 `ArabicText`
The original Arabic text of a supplication, recitation, verse, hadith or legal text.
```jsonc
{
  "text": "string",                  // full tashkil, NFC-normalized
  "isQuran": true,                   // if true → quranRef required, text checked against licensed mushaf source (CI-07)
  "quranRef?": { "surah": 1, "ayahFrom": 1, "ayahTo": 7, "textSource": "src.<mushaf_source>" },
  "transliteration?": "L10n-like {so,en}",   // only if D-05 approved
  "translation": "L10n"               // so/en required; ar optional (tafsir-style gloss)
}
```

### 3.4 `Citation`
```jsonc
{
  "sourceId": "ID<Source>",          // must exist in sources.json
  "volume?": "string",
  "book?": "string",                 // kitab
  "chapter?": "string",              // bab / fasl
  "page?": "string",
  "hadithNumber?": "string",         // numbering scheme given by the Source's edition
  "quote?": "ArabicText",            // optional exact wording from the source
  "grading?": {                      // required when the source is a hadith collection
    "grade": "enum:HadithGrade",
    "gradedBy": "ID<Source> | string",   // scholar/work that gave the grade
    "note?": "L10n"
  },
  "note?": "L10n"
}
```
A citation must contain at least one locator (`page`, `hadithNumber` or `chapter`) in addition to `sourceId`.

### 3.5 `Khilaf` (scholarly difference)
```jsonc
{
  "id": "string",                    // <parentId>.khilaf.<n>
  "summary": "L10n",
  "positions": [
    { "label": "L10n", "holders?": "L10n", "citations": ["Citation"], "isDisplayedPosition": true }
  ],
  "madhhabScope": "enum:KhilafScope"
}
```

### 3.6 `Audience`
`"all" | "male" | "female"`. Records may carry `audience`; a parent may provide versions per audience (D-04). If the user has not chosen, records with `all` are shown, along with a note that the content differs by audience.

---

## 4. Enumerations

All values are fixed in code (`core/content/enums.dart`) **and** in the validator. Which value applies to an item is decided **only** by reviewers.

| Enum | Values | Notes |
|---|---|---|
| `Classification` | `rukn`, `fard`, `shart`, `sunnah_muakkadah`, `sunnah_abad`, `sunnah_hayah`, `sunnah`, `mustahabb`, `adab`, `makruh`, `haram`, `naqid`, `mubtil`, `informational` | `informational` is for intro or explanatory items that carry no ruling. `sunnah_abad`/`sunnah_hayah` are the Shafi'i subtypes of Salah sunnahs (FR-SAL-04). |
| `MistakeVerdict` | `invalidating`, `correctable`, `disliked_only` | Every mistake item must have one (CI-10). |
| `HadithGrade` | `sahih`, `hasan`, `daif`, `mawdu`, `sahih_li_ghayrihi`, `hasan_li_ghayrihi`, `not_applicable` | Fabricated (`mawdu`) narrations may appear only in a "common misconceptions" context, never as evidence. The validator warns. |
| `KhilafScope` | `within_shafii`, `between_madhahib` | |
| `MadhhabPosition` | `mutamad`, `qawl_marjuh`, `ittifaq`, `not_applicable` | Required on ruling items (R-C3). |
| `ReviewStatus` | `draft`, `in_review`, `changes_requested`, `approved`, `rejected`, `deprecated` | §8.1 |
| `SourceKind` | `quran`, `hadith_collection`, `fiqh_text`, `fiqh_commentary`, `adhkar`, `mushaf_text`, `other` | |
| `BlockType` | `paragraph`, `bullet_list`, `arabic`, `comparison_ref`, `illustration_ref`, `segment_timeline`, `note` | Rich content inside items (§6.3). |
| `TimeSegmentKind` | `preferred`, `permissible`, `disliked`, `prohibited`, `informational` | Prayer-time window segments (FR-PT-03); used only where reviewers define them. |

---

## 5. Source registry — `sources.json`

Maintained **only by reviewers**. A citation can only point to a source listed here (R-C2).

```jsonc
{
  "schemaVersion": 1,
  "sources": [
    {
      "id": "src.<slug>",
      "kind": "enum:SourceKind",
      "title": { "ar": "<<PENDING_SCHOLAR_INPUT>>", "en": "<<PENDING_SCHOLAR_INPUT>>", "so": "<<PENDING_SCHOLAR_INPUT>>" },
      "author": "L10n",
      "authorDeathHijri?": "int",
      "edition": {                     // the exact print/digital edition used for page/hadith numbers
        "publisher": "string", "place?": "string", "year?": "string",
        "editor?": "string", "numberingScheme?": "string"
      },
      "madhhab?": "shafii | general",
      "license?": "string",            // required for mushaf_text and any bundled text
      "verification": "Verification"
    }
  ]
}
```

**Candidate source library (for the reviewer to confirm, not citations):** well-known Shafi'i fiqh texts such as *Matn Abi Shuja'* (*al-Ghayah wa al-Taqrib*), *Safinat al-Naja*, al-Nawawi's *Minhaj al-Talibin* and *al-Majmu'*, Ibn al-Naqib's *'Umdat al-Salik*, and *al-Muqaddimah al-Hadramiyyah*; hadith collections (*Sahih al-Bukhari*, *Sahih Muslim*, the *Sunan*); and al-Nawawi's *al-Adhkar*. Which works and editions are used, if any, is entirely the reviewers' decision. Nothing from this list goes into `sources.json` until a reviewer enters it.

---

## 6. Content entities

### 6.1 Module — `{module}/module.json`
```jsonc
{
  "schemaVersion": 1,
  "id": "wudu.module",
  "title": "L10n",
  "intro?": "L10n",
  "icon": "string",                   // asset key under assets/icons/
  "sections": [                       // drives the hub template (SCREEN_FLOW §3.1)
    { "targetId": "wudu.topic.intro", "route": "/wudu/intro", "icon": "string", "subtitle?": "L10n" },
    { "targetId": "wudu.guide.main",  "route": "/wudu/guide/0", "icon": "string" }
  ],
  "releaseGate": {                    // D-13: module shows only when all requiredIds are approved
    "requiredIds": ["ID<any>"]
  }
}
```

### 6.2 Topic — inside `{module}/items.json`
```jsonc
{
  "id": "wudu.topic.nullifiers",
  "type": "topic",
  "title": "L10n",
  "intro?": "L10n",
  "itemIds": ["ID<ContentItem>"],     // ordered
  "verification": "Verification"      // covers title + intro + order
}
```

### 6.3 Content item — `{module}/items.json`
The general religious content unit: a condition, pillar, sunnah, nullifier, mistake, explanatory paragraph or supplication.
```jsonc
{
  "id": "wudu.item.<slug>",
  "type": "item",
  "title": "L10n",
  "classification": "enum:Classification",
  "madhhabPosition": "enum:MadhhabPosition",
  "audience?": "all | male | female",
  "body": [                            // ordered blocks (BlockType)
    { "type": "paragraph", "text": "L10n" },
    { "type": "arabic", "arabic": "ArabicText", "recitationId?": "ID<Recitation>" },
    { "type": "illustration_ref", "illustrationId": "ID<Illustration>" },
    { "type": "comparison_ref", "comparisonId": "ID<Comparison>" },
    { "type": "bullet_list", "items": ["L10n"] },
    { "type": "note", "text": "L10n" }
  ],
  "mistake?": {                        // present only on mistake items
    "verdict": "enum:MistakeVerdict",
    "correction": "L10n"
  },
  "citations": ["Citation"],           // ≥1 unless classification == informational AND reviewer waives (waiver recorded in verification.notes)
  "khilaf?": ["Khilaf"],
  "relatedIds?": ["ID<any>"],
  "deprecated?": false,
  "replacedBy?": "ID<ContentItem>",
  "verification": "Verification"
}
```

### 6.4 Steps, guides and sequences

**Step (template)**: one physical action shown in the Step Viewer. Salah steps are **reusable templates**: the same opening-takbir or prostration step is used in all five prayer sequences.
```jsonc
// wudu/guide.json → "steps": [...]   |   salah/steps.json → "steps": [...]
{
  "id": "salah.step.<slug>",
  "type": "step",
  "title": "L10n",
  "instruction": "L10n",               // FR-LRN-03
  "classification": "enum:Classification",   // FR-LRN-06
  "madhhabPosition": "enum:MadhhabPosition",
  "illustrationId": "ID<Illustration>",      // FR-LRN-01/02 (null allowed only in draft → FR-LRN-15 frame)
  "movementDescription": "L10n",             // spoken alt text for arrows (FR-LRN-02, NFR-A11Y-03)
  "recitationIds?": ["ID<Recitation>"],      // FR-LRN-04/05, audio via recitation
  "audioId?": "ID<Audio>",                   // step-level narration, optional (FR-LRN-10)
  "variants?": {                             // D-04
    "male?":   { "illustrationId?": "ID", "instruction?": "L10n", "movementDescription?": "L10n" },
    "female?": { "illustrationId?": "ID", "instruction?": "L10n", "movementDescription?": "L10n" }
  },
  "citations": ["Citation"],                 // FR-LRN-07
  "khilaf?": ["Khilaf"],                     // FR-LRN-12
  "verification": "Verification"
}
```

**Guide**: an ordered list of steps (the Wudu guide, the Sujud al-Sahw guide).
```jsonc
{ "id": "wudu.guide.main", "type": "guide", "title": "L10n",
  "stepIds": ["ID<Step>"], "verification": "Verification" }
```

**Sequence**: the ordered steps of one prayer, grouped by rak'ah (FR-SAL-06). It references step templates and can add per-occurrence notes, for example "recite aloud here".
```jsonc
// salah/sequences.json
{
  "id": "salah.sequence.fajr",
  "type": "sequence",
  "prayerId": "salah.prayer.fajr",
  "rakahs": [
    {
      "index": 1,
      "entries": [
        { "stepId": "salah.step.<slug>", "occurrenceNote?": "L10n", "recitationIds?": ["ID<Recitation>"] }
      ]
    }
  ],
  "verification": "Verification"
}
```
The Step Viewer flattens the rak'ahs into pages and shows "Rak'ah 1 · Step 3 of 9". The Qunut step (FR-SAL-08) is simply an entry in whichever sequence(s) the reviewers place it. There is **no** prayer-specific logic in Dart.

### 6.5 Recitation — `recitations.json`
```jsonc
{
  "id": "recitation.<slug>",
  "type": "recitation",
  "title": "L10n",
  "arabic": "ArabicText",               // FR-LRN-04
  "recitedAloud?": "L10n",              // guidance text, reviewer-authored
  "audioIds?": ["ID<Audio>"],           // ordered alternatives; first approved is played
  "citations": ["Citation"],
  "verification": "Verification"
}
```

### 6.6 Illustration registry — `illustrations.json`
```jsonc
{
  "schemaVersion": 1,
  "illustrations": [
    {
      "id": "ill.wudu.<slug>.main",
      "path": "assets/illustrations/wudu/<slug>.main.svg",
      "format": "svg | webp",
      "role": "step | comparison_correct | comparison_incorrect | time_phase | decorative",
      "audience": "all | male | female",
      "alt": "L10n",                    // full description incl. arrows (NFR-A11Y-03)
      "mirrorInRtl": false,             // MUST be false for role != decorative (R-T2)
      "aspectRatio": 1.333,
      "artist": "string",
      "license": "string",
      "fileSha256": "string",           // written by tool; changes → verification reset
      "verification": "Verification"
    }
  ]
}
```

**Illustration production spec** (for the illustrator; style to be agreed under D-11):
- Vector SVG (flat, no embedded rasters, no `<text>` elements, so the artwork is language-neutral), 4:3 artboard, safe margin 6 %.
- Movement arrows are drawn **in** the artwork, in one consistent arrow style and colour (`#arrow` token) that has enough contrast on both light and dark card backgrounds (the illustration sits on its own neutral panel).
- Figures follow the agreed modest, stylized style; body side and handedness must be unambiguous; never mirrored.
- Correct/incorrect pairs share camera angle and framing and differ only in the point being taught.
- Deliverables are named after registry IDs. Each one is reviewed by a scholar before `approved`.
- **No placeholder or AI-generated religious illustrations** (CI-08). Until approved art exists, the UI shows the neutral frame (FR-LRN-15), which is a code widget, not an asset.

### 6.7 Comparison — `{module}/comparisons.json`
```jsonc
{
  "id": "wudu.comparison.<slug>",
  "type": "comparison",
  "title": "L10n",
  "correct":   { "illustrationId": "ID<Illustration>", "caption": "L10n" },
  "incorrect": { "illustrationId": "ID<Illustration>", "caption": "L10n" },
  "explanation": "L10n",
  "verdict": "enum:MistakeVerdict",
  "relatedItemId?": "ID<ContentItem>",   // the mistake item it illustrates
  "citations": ["Citation"],
  "verification": "Verification"
}
```

### 6.8 Prayer overview — `salah/items.json` (type `prayer`)
```jsonc
{
  "id": "salah.prayer.fajr",
  "type": "prayer",
  "name": "L10n",
  "rakahCount": "int",                  // reviewer-entered
  "recitationMode": "L10n",             // aloud/silent guidance, reviewer-authored text
  "features": [ "L10n" ],               // e.g. special elements, reviewer-authored
  "sequenceId": "salah.sequence.fajr",
  "timeWindowId": "times.window.fajr",  // cross-link to Prayer Times module
  "citations": ["Citation"],
  "verification": "Verification"
}
```

### 6.9 Prayer-time window — `times/windows.json`
```jsonc
{
  "id": "times.window.asr",
  "type": "window",
  "prayerId": "salah.prayer.asr",
  "title": "L10n",
  "start": { "description": "L10n", "phaseId": "times.phase.<slug>" },
  "end":   { "description": "L10n", "phaseId": "times.phase.<slug>" },
  "segments?": [                        // FR-PT-03, only if reviewers define them
    { "kind": "enum:TimeSegmentKind", "label": "L10n",
      "fromPhaseId": "ID<Phase>", "toPhaseId": "ID<Phase>", "explanation": "L10n" }
  ],
  "citations": ["Citation"],
  "khilaf?": ["Khilaf"],
  "verification": "Verification"
}
```
**Phase**: a natural sign drawn on the day arc (dawn light, sun position, a shadow-length state, sunset, twilight colour).
```jsonc
{ "id": "times.phase.<slug>", "type": "phase", "name": "L10n",
  "description": "L10n", "illustrationId": "ID<Illustration>",
  "arcPosition": 0.0,                   // 0..1 position on the schematic day arc (visual only, not a time)
  "verification": "Verification" }
```
`arcPosition` is only a drawing coordinate. Nothing in the data model represents a clock time (FR-PT-04).

---

## 7. Audio registry — `audio.json`

```jsonc
{
  "schemaVersion": 1,
  "audio": [
    {
      "id": "aud.recitation.<slug>",
      "targetId": "ID<Recitation> | ID<Step>",   // exactly one target (FR-AUD-02)
      "path": "assets/audio/recitations/<slug>.m4a",
      "format": "m4a",                           // AAC-LC mono 48–64 kbps (R-T5)
      "durationMs": "int",
      "reciter": "string",
      "language": "ar | so | en",               // recitations = ar; step narration may be so/en
      "license": "string",
      "fileSha256": "string",
      "verification": "Verification"             // tajwid + licensing review (CI-09)
    }
  ]
}
```
- The audio registry may be **empty** (FR-AUD-05). Content records list `audioIds`, but if none is approved the UI hides the player.
- Mapping rules: `Recitation.audioIds[*].targetId` must equal that recitation's ID, and likewise for steps. The validator checks that the links agree in both directions.
- Folder layout: `assets/audio/recitations/` for Arabic recitations; `assets/audio/steps/{so,en}/` for optional narration.

---

## 8. Content verification workflow

### 8.1 Lifecycle

```mermaid
stateDiagram-v2
    [*] --> draft: author creates record (placeholders allowed)
    draft --> in_review: author submits (no placeholders)
    in_review --> changes_requested: reviewer comments
    changes_requested --> in_review: author revises
    in_review --> approved: approver signs (hash recorded)
    in_review --> rejected
    approved --> in_review: content edited (hash mismatch → automatic)
    approved --> deprecated: retired (replacedBy set)
    rejected --> [*]
    deprecated --> [*]
```

### 8.2 `Verification` record
```jsonc
{
  "status": "enum:ReviewStatus",
  "version": 3,                          // increments on every content change
  "author": "string",                    // who drafted (person, not AI)
  "translators?": { "so": "string", "en": "string" },
  "reviews": [
    { "reviewer": "string", "role": "author_review | translation_review | scholar_approval",
      "date": "YYYY-MM-DD", "decision": "approve | request_changes | reject", "notes?": "string" }
  ],
  "approvedBy?": ["string"],             // ≥ required approvers (D-12) when status == approved
  "approvedAt?": "YYYY-MM-DD",
  "contentHash?": "sha256-hex",          // of canonical record (§8.3) at approval time
  "notes?": "string"
}
```

### 8.3 Content hash
- **Canonical form:** the record with the `verification` key removed, keys sorted, no extra whitespace, strings in Unicode NFC, serialized as UTF-8 JSON. SHA-256 of that.
- For illustrations and audio, the hash covers the canonical record **plus** `fileSha256`, so editing the asset file also resets approval.
- `tool/content_hash.dart --id <id>` prints the hash for the approver to record. `--stamp` writes it in only when invoked with `--approver "<name>"`. The tool never stamps without a named human.
- During validation, if `status == approved` and the hash does not match, it is an **error** in release mode and a warning (shown as "in review") in review mode.

### 8.4 Roles
| Role | Can do |
|---|---|
| Developer | Edit structure, IDs, schema; **cannot** author religious text or set `approved`. |
| Content author (qualified) | Write Arabic, explanation and classification; set `draft` → `in_review`. |
| Translator | Fill `so`/`en` translations; reviewed as part of the record. |
| Scholar approver | Set `approved` and record the hash. Two distinct approvers are recommended (D-12). |

### 8.5 Release content manifest
`tool/validate_content.dart --mode release --write-manifest` generates `assets/content/release_manifest.json`:
```jsonc
{
  "generatedAt": "ISO-8601", "appVersion": "1.0.0+1", "contentMode": "release",
  "items": [ { "id": "string", "version": 3, "contentHash": "sha256" } ],
  "modules": { "wudu.module": "enabled | gated" },
  "signoff": [ { "reviewer": "string", "date": "YYYY-MM-DD", "statement": "string" } ]
}
```
The reviewer sign-off is filled in by hand, and the release checklist (REQUIREMENTS §11.7) requires it. The app reads this manifest at startup to know which modules are enabled.

### 8.6 Runtime gating
- `CONTENT_MODE=release` (default for `--release`): the repository loads only `approved` records with matching hashes; modules whose `releaseGate.requiredIds` are not all approved are marked `gated` ("Coming soon").
- `CONTENT_MODE=review`: everything loads; the UI shows status badges and IDs (REQUIREMENTS §6.1).

---

## 9. Asset and file layout

```
assets/
├── content/
│   ├── manifest.json            # schemaVersion, file list, content version
│   ├── release_manifest.json    # generated (§8.5)
│   ├── home.json                # home cards, ordering
│   ├── about.json               # About text (reviewed statement), licences list
│   ├── sources.json             # §5
│   ├── recitations.json         # §6.5
│   ├── illustrations.json       # §6.6
│   ├── audio.json               # §7
│   ├── wudu/
│   │   ├── module.json          # §6.1
│   │   ├── items.json           # topics + items (§6.2, §6.3)
│   │   ├── guide.json           # steps + wudu.guide.main (§6.4)
│   │   └── comparisons.json     # §6.7
│   ├── salah/
│   │   ├── module.json
│   │   ├── items.json           # topics, items, prayers (§6.8)
│   │   ├── steps.json           # step templates + salah.guide.sahw
│   │   ├── sequences.json       # five prayer sequences
│   │   └── comparisons.json
│   └── times/
│       ├── module.json
│       └── windows.json         # windows + phases (§6.9)
├── illustrations/
│   ├── wudu/                    # steps + correct/incorrect
│   ├── salah/
│   ├── comparisons/             # (optional split if volume grows)
│   └── times/                   # dawn, zawal, shadow states, sunset, twilight, day arc
├── audio/
│   ├── recitations/
│   └── steps/{so,en}/
├── icons/                       # UI/module SVG icons (non-religious-depiction)
└── fonts/
    ├── arabic/                  # Quranic/recitation font + UI Arabic font (OFL)
    └── latin/                   # UI Latin font (OFL)
lib/l10n/
    app_en.arb  app_so.arb  app_ar.arb   # UI strings only
```

`pubspec.yaml` declares each **directory** under `flutter: assets:`, so new files need no pubspec edits. Fonts are declared under `flutter: fonts:` with their licence files kept in `assets/fonts/*/OFL.txt`.

---

## 10. Relationships

```mermaid
erDiagram
    MODULE ||--o{ TOPIC : "sections"
    MODULE ||--o{ GUIDE : "sections"
    TOPIC ||--o{ CONTENT_ITEM : itemIds
    GUIDE ||--o{ STEP : stepIds
    PRAYER ||--|| SEQUENCE : sequenceId
    PRAYER ||--|| TIME_WINDOW : timeWindowId
    SEQUENCE ||--o{ STEP : "rakahs.entries.stepId"
    STEP }o--o{ RECITATION : recitationIds
    CONTENT_ITEM }o--o{ RECITATION : "arabic block"
    STEP }o--|| ILLUSTRATION : illustrationId
    COMPARISON }o--|{ ILLUSTRATION : "correct/incorrect"
    CONTENT_ITEM }o--o| COMPARISON : comparison_ref
    TIME_WINDOW }o--|{ PHASE : "start/end/segments"
    PHASE }o--|| ILLUSTRATION : illustrationId
    RECITATION ||--o{ AUDIO : audioIds
    STEP ||--o| AUDIO : audioId
    CONTENT_ITEM }o--o{ SOURCE : "citations.sourceId"
    STEP }o--o{ SOURCE : "citations.sourceId"
    RECITATION }o--o{ SOURCE : "citations.sourceId"
    TIME_WINDOW }o--o{ SOURCE : "citations.sourceId"
```

Every record type with religious meaning (`topic`, `item`, `step`, `guide`, `sequence`, `prayer`, `recitation`, `comparison`, `window`, `phase`, `source`, `illustration`, `audio`) carries a `verification` block.

At startup the repository also builds **reverse indexes**: source → citing items (FR-REF-02), illustration → users, audio → target.

---

## 11. Validation rules (`tool/validate_content.dart`)

Severity: **E** = error (fails CI and release), **W** = warning. `R` marks rules that are errors only in `--mode release`.

| # | Rule | Sev. |
|---|---|---|
| V01 | Every file parses as JSON and has a `schemaVersion` the app supports. | E |
| V02 | Every record matches its schema (required fields, types, enum values). | E |
| V03 | Every ID matches the §2.1 regex and is globally unique. | E |
| V04 | Every `ID<T>` reference resolves to an existing record of type T. | E |
| V05 | No reference cycles in `relatedIds` chains used for navigation; sequences contain no missing steps. | E |
| V06 | `approved` records: every `L10n` has `so`, `en`, `ar`, none empty. | E |
| V07 | The literal `<<PENDING_SCHOLAR_INPUT>>` appears in no `approved` record **and** in no record reachable from an approved one. | E |
| V08 | `approved` ⇒ `approvedBy.length ≥ requiredApprovers` (D-12), `approvedAt` and `contentHash` present. | E |
| V09 | `approved` ⇒ the recomputed hash equals `contentHash`. | E (R) / W |
| V10 | Every non-informational ruling item has ≥ 1 citation; every citation has a locator; every `sourceId` exists in `sources.json`. | E |
| V11 | A citation to a `hadith_collection` source has `grading`. A `mawdu` grade used as evidence gives a warning. | E / W |
| V12 | `ArabicText.isQuran == true` ⇒ `quranRef` present and the text matches the licensed mushaf data byte for byte after NFC (CI-07). | E |
| V13 | Arabic `text` contains Arabic-script characters only (plus allowed punctuation and Quranic marks); is NFC-normalized; has no Latin letters. | E |
| V14 | Mistake items have `mistake.verdict` and `mistake.correction`. | E |
| V15 | Every illustration and audio `path` exists in the bundle and its SHA-256 equals `fileSha256`. | E |
| V16 | Illustrations with `role != decorative` have `mirrorInRtl == false`. | E |
| V17 | Every audio `targetId` resolves, and the target lists that audio (two-way link). | E |
| V18 | A release-reachable record depends only on `approved` records (illustration, audio, source, recitation). A record with an unapproved dependency is dropped and reported. | E (R) |
| V19 | Modules: if not every `releaseGate.requiredIds` is approved, the module is reported as `gated`. | W |
| V20 | If D-04 is enabled: a step marked as differing by audience has both `male` and `female` variants. | E |
| V21 | No clock-time patterns (e.g. `\d{1,2}:\d{2}`) appear in any `times/*` text (FR-PT-04). | E |
| V22 | Deprecated records have `replacedBy` (or `notes` explaining removal) and are not referenced by non-deprecated records. | E |
| V23 | Unused illustrations, audio or sources (no incoming reference). | W |
| V24 | Asset size: SVG > 300 KB, WebP > 400 KB, or audio > 1.5 MB. | W |

The validator prints a summary table (counts per module and status) and exits non-zero on any error. The same rule set runs as a Dart unit test (`test/content/content_validation_test.dart`) against the real assets.

---

## 12. Dart model mapping

| JSON | Dart (in `lib/core/content/models/`) | Notes |
|---|---|---|
| `LocalizedText` | `final class LocalizedText { String resolve(AppLocale) }` | Fallback chain built in. |
| `ArabicText` | `ArabicText` | |
| `Citation`, `Source` | `Citation`, `Source` | |
| `Verification` | `Verification` + `ReviewStatus` enum | `isReleasable` getter (status + hash match computed at load). |
| Item / Step / … | `sealed class ContentRecord` with subclasses `Topic`, `ContentItem`, `Step`, `Guide`, `Sequence`, `Prayer`, `Recitation`, `Comparison`, `TimeWindow`, `TimePhase` | Pattern matching in the block renderer. |
| Blocks | `sealed class ContentBlock` | One widget per subtype. |
| Registries | `IllustrationAsset`, `AudioAsset` | |

Models are **hand-written immutable classes** with `fromJson` factories that throw a typed `ContentFormatException(id, field)`. Hand-writing avoids `build_runner`/`freezed` code generation for about 15 small classes; this trade-off is recorded in IMPLEMENTATION_ROADMAP §3.

---

## 13. Local preferences schema (`shared_preferences`)

| Key | Type | Default | Used by |
|---|---|---|---|
| `pref.locale` | `String` (`so`/`en`/`ar`) | unset → onboarding | FR-ONB-03, FR-SET-02 |
| `pref.themeMode` | `String` (`system`/`light`/`dark`) | `system` | FR-SET-03 |
| `pref.textScale` | `double` (0.85–1.6) | `1.0` | FR-SET-04 |
| `pref.audience` | `String` (`unset`/`male`/`female`) | `unset` | FR-LRN-13 (D-04) |
| `pref.showTransliteration` | `bool` | `false` | D-05 |
| `pref.showTranslationsInArabic` | `bool` | `false` | D-06 |
| `pref.lastPosition` | `String` JSON `{route, contentId, stepIndex, savedAt}` | unset | FR-HOME-02 |
| `pref.schemaVersion` | `int` | `1` | migrations |

Preferences hold no personal data (NFR-PRIV-01). Unknown or corrupt values reset to their default and log a debug warning.
