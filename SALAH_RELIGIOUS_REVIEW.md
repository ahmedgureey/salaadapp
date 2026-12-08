# SALAH_RELIGIOUS_REVIEW — Liiska dib-u-eegista culimada (Marxaladda 7)

> **Ogeysiis:** Qoraallada salaadda waxaa diyaariyay AI (Claude), **ma aha caalim**. Wax kasta waa `source_verification_pending`. Warbixintani waxba ma ansixiso, waxna xukun kama dhigto; waxay tusaysaa culimada waxa ay hubinayaan. Marxaladda 7 ma soo saarin xukun cusub; kaliya qaab-dhismeedka ayay ku dartay.

## 1. Waxa culimadu dib u eegayaan (wax walba waa la ansixiyaa ka hor production)

| Koox | Tirada | Faylka |
|---|---|---|
| Module + topics (11) + items (15) + prayers (5) | 32 | `assets/content/salah/salah_topics.json` |
| Actions | 22 | `assets/content/salah/salah_actions.json` |
| Tixaha 5-ta salaadood (tallaabooyin) | 5 tix · 221 tallaabo | `assets/content/salah/sequences/*.json` (waxaa dhaliya `tool/build_content.dart`) |
| Hagaha Sahwiga | 1 + 5 tallaabo | `assets/content/salah/sahw_steps.json` |
| Akhrisyada (Carabi + tarjumaad) | 28 | `assets/content/recitations/recitations.json` |
| Tixraacyada | 63 citation + ilaha | `assets/content/references/` |

Habraaca ansixinta: `CONTENT_APPROVAL_LOG.md`, `SCHOLAR_REVIEW_CHECKLIST.md`, `RELIGIOUS_REVIEW_CHECKLIST.md`.

## 2. Go'aamada qaab-dhismeedka ee loo baahan yahay in la xaqiijiyo

Kuwan waxay xogta ku jiraan; app-ku wuxuu u muujiyaa sida ay yihiin. Fadlan xaqiiji ama sax:

1. **Tixda rakcad kasta** (eeg `SALAH_SEQUENCE_VALIDATION.md` §6) — gaar ahaan:
   - `jalsat_istiraha` (fadhiga nasashada, sunnah hay'ah) rakcadda 1aad iyo 3aad dhammaadkooda.
   - Rakcadaha 3 iyo 4: Faatixo oo keliya (suurad ma leh).
2. **Qunuudka:** Subax rakcadda 2aad, i'tidaalka kadib, sujuudda ka hor; sunnah ab'ad. Akhrisyada: `recitation.qunut`, `recitation.qunut_salawat`.
3. **Tashahhudka koowaad** (sunnah ab'ad) rakcadda 2aad ee Duhur/Casar/Maqrib/Cishe; **tashahhudka dambe + salliga** = rukun.
4. **Tawarruk fadhiga dambe ee salaad kasta, xitaa Subaxda** (occurrenceNote ee Subax).
5. **Kor/hoos:** Subax 1–2 kor; Maqrib 1–2 kor, 3 hoos; Cishe 1–2 kor, 3–4 hoos; Duhur/Casar hoos. Xusuusinta: "sunno in kor loo akhriyo (imaamka iyo qofka keligii tukanaya)".
6. **Niyadda:** rukun, qalbiga; "eray carrab ah oo waajib ah ma jiro"; ku dhawaaqidda ka hor takbiirta waa "sunno sida fuqahada Shaaficiga". App-ku eray niyad ah ma soo bandhigo.
7. **Degganaanta (tuma'ninah):** Marxaladda 7 waxay ku dartay `requiresTumaninah: true` shan action: ruku, itidal, sujud_first, jalsa_between, sujud_second — iyadoo laga soo qaatay qoraalka `salah.item.tumaninah` ("rukuuca, i'tidaalka, sujuudda iyo fadhiga labada sujuud dhexdooda"). Xusuusinta hagaha waxay muujisaa `minimum`-ka item-kaas. **Fadlan xaqiiji.**
8. **Kala-saarka** salaanta 2aad = sunnah hay'ah; salaanta 1aad = rukun; ameen/istiftah/ta'awwudh/suurad/duco = sunnah hay'ah.
9. **Tirinta rukumada** (17 sida Safiinatun Najaa vs. tiro yar sida Minhaaj) — farqi tirin oo keliya (`salah.item.pillars`).
10. **Hagaha Sahwiga:** tallaabooyinka `after_tashahhud` (rukun), labada sujuud iyo fadhiga (sunnah), salaanta (rukun).
11. **Sawirka `img.salah.sujud_sahw`:** qoraalka `scene`-ka (inventory) wuxuu leeyahay "(1) final sitting (tawarruk)", laakiin xogta sahwiga (`salah.sahw.step.after_tashahhud`) waxay leedahay "Sit in iftirash, since prostrations are still due". Sawirka tijaabada ah wuxuu raacay xogta (iftiraash). **Fadlan go'aamiya mid sax ah**, kadib qoraalka kale ha la saxo.
12. **Sawirada tallaabooyinka akhriska:** istiftah, ta'awwudh, Faatixa, Aamiin iyo suuradda waxay isticmaalaan sawirka qiyaamka; ducada dambe waxay isticmaashaa sawirka tashahhudka dambe (farta oo kor u taagan). Xaqiiji.
13. **Summadaha hub-ka:** "Arkaanta Salaadda", "Sunnada Salaadda", "Waxyaabaha Salaadda Buriya", "Sujuudda Sahwiga" (brief-ka ayay ka yimaadeen) — xaqiiji ereyada.

## 3. Su'aalaha furan ee xogta (`openQuestions`)

| Record | Su'aal |
|---|---|
| salah.item.obligation_conditions | Ma lagu darayaa "farriinta Islaamku way gaartay" iyo dareemayaasha oo caafimaad qaba? |
| salah.item.children | Sida loo qoro "edbinta da'da 10" iyadoo xukunka aan la beddelin. |
| salah.item.validity_conditions | Cawrada ragga iyo haweenka way kala duwan tahay (D-04) — qoraal u gaar ah dhagaystayaal kasta. |
| salah.item.abad | Liiska saxda ah ee ab'aadka, gaar ahaan saxaabada salliga qunuudka. |
| salah.item.invalidators | Dhammaystirka liiska (Safiinatun Najaa) iyo qeexidda "dhaqdhaqaaq badan" ee bilowga. |
| salah.item.sahw_ruling | Xukunka marka sujuudda sahwiga la illoobo, la salaamo, kadibna dhow la xasuusto. |
| salah.sahw.step.first_sujud | Niyadda sujuudda sahwiga (imaam / keligii) iyo waxa lagu dhaho. |
| recitation.qunut | Kordhinta «وَلَا يَعِزُّ مَنْ عَادَيْتَ» (lama darin); riwaayaddu waa witr — caddaynta iyo darajada Subaxda. |
| recitation.qunut_salawat, istiftah_wajjahtu, ruku_tasbih_wabihamdih, itidal_tahmid, sujud_tasbih_wabihamdih, between_sujud_short, tashahhud_minimum, salawat_ibrahimiyyah | Mid kasta hal su'aal (tarjumaadda `needsHumanReview: true`). |

## 4. Waxa ka maqan (lama abuurin)

- **Haweenka:** qoraal u gaar ah (cawrada, xubnaha isku haynta rukuuca/sujuudda, codka) iyo sawirro — midna ma jiro. App-ku wuxuu sheegayaa inay sugayaan qoraalka culimada; ma muujiyo beddel aan sax ahayn.
- **Codad:** 28 akhris oo aan la duubin. Akhriste la ansixiyay ayaa loo baahan yahay (`AUDIO_RECORDING_SCRIPT.md`).
- **Sawirro:** 38 maqan + 2 aan la ansixin (`SALAH_ASSET_CHECKLIST.md`).
- **Khaladaadka (Marxaladda 8):** 16 aqoonsi `salah.mistake.*` ayaa la tixraacay, lamana muujin.

## 5. Ilaalinta app-ka (wax aan la ansixin ma soo baxaan)

- Release bundle `assets/app_content/salah.json` = 0 record.
- Tix kasta waxaa la muujiyaa oo keliya haddii iyada iyo tallaabooyinkeeda iyo action-yadeeda oo dhan la ansixiyay.
- Preview-ga (qabyada) wuxuu leeyahay banner "qabyo AI ah, culimo ma hubin" shaashad kasta, waxaana lagu daraa oo keliya `--dart-define=BAROSALAADA_CONTENT_PREVIEW=true`.
- Shaashadda dhammaystirka: "waa barasho oo keliya; macnaheedu maaha salaad la tukaday ama in salaad aad tukatay ay ansax tahay".
