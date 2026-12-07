# RELIGIOUS_VERIFICATION_REPORT — Warbixinta Hubinta Diiniga ah (Wejiga 3)

Taariikh: 2026-12-07 · Diyaariyay: qabyo ay AI (Claude) caawisay — **ma aha
caalim, lamana ansixin.**

## 1. Natiijada guud

| Shay | Natiijo |
|---|---|
| Diiwaanno | 578 |
| Hubinta tooska ah (validator) | **0 khalad, 0 digniin** |
| Tijaabooyinka (`flutter test`) | 53/53 way gudbeen (14 nuxur) |
| `flutter analyze` | Wax khalad ah ma jiro |
| Hubinta ilaha (qof) | **Lama samayn** — 0 diiwaan ayaa `source_checked` ah |
| Ansixinta culimada | **Lama samayn** — 0 diiwaan ayaa `approved` ah |
| Ma ku jiraa dhismaha app-ka? | **Maya** — `assets/content` kuma jiro `pubspec.yaml` |

Hubinta tooska ahi waxay xaqiijisaa **qaab-dhismeedka** oo keliya (ID-yada,
tarjumaadaha, tixraacyada, taxanaha rakacyada). **Ma xaqiijin karto in xukun
diini ahi sax yahay.**

## 2. Habka hubinta (workflow)

```
draft → source_verification_pending → source_checked → scholar_review_pending → approved
                     ↘                      ↘                     ↘
                                     correction_required
```

| Xaalad | Macnaha | Cidda beddeli karta |
|---|---|---|
| `draft` | Qoraal bilow ah | Qoraaga |
| `source_verification_pending` | Diyaar, sugaya hubinta ilaha | — |
| `source_checked` | Lambarrada/xigashooyinka waa laga hubiyay kitaabka | Qof aqoon u leh hadiiska (`sourceCheckedBy`) |
| `scholar_review_pending` | Sugaya caalim Shaafici ah | — |
| `approved` | Caalim magaciisa la qoray ayaa ansixiyay | Caalim (`approvedBy`, `approvalDate`, `reviewer`) |
| `correction_required` | Waa in la saxo | Dib-u-eegaha |

**Xeerar adag (validator-ka ayaa dhaqan galiya):**

- `approved` waxay u baahan tahay `approvedBy` (ma madhna), `approvalDate` iyo
  `reviewer`.
- Magac ka kooban "AI", "Claude", "GPT" ama "model" **lagama aqbalo** ansixiye ahaan.
- Haddii `pubspec.yaml` uu `assets/content` ku daro dhismaha iyadoo diiwaan
  aan la ansixin uu jiro → khalad (`unapproved_in_production`), dhismuhuna wuu
  fashilmaa.

### Isu-dhigka DATA_MODEL.md

| DATA_MODEL `ReviewStatus` | Xaaladda Wejiga 3 |
|---|---|
| `draft` | `draft` |
| `in_review` | `source_verification_pending` / `source_checked` / `scholar_review_pending` |
| `approved` | `approved` |
| `changes_requested` | `correction_required` |

Code-ka app-ka (Dart enum) **lama beddelin** wejigan; isbeddelkaas wuxuu u
baahan yahay go'aan Wejiga 4.

## 3. Hubinta tooska ah — waxa la hubiyo

| Koodh | Hubin |
|---|---|
| `invalid_json` | JSON aan sax ahayn |
| `bad_id`, `duplicate_id` | Qaabka ID iyo ku celcelin (oo ay ku jiraan galalka rakacyada) |
| `missing_translation` | so/en/ar ka maqan; turjumaadda akhrisyada so/en |
| `translation_flag` | Turjumaad aan lahayn `needsHumanReview: true` |
| `missing_source` | Xukun aan tixraac lahayn; tixraac aan locator lahayn |
| `missing_grading` | Hadiis aan xukun saxnimo lahayn |
| `broken_reference` | Tixraac u tilmaamaya ID aan jirin; `illustrationId`/`audioId` aan `null` ahayn |
| `missing_recitation` | Ficil (takbiir, Faatixa, tashahhud, salawaat, salaan) aan akhris lahayn; akhris aan ku jirin manifest-ka cod |
| `rakah_sequence` | Tirada rakacyada, kala horreynta, niyad/takbiir rakaca 1 oo keliya, suurad rakacyada 1–2, qunuut Subax rakaca 2, tashahhudka koowaad, dhammaadka salaadda, qaylo/aamus, lambarrada tallaabooyinka |
| `invalid_classification` | Xukun, mowqif madhab, verdict, sahw, remainsValid aan la ogolayn; sahw lagama dabaqi karo wuduuga |
| `bad_status`, `approval_incomplete`, `ai_approval` | Habka ansixinta |
| `unapproved_in_production` | Nuxur aan la ansixin oo dhismaha ku jira |
| `clock_time` | Saacad ku jirta nuxurka waqtiyada |
| `arabic_text` | Xaraf Laatiin ah oo Carabiga ku jira; Qur'aan aan `quranRef` lahayn |

Tijaabooyinka diidmada (`test/content/content_validation_test.dart`) waxay
xaqiijiyaan in hubin kasta oo muhiim ah ay runtii qabato khaladkeeda.

## 4. Hubinta ilaha — natiijada daacadda ah

- **Qur'aan (8):** aayadaha waa caan; tirinta aayadaha (riwaayadda Xafs) waa in
  la xaqiijiyaa. Qoraalka Faatixada waa in laga hubiyaa Mus-xaf la aqoonsan yahay.
- **Bukhaari/Muslim (62):** lambarrada waa soo jeedin xusuus ka timid; qaarkood
  waxay kala duwanaan karaan daabacadda. Mid kasta waa `unverified`.
- **Sunan (15):** xukun saxnimo **lama siin**; dhammaantood waa
  `pending_verification`.
- **Fiqh (29):** heer bab keliya; xigasho toos ah lama sameyn.
- **Lambarro `null` (2):** `cit.abu_dawud.sleep`, `cit.bukhari.hands_on_waist`.

## 5. Su'aalaha furan (43) iyo khilaafka (13)

Diiwaan kasta oo su'aal furan leh wuxuu ku qoran yahay `openQuestions[]`.
Kuwa ugu muhiimsan:

1. **Qunuutka Subaxa** — daliilka joogtaynta (Anas) iyo xukunkiisa; qoraalka
   qunuutka waa kan witirka; kororka «ولا يعز من عاديت» lama darin.
2. **Istiftaax** — «أول المسلمين» vs «من المسلمين».
3. **«وبحمده»** ee tasbiixa rukuuca/sujuudda — daliil iyo muujin.
4. **Tashahhudka ugu yar** — erayada la isku halleeyo.
5. **Salawaatka tashahhudka koowaad** inuu yahay *ba'd*; liiska ab'aadka.
6. **Ku dhawaaqidda niyadda** — sunnah (Shaaficiyada dambe), laakiin waajib maaha.
7. **Bismillaah ee wuduuga** — saxnimada hadiiska.
8. **Hilibka geela** — mowqifka al-Nawawi iyo sida loo sharxo.
9. **Mas'axa qoorta** — in la daro iyo erayada Majmuu'.
10. **Dhammaadka Maqribka** iyo **dhammaadka la doorbiday ee Cishaa**.
11. **Sujuudda** — dhigidda jilbaha, calaacalaha iyo faraha cagaha (al-azhar).
12. **Shakiga kadib wuduuga**; **illoobidda sahwiga kadib salaanta**.
13. **Ta'awwudh rakac kasta.**
14. **Cawrada iyo kala duwanaanshaha haweenka (D-04)** — weli lama qorin.
15. **Ereyada Soomaaliga** ee fiqhiga — dhammaan turjumaadaha waxay u baahan
    yihiin dib-u-eegis qof.
16. **Daabacadaha iyo nidaamka tirinta hadiiska.**

Khilaafyada la kaydiyay: qunuut, salawaat ugu dambeeya, mas'axa madaxa, wajiga
oo daboolan (sujuud), madax aan la mas'axin, qoorta, taabashada maqaarka, hilibka
geela (2), Casar, Maqrib, Cishaa, xukunka sahwiga.

## 6. Waxa aan la samayn (ula kac)

- Sawir kama dambays ah lama samayn — tilmaamo keliya (`ILLUSTRATION_SPECIFICATIONS.md`).
- Cod lama samayn, lamana sheegin inuu jiro — `recordingStatus: "not_recorded"`.
- Backend ama database lama keenin.
- Nuxurka laguma xirin UI-ga; Wejiga 4 lama bilaabin.
