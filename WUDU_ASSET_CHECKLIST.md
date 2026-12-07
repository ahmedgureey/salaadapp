# WUDU_ASSET_CHECKLIST — Liiska Sawirrada iyo Codka Weysada

Taariikh: 2026-12-07. Xogtu waxay ka timid `ASSET_MANIFEST.json` iyo `AUDIO_MANIFEST.json`.
App-ku wuxuu muujiyaa sawir/cod **kaliya** marka `approvalStatus: approved` (codka:
`recordingStatus: approved`) oo faylka la bundle-gareeyay. Ilaa intaas waxaa muuqda
placeholder cad ("Sawirka waa la diyaarinayaa"), controls-ka codkuna way qarsoon yihiin.

Calaamado: ⬜ maqan · 🟨 jira, lama ansixin · ✅ la ansixiyay oo la bundle-gareeyay

## 1. Sawirrada tallaabooyinka (role: step)

| # | Tallaabo (content id) | Asset | Fayl | Xaalad | Sawir | Dib-u-eeg muuqaal | Culimo |
|---|---|---|---|---|---|---|---|
| 1 | `wudu.step.intention` | `img.wudu.intention` | `wudu/steps/wudu_intention.webp` | ⬜ | maqan | pending | pending |
| 2 | `wudu.step.bismillah` | `img.wudu.bismillah` | `wudu/steps/wudu_bismillah.webp` | ⬜ | maqan | pending | pending |
| 3 | `wudu.step.wash_hands` | `img.wudu.wash_hands` | `wudu/steps/wudu_wash_hands.webp` | ⬜ | maqan | pending | pending |
| 3b | `wudu.step.wash_hands`, `wash_feet` | `img.wudu.takhlil` | `wudu/steps/wudu_takhlil_fingers_toes.webp` | ⬜ | maqan | pending | pending |
| 4 | `wudu.step.rinse_mouth` | `img.wudu.rinse_mouth` | `wudu/steps/wudu_rinse_mouth.webp` | ⬜ | maqan | pending | pending |
| 5 | `wudu.step.rinse_nose` | `img.wudu.rinse_nose` | `wudu/steps/wudu_rinse_nose.webp` | ⬜ | maqan | pending | pending |
| 6 | `wudu.step.wash_face` | `img.wudu.wash_face` | `wudu/steps/wudu_wash_face.webp` | ⬜ | maqan | pending | pending |
| 7 | `wudu.step.wash_arms` (midig) | `img.wudu.wash_right_arm` | `wudu/steps/wudu_wash_right_arm.webp` | ⬜ | maqan | pending | pending |
| 8 | `wudu.step.wash_arms` (bidix) | `img.wudu.wash_left_arm` | `wudu/steps/wudu_wash_left_arm.webp` | ⬜ | maqan | pending | pending |
| 9 | `wudu.step.wipe_head` | `img.wudu.wipe_head` | `wudu/steps/wudu_wipe_head.webp` | ⬜ | maqan | pending | pending |
| 10 | `wudu.step.wipe_ears` | `img.wudu.wipe_ears` | `wudu/steps/wudu_wipe_ears.webp` | ⬜ | maqan | pending | pending |
| 11 | `wudu.step.wash_feet` (midig) | `img.wudu.wash_right_foot` | `wudu/steps/wudu_wash_right_foot.webp` | ⬜ | maqan | pending | pending |
| 12 | `wudu.step.wash_feet` (bidix) | `img.wudu.wash_left_foot` | `wudu/steps/wudu_wash_left_foot.webp` | ⬜ | maqan | pending | pending |
| 13 | `wudu.guide.complete` (dhammaystir) | `img.wudu.complete` | `wudu/steps/wudu_complete.webp` | ⬜ | maqan | pending | pending |
| 14 | `wudu.step.dua_after` | `img.wudu.dua_after` | `wudu/steps/wudu_dua_after.webp` | ⬜ | maqan | pending | pending |

Wadar: **0 / 15 diyaar.** Brief-ka sawir kasta: `ILLUSTRATION_PROMPTS.md`. Sawirrada waxaa lagu
samaynayaa AI (go'aanka milkiilaha 2026-12-07, CI-08 la cusboonaysiiyay). Qabyo AI ah oo
lama ansixin: `art_drafts/ai/wudu_wash_face.png` (khaladaad ayuu leeyahay, eeg
`art_drafts/AI_DRAFT_LOG.md`).

**Sawirro kale oo weysada ah (Wejiga 6, module-kan kuma isticmaalo):** 16 sawir
isbarbardhig (sax/khalad) oo dhammaantood maqan, iyo
`img.wudu.explain_intention` (SVG 🟨: wuu jiraa laakiin lama ansixin, lama bundle-gareyn).

## 2. Codka (AUDIO_MANIFEST.json)

| Recitation | Audio id | Fayl la soo jeediyay | Tallaabo | Xaalad |
|---|---|---|---|---|
| `recitation.bismillah_wudu` | `aud.recitation.bismillah_wudu` | `assets/audio/recitations/bismillah_wudu.m4a` | Bismillah | ⬜ `not_recorded` |
| `recitation.wudu_dua_shahada` | `aud.recitation.wudu_dua_shahada` | `assets/audio/recitations/wudu_dua_shahada.m4a` | Ducada kadib, dhammaystir | ⬜ `not_recorded` |
| `recitation.wudu_dua_tawwabin` | `aud.recitation.wudu_dua_tawwabin` | `assets/audio/recitations/wudu_dua_tawwabin.m4a` | Ducada kadib, dhammaystir | ⬜ `not_recorded` (darajada waa sugaysaa) |

Wadar: **0 / 3.** Cod AI ama "Sheikh" la sameeyay lama isticmaalo.

## 3. Tallaabooyinka marka sawir/cod la helo

1. Fayl WebP (≈85 tayo, ≤1440 px) dhig `filePath`-ka manifest-ka.
2. Dib-u-eege qof ah: liiska `VISUAL_VERIFICATION_REPORT.md` §4 →
   `visualReviewStatus`, `review.visualReviewer`.
3. Culimo: `religiousReviewStatus`, `approvedBy`, `approvalDate` →
   `approvalStatus: approved`.
4. Galka ku dar `pubspec.yaml` (tusaale `assets/images/wudu/steps/`) oo `bundled: true`.
   `tool/build_assets.dart` wuxuu diidaa sawir aan la ansixin oo la diiwaangeliyay.
5. `dart run tool/build_app_content.dart` → sawirka wuxuu galaa
   `assets/app_content/wudu.json`, app-kuna toos ayuu u muujiyaa (koodh lama beddelo).
6. Codka: `recordingStatus: approved` + faylka + engine (`audioEngineFactoryProvider`).

## 4. Liiska hubinta app-ka (sawir kasta marka la helo)

- [ ] Sawirka saxda ah ayaa ka muuqda tallaabadiisa (ma aha sawir kale).
- [ ] Fallaadhuhu way muuqdaan oo jihada saxda ah ayay tilmaamaan.
- [ ] Xuduudaha dhaqidda (weji, xusul, canqow, cidhib) way muuqdaan.
- [ ] Lama kala jiidin (`BoxFit.contain`); telefoon yar iyo tablet labadaba.
- [ ] Iftiin iyo mugdi: asalka `illustrationBackground` wuu muuqdaa.
- [ ] RTL (Carabi): sawirka lama rogin.
- [ ] Alt-text so/en/ar wuxuu sharxaa sawirka iyo fallaadhaha.
- [ ] Offline: diyaarad-mode, app-ka dib u fur, sawirku wuu muuqdaa.
