# Barosalaada — Requirements Specification

> **Status:** Phase 1 planning document · **Version:** 0.1 · **Date:** 2026-12-07
> **Companion documents:** [SCREEN_FLOW.md](SCREEN_FLOW.md) · [DATA_MODEL.md](DATA_MODEL.md) · [IMPLEMENTATION_ROADMAP.md](IMPLEMENTATION_ROADMAP.md)

Barosalaada ("learn the prayer" in Somali) is an offline Flutter app that teaches Wudu (ablution), Salah (prayer) and the times of the five daily prayers according to the **Shafi'i school** of Islamic jurisprudence, in **Somali, English and Arabic**.

This document says *what* the app must do. It contains **no religious rulings**. Every religious statement in the app will come from the content pipeline described in [DATA_MODEL.md §8](DATA_MODEL.md#8-content-verification-workflow), and will be written and approved by qualified reviewers.

---

## 1. Project audit (existing state)

The directory `D:\salaadapp\barosalaada` was inspected before planning.

### 1.1 What exists

| Item | Finding |
|---|---|
| Project type | Fresh `flutter create` template (counter demo app). No app code yet. |
| Toolchain | Flutter 3.47.7 stable, Dart 3.13.5 (SDK constraint `^3.13.5`). |
| `lib/` | Only `main.dart`, the default counter demo. |
| `test/` | Only `widget_test.dart`, the default counter smoke test. |
| Dependencies | `cupertino_icons` (runtime); `flutter_test`, `flutter_lints ^6.0.0` (dev). |
| Platforms generated | `android/`, `ios/`, `web/`, `windows/`. |
| Android id | `com.example.barosalaada` (namespace and applicationId). |
| iOS display name | `Barosalaada`. |
| Assets / fonts / l10n | None. |
| Version control | **Not a git repository.** `.idea/` and `android/local.properties` are present in the tree. |

### 1.2 Working functionality to preserve

Only the template's build setup works today: the Gradle and Xcode projects, launcher icons and the analyzer config. These will be kept. The counter demo and its test will be **replaced**, not extended.

### 1.3 Issues found

| # | Issue | Severity | Recommendation (phase) |
|---|---|---|---|
| A1 | `com.example.*` application id is rejected by Google Play and is not a real identity. | High | Replace with the owner's reverse-domain id before the first signed build (Phase 2). **Needs the owner's decision (D-01).** |
| A2 | No git repository: no history and no way to roll back. | High | `git init` and a first commit of the clean template (Phase 2). |
| A3 | `web/` and `windows/` platforms are generated but out of scope. They add build surface and plugin-compatibility work. | Medium | Remove them, or leave them unsupported and untested (Phase 2, **D-02**). |
| A4 | `cupertino_icons` is unused. The app will use Material icons and bundled SVGs. | Low | Remove (Phase 2). |
| A5 | `pubspec.yaml` description is "A new Flutter project."; README is the template's. | Low | Rewrite (Phase 2). |
| A6 | Lint set is the basic `flutter_lints`. | Low | Add stricter rules (see §5.6) (Phase 2). |
| A7 | No localization, theme, routing, assets or content pipeline. | — | Expected for a greenfield project; covered by Phases 3–8. |
| A8 | `.idea/` IDE files and `local.properties` would be committed by mistake once git starts. | Low | Check `.gitignore` covers them before the first commit (Phase 2). |

**Conclusion:** this is effectively a **greenfield** project with a working, empty Flutter scaffold. The architecture below is designed from scratch, and the scaffold's build setup is reused.

---

## 2. Scope

### 2.1 In scope

1. Onboarding: splash screen, first-run language selection, home hub.
2. **Wudu module**: introduction, conditions, obligatory acts, sunnah acts, step-by-step guide, common mistakes, correct vs. incorrect illustrations, nullifiers, supplication after Wudu.
3. **Salah module**: introduction, conditions, pillars, sunnah acts, the five prayers (Fajr, Dhuhr, Asr, Maghrib, Isha), step-by-step rak'ah guidance, Arabic recitations and supplications, Qunut where the Shafi'i school prescribes it, common mistakes, nullifiers, Sujud al-Sahw.
4. **Prayer Times module (educational only)**: illustrated explanations of when each of the five prayer times begins and ends, using natural signs: dawn, the sun's position, shadow lengths, sunset and twilight.
5. Islamic References screen, Settings (language, appearance, text size), About.
6. Three languages (Somali, English, Arabic) with full right-to-left (RTL) layout for Arabic.
7. Light and dark themes; adjustable text size.
8. Optional offline audio for recitations and steps, shown only where an authentic recording exists.
9. A content verification workflow and tooling that keep unreviewed religious content out of release builds.

### 2.2 Out of scope (explicitly excluded)

- Backend, cloud sync, remote database, analytics, crash reporting that sends data, ads, accounts, login, registration.
- GPS/location, city schedules, automatic prayer-time calculation, clock-based timetables, adhan alarms or notifications.
- Qibla compass.
- Ghusl, tayammum, wiping over khuffs, Jumu'ah, Eid, Janazah, travel prayers, combining or shortening prayers. These could come in later versions; the data model leaves room for them.
- Comparing the madhhabs, beyond flagging where scholars differ (*khilaf*) within or about a Shafi'i position.
- Web, Windows, macOS and Linux targets (see D-02).
- Any religious content (text, illustration or audio) that has not passed the verification workflow.

---

## 3. Users and personas

| Persona | Description | Key needs |
|---|---|---|
| **New Muslim / beginner** | Learning Wudu and Salah for the first time. | Simple language, large illustrations, step-by-step order, audio for pronunciation. |
| **Child or young learner** (with a parent) | Learning with family guidance. | Clear visuals, a large text option, no distractions. |
| **Somali-speaking learner** | Main audience; may read Arabic script poorly. | Somali first, translation beside every Arabic text, optional transliteration (D-05). |
| **Practising Muslim refreshing knowledge** | Wants to check a pillar, a nullifier or Sujud al-Sahw rules. | Fast lookup, clear classification, sources. |
| **Teacher / imam** | Uses the app to teach. | Trustworthy references, consistent terminology, offline use in class. |
| **Content reviewer (scholar)** | Checks content before release. | Reviewer build that shows review status, IDs and sources (§6.1). |

---

## 4. Functional requirements

Requirement IDs (`FR-…`) are used again in [IMPLEMENTATION_ROADMAP.md](IMPLEMENTATION_ROADMAP.md) and [SCREEN_FLOW.md](SCREEN_FLOW.md).

### 4.1 Onboarding and home

| ID | Requirement |
|---|---|
| FR-ONB-01 | The splash screen shows the app identity while preferences and the content index load. It must not stay up longer than loading needs (target < 1.5 s on a mid-range device). |
| FR-ONB-02 | On first launch, the user must pick Somali, English or Arabic before reaching Home. Each language name is shown in its own script. |
| FR-ONB-03 | The language choice is stored on the device; later launches skip language selection. |
| FR-ONB-04 | The default highlighted option on the language screen comes from the device locale (`so`, `ar`, otherwise `en`). The user still confirms it. |
| FR-HOME-01 | Home shows entry cards for Wudu, Salah and Prayer Times, plus quick links to References and Settings. |
| FR-HOME-02 | Home offers a "continue where you left off" shortcut to the last step guide position stored on the device (no account needed). |

### 4.2 Educational step screens (shared by all practical guides)

Every practical learning step (Wudu steps, rak'ah steps, Sujud al-Sahw steps) must support the following.

| ID | Requirement |
|---|---|
| FR-LRN-01 | A large instructional illustration at the top of the screen. |
| FR-LRN-02 | Directional arrows showing the physical movement. They are drawn into the illustration asset, and a text description of the movement is provided for screen readers. |
| FR-LRN-03 | A clear explanation below the illustration, in the selected language. |
| FR-LRN-04 | Arabic supplications or recitations with full diacritics (*tashkil*), always shown right-to-left in the Arabic recitation font, whatever the UI language. |
| FR-LRN-05 | Somali and English translations of the Arabic text. In Arabic UI mode, the translations can be shown or hidden (D-06). |
| FR-LRN-06 | A religious classification badge (for example obligatory, pillar, sunnah, condition). Values come from the fixed list in [DATA_MODEL.md §4](DATA_MODEL.md#4-enumerations). |
| FR-LRN-07 | Source references that open a reference detail sheet. |
| FR-LRN-08 | Previous and Next buttons; Previous is disabled on the first step and Next becomes "Finish" on the last step. |
| FR-LRN-09 | A step progress indicator ("Step 3 of 8" plus a visual bar or dots). |
| FR-LRN-10 | An optional audio play/pause control, shown **only** when an approved recording exists for that step or recitation. |
| FR-LRN-11 | Swiping horizontally between steps, following the reading direction (in RTL, swiping left goes back). |
| FR-LRN-12 | A "scholarly difference" note shown when an item has `khilaf` entries. |
| FR-LRN-13 | Where the content defines different versions for men and women (D-04), the version shown follows the user's setting. |
| FR-LRN-14 | Illustrations are **never mirrored** in RTL mode: a right hand stays a right hand. Navigation chevrons and layout **do** mirror. |
| FR-LRN-15 | While an approved illustration is missing, a neutral "Illustration in preparation" frame is shown. It contains no human figure and no depiction of any act of worship. |

### 4.3 Wudu module

| ID | Screen / feature |
|---|---|
| FR-WUD-01 | Introduction to Wudu |
| FR-WUD-02 | Conditions of Wudu (*shurut*) |
| FR-WUD-03 | Obligatory acts (*fara'id*) |
| FR-WUD-04 | Sunnah acts |
| FR-WUD-05 | Step-by-step Wudu guide (uses FR-LRN-01…15) |
| FR-WUD-06 | Common mistakes, each marked **invalidating** or **correctable** |
| FR-WUD-07 | Correct vs. incorrect illustration comparisons |
| FR-WUD-08 | Nullifiers of Wudu (*nawaqid*) |
| FR-WUD-09 | Supplication after Wudu (Arabic, translations, optional audio) |

### 4.4 Salah module

| ID | Screen / feature |
|---|---|
| FR-SAL-01 | Introduction to Salah |
| FR-SAL-02 | Conditions of Salah (*shurut*) |
| FR-SAL-03 | Pillars of Salah (*arkan*) |
| FR-SAL-04 | Sunnah acts. The data model can tell apart the Shafi'i subtypes *ab'ad* (whose omission is made up with Sujud al-Sahw) and *hay'at*, subject to reviewer confirmation. |
| FR-SAL-05 | Prayer list: Fajr, Dhuhr, Asr, Maghrib, Isha, with each prayer's overview (number of rak'ahs, whether recitation is aloud or silent, special features) |
| FR-SAL-06 | Step-by-step rak'ah guide for each prayer, built from shared step templates (see DATA_MODEL §6.4) |
| FR-SAL-07 | Arabic recitations and supplications library (every recitation used in the guides, browsable on its own) |
| FR-SAL-08 | Qunut, placed in the prayer sequence(s) where the reviewed Shafi'i content prescribes it, with its own detail screen |
| FR-SAL-09 | Common prayer mistakes, marked **invalidating** or **correctable** |
| FR-SAL-10 | Nullifiers of Salah (*mubtilat*) |
| FR-SAL-11 | Sujud al-Sahw: when it applies, how to perform it, step guide |

### 4.5 Prayer Times module (educational)

| ID | Requirement |
|---|---|
| FR-PT-01 | An overview screen of the five prayer windows on a single illustrated "day arc" (sky from night to night). |
| FR-PT-02 | One detail screen per prayer, explaining the **start** and **end** of its time with illustrations of the natural sign involved (dawn light, the sun's height, shadow length relative to an object, sunset, twilight colour). |
| FR-PT-03 | Where reviewed content separates preferred, permissible or disliked parts of a time window, the screen shows them as labelled segments. |
| FR-PT-04 | **No** clock times, GPS, calculations, city lists or notifications anywhere in the app. |
| FR-PT-05 | A visible note that the module teaches the signs, and that users should follow a trusted local timetable or mosque for the actual times. Wording to be approved by reviewers. |

### 4.6 References, settings, about

| ID | Requirement |
|---|---|
| FR-REF-01 | The Islamic References screen lists every source used in **approved** content (title, author, edition) and can be searched or filtered. |
| FR-REF-02 | Each source shows which content items cite it, and links back to them. |
| FR-REF-03 | A reference detail sheet (opened from any step) shows the exact citation: source, volume, chapter, page and/or hadith number, and the grading where it applies. |
| FR-SET-01 | Settings hub with Language, Appearance, Text size and About entries. |
| FR-SET-02 | Language settings: switch between Somali, English and Arabic at once, without restarting; the layout direction updates. |
| FR-SET-03 | Appearance: Light, Dark, or Follow system (default). |
| FR-SET-04 | Text size: at least 5 steps (for example 85 %–160 %), with a live preview that includes Arabic text. This combines with the OS text-scale setting up to a safe maximum. |
| FR-SET-05 | Optional settings, depending on D-04 to D-06: men's/women's guidance version, show transliteration, show translations in Arabic mode. |
| FR-SET-06 | All settings stay on the device between launches. |
| FR-ABT-01 | About: app purpose, the madhhab followed, version number, the content review statement (who reviewed it, as approved for publication), licences (fonts, Quran text source, audio, open-source packages via `showLicensePage`), and a privacy statement ("no data leaves your device"). |

### 4.7 Audio

| ID | Requirement |
|---|---|
| FR-AUD-01 | Audio files are bundled with the app and play fully offline. |
| FR-AUD-02 | Each recording is linked to exactly one recitation ID or step ID through the audio registry (DATA_MODEL §7). |
| FR-AUD-03 | A recording plays only if its own review status is `approved`. Otherwise its controls are hidden. |
| FR-AUD-04 | Only one audio plays at a time; audio stops when the user leaves the screen or the app goes to the background. |
| FR-AUD-05 | The app works fully with **zero** audio files bundled. |

---

## 5. Non-functional requirements

### 5.1 Offline and privacy

| ID | Requirement |
|---|---|
| NFR-OFF-01 | Every feature works in airplane mode from first launch. No network calls at runtime. |
| NFR-OFF-02 | The Android manifest declares **no** `INTERNET` permission in release builds (debug builds keep it for tooling). |
| NFR-PRIV-01 | No personal data is collected. Only UI preferences and the last-viewed step are stored on the device (`shared_preferences`). |
| NFR-PRIV-02 | Fonts are bundled. No runtime font downloads (for example, the `google_fonts` package with network fetching is not allowed). |

### 5.2 Localization and RTL

| ID | Requirement |
|---|---|
| NFR-L10N-01 | All UI text comes from ARB files (`so`, `en`, `ar`). No hard-coded user-facing text. |
| NFR-L10N-02 | All religious content strings are stored per locale in the content JSON (DATA_MODEL §3.2). |
| NFR-L10N-03 | Arabic switches the entire layout to RTL through `Directionality`. Layout uses direction-aware APIs only (`EdgeInsetsDirectional`, `AlignmentDirectional`, `start`/`end`). |
| NFR-L10N-04 | Somali (`so`) gets working Material/Cupertino widget localizations. If the Flutter SDK has no Somali delegate, a fallback delegate supplies English widget strings (R-T1). |
| NFR-L10N-05 | A missing translation falls back in this order: selected locale → English → Arabic original. A debug warning is logged, and the validator fails release builds that have missing approved strings. |
| NFR-L10N-06 | Numbers in the UI use the locale's digits only where reviewers agree (D-07); step counts default to Western digits. |

### 5.3 Accessibility

| ID | Requirement |
|---|---|
| NFR-A11Y-01 | Meets WCAG 2.1 AA colour contrast (4.5:1 body text, 3:1 large text and icons) in both themes. |
| NFR-A11Y-02 | Every interactive element has a touch target of at least 48×48 dp. |
| NFR-A11Y-03 | Every illustration has a localized description (alt text) that includes the movement arrows; decorative images are excluded from the semantics tree. |
| NFR-A11Y-04 | Layouts stay usable at 200 % combined text scale without clipping. Content scrolls instead of overflowing. |
| NFR-A11Y-05 | Classification is shown with text and an icon, not colour alone. |
| NFR-A11Y-06 | TalkBack and VoiceOver read Arabic text with the Arabic locale (`Semantics` / `TextSpan.locale`). |
| NFR-A11Y-07 | Animations respect the OS "reduce motion" setting (`MediaQuery.disableAnimations`). |

### 5.4 Performance and size

| ID | Requirement |
|---|---|
| NFR-PERF-01 | Cold start to an interactive Home in < 2.0 s on a reference mid-range Android device (D-08). |
| NFR-PERF-02 | 60 fps scrolling and step transitions; no frame over 16 ms in profile mode on the reference device in the step viewer. |
| NFR-PERF-03 | Content JSON is parsed once per session and cached. Files > 100 KB are parsed off the UI isolate. |
| NFR-PERF-04 | Illustrations are SVG where possible; raster images are WebP sized for about 3× density, at most 1440 px on the long edge. |
| NFR-PERF-05 | Release APK per ABI (split by ABI) < 40 MB without audio. Audio budget is tracked separately (R-T5). |

### 5.5 Platform support

| ID | Requirement |
|---|---|
| NFR-PLAT-01 | Android: Flutter's default `minSdk` for SDK 3.47 (confirm in Phase 2); target the latest API that Play requires. |
| NFR-PLAT-02 | iOS: Flutter 3.47's minimum deployment target (confirm in Phase 2). |
| NFR-PLAT-03 | Phones in portrait are the main target. Landscape and tablets are supported with responsive layouts (SCREEN_FLOW §6). |

### 5.6 Maintainability and quality

| ID | Requirement |
|---|---|
| NFR-MNT-01 | Feature-first folder structure (IMPLEMENTATION_ROADMAP §2). |
| NFR-MNT-02 | `flutter analyze` reports zero issues, with the stricter lint set: `flutter_lints` plus rules such as `prefer_const_constructors`, `require_trailing_commas`, `avoid_print`, `always_declare_return_types`, `prefer_single_quotes`, `directives_ordering`, `unawaited_futures`. |
| NFR-MNT-03 | Few dependencies; every package is justified in IMPLEMENTATION_ROADMAP §3. |
| NFR-MNT-04 | Content can be added or changed by editing JSON and assets only, with no Dart changes for new items of an existing type. |
| NFR-TEST-01 | Unit tests ≥ 80 % line coverage for `core/` and the data layer. Widget tests cover every reusable component. Golden tests cover 3 locales × 2 themes for key screens. Integration tests cover the main user journeys. |
| NFR-TEST-02 | The content validator (`tool/validate_content.dart`) runs in CI and before every release build, and must pass. |

---

## 6. Religious content integrity requirements

| ID | Requirement |
|---|---|
| CI-01 | All religious content follows the Shafi'i school. Where reliable Shafi'i authorities differ, the difference is recorded (`khilaf`) and the position shown is the one the reviewer chose (normally the *mu'tamad*, the relied-upon position of the school). |
| CI-02 | Every religious content item has a unique, stable content ID, its original Arabic text where one exists, at least one source citation, a jurisprudential classification and a verification record (DATA_MODEL §8). |
| CI-03 | Citations must be specific: source title, plus volume, chapter, page and/or hadith number, plus the edition. Hadith citations include an authenticity grading and who graded it. |
| CI-04 | **No fabricated references.** Developers and AI tools never write citations, Arabic religious text, translations of religious text, classifications or gradings. They only build the system that holds them. Placeholder fields use the literal marker `<<PENDING_SCHOLAR_INPUT>>`, and the validator rejects that marker in any approved item. |
| CI-05 | **Nothing unreviewed is marked verified.** Only a named, qualified reviewer can set status `approved`, and the record includes a content hash. If the content changes after approval, the hash no longer matches and the validator puts the item back to `in_review`. |
| CI-06 | Release builds include and show **only** items whose verification status is `approved`, along with all items they depend on (illustration, audio, sources). |
| CI-07 | Quranic text comes from an authenticated digital mushaf source whose licence allows bundling (D-09). It is never retyped by hand. |
| CI-08 | Illustrations of acts of worship may be drawn by a human illustrator **or generated with AI** (owner decision 2026-12-07, replacing the earlier human-only rule). Every illustration, whatever its source, is checked visually, reviewed by a scholar for correctness and modesty, and marked approved in the illustration registry before it ships. Unapproved drafts (AI or human) are kept outside the app's asset folders and are never bundled or shown in release builds. |
| CI-09 | Audio recordings are made by a qualified reciter, reviewed for correct pronunciation (*tajwid*), and cleared for licensing before they ship. |
| CI-10 | The app clearly tells apart: obligatory acts, sunnah acts, conditions, nullifiers, invalidating mistakes, correctable mistakes, and scholarly differences (visual system in SCREEN_FLOW §5). |
| CI-11 | The About screen states the madhhab, the review process and the reviewers (with their consent), and gives a way to report errors that needs no backend, such as an email address shown as text (D-10). |

### 6.1 Reviewer build

A separate build mode (`--dart-define=CONTENT_MODE=review`) shows **all** content, including drafts, with status badges, content IDs and full verification metadata, so reviewers can check items on a real device. It must never be uploaded to a store. The CI release script fails if `CONTENT_MODE` is not `release`.

---

## 7. Constraints

1. Flutter and Dart only; Android and iOS only.
2. No backend, external database, authentication or registration.
3. Content is local JSON and bundled assets only.
4. No GPS, location, timetables or prayer-time calculation.
5. No religious content is written by the development team or by AI. The team builds the containers and the pipeline only.
6. Phase-gated delivery: each phase starts only after explicit approval from the owner.

---

## 8. Assumptions

| ID | Assumption |
|---|---|
| AS-01 | The owner will find one or more qualified Shafi'i scholars to write and approve the content, and Somali and English translators. |
| AS-02 | A professional illustrator will produce the illustrations to the spec in DATA_MODEL §6.6. |
| AS-03 | Somali is written in the standard Latin orthography (*Far Soomaali*). |
| AS-04 | The app name stays "Barosalaada" (D-03). |
| AS-05 | Content volume is moderate: a few hundred content items, 100–200 illustrations, and up to about 60 audio clips. This fits in bundled JSON with no database. |
| AS-06 | Phone-first design. Tablets are supported but not specially optimized beyond responsive layout. |

---

## 9. Unresolved decisions (need the owner's input)

| ID | Decision | Options / recommendation | Needed by |
|---|---|---|---|
| D-01 | Application id / bundle id | Owner's reverse domain, e.g. `so.<org>.barosalaada` | Phase 2 |
| D-02 | Keep `web/` and `windows/` folders? | **Recommend remove** (out of scope) | Phase 2 |
| D-03 | Final app name and store name in each language | "Barosalaada" / "Learn Salah" / "تعلّم الصلاة"? | Phase 5 |
| D-04 | Separate guidance for men and women (posture, voice, *awrah*)? | **Recommend yes.** The data model supports it (`audience`). Affects illustration count about ×1.5. | Phase 6 (model), Phase 9 (content) |
| D-05 | Show Latin transliteration of Arabic recitations? | Recommend optional, off by default, if reviewers approve a transliteration standard | Phase 7 |
| D-06 | Show translations in Arabic UI mode? | Recommend a toggle, default off | Phase 7 |
| D-07 | Eastern Arabic digits (٠١٢) in Arabic mode? | Recommend Western digits throughout for consistency | Phase 4 |
| D-08 | Reference low and mid-range test devices | Owner to name the devices common among target users | Phase 14 |
| D-09 | Quran text source and licence (e.g. Tanzil, King Fahd Complex) | Reviewer and owner pick; licence checked | Phase 8 |
| D-10 | Error-report channel (email shown as text, no network) | Owner supplies the address | Phase 14 |
| D-11 | Illustration style (faceless stylized figures, modest dress, skin tone) | Reviewer and illustrator agree a style guide | Phase 7 (before commissioning) |
| D-12 | Who are the approving reviewers, and does one approval suffice or are two needed? | **Recommend two:** a content author plus an independent approver | Phase 8 |
| D-13 | Release gating: hide unapproved *items*, or hide whole *modules* until complete? | **Recommend hiding a module** until every one of its required items is approved, so no module ships half-done | Phase 8 |

---

## 10. Risks

### 10.1 Technical risks

| ID | Risk | Impact | Mitigation |
|---|---|---|---|
| R-T1 | Flutter may not ship Material localizations for Somali (`so`), so widgets would throw or show the wrong language. | High | Phase 4 test: if the delegate is missing, register a fallback `LocalizationsDelegate<MaterialLocalizations>`/`Cupertino…` that loads English strings for `so`. |
| R-T2 | Illustrations mirrored by mistake in RTL (for example by `Transform` or auto-mirrored icons) would teach the wrong hand or side. | High | Illustration widget never mirrors; golden tests in RTL; `mirrorInRtl: false` checked by the validator for all `illustration` assets. |
| R-T3 | Arabic diacritics rendered wrong (stacked marks clipped, wrong font fallback). | High | Bundle a proven Arabic font with full mark support; set a generous `height`; golden tests at all text scales; reviewer sign-off on screenshots. |
| R-T4 | Text scaling at 200 % breaks step layouts. | Medium | Scrollable layouts, illustrations that limit their own height, tests at 200 %. |
| R-T5 | Bundled audio makes the app large. | Medium | AAC/Opus mono at about 48–64 kbps; a size budget; Android App Bundle; on-demand asset packs only as a last resort, and only if they keep working offline. |
| R-T6 | `just_audio` plugin or platform updates break playback. | Low | Audio is optional (FR-AUD-05); the service is behind an interface, so the package can be replaced. |
| R-T7 | Errors in hand-written JSON (broken IDs, missing translations). | Medium | Strict validator plus unit tests; CI gate. |
| R-T8 | New Dart language features in the template (dot shorthands, e.g. `.fromSeed`) tie the code to Dart ≥ 3.10. | Low | Keep the SDK floor at `^3.13.5`; document the toolchain version. |

### 10.2 Religious content risks

| ID | Risk | Impact | Mitigation |
|---|---|---|---|
| R-C1 | Content shipped without scholar approval, or with errors. | **Critical** | CI-05/06 gating, two-person approval (D-12), content hash, release-build check. |
| R-C2 | Made-up or inaccurate citations (including AI-generated ones). | **Critical** | CI-04: citations are entered only by reviewers; the validator checks that each source ID exists in the reviewer-maintained source registry. |
| R-C3 | Mixing in non-Shafi'i positions, or presenting a weak position as the school's relied-upon view. | High | `madhhabPosition` field plus reviewer attestation; `khilaf` notes. |
| R-C4 | Translation drift: Somali or English meaning differs from the Arabic. | High | Translations are part of the hashed, approved content; a translator and a reviewer both sign. |
| R-C5 | Illustrations show a posture or movement wrongly, or immodestly. | High | CI-08; a style guide (D-11); per-illustration approval; correct-vs-incorrect pairs reviewed together. |
| R-C6 | Quranic text corrupted by encoding or font problems. | **Critical** | CI-07; byte-level comparison against the licensed source during validation; render check. |
| R-C7 | Users take the Prayer Times module as a timetable. | Medium | FR-PT-04/05; no clock times anywhere. |
| R-C8 | Men's and women's differences left out or merged into one version (if D-04 = yes). | Medium | `audience` field; the validator requires both versions where the item is marked as differing. |
| R-C9 | Reviewers are not available, which blocks release. | High | The engineering phases do not wait on content; the module-level gate (D-13) allows staged releases. |

---

## 11. Acceptance criteria (release 1.0)

The app is accepted for release when **all** of the following are true.

1. **Functional:** every FR in §4 is implemented and covered by at least one automated test or a documented manual test case.
2. **Offline:** a full walkthrough of every screen in airplane mode on a freshly installed build passes; the release manifest has no `INTERNET` permission.
3. **Languages:** every screen is checked in so/en/ar; Arabic is fully RTL; no missing-translation warnings; the Somali widget-localization fallback works.
4. **Themes and text:** every screen passes contrast checks in light and dark; usable at 85 % and 200 % text scale.
5. **Accessibility:** a TalkBack and VoiceOver pass of the main journeys succeeds; all illustrations have alt text.
6. **Content integrity:** `validate_content --mode release` passes with zero errors; 100 % of shipped content items, illustrations and audio are `approved` with matching hashes; no `<<PENDING_SCHOLAR_INPUT>>` markers are reachable.
7. **Review sign-off:** the named reviewer(s) have signed the release content manifest (DATA_MODEL §8.5).
8. **Quality:** `flutter analyze` is clean; all tests pass; coverage targets met (NFR-TEST-01).
9. **Performance:** NFR-PERF-01, 02 and 05 are met on the reference devices.
10. **Store readiness:** real application id; signing configured; privacy policy stating that no data is collected; licences listed.
