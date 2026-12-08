# SALAH_ASSET_CHECKLIST — Sawirada iyo codadka salaadda (Marxaladda 7)

> Sawir iyo cod midna lama ansixin. App-ku wuxuu muujiyaa oo keliya sawir `approvalStatus: approved` + `bundled: true` ah iyo cod `recordingStatus: approved` ah. Haddii kale: meel-haye dhexdhexaad ah (sawir) ama badhamo qarsoon (cod). **Wax lama beddelo, wax lama abuuro.**

## 1. Sawirada (`ASSET_MANIFEST.json`, moduleId `salah.module`)

Wadarta: **43** · la ansixiyay: **0** · bundled: **0** · faylka jira: **2** (labada explainer SVG, `generationStatus: generated`) · maqan: **41**.

Sawirada waxay ku xiran yihiin **action-ka**, ma aha tallaabada, sidaas darteed isla sawirka ayaa muuqda salaad kasta iyo rakcad kasta (tusaale `img.salah.sujud` → `sujud_first` + `sujud_second` ee 17-ka rakcadood).

### Sawirada tijaabada ee code-ka lagu sawiray (preview kaliya)

31 sawir oo SVG ah (23 tallaabo + 8 faahfaahin) ayaa lagu sawiray code bilaash ah: `art_drafts/svg/salah_steps_svg.dart` → `art_drafts/svg/salah_*.svg`. Magaca faylku wuxuu la mid yahay stem-ka `filePath` ee manifest-ka, sidaas darteed `tool/build_app_content.dart` wuxuu ku xiraa assetId-ga oo wuxuu qoraa `lib/core/content/preview/salah_draft_art.g.dart` (`kSalahDraftSvg`).

- **Lama ansixin, culimo ma eegin.** Manifest-ka waxba lagama beddelin: weli `not_approved`, `bundled: false`. Kuma jiraan `pubspec.yaml`.
- Waxay muuqdaan **kaliya** dhismaha `--dart-define=BAROSALAADA_CONTENT_PREVIEW=true`. Dhismaha caadiga ah/release-ka wuxuu muujiyaa placeholder-ka (map-ku waa tree-shaken).
- Qaab kasta wuxuu raacayaa qoraalka `alt` ee manifest-ka; wax cusub laguma darin. Waa sawir fudud oo calaamad ah, ma aha tilmaan sax ah oo jir ahaaneed.
- **Rag kaliya.** Doorashada haweenka waxay muujinaysaa placeholder-ka; sawirka ragga ma beddelo.
- Sawirada Marxaladda 8 (sax/khalad) lama samayn.
- **Meel kasta oo tallaabo ah hadda sawir ayay leedahay** (preview, rag). Tijaabada `salah_draft_art_test.dart` ayaa hubisa in tallaabo kasta oo salaad iyo sahw ah ay sawir leedahay.
- Sidoo kale 32-ka sawir ee tijaabada weysada (`wudu_*.svg`, `kWuduDraftSvg`) ayaa branch-kan la keenay.

### Meelaha sawirka ka maqnaa ee la buuxiyay

Tallaabooyinkan sawir uma lahayn (placeholder ayaa ka muuqday). Sawirka waxaa laga doortay qoraalka `movement` ee xogta, xukun cusub lama abuurin. Isbeddelka waxaa lagu sameeyay `tool/assets/inventory.dart` → `ASSET_MANIFEST.json`.

| Tallaabo | Sawirka | Sababta (xogta) |
|---|---|---|
| istiftah, ta'awwudh, Faatixa, Aamiin, suurad | `img.salah.qiyam` (hore u jiray) | waxaa lagu akhriyaa qiyaamka: "Standing; no movement" |
| ducada salaanta ka hor (`final_dua`) | `img.salah.tashahhud_final` (hore u jiray) | isla fadhiga salliga, oo horeba sawirkan u isticmaalay |
| salaanta sahwiga | `img.salah.taslim_right` + `taslim_left` (hore u jiray) | "Head right, then left." |
| niyadda | **`img.salah.niyyah`** (cusub) | "standing figure with a heart symbol" |
| tashahhudka ka hor sahwiga | **`img.salah.sahw_tashahhud`** (cusub) | "Sit in iftirash, since prostrations are still due" |
| fadhiga labada sujuud ee sahwiga | **`img.salah.sahw_sitting`** (cusub) | "Upward arrow (sujud → sitting)" |

Culimadu ha xaqiijiyaan: ducada dambe sawirkeeda farta murdisada waa kor u taagan tahay (sida tashahhudka dambe).

### Tallaabooyinka (role `step`) — 23 (20 hore + 3 cusub)

| assetId | contentIds | xaalad |
|---|---|---|
| img.salah.standing_before | salah.item.validity_conditions | maqan, lama ansixin |
| img.salah.takbir | salah.action.takbiratul_ihram | maqan, lama ansixin |
| img.salah.raising_hands | takbiratul_ihram, item.hayat | maqan, lama ansixin |
| img.salah.qiyam | salah.action.qiyam | maqan, lama ansixin |
| img.salah.hand_placement | qiyam, item.hayat | maqan, lama ansixin |
| img.salah.ruku | salah.action.ruku | maqan, lama ansixin |
| img.salah.rising_from_ruku | salah.action.itidal | maqan, lama ansixin |
| img.salah.itidal | salah.action.itidal | maqan, lama ansixin |
| img.salah.moving_to_sujud | salah.action.sujud_first | maqan, lama ansixin |
| img.salah.sujud | sujud_first, sujud_second | maqan, lama ansixin |
| img.salah.jalsa | salah.action.jalsa_between | maqan, lama ansixin |
| img.salah.rising_next_rakah | salah.action.jalsat_istiraha | maqan, lama ansixin |
| img.salah.tashahhud_first | salah.action.first_tashahhud | maqan, lama ansixin |
| img.salah.iftirash | jalsa_between, first_tashahhud | maqan, lama ansixin |
| img.salah.tawarruk | salah.action.final_sitting | maqan, lama ansixin |
| img.salah.tashahhud_final | final_tashahhud, salawat_final | maqan, lama ansixin |
| img.salah.qunut | salah.action.qunut | maqan, lama ansixin |
| img.salah.taslim_right | salah.action.taslim_first | maqan, lama ansixin |
| img.salah.taslim_left | salah.action.taslim_second | maqan, lama ansixin |
| img.salah.sujud_sahw | guide.sahw, sahw first/second sujud | maqan, lama ansixin |
| img.salah.niyyah | salah.action.niyyah | maqan, lama ansixin (cusub) |
| img.salah.sahw_tashahhud | salah.sahw.step.after_tashahhud | maqan, lama ansixin (cusub) |
| img.salah.sahw_sitting | salah.sahw.step.sitting | maqan, lama ansixin (cusub) |

### Faahfaahin (role `detail`) — 8

`img.salah.index_finger`, `detail_ruku_hands`, `detail_sujud_hands`, `detail_sujud_toes`, `detail_sujud_knees`, `detail_sujud_forehead`, `detail_sujud_elbows`, `detail_sujud_contact` — dhammaan maqan, lama ansixin. Hagaha ayaa muujin doona (chips 1, 2, …) marka la ansixiyo.

### Sax/khalad iyo explainers — 12 (Marxaladda 8)

6 lammaane `comparison_correct`/`comparison_incorrect` (gaze, ruku, itidal, forehead, feet) iyo 2 explainer (`explain_salah_tumaninah.svg`, `explain_salah_recitation_audible.svg` — faylasha way jiraan, lama ansixin). Marxaladda 7 ma muujiso; waxay u yaalliin qaybta khaladaadka.

### Tallaabooyin sawir la'aan ah (xogta)

`niyyah`, `istiftah`, `taawwudh`, `ameen`, `surah`, `salawat_final`, `final_dua` — `illustrationSpecId: null` ama sawir manifest kuma jiro. Hagaha wuxuu muujiyaa meel-haye + qoraalka dhaqdhaqaaqa (`movement`).

## 2. Haweenka (gender variants)

- Xogta waa diyaar: `IllustrationAsset.gender` (`male` / `female` / null) iyo `SalahGender` (doorasho la kaydiyo, `pref.salah.gender`).
- **Sawir haween ah midna ma jiro.** 40-ka sawir dhammaan waa qof rag ah (alt: "The man …"), `gender` lama qorin → waxaa loo tixgeliyaa rag.
- Marka "Naag" la doorto: meel-haye + "Sawirada haweenka weli lama diyaarin. Qof kale lagama beddelo meeshooda." — sawir rag ah lama muujiyo (tijaabo ayaa hubisa).
- Qoraal: faahfaahinta gaarka u ah haweenka (tusaale cawrada, xubnaha isku haynta rukuuca/sujuudda) weli xogta kuma jirto → "waxay sugaysaa qoraalka culimada". Eeg D-04 ee `salah.item.validity_conditions`.

**Waxa loo baahan yahay:** sawir haween ah (u dhigma 28-ka step/detail) oo `gender: "female"` leh, iyo qoraal culimo.

## 3. Codadka (`AUDIO_MANIFEST.json`)

28 akhris ayaa salaadda ku jira, dhammaan `recordingStatus: not_recorded`. Cod artificial (TTS) lama samayn. Badhamada codka waa qarsoon yihiin ilaa duubis la ansixiyay la helo.

`takbir`, `istiftah_wajjahtu`, `istiftah_baid`, `taawwudh`, `fatiha`, `ameen`, `surah_ikhlas`, `surah_kawthar`, `surah_asr`, `ruku_tasbih`, `ruku_tasbih_wabihamdih`, `itidal_tasmi`, `itidal_tahmid_wa`, `itidal_tahmid`, `sujud_tasbih`, `sujud_tasbih_wabihamdih`, `between_sujud_short`, `between_sujud_long`, `tashahhud_ibn_abbas`, `tashahhud_ibn_masud`, `tashahhud_minimum`, `salawat_minimum`, `salawat_ibrahimiyyah`, `final_dua_four`, `qunut`, `qunut_salawat`, `taslim_minimum`, `taslim`.

Qoraalka duubista: `AUDIO_RECORDING_SCRIPT.md`.

## 4. Si loo daro sawir/cod la ansixiyay

1. Dhig faylka `filePath` ee manifest-ka.
2. Manifest: `approvalStatus: "approved"`, `bundled: true` (cod: `recordingStatus: "approved"`), magacyada dib-u-eegayaasha.
3. `dart run tool/build_assets.dart` (haddii loo baahdo) ka dibna `dart run tool/build_app_content.dart`.
4. `flutter test`.
