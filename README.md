# My Golf Handicap — iOS (SwiftUI)

Native SwiftUI iOS app for **My Golf Handicap** (App Store name: *My Golf Handicap Index*), matching the Android v1.0.8 feature set: WHS Handicap Index estimate from up to 20 saved 18-hole rounds, Course Handicap banner with editable Par, 42 verified SoCal courses / 145 tees, manual course entry, and a bottom AdMob banner.

Unofficial estimate — not affiliated with, endorsed by, or an official GHIN service.

## Identifiers

| Item | Value |
| --- | --- |
| Apple Developer Team | `LK6D22CWRJ` (Individual — Hosung Na) |
| Bundle ID | `com.hosungna.golfhandicap` |
| App Store Connect App ID | `6853748616` |
| Deployment target | iOS 16.0 |
| Version | 1.0.0 (Build 1) |
| AdMob publisher | `pub-2947983745736162` (hosungna.cpa@gmail.com) |
| AdMob iOS App ID | `ca-app-pub-2947983745736162~1270062946` |
| AdMob iOS Banner unit | `ca-app-pub-2947983745736162/3678256946` |

Other App IDs registered on the same team (reserved for later): `com.hosungna.textviewer` (Textviewer), `com.hosungna.golfbbopgi` (Golf Bbopgi).

## Project layout

```
project.yml                     XcodeGen spec (project source of truth)
MyGolfHandicap/
  MyGolfHandicapApp.swift       @main App entry (GolfStore + AdsManager)
  ContentView.swift             Main screen (index card, add round form, rounds list)
  Models.swift                  GolfRound, HandicapCalculator (WHS Rule 5.2a table)
  Courses.swift                 42 courses / 145 tees (byte-for-byte Android v1.0.8 data)
  CourseHandicapBanner.swift    Inline Course Handicap banner (editable Par)
  ManualCourseBox.swift         Collapsible "Add course manually" box + LabeledField
  DateUtils.swift               MMDDYYYY validation and legacy date display
  Persistence.swift             GolfStore (UserDefaults JSON: rounds, courses_v1)
  AdsManager.swift              ATT request then MobileAds.shared.start()
  BannerAdView.swift            GADBannerView / BannerView UIViewRepresentable
  Theme.swift                   Masters Emerald & Gold palette
  Info.plist                    GADApplicationIdentifier, SKAdNetworkItems, ATT usage text
  Assets.xcassets/AppIcon      1024×1024 App Icon (no alpha)
.github/workflows/build-ios.yml macOS CI: xcodegen + unsigned simulator build
LICENSE                         Proprietary — Copyright (c) 2026 Hosung Na
```

## Build locally (macOS)

```bash
brew install xcodegen
xcodegen generate
open MyGolfHandicap.xcodeproj
```

Command line (same as CI):

```bash
xcodebuild -project MyGolfHandicap.xcodeproj -scheme MyGolfHandicap \
  -configuration Debug -destination 'generic/platform=iOS Simulator' \
  CODE_SIGNING_ALLOWED=NO build
```

## CI

GitHub Actions `Build iOS App` runs on `macos-latest` for every push to `main`: installs XcodeGen, generates `MyGolfHandicap.xcodeproj`, resolves the Google Mobile Ads Swift package, builds for iOS Simulator unsigned, and (best effort) boots a simulator, installs the app, launches it and uploads a screenshot artifact.

## Signing & upload (next step)

Automatic signing for Team `LK6D22CWRJ` is configured in `project.yml`. To archive and upload to TestFlight / App Store Connect from CI, add an **App Store Connect API Key** (`.p8`, Key ID, Issuer ID) and an **Apple Distribution certificate** (`.p12` + password) as GitHub Actions secrets, then run `xcodebuild archive` + `xcodebuild -exportArchive` with an `ExportOptions.plist` (destination `upload`) or `xcrun altool`/`notarytool`.
