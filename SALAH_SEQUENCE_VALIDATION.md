# SALAH_SEQUENCE_VALIDATION — Hubinta tixda salaadaha (Marxaladda 7)

> **Xaalad:** Dhammaan xogtu waa qabyo AI ka caawisay (`source_verification_pending`). Culimo dib uma eegin, lamana ansixin. Warbixintani waxay hubisaa **qaab-dhismeedka** iyo **xiriirada xogta**, ma aha saxnaanta fiqhiga. Saxnaanta fiqhiga waxaa go'aamiya culimada (eeg `SALAH_RELIGIOUS_REVIEW.md`).

## 1. Sida loo hubiyay

| Heer | Qalab | Natiijo |
|---|---|---|
| Xogta asalka ah (`assets/content/`) | `dart run tool/validate_content.dart` | 578 record, 0 khalad, 0 digniin |
| Bundle-ka app-ka | `dart run tool/build_app_content.dart --check` | 65 record salaad, 221 tallaabo, 0 khalad |
| Xiriirada (runtime) | `SalahContent.validate()` | 0 dhibaato (preview bundle) |
| Xeerarka tixda | `test/salah/salah_data_test.dart` (22 tijaabo) | Dhammaan way gudbeen |

Xeerarka tijaabada lagu qoray si madax-bannaan ayaa loo qoray (lagama soo koobin generator-ka `tool/content/generator.dart`), iyagoo ka soo jeeda `RELIGIOUS_VERIFICATION_REPORT.md`.

## 2. Xiriirada la hubiyo (`SalahContent.validate()`)

1. Module → topics iyo guides oo dhan way jiraan.
2. Topic → items way jiraan (ama waa `salah.prayer.*`). Aqoonsiyada `salah.mistake.*` waa Marxaladda 8: waxaa lagu soo warramaa `deferredIds`, lagumana tiriyo khalad.
3. Prayer → sequence wuu jiraa; `prayerId` iyo `rakahCount` way isku mid yihiin; tirada rakcadaha = `rakahCount`.
4. `aloudRakahs` waxay ku jiraan 1..n.
5. Tallaabo kasta: `prayerId` sax, `rakah` = booska rakcada, `stepInRakah` 1..k is-xigta, `stepNumber` 1..N is-xigta (salaadda oo dhan).
6. Tallaabo kasta `actionId` wuxuu tilmaamaa action jira (haddii kale tixda oo dhan waa la qariyaa).
7. `recitationIds` oo dhan (actions, items, tallaabooyin, sahw) waxay tilmaamaan akhris jira oo qoraal Carabi leh.
8. `citationIds` oo dhan way jiraan; citation kasta `sourceId` jira ayuu leeyahay.
9. Sawir kasta (`ASSET_MANIFEST.json`) `contentIds`-kiisu waa aqoonsiyo la yaqaan (ama `salah.mistake.*` = Marxaladda 8).
10. Cod kasta (`AUDIO_MANIFEST.json`) wuxuu tilmaamaa akhris jira.
11. Hagaha Sahwiga: tallaabooyinkiisu way jiraan, `stepNumber` waa 1..5.

## 3. Xeerarka tixda (tijaabooyinka)

| Xeer | Natiijo |
|---|---|
| 5 salaadood, tixdan: fajr, dhuhr, asr, maghrib, isha | ✅ |
| Rakcadaha: 2 + 4 + 4 + 3 + 4 = **17** | ✅ |
| Rakcad kasta waxay ku bilaabataa `qiyam`; Faatixo hal mar; ruku → i'tidal → sujud → jalsa → sujud | ✅ |
| Rakcadda 1aad oo keliya: qiyam → niyyah → takbiratul ihram → istiftah | ✅ |
| Niyadda: rukun, **akhris (eray carrab) la'aan** — eray niyad oo waajib ah lama soo bandhigo | ✅ |
| Suurad (Faatixada kadib) rakcadaha 1 iyo 2 oo keliya | ✅ |
| Qunuudka: **Subax, rakcadda 2aad, isla markiiba i'tidaalka kadib, sujuudda ka hor**; meel kale ma jiro; `sunnah_abad` | ✅ |
| Tashahhudka koowaad: rakcadda 2aad ee salaadaha 3 iyo 4 rakcadood oo keliya, rakcadda dhammaadkeeda; `sunnah_abad`; Subax kuma jiro | ✅ |
| Rakcadda ugu dambaysa: sujuudda 2aad kadib → final_sitting → final_tashahhud → salawat_final → final_dua → taslim_first → taslim_second | ✅ |
| Salaanta 1aad = rukun; salaanta 2aad = sunnah hay'ah | ✅ |
| Kor/hoos: Faatixada rakcad kasta waxay raacdaa `aloudRakahs` ee salaadda (Subax 1–2 kor; Duhur/Casar hoos; Maqrib 1–2 kor, 3 hoos; Cishe 1–2 kor, 3–4 hoos) | ✅ |
| Degganaanta (tuma'ninah) waxaa lagu calaamadeeyay: ruku, i'tidal, sujud_first, jalsa_between, sujud_second (= afarta meelood ee `salah.item.tumaninah`) | ✅ |
| Kala-saarka tallaabooyinku waa: rukn, sunnah_abad, sunnah_hayah | ✅ |
| Qoraallada Carabiga = isla qoraalka `recitations.json` (aan la beddelin), shakal leh | ✅ |

## 4. Kala-soocidda actions iyo sequences

`salah_actions.json` (22 action) waa isha kaliya ee sharraxaadda, akhrisyada iyo sawirada. Tixaha (`sequences/*.json`) waxaa dhaliya `tool/build_content.dart`. Bundle-ka app-ka (`build_app_content.dart`) wuxuu tallaabo kasta ka tirtiraa beeraha la mid ah action-ka (`kActionFields`), sidaas darteed tallaabadu waxay sheegtaa oo keliya: **action-ka, meesha (rakcad/tallaabo), xusuus meeleed (`occurrenceNote`) iyo qaabka akhriska (`recitationMode`)**. App-ku (`SalahEntry`) wuxuu beeraha kale ka akhriyaa action-ka. Tijaabo ayaa hubisa in bundle-ku aanu ku celin `description`/`recitationIds` tallaabooyinka.

## 5. Ilaalinta production

- `assets/app_content/salah.json` (release): **0 record** — wax la ansixiyay ma jiro.
- Tix waxaa la geliyaa release oo keliya haddii iyada **iyo tallaabooyinkeeda oo dhan** la ansixiyay (`releaseOnly` + `check`).
- App-ka dhexdiisa (`SalahContent.parse`, channel release): tallaabo hal ah oo aan la ansixin ama action aan la ansixin → salaaddaas oo dhan waa la qariyaa (tijaabo: Maqrib oo hal tallaabo ka maqan tahay waa la qariyaa, Subax waa la muujiyaa; qunuud aan la ansixin → Subax waa la qariyaa).
- Preview (`lib/core/content/preview/salah_preview.g.dart`) waxaa la akhriyaa oo keliya marka `--dart-define=BAROSALAADA_CONTENT_PREVIEW=true`; dhismeyaasha kale waa laga saaraa (tree-shaking).

## 6. Tixda salaad kasta (sida xogta ay hadda tahay)

### Salaadda Subax (`fajr`) — 2 rakcadood, 31 tallaabo

| Rakcad | Tallaabooyin | Akhris | Tallaabooyinka (actionId) |
|---|---|---|---|
| 1 | 14 | aloud | qiyam → niyyah → takbiratul_ihram → istiftah → taawwudh → fatiha → ameen → surah → ruku → itidal → sujud_first → jalsa_between → sujud_second → jalsat_istiraha |
| 2 | 17 | aloud | qiyam → taawwudh → fatiha → ameen → surah → ruku → itidal → qunut → sujud_first → jalsa_between → sujud_second → final_sitting → final_tashahhud → salawat_final → final_dua → taslim_first → taslim_second |

### Salaadda Duhur (`dhuhr`) — 4 rakcadood, 50 tallaabo

| Rakcad | Tallaabooyin | Akhris | Tallaabooyinka (actionId) |
|---|---|---|---|
| 1 | 14 | silent | qiyam → niyyah → takbiratul_ihram → istiftah → taawwudh → fatiha → ameen → surah → ruku → itidal → sujud_first → jalsa_between → sujud_second → jalsat_istiraha |
| 2 | 11 | silent | qiyam → taawwudh → fatiha → ameen → surah → ruku → itidal → sujud_first → jalsa_between → sujud_second → first_tashahhud |
| 3 | 10 | silent | qiyam → taawwudh → fatiha → ameen → ruku → itidal → sujud_first → jalsa_between → sujud_second → jalsat_istiraha |
| 4 | 15 | silent | qiyam → taawwudh → fatiha → ameen → ruku → itidal → sujud_first → jalsa_between → sujud_second → final_sitting → final_tashahhud → salawat_final → final_dua → taslim_first → taslim_second |

### Salaadda Casar (`asr`) — 4 rakcadood, 50 tallaabo

| Rakcad | Tallaabooyin | Akhris | Tallaabooyinka (actionId) |
|---|---|---|---|
| 1 | 14 | silent | qiyam → niyyah → takbiratul_ihram → istiftah → taawwudh → fatiha → ameen → surah → ruku → itidal → sujud_first → jalsa_between → sujud_second → jalsat_istiraha |
| 2 | 11 | silent | qiyam → taawwudh → fatiha → ameen → surah → ruku → itidal → sujud_first → jalsa_between → sujud_second → first_tashahhud |
| 3 | 10 | silent | qiyam → taawwudh → fatiha → ameen → ruku → itidal → sujud_first → jalsa_between → sujud_second → jalsat_istiraha |
| 4 | 15 | silent | qiyam → taawwudh → fatiha → ameen → ruku → itidal → sujud_first → jalsa_between → sujud_second → final_sitting → final_tashahhud → salawat_final → final_dua → taslim_first → taslim_second |

### Salaadda Maqrib (`maghrib`) — 3 rakcadood, 40 tallaabo

| Rakcad | Tallaabooyin | Akhris | Tallaabooyinka (actionId) |
|---|---|---|---|
| 1 | 14 | aloud | qiyam → niyyah → takbiratul_ihram → istiftah → taawwudh → fatiha → ameen → surah → ruku → itidal → sujud_first → jalsa_between → sujud_second → jalsat_istiraha |
| 2 | 11 | aloud | qiyam → taawwudh → fatiha → ameen → surah → ruku → itidal → sujud_first → jalsa_between → sujud_second → first_tashahhud |
| 3 | 15 | silent | qiyam → taawwudh → fatiha → ameen → ruku → itidal → sujud_first → jalsa_between → sujud_second → final_sitting → final_tashahhud → salawat_final → final_dua → taslim_first → taslim_second |

### Salaadda Cishe (`isha`) — 4 rakcadood, 50 tallaabo

| Rakcad | Tallaabooyin | Akhris | Tallaabooyinka (actionId) |
|---|---|---|---|
| 1 | 14 | aloud | qiyam → niyyah → takbiratul_ihram → istiftah → taawwudh → fatiha → ameen → surah → ruku → itidal → sujud_first → jalsa_between → sujud_second → jalsat_istiraha |
| 2 | 11 | aloud | qiyam → taawwudh → fatiha → ameen → surah → ruku → itidal → sujud_first → jalsa_between → sujud_second → first_tashahhud |
| 3 | 10 | silent | qiyam → taawwudh → fatiha → ameen → ruku → itidal → sujud_first → jalsa_between → sujud_second → jalsat_istiraha |
| 4 | 15 | silent | qiyam → taawwudh → fatiha → ameen → ruku → itidal → sujud_first → jalsa_between → sujud_second → final_sitting → final_tashahhud → salawat_final → final_dua → taslim_first → taslim_second |

