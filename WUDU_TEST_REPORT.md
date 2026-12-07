# WUDU_TEST_REPORT — Warbixinta Tijaabooyinka Weysada (Wejiga 5)

Taariikh: 2026-12-07 · Flutter 3.47.7 / Dart 3.13.5 · Windows 11 · Diyaariyay: AI (Claude)

## 1. Natiijada guud

| Amar | Natiijo |
|---|---|
| `dart format --set-exit-if-changed lib test tool` | 0 isbeddel |
| `flutter analyze` | No issues found |
| `flutter test` | **116 / 116 way gudbeen** (71 hore + 45 cusub) |
| `dart run tool/build_app_content.dart --check` | 0 khalad (bundle-ku wuu cusub yahay) |
| `dart run tool/validate_content.dart` | 578 record, 0 khalad, 0 digniin |
| `dart run tool/build_assets.dart` | 104 asset, 0 khalad |
| `flutter build web --release` | Waa dhismay; qabyo AI kuma jirto (eeg §3) |
| App-ka (web, preview) gacan lagu hubiyay | Overview → hab → 11 tallaabo → dhammaystir; mawduucyada; Carabiga |

## 2. Tijaabooyinka cusub (`test/wudu/`)

### `wudu_data_test.dart` (20)

| Shuruud (prompt §14) | Tijaabo |
|---|---|
| JSON parsing | preview wuu furmaa, 11 tallaabo, cinwaan so/en/ar; `LocalizedText` fallback; xog qalloocan waa la dhaafaa, app-ku ma dhaco |
| Kala horraynta tallaabooyinka | taxanaha = `wudu.guide.complete.stepIds`; `stepNumber` kor u socda |
| Faralka / Faral iyo Sunno | Faralka = 5 tallaabo `fard` ah oo isla horraynta ah; waa isla objects-ka (lama koobiyeyn) |
| Tallaabo maqan | taxanaha oo dhan waa la joojiyaa (godad ma jiraan) |
| Ka reebidda nuxurka aan la ansixin | channel release wuxuu tuuraa wax kasta oo aan la ansixin; wuxuu hayaa kuwa la ansixiyay; `assets/app_content/wudu.json` 0 record aan la ansixin; `check()` wuxuu diidaa record aan la ansixin iyo diiwaangelinta `assets/content`; faylasha la soo saaray way cusub yihiin; kaliya repository-ga ayaa soo dejiya xogta preview-ga (gadaal `if (kContentPreview)`); `kContentPreview == false` tijaabooyinka |
| Offline | repository-gu wuxuu ka akhriyaa AssetBundle (shabakad la'aan); asset maqan → nuxur madhan, crash ma jiro |
| Isku xidhka sawirrada | `wash_arms` → gacan midig + bidix; wejiga → sawirkiisa oo keliya; sawirrada isbarbardhigga lama isticmaalo; wax la sawiri karo ma jiro (lama ansixin); alt-text so/en/ar sawir kasta |
| Isku xidhka codka | duubis la ciyaari karo ma jirto ilaa la ansixiyo |
| Carabiga | qoraalka recitation-ka waa sida faylka asalka ah xaraf-xaraf |
| Tixraacyada | `cit.quran.5_6` → `5:6`, isha waa la helaa, `locatorVerified == false` |
| Horumarka | encode/decode, qiimayaal qalloocan (JSON khaldan, liis, tiro taban) |

### `wudu_screens_test.dart` (19)

| Shuruud | Tijaabo |
|---|---|
| Overview | 8-da magac ee Soomaaliga; Ducada → Carabiga |
| Mawduucyada | Shuruudaha weysada + *Shardi · شرط* + banner-ka preview |
| Production | 9 route oo dhan → "Wuxuu sugayaa ansixinta culimada", banner ma jiro, bog tallaabo ma jiro |
| Hore / Xiga | habka Faralka: 1/5 → 2/5 → 1/5; "Waxa waajibka ah (ugu yar)" waa muuqdaa, "Sida dhammaystiran" ma muuqdo |
| Habka dhammaystiran | *Sunno · سنة*, "Sida dhammaystiran", Bismillah Carabi |
| Doorasho toos ah | liiska → "Dhaqidda wejiga" → 6/11 |
| Beddelka habka | 11 → 5 tallaabo |
| Kaydinta horumarka | `progress.wudu.complete` = {lastIndex 2, 2 la dhammeeyay}; LastPosition; "Ka sii wad tallaabo 3" → 3/11 |
| Dib u bilow | horumarka waa la tirtiray; luqadda, mugdiga iyo textScale 1.3 waa sideedii |
| Dhammaystir | Dhammee → shaashadda dhammaystirka + digniinta; `finished: true`; LastPosition = null; "Ku celi" → 1/5 |
| Navigation-ka dhammaystirka | "U gudub barashada salaadda" → `/salah` |
| Sawirrada | placeholder + alt-text manifest-ka; badhamada 1/2 waxay beddelaan alt-ka (midig → bidix); sawir la ansixiyay (SVG) waa la sawiraa, waa LTR xitaa Carabiga |
| Tixraacyada | "Tixraacyada (3)" → `5:6` → bogga faahfaahinta + "Lama xaqiijin" |
| Beddelka luqadda / RTL | en "Intention" → ar "النية" (RTL); Carabiga calaamaddu waa "فرض" oo keliya |
| Carabiga | shahaadada oo xaraf-xaraf ah so/en/ar, had iyo jeer RTL |
| Iftiin / mugdi | tallaabada 11 + dhammaystirka, exception la'aan (2 tijaabo) |
| Cabbirka qoraalka | 320×640, textScale 1.6: liiska + 11-ka tallaabo + dhammaystirka, overflow la'aan |

### `wudu_audio_test.dart` (6)

| Shuruud | Tijaabo |
|---|---|
| Play / pause / replay / progress | loading → ready → playing → paused → replay → completed (position = duration) |
| Duubis maqan | load wuu fashilmaa → `unavailable`, play waxba ma sameeyo |
| Cod isku dul ma ciyaaro | B play → A pause; `stopAll` |
| Joojin marka laga baxo | dispose → stop + dispose engine |
| Shaashadda | duubis la ansixiyay ma jirto → controls ma jiraan |
| Shaashadda (duubis la ansixiyay, fake engine) | 2 controls; play; ka bixidda → stop + dispose |

### Tijaabooyinkii hore ee la cusboonaysiiyay

`learning_components_test.dart` iyo `navigation_test.dart` waxay hadda isticmaalaan
taxanaha dhabta ah (11 tallaabo, "Sida Loo Weysaysto", shaashadda dhammaystirka).
`helpers.dart` wuxuu siiyaa tijaabooyinka xogta preview-ga, wuxuuna ku darayaa 6 route oo
cusub liiska "all routes render" (so/en/ar × iftiin/mugdi, 200 % qoraal, telefoon yar).

## 3. Hubinta production-ka (build)

| Dhismo | `grep -c "Qalbigaaga ku go"` main.dart.js | Cabbir |
|---|---|---|
| `flutter build web --release` | **0** | 3 670 977 B |
| `… --dart-define=BAROSALAADA_CONTENT_PREVIEW=true` (hubinta lidka ah) | 1 | 3 828 343 B |

`source_verification_pending` wuxuu ka muuqdaa hal mar dhismaha release-ka. Waa koodhka
enum-ka `ContentStatus`, ma aha nuxur.

## 4. Tijaabooyinka aan halkan lagu samayn karin

| Tijaabo | Sabab |
|---|---|
| Android badhanka dib-u-noqoshada / iOS Safe Area qalab dhab ah | Qalabka kaliya ee la heli karo waa Edge (web). Gradle-ka Android-ka wuxuu hore u lahaa dhibaato loopback ah. Widget tests (`pageBack`, `SafeArea` ee bar-ka hoose) iyo tijaabooyinkii Wejiga 2 ayaa daboolaya caqliga. |
| Ciyaarista cod dhab ah | Duubis la ansixiyay iyo engine native ah midna ma jiro. Caqliga lifecycle-ka waxaa lagu tijaabiyay fake engine. |
| Sawirro dhab ah (WebP) | Midna ma jiro. Sawirka la ansixiyay waxaa lagu tijaabiyay SVG jira (`marker_correct.svg`). |
| Screen reader dhab ah (TalkBack/VoiceOver) | Lama heli karo. Semantics (labels, header, alt-text) waxaa lagu hubiyay widget tests. |
| Waxqabadka qalab daciif ah | Lama heli karo. Xogta waxaa la akhriyaa hal mar (FutureProvider), sawirradana `Image.asset` / `SvgPicture.asset` ayaa cache gareeya. |
