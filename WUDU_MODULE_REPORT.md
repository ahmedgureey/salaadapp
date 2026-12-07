# WUDU_MODULE_REPORT — Warbixinta Module-ka Weysada (Wejiga 5)

Taariikh: 2026-12-07 · Diyaariyay: AI (Claude). **Tani ma aha dib-u-eegis culimo.
Hal qodob oo diini ah lama ansixin.**

## 1. Soo koobid

| Shay | Xaalad |
|---|---|
| Module-ka weysada (overview, mawduucyo, laba hab, tallaabooyin, dhammaystir) | Waa la dhisay |
| Nuxurka diiniga ah | Wuxuu ka yimaadaa JSON-ka Wejiga 3; **0 / 41 record ayaa la ansixiyay** |
| Dhismaha production-ka | Nuxur aan la ansixin **kuma jiro** (waa la hubiyay, eeg §4) |
| Sawirrada tallaabooyinka | 0 / 15 diyaar (sawir-qaade qof ah ayaa samayn doona) |
| Codka | 0 / 3 la duubay; controls-ku way qarsoon yihiin |
| Tijaabooyinka | 116 / 116 way gudbeen; `flutter analyze` waa nadiif |

## 2. Sida nuxurka loo ilaaliyo (production gating)

Shuruudda CI-06 ("nuxur aan la ansixin ha la bundle-gareyn") iyo shuruudda Wejiga 5
("nuxurka ka akhri JSON-ka") waa la isku waafajiyay sidan:

1. `dart run tool/build_app_content.dart` wuxuu akhriyaa `assets/content/` (record-yada
   weysada, recitations, citations, sources) iyo `ASSET_MANIFEST.json` iyo
   `AUDIO_MANIFEST.json`. Wuxuu soo saaraa laba fayl:
   - **`assets/app_content/wudu.json` (RELEASE):** kaliya record-yada
     `verification.status: approved`, sawirrada la ansixiyay ee la bundle-gareeyay, iyo
     codka la ansixiyay. **Hadda waa madhan.** Waa faylka kaliya ee pubspec-ku diiwaangeliyo.
   - **`lib/core/content/preview/wudu_preview.g.dart` (PREVIEW):** dhammaan qabyada,
     oo ah const string. App-ku wuxuu akhriyaa **kaliya** marka lagu dhiso
     `--dart-define=BAROSALAADA_CONTENT_PREVIEW=true`.
2. `kContentPreview` waa `const`, sidaas darteed dhismaha caadiga ah compiler-ku wuxuu ka
   saaraa xogta preview-ga (tree-shaking).
3. Repository-gu (`WuduContent.parse`, channel `release`) wuxuu mar kale tuuraa record
   kasta oo aan la ansixin. Haddii bundle-ka si khaldan loo dhiso, nuxur aan la ansixin
   lama muujin karo (difaac labaad).
4. Haddii guide-ku tilmaamo tallaabo maqan (tusaale aan weli la ansixin), **taxanaha oo
   dhan waa la joojiyaa**. Waxba lama muujiyo halkii laga muujin lahaa tallaabooyin
   godad leh.
5. Shaashad kasta oo preview ah waxay leedahay banner: *"Qabyo AI ah oo aan culimo hubin
   ama ansixin…"*.

**Natiijada maanta:** app-ka production-ka, shaashadaha nuxurka weysadu waxay muujinayaan
"Wuxuu sugayaa ansixinta culimada". Si qabyada loo eego (horumarin):

```
flutter run -d web-server --web-port 8081 --dart-define=BAROSALAADA_CONTENT_PREVIEW=true
```

## 3. Waxyaabaha la dhammeeyay

### Shaashadaha

| ID | Route | Shaashad |
|---|---|---|
| W00 | `/wudu` | Overview: 8 qaybood (Hordhaca, Shuruudaha, Faralka, Sunnada, Sida Loo Weysaysto, Khaladaadka, Waxyaabaha Buriya, Ducada Kadib) |
| W01–W03a | `/wudu/intro`, `/conditions`, `/obligatory`, `/sunnah` | Mawduucyo JSON ka yimid: dhibco, ugu yar / dhammaystiran, khilaaf, tixraacyo |
| W04 | `/wudu/learn` | Doorashada habka, "Bilow / Ka sii wad tallaabo N", "Dib u bilow", liiska tallaabooyinka (toos u dooro) |
| W05 | `/wudu/learn/:mode/:step` | Tallaabo kasta (step viewer-ka guud) |
| W06 | `/wudu/learn/:mode/done` | Dhammaystir: calaamad, digniin, ducada, tixraacyo, 4 badhan |
| W09 | `/wudu/dua` | Ducada weysada kadib (Carabi + turjumaad + cod ikhtiyaari) |
| — | `/wudu/mistakes`, `/wudu/nullifiers` | Navigation waa diyaar; waa placeholder Wejiga 6 |
| R02 | `/references/cit.*` | Faahfaahinta tixraaca: isha, qoraaga, goobta, darajada, xaaladda xaqiijinta, qoraalka Carabiga |

`/wudu/guide/:step` (Wejiga 2) wuxuu u wareejiyaa `/wudu/learn/complete/:step`, sidaas
darteed "ka sii wad" hore wuu shaqaynayaa.

### Bogga tallaabada (Phase 5 §4)

Kor ilaa hoos: back · lambarka tallaabada + progress bar · cinwaanka · **sawirka**
(ama placeholder cad) · calaamadda xukunka (*Faral · فرض*, *Sunno · سنة*, *Shardi · شرط*)
iyo macnaheeda (oo laga soo qaatay sharaxaadda mawduuca JSON) · sharaxaad · **"Waxa
waajibka ah (ugu yar)"** · "Sida dhammaystiran" (habka dhammaystiran oo keliya) ·
**"Xuduudda iyo ansaxnaanta"** · "Dhaqdhaqaaqa" (marka sawir la'aan yahay) · khilaaf ·
Carabi + turjumaad + cod · tixraacyo la fidin karo · Hore / Xiga.

### Laba hab, hal xog

- **Weyso: Faral iyo Sunno:** `wudu.guide.complete` (11 tallaabo, sida JSON-ka).
- **Weyso: Faralka:** isla taxanaha oo laga reebay tallaabooyinka aan `fard` ahayn
  (5 tallaabo: niyad, weji, gacmo, madax, lugo). Waa isla objects-ka, nuxur lama koobiyeyn.

### Horumarka (local)

- `SharedPreferences`, furayaasha `progress.wudu.essential` iyo `progress.wudu.complete`:
  tallaabadii ugu dambaysay, tallaabooyinka la dhammeeyay, iyo in casharka la dhammeeyay.
- "Dib u bilow" wuxuu tirtiraa horumarka habkaas oo keliya. Luqadda, muuqaalka iyo
  cabbirka qoraalka lama taabto (waa la tijaabiyay).
- Kaarka Hoyga ee "Ka sii wad" wuxuu furaa tallaabada saxda ah.

### Sawirrada

- Waxaa lagu raadiyaa `ASSET_MANIFEST.json` (`role: step`, `contentIds`). Sawir aan la
  ansixin ama aan la bundle-gareyn **lama sawiro**. Waxaa muuqda placeholder dhexdhexaad ah
  ("Sawirka waa la diyaarinayaa"). Sawir kale lama beddelo.
- Alt-text-ka manifest-ka (so/en/ar) waa semantic label-ka, xitaa placeholder-ka.
- Tallaabooyinka leh sawirro badan (gacan midig/bidix, takhliil) waxay leeyihiin badhamo
  1/2/3.
- `BoxFit.contain` (lama kala jiido). Lama rogo RTL. Fayl maqan → placeholder.

### Codka

- `AudioEngine` + `AudioCoordinator` + `EngineAudioController`: play, pause, replay,
  progress, hal cod mar keliya, joojin marka shaashadda laga baxo (dispose), iyo fayl
  maqan oo keliya qariya controls-ka.
- **Engine dhab ah weli ma jiro** (`audioEngineFactoryProvider` = null): duubis la
  ansixiyay ma jirto, plugin native ah oo aan la isticmaalin lama darin. Marka duubista
  ugu horraysa la ansixiyo, waxaa lagu daraa engine (tusaale just_audio) hal provider ah.
  UI-ga iyo lifecycle-ku isma beddelayaan.

### Luqadaha

- so/en/ar oo dhan. Calaamadaha xukunka waxay muujiyaan ereyga Carabiga (luqadaha aan
  Carabi ahayn). Carabigu had iyo jeer waa RTL oo `locale: ar`, qoraalkuna isma beddelo
  (waa la tijaabiyay xaraf-xaraf).
- Magacyada navigation-ka ee Soomaaliga waa sida prompt-ka. `classSunnah` waxaa laga
  beddelay "Sunne" loona beddelay "Sunno".

## 4. Hubinta production-ka

| Hubin | Natiijo |
|---|---|
| `flutter build web --release` → `main.dart.js` ka raadi "Qalbigaaga ku go…" (qoraal qabyo ah) | **0** |
| Isla dhismaha + `--dart-define=BAROSALAADA_CONTENT_PREVIEW=true` (hubinta lidka ah) | 1 (waa la helay) |
| Faraqa cabbirka `main.dart.js` | ≈157 KB (xogta preview-ga) |
| `build/web/assets/assets/app_content/wudu.json` | `records: []` |
| `tool/build_app_content.dart --check` | 0 khalad |
| `tool/validate_content.dart` / `tool/build_assets.dart` | 0 khalad |

## 5. Faylasha

**Cusub:** `tool/build_app_content.dart`, `assets/app_content/wudu.json`,
`lib/core/content/{content_channel,content_models}.dart`,
`lib/core/content/preview/wudu_preview.g.dart`, `lib/core/audio/audio_playback.dart`,
`lib/features/wudu/data/{wudu_repository,wudu_progress}.dart`,
`lib/features/wudu/{wudu_learning,wudu_widgets}.dart`,
`test/wudu/{wudu_data,wudu_screens,wudu_audio}_test.dart`, iyo saddexda warbixin.

**La beddelay:** `pubspec.yaml` (`assets/app_content/`), `lib/app/router/{app_router,routes}.dart`,
`lib/features/wudu/wudu_screens.dart`, `lib/features/learning/{step_viewer,content_item_card,learning_models,illustration_view}.dart`,
`lib/features/references/references_screens.dart`, `lib/core/widgets/badges.dart`,
`lib/core/theme/classification.dart`, `lib/l10n/*.arb` (+ gen), `test/{helpers,learning_components_test,navigation_test}.dart`.

**Isbeddellada qaybaha guud (dib-u-isticmaal, ma aha redesign):**
- `StepViewerScreen`: `pageBuilder`, `stepCount`, `onStepChanged`, `onAdvance`,
  `onFinish` (salaaddu sideedii ayay u shaqaynaysaa).
- `StepPageLayout` waa la soo saaray si labada nooc u wadaagaan layout-ka.
- `ContentItemData`: `points`, `notes`, classification ikhtiyaari ah.
- **Cillad la saxay:** `IllustrationView` wuxuu buuxin jiray `maxHeight` oo dhan
  (meel bannaan oo sawirka ka hoosaysa). Hadda wuxuu qaataa dhererka sawirka oo keliya.
- **Cillad la saxay:** `/references/:id` hadda waa root navigator. Ka hor, in laga
  furo bog full-screen ah (step viewer) waxay keeni jirtay khalad "duplicate page key".

## 6. Su'aalaha diiniga ah ee aan la xallin (culimada)

1. **`wudu.guide.minimum` kuma jiro `wudu.step.intention`**, halka `wudu.item.fard_list`
   uu niyadda ku tiriyo lixda faral. App-ku wuxuu habka "Faralka" ka dhex soo saaraa
   xukunka (`fard`), sidaas darteed niyaddu way ku jirtaa. JSON-ka lama beddelin. Culimadu
   ha xaqiijiyaan, kaddibna `stepIds` ha la saxo.
2. Gacmaha iyo lugaha waa **hal tallaabo** (midig kadib bidix) JSON-ka dhexdiisa, halka
   liiska prompt-ku kala saaray. Manifest-ku wuxuu leeyahay sawirro kala duwan. Ma la kala
   saaraa?
3. Tallaabo "Dhammaystirka weysada" ah JSON-ka kuma jirto. Shaashadda dhammaystirka ayaa
   ka jawaabaysa.
4. Ducada **"Allaahumma ij'alnii mina t-tawwaabiin…"** (riwaayadda Tirmidi): darajadeeda
   waa sugaysaa. Waxaa lagu muujiyaa ducada iyada oo leh qoraalka "darajadeeda waxaa
   go'aamin doona culimada". Ma la muujiyaa?
5. Qoraallada "Dhaqdhaqaaqa" waa sharaxaadda sawir-qaadaha. Waxay u muuqdaan barte marka
   sawir la'aan yahay. Erayadooda ha la hubiyo.
6. Siwaakku wuxuu ku jiraa liiska sunnooyinka laakiin tallaabo kuma laha guide-ka. Ma la
   darayaa?
7. Su'aalihii hore ee `openQuestions` (shuruudaha, ku dhawaaqidda niyadda, shakiga) weli
   way furan yihiin.
8. Dhammaan turjumaadaha (`needsHumanReview: true`) iyo dhammaan locator-yada
   (`locatorStatus: unverified`) waa in la hubiyaa.

## 7. Xadka hadda jira

- Production: shaashadaha nuxurka weysada **ma muujinayaan nuxur** ilaa culimo ay ansixiyaan.
- Sawir iyo cod midna ma jiro. Placeholder iyo controls qarsoon ayaa jira.
- Engine cod native ah lama darin (eeg §3).
- Khaladaadka, waxyaabaha buriya iyo isbarbardhigyada waa Wejiga 6 (placeholder).
- Android/iOS lagu ma tijaabin qalab dhab ah. Web (Edge) iyo widget tests oo keliya.
  Gradle-ka Android-ka wuxuu lahaa dhibaato hore (loopback).
