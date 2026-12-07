# WUDU_MISTAKES_TEST_REPORT — Warbixinta Tijaabooyinka (Wejiga 6)

Taariikh: 2026-12-07 · Flutter 3.47.7 / Dart 3.13.5 · Windows 11 · Diyaariyay: AI (Claude)

## 1. Natiijada guud

| Amar | Natiijo |
|---|---|
| `dart format --set-exit-if-changed lib test tool` | 0 isbeddel |
| `flutter analyze` | No issues found |
| `flutter test` | **152 / 152 way gudbeen** (116 hore + 36 cusub) |
| `dart run tool/validate_content.dart` | 578 record, 0 khalad, 0 digniin |
| `dart run tool/build_content.dart` | 0 khalad, dukumeentiyada la soo saaray isma beddelin |
| `dart run tool/build_assets.dart` | 104 asset, 0 khalad |
| `dart run tool/build_app_content.dart --check` | 52 record (0 la ansixiyay), 0 khalad |
| `flutter build web --release` | Waa dhismay: `Xusulka oo aan la dhaqin` 0, `mumakkin` 0, PNG qabyo 0 |
| Browser (preview 8081, 375×812) | Liiska khaladaadka, faahfaahinta (sax/khalad, saamayn, sixitaan), shakiga (qaacidada RTL) |

## 2. Tijaabooyinka cusub

### `test/wudu/wudu_mistakes_data_test.dart` (20)

| Shuruud (§15) | Tijaabo |
|---|---|
| JSON validation | 11 khalad, isla horraynta mawduuca; beeraha so/en/ar; `remainsValid` la yaqaan; midna lama ansixin; metadata-da faylka asalka ah |
| Reference mapping | tixraac kasta → citation → source |
| Classification | kooxaha (burinaya, la sixi karo, makruuh); makruuh/sunno waligood burinaya ma aha; kooxuhu isma diidaan |
| Correct/incorrect mapping | 6 lammaane → khaladkooda, `pairWith`, `check`/`cross`/`caution`, alt-text; lammaanayaasha arm/ankle lama xidhin; tartiibta sawir ma leh; niyadda → SVG sharraxaad; midna lama muujin karo |
| Cross-module | wejiga, gacmaha, lugaha, madaxa → khaladkooda; Bismillah → midna |
| Nullifier conditions/exceptions | 4 burin `naqid` + tixraac; "mumakkin"/"exception" qoraalka ku jira; `conditions/exceptions/examples` way furmaan (xog qalloocan waa la dhaafaa) |
| Doubts | qaacidada Carabiga xaraf-xaraf; 2 item shaki; khilaafka hilibka geela (labada `scope`) |
| Exclusion of unapproved content | channel release: khalad 0, burin 0; `assets/app_content/wudu.json` khalad 0 |

### `test/wudu/wudu_mistakes_screens_test.dart` (16)

| Shuruud | Tijaabo |
|---|---|
| Mistake categories | 9 qaybood oo nuxur leh; qaybaha madhan lama muujiyo; 11 cinwaan; banner preview |
| Shaandhayn | "Waxyaabaha makruuhka ah" → 2 khalad; "Dhammaan" → dhammaan |
| Mistake detail | 10-ka qaybood; "Khalad 1 / 11"; ✓/✗ icon + eray + qoraal; 2 placeholder; tixraac la furo (5:6); "Hore" waa xidhan yahay; "Xiga" → 2/11; dib → liiska |
| Responsive | 900 px dhinac-dhinac; 400 px kor-hoos |
| Makruuh | "Digniin" + icon `error`, ✗ ma jiro, "Weysadu way ansaxdaa" |
| Missing asset | khalad sawir la'aan: qoraal oo keliya; sawir la ansixiyay oo fayl maqan: placeholder, exception ma jiro |
| Cross-module + progress | tallaabo 6 → khaladka wejiga → dib → "Tallaabo 6 / 11", `lastIndex` 5; tallaabo khalad la'aan: qayb ma jirto |
| Nullifiers | 4 × "Burisa weysada", "mumakkin", xidhiidhada; shakiga: qaacidada RTL + turjumaad + waswaas |
| Non-nullifiers | "Matag.", timo/ciddiyo, "Khilaaf culimo" |
| Production | 5 route → "Wuxuu sugayaa ansixinta culimada", banner ma jiro |
| Language / RTL | en "Correct"/"Incorrect"/"Mistake 1 of 11"; ar cinwaan RTL, "صحيح" |
| Light / Dark | 5 shaashadood × 2 muuqaal, exception ma jiro |
| Text size | 320×640, textScale 1.6: liiska, 11-ka faahfaahin, 3-da shaashadood ee burinta, overflow ma jiro |

Sidoo kale `test/helpers.dart` wuxuu ku daray 4 route liiska "all routes render"
(so/en/ar × iftiin/mugdi, qoraal 200 %, telefoon yar).

## 3. Offline

Xogtu waxay ka timaadaa `AssetBundle` (release) ama const la isku dhex dhisay (preview);
shabakad looma baahna. Tijaabada offline ee Wejiga 5 (`wudu_data_test.dart`) way
daboolaysaa isla repository-ga.

## 4. Tijaabooyinka aan halkan lagu samayn karin

| Tijaabo | Sabab |
|---|---|
| Sawirro dhab ah oo isbarbardhig ah | 16-ka sawir midna ma jiro; placeholder iyo xaaladda fayl maqan ayaa la tijaabiyay |
| Android/iOS qalab dhab ah (badhanka dib, Safe Area) | Qalab ma jiro; web (Edge) iyo widget tests oo keliya |
| Screen reader dhab ah (TalkBack/VoiceOver) | Lama heli karo; Semantics (header, label-ka guddiyada) waxaa lagu hubiyay koodhka iyo tijaabooyinka |
| Hubinta saxnaanta diiniga | Culimo ayaa samaynaya (`RELIGIOUS_REVIEW_CHECKLIST.md`); AI ma ansixin karo |
