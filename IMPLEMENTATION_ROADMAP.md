# Barosalaada — Implementation Roadmap

> **Status:** Phase 1 planning document · **Version:** 0.1 · **Date:** 2026-12-07
> **Companion documents:** [REQUIREMENTS.md](REQUIREMENTS.md) · [SCREEN_FLOW.md](SCREEN_FLOW.md) · [DATA_MODEL.md](DATA_MODEL.md)

This document sets out the technical architecture, the choice of each dependency, and a 15-phase delivery plan. **Each phase starts only after explicit approval from the owner** (REQUIREMENTS §7.6).

---

## 1. Architecture overview

```mermaid
flowchart LR
    subgraph Presentation["features/*/presentation"]
        Screens --> Widgets[core/widgets + features/learning]
    end
    subgraph Application["features/*/application (Riverpod providers)"]
        Providers
    end
    subgraph Data["core/content + core/prefs + core/audio"]
        Repo[ContentRepository]
        Loader[AssetContentLoader]
        Prefs[PreferencesService]
        Audio[AudioService]
    end
    Assets[(assets/content/*.json\nillustrations · audio · fonts)]
    SP[(shared_preferences)]

    Screens --> Providers
    Providers --> Repo
    Providers --> Prefs
    Providers --> Audio
    Repo --> Loader --> Assets
    Prefs --> SP
    Audio --> Assets
```

- **Feature-first** structure: each module owns its screens and providers; shared content models and services live in `core/`.
- **One-way data flow:** JSON → loader → repository (parses, validates, gates, caches) → providers → widgets. Widgets never touch `rootBundle` or `SharedPreferences` directly.
- **Content-driven UI:** screens render whatever records the repository returns, using the templates in SCREEN_FLOW §3. Adding content needs no Dart changes (NFR-MNT-04).

## 2. Folder structure

```
lib/
├── main.dart                         # runApp(ProviderScope(child: BarosalaadaApp()))
├── app/
│   ├── app.dart                      # MaterialApp.router, theme, locale, textScaler builder
│   ├── bootstrap.dart                # init prefs, error handlers, content preload
│   └── router/
│       ├── app_router.dart           # GoRouter + StatefulShellRoute + redirects
│       └── routes.dart               # path constants (SCREEN_FLOW §2)
├── core/
│   ├── config/content_mode.dart      # CONTENT_MODE dart-define (release|review)
│   ├── content/
│   │   ├── models/                   # DATA_MODEL §12 classes
│   │   ├── enums.dart                # DATA_MODEL §4
│   │   ├── asset_content_loader.dart
│   │   ├── content_repository.dart   # index, gating, reverse indexes
│   │   ├── content_hash.dart         # shared with tool/
│   │   └── content_providers.dart
│   ├── prefs/                        # PreferencesService + providers (DATA_MODEL §13)
│   ├── audio/                        # AudioService interface + just_audio impl
│   ├── l10n/                         # generated AppLocalizations + Somali fallback delegates
│   ├── theme/                        # tokens, ColorSchemes, typography, classification colours
│   ├── errors/                       # Failure types, ErrorView, logging
│   └── widgets/                      # design-system widgets (AppScaffold, SectionCard, …)
├── features/
│   ├── onboarding/{presentation,application}/   # S01, S02
│   ├── home/                                    # S03
│   ├── learning/                                # shared educational components:
│   │   └── presentation/  step_viewer/, illustration_view.dart, arabic_text_block.dart,
│   │                      classification_badge.dart, reference_chips.dart, reference_sheet.dart,
│   │                      khilaf_note.dart, comparison_view.dart, block_renderer.dart,
│   │                      audio_button.dart, step_progress.dart, pending_illustration_frame.dart
│   ├── wudu/                                    # W00–W09
│   ├── salah/                                   # P00–P11
│   ├── prayer_times/                            # T00–T05 (day-arc painter)
│   ├── references/                              # R01, R01a
│   └── settings/                                # X01–X06 (About included)
└── l10n/ app_en.arb, app_so.arb, app_ar.arb     # gen-l10n input (l10n.yaml)
tool/
├── validate_content.dart             # DATA_MODEL §11
└── content_hash.dart                 # DATA_MODEL §8.3
test/                                  # mirrors lib/; plus test/content/, test/golden/
integration_test/                      # journeys J1–J7
assets/                                # DATA_MODEL §9
```

## 3. Dependencies

Every package must justify itself (NFR-MNT-03). Packages are added in the phase where they are first needed.

| Package | Purpose | Why this one / why it is necessary | Phase |
|---|---|---|---|
| `flutter_localizations` (SDK) | Material/Cupertino localizations, RTL | Required for `ar` and for locale-aware widgets. | 4 |
| `intl` | Required by gen-l10n; plurals, numbers | Officially paired with `flutter gen-l10n`. | 4 |
| `flutter_riverpod` | State management and dependency injection | Compile-safe providers, easy overrides in tests (fake repository and prefs), no `BuildContext` needed in services. Used **without** code generation (`riverpod_generator` left out) to avoid `build_runner`. | 2 |
| `go_router` | Declarative routing | Official Flutter package; `StatefulShellRoute` for per-tab stacks; `redirect` for onboarding; path-based "continue" restore. | 5 |
| `shared_preferences` | Store a few UI preferences on the device | Simplest key-value store for about 8 keys; no database needed (DATA_MODEL §13). | 2 |
| `flutter_svg` | Render vector illustrations and icons | Crisp at any size and density; small asset size (NFR-PERF-04). | 7 |
| `just_audio` | Offline playback of bundled audio | Mature, supports asset sources, gapless and seeking; the iOS and Android backends are well maintained. Hidden behind the `AudioService` interface (R-T6). | 13 |
| `package_info_plus` | App version on the About screen | Avoids hard-coding the version. *Optional*: can be replaced with a `--dart-define`. | 14 |
| `crypto` | SHA-256 for content and file hashes | Used by `tool/` and by the runtime hash check (DATA_MODEL §8.3). Official Dart team package. | 6 |

**Dev dependencies:** `flutter_test`, `integration_test` (SDK), `flutter_lints`, `mocktail` (simple fakes, no codegen).

**Deliberately not used**

| Package | Reason |
|---|---|
| `cupertino_icons` | Unused (audit A4). |
| `google_fonts` | Downloads fonts at runtime (NFR-PRIV-02). Fonts are bundled instead. |
| `freezed`, `json_serializable`, `build_runner` | About 15 small models do not justify codegen. Hand-written `fromJson` keeps the build simple. Can be reconsidered if models grow past about 40. |
| `hive`, `isar`, `sqflite`, `drift` | No database needed; content is read-only JSON (REQUIREMENTS §7.2). |
| `bloc`, `provider`, `get` | One state-management approach only (Riverpod). |
| `geolocator`, `adhan` and other prayer-time calculators | Out of scope (FR-PT-04). |
| `audioplayers` | `just_audio` chosen; never both. |
| `flutter_screenutil` and similar | Responsive layout uses `LayoutBuilder` and breakpoints (SCREEN_FLOW §6), and respects accessibility text scaling. |
| Any analytics or crash SDK | Breaks NFR-OFF-01 and NFR-PRIV-01. |

## 4. Cross-cutting design

### 4.1 State management (Riverpod)
- `contentRepositoryProvider` (a `FutureProvider` that loads and caches everything once), with derived `Provider.family` lookups by ID such as `topicProvider(id)` and `sequenceProvider(id)`.
- `preferencesProvider` (a `NotifierProvider` around `PreferencesService`) exposes locale, theme mode, text scale and learning options. `MaterialApp` watches it, so changes apply at once without restarting (FR-SET-02).
- `stepViewerControllerProvider.family(guideId)`: the current index; writes `pref.lastPosition` (debounced).
- `audioControllerProvider`: a single active player (FR-AUD-04), disposed when the screen closes, paused on `AppLifecycleState.paused`.

### 4.2 Localization
- `l10n.yaml` → `flutter gen-l10n` → `AppLocalizations`; ARB keys in English camelCase; `app_en.arb` is the template, with descriptions for translators.
- `supportedLocales: [so, en, ar]`.
- **Somali fallback (R-T1):** in Phase 4, check whether `GlobalMaterialLocalizations.delegate.isSupported(Locale('so'))` is true. If it is false, add `SoMaterialLocalizationsDelegate`, `SoCupertinoLocalizationsDelegate` and a widgets delegate that load the English implementations for `so`, so the app works while UI strings come from our own ARB.
- Content strings are resolved through `LocalizedText.resolve(locale)` (DATA_MODEL §3.2).

### 4.3 Theme and typography
- Material 3 `ColorScheme` built from a brand seed colour, with light and dark versions; a `ThemeExtension<ClassificationColors>` for the badge tokens in SCREEN_FLOW §5; contrast checked by a unit test that computes WCAG ratios.
- **Fonts (bundled, OFL-licensed, D-09/R-T3):** the Arabic recitation font is a Naskh face with complete Quranic mark coverage (candidates: *Amiri Quran*, *Scheherazade New*, *KFGQPC Uthmanic Hafs* if its licence allows); the Arabic UI font is *Noto Naskh Arabic* or *Noto Sans Arabic*; the Latin UI font is *Noto Sans* (it covers Somali Latin fully). The final choice is made in Phase 3 after the reviewer checks rendered samples.
- Arabic blocks use a larger base size (about 1.35× body) and a line height of about 1.9, so stacked diacritics are never clipped.
- Text size: `MaterialApp.builder` applies `MediaQuery.textScalerOf(context).clamp(...)` multiplied by the user's scale (SCREEN_FLOW §6).

### 4.4 Content loading and error handling
- `AssetContentLoader` reads `manifest.json`, then each listed file. Files over 100 KB are decoded with `compute()` (NFR-PERF-03).
- `ContentRepository` builds a global ID index, resolves references, applies `CONTENT_MODE` gating (DATA_MODEL §8.6), checks hashes in release mode, and builds the reverse indexes.
- Errors are typed: `ContentFormatException`, `MissingReferenceException`, `AssetMissingException` → `Failure` → `ErrorView` (SCREEN_FLOW §4.1). `FlutterError.onError` and `PlatformDispatcher.onError` log locally in debug and show a friendly fallback in release. Nothing is sent anywhere.

### 4.5 Offline audio
- `AudioService` interface: `play(AudioAsset)`, `pause()`, `stop()`, and a `positionStream`. The `JustAudioService` implementation uses `AudioSource.asset`.
- The UI asks `audioForTarget(id)` and gets the first `approved` asset or `null`. The button is hidden when it is `null` (FR-AUD-03/05).
- A size budget is tracked in CI (R-T5).

### 4.6 Responsive layout and accessibility
- Breakpoints from SCREEN_FLOW §6 in `core/widgets/responsive.dart`.
- `Semantics` on illustrations (alt text from the registry), on badges (label text), on step progress ("Step 3 of 8"), and on Arabic text with `locale: ar` (NFR-A11Y-06).
- `MediaQuery.disableAnimations` respected in the `PageView` and other transitions (NFR-A11Y-07).

### 4.7 Performance
- `const` widgets everywhere; illustrations use `SvgPicture.asset` with precaching of the next and previous step; the `PageView` keeps only nearby pages alive.
- No work at startup beyond loading prefs and the content manifest. Module files are loaded on first use if total content grows past about 1 MB; up to that size, eager load and cache.

### 4.8 Testing strategy

| Layer | Tooling | What |
|---|---|---|
| Unit | `flutter_test`, `mocktail` | Models `fromJson` (valid, invalid and edge cases), `LocalizedText` fallback, hash canonicalization, repository gating, prefs persistence, router redirects. |
| Content | `test/content/` | All DATA_MODEL §11 rules against **real** assets in review mode, plus synthetic fixtures for every rule failing. |
| Widget | `flutter_test` | Every `features/learning` component; Step Viewer navigation, swipe and RTL; settings updating the app live. |
| Golden | `matchesGoldenFile` (bundled fonts loaded in the test) | Key screens × {so, en, ar} × {light, dark} × {1.0, 2.0 text scale}. These verify unmirrored illustrations in RTL (R-T2) and diacritic rendering (R-T3). Synthetic, non-religious fixture content is used. |
| Integration | `integration_test` | Journeys J1–J7 from SCREEN_FLOW §4 on an emulator and a simulator. |
| Static | `flutter analyze`, `dart format --set-exit-if-changed` | Zero issues (NFR-MNT-02). |

CI is local-first (a `tool/ci.ps1` / `tool/ci.sh` script running format → analyze → validate content → test). It can be moved to GitHub Actions later if a remote repository is created.

> **Test fixtures:** tests use **synthetic content** with neutral words such as "Fixture step A". Real religious content is never written into test fixtures (CI-04).

---

## 5. Phase plan (15 phases)

Legend: **Deps** = phases that must be complete first. Every phase ends with **owner approval** before the next one starts.

### Phase 1: Project audit and architecture planning ✅ *(this phase)*
- **Deliverables:** REQUIREMENTS.md, SCREEN_FLOW.md, DATA_MODEL.md, IMPLEMENTATION_ROADMAP.md.
- **Testing:** the documents were cross-checked for consistency.
- **Done when:** the owner approves the documents and answers the decisions needed for Phase 2 (D-01, D-02).

### Phase 2: Project foundation and cleanup
- **Deps:** 1 · **Reqs:** audit A1–A8, NFR-MNT-01/02, NFR-OFF-02
- **Tasks:** `git init` and baseline commit; set the application id and bundle id (D-01); remove `web/`/`windows/` (D-02); remove `cupertino_icons`; update pubspec metadata and README; stricter `analysis_options.yaml`; create the folder skeleton from §2; add `flutter_riverpod` and `shared_preferences`; `PreferencesService` with tests; `bootstrap.dart` with error handlers; release manifest without `INTERNET`; `tool/ci` script; replace the counter demo with an empty app shell.
- **Testing:** unit tests for `PreferencesService` (defaults, corrupt values, round trip); smoke widget test; analyze clean.
- **Done when:** debug builds run on Android and iOS; CI script green; no template code left.

### Phase 3: Design system and theme
- **Deps:** 2 · **Reqs:** FR-SET-03/04, NFR-A11Y-01/02/05, SCREEN_FLOW §5
- **Tasks:** colour tokens; light and dark `ColorScheme`; `ClassificationColors` extension; typography scale; bundle the fonts (shortlist rendered for the reviewer, R-T3); text-scale pipeline; spacing and radius tokens; base widgets (`AppScaffold`, `SectionCard`, `AppListTile`, badges, buttons); `responsive.dart`.
- **Testing:** WCAG contrast unit test for every token pair; goldens of the component gallery in both themes at 1.0× and 2.0×.
- **Done when:** a gallery page (debug only) shows all components passing contrast; fonts approved for diacritic rendering.

### Phase 4: Localization and RTL infrastructure
- **Deps:** 2 (3 recommended) · **Reqs:** NFR-L10N-01…06, FR-SET-02, R-T1
- **Tasks:** `flutter_localizations` and `intl`; `l10n.yaml`; three ARB files with all UI keys known so far; Somali fallback delegates if needed; locale provider wired to prefs; `LocalizedText` model; direction-aware lint review; `ArabicTextBlock` direction wrapper; digit policy (D-07).
- **Testing:** widget tests that switch locale at runtime and check directionality; a test that `so` builds Material widgets (date picker, dialogs) without exceptions; an ARB key-parity test (all three files have the same keys).
- **Done when:** a demo screen switches so/en/ar live with correct RTL and no missing keys.

### Phase 5: Navigation shell and app screens
- **Deps:** 3, 4 · **Reqs:** FR-ONB-01…04, FR-HOME-01, FR-SET-01…06, FR-ABT-01 (shell only)
- **Tasks:** `go_router` setup; `StatefulShellRoute` with 4 tabs; onboarding redirect; Splash (S01); Language Selection (S02); Home (S03) with static cards; module hubs as empty states; Settings X01–X05 working (language, appearance, text size with live preview); About skeleton; `NavigationRail` at ≥ 840 dp.
- **Testing:** router redirect unit tests; widget tests for each settings screen; integration test J1 (up to Home) and J6.
- **Done when:** a fresh install → language → Home → every tab and settings screen reachable and working in all three languages and both themes.

### Phase 6: Content data layer
- **Deps:** 2, 4 · **Reqs:** DATA_MODEL §§2–8, §12, NFR-PERF-03, R-T7
- **Tasks:** all models and enums; `AssetContentLoader`; `ContentRepository` (index, references, reverse indexes, gating, hash check); `content_hash.dart`; `crypto` package; `CONTENT_MODE` define; typed errors and `ErrorView`; the empty skeleton content files with `schemaVersion` (no religious text); synthetic fixture content for tests.
- **Testing:** `fromJson` tests for every model, including invalid input; repository tests (gating in release vs. review mode, hash mismatch putting an item back to in-review, missing references); a load benchmark on a 1 MB synthetic fixture.
- **Done when:** the repository loads fixture content in both modes and passes all unit tests with ≥ 80 % coverage of `core/content`.

### Phase 7: Shared educational components
- **Deps:** 3, 4, 6 · **Reqs:** FR-LRN-01…15, NFR-A11Y-03/04/06/07, SCREEN_FLOW §3
- **Tasks:** `flutter_svg`; `IllustrationView` (never mirrors; alt semantics); `PendingIllustrationFrame` (no figures); `ArabicTextBlock` (with translations and optional transliteration, D-05/06); `ClassificationBadge`; `ReferenceChips` + `ReferenceSheet`; `KhilafNote`; `ComparisonView`; `BlockRenderer`; `StepProgress`; **Step Viewer** (PageView, prev/next/finish, swipe that follows reading direction, rak'ah grouping, audience variants, completion screen, last-position saving); the topic, hub and detail templates. **Also before this phase closes:** an illustration style guide agreed with the reviewer and illustrator (D-11), and commissioning started.
- **Testing:** widget tests per component; goldens in RTL that prove illustrations stay unmirrored; 200 % text-scale goldens; Step Viewer navigation tests on a synthetic guide.
- **Done when:** a synthetic 8-step guide and topic render correctly in 3 locales × 2 themes × 2 scales, and the reviewer has seen the screens.

### Phase 8: Content verification tooling and reviewer build
- **Deps:** 6 · **Reqs:** CI-01…11, REQUIREMENTS §6.1, DATA_MODEL §§8, 11
- **Tasks:** `tool/validate_content.dart` implementing V01–V24; `tool/content_hash.dart --stamp --approver`; release manifest generation; review-mode UI (status badges, IDs, verification panel); module gating ("Coming soon"); CI release check (`CONTENT_MODE` must be `release`); a **content authoring guide** for reviewers (`docs/CONTENT_AUTHORING.md`: how to fill JSON, the placeholders, the workflow). Owner decisions: D-09 (Quran source), D-12 (number of approvers), D-13 (gating level). Load the licensed mushaf data used for check V12.
- **Testing:** one failing fixture per validator rule; a test that gating hides drafts in release mode; a test that the review build shows drafts.
- **Done when:** a reviewer can install the review build, see draft content with status, and the validator blocks a release containing any unapproved or edited item.

> **Parallel content track (starts after Phase 8, outside engineering):** reviewers author and approve Wudu → Salah → Prayer Times content in the JSON files; translators fill so/en; the illustrator delivers to the registry; a reciter records audio. Phases 9–13 build the screens against whatever content exists. Unapproved items stay hidden or gated in release builds. **Engineering never waits on content, and content is never filled in by engineering.**

### Phase 9: Wudu module
- **Deps:** 5, 7, 8 · **Reqs:** FR-WUD-01…09
- **Tasks:** W00 hub from `wudu/module.json`; W01–W04, W06, W08 using the topic template; W05 guide on the Step Viewer; W07 comparison list and detail; W09 supplication detail; "continue" integration; men's/women's variants if D-04 = yes.
- **Testing:** widget tests per screen with synthetic content; integration test J1 (whole flow) and J4; review-mode check with the real draft content.
- **Done when:** all Wudu screens work with synthetic content in release mode; real content shows correctly in review mode; the module stays gated until its release gate is approved.

### Phase 10: Salah fundamentals
- **Deps:** 9 (components proven) · **Reqs:** FR-SAL-01…04, FR-SAL-07, FR-SAL-09…11
- **Tasks:** P00 hub; P01–P04; P07 recitations library and detail; P09 mistakes; P10 nullifiers; P11 Sujud al-Sahw explanation and step guide (`salah.guide.sahw`); `sunnah_abad`/`sunnah_hayah` badges.
- **Testing:** widget tests; review-mode walkthrough; recitation detail goldens (Arabic rendering).
- **Done when:** all listed screens work in all locales; recitations render correctly as confirmed by the reviewer on screenshots.

### Phase 11: Five prayers and rak'ah guides
- **Deps:** 10 · **Reqs:** FR-SAL-05, FR-SAL-06, FR-SAL-08
- **Tasks:** P05 prayer list; P05a overview for the 5 prayers; P06 sequence-driven Step Viewer (rak'ah grouping, occurrence notes, inline Qunut entry wherever the sequence data places it); P08 Qunut detail; cross-link to the Prayer Times windows; "Next prayer" on the completion screen.
- **Testing:** a synthetic 5-sequence fixture covering 2, 3 and 4 rak'ahs plus an inline extra step; integration test J3; tests that no prayer-specific branching exists (grep check in CI for hard-coded prayer IDs in `presentation/`).
- **Done when:** all five guides are driven entirely by `sequences.json`; Qunut appears only where the data says.

### Phase 12: Prayer Times educational module
- **Deps:** 7, 8 · **Reqs:** FR-PT-01…05, V21
- **Tasks:** T00 day-arc overview (a `CustomPainter` arc with phase markers from `arcPosition`; never mirrored); T01–T05 window detail with phase illustrations and segment timeline; the reviewer-approved disclaimer (FR-PT-05); cross-links from prayer overviews.
- **Testing:** goldens of the day arc in LTR and RTL (identical orientation); a test that no clock-time text appears; integration test J5.
- **Done when:** all six screens work; the arc is the same in every locale; no time values exist anywhere in code or content.

### Phase 13: Offline audio
- **Deps:** 7, 8 (content: at least one approved recording for end-to-end checks; a synthetic tone file for tests) · **Reqs:** FR-AUD-01…05, FR-LRN-10, R-T5/R-T6
- **Tasks:** `just_audio`; `AudioService` + `JustAudioService`; `AudioButton` with play, pause and progress; single active player; lifecycle pause; audio registry two-way link check (V17); an audio size report in CI; iOS audio session category (playback, respecting the silent switch per platform guidance).
- **Testing:** unit tests with a fake `AudioService`; widget tests that the button is hidden when there is no approved audio; a manual device test on Android and iOS (background, interruption, headphones unplugged).
- **Done when:** approved audio plays offline on both platforms; the app behaves the same with zero audio files bundled.

### Phase 14: References, About, accessibility and performance hardening
- **Deps:** 9–13 · **Reqs:** FR-REF-01…03, FR-ABT-01, FR-HOME-02, NFR-A11Y-*, NFR-PERF-*
- **Tasks:** R01 references list with search and filter; R01a source detail with the reverse index; final About content (review statement, licences, privacy, error-report address D-10); `package_info_plus`; a full TalkBack/VoiceOver audit and fixes; a 200 % text-scale sweep; profile-mode performance on the reference devices (D-08); precaching tuning; app-size check.
- **Testing:** integration test J7; accessibility guideline tests (`meetsGuideline(androidTapTargetGuideline)`, `textContrastGuideline`, `labeledTapTargetGuideline`) on every screen; performance numbers recorded in `docs/PERFORMANCE.md`.
- **Done when:** NFR-A11Y-01…07 and NFR-PERF-01…05 are met and documented.

### Phase 15: QA, release preparation and store readiness
- **Deps:** 14 + content approved for at least one module · **Reqs:** REQUIREMENTS §11 (all acceptance criteria)
- **Tasks:** a complete manual test pass (all screens × 3 locales × 2 themes, airplane mode, fresh install); a regression run of the full automated suite; `validate_content --mode release --write-manifest`; reviewer sign-off on the release manifest (DATA_MODEL §8.5); launcher icons and splash assets (non-religious-depiction artwork); store listings in 3 languages; privacy policy ("no data collected"); Android signing and App Bundle; iOS signing and archive; a version and changelog.
- **Testing:** the full suite; device-matrix smoke tests; install/upgrade test (prefs migrate correctly).
- **Done when:** every REQUIREMENTS §11 acceptance criterion is ticked, and signed builds plus the reviewer-signed manifest are ready for the owner to submit.

---

## 6. Dependency graph and milestones

```mermaid
flowchart LR
    P1[1 Plan] --> P2[2 Foundation]
    P2 --> P3[3 Design system]
    P2 --> P4[4 L10n/RTL]
    P2 --> P6[6 Data layer]
    P4 --> P6
    P3 --> P5[5 Shell & settings]
    P4 --> P5
    P3 --> P7[7 Learning components]
    P4 --> P7
    P6 --> P7
    P6 --> P8[8 Verification tooling]
    P5 --> P9[9 Wudu]
    P7 --> P9
    P8 --> P9
    P9 --> P10[10 Salah fundamentals]
    P10 --> P11[11 Five prayers]
    P7 --> P12[12 Prayer Times]
    P8 --> P12
    P7 --> P13[13 Audio]
    P8 --> P13
    P11 --> P14[14 Refs/A11y/Perf]
    P12 --> P14
    P13 --> P14
    P14 --> P15[15 Release]
    P8 -. content track .-> CT[[Scholar authoring & approval\nillustrations · audio]]
    CT -.-> P15
```

| Milestone | After phase | Meaning |
|---|---|---|
| **M1 Planning approved** | 1 | Architecture and scope agreed. |
| **M2 Skeleton app** | 5 | Installable app: onboarding, navigation, settings, 3 languages, 2 themes. |
| **M3 Content engine** | 8 | Data layer, learning components and verification tooling ready; content authoring can start. |
| **M4 Feature complete** | 13 | Every module and audio built (content may still be gated). |
| **M5 Release candidate** | 15 | Acceptance criteria met; reviewer-signed content. |

Phases 3/4/6 can overlap after Phase 2; Phase 12 can run alongside 9–11; Phase 13 can run alongside 10–12. Each still needs approval to start.

---

## 7. Traceability matrix (requirements → phases)

| Requirement group | Phase(s) |
|---|---|
| Audit items A1–A8 | 2 |
| FR-ONB-*, FR-HOME-01 | 5 |
| FR-HOME-02 | 7 (saving), 14 (Home card) |
| FR-LRN-* | 7 |
| FR-WUD-* | 9 |
| FR-SAL-01…04, 07, 09…11 | 10 |
| FR-SAL-05, 06, 08 | 11 |
| FR-PT-* | 12 |
| FR-AUD-* | 13 |
| FR-REF-*, FR-ABT-01 | 14 (sheet in 7) |
| FR-SET-* | 5 (X06 in 7) |
| NFR-OFF-*, NFR-PRIV-* | 2, verified 15 |
| NFR-L10N-* | 4 |
| NFR-A11Y-* | 3, 7, audited 14 |
| NFR-PERF-* | 6, 7, measured 14 |
| NFR-MNT-*, NFR-TEST-* | every phase |
| CI-01…11 | 8 (tooling), content track, 15 (sign-off) |

---

## 8. Decisions needed per phase

| Phase | Decision(s) from REQUIREMENTS §9 |
|---|---|
| 2 | D-01 application id, D-02 remove web/windows |
| 4 | D-07 digits |
| 5 | D-03 app name |
| 6 | D-04 men's/women's guidance (affects the model) |
| 7 | D-05 transliteration, D-06 translations in Arabic mode, D-11 illustration style |
| 8 | D-09 Quran text source, D-12 approvers, D-13 gating level |
| 14 | D-08 reference devices, D-10 error-report channel |
