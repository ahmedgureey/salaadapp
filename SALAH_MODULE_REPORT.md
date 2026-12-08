# SALAH_MODULE_REPORT — Qaybta Barashada Salaadda (Marxaladda 7, madhabka Shaafici)

> **Xaalad:** Koodhku waa dhammaystiran yahay. **Xogta diinta oo dhan waa qabyo AI ka caawisay, culimo dib uma eegin, lamana ansixin.** Dhismaha production-ka ah wuxuu muujiyaa "Wuxuu sugayaa ansixinta culimada" ilaa culimo ay ansixiyaan. Marxaladda 8 lama bilaabin.

## 1. Waxa la dhisay

| Qayb | Faylal |
|---|---|
| Repository + model | `lib/features/salah/data/salah_repository.dart` (`SalahContent`, `SalahPrayer`, `SalahAction`, `SalahEntry`, `SalahSequence`, `SalahRepository`, `salahContentProvider`) |
| Horumarka (local) | `lib/features/salah/data/salah_progress.dart` (`salahProgressProvider`, `salahGenderProvider`) |
| Shaashadaha | `lib/features/salah/salah_screens.dart` (wuxuu beddelay placeholders-kii `DevContent`) |
| Bundle-ka xogta | `tool/build_app_content.dart` → `assets/app_content/salah.json` (release, 0 record) + `lib/core/content/preview/salah_preview.g.dart` (preview) |
| Kala-saar cusub | `RulingKind`: rukn, sunnah_abad, sunnah_hayah, mustahabb, makruh; `Classification.sunnahHayah`; ereyada Carabiga ركن / سنة بعض / سنة هيئة |
| Widgets la wadaago | `ContentLookup` (interface) — `PreviewBanner`, `referencesOf`, `RecitationBlock`, `CitationDetailView` hadda waxay u shaqeeyaan Wudu iyo Salaad labadaba |
| Route cusub | `Routes.prayerDone(id)` → `/salah/prayers/:prayer/done` |
| Luqadaha | 25 fure cusub (so/en/ar) + summadaha hub-ka Soomaaliga ee brief-ka |

## 2. Socodka shaashadaha

```
Salaadda (hub)
├── Hordhaca Salaadda          → salah.topic.intro
├── Shuruudaha Salaadda        → salah.topic.obligation + salah.topic.conditions
├── Arkaanta Salaadda          → salah.topic.pillars + salah.topic.tumaninah
├── Sunnada Salaadda           → salah.topic.sunnah (ab'aad + hay'aad)
├── Sida Loo Tukado            → liiska 5-ta salaadood
│     └── salaad → faahfaahin (rakcado, Bilow/Ka sii wad/Dib u bilow, rag/haween, tallaabooyinka)
│           ├── Dooro rakcada  → rakcad → hagaha
│           └── Hagaha (StepViewer) → Dhammaystir
├── Khaladaadka Salaadda       → gelid oo keliya (Marxaladda 8)
├── Waxyaabaha Salaadda Buriya → salah.topic.nullifiers + salah.topic.disliked
├── Sujuudda Sahwiga           → salah.topic.sahw + hagaha salah.guide.sahw (5 tallaabo)
├── Akhrisyada iyo ducooyinka  → dhammaan akhrisyada 5-ta salaadood
└── Qunuudka                   → salah.action.qunut + booskiisa Subaxda
```

## 3. Shaashadda waxbarashada (tallaabo kasta)

Kor ilaa hoos: dib-u-noqosho (app bar) iyo magaca salaadda · bar horumar (salaadda oo dhan) · "Rakcada r ee n · Tallaabada s ee m" + "Tallaabo i / N" · cinwaanka tallaabada · chips rakcadaha (si toos ah rakcad kale ugu bood) · **sawir weyn** (fallaadhaha waxay ku jiraan sawirka; sawir kasta oo aan la ansixin → meel-hayaha "sawir diyaarin ku jira") · badge kala-saar (Rukun · ركن, Sunne (ab'aad) · سنة بعض, Sunne (hay'aad) · سنة هيئة) · chip "Kor/Hoos baa loo akhriyaa" (marka xogtu sheegto) · sharraxaad · xusuusin degganaan (tuma'ninah) meelaha ay waajib ka tahay · "Meeshan salaadda" (occurrenceNote) · ugu yaraan / qaabka dhammaystiran / xuduudaha · qoraal Carabi (RTL, shakal) + tarjumaad + cod (kaliya haddii duubis la ansixiyay jirto) · tixraacyo la furi karo · banner preview · badhamada Hore / Xiga.

## 4. Shuruudaha brief-ka iyo meesha lagu fuliyay

| Shuruud | Sida loo fuliyay |
|---|---|
| Ilaali Wudu, navigation iyo preferences | Wudu waa la ilaaliyay; 152-dii tijaabo ee hore way gudbeen. Hal cillad yar oo horumarka Wudu ah ayaa la saxay (eeg §7) |
| 8-da qaybood ee hub-ka | `SalahHubScreen` — summadaha Soomaaliga ee brief-ka |
| Shaashadda 5-ta salaadood | magac, tirada rakcadaha (xogta), hordhac gaaban, Bilow/Ka sii wad, Dooro rakcada |
| 17 rakcadood, xog ka yimid | `SalahContent.rakahsOf()`; eeg `SALAH_SEQUENCE_VALIDATION.md` |
| Qunuudka, tashahhudka, kor/hoos | xogta; tijaabooyin madax-bannaan |
| Niyad aan eray waajib ah lahayn | `salah.action.niyyah` akhris ma laha; sharraxaaddu waxay sheegaysaa in eray carrab ah aanu waajib ahayn |
| Kala-saarka + tuma'ninah | `RulingKind` + `requiresTumaninah` (5 action) |
| Sawirada | ku xiran **action** (`contentIds`) → isla sawirka ayaa loo isticmaalaa salaad kasta; `BoxFit.contain` (lama qalloociyo) |
| Rag iyo haween | `SalahGender` + `IllustrationAsset.gender`; haweenka: sawir ma jiro → meel-haye + qoraal, **sawir rag ah lama dhigo meeshooda** |
| Codka | `RecitationBlock` + `EngineAudioController` + `audioCoordinator` (hal cod mar kaliya); controller-ka waa la tuuraa marka tallaabada laga baxo; duubis ma jirto → badhamada waa qarsoon yihiin; cod artificial ah lama samayn |
| Navigation iyo horumar | rakcad/tallaabo toos ah; Ka sii wad; Dib u bilow (salaaddaas oo keliya); `progress.salah.<prayer>` (SharedPreferences); luqad beddelku ma taabto |
| Shaashadda dhammaystirka | Ku celi, Salaadda xigta, Dooro salaad kale, Ku noqo Hoyga + "waa barasho oo keliya; macnaheedu maaha salaad la tukaday ama ansax ah" |
| Sujuudda Sahwiga | hordhac (xukun, sababo, shaki) + hage 5 tallaabo |
| Repository JSON la isticmaali karo | actions ≠ sequences; `validate()` |
| so/en/ar, RTL, dark, cabbirka qoraalka, a11y | tijaabooyinka navigation-ka ayaa mara route kasta (so/en/ar × light/dark, 200% qoraal, Carabi + qoraal ugu weyn) |
| Production: ka saar wax aan la ansixin | release bundle 0 record; tix aan dhammaystirnayn waa la qariyaa |

## 5. Wax aan la samayn (ulakac)

- **Marxaladda 8** (khaladaadka salaadda, sax iyo khalad): kaliya gelid; shaashaddu waxay sheegaysaa in ay marxaladda xigta furmayso. Route-yada `/salah/compare` way furmaan (isla shaashadda sugitaanka).
- Ma jiro backend, server ama xog shabakad.
- Wax lama ansixin, cod lama sameyn, xukun lama abuurin. Sawirada kaliya ee jira waa sawirada tijaabada ee code-ka lagu sawiray (eeg qaybta 6), preview kaliya oo aan la ansixin.

## 6. Sida loo arko preview-ga

```
flutter run -d web-server --web-port 8081 --dart-define=BAROSALAADA_CONTENT_PREVIEW=true
```

Dhismaha caadiga ah (define la'aan) wuxuu muujiyaa xaaladda "sugaya ansixinta".

Preview-gu wuxuu sidoo kale muujiyaa **31 sawir oo tijaabo ah** (tallaabo kasta oo salaad iyo sahw ah) (SVG, code bilaash ah, rag kaliya) oo laga sameeyay qoraalka `alt` ee manifest-ka: `art_drafts/svg/salah_steps_svg.dart` → `kSalahDraftSvg`. Lama ansixin; release-ka kuma jiraan. Faahfaahin: `SALAH_ASSET_CHECKLIST.md`.

## 7. Isbeddello kale

- **Cillad Wudu oo la saxay:** `WuduStepScreen` wuxuu dib u qori jiray tallaabada bilowga horumarka mar kasta oo settings is-beddelaan (tusaale kaydinta "ka sii wad"), taas oo tirtiri karta `lastIndex`. Hadda bilowga hal mar ayaa la diiwaangeliyaa (`_recordedStart`), viewer-kuna wuxuu helayaa `ValueKey` si booditaan cusub u furo tallaabada saxda ah. Isla xalka ayaa salaadda lagu dabaqay.
- `salah_actions.json`: beer cusub `requiresTumaninah: true` 5 action (ruku, itidal, sujud_first, jalsa_between, sujud_second) — waxay ka timid qoraalka `salah.item.tumaninah` ("rukuuca, i'tidaalka, sujuudda iyo fadhiga labada sujuud dhexdooda"). Xaaladdu waxay weli tahay `source_verification_pending`.
- `ReferenceDetailScreen` wuxuu hadda furaa tixraacyada salaadda sidoo kale.

## 8. Warbixinnada la xiriira

`SALAH_SEQUENCE_VALIDATION.md` · `SALAH_TEST_REPORT.md` · `SALAH_ASSET_CHECKLIST.md` · `SALAH_RELIGIOUS_REVIEW.md`
