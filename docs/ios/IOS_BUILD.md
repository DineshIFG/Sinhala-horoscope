# LagnaChat iPhone (iOS) app eka build karala App Store ekata danna

Cloud eken iOS build karanna bae (Apple eka Mac ekak illanawa). Code eka iOS walata
lasthi. Oyata thiyena paara dekak:

- **A. Mac ekak thiyenawa nam** (oyage / yaluwekuge / Mac mini rent ekak) → section 2
- **B. Mac nathuwa: Codemagic** (cloud Mac, maasekata free minutes 250, personal account eke witharai) → section 3
- **C. Developer account nathuwa, oyage iPhone eke test karanna witharak: Sideloadly** (Windows PC eken) → section 0

A, B dekatama kalin section 1 karanna oni. C ekata oni naha.

---

## 0. Sideloadly eken oyage iPhone eke test karanna (free, Windows)

App Store ekata danna bae, oyage phone eke test karanna witharai.

**1) Unsigned .ipa eka ganna (Codemagic, free):**
1. https://codemagic.io → GitHub eken sign in → hadahana repo eka add karanna (repo eke `codemagic.yaml` thiyenna oni).
2. **Start new build** → workflow **`ios-sideload`** select karanna → Start. (~15-20 min)
3. Build eka iwara unama **Artifacts** eken `LagnaChat-unsigned.ipa` download karanna.

**2) Windows eke ona dewal:**
- **iTunes** saha **iCloud** apple.com eken download karana version eka (Microsoft Store version eka nemei)
  install karanna. Sideloadly ekata ewage driver oni.
- **Sideloadly**: https://sideloadly.io

**3) iPhone eka:**
- USB cable eken PC ekata gahala, phone eke "Trust This Computer" → Trust.
- iOS 16+ nam: Settings → Privacy & Security → **Developer Mode** → On (phone eka restart wenawa).

**4) Install:**
1. Sideloadly open karala, `.ipa` eka drag karanna.
2. iDevice eke oyage iPhone eka thiyenawada balanna, **Apple ID** eka type karanna
   (wenama free Apple ID ekak use karana eka hondai) → **Start** → Apple ID password / 2FA code.
3. Phone eke: Settings → General → **VPN & Device Management** → oyage Apple ID eka → **Trust**.
4. LagnaChat open karanna.

**Free Apple ID limits:**
- App eka **dawas 7kin** open wenne naha. Aayeth Sideloadly eken install karanna (data nathi wenne naha).
- Ekaparakata sideload apps **3i**, sathiyakata aluth app IDs 10i.
- Push notifications, App Groups wage capabilities naha.

**Ape app eke mokakda wada, mokakda naha:**
| Feature | Sideloadly (free) |
| --- | --- |
| Kendaraya, porondam, palapala, PDF | Wada |
| Notifications (palapala, poya, Rahu) | Wada (local notifications, push oni naha) |
| AdMob TEST ads, coins | Wada |
| Share (WhatsApp, PDF) | Wada |
| Home screen widget | **Naha** (App Group + widget extension oni; developer account eka ekka Xcode eken witharai) |
| Invite friend bonus | iPhone eke kohomath naha |

App Store ekata danna welawa enakota section 1 + 3 (paid account, `ios-release` workflow).

---

## 1. Apple Developer account eka (ekaparak)

1. https://developer.apple.com/programs/enroll/ → **Individual** widiyata enroll wenna
   (Apple ID ekak + 2-factor on karala thiyenna oni). Gana **USD 99 / awuruddata**.
   Individual nam D-U-N-S number oni naha. App Store eke "seller" widiyata oyage nama penawi.
2. Approve unata passe https://appstoreconnect.apple.com → **Apps → + → New App**
   - Platform: iOS
   - Name: `LagnaChat: Horoscope, Porondam` (30 characters max, kalin kenek gaththa nam wenas karanna)
   - Primary language: English (U.K.) (Sinhala App Store eke naha; Tamil thiyenawa)
   - Bundle ID: `lk.lagnachat.app` (list eke naththam developer.apple.com → Identifiers → + eken hadanna)
   - SKU: `lagnachat-ios`
3. App eka hadapu gaman **App Information → Apple ID** (ankayak, ude `6739012345` wage) copy karaganna.
   Eka `lib/share/referral.dart` eke `appStoreId = ''` ekata danna. Ethakota iPhone eken share
   karana link eka App Store link eka wenawa.

## 2. Mac ekak thiyenawa nam

Mac eke ona: Xcode (App Store eken, aluthma eka), Flutter (https://docs.flutter.dev/get-started/install/macos).

```bash
git clone <oyage hadahana repo>
cd hadahana
flutter pub get
open ios/Runner.xcworkspace
```

Xcode eke:

1. Left side **Runner** → TARGETS **Runner** → **Signing & Capabilities**
   - "Automatically manage signing" tick
   - Team: oyage Apple Developer team eka
   - Bundle Identifier: `lk.lagnachat.app`
2. Phone eka USB eken gahala, `flutter run --release` (phone eke Settings → Privacy → Developer Mode on karanna)
3. Test karanna (yata checklist eka).
4. Upload:
   ```bash
   flutter build ipa --release
   ```
   Passe `build/ios/archive/Runner.xcarchive` eka Xcode eken open karala **Distribute App →
   App Store Connect → Upload**. Nathnam **Transporter** app eken `build/ios/ipa/*.ipa` eka upload karanna.
5. Upload karana hama parakadi `pubspec.yaml` eke `version: 2.0.0+2` eke `+` passe ankaya 1kin wadi karanna.

### Home screen widget eka (optional, Mac eke Xcode eken witharai)

`docs/ios/TodayWidget.swift` file eke uda steps 5 thiyenawa (Widget Extension target ekak hadala,
App Group `group.lk.lagnachat.app` Runner ekatai widget ekatai dekatama danna). Dart side eka
lasthi. Widget eka nathuwath app eka hondata wada.

## 3. Mac nathuwa: Codemagic

1. https://codemagic.io → GitHub eken sign in → hadahana repo eka add karanna.
2. App Store Connect → **Users and Access → Integrations → App Store Connect API → +**
   - Name: `codemagic`, Access: **App Manager** → Generate → `.p8` file eka download karanna
     (eka parai download karanna puluwan, hoda thanaka thiyaganna). Issuer ID, Key ID copy karaganna.
3. Codemagic → **Team settings → Integrations → Developer Portal → Connect**
   - Name: `hadahana-asc` (repo eke `codemagic.yaml` eke thiyena namama)
   - Issuer ID, Key ID, `.p8` file eka danna.
4. Codemagic → **Team settings → Code signing identities → iOS certificates → Generate certificate**
   (Apple Distribution). 
   Passe developer.apple.com → **Profiles → +** → Distribution: **App Store Connect** → App ID `lk.lagnachat.app` →
   e certificate eka → Generate. Eeta passe Codemagic → **iOS provisioning profiles → Fetch profiles** (profile ekak Apple eke naththam fetch karanna deyak naha).
5. Repo eke `codemagic.yaml` eke `APP_STORE_APPLE_ID: "0000000000"` wenuwata section 1 eke Apple ID ankaya danna, commit + push.
6. Codemagic eke app eka → **Start new build** → workflow `ios-release`. Hari giyoth build eka
   TestFlight ekata yanawa (~20-30 min).
7. Oyage iPhone eke **TestFlight** app eka install karala test karanna.

Widget extension eka add karoth eekata wenama provisioning profile ekak oni
(`lk.lagnachat.app.TodayWidget`); step 4 dima ekath fetch karanna.

## 4. Test checklist (iPhone eke)

- [ ] App eka open wenawa, Sinhala / Tamil akuru hariyata penawa
- [ ] Kendaraya hadanawa (sweph iPhone eke wada karanawa)
- [ ] Ads: **TEST** ads penawa (banner, interstitial, rewarded → coins 10)
- [ ] Notification permission eka ahanawa; paandara 7ta palapala notification enawa
- [ ] Share (kendaraya picture, ada palapala card, invite) WhatsApp ekata yanawa
- [ ] PDF eka hadala share / print karanna puluwan
- [ ] Settings eke bhasha maru karaddi okkoma wenas wenawa

## 5. AdMob ids (iOS)

AdMob eke iOS app eka (LagnaChat, `lk.lagnachat.app`) hadala real ids dala thiyenawa.
**Release build** eke real ids, **debug build** eke Google TEST ids:

| Mokakda | File eka | Release (real) | Debug (TEST) |
| --- | --- | --- | --- |
| AdMob iOS app id | `ios/Flutter/Release.xcconfig` / `Debug.xcconfig` → `GAD_APP_ID` (Info.plist eka `$(GAD_APP_ID)` gannawa) | `~4927819501` | `~1458002511` |
| Banner | `lib/ads/ad_service.dart` → `iosRealBanner` | `.../7515947681` | `.../2934735716` |
| Interstitial | `iosRealInterstitial` | `.../8170553802` | `.../4411468910` |
| Rewarded | `iosRealRewarded` | `.../6011294325` | `.../1712485313` |

Codemagic `flutter build ios --release --no-codesign` kiyanne release build ekak, e nisa
e ipa eke **real ads** pennanawa.

Wedagath: oyage real ads oyama click karanna epa (AdMob account eka ban wenna puluwan).
Test karaddi AdMob eke oyage phone eka "test device" ekak widiyata add karanna.

AdMob → **Privacy & messaging**:
- **GDPR message** ekak hadanna (Europe users la walata; app eka dan UMP form eka penwanawa).
- **IDFA explainer (ATT) message** ekak hadanna. Ethakota iPhone eke "Allow tracking?" kiyana
  Apple prompt eka UMP eken penwanawa. `Info.plist` eke `NSUserTrackingUsageDescription` text eka dan thiyenawa.
- Allow nokaloth wena ads (non-personalized) penawa, app eka wada.

Google eke full SKAdNetwork list eka (~50) https://developers.google.com/admob/ios/quick-start
eke "Complete example" eke thiyenawa. Dan Info.plist eke Google eke eka (`cstr6suwn9`) witharai;
anith ad networks walin ganna nam okkoma copy karanna.

## 6. App Store Connect eke purawanna oni dewal

- **Listing text**: `docs/ios/APP_STORE_LISTING.md` (English + Tamil; Sinhala text English listing eke athule)
- **Screenshots**: iPhone 6.9" (1320 x 2868) witharak athi (app eka iPhone-only karala thiyenne; iPad screenshots oni naha)
- **Privacy Policy URL**: oni-ma-i (ads nisa). Free GitHub Pages / Google Sites page ekak hadanna.
- **App Privacy** (privacy label): AdMob nisa me tika "Yes" kiyanna:
  - Data used to track you: **Device ID** (advertising identifier)
  - Data linked/not linked: **Identifiers (Device ID)**, **Usage Data (Product Interaction, Advertising Data)**,
    **Diagnostics (Crash Data, Performance Data)**, **Location (Coarse, IP eken)**
  - Purpose: Third-Party Advertising, Analytics
  - Horoscope data (nama, upan dinaya) phone eke witharai, server ekakata yanne naha → "Data Not Collected" ekata watenne naha, ehema danna epa.
  Google eke guide eka balanna: "AdMob: Prepare for Apple's App Store data disclosure requirements".
- **Age rating** questionnaire: astrology/ads walata "None" uttara walin 4+ wage ekak enawa.
- **Export compliance**: Info.plist eke `ITSAppUsesNonExemptEncryption = false` dala thiyenawa, ahanne naha.
- **Pricing**: Free. Availability: Sri Lanka + India + oni rata.

## 7. Apple review eke risk eka (kiyawanna!)

Apple guideline **4.3 (Spam)** eke "fortune telling / horoscope" apps "saturated category" kiyala
thiyenawa. Saaman horoscope app ekak nam reject karanna puluwan. Ape app eka Sri Lankan-specific nisa
chance hondai, eth **App Review notes** eke meka liyanna:

> LagnaChat is built for Sri Lankan users: it calculates the horoscope offline with Swiss Ephemeris
> (Lahiri ayanamsa), the 20 Sri Lankan porondam (marriage matching), the Sinhala/Tamil almanac
> (litha, Rahu kalaya, poya days), auspicious times (nekath) as PDF and Sinhala/Tamil New Year times.
> Most screens are in Sinhala and Tamil. No login is needed.

Reject unoth, Resolution Center eken reply karala features penwanna; nathnam mata kiyanna.

## 8. iOS eke wenas wena dewal (Android ekata wada)

- **Invite bonus**: App Store eka referral code ekak denne naha, e nisa iPhone eken install karana
  yaluwata "friend bonus" 30 laebenne naha. Share karana kenata share bonus 5 laebenawa.
- **Notifications**: iPhone eka ekapara thiyaganne notifications 64i. App eka langama 60 witharak
  schedule karanawa (family 6 denekuta palapala yanawa, app eka open karana hama parakadi aluth wenawa).
- **Widget**: Xcode eken widget extension eka add karanakan iPhone eke widget naha.
