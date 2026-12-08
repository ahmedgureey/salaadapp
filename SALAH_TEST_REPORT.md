# SALAH_TEST_REPORT — Tijaabooyinka Marxaladda 7

Taariikh: 2026-12-08 · Branch: `phase-7-salah`

## 1. Amarrada iyo natiijooyinka

| Amar | Natiijo |
|---|---|
| `dart format --set-exit-if-changed lib test tool` | 85 fayl, 0 beddel |
| `flutter analyze` | No issues found |
| `dart run tool/validate_content.dart` | 578 record, 0 khalad, 0 digniin |
| `dart run tool/build_app_content.dart --check` | wudu 0 khalad; salah 65 record, 221 tallaabo (0 la ansixiyay) |
| `flutter test` | **197 tijaabo, dhammaan way gudbeen** (152 hore + 45 cusub) |

## 2. Tijaabooyinka cusub

### `test/salah/salah_data_test.dart` (22)

- Xiriirada oo dhan way xalliyaan (`validate()` = madhan); kaliya `salah.mistake.*` ayaa dib loo dhigay.
- Tallaabooyinku waxay ka akhriyaan action-ka; bundle-ku kuma celiyo beeraha action-ka.
- 5 salaadood, tix sax, 2/4/4/3/4 = 17 rakcadood.
- Rukumada rakcad kasta oo tix sax ah; furitaanka rakcadda 1aad oo keliya; niyad akhris la'aan.
- Suurad rakcadaha 1–2 oo keliya.
- Qunuud: Subax r2, i'tidaalka kadib, sujuudda ka hor, meel kale ma jiro, sunnah ab'ad.
- Tashahhud koowaad: r2 ee salaadaha 3/4 rakcadood.
- Xiritaanka: fadhiga → tashahhud → salawaat → duco → salaan 1 → salaan 2.
- Kor/hoos rakcad kasta wuxuu raacaa xogta salaadda.
- Tuma'ninah: 5-ta action oo keliya.
- Kala-saarku waa rukn/sunnah_abad/sunnah_hayah.
- Carabiga = qoraalka asalka ah, shakal leh.
- Sawirada ku xiran action (dib loogu isticmaalo); wax la muujin karo ma jiro; haweenka: madhan (ma jiro beddel rag).
- Cod la ciyaari karo ma jiro.
- Release: faylka `salah.json` madhan; qabyo lagu akhriyo channel release → waxba; tix hal tallaabo ka maqan tahay → la qariyaa; action aan la ansixin → salaadaha isticmaala waa la qariyaa.

### `test/salah/salah_draft_art_test.dart` (5)

- Tallaabo kasta oo salaadaha shanta ah iyo hagaha sahwiga waxay leedahay sawir tijaabo ah (rag).

- Sawir kasta oo tijaabo ah wuxuu leeyahay asset salaadeed oo jira, aan la ansixin, oo aan ahayn haween.
- Doorashada haweenka marna sawirka tijaabada ah ma helo.
- SVG-yadu ma laha `<text>`, `<image>`, `<marker>`, `stroke-dasharray` ama `<script>`.
- Sawirada waxaa la akhriyaa kaliya marka `kContentPreview` uu run yahay; `art_drafts` kuma jiro `pubspec.yaml`.

### `test/salah/salah_screens_test.dart` (18)

- Hub: 8-da summadood ee Soomaaliga.
- Shuruudaha: labada topic (waajibnimada + ansaxnimada) + banner preview.
- Khaladaadka: gelid oo keliya (Marxaladda 8).
- Liiska salaadaha: 5 salaadood, hordhac, "2/3/4 rakcadood", Bilow ×5, Dooro rakcada ×5; horumar kaydsan → "Ka sii wad tallaabo 8".
- Hagaha: magaca salaadda, "Rakcada 1 ee 2 · Tallaabada 1 ee 14", "Tallaabo 1 / 31", bar horumar, sawir, Hore/Xiga.
- Qunuud: Subax r2 tallaabada 8, "Sunne (ab'aad) · سنة بعض", qoraalka Carabiga.
- Ruku: "Rukun · ركن" + xusuusinta degganaanta.
- Maqrib: r1 "Kor", r3 "Hoos".
- Carabi RTL oo qoraal sax ah; codka qarsoon (duubis ma jirto).
- Chips rakcadda: Cishe → Rakcada 4.
- Liiska tallaabooyinka faahfaahinta → tallaabo 20.
- Haween: ogeysiis sugitaan, `pref.salah.gender = female`, meel-hayaha sawirka.
- "Xiga" wuxuu kaydiyaa horumar; luqad beddel kadib wuu jiraa ("Continue at step 3").
- Dib u bilow: kaliya salaaddaas; theme-ka iyo salaadaha kale lama taabto.
- Dhammee → shaashad dhammaystir (barasho oo keliya), badhamada, `finished = true`, "Dooro salaad kale".
- Sahw: hordhaca + hagaha "Tallaabo 1 / 5".
- Production: 14 route salaadeed oo dhan → "sugaya ansixinta", banner preview ma jiro.

## 3. Tijaabooyinka hore ee la cusboonaysiiyay

| Fayl | Beddel | Sabab |
|---|---|---|
| `test/helpers.dart` | `salahContent` override (preview default), `previewSalahContent`, `releaseSalahContent`; route-yo cusub `prayerDone`, `prayerGuide('dhuhr', 40)` | Shaashaduhu hadda xog dhab ah ayay akhriyaan |
| `test/learning_components_test.dart` | tirooyinka tallaabooyinka (Maqrib r3 = tallaabo 26/40; Casar 5/50) | placeholders-kii 3 tallaabo/rakcad waa la beddelay |
| `test/navigation_test.dart` | "Sida Loo Tukado" (hub); `prayerGuide/Rakahs/Done('xyz')` → Not Found | summad cusub; aqoonsi khaldan |

Tijaabada navigation-ka ee route kasta (so/en/ar × light/dark, telefoon yar + 200% qoraal, Carabi + qoraal ugu weyn) waxay hadda martaa dhammaan shaashadaha salaadda ee xogta leh. Hal overflow (kaarka salaadda, 200% qoraal) ayaa la helay oo la saxay.

## 4. Wax aan tijaabadu daboolin

- Ciyaarista cod dhab ah: duubis la ansixiyay ma jiro, sidaa darteed kaliya qarinta badhamada ayaa la tijaabiyay (ciyaarista iyo joojinta waxaa tijaabiyay `test/wudu/wudu_audio_test.dart` ee isla `RecitationBlock`).
- Sawir dhab ah: midna lama ansixin, sidaa darteed kaliya meel-hayaha ayaa la arkay.
- Saxnaanta fiqhiga: culimada ayaa go'aamiya.
