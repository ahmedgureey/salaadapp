# ASSET_OPTIMIZATION_REPORT — Warbixinta Hagaajinta Sawirrada

Taariikh: 2026-12-07 · Ilaha: `dart run tool/build_assets.dart`, `ASSET_MANIFEST.json`.

## 1. Cabbirrada hadda

| Koox | Faylal | Wadar | Bundle-ka app-ka? |
|---|---|---|---|
| Calaamadaha (`icons/`) | 13 SVG | 14.4 KB | **Haa** — kuwa keliya ee la bundle-gareeyay |
| Waqtiyada salaadda (`prayer_times/`) | 16 SVG | 177.1 KB | Maya (sugaya ansixin) |
| Sawir-sharaxeed (`*/mistakes/explain_*`) | 3 SVG | 9.2 KB | Maya (sugaya ansixin) |
| Tixraac (`reference/`) | 1 SVG | 15.0 KB | Maya (waligeed) |
| **Wadar SVG** | **33** | **215.7 KB** | 14.4 KB oo keliya ayaa app-ka ku jira |
| Sawirro qof leh (WebP) | 0 / 71 | — | Maqan |

## 2. Hagaajinta la sameeyay

| Tallaabo | Natiijo |
|---|---|
| Xariiqyada go'an (dashes) waxaa loo dhigay 3 dhibcood mid kasta (bilow/dhex/dhammaad) halkii laga dhigi lahaa dhibic kasta 2 px | 261.2 KB → 215.7 KB (−17 %); muuqaalku isma beddelin |
| Tirooyinka SVG: hal jajab tobanle; ".0" waa laga saaraa | Faylal yaryar, akhris fudud |
| Gradient-yada iyo qaababka la wadaago (halkii raster) | Ma jiro PNG gudaha SVG |
| Xiddigaha: LCG go'an (seed) | Isla faylka mar kasta (diff nadiif ah, ma jiro isbeddel aan loo baahnayn) |
| Waaberiga runta ah = dhammaadka Cishaa; sujuudda 1 = sujuudda 2 | Laba nuqul oo aan loo baahnayn lama samayn |
| Xaashida tixraaca fallaadhaha waxaa loo raray `reference/` | Kama mid aha bundle-ka |
| Validator-ku wuxuu diidaa faylal isku mid ah (bytes) | `duplicate_asset` |

## 3. Qorshaha sawirrada WebP (marka la helo)

- Master: 2048×1536 PNG, meel ka baxsan repo-ga (ama Git LFS).
- App: WebP 1440×1080, tayada 80–85, `cwebp -q 85 -m 6 -sharp_yuv`.
- Qiyaas: 80–160 KB sawirkiiba → 71 × ≈120 KB ≈ **8.5 MB**. Haddii xadka cabbirka
  (R-T5) la dhaafo: tayada 75 sawirrada jir-buuxa, ama 1200 px; sawirrada dhow
  (faraha, cagaha) ha la dhimin tayada.
- Ha isticmaalin WebP "lossy" sawirrada leh xariiqyo fiiqan haddii ay ku
  qasmaan; tijaabi muuqaal ahaan.
- `SvgPicture` iyo `Image.asset(cacheWidth: …)` → xusuusta yar; sawir kasta waa
  offline (asset la bundle-gareeyay, internet looma baahna).

## 4. Waxqabadka (performance)

- SVG-yada waqtiyada waxay leeyihiin ilaa ≈ 400 qaab (xiddigaha); flutter_svg
  wuxuu u beddelaa `Picture` hal mar (cache) — tijaabada `test/assets` waxay
  akhrisaa dhammaan 33 iyadoo aan khalad jirin.
- Haddii shaashadda waqtiyada ay gaabis noqoto: isticmaal `vector_graphics`
  (SVG → binary waqtiga dhismaha) — isbeddel dhismeed oo keliya, maaha naqshad.
- Lama cabbirin waqtiga rarka qalab dhab ah (Android build-ka wali wuxuu leeyahay
  dhibaatadii Gradle ee Wejiga 2).
