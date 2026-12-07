# Barosalaada — Nidaamka Naqshadda (Design System)

> **Xaalad:** Wajiga 2 (UI/UX) · **Nooca:** 0.1 · **Taariikh:** 2026-12-07
> **Koodhka:** `lib/core/theme/` iyo `lib/core/widgets/`

Dukumeentigan wuxuu qeexayaa luuqadda muuqaalka ee barnaamijka: midabada, qoraalka, masaafada, geesaha, calaamadaha, qaybaha (components), iyo xeerarka shaashadaha kala cabbirka duwan iyo RTL. Dhammaan qiyamka waxay ku jiraan meel keliya oo dhexe. Widget-yadu waxay ka akhriyaan `Theme.of(context)` iyo `AppSemanticColors`; midab ama tiro toos ah laguma qoro shaashadaha.

---

## 1. Mabaadi'da naqshadda

| Mabda' | Sida loo dhaqangeliyay |
|---|---|
| Nadiif, aan mashquul lahayn | Hal fikrad shaashaddiiba; kaararka waxay leeyihiin xuduud khafiif ah, hoos (shadow) ma leh (`elevation: 0`). |
| Meel bannaan oo ballaaran | Masaafada 4-dhibcood (§4); `AppSpacing.page = 20` dhinacyada. |
| Midabo jilicsan oo dabiici ah | Cagaar-zumurud qoto dheer, caddaan diiran, iyo midabyo dhexdhexaad ah. Gradient lama isticmaalo marka laga reebo cirka sawirrada waqtiyada (waa dabiici). |
| Kala sarreyn cad | Cinwaan → sharaxaad → ficil. Shaashadaha hagidda waxay leeyihiin qoraal yar (cinwaan + hal sadar). |
| Sawirka ayaa ugu muhiimsan | Shaashadda waxbarashada, sawirku wuxuu qaataa ilaa 48 % dhererka. |
| Qof walba | Qoraalka jirka 17 px, badhamada ugu yaraan 48 dp, isbarbardhig midab ≥ 4.5:1. Waxay ku habboon tahay carruurta, dadka waaweyn iyo waayeelka. |
| Qurxin Islaami ah oo xad-dhaaf ah lama isticmaalo | Naqshado iyo qaababka (patterns) qurxinta lama isticmaalo; astaanta app-ka waa dhibic biyo ah oo fudud. |

---

## 2. Midabada

### 2.1 Midabada ugu muhiimsan

| Door | Iftiin (Light) | Mugdi (Dark) | Isticmaal |
|---|---|---|---|
| `primary` | `#0B6B4F` cagaar-zumurud | `#6FD3AC` | Badhanka ugu muhiimsan, horumarka, xulashada |
| `onPrimary` | `#FFFFFF` | `#00382A` | Qoraalka ku dul yaal primary |
| `primaryContainer` | `#D6EDE3` | `#0B513C` | Asalka astaamaha qaybaha muhiimka ah, tilmaamaha navigation |
| `secondary` | `#7A5C2E` ciid-naxaas | `#E3C590` | Sunnaha, astaamaha labaad |
| `secondaryContainer` | `#F1E6D2` | `#5A4420` | Calaamadaha sunnaha |
| `tertiary` (macluumaad) | `#2C5F8A` | `#A3C9EE` | Shuruudaha, khilaafka, ogeysiisyada |
| `error` | `#B3261E` | `#F2B8B5` | Khalad, waxa burinaya |

### 2.2 Asalka iyo dusha (Background & Surface)

| Door | Iftiin | Mugdi |
|---|---|---|
| `surface` (asalka shaashadda) | `#FAF7F0` caddaan diiran | `#111412` |
| `surfaceContainerLowest` (kaararka) | `#FFFFFF` | `#0C0F0D` |
| `surfaceContainerLow` | `#F6F2EA` | `#191D1A` |
| `surfaceContainer` | `#F1ECE3` | `#1D221F` |
| `surfaceContainerHigh` | `#EBE6DC` | `#272C29` |
| `surfaceContainerHighest` | `#E5DFD4` | `#323734` |
| `onSurface` (qoraalka) | `#1D1C19` | `#E7E3DA` |
| `onSurfaceVariant` (qoraal labaad) | `#5A564E` | `#BEB8AD` |
| `outline` | `#8A857B` | `#8F8A80` |
| `outlineVariant` (xuduudaha kaararka) | `#DDD7CB` | `#3E433F` |

### 2.3 Midabada macnaha leh (`AppSemanticColors`)

| Token | Iftiin | Mugdi | Isticmaal |
|---|---|---|---|
| `success` / `successContainer` | `#1B7A4A` / `#D3F0DF` | `#7BD9A2` / `#0F5232` | "Sax" ee isbarbardhigga |
| `warning` / `warningContainer` | `#8A5300` / `#FFE3BF` | `#F5BF6B` / `#6A4100` | Makruuh, khalad la sixi karo |
| `illustrationBackground` | `#F1ECE3` | `#1D221F` | Guddiga dhexdhexaadka ah ee sawirka |
| `devNotice` / `onDevNotice` | `#FFF1CC` / `#4A3400` | `#4A3A12` / `#FFE9B0` | Calaamadda "qoraal tijaabo ah" |

### 2.4 Midabada xukunka diiniga (calaamadaha)

Calaamad kasta waxay leedahay **icon + qoraal + midab**; midab keliya waligiis looma isticmaalo (NFR-A11Y-05). Midabadu waxay ka yimaadaan qoysaska kor ku xusan, sidaas darteed isbarbardhiggoodu wuu hagaagsan yahay labada muuqaal.

| Qayb | Icon | Qoys midab |
|---|---|---|
| Rukun, Faral | `foundation_outlined`, `priority_high` | primaryContainer |
| Shardi, Khilaaf culimo | `rule`, `balance` | tertiaryContainer |
| Sunne adag, Sunne (ab'aad), Sunne, La jecel yahay | `star`, `star_half`, `star_outline`, `thumb_up_off_alt` | secondaryContainer |
| Makruuh, Khalad la sixi karo | `do_not_disturb_on_outlined`, `build_circle_outlined` | warningContainer |
| Burisa weysada, Burisa salaadda, Khalad burinaya | `block`, `cancel_outlined`, `error_outline` | errorContainer |
| Sugaya xaqiijin | `hourglass_empty` | surfaceContainerHighest |

> Magacyada Soomaaliga iyo Carabiga ee calaamadaha waa tusaale horumarineed. Ereyada kama dambaysta ah waxaa go'aamin doona dib-u-eegayaasha culimada.

### 2.5 Isbarbardhigga midabada (WCAG)

`test/design_system_test.dart` wuxuu xisaabiyaa isbarbardhigga labada muuqaal: qoraal kasta ≥ 4.5:1, calaamadaha aan qoraalka ahayn ≥ 3:1. Dhammaan waa ay gudbeen.

---

## 3. Qoraalka (Typography)

**Farta (font):** hadda waa farta nidaamka (Roboto / SF Pro; Carabigana farta Naskh ee nidaamka). Farta OFL ee la xirmeeyo waa go'aan dambe (R-T3). Si loo beddelo, waxaa keliya oo la beddelaa `AppTypography.fontFamily`.

| Heer | Cabbir | Miisaan | Dherer sadar (Latin / Carabi) | Isticmaal |
|---|---|---|---|---|
| `headlineMedium` | 28 | 600 | 1.3 / 1.5 | Salaanta Hoyga, boqolkiiba cabbirka qoraalka |
| `headlineSmall` | 24 | 600 | 1.3 / 1.5 | Cinwaanka tallaabada |
| `titleLarge` | 20 | 600 | 1.3 / 1.5 | Cinwaanka app bar-ka |
| `titleMedium` | 17 | 600 | 1.3 / 1.5 | Cinwaanka kaararka |
| `titleSmall` | 15 | 600 | 1.3 / 1.5 | Madaxa qaybaha yaryar |
| `bodyLarge` | 17 | 400 | 1.5 / 1.7 | Qoraalka waxbarashada (aqrinta raaxada leh) |
| `bodyMedium` | 15 | 400 | 1.5 / 1.7 | Qoraal labaad |
| `bodySmall` | 13 | 400 | 1.5 / 1.7 | Qoraal yar oo caawimaad ah |
| `labelLarge` | 15 | 600 | 1.3 | Badhamada, horumarka tallaabada |
| `labelMedium` | 13 | 600 | 1.3 | Calaamadaha, navigation |
| `labelSmall` | 12 | 500 | 1.3 | Summadaha qaybaha ("Qoraalka Carabiga") |
| `arabicRecitation` | 24 | 500 | 2.0 | Akhriska iyo ducooyinka Carabiga (had iyo jeer RTL) |

- Marka luqadda UI ay Carabi tahay, dhererka sadarku wuu kordhaa si xarakaynta (tashkiil) aan loo goyn.
- **Cabbirka qoraalka:** cabbirka dhabta ah = cabbirka nidaamka × goobta app-ka (85 %–160 %), waxaana lagu xaddiday 85 %–200 % (`MaterialApp.builder`).

---

## 4. Masaafada (Spacing)

| Token | Qiime | Isticmaal tusaale |
|---|---|---|
| `xxs` | 4 | Inta u dhexeysa cinwaanka iyo hoos-cinwaanka |
| `xs` | 8 | Inta u dhexeysa icon iyo qoraal |
| `sm` | 12 | Inta u dhexeysa kaararka |
| `md` | 16 | Padding-ka gudaha kaarka |
| `lg` | 24 | Inta u dhexeysa qaybaha |
| `xl` | 32 | Meel bannaan oo weyn (shaashadda dhammaystirka) |
| `xxl` | 48 | — |
| `page` | 20 | Padding-ka dhinacyada bogga |

## 5. Geesaha (Border radius)

Si ula kac ah ayaa loo xaddiday (kaarar aad u wareegsan lama isticmaalo):

| Token | Qiime | Isticmaal |
|---|---|---|
| `sm` | 8 | Calaamadaha, icon tile |
| `md` | 12 | Kaararka, badhamada, goobaha qoraalka |
| `lg` | 16 | Sawirrada, bottom sheet |

## 6. Calaamadaha (Icons)

- Waxaa la isticmaalaa **Material Icons** oo keliya, qaabka *outlined* marka aan la dooran, iyo qaabka *filled* marka la doorto (navigation).
- Cabbirka caadiga ah waa 24; gudaha calaamadaha waa 16–20.
- Fallaadhaha hagidda (`arrow_back`, `arrow_forward`) **way rogmadaan** RTL. Sawirrada waxbarashada **waligood ma rogmadaan**.
- Qaybaha ugu muhiimsan: Weyso `water_drop`, Salaad `mosque`, Waqtiyada `wb_twilight`, Khaladaadka `report`, Tixraacyada `menu_book`, Goobaha `settings`.
- Calaamad muujinaysa qof ama fal cibaado lama isticmaalo.

## 7. Qaybaha (Components) — kooban

Faahfaahin buuxda: [UI_COMPONENTS.md](UI_COMPONENTS.md).

| Qayb | Qaabka |
|---|---|
| **Badhamada** | `FilledButton` (ficilka ugu muhiimsan), `OutlinedButton` (labaad), `TextButton` (saddexaad). Dhererka ugu yar waa 48, geesaha 12. |
| **Kaararka** | `Card`: elevation 0, xuduud `outlineVariant` 1 px, geesaha 12. `NavCard` = icon tile 48 + cinwaan + hal sadar + fallaadh. |
| **App bar** | Asalka `surface`, hoos ma leh, cinwaanku wuxuu ku jiraa bilowga (aan dhexda ahayn), ugu badnaan 2 sadar. |
| **Horumarka** | `LinearProgressIndicator` 4 px hoosta app bar-ka; summad "Tallaabo X / Y". |
| **Navigation** | `NavigationBar` (4 tab, dherer 72) taleefannada; `NavigationRail` ≥ 840 dp. |
| **Codka** | Bar leh badhan wareegsan (dhageyso/jooji/dib u dhageyso), horumar, waqti. Wuu qarsoon yahay haddii cod la xaqiijiyay aanu jirin. |
| **Xaaladaha madhan iyo khaladka** | Goobo 72 leh icon, cinwaan, fariin, iyo badhan ikhtiyaari ah. |

## 8. Dhaqdhaqaaqa (Motion)

| Token | Muddo | Isticmaal |
|---|---|---|
| `fast` | 150 ms | Isbeddel yar |
| `medium` | 250 ms | U gudubka tallaabooyinka |
| `slow` | 400 ms | Soo bixitaanka splash-ka |

- U gudubka bogagga: Android `FadeForwards`, iOS `Cupertino` (isku mid meel kasta).
- Haddii nidaamku codsado "dhaqdhaqaaq yaree" (`disableAnimations`), U gudubka tallaabooyinka iyo splash-ku isla markiiba ayay dhacaan.

## 9. Xeerarka shaashadaha (Responsive)

| Ballac | Qaab |
|---|---|
| < 600 dp | Hal tiir; sawirka tallaabada wuxuu ka sarreeyaa qoraalka. |
| 600–839 dp | Kaararka hub-ka waa 2 tiir. |
| ≥ 720 dp (shaashadda tallaabada) | Laba qaybood: sawirka bilowga, qoraalka dhammaadka. |
| ≥ 840 dp | `NavigationRail` ayaa beddela bar-ka hoose. |
| Dhammaan | Ballaca qoraalka ugu badan waa 720 dp (`ReadableWidth`), wax kasta waa la rogi karaa (scroll), `SafeArea` ayaa la ilaaliyaa (iPhone notch / home indicator). |

## 10. RTL (Carabi)

1. Luqadda Carabiga waxay isbeddeshaa jihada oo dhan (`Directionality` ka timaada locale-ka).
2. Padding-ka iyo toosinta waxay isticmaalaan `EdgeInsetsDirectional` iyo `AlignmentDirectional`.
3. Qoraalka akhriska Carabiga **had iyo jeer** waa RTL oo leh `locale: ar`, xitaa marka UI-gu Soomaali ama Ingiriis yahay.
4. Lakabka sawirka waxaa lagu qasbaa LTR; transform rogaya lama isticmaalo. Bidix waa bidix, midigna waa midig.
5. Jiidista (swipe) tallaabooyinka waxay raacdaa jihada akhriska.
6. Sawirka cirka (bari waa bidix) isma beddelo luqadda.
