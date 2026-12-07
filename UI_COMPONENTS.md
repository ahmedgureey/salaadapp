# Barosalaada — Qaybaha UI (UI Components)

> **Xaalad:** Wajiga 2 · **Nooca:** 0.1 · **Taariikh:** 2026-12-07
> Muuqaalka qayb kasta waxaa lagu arki karaa shaashadda **Nidaamka naqshadda (horumarin)**: Goobaha → hoose. Shaashaddaas waxay ka muuqataa nooca debug oo keliya.

Qayb kasta hal mar ayaa la qoray, meel kastana dib ayaa loogu isticmaalaa. Ma jiro koodh la nuqulay.

---

## 1. Qaabka guud iyo hagidda

| Qayb | Faylka | Ujeeddo | Xeerar |
|---|---|---|---|
| `AppScaffold` | `lib/core/widgets/app_scaffold.dart` | Qaabka shaashad kasta: app bar leh badhanka dib-u-noqoshada (si toos ah), cinwaan, iyo badhanka Goobaha oo ikhtiyaari ah | Cinwaanku ugu badnaan waa 2 sadar |
| `SettingsButton` | sidoo kale | Icon-ka ⚙ ee furaya `/settings` | Tooltip-ku waa luqadda la doortay |
| `AppShell` | `lib/app/router/app_shell.dart` | 4 tab: Hoyga, Weysada, Salaadda, Waqtiyada | `NavigationBar` < 840 dp, `NavigationRail` ≥ 840 dp; badhanka back ee Android ee tab-ka xididka ah wuxuu kugu celiyaa Hoyga |
| `PageListView` | `lib/core/widgets/responsive.dart` | Jirka bogga caadiga ah: ballac la akhriyi karo, padding, SafeArea, scroll | Shaashad kasta oo liis ah ayaa isticmaasha |
| `ReadableWidth` | sidoo kale | Wuxuu xaddidaa ballaca (720 dp) | Tablet-yada |
| `windowSizeOf()` | sidoo kale | compact / medium / expanded | Barxadaha DESIGN_SYSTEM §9 |
| `NotFoundScreen` | `lib/app/not_found_screen.dart` | Jid ama aqoonsi (ID) aan la aqoon | Had iyo jeer wuxuu leeyahay "Ku noqo Hoyga", meel xiran ma jirto |

## 2. Kaararka iyo madaxyada

| Qayb | Faylka | Ujeeddo |
|---|---|---|
| `NavCard` | `lib/core/widgets/cards.dart` | Kaar hagid oo weyn: icon tile, cinwaan, hal sadar sharaxaad ah, fallaadh. Kaarka oo dhan waa hal meel la taabto. `emphasized: true` = icon cagaar ah (qaybaha muhiimka ah). |
| `NavCardGrid` | sidoo kale | Hal tiir taleefannada, laba tiir ≥ 600 dp |
| `SurfaceCard` | sidoo kale | Kaar fudud oo xuduud leh oo wax lagu ururiyo |
| `SectionHeader` | sidoo kale | Madax qayb, waxaana loo calaamadeeyay `Semantics(header)` |

## 3. Calaamadaha iyo ogeysiisyada

| Qayb | Faylka | Ujeeddo |
|---|---|---|
| `ClassificationBadge` | `lib/core/widgets/badges.dart` | Xukunka diiniga: icon + qoraal + midab (14 nooc, DESIGN_SYSTEM §2.4). Akhristaha shaashaddu wuxuu aqriyaa summadda. |
| `DevContentBanner` | sidoo kale | "Qoraal tijaabo ah — horumarin keliya. Ma aha xukun diini ah." Wuxuu ka muuqdaa shaashad kasta oo leh qoraal tijaabo ah. |

## 4. Xaaladaha

| Qayb | Faylka | Ujeeddo |
|---|---|---|
| `EmptyState` | `lib/core/widgets/states.dart` | Wax ma jiraan / natiijo ma jirto (icon, cinwaan, fariin, badhan ikhtiyaari ah) |
| `ErrorState` | sidoo kale | Khalad (midabka error-ka) iyo badhanka "Isku day mar kale" |
| `StateMessage` | sidoo kale | Qaabka ay labadoodaba wadaagaan |

## 5. Qaybaha waxbarashada (`lib/features/learning/`)

### 5.1 `StepViewerScreen`: shaashadda waxbarashada ee dib loo isticmaalo

Hal shaashad ayaa u adeegta Weysada, shanta salaadood iyo Sujuudda halmaanka.

**Kala sarreynta muuqaalka** (sida Wajiga 2 §5 u codsaday):

```
1  App bar + badhanka dib-u-noqoshada + bar horumar oo khafiif ah (4 px)
2  "Rakcada 1 · Tallaabo 2 / 6" + cinwaanka tallaabada
3  Sawirka waxbarashada (≤ 48 % dhererka)
4  Fallaadhaha dhaqdhaqaaqa (gudaha sawirka, aan la rogin)
5  Calaamadda xukunka
6  Sharaxaad gaaban
7  Qoraalka Carabiga (xarakaysan), haddii uu jiro
8  Turjumaadda luqadda la doortay
9  Badhanka codka (keliya haddii cod la xaqiijiyay jiro)
10 Tixraacyada (la fidin karo)
11 Badhamada Hore / Xiga ee hoose ku dhegan
```

| Astaan | Faahfaahin |
|---|---|
| Gelinta | `title`, `steps: List<LearningStep>`, `initialIndex`, `positionKey` + `routeForIndex` (si loo kaydiyo "halkii aad joogtay"), `completionAction` (tusaale "Salaadda xigta") |
| U gudub | `PageView` (jiidid) + badhamada; jiidistu waxay raacdaa jihada akhriska (RTL waa rogan tahay) |
| Tallaabada ugu horreysa | "Hore" waa la damiyay |
| Tallaabada ugu dambeysa | "Xiga" wuxuu noqdaa "Dhammee", wuxuuna furaa shaashadda dhammaystirka (Ku noqo / Mar kale dib u eeg / ficil dheeri ah) |
| Shaashad ballaaran (≥ 720 dp) | Laba qaybood: sawirka bilowga, qoraalka dhammaadka |
| Qoraal dheer | Bog kasta si gaar ah ayuu u rogmadaa (scroll); badhamada hoose way dhegan yihiin, waxaana ilaaliya `SafeArea` |
| Dhaqdhaqaaq yaree | Haddii nidaamku codsado, u gudubku isla markiiba ayuu dhacaa |
| Kaydin | Tallaabo kasta oo la beddelo waxaa lagu kaydiyaa `pref.lastPosition`; marka la dhammeeyo waa la tirtiraa |

### 5.2 `IllustrationView` + `PendingIllustration`

- Guddi 4:3 ah oo leh asalka `illustrationBackground`, geesaha 16, iyo `maxHeight` ikhtiyaari ah.
- **Waligiis ma rogmado RTL:** lakabka sawirka waxaa lagu qasbaa `Directionality(ltr)`, transform-na lama isticmaalo (waa la tijaabiyay).
- `child == null` → `PendingIllustration`: icon sawir iyo "Sawirka waa la diyaarinayaa". **Ma jiro qof, ma jiro fal cibaado.**
- `semanticLabel` waa sharaxaadda sawirka iyo fallaadhaha ee akhristaha shaashadda.

### 5.3 `ArabicTextBlock`

- Summad "Qoraalka Carabiga", qoraalka Carabiga oo RTL ah, `locale: ar`, farta `arabicRecitation` (24 / 2.0).
- Turjumaad (Soomaali/Ingiriis) ayaa hoos ka muuqata. Marka UI-gu Carabi yahay waa la qariyaa (D-06, default).
- `footer` ikhtiyaari ah, tusaale `AudioPlayerControls`.

### 5.4 `AudioPlayerControls` + `AudioPlaybackController`

| Xaalad | Muuqaal |
|---|---|
| `unavailable` ama controller `null` | **Waxba lama sawiro** (FR-AUD-03) |
| `loading` | Wareeg horumar + "Waa la soo rarayaa…" |
| `ready` / `paused` | ▶ Dhageyso (+ ↺ marka la joojiyo) |
| `playing` | ⏸ Jooji + ↺ Dib u dhageyso + horumar |
| `completed` | ↺ Dib u dhageyso |
| `error` | ↺ + "Codka lama shidi karo" (midabka error-ka) |

- `AudioPlaybackController` waa interface (`ChangeNotifier`). Hirgelinta dhabta ah ee offline (just_audio) waxay imaan doontaa wajiga codka.
- `SimulatedAudioController` waa **aamusan** (cod ma sameeyo), waxaana loo isticmaalaa keliya gallery-ga naqshadda iyo tijaabooyinka. Cod Sheekh oo macmal ah lama sameyn.

### 5.5 `ComparisonView` (Sax iyo Khalad)

- Laba sawir: **Sax** (xuduud cagaar ah, ✓ `check_circle`, summad "Sax") iyo **Khalad** (xuduud cas, ✗ `cancel`, summad "Khalad"). Waa isku xig-xig ≥ 560 dp, kana hooseeya.
- Kadib: Sharaxaad → "Saameynta diiniga ah" (calaamadda xukunka + qoraal) → Tixraacyo.
- Midab keliya kuma tiirsana: icon + qoraal + midab.

### 5.6 `ReferenceSection`

`ExpansionTile` leh "Tixraacyada (N)". Shay kasta wuxuu furaa `/references/:id` (Faahfaahinta tixraaca).

### 5.7 `ContentItemCard` / `ContentItemList`

Kaar mawduuc: calaamadda xukunka → cinwaan → qoraal → sixitaan (khaladaadka) → Carabi ikhtiyaari ah → tixraacyo. Liisku wuxuu ku bilaabmaa `DevContentBanner`.

### 5.8 Qaababka shaashadaha (`generic_screens.dart`)

| Qaab | Shaashadaha isticmaala |
|---|---|
| `HubScreen` | Weysada, Salaadda, Khaladaadka |
| `TopicScreen` | Hordhac, Shuruud, Faraa'id/Rukunno, Sunnooyin, Khaladaad, Waxyaabaha burisa, Akhrisyada |
| `ArabicDetailScreen` | Ducada weysada kadib, Qunuudka |
| `ComparisonListScreen` / `ComparisonDetailScreen` | Sax iyo khalad (Weysada iyo Salaadda) |

## 6. Waqtiyada salaadda (`lib/features/prayer_times/sky_scene.dart`)

| Qayb | Ujeeddo |
|---|---|
| `SkyPhase` | 9 xaaladood oo dabiici ah: habeen, waaberi, qorrax-soo-bax, maalin badhkeed, galab, galab dambe, qorrax-dhac, shafaqa cas, mugdi buuxa |
| `SkyScenePainter` | Cirka, xadka dhulka, qorraxda, ul toosan iyo hooskeeda (dhererka hoosku wuxuu ka yimaadaa joogga qorraxda). Bari had iyo jeer waa bidix. Qoraal iyo qof midna ma laha. |
| `DayArcPainter` | Jidka qorraxda ee bari ilaa galbeed. Waa sawir guud oo keliya, saacad ma laha. |

> Isku xirka salaad kasta iyo xaaladaha cirka (`devPhasesForPrayer`) waa xog horumarineed. Dib-u-eegayaasha ayaa xaqiijin doona.

## 7. Goobaha

| Qayb | Ujeeddo |
|---|---|
| `LanguageOptionList` | Saddex kaar luqadeed oo la dooran karo (`RadioGroup`). Magac kasta wuxuu ku qoran yahay farta iyo jihada luqaddiisa. Waxaa wadaaga onboarding-ka iyo Goobaha. |
| `AppMark` | Astaanta app-ka (tile cagaar ah + dhibic biyo ah), aan qof muujinayn |

## 8. Xaaladda iyo xogta

| Shay | Faylka | Ujeeddo |
|---|---|---|
| `AppSettings` / `AppLanguage` / `LastPosition` | `lib/core/settings/app_settings.dart` | Xaaladda goobaha |
| `PreferencesService` | `preferences_service.dart` | Wuxuu ku kaydiyaa `shared_preferences`; qiyamka xumaaday wuxuu ku celiyaa default |
| `settingsProvider` (`SettingsController`) | `settings_controller.dart` | Riverpod `Notifier`. `MaterialApp` ayaa daawada, sidaas darteed luqadda, muuqaalka iyo cabbirka qoraalka isla markiiba ayay isbeddelaan (dib-u-bilow la'aan). |
| `DevContent` / `Prayer` | `lib/core/dev/dev_content.dart` | **Xog tijaabo ah oo keliya.** Waxaa beddeli doona xogta JSON ee la xaqiijiyay (DATA_MODEL.md). |
| `LearningStep`, `ContentItemData`, `ComparisonData`, `ReferenceData`, `ArabicTextData` | `lib/features/learning/learning_models.dart` | Moodeelada UI-ga. Wajiga xogta, moodeelada DATA_MODEL ayaa loo rogi doonaa kuwan. |
