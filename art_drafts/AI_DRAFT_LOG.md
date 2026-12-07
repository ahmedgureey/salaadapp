# AI_DRAFT_LOG — Diiwaanka Sawirrada Qabyada AI

Taariikh: 2026-12-07 · Diyaariyay: AI (Claude)

**Go'aanka milkiilaha (2026-12-07):** 71-ka sawir ee qofka leh (iyo 2-da tixraac) waxaa lagu
samaynayaa AI, halkii sawir-qaade qof ah. CI-08 (`REQUIREMENTS.md`) waa la cusboonaysiiyay.

**Xeerarka weli taagan:**
- Sawir AI ah oo **dhan** waa qabyo: `approvalStatus: not_approved`. AI ma ansixin karo.
- Qabyadu waxay ku jiraan galkan (`art_drafts/ai/`), oo ka baxsan `assets/`, mana aha
  `pubspec.yaml`. Dhismaha release-ka kuma jiraan.
- Sawir app-ka wuxuu galaa kaliya marka: dib-u-eege muuqaal (`VISUAL_VERIFICATION_REPORT.md`
  §4) → culimo → WebP (≤1440 px) → `filePath`-ka manifest-ka → `bundled: true`.

## Adeegga iyo kharashka

| Shay | Qiime |
|---|---|
| Moodel | `nano_banana_2_1` (sawirro jile la sawiray), 4:3, 1k |
| Qiimaha | 1.5 credit sawirkiiba |
| Credit-ka bilowga | 3.55 (qorshe bilaash) |
| La isticmaalay | 3.0 (2 sawir) |
| Haray | 0.55 — sawir kale lama samayn karo |
| Loo baahan yahay | 71 sawir × 1.5 ≈ **107 credit**, dib-u-samayn la'aan; dib-u-samayn la xisaabiyay ≈ **150–170** |

## Qabyada la sameeyay

| # | Fayl | Asset | Job id | Hubinta muuqaalka AI | Xaalad |
|---|---|---|---|---|---|
| 1 | `ai/character_master_reference.png` (1200×896) | `img.character.master_reference` | `1cfcb2a9-cb50-435d-bc42-df6cb4725eb4` | 4 dhinac (hore, dhinac midig, gadaal, saddex-meelood), isla jile, qoraal ma leh, khamiis ilaa canqow, koofiyad cad. Waa la isticmaali karaa tixraac ahaan. | Qabyo · lama ansixin |
| 2 | `ai/wudu_wash_face.png` (1200×896) | `img.wudu.wash_face` | `f72c444e-d7b2-4fee-8f6f-b3e63ae04b07` | **Khaladaad:** (1) labada fallaadh ee dhinacyada **kor** ayay u jeedaan, waa inay hoos u jeedaan (foodda → gadhka); (2) fallaadha dhexe laba madax ayay leedahay; (3) meesha timuhu ka baxaan way qarsoon tahay (koofiyadda), sidaas darteed xuduudda sare ma cadda. Sax: iftiiminta ilaa garka hoostiisa iyo dheg ilaa dheg, dhegaha banaanka ayay ka yihiin; shan far oo muuqda. | **Diiday** — dib u samee |

## Prompt-ka saxda ah ee dib-u-samaynta wejiga

Ku dar prompt-ka `ILLUSTRATION_PROMPTS.md`: "kufi removed, hairline fully visible; all
arrows point DOWNWARD only, single-headed, from forehead to chin". Tixraac:
job `1cfcb2a9-…` (`image_references`).

## Habka inta haray (marka credit la helo)

1. Dufcad 0: `character_hands_feet_reference` (1).
2. Dufcad 1: 14-ka weysada ee haray + dib-u-samaynta wejiga (15).
3. Dufcad 2–5: 54.
4. Sawir kasta: prompt-ka buuxa (STYLE + CHARACTER + ARROWS + SCENE + AVOID) + tixraaca jilaha;
   AI-gu wuxuu hubiyaa (faraha, midig/bidix, jihada fallaadhaha, xuduudaha), wuxuuna halkan ku
   qoraa natiijada. Sawir khaldan waa la diidaa, lama dhigo app-ka.

## Hab bilaash ah

Milkiiluhu wuxuu doortay sawirro bilaash ah: prompt-yada koobi-dhajinta ah waxay ku jiraan
`art_drafts/FREE_PROMPTS.md` (Gemini / ChatGPT / Microsoft Designer). Faylasha la keeno waxay
galaan `art_drafts/ai/`, AI-guna wuu hubiyaa ka hor culimada.
