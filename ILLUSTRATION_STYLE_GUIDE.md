# ILLUSTRATION_STYLE_GUIDE — Hagaha Qaabka Sawirrada

> Wuxuu dhamaystirayaa `DESIGN_SYSTEM.md` iyo `MASTER_CHARACTER_GUIDE.md`.
> Koodhka fallaadhaha iyo muuqaallada: `tool/assets/svg_kit.dart`.

## 1. Laba nooc oo sawir

| Nooc | Qaab | Cidda samaysa | Xaalad |
|---|---|---|---|
| Sawirro qof leh (weysada, salaadda, khaladaadka) | WebP raster, semi-realistic | AI (go'aanka milkiilaha 2026-12-07, CI-08 la cusboonaysiiyay) | 71 maqan; 2 qabyo AI ah oo lama ansixin (`art_drafts/AI_DRAFT_LOG.md`) |
| Jaantusyo aan qof lahayn (waqtiyada, fallaadhaha, sharaxaadda) | SVG vector | Koodh (`svg_kit.dart`) | 33 diyaar |

## 2. Qaabka guud

- **Cabbirka:** 4:3, 1440×1080 (sawirro iyo jaantusyo); calaamadaha 240×240.
- **Asal:** sawirrada qof leh iyo sawir-sharaxeedka waxay leeyihiin asal iftiin ah
  `#F1ECE3` (isku mid muuqaalka iftiinka iyo mugdiga — guddi u gaar ah, sida
  `illustrationBackground`). Muuqaallada waqtiyada waxay leeyihiin cirkooda.
  Calaamadaha (icons) waa daah-furan (transparent).
- **Qoraal ma jiro** gudaha sawirka (`<text>` waa mamnuuc; tirooyinna ma jiraan) —
  luqad kasta way isticmaali kartaa.
- Qurxin, naqshado Islaami ah, xaraf Carabi ah: **lama isticmaalo**.
- **Waligiis lama rogo** RTL (FR-LRN-14): `IllustrationView` wuxuu sawirka dhex
  dhigaa `Directionality.ltr`.

## 3. Nidaamka fallaadhaha

| Calaamad | Fayl | Macnaha |
|---|---|---|
| Fallaadh toosan cagaar | `arrow_straight.svg` | Jihada dhaqdhaqaaq sax ah |
| Fallaadh wareeg | `arrow_curved.svg` | Wareeg / xoqid |
| Fallaadh mawjad buluug + dhibco | `arrow_wash.svg` | Dhaqid |
| Fallaadh go'an qalloocan | `arrow_wipe.svg` | Marsasho (masax) |
| Kor / hoos | `arrow_raise.svg`, `arrow_lower.svg` | Kor u qaadid, degid |
| Hore-hoos qalloocan | `arrow_bend.svg` | Rukuuc |
| Jiif qalloocan | `arrow_head_turn.svg` | Salaanta (madax-jeedsi) |
| Fallaadh cas | `arrow_incorrect.svg` | Dhaqdhaqaaq khaldan |
| ✓ cagaar | `marker_correct.svg` | Sax |
| ✗ cas | `marker_incorrect.svg` | Khalad **baabi'iya** oo keliya (`verdict: invalidating`) |
| ! oranji | `marker_caution.svg` | Makruuh ama la sixi karo — **ma baabi'iyo** |
| Goob iftiimisan | `highlight_zone.svg` | Xubinta la fiirinayo |

**Midabada:** sax `#1B7A4A`, khalad `#B3261E`, digniin `#8A5300`, biyo `#2C7FB8`,
iftiimin `#F5BF6B` (35 %) + xariiq go'an oranji. Fallaadh kasta wuxuu leeyahay
**hareer caddaan ah** (halo) si uu ugu muuqdo asal iftiin iyo mugdi labadaba
(`test/assets` ayaa ku tijaabiya labada muuqaal).

**Xeerar:**
1. Fallaadhuhu ma daboolaan gacmaha, faraha, cagaha ama kala-goysyada.
2. Fallaadh lama dhigo meel uu ka muujin karo xukun khaldan (tusaale: niyadda
   ficil jireed ma aha → fallaadh ma leh).
3. Calaamadda isbarbardhigga waxay raacdaa `verdict`-ka khaladka ee Wejiga 3
   (validator-ka ayaa hubiya): makruuh (biyo badan, hareer-eegid) → **!** ma aha **✗**.
4. Sunnah lama muujiyo sida waajib: sawir-sharaxeedka niyadda, ku dhawaaqiddu
   waxay leedahay xiddig (sunnah), ma laha ✗ ama ✓.

## 4. Muuqaallada waqtiyada (heshiis)

- Muuqaal dhinac ah: **bari = bidix, galbeed = midig**; qorraxdu waxay socotaa
  bidix → midig isla qaansada (alt-text-ku wuu sheegaa).
- Hal ul (stick) oo toosan bartamaha; dhererkeedu waa isku mid dhammaan.
- **Hooska zawaalka** (ugu gaaban) waa **buluug** wuxuuna ku jiraa muuqaallada
  Duhurka iyo Casarka kadib, si "hooska = dhererka + hooska zawaalka" loo akhriyo.
- Dhererka usha waxaa dhulka lagu muujiyaa **sanduuq cagaar ah oo go'an** (hal =
  Casar bilow, laba = dhammaadka waqtiga la doorbido).
- Qorraxda, caarada usha iyo caarada hooska waxay ku yaalliin **hal xariiq**
  (`sunForShadow`) — isku-xirnaan joomateri ah.
- Waa jaantus (schematic), ma aha xisaab cilmi-falag ah: saacad, GPS, magaalo ama
  jadwal **ma jiro**.

## 5. Sawirrada qof leh — xeerar

- Isbarbardhigyada sax/khalad: kaamiro, boos iyo iftiin isku mid; waxa keliya ee
  kala duwan waa qodobka la barayo.
- Ugu yar vs dhammaystiran: sawirka tallaabada wuxuu muujiyaa qaabka
  **dhammaystiran**; alt-text-ka iyo `scene`-ku wuxuu sheegaa marka kan ugu yar ka
  duwan yahay (tusaale marsashada madaxa).
- Sawir dhow (close-up) marka sawir jir-buuxa uusan cadayn karin (faraha, cagaha,
  xusulka, foodda).
- Isla dhaqdhaqaaq → isla sawir: sujuudda 1aad iyo 2aad waa hal fayl
  (`salah_sujud.webp`); waaberiga runta ah wuxuu u adeegaa bilowga Subaxa iyo
  dhammaadka Cishaa.

## 6. Tayada iyo qaabka faylka

| Nooc | Qaab | Xad |
|---|---|---|
| Sawir qof leh | WebP, tayada ≈ 85, ≤ 1440 px dhinaca dheer | Master PNG/WebP 2k waa la kaydiyaa meel ka baxsan app-ka |
| Jaantus | SVG, ma laha raster gudaha, ma laha `<text>`/`<marker>`/`stroke-dasharray` | flutter_svg ayaa si buuxda u akhriya (tijaabo) |
| Calaamad | SVG 240×240, daah-furan | Bundle-ka (14.4 KB wadar) |
