# WUDU_NULLIFIERS_REPORT — Warbixinta Waxyaabaha Weysada Buriya (Wejiga 6)

Taariikh: 2026-12-07 · Diyaariyay: AI (Claude) · Xaalad: **qabyo, lama ansixin**

## 1. Shaashadaha

| Shaashad | Route | Mawduuca (JSON) |
|---|---|---|
| Waxyaabaha Weysada Buriya · Nullifiers of Wudu · نَوَاقِضُ الْوُضُوءِ | `/wudu/nullifiers` | `wudu.topic.nullifiers` |
| Waxyaabaha aan weysada jebin | `/wudu/non-nullifiers` | `wudu.topic.non_nullifiers` |
| Shakiga iyo hubaasha | `/wudu/doubts` | `wudu.topic.doubts` |

Shaashadda burinta waxay hoosta ku leedahay "Arrimo la xidhiidha": waxyaabaha aan
jebin iyo shakiga. Shaashadda shakiga waxay ku xidhan tahay khaladka "Shaki badan
(waswaas)". Hub-ka weysada isma beddelin (8-da kaadh).

Qoraal kasta (sharaxaad, shuruud, waxa laga reebay, khilaaf, tixraac) wuxuu ka yimaadaa
JSON-ka. Release-ka: "Wuxuu sugayaa ansixinta culimada".

## 2. Afarta waxyaabood ee weysada jebiya (madhabka Shaaficiga)

| Item | Cinwaan (so) | Waxa laga reebay / shuruudaha (qoraalka JSON) | Tixraac |
|---|---|---|---|
| `nullifier_exit` | Wax ka soo baxa labada marin | Manida waa laga reebay (qubeys ayay waajibisaa) | Safina, Abu Shuja', Minhaj |
| `nullifier_loss_of_mind` | Miyir-beel: hurdo, suuxdin, waalli, sakhraan | Hurdada qofka fadhiya ee dabadiisu dhulka ku dhegan tahay (mumakkin) ma jebiso | Safina, Abu Dawud, Minhaj |
| `nullifier_skin_contact` | Maqaarka rag iyo dumar ajnabi ah oo is taabta | Waaweyn, aan maxram ahayn, wax kala xidhin la'aan; maxram, ilmo yar, timo, ilko, ciddiyo ma jebiyaan; khilaaf madhabyada kale | Qur'aan 4:43, Safina, Minhaj |
| `nullifier_touching_private_part` | Taabashada cawrada calaacalka | Calaacalka/faraha gudahooda; dhabarka gacanta iyo faraha dhexdooda ma jebiyaan | Abu Dawud, Tirmidhi, Safina, Minhaj |

Xukunnada lama fududayn: hurdada iyo taabashada **dhammaan** looma sheegin inay jebinayaan;
waxa laga reebay waxay ku jiraan qoraalka (tijaabooyin ayaa hubiya "mumakkin" iyo
"exception").

## 3. Waxyaabaha aan weysada jebin (§7)

Waxay ka yimaadaan `wudu.item.non_nullifiers` (8 qodob) iyo `wudu.item.camel_meat`:

| Prompt §7 | Xaalad |
|---|---|
| Dhiig meel kale ka yimaada | ✅ qodob |
| Matag | ✅ qodob |
| Cunid iyo cabbid | ⚠️ **ma jiro** qodob guud; hilibka geela oo keliya (khilaaf: qowlka qadiimka, Nawawi, Xanbaliga) |
| Timo/ciddiyo jarid | ✅ qodob |
| Shaki xadas | ✅ qodob + shaashadda shakiga |
| Kuwo kale | Qosol, taabashada maxram/ilmo, hurdo fadhi, najaasada taabashadeeda |

Kala-saarka madhabyada: `khilaf.scope` = `within_shafii` / `between_madhahib`; app-ku
wuxuu muujiyaa "Khilaaf culimo" iyo qoraalka.

## 4. Shakiga iyo hubaasha (§8)

- Qaacidada: **الْيَقِينُ لَا يَزُولُ بِالشَّكِّ** — waxaa lagu daray `wudu.topic.doubts.principle`
  (Carabiga waa sida prompt-ka xaraf-xaraf; so: "Hubaal shaki kuma baaba'do.";
  en: "Certainty is not removed by doubt."). Waxay ka muuqataa `ArabicTextBlock`
  (had iyo jeer RTL) iyo turjumaadda.
- Tusaalooyinka: `wudu.item.doubt_hadath` (hubaal weyso → shaki jabin; hubaal jabin →
  shaki weyso) iyo `wudu.item.doubt_during`.
- Ka-hortagga waswaaska: `doubt_during` wuxuu leeyahay "Shakiga badan (waswaas) ha
  raacin"; xidhiidh ayaa u socda khaladka `waswas`. Ku-celin badan lama dhiirrigeliyo.

## 5. Nidaamka sawirrada (§9)

- **Sawir looma samayn** burinta: xubno qarsoon, ficillo jidheed, cawrad ama taabasho
  dhow lama muujiyo. Manifest-ka sawir burin ah kuma jiro; mid lama abuurin.
- Calaamad keliya: badge "Burisa weysada" (icon `block` + qoraal) iyo icon-yada
  xidhiidhada (✓ waxyaabaha aan jebin, ? shakiga). Kuwani waa UI, ma aha sawir diini ah.
- Haddii mustaqbalka sawir la rabo: jaantus calaamadeed (tusaale saacad hurdo, laba
  gacmood oo gacmo gashi qaba) — waa in culimo ansixiyaan brief-ka ka hor.

## 6. Qaabka xogta (§11)

| Beer (prompt) | Halka xogta | Xaalad |
|---|---|---|
| Id gaar ah | `id` | ✅ |
| Cinwaan 3 luqad | `title` | ✅ |
| Sharaxaad | `description` | ✅ |
| Shuruudaha | `conditions[]` | ⚠️ schema-ga + app-ku way taageeraan; JSON-ka **weli kuma jiro** (qoraalka sharaxaadda ayay ku jiraan) |
| Waxa laga reebay | `exceptions[]` | ⚠️ sidaas oo kale |
| Tusaalooyin | `examples[]` | ⚠️ sidaas oo kale |
| Sawir id | — | ⚠️ ma jiro (§5) |
| Tixraac | `citationIds` | ✅ |
| Ansixin | `verification.status` | ✅ (dhammaan: `source_verification_pending`) |

Kala-goynta sharaxaadda oo loo beddelo `conditions/exceptions/examples` waa shaqo
nuxur oo culimo u baahan; AI-gu ma samayn si aan xukun cusub loo abuurin.

## 7. Arrimaha furan

1. Ansixinta culimada: afarta burin, 9-ka qodob ee aan jebin, labada shaki, qaacidada.
2. Qodob "cunid iyo cabbid" in lagu daro iyo qoraalkiisa.
3. Su'aalaha furan: `doubt_during` (shaki kadib dhammaystirka, shaki niyadda),
   `camel_meat` (hadalka Nawawi iyo sida bilowga loogu sharxo).
4. In beeraha `conditions/exceptions/examples` la buuxiyo.
