# VISUAL_VERIFICATION_REPORT — Warbixinta Hubinta Muuqaalka

Taariikh: 2026-12-07 · Diyaariyay: AI (Claude) — **tani ma aha dib-u-eegis qof
ama culimo. Hal sawir lama ansixin.**

## 1. Soo koobid

| Shay | Natiijo |
|---|---|
| Sawirro loo baahan yahay | 104 (71 WebP + 33 SVG) + 3 la xannibay |
| La sameeyay | 33 SVG (koodh, ma aha moodel sawir AI) |
| Maqan | 71 sawir oo qof leh — **sawir been ah lama samayn** |
| Hubinta tooska ah (`build_assets`) | 0 khalad |
| Tijaabooyinka (`flutter test`) | 71/71 (18 cusub: manifest, gating, rendering) |
| Hubinta muuqaalka AI (preview iftiin + mugdi) | 33/33 kadib saxitaanno (eeg §3) |
| Dib-u-eegis muuqaal qof | 0 — `visualReviewStatus: pending` |
| Dib-u-eegis culimo | 0 — `religiousReviewStatus: pending` (calaamadaha: not_applicable) |
| Ansixin | 0 — `approvalStatus: not_approved` |

## 2. Awoodda sawir-samaynta (la baadhay)

Adeegga kaliya ee la heli karay wuxuu haystay **3.55 credit** (qorshe bilaash).
Qiimaha: 1 credit (moodelka caadiga ah, 1k) ilaa 2 credit (moodelka jilayaasha, 2k)
sawirkiiba. 71 sawir + dib-u-samayn ≈ 140–190 credit. Intaas waxaa dheer, **CI-08**
(REQUIREMENTS.md) wuxuu mamnuucayaa sawirro AI ah oo cibaadada muujinaya. Sidaas
darteed **credit lama isticmaalin**, waxaana la diyaariyay brief buuxa sawir kasta
(`ILLUSTRATION_PROMPTS.md`).

**Go'aanka milkiilaha (2026-12-07):** 71-ka sawir ee qofka leh waxaa samaynaya
**sawir-qaade qof ah**. *(Go'aankan waa la beddelay isla maalintaas: milkiiluhu wuxuu doortay AI; CI-08 waa la cusboonaysiiyay. Eeg `art_drafts/AI_DRAFT_LOG.md`.)* Sawir-qaade
weli lama shaqaalaysiin.

## 3. Hubinta SVG-yada — khaladaadka la helay oo la saxay

| Sawir | Dhibaato | Saxitaan |
|---|---|---|
| `prayer_time_yellowing` | **Hooska wuxuu u jeeday qorraxda (galbeed)** — joomateri khaldan | Hooska bari ayuu u fidaa ilaa cidhifka |
| `prayer_time_false_dawn` | Tiir iftiin ah oo xuduud adag leh | Lakabyo daah-furan oo jilicsan, cidhiidhi kor |
| `prayer_time_true_dawn` | Xariijin iftiin oo si lama filaan ah u dhammaanaysa | Ellipse-yo lakab ah oo si jilicsan u libdhaya |
| `prayer_time_sunrise` | Qorraxdu ma muuqan (midab la mid ah cirka) | Oranji qoto dheer, weyn |
| `prayer_time_sunset_touching`, `_yellowing` | Qorraxda oo aan si fiican u muuqan | Midab qoto dheer + xariiq |
| `prayer_time_red_twilight` | Xariijin cas oo cidhif adag | Ellipse-yo lakab ah |
| `prayer_time_twilight_gone` | La mid ah habeenka | Buluug khafiif ah galbeedka |
| Hooska, hooska zawaalka, dhererka usha | Aad u khafiif ah cabbirka taleefanka | Dhumuc 30 px, ul 20 px, sanduuq cagaar 26 px |
| `explain_salah_recitation_audible` | Bushimaha furan waxay u ekaayeen il | Astaanta caanka ah ee "qof hadlaya" (madax dhinac) |
| `arrow_system_sheet` | Wuxuu ku jiray galka la bundle-gareeyo | Loo raray `reference/` (validator-ka ayaa qabtay) |
| `detail_sujud_toes/forehead` | Xiriir khalad ah oo `verdict` ah | Hubinta verdict waxay khusaysaa isbarbardhigga oo keliya |

## 4. Liiska hubinta muuqaalka (sawir kasta)

Dib-u-eegaha qofka ah wuxuu u isticmaalaa liiskan sawir kasta, natiijadana wuxuu ku
qoraa `ASSET_MANIFEST.json` (`visualReviewStatus`, `review.visualReviewer`):

- [ ] Anatomy sax ah; faraha (5) iyo lugaha la tirin karo; kala-goysyo dabiici ah.
- [ ] Midig/bidix sax; sawirka lama rogin.
- [ ] Booska jirka iyo gacmaha waafaqsan `scene` iyo nuxurka Wejiga 3.
- [ ] Xuduudaha dhaqidda (wejiga, xusulka, canqowga, cidhibta) si cad u muuqdaan.
- [ ] Fallaadhuhu sax yihiin, mana daboolaan xubnaha muhiimka ah.
- [ ] Calaamadda (✓ / ✗ / !) waafaqsan `verdict`.
- [ ] Dhar xishood leh; cawrada qarsoon.
- [ ] Jilaha isku mid ah (weji, gar, dhar, saamiga).
- [ ] Qoraal ma jiro; asal fudud.
- [ ] Alt-text (so/en/ar) wuxuu sharxaa sawirka iyo fallaadhaha.

**Culimada** waxay hubiyaan: waafaqsanaanta fiqhiga Shaafici, farqiga ugu yar /
dhammaystiran, iyo in sunnah aan loo muujin waajib. Kadib: `religiousReviewStatus`,
`review.religiousReviewer`, `approvedBy`, `approvalDate` → `approvalStatus: approved`.
Validator-ku wuxuu diidaa ansixin aan lahayn dib-u-eege qof ah iyo taariikh, ama
magac AI ah.

## 5. Su'aalaha culimada

1. Jaantusyada waqtiyada: heshiiska bari-bidix iyo hooska zawaalka sida jaantus —
   ma la aqbali karaa?
2. Muuqaalka `dhuhr_before_zawal` iyo `zawal`: sharaxaadda "qorraxda oo ka leexatay".
3. Ducada kadib weysada: dhaqdhaqaaq gacan ama indho (default: midna).
4. Masaafada jilbaha/cagaha sujuudda; qaabka haweenka (D-04).
5. Isbarbardhigyada la xannibay: fadhiga, salaanta, dhaqdhaqaaqa badan — ma la
   samaynayaa kadib marka nuxur la hubiyay la helo?
6. D-11: weji fudud vs weji la'aan.
