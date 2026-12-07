# SCHOLAR_REVIEW_CHECKLIST — Liiska Dib-u-eegista Culimada

Loogu talagalay: caalim Shaafici ah oo u qalma, iyo qof aqoon u leh hadiiska
(hubinta ilaha). Diiwaan kasta waxaa lagu calaamadeeyaa faylkiisa JSON ee
`verification` (eeg `CONTENT_APPROVAL_LOG.md` si aad u aragto liiska oo dhan).

## A. Hubinta ilaha (qofka hadiiska)

- [ ] Dooro daabacad iyo nidaam tirin kitaab kasta (`sources.json → edition`).
- [ ] Tixraac kasta oo hadiis ah (77): hubi kitaabka, babka, lambarka, raawiga.
- [ ] Buuxi labada lambar ee `null` ah (`cit.abu_dawud.sleep`, `cit.bukhari.hands_on_waist`).
- [ ] Hadiisyada Sunanka (15): qor xukunka saxnimada iyo cidda xukuntay (`grading.basis`).
- [ ] Hubi xigasho kasta (`quote`) erayga-erayga.
- [ ] Tixraacyada fiqhiga (29): hubi in babka uu runtii xukunka ka hadlo.
- [ ] Ku dar tixraacyada maqan (eeg `openQuestions`: tasbiixa i'tidaalka,
      fadhiga labada sujuud, digniinta salaadda, biyo ku dhaqaalaynta…).
- [ ] Beddel `locatorStatus` → `verified`, buuxi `sourceCheckedBy/At`,
      status → `source_checked`.

## B. Akhrisyada Carabiga (31)

- [ ] Shakal kasta waa sax (gaar ahaan Faatixada, tashahhud, salawaat, qunuut).
- [ ] Faatixada: tirinta aayadaha iyo bismillaah oo ah aayadda 1 (Shaafici).
- [ ] Go'aan ka gaar: istiftaax «أول/من المسلمين»; «وبحمده»; kororka qunuutka.
- [ ] Tashahhudka ugu yar iyo salawaatka ugu yar — erayada mu'tamad.
- [ ] Turjumaadda Soomaaliga iyo Ingiriisiga ee macnaha (ma aha tarjumaad Qur'aan rasmi ah).

## C. Wuduuga

- [ ] 6-da fard iyo farqiga ugu yar / dhammaystiran.
- [ ] Niyadda: "qalbiga; erayo waajib maaha"; ku dhawaaqiddu sunnah.
- [ ] 12-ka sunnah, saddexeynta, ducada kadib.
- [ ] 4-ta jebiye; taabashada maqaarka (khilaaf); hilibka geela.
- [ ] Shakiga (inta lagu jiro iyo kadib); waxyaabaha aan jebin.
- [ ] 11-ka khalad: verdict, remainsValid, ku celin, kala duwanaanshaha ula kac/illoobid/jahli/awood la'aan.

## D. Salaadda

- [ ] Shuruudaha waajibnimada iyo saxnimada; cawrada (D-04 — qor ragga/haweenka).
- [ ] 17-ka rukun, 7-da ab'aad, 16-ka hay'aat.
- [ ] Tumaaniinada; 13-ka baabi'iye; 9-ka makruuh.
- [ ] Sujuudda sahwiga: sababaha, shakiga rakacyada, 5-ta tallaabo, illoobidda kadib salaanta.
- [ ] **Taxanaha rakacyada** (`salah/sequences/*.json`): fiiri hal salaad oo
      dhan (tusaale Duhur) tallaabo-tallaabo; xeerarka dhaliyaha waa la wadaagaa
      dhammaan.
- [ ] Qunuutka Subaxa: daliilka iyo meeshiisa (i'tidaalka rakaca 2).
- [ ] Fadhiga nasashada (jalsat al-istiraaha) iyo tawarrukka Subaxa.
- [ ] 16-ka khalad ee salaadda.
- [ ] Kala duwanaanshaha haweenka (sujuud, rukuuc, cod) — waa in la qoro.

## E. Waqtiyada

- [ ] 12-ka calaamadood ee muuqaalka ah.
- [ ] Qaybaha doorbidan / la oggol yahay / makruuh ee 5-ta salaadood.
- [ ] Go'aan: dhammaadka Maqribka; dhammaadka Cishaa; ibraadka Duhurka; Casarka (makruh vs xaaraan).

## F. Sawirrada (tilmaamaha)

- [ ] 47 tilmaamood: booska jirka, gacmaha, faraha, jihada indhaha, sax/khalad.
- [ ] Shuruudaha diiniga ah ee sawirrada (wejiyo, cawro, xishood).

## G. Ansixinta

Kadib dib-u-eegis, diiwaanka ku qor:

```json
"verification": {
  "status": "approved",
  "reviewer": "<magaca caalimka>",
  "reviewerQualification": "<aqoonta / ijaasada>",
  "approvedBy": ["<magaca>"],
  "approvalDate": "YYYY-MM-DD",
  "notes": "<faallo>"
}
```

- [ ] Ka dib, orod `dart run tool/build_content.dart` si loo cusbooneysiiyo
      taxanaha iyo `CONTENT_APPROVAL_LOG.md`.
- [ ] Nuxurka waxaa dhismaha lagu dari karaa **oo keliya** marka dhammaan diiwaannada
      la ansixiyo (validator-ka ayaa diidaya haddii kale).
