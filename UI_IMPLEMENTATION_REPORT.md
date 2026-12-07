# Barosalaada — Warbixinta Hirgelinta UI (Wajiga 2)

> **Taariikh:** 2026-12-07 · **Flutter** 3.47.7 · **Dart** 3.13.5
> **Dukumeentiyada la xiriira:** [DESIGN_SYSTEM.md](DESIGN_SYSTEM.md) · [UI_COMPONENTS.md](UI_COMPONENTS.md) · [SCREEN_FLOW.md](SCREEN_FLOW.md)

## 1. Koobid

Wajiga 2 wuxuu dhisay aasaaska muuqaalka ee app-ka oo dhan: nidaam naqshadeed oo dhexe, mawduucyo iftiin iyo mugdi ah, saddex luqadood (so/en/ar) oo Carabigu RTL buuxa yahay, dhammaan shaashadaha la qorsheeyay, hagid shaqeynaysa, shaashad waxbarasho oo dib loo isticmaalo, qaybta isbarbardhigga, iyo UI-ga codka.

**Wax diini ah lama qorin.** Shaashad kasta oo leh qoraal waxay muujinaysaa calaamadda "Qoraal tijaabo ah — horumarin keliya. Ma aha xukun diini ah." Sawirrada waxaa beddelay guddi dhexdhexaad ah oo aan qof lahayn. Tixraac kasta waa "Sugaya".

## 2. Xirmooyinka (dependencies)

| Xirmo | Nooca | Sababta |
|---|---|---|
| `flutter_localizations` (SDK) | — | Luqadaha iyo RTL |
| `intl` | ^0.20.3 | Waxaa u baahan `gen-l10n` (jamac, tusaale "2 rakcadood") |
| `flutter_riverpod` | ^3.5.0 | Xaaladda goobaha iyo DI; code generation la'aan |
| `go_router` | ^18.1.5 | Jidadka, `StatefulShellRoute` (taariikh tab kasta), redirect-ka onboarding |
| `shared_preferences` | ^2.5.6 | Kaydinta goobaha qalabka |

**Waa la saaray:** `cupertino_icons` (lama isticmaalin). **Lama darin:** `flutter_svg`, `just_audio`, `google_fonts`, ama wax database ah. Waxaa la dari doonaa marka loo baahdo (wajiyada sawirrada iyo codka).

## 3. Shaashadaha la dhammeeyay (42 shaashadood ee qorshaha + ≈ 60 jid)

| Qayb | Shaashadaha | Jidka |
|---|---|---|
| Onboarding | Splash, Dooro luqadda | `/splash`, `/language` |
| Hoyga | Hoyga (Barashada Weyso, Barashada Salaadda, Waqtiyada Salaadda, Khaladaadka, Tixraacyada, Goobaha + "Ka sii wad halkii aad joogtay") | `/home` |
| Khaladaadka | Hub isku xira khaladaadka iyo isbarbardhigga labada qaybood | `/mistakes` |
| Weysada (9) | Hub, Hordhac, Shuruud, Faraa'id, Sunnooyin, Tallaabo-tallaabo, Khaladaad, Sax iyo khalad (liis + faahfaahin), Waxyaabaha burisa, Ducada kadib | `/wudu/...` |
| Salaadda (16+) | Hub, Hordhac, Shuruud, Rukunno, Sunnooyin, Dooro salaadda, Subax/Duhur/Casar/Maqrib/Cishe (dulmar), Dooro rakcada, Barashada tallaabo-tallaabo, Akhrisyada, Qunuudka, Khaladaad, Sax iyo khalad, Waxyaabaha burisa, Sujuudda halmaanka (sharaxaad + tallaabooyin) | `/salah/...` |
| Waqtiyada (6) | Dulmar (qaanso maalinta) + Subax, Duhur, Casar, Maqrib, Cishe | `/times`, `/times/:prayer` |
| Tixraacyada | Liis (raadin leh) + Faahfaahinta tixraaca | `/references`, `/references/:id` |
| Goobaha | Goobaha, Luqadda, Muuqaalka, Cabbirka qoraalka, Ku saabsan, Shatiyada, Gallery-ga naqshadda (debug keliya) | `/settings/...` |

### Faraqa u dhexeeya SCREEN_FLOW.md

- **Lagu daray:** `/mistakes` (Home → Khaladaadka), `/salah/prayers/:prayer/rakah` (Dooro rakcada), `/settings/gallery` (debug).
- Shaashadaha tallaabooyinka waxay isticmaalaan `/:step` jidka dhexdiisa (tusaale `/wudu/guide/2`). Tani waxay u oggolaanaysaa "Ka sii wad" inuu si toos ah u furo tallaabada.
- **Tixraac faahfaahin:** waa shaashad buuxda (`/references/:id`), halkii laga isticmaali lahaa bottom sheet. Sababtu waa in ay la mid noqoto meel kasta, iyo in badhanka back si sax ah u shaqeeyo.
- Waxyaabahan wali ma jiraan: X06 (Doorashada waxbarashada: rag/dumar, qoraal Latin). Waxay sugayaan go'aannada D-04/D-05.

## 4. Go'aannada naqshadda

1. **Midabada:** cagaar-zumurud qoto dheer `#0B6B4F`, caddaan diiran `#FAF7F0`, iyo midab ciid-naxaas ah oo xaddidan oo loo isticmaalo sunnaha. Mugdiga wuxuu leeyahay zumurud khafiif ah `#6FD3AC`.
2. **Hoos (shadow) ma leh:** kaararka waxaa lagu kala saaraa xuduud khafiif ah. Geesaha waa 8/12/16 (aan aad u wareegsanayn).
3. **Qoraal weyn:** jirka 17 px, dherer sadar 1.5 (Carabi 1.7), Carabiga akhriska 24 px / 2.0.
4. **Shaashadda waxbarashada:** sawirku ugu badnaan waa 48 % dhererka shaashadda. Bar horumar khafiif ah ayaa ku dhegan app bar-ka, badhamada hoosena way dhegan yihiin.
5. **Calaamadaha xukunka:** 14 nooc, mid kasta icon + qoraal + midab.
6. **Sawir meel-haye:** dhexdhexaad, qof ma leh. Sawirrada cirka waqtiyada salaadda waa dabiici (qorraxda, hooska, cirka), qof ma leh.
7. **Soomaaliga:** Flutter ma laha tarjumaadda widget-yada Soomaaliga (waa la xaqiijiyay, R-T1). `somaliFallbackDelegates` ayaa loo sameeyay. Qoraallada app-ka oo dhan waa Soomaali, tooltip-yada nidaamka ee yar-yar (tusaale "Back") se waa Ingiriis.
8. **Magaca app-ka:** "Barosalaada" ayaa luqad kasta lagu qoray, Carabiga sidoo kale, ilaa D-03 laga go'aamiyo.
9. **Tirada rakcadaha:** (2/4/4/3/4) waxaa loo muujiyay xog horumarineed. Waxaa ku xigta qoraal "waa in la xaqiijiyaa" (DATA_MODEL §6.8).
10. **Gallery naqshadeed** ayaa la dhisay oo ka muuqda nooca debug oo keliya. Wuxuu muujiyaa dhammaan qaybaha iyo xaaladaha codka (simulator aamusan).

## 5. Natiijooyinka tijaabada

| Hubin | Natiijo |
|---|---|
| `dart format --set-exit-if-changed lib test` | ✅ 0 isbeddel |
| `flutter analyze` (xeerar adag: strict-casts, strict-raw-types, prefer_const, iwm.) | ✅ No issues found |
| `flutter test` | ✅ **39/39 way gudbeen** |
| Jid kasta (≈ 60 jid) × 3 luqadood × 2 muuqaal | ✅ Midna ma jabin, khalad ma jiro, jihada RTL/LTR waa sax |
| Taleefan yar 320×568 + qoraal nidaam 200 % | ✅ Overflow ma jiro jid kasta |
| Carabi + 320×568 + cabbirka app-ka 160 % | ✅ Overflow ma jiro |
| Tablet 1024×768 → NavigationRail | ✅ |
| Shaashad jiif ah (860×400) → laba qaybood | ✅ |
| Jidad iyo aqoonsiyo aan jirin → Not Found + "Ku noqo Hoyga" | ✅ |
| Onboarding: splash → luqad → Hoyga (Carabi RTL) + kaydin | ✅ |
| Beddelka luqadda iyada oo aan dib loo bilaabin | ✅ |
| Muuqaalka iyo cabbirka qoraalka: isla markiiba + kaydin | ✅ |
| Shaashadda tallaabada: hore/xiga/dhammee, jiidid LTR iyo RTL, dooro rakcada, ka sii wad | ✅ |
| Sawirku kuma rogmado RTL | ✅ |
| Isbarbardhig: icon + qoraal | ✅ |
| Codka: qarsoon marka uusan jirin; dhageyso/jooji/dhammaad/dib u dhageyso; rarid; khalad | ✅ |
| Isbarbardhigga midabada WCAG (labada muuqaal) | ✅ ≥ 4.5:1 qoraal, ≥ 3:1 calaamado |
| Back-ga Android: tab-ka xididka → Hoyga | ✅ |
| **Hubin muuqaal** (web build, browser-ka gudaha, 375×812): Hoyga, tallaabo, Casar, isbarbardhig mugdi, Carabi RTL | ✅ Waa la eegay |

## 6. Xaddidaadaha haray

1. **APK/IPA lama dhisin halkan.** `flutter build apk` wuxuu ku fashilmay Gradle: "Unable to establish loopback connection". Tani waa xaddidaad ka timid sandbox-ka deegaanka, ma aha koodhka. Sidoo kale, Windows wuxuu u baahan yahay **Developer Mode** (symlink) si loo dhiso plugins. iOS wuxuu u baahan yahay Mac. Kumbuyuutarkaaga ku tijaabi `flutter run`.
2. **Farta Carabiga lama xirmeyn.** Taleefannadu waxay isticmaalaan farta nidaamka. Web-ka, farta waxaa laga soo dejiyaa internet-ka (offline waxay noqotaa sanduuqyo). Farta OFL ee la xirmeeyo waa go'aan dambe (R-T3, D-09).
3. **Wax walba waa xog tijaabo ah.** Waxaa beddeli doona JSON la xaqiijiyay (wajiga xogta).
4. **Codka:** UI-ga keliya ayaa diyaar ah. Hirgelinta `just_audio` iyo cod la xaqiijiyay waxay imaan doonaan wajiga codka.
5. **Golden test-yo lama samayn.** Waxay sugayaan farta la xirmeeyo, si sawirradu u noqdaan kuwo deggan.
6. **Akhristaha shaashadda** (TalkBack/VoiceOver) qalab dhab ah laguma tijaabin. Semantics waa la dhigay, tijaabada buuxda se waxay ku jirtaa wajiga hagaajinta.
7. **Go'aannadii furnaa ee Wajiga 1 weli waa furan yihiin:** D-01 (app id weli waa `com.example.barosalaada`), D-02 (`web/` iyo `windows/` weli way jiraan; web-ka waxaa loo isticmaalay hubinta muuqaalka oo keliya).
8. **Commit lama samayn.** Kaydka git waa madhan yahay.
