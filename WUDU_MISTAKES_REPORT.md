# WUDU_MISTAKES_REPORT — Warbixinta Khaladaadka Weysada (Wejiga 6)

Taariikh: 2026-12-07 · Diyaariyay: AI (Claude) · Xaalad: **qabyo, lama ansixin**

## 1. Soo koobid

Wejiga 6 wuxuu dhisay qaybta khaladaadka weysada: shaashad guud, shaashad faahfaahin ah
oo leh isbarbardhig sax/khalad, kala-saarid xukun, iyo isku xidhka tallaabooyinka
barashada weysada. Xukun kasta, sixitaan kasta iyo tixraac kasta waxay ka yimaadaan
`assets/content/mistakes/wudu_mistakes.json`. Widget-yada wax xukun ah laguma qorin.

Nuxurkani waa qabyo AI ah (`source_verification_pending`). Dhismaha release-ka wuxuu
muujiyaa "Wuxuu sugayaa ansixinta culimada"; khaladaadku waxay ka muuqdaan preview-ga
oo keliya (`--dart-define=BAROSALAADA_CONTENT_PREVIEW=true`).

## 2. Shaashadaha

| Shaashad | Route | Waxa ay muujiso |
|---|---|---|
| Khaladaadka Weysada (guud) | `/wudu/mistakes` | Qaybo (Niyadda, Wejiga, Gacmaha, Madaxa, Lugaha, Tartiibta, Biyaha, Waxyaabaha biyaha celiya, Kuwo kale), kaadh kasta: cinwaan + calaamadda kooxda; shaandhayn koox ahaan |
| Faahfaahinta khaladka | `/wudu/mistakes/:id` | 10-ka qaybood ee §10 (eeg §4) |
| Tallaabada barashada | `/wudu/learn/:mode/:step` | Qayb cusub "Khaladaadka caadiga ah ee tallaabadan" |

Qaybaha aan nuxur lahayn (Dhaqidda calaacalaha, Xuduudaha dhaqidda) lama muujiyo, si
aysan u noqon qaybo madhan.

## 3. Isbarbardhigga sax iyo khalad (`MistakeComparison`)

- Laba guddi: **Sax** (✓ `check_circle`) iyo **Khalad** (✗ `cancel`), ama **Digniin**
  (! `error`) marka sawirku yahay `marker: caution` (makruuh, tusaale biyo khasaarid).
- Guddi kasta: sawirka (ama placeholder-ka "Sawirka waa la diyaarinayaa"), icon, eray
  iyo qoraalka habka (`correctMethod` / `incorrectMethod`). **Midab keliya lagama
  dhigan** xukunka; icon iyo eray had iyo jeer way jiraan.
- Shaashad ballaadhan (≥ 560 px): dhinac-dhinac. Telefoon: kor iyo hoos.
- Khalad aan manifest-ka sawir ugu qorneyn (tusaale tartiibta): qoraal oo keliya, sawir
  kale lama dhigo meeshiisa.
- Sawir la ansixiyay oo faylkiisu maqan yahay: placeholder, app-ku ma dhaco.

## 4. Bogga faahfaahinta (§10)

| # | Qayb | Ilaha xogta |
|---|---|---|
| 1 | Cinwaanka khaladka | `title` |
| 2 | Sawirka saxda ah | `comparison_correct` (ASSET_MANIFEST) |
| 3 | Sawirka khaldan | `comparison_incorrect` |
| 4 | Kala-saarka xukunka | `verdict` + `classification` → koox(o) |
| 5 | Sharaxaadda khaladka | `description` |
| 6 | Habka saxda ah | `correctMethod` (guddiga Sax) |
| 7 | Saamaynta ansaxnimada | `remainsValid` + `consequence` |
| 8 | Sixitaanka | `correction`, `repetitionRequired.note`, `intentionality`, `khilaf` |
| 9 | Tixraac la fidin karo | `citationIds` → `ReferenceSection` |
| 10 | Hore / Xiga | taxanaha `wudu.topic.mistakes.itemIds` |

"Xiga/Hore" waxay beddelaan bogga (pushReplacement), sidaas darteed "dib" wuxuu kugu
celiyaa meeshii aad ka timid (liiska ama tallaabada barashada).

## 5. Kala-saarka (§5)

| Koox | Soomaali | Shuruudda (xogta) | Calaamad |
|---|---|---|---|
| Invalidating | Khaladaadka saameeya ansaxnimada weysada | `verdict: invalidating` | ⓘ cas |
| Correctable | Khaladaadka la sixi karo | `verdict: correctable` | 🔧 oranji |
| Sunnah | Khaladaadka sunnada khilaafsan | `classification: sunnah` | ☆ |
| Disliked | Waxyaabaha makruuhka ah | `verdict: disliked_only` ama `classification: makruh` | ⊖ oranji |

Kooxuhu **isma diidaan**: khalad wuxuu yeelan karaa laba koox (tijaabo ayaa hubisa).
Makruuh iyo sunno waligood lama dhigo "burinaya" (tijaabo ayaa hubisa).

## 6. Liiska khaladaadka (11)

| Id | Soomaali | Qayb | Koox | Tallaabo | Sawir |
|---|---|---|---|---|---|
| `elbows_missed` | Xusulka oo aan la dhaqin | Gacmaha | Burinaya | `wash_arms` | lammaane (maqan) |
| `heels_dry` | Cidhibta oo qallalan | Lugaha | Burinaya | `wash_feet` | lammaane (maqan) |
| `barrier` | Wax biyaha celiya oo xubinta saaran | Biyaha celiya | Burinaya | — | lammaane (maqan) |
| `order_changed` | Tartiibka oo la jebiyo | Tartiibta | Burinaya | — | midna |
| `head_not_wiped` | Madaxa oo aan la marsan | Madaxa | Burinaya | `wipe_head` | lammaane (maqan) |
| `face_incomplete` | Wejiga oo aan si buuxda loo dhaqin | Wejiga | Burinaya | `wash_face` | lammaane (maqan) |
| `spoken_niyyah_required` | In niyadda carrabka waajib loo haysto | Niyadda | La sixi karo | `intention` | sharraxaad SVG (lama ansixin) |
| `more_than_three` | Ka badinta saddex jeer | Biyaha | Makruuh | — | midna |
| `wasting_water` | Biyo khasaarid | Biyaha | Makruuh | — | lammaane, digniin (maqan) |
| `wiping_neck` | Marsashada qoorta oo sunno adag loo haysto | Kuwo kale | La sixi karo | — | midna |
| `waswas` | Shaki badan (waswaas) | Kuwo kale | La sixi karo | — | midna |

`category` iyo `stepIds` waa metadata navigation ah (ma aha xukun). Waxaa lagu daray
JSON-ka, validator-kuna wuu hubiyaa (`kWuduMistakeCategories`, `stepIds` → tallaabo jirta).

## 7. Tusaalooyinka prompt-ka (§4) ee aan nuxur loo hayn

Prompt-ku wuxuu sheegay inay yihiin liis hirgelin, ma aha xukun. Kuwan JSON-ka kuma
jiraan; **lama abuurin**, culimo ayaa go'aamin doona in la qoro:

| Tusaale | Xaalad |
|---|---|
| Waqtiga khaldan ee niyadda | Record ma jiro (`spoken_niyyah_required` waa arrin kale) |
| Meel qallalan oo gacmaha ah | Lammaanaha sawirka `mistake_arm_*` wuu jiraa, record khalad ma jiro |
| Canqowga oo aan la dhaqin | Lammaanaha `mistake_ankle_*` wuu jiraa, record ma jiro |
| Ku jahawareerka sunnada iyo waajibka (saddexda jeer) | Qayb ahaan: `more_than_three` + item `wudu.item.three_times` |
| Dhaqidda calaacalaha, xuduudaha dhaqidda | Qaybaha way diyaar yihiin, khalad ma laha |

## 8. Sawirrada

16 sawir oo isbarbardhig ah ayaa manifest-ka ku jira; dhammaantood **maqan**
(`generationStatus: missing`). App-ku wuxuu muujiyaa placeholder iyo alt-text (so/en/ar).
Lammaanayaasha `arm` iyo `ankle` ma xidhna khalad, sidaas darteed lama muujiyo (sawir aan
khuseyn lama dhigo). Liiska: `WUDU_ASSET_CHECKLIST.md`, brief-ka: `ILLUSTRATION_PROMPTS.md`
(Dufcad 2), prompt-yada bilaashka ah: `art_drafts/FREE_PROMPTS.md`.

## 9. Faylasha la beddelay

- Cusub: `lib/features/wudu/wudu_mistakes.dart`, `test/wudu/wudu_mistakes_data_test.dart`,
  `test/wudu/wudu_mistakes_screens_test.dart`
- Xogta: `assets/content/mistakes/wudu_mistakes.json` (`category`, `stepIds`),
  `assets/content/wudu/wudu_topics.json` (`principle`), `lib/core/content/preview/wudu_preview.g.dart`
- Koodh: `content_models.dart` (`WuduMistake`, `MistakeGroup`, `Validity`, beeraha cusub),
  `wudu_repository.dart` (`mistakes`, `mistakesForStep`, `artFor`), `wudu_screens.dart`,
  `wudu_learning.dart`, `content_item_card.dart` (`showBanner`), `routes.dart`, `app_router.dart`
- Qalab: `tool/build_app_content.dart` (khaladaadka + `pairWith/verdict/marker`),
  `tool/content/validator.dart`
- Luqadaha: `app_so/en/ar.arb` (+41 fure), `lib/l10n/gen/*`

## 10. Arrimaha furan

1. **Ansixinta culimada:** 11-ka khalad iyo tixraacyadooda (eeg `RELIGIOUS_REVIEW_CHECKLIST.md`).
2. **16 sawir** oo isbarbardhig ah ayaa maqan.
3. Su'aalaha furan ee JSON-ka: `barrier` (xinna, jabiira), `wasting_water` (xadiiska mudd),
   `wiping_neck` (in la sii daayo iyo hadalka Nawawi).
4. Shaashadaha `/wudu/compare` (Wejiga 2, tusaalooyin horumarin) weli way jiraan; hub-ka
   kuma xidhna. `/mistakes` (Hoyga) wuxuu u gudbiyaa shaashadda cusub.
5. Qabyada sawirrada AI ee preview-ga (`wudu_draft_art.g.dart`) weli shaashadaha laguma xidhin.
