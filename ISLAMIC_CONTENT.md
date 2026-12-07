# ISLAMIC_CONTENT — Nuxurka Diiniga ah ee Barosalaada (Wejiga 3)

> **Xaalad:** Qabyo ay AI caawisay. **Lama ansixin.** Diiwaan kasta wuxuu leeyahay
> `verification.status = "source_verification_pending"`. Nuxurkan **laguma darin**
> dhismaha app-ka (`pubspec.yaml` kuma diiwaangashana `assets/content`), mana
> soo bixi doono ilaa culimo u qalma ay ansixiyaan.

## 1. Mabaadi'da

- Madhabka: **Shaafici**, qaybta la isku halleeyo (*al-mu'tamad*) sida ay ku qoran
  yihiin Minhaaj al-Daalibiin (al-Nawawi) iyo shuruuxdeeda. Khilaafka gudaha
  madhabka ama madaahibta kale waxaa lagu kaydiyaa goob gaar ah (`khilaf[]`),
  lagama dhex qasin xukunka la isku halleeyo.
- Wax hadiis, lambar, bog, xigasho ama xukun saxnimo ah **lama abuurin**. Meesha
  aan la hubin, qiimaha waa `null`; tixraac kasta wuxuu leeyahay
  `locatorStatus: "unverified"`.
- Hadiisyada Sunanka (Abu Daawuud, Tirmidi, Nasaa'i, Ibn Maajah) **looma qaadan
  sax si toos ah**: xukunkooda waa `pending_verification`.
- Niyadda waa qalbiga; ma jiro qaab erayo ah oo waajib ah. Ku dhawaaqiddu waa
  sunnah sida ay qabaan Shaaficiyada dambe — tani waa su'aal furan oo culimo u
  baahan (`wudu.item.niyyah`).
- Turjumaad kasta (so/en) waxay leedahay `needsHumanReview: true`; qoraalka
  Carabiga waa mid shakal leh, kala duwanaanshaha (variants) si gooni ah ayaa loo
  kaydiyaa (`variantGroup`).
- Sawirro iyo cod **lama samayn**: `illustrationId` iyo `audioId` waa `null`
  meel kasta. Waxa jira oo keliya waa *tilmaamo* (specs) iyo *qoraal duubis*.

## 2. Faylasha nuxurka (`assets/content/`)

| Fayl | Diiwaanno | Waxa ku jira |
|---|---|---|
| `references/sources.json` | 14 | Kitaabada: Qur'aanka, Bukhaari, Muslim, Abu Daawuud, Tirmidi, Nasaa'i, Ibn Maajah, al-Umm, al-Majmuu', Minhaaj, Mughni al-Muhtaaj, Fath al-Mu'iin, Safiinat al-Najaa, Matn Abi Shujaa' |
| `references/citations.json` | 114 | Tixraacyo: 8 Qur'aan, 77 hadiis, 29 fiqh (heer bab/cutub keliya) |
| `recitations/recitations.json` | 31 | Akhrisyada Carabiga ee shakalka leh (takbiir, istiftaax, Faatixa, tasbiix, tashahhud, salawaat, qunuut, salaan, ducada wuduudka…) |
| `wudu/wudu_topics.json` | 28 | Moduulka wuduudka, 9 mawduuc, 18 qodob |
| `wudu/wudu_steps.json` | 13 | Hagaha wuduuga dhammaystiran (11 tallaabo) iyo kan ugu yar (4 fard) |
| `mistakes/wudu_mistakes.json` | 11 | Khaladaadka wuduudka |
| `salah/salah_topics.json` | 32 | Moduulka salaadda, 11 mawduuc, 15 qodob, 5-ta salaadood |
| `salah/salah_actions.json` | 22 | Qaab-dhismeedka ficil kasta oo salaadda ah (template) |
| `salah/sahw_steps.json` | 6 | Hagaha sujuudda sahwiga (5 tallaabo) |
| `salah/sequences/*.json` | 5 (+221 gal) | **La dhaliyay** — tallaabooyinka rakac-rakac ee 5-ta salaadood |
| `mistakes/salah_mistakes.json` | 16 | Khaladaadka salaadda |
| `prayer_times/prayer_times.json` | 18 | 12 marxaladood oo cirka ah + 5 daaqadood oo waqti |
| `illustrations/illustration_specs.json` | 47 | Tilmaamaha sawirrada (sax/khalad) |

Wadarta: **578 diiwaan** (oo ay ku jiraan galalka rakacyada).

## 3. Wuduuga

- **Fardaha (6):** niyad, wejiga, gacmaha ilaa xusulka, mas'axa qayb madax ah,
  cagaha ilaa canqowga, tartiib.
- **Ugu yar vs dhammaystiran:** goob kasta oo tallaabo ah waxay leedahay
  `minimum` iyo `complete`; hagaha `wudu.guide.minimum` wuxuu muujiyaa fardaha
  oo keliya.
- **Sunnooyinka (12)**, saddexeynta, ducada kadib, **4 waxyaabood oo jebiya**
  (taabashada maqaarka waxay leedahay khilaaf), shakiga, waxyaabaha aan jebin
  (8), iyo hilibka geela (khilaaf gudaha madhabka iyo dibaddiisa).

## 4. Salaadda

- Shuruudaha waajibnimada iyo saxnimada (8), **17 rukun**, 7 *ab'aad*, 16
  *hay'aat*, tumaaniinada, **13 waxyaabood oo baabi'iya**, makruuhaadka (9),
  sujuudda sahwiga.
- **Taxanaha rakacyada** waxaa laga dhaliyaa `salah_actions.json` iyadoo la
  raacayo xeerarkan (waxaa sidoo kale si madax-bannaan u hubiya validator-ka):
  - Rakaca 1: qiyaam → niyad → takbiiratul-ixraam → istiftaax.
  - Rakac kasta: ta'awwudh → Faatixa → aamiin → (suurad, rakacyada 1–2 oo keliya)
    → rukuuc → i'tidaal → (qunuut: Subax, rakaca 2 oo keliya) → sujuud →
    fadhiga labada sujuud → sujuud labaad.
  - Rakaca 2 ee salaadaha 3/4: tashahhudka koowaad.
  - Rakaca ugu dambeeya: fadhiga (tawarruk) → tashahhud → salawaat → duco →
    labada salaan.
  - Qaylo/aamus: Subax [1,2], Maqrib/Cishaa [1,2], Duhur/Casar —.

| Salaad | Rakac | Gal (tallaabo) |
|---|---|---|
| Subax | 2 | 31 |
| Duhur | 4 | 50 |
| Casar | 4 | 50 |
| Maqrib | 3 | 40 |
| Cishaa | 4 | 50 |

## 5. Khaladaadka

Khalad kasta (27) wuxuu leeyahay: habka saxda ah, habka khaldan, cawaaqibta,
saxitaanka, `verdict` (invalidating / correctable / disliked_only), `remainsValid`,
`repetitionRequired`, `sujudSahw`, iyo kala duwanaanshaha **ula kac / illoobid /
jahli / awood la'aan** (`intentionality`).

## 6. Waqtiyada salaadda

12 calaamadood oo muuqaal ah (fajarka beenta ah → saddexda meelood ee habeenka).
Daaqad kasta waxay leedahay qaybo `preferred` / `permissible` / `disliked`.
**Saacad lama qorin** (V21). Khilaafka: Casarka (Xanafiyada), dhammaadka Maqribka
(qawlka cusub vs kan hore ee al-Nawawi doortay), Cishaa (saddex-meelood vs
badh habeen).

## 7. Sida loo dhiso loona hubiyo

```powershell
dart run tool/build_content.dart
```

```powershell
dart run tool/validate_content.dart
```

```powershell
flutter test test/content
```
