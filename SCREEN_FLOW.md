# Barosalaada — Screen Flow

> **Status:** Phase 1 planning document · **Version:** 0.1 · **Date:** 2026-12-07
> **Companion documents:** [REQUIREMENTS.md](REQUIREMENTS.md) · [DATA_MODEL.md](DATA_MODEL.md) · [IMPLEMENTATION_ROADMAP.md](IMPLEMENTATION_ROADMAP.md)

This document lists every screen, the navigation structure, routes, user journeys and shared layout rules. Requirement IDs (`FR-…`) refer to [REQUIREMENTS.md §4](REQUIREMENTS.md#4-functional-requirements). Content IDs (`wudu.step.*` etc.) follow [DATA_MODEL.md §2](DATA_MODEL.md#2-content-id-scheme).

---

## 1. Navigation model

- **Router:** `go_router`, with a `StatefulShellRoute.indexedStack`, so each bottom tab keeps its own back stack and scroll position.
- **Bottom navigation (4 tabs):** Home · Wudu · Salah · Prayer Times.
- **Settings** opens from a gear icon in the top app bar on every tab root. It is pushed on top of the shell (no bottom bar), so the bar never has more than 4 items.
- **References** opens from Home and from any reference chip. The reference **detail** is a modal bottom sheet, so the user never leaves the step they are on.
- **Step guides** (Wudu guide, rak'ah guides, Sujud al-Sahw guide) are full-screen routes pushed above the shell, so the illustration gets as much space as possible.
- **Onboarding** (splash → language) sits outside the shell. A router `redirect` sends the user to `/language` while no language has been saved.
- **Back behaviour:** the Android back button and iOS swipe-back pop within the current tab's stack; on a tab root, back exits the app (Android).
- **Deep links:** none in v1 (no external links). Paths are still stable, so "continue where you left off" (FR-HOME-02) can restore a location.

### 1.1 Top-level diagram

```mermaid
flowchart TD
    Launch([App launch]) --> Splash[S01 Splash]
    Splash -->|language not set| Lang[S02 Language Selection]
    Splash -->|language set| Shell
    Lang --> Shell

    subgraph Shell[Bottom-navigation shell]
        Home[S03 Home]
        WuduHub[W00 Wudu Hub]
        SalahHub[P00 Salah Hub]
        PTHub[T00 Prayer Times Overview]
    end

    Home --> Refs[R01 References]
    Home -->|continue| StepViewer
    Shell -.gear icon.-> Settings[X01 Settings]
    Settings --> LangSet[X02 Language]
    Settings --> Appear[X03 Appearance]
    Settings --> TextSize[X04 Text Size]
    Settings --> About[X05 About]

    WuduHub --> WuduTopics[W01–W04, W06–W09 topic screens]
    WuduHub --> StepViewer[[Step Viewer]]
    SalahHub --> SalahTopics[P01–P04, P09–P11 topic screens]
    SalahHub --> PrayerList[P05 Prayer List]
    PrayerList --> PrayerDetail[P05a Prayer Overview]
    PrayerDetail --> StepViewer
    SalahHub --> RecLib[P07 Recitations Library]
    PTHub --> PTDetail[T01–T05 Prayer Time Detail]

    StepViewer -.reference chip.-> RefSheet[/R02 Reference Sheet/]
    WuduTopics -.reference chip.-> RefSheet
    SalahTopics -.reference chip.-> RefSheet
    PTDetail -.reference chip.-> RefSheet
```

---

## 2. Screen inventory

Legend: **Type**: `hub` (menu of sections), `topic` (scrolling list of content items), `step` (Step Viewer instance), `detail`, `sheet` (modal bottom sheet), `settings`.

### 2.1 Onboarding and home

| Code | Screen | Route | Type | Data source | Req. |
|---|---|---|---|---|---|
| S01 | Splash | `/splash` | — | prefs + content manifest | FR-ONB-01 |
| S02 | Language Selection | `/language` | settings | static (ARB) | FR-ONB-02…04 |
| S03 | Home | `/home` | hub | `home.json`, prefs (last position) | FR-HOME-01/02 |

### 2.2 Wudu (tab 2)

| Code | Screen | Route | Type | Content root ID | Req. |
|---|---|---|---|---|---|
| W00 | Wudu Hub | `/wudu` | hub | `wudu.module` | — |
| W01 | Introduction to Wudu | `/wudu/intro` | topic | `wudu.topic.intro` | FR-WUD-01 |
| W02 | Conditions of Wudu | `/wudu/conditions` | topic | `wudu.topic.conditions` | FR-WUD-02 |
| W03 | Obligatory Acts | `/wudu/obligatory` | topic | `wudu.topic.obligatory` | FR-WUD-03 |
| W04 | Sunnah Acts | `/wudu/sunnah` | topic | `wudu.topic.sunnah` | FR-WUD-04 |
| W05 | Step-by-step Guide | `/wudu/guide/:stepIndex` | step | `wudu.guide.main` | FR-WUD-05, FR-LRN-* |
| W06 | Common Mistakes | `/wudu/mistakes` | topic | `wudu.topic.mistakes` | FR-WUD-06 |
| W07 | Correct vs. Incorrect | `/wudu/compare` (list) · `/wudu/compare/:id` | topic + detail | `wudu.topic.comparisons` | FR-WUD-07 |
| W08 | Nullifiers of Wudu | `/wudu/nullifiers` | topic | `wudu.topic.nullifiers` | FR-WUD-08 |
| W09 | Supplication after Wudu | `/wudu/dua` | detail | `wudu.topic.dua_after` | FR-WUD-09 |

### 2.3 Salah (tab 3)

| Code | Screen | Route | Type | Content root ID | Req. |
|---|---|---|---|---|---|
| P00 | Salah Hub | `/salah` | hub | `salah.module` | — |
| P01 | Introduction to Salah | `/salah/intro` | topic | `salah.topic.intro` | FR-SAL-01 |
| P02 | Conditions of Salah | `/salah/conditions` | topic | `salah.topic.conditions` | FR-SAL-02 |
| P03 | Pillars of Salah | `/salah/pillars` | topic | `salah.topic.pillars` | FR-SAL-03 |
| P04 | Sunnah Acts | `/salah/sunnah` | topic | `salah.topic.sunnah` | FR-SAL-04 |
| P05 | Prayer List | `/salah/prayers` | hub | `salah.topic.prayers` | FR-SAL-05 |
| P05a | Prayer Overview (×5) | `/salah/prayers/:prayerId` | detail | `salah.prayer.{fajr,dhuhr,asr,maghrib,isha}` | FR-SAL-05 |
| P06 | Rak'ah Step Guide (×5) | `/salah/prayers/:prayerId/guide/:stepIndex` | step | `salah.sequence.{prayerId}` | FR-SAL-06, FR-LRN-* |
| P07 | Recitations Library | `/salah/recitations` · `/salah/recitations/:recId` | topic + detail | `recitation.*` | FR-SAL-07 |
| P08 | Qunut | `/salah/qunut` | detail | `salah.topic.qunut` | FR-SAL-08 |
| P09 | Common Prayer Mistakes | `/salah/mistakes` | topic | `salah.topic.mistakes` | FR-SAL-09 |
| P10 | Nullifiers of Salah | `/salah/nullifiers` | topic | `salah.topic.nullifiers` | FR-SAL-10 |
| P11 | Sujud al-Sahw | `/salah/sahw` (explanation) · `/salah/sahw/guide/:stepIndex` | topic + step | `salah.topic.sahw`, `salah.guide.sahw` | FR-SAL-11 |

> Qunut (P08) is reachable both from the Salah Hub and **inline** as a step inside the rak'ah sequence(s) where reviewed content places it. Which prayers include it comes **only** from the approved sequence data; the UI hard-codes nothing.

### 2.4 Prayer Times (tab 4)

| Code | Screen | Route | Type | Content root ID | Req. |
|---|---|---|---|---|---|
| T00 | Prayer Times Overview (day arc) | `/times` | hub | `times.module` | FR-PT-01, FR-PT-05 |
| T01 | Fajr Time | `/times/fajr` | detail | `times.window.fajr` | FR-PT-02/03 |
| T02 | Dhuhr Time | `/times/dhuhr` | detail | `times.window.dhuhr` | FR-PT-02/03 |
| T03 | Asr Time | `/times/asr` | detail | `times.window.asr` | FR-PT-02/03 |
| T04 | Maghrib Time | `/times/maghrib` | detail | `times.window.maghrib` | FR-PT-02/03 |
| T05 | Isha Time | `/times/isha` | detail | `times.window.isha` | FR-PT-02/03 |

### 2.5 References, settings, about

| Code | Screen | Route | Type | Data source | Req. |
|---|---|---|---|---|---|
| R01 | Islamic References | `/references` | topic | `sources.json` (approved only) | FR-REF-01/02 |
| R01a | Source Detail | `/references/:sourceId` | detail | `sources.json` + reverse index | FR-REF-02 |
| R02 | Reference Sheet | modal | sheet | citation inside a content item | FR-REF-03 |
| X01 | Settings | `/settings` | settings | prefs | FR-SET-01 |
| X02 | Language Settings | `/settings/language` | settings | prefs | FR-SET-02 |
| X03 | Appearance Settings | `/settings/appearance` | settings | prefs | FR-SET-03 |
| X04 | Text Size Settings | `/settings/text-size` | settings | prefs | FR-SET-04 |
| X05 | About Application | `/settings/about` | detail | `about.json` + package info | FR-ABT-01 |
| X06 | Learning Preferences *(if D-04/05/06 approved)* | `/settings/learning` | settings | prefs | FR-SET-05 |
| — | Licences | `/settings/about/licenses` | Flutter `LicensePage` | bundled `LICENSE` + font licences | FR-ABT-01 |

**Total:** 42 inventory entries (screens, sheets and the licence page). P05a and P06 each serve all 5 prayers from one template, and T01–T05 share one template.

---

## 3. Screen templates

Every screen is built from one of six templates. This keeps the UI consistent and lets new content appear without new Dart code (NFR-MNT-04).

### 3.1 Hub template (W00, P00, P05, S03)
App bar (title + gear) → optional intro text → list of large section cards (icon, title, one-line subtitle, item count/progress). Cards point to routes taken from the module JSON `sections[]`.

### 3.2 Topic template (W01–W04, W06, W08, P01–P04, P09, P10, R01)
App bar → scrolling list of **content item cards**. Each card shows the title, classification badge, short body, an optional Arabic block, a **reference chip** row, and an optional `khilaf` note (expandable). Mistake cards also show a verdict badge (Invalidating / Correctable) and the correction text.

### 3.3 Step Viewer template (W05, P06, P11 guide)

```
┌───────────────────────────────────────┐
│ ←  Wudu guide            3 / 8   ⚙    │  app bar: back, title, counter
│ ▓▓▓▓▓▓▓▓░░░░░░░░░░░░░░░░░░░░░░░░░░░░ │  FR-LRN-09 progress bar
├───────────────────────────────────────┤
│                                       │
│      [ LARGE ILLUSTRATION ]           │  FR-LRN-01/02 (arrows baked in,
│      ↻ arrows in artwork              │  never mirrored, FR-LRN-14)
│                                       │
├───────────────────────────────────────┤
│ [Obligatory ●]  [Sunnah ○]            │  FR-LRN-06 classification badge
│ Step title                            │
│ Explanation text in UI language …     │  FR-LRN-03
│ ┌───────────────────────────────────┐ │
│ │        بِسْمِ ٱللَّهِ …  (RTL)      │ │  FR-LRN-04 Arabic block
│ │ ▶ 0:04                            │ │  FR-LRN-10 audio (if approved)
│ │ SO: …                             │ │  FR-LRN-05 translations
│ │ EN: …                             │ │
│ └───────────────────────────────────┘ │
│ ⚖ Scholarly difference ▸              │  FR-LRN-12 (if khilaf)
│ 📖 Source 1 · Source 2                │  FR-LRN-07 reference chips
├───────────────────────────────────────┤
│  ‹ Previous            Next ›         │  FR-LRN-08 (chevrons mirror in RTL)
└───────────────────────────────────────┘
```
(The Arabic in the sketch only shows layout; it is not content.)

- Built on a `PageView`, so horizontal swipe works (FR-LRN-11); Previous and Next animate the same controller.
- The illustration area takes at most about 45 % of the viewport height in portrait; the text panel scrolls on its own.
- Landscape and tablet: illustration on the start side, text panel on the end side (§6).
- On "Finish": a completion screen with "Back to hub", "Review again" and, for rak'ah guides, "Next prayer".

### 3.4 Detail template (W09, P05a, P07 detail, P08, T01–T05, X05)
A header (illustration or icon) above sections built from the content item's blocks: paragraph, Arabic block, list, comparison, segment timeline.

### 3.5 Comparison template (W07 detail and comparison blocks anywhere)
Two illustrations side by side (stacked on narrow screens), marked **✓ Correct** and **✗ Incorrect** with both icon and text (NFR-A11Y-05), followed by an explanation, a verdict (invalidating or correctable) and references.

### 3.6 Settings template (X01–X06, S02)
Standard grouped list tiles with radio buttons or a slider and a live preview area.

---

## 4. User journeys

### J1. First launch → first Wudu lesson
```mermaid
sequenceDiagram
    actor U as User
    participant S as Splash
    participant L as Language
    participant H as Home
    participant W as Wudu Hub
    participant V as Step Viewer
    U->>S: open app
    S->>S: load prefs + content manifest
    S->>L: no language stored
    U->>L: picks "Soomaali"
    L->>H: save locale, go /home
    U->>H: tap Wudu card
    H->>W: switch to Wudu tab
    U->>W: tap "Step-by-step guide"
    W->>V: push /wudu/guide/0
    loop each step
        U->>V: read, play audio (optional), Next
        V->>V: save last position to prefs
    end
    V->>W: Finish → completion → back to hub
```

### J2. Return user → continue where they left off
Splash → Home (language already set) → "Continue: Dhuhr, step 5" card → `/salah/prayers/dhuhr/guide/4`.

### J3. Learn one prayer completely
Salah tab → Prayer List → Fajr overview (rak'ah count, special features) → "Start guide" → Step Viewer runs `salah.sequence.fajr`. Steps come from shared templates; the Qunut step appears inline only if the approved sequence includes it, with a "Learn more about Qunut" link to P08.

### J4. Check whether something breaks Wudu
Wudu tab → Nullifiers → scan the classified cards → tap a reference chip → Reference Sheet → close → back to the list.

### J5. Understand the time of Asr
Prayer Times tab → day-arc overview → tap the Asr segment → T03: an illustrated shadow sequence shows where the window starts and ends; segment bar for preferred/permissible/disliked parts if reviewed content defines them; reference chips.

### J6. Switch to Arabic and enlarge text
Gear → Settings → Language → العربية: the app rebuilds at once in RTL, the bottom bar order flips and illustrations stay unmirrored → back → Text Size → slider to 140 %, with a live preview of Arabic and Latin text.

### J7. Verify a source
Home → References → search "Minhaj" → Source Detail → "Cited by 12 items" → tap an item → it opens in its module.

### J8. Reviewer checks content (review build only)
A review build shows a status badge on every card (Draft / In review / Approved), its content ID, and a "Verification" panel in the Reference Sheet with reviewer, date and hash state. It is not available in release builds.

### 4.1 Error and edge flows

| Situation | Behaviour |
|---|---|
| Content JSON fails to parse (corrupt build) | Full-screen error state with "Restart" and the content ID / file name. Logged in debug builds. The release validator should make this impossible. |
| A content item references a missing illustration | Neutral "Illustration in preparation" frame (FR-LRN-15); the validator fails release builds. |
| Audio file missing, or not approved | The play control is hidden (FR-AUD-03). |
| Translation missing for the current locale | Falls back to English, then to the Arabic original (NFR-L10N-05). |
| Module not yet approved (D-13) | In release, the hub card shows "Coming soon" and is disabled; the route is not registered. |
| Saved last position points to a step that no longer exists | The "Continue" card is hidden and the stale preference is cleared. |

---

## 5. Classification visual system

One visual language for the categories listed in CI-10 (REQUIREMENTS §6). Each badge has a **colour token, an icon and a text label**, so colour is never the only signal.

| Category (enum, DATA_MODEL §4) | Badge label (en) | Icon (Material) | Colour token |
|---|---|---|---|
| `rukn` (pillar) | Pillar | `foundation` | `classPillar` |
| `fard` (obligatory act) | Obligatory | `priority_high` | `classObligatory` |
| `shart` (condition) | Condition | `rule` | `classCondition` |
| `sunnah_muakkadah` | Emphasised Sunnah | `star` | `classSunnahStrong` |
| `sunnah_abad` | Sunnah (ab'ad) | `star_half` | `classSunnahAbad` |
| `sunnah_hayah` / `sunnah` | Sunnah | `star_outline` | `classSunnah` |
| `adab` / `mustahabb` | Recommended | `thumb_up_off_alt` | `classRecommended` |
| `makruh` | Disliked | `do_not_disturb_on` | `classDisliked` |
| `naqid` (Wudu nullifier) | Nullifier | `block` | `classNullifier` |
| `mubtil` (Salah invalidator) | Invalidates prayer | `cancel` | `classNullifier` |
| mistake → `invalidating` | Invalidating mistake | `error` | `classInvalidating` |
| mistake → `correctable` | Correctable mistake | `build_circle` | `classCorrectable` |
| `khilaf` note | Scholarly difference | `balance` | `classKhilaf` |

The exact labels in Somali and Arabic, and which categories apply to which items, are content decisions made by reviewers. The tokens are defined for both themes in Phase 3, and their contrast is checked.

---

## 6. Responsive and directional layout rules

| Breakpoint (logical width) | Layout |
|---|---|
| < 600 dp (phone portrait) | Single column; Step Viewer stacks the illustration over the text. |
| 600–839 dp (large phone landscape, small tablet) | Step Viewer as two panes (illustration on the start side, about 50 %); topic lists in 1 column with wider cards. |
| ≥ 840 dp (tablet) | Bottom bar replaced by a `NavigationRail`; hubs as 2-column grids; Step Viewer two panes at 40/60. |

**RTL rules**
1. `Directionality` comes from the app locale; the Arabic UI is entirely RTL.
2. Arabic recitation blocks are **always** wrapped in `Directionality(rtl)` and `TextSpan(locale: ar)`, even in Somali or English UI.
3. Latin translation lines inside an Arabic UI are wrapped in `Directionality(ltr)`.
4. Navigation chevrons and progress bars mirror; **illustrations and the day arc never mirror** (the sun rises in the east, whatever the reading direction). See R-T2.
5. Swipe direction in the Step Viewer follows the reading direction.

**Text scaling:** the effective scale is `systemScale × appScale`, clamped to [0.85, 2.0]. Applied once in `MaterialApp.builder` through `MediaQuery.textScaler`.

---

## 7. Screen-to-content traceability summary

| Module | Screens | Content files (DATA_MODEL §9) |
|---|---|---|
| Onboarding / Home | S01–S03 | `manifest.json`, `home.json` |
| Wudu | W00–W09 | `wudu/module.json`, `wudu/items.json`, `wudu/guide.json`, `wudu/comparisons.json` |
| Salah | P00–P11 | `salah/module.json`, `salah/items.json`, `salah/steps.json`, `salah/sequences.json`, `salah/comparisons.json` |
| Recitations | P07, inside steps | `recitations.json` |
| Prayer Times | T00–T05 | `times/module.json`, `times/windows.json` |
| References | R01, R01a, R02 | `sources.json` |
| Settings / About | X01–X06 | ARB files, `about.json` |
| Cross-cutting | all | `illustrations.json`, `audio.json` |
