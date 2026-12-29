# 04 — Platform feasibility: stores, iOS from Windows, data, Flutter

Researched 2026-12-29. Prices in USD.

**Evidence tags:** `[V]` = verified, page opened (read through a summarising fetch tool, or as raw page/API data). `[S]` = search snippet only. `[I]` = inference or judgement. `[L]` = observed locally in this repo, or by running a throwaway project with Flutter 3.44.3 on this Windows machine.

## 0. Verdict

| Question | Answer |
|---|---|
| Can this ship on both stores? | **Yes.** Several near-identical apps are live on both. The firearms rules target sales and manufacture, not scoring. |
| Can iOS ship from Windows with no Mac? | **Yes** for build, sign, TestFlight and submit. The gap is debugging: someone needs a physical iPhone, ideally also an iPad with Pencil. |
| Minimum cash cost | **$124 in year 1** ($99/yr Apple + $25 once for Google), then $99/yr. CI can be $0. |
| Is a server needed for v1? | **No.** Use OS backup plus explicit file export/import. Defer accounts and sync. |
| Longest lead-time item | Google Play's **12 testers for 14 continuous days** (new personal accounts), then a review of about a week. |
| Camera hole detection | **No-go for v1.** Later, only as "photo plus tap to mark", then assisted detection. |
| Watch apps | **No-go.** Each needs a separate native app. |

### Repo problems to fix before any store build `[L]`
1. `applicationId` and the iOS bundle ID are still `com.example.*`. Choose the permanent ID before the first upload, because it cannot sensibly change afterwards.
2. The Android `release` build is signed with the debug key.
3. `INTERNET` is declared only in the debug and profile manifests, not `main`. The current Supabase sign-in will probably fail in release builds unless a plugin's manifest merges the permission in. Check the merged manifest. If Supabase is removed, leave the permission out, which also proves the app is offline.
4. CI uses `channel: stable` unpinned, so it now gets 3.50.x while local is 3.44.3. Flutter 3.50 deprecates in-framework Material (§4.6), so `--fatal-infos` is likely to fail `[I]`. **Pin the version.**
5. CI never builds an APK or an iOS app. It only analyses and tests.
6. `drift` resolves to 2.34 with `sqlite3` 3.3.3, but the obsolete `sqlite3_flutter_libs` 0.5.42 is still a dependency (§3.1).
7. `main()` awaits `Supabase.initialize` before `runApp`. The network SDK is on the cold-start path of an app meant for ranges with no signal.
8. The DB is at `schemaVersion` 4 with hand-written `ALTER TABLE` steps, no exported schemas and no migration tests.
9. The app has email/password sign-up but no account deletion. Both stores would reject that (§1.4).
10. The iOS Runner has no `PrivacyInfo.xcprivacy`, and `android:label` is `target_sheet`.

---

## 1. Store policy

### 1.1 Firearms content
- **Apple 1.1.3** bars "Depictions that encourage illegal or reckless use of weapons and dangerous objects, or facilitate the purchase of firearms or ammunition." `[V]` https://developer.apple.com/app-store/review/guidelines/
- **Google Play, Dangerous Products** bars apps that facilitate the sale of explosives, firearms, ammunition or certain accessories, and apps that give instructions for manufacturing them or converting to automatic fire. `[V]` https://support.google.com/googleplay/android-developer/answer/9878810
- A scorebook breaches neither. `[I]`
- **Rules for the spec** `[I]`:
  - No shop links, affiliate links, ammo or gun price data, or "buy" buttons.
  - **No handloading recipes.** The Play wording covers ammunition manufacture instructions. A free-text "load/ammo" field that the user fills in is a record, not instructions, and is lower risk.
  - Store screenshots show targets and plots. Avoid people, hunting, and tactical imagery.

### 1.2 Precedents (live listings)
| App | Evidence |
|---|---|
| Shotlog | iOS **9+**, descriptor "Infrequent: Guns or Other Weapons", Sports, free with Pro at $4.99/mo, $9.99/3 mo, $29.99/yr. `[V]` https://apps.apple.com/us/app/shotlog-shooting-logbook/id1445374487 Android **Everyone**, 5K+. `[V]` https://play.google.com/store/apps/details?id=com.shotlog |
| Shooting Score App | iOS **9+**, same descriptor, Utilities, free. `[V]` https://apps.apple.com/us/app/shooting-score-app/id6823931723 |
| TargetLog (ISSF) | Android **Everyone**, 1K+. `[V]` https://play.google.com/store/apps/details?id=net.bclean.targetlog |
| Shooter: Target Scanner | Android **Everyone**, 100+. `[V]` https://play.google.com/store/apps/details?id=com.getshooter.app |
| Fullbore | iOS, free, last updated **2015-08-27**, 3 GB ratings. A direct but abandoned competitor. `[V]` https://itunes.apple.com/lookup?id=1021625517&country=gb |
| SC: Plotter | iPhone and iPad, TR/F-Class plotting, iCloud sync, CSV export. No Android mentioned. `[V]` https://shootingcompanion.com/ |
| Vbull Club | A search result describes a fullbore e-scorebook rated 13+ `[S]`. Its App Store URL returned **404** in US, GB, AU, NZ and CA on 2026-12-29, so it may be delisted. https://apps.apple.com/gb/app/vbull-club/id6502668121 |

Note: Apple's iTunes lookup API reports 4+ for Shotlog while its store page says 9+. Trust store pages, not the API, for ratings.

### 1.3 Age rating
- Apple: "Infrequent guns or other weapons" gives **9+**, and "Frequent" gives **13+**. The definition includes *references to* weapons. `[V]` https://developer.apple.com/help/app-store-connect/reference/app-information/age-ratings-values-and-definitions/
- **Plan:** answer "Infrequent" (rifle names in text, no weapon depictions), expect 9+, and accept 13+ if review disagrees. `[I]`
- Play requires the IARC questionnaire. Misrepresenting content can lead to removal. `[V]` https://support.google.com/googleplay/android-developer/answer/9859655 Precedents suggest "Everyone". `[I]`
- **US state age laws:** Texas SB 2420 has been in effect since June 2026, with an appeal pending `[S]` https://www.wiley.law/alert-Key-Developments-With-State-App-Store-Accountability-Acts-as-Texas-Act-Takes-Effect. Apple says developers must adopt new capabilities to meet their obligations `[V]` https://developer.apple.com/news/?id=btkirlj8. Google offers the Play Age Signals API (beta) `[V]` https://developer.android.com/google/play/age-signals/overview. I could not establish what a no-account, no-IAP utility must do. **Recheck before launch; this needs a human decision, possibly legal advice.**

### 1.4 Technical and account requirements
| Requirement | Current state | Source |
|---|---|---|
| Apple SDK | Xcode 26+ with the iOS 26 SDK, since 2026-04-28 | `[V]` https://developer.apple.com/news/upcoming-requirements/ |
| Apple minimum target | iOS 13+, since 2026-09-09. Repo is at 13.0, but **Flutter 3.50 supports iOS 15+** | `[V]` same page; `[V]` https://docs.flutter.dev/reference/supported-platforms |
| UIScene | Apps built with Xcode 27 that lack UIScene fail to launch. The repo already has `SceneDelegate` and a scene manifest `[L]` | `[V]` https://docs.flutter.dev/release/breaking-changes/uiscenedelegate |
| Launch screen | Required for submission from iOS 27. The repo has one `[L]` | `[V]` https://developer.apple.com/documentation/technotes/tn3192-migrating-your-app-from-the-deprecated-uirequiresfullscreen-key |
| Privacy manifest | Needed for listed SDKs, which include Flutter, path_provider, share_plus, file_picker and shared_preferences_ios. Approved reasons are required for listed APIs | `[V]` https://developer.apple.com/support/third-party-SDK-requirements/ |
| Google target SDK | **API 36**, since 2026-08-31. Flutter 3.44.3 defaults to compile/target 36, min 24 | `[V]` https://support.google.com/googleplay/android-developer/answer/11926878; `[V]` https://github.com/flutter/flutter/blob/3.44.3/packages/flutter_tools/gradle/src/main/kotlin/FlutterExtension.kt |
| EU trader status (DSA) | Must be declared or the app is removed from the EU App Store | `[V]` https://developer.apple.com/news/upcoming-requirements/ |
| Login not forced | Apple 5.1.1(v): without significant account-based features, let people use the app without a login | `[V]` https://developer.apple.com/app-store/review/guidelines/ |
| Account deletion | Apple: in-app if accounts can be created. Google: in-app **and** a public web link | `[V]` same guidelines; `[V]` https://support.google.com/googleplay/android-developer/answer/13327111 |
| Social login | Apple 4.8: any third-party login needs an equivalent privacy-preserving option. Sign in with Apple is the usual answer `[I]`. Exempt if using only your own account system, such as email | `[V]` same guidelines |
| User content | Apple 1.2: sharing features need filtering, reporting, blocking and contact details. **Public feeds, comments or photos trigger this** | `[V]` same guidelines |

No accounts in v1 removes deletion, 4.8 and most privacy-label work at once. `[I]`

### 1.5 Accounts, fees and the Play testing gate
- Apple Developer Program: **$99/year**. `[V]` https://developer.apple.com/programs/enroll/
- Google Play: **$25 once**, 18+, ID verification. `[V]` https://support.google.com/googleplay/android-developer/answer/6112435
- **Personal Play accounts created after 2023-11-13 need a closed test with at least 12 testers opted in for 14 continuous days**, then an application. Review usually takes 7 days or less. Internal testing does not satisfy this. `[V]` https://support.google.com/googleplay/android-developer/answer/14151465
- Organisation accounts need a D-U-N-S number: free, up to 30 days. Play displays a personal account's **legal name and country**, plus the full address if monetised. `[V]` https://support.google.com/googleplay/android-developer/answer/13628312
- The rule is written for personal accounts, so an organisation account should avoid it `[I]`. If a club or company can own the app, start D-U-N-S now.
- Android developer verification expands globally in 2027. Play registers most apps automatically. `[V]` https://developer.android.com/developer-verification
- **Plan:** recruit 15–20 Android shooters from a club, to allow for dropouts, and treat the 14 days as the real beta. `[I]`

---

## 2. Shipping iOS from Windows

Flutter's docs say releasing needs macOS and Xcode. A cloud macOS runner satisfies that. The docs give a CLI path using Codemagic CLI Tools with an App Store Connect API key (App Manager), which creates signing files and publishes. `[V]` https://docs.flutter.dev/deployment/ios

| Option | Cost | Notes |
|---|---|---|
| **GitHub Actions** | macOS $0.062/min, Linux $0.006/min `[V]` https://docs.github.com/en/billing/reference/actions-runner-pricing. **Standard runners are free for public repos.** Free private accounts include $12/month of usage `[V]` https://docs.github.com/en/billing/concepts/product-billing/github-actions, or about 190 macOS minutes `[I]` | The repo is currently **public** `[V]` https://api.github.com/repos/424junheelee/Target-Sheet-App. `macos-26` has Xcode 26.6 as default `[V]` https://github.com/actions/runner-images/blob/main/images/macos/macos-26-arm64-Readme.md |
| **Codemagic** | 250 free macOS M2 min/month, then $0.095/min `[V]` https://codemagic.io/pricing/ | Advertises building, signing and publishing from Windows `[V]` https://codemagic.io/start/. Generates certificates from an API key `[V]` https://docs.codemagic.io/yaml-code-signing/signing-ios/ |

**Recommendation:** use GitHub Actions for everything, with Codemagic CLI Tools *inside* the workflow for signing. Keep the hosted Codemagic service as the fallback if signing takes more than a day. `[I]`

GitHub's own guide assumes exporting the certificate and profile from Xcode `[V]` https://docs.github.com/en/actions/how-tos/deploy/deploy-to-third-party-platforms/sign-xcode-applications, so agents should not follow it here.

**Human-only steps (agents cannot do these):**
1. Enrol with Apple. Create the bundle ID and the app record.
2. Create a **Team** API key, not an individual one. Provisioning endpoints require a team key. `[V]` https://docs.fastlane.tools/app-store-connect-api/ The `.p8` downloads only once.
3. Generate an RSA private key for the certificate, for example with `openssl` in Git Bash. Store it as a secret and back it up. Reuse it, because Apple allows only three distribution certificates per account. `[V]` https://docs.codemagic.io/yaml-code-signing/signing-ios/
4. Add the secrets to GitHub. **The origin repo belongs to `424junheelee`,** so either that owner grants access or the project moves to a repo the user controls.
5. Create the Play upload keystore and back it up off this machine. `[V]` https://docs.flutter.dev/deployment/android

Secrets must never be committed, and signing jobs must run only on tags or manual dispatch, never on fork PRs. This matters more in a public repo. `[I]`

**TestFlight:** 100 internal testers with no review; 10,000 external testers after the first build is reviewed; builds last 90 days. `[V]` https://developer.apple.com/help/app-store-connect/test-a-beta-version/testflight-overview and `[V]` https://developer.apple.com/testflight/

**What stays hard without a Mac** `[I]`: no local iOS hot reload, native crash debugging, or simulator. Mitigations are an unsigned `flutter build ios --no-codesign` on each PR, minimal native iOS code, integration tests on a CI simulator, and a real iPhone on TestFlight. If iOS-only bugs become frequent, a used Mac mini is worth more than extra CI work.

---

## 3. Offline-first data

### 3.1 drift
- drift is healthy: **2.36.0**, 2026-12-09, Dart 3.10+. `[V]` https://pub.dev/api/packages/drift
- Version 2.32 moved to `sqlite3` 3.x; 2.31 makes step-by-step migrations throw on downgrade. `[V]` https://pub.dev/packages/drift/changelog
- `sqlite3_flutter_libs` is **end-of-life**. With sqlite3 3.x, remove it. `[V]` https://pub.dev/packages/sqlite3_flutter_libs sqlite3 3.x bundles SQLite through build hooks. `[V]` https://pub.dev/packages/sqlite3
- An in-memory drift 2.36 test passed on this Windows machine with no manual SQLite install (SQLite 3.53.4). `[L]`

**Migration testing — make this mandatory:**
- Run `dart run drift_dev make-migrations` before and after each schema change. It writes schema snapshots, step-by-step migrations and tests. `[V]` https://drift.simonbinder.eu/migrations/
- `SchemaVerifier` compares the migrated schema with the expected one, and data-integrity tests check that rows survive. `[V]` https://drift.simonbinder.eu/migrations/tests/
- CI should fail if `schemaVersion` changes with no matching committed schema file. `[I]`
- **Decision needed:** has any real user data been stored at v4? If not, reset to a clean v1 before launch. If yes, snapshot v4 first. `[I]`

### 3.2 Backup without a server
Losing seasons of data is the worst failure a logbook can have. `[I]` Use all three layers:

| Layer | What it does | Limits |
|---|---|---|
| **iOS iCloud Backup** | Includes app data `[V]` https://support.apple.com/en-us/108770. `tmp` and `Library/Caches` are excluded `[V]` https://developer.apple.com/documentation/foundation/optimizing-your-app-s-data-for-icloud-backup. The DB is in Documents, so it is covered `[L]` | The user must have it on and have space. It restores a device; it is not sync |
| **Android Auto Backup** | On by default for app files and databases. Restores on reinstall `[V]` https://developer.android.com/identity/data/autobackup | **25 MB per app.** Above that, cloud backup stops. Needs 24 h since the last run, an idle device and Wi-Fi. Only the latest copy is kept `[V]` same page |
| **Explicit export/import** | One versioned file through the share sheet to Drive, iCloud, email or another phone | The user has to act, so prompt for it |

Design consequences `[I]`:
- **Photos threaten the 25 MB limit.** Exclude them from `<cloud-backup>` but include them in `<device-transfer>` with `dataExtractionRules`. Tell the user they are not cloud-backed. Also supply `fullBackupContent` rules for Android 11 and lower.
- Enable Android 16 QPR2's `cross-platform-transfer` for iOS only after launch, if at all.
- **Export format:** a ZIP containing `manifest.json` (format version, app version, counts), JSON data, and optional photos. Prefer this to a raw `.db`, which ties the format to the schema. Import must validate everything first, run in one transaction, match on UUID, be safe to repeat, and show a preview.
- Take an automatic local snapshot before every migration and import. `VACUUM INTO` produces a consistent copy of a live database. `[V]` https://www.sqlite.org/lang_vacuum.html Keep the last three.
- Remind the user after about 10 new sessions without an export.
- CSV is for spreadsheets and coaches. It is not the restore format.

### 3.3 Sync options
| Option | State | Assessment |
|---|---|---|
| **PowerSync + Supabase** | Dart SDK 2.6.5, 2026-12-08 `[V]` https://pub.dev/api/packages/powersync. Drift bridge 0.3.1 is **beta** `[V]` https://docs.powersync.com/client-sdks/orms/flutter-orm-support | Best technical fit |
| Brick + Supabase | Last release 2025-07-08 `[V]` https://pub.dev/api/packages/brick_offline_first_with_supabase. No documented conflict handling `[V]` https://pub.dev/packages/brick_offline_first_with_supabase | Would replace drift. No |
| ElectricSQL (Dart) | **Discontinued**, last release 2024-07 `[V]` https://pub.dev/api/packages/electricsql | No |
| Hand-written sync on Supabase | No extra vendor | The hard parts (deletes, partial pulls, retries, clocks) are risky work for agents. Only for one-way backup |
| Whole-file cloud backup | Upload the §3.2 archive to Supabase Storage | A cheap middle step. No merging |

**Costs**
- PowerSync: Free allows 2 GB synced/month and 50 concurrent clients, and **deactivates after 7 idle days**. Pro is from **$49/month**. A self-hosted Open Edition is free. `[V]` https://www.powersync.com/pricing
- Supabase: Free allows 2 active projects, 500 MB database and 50,000 MAU. Pro is from **$25/month**. `[V]` https://supabase.com/pricing
- **Free-tier pausing is still current.** Projects with too little activity over 7 days may be paused, and can be restored within 1 year. `[V]` https://supabase.com/docs/guides/platform/free-project-pausing For a seasonal sport, an off-season pause is likely. `[I]`
- Production sync therefore costs about **$74/month**, or $888/year. `[I, sum of the two]`

**Conflict model:** PowerSync's default is per-field last-write-wins applied by your backend, and deletes win. `[V]` https://docs.powersync.com/handling-writes/handling-update-conflicts
- That suits one shooter with two devices. `[I]`
- It is **dangerous for the current schema**, which stores every shot in one `shotsJson` column. Two devices editing one card would silently lose a whole set of shots. `[I]` `[L]`

**Recommendation:** no sync in v1. Add it when at least one holds `[I]`:
1. A feature genuinely needs a server, such as team/coach sharing or club matches.
2. Users repeatedly ask for multi-device use, and revenue covers about $75/month.

**Cheap preparation now** `[I]`: UUID keys, UTC `createdAt`/`updatedAt`, soft delete (`deletedAt`), one row per shot, and all writes through repositories. Remove `supabase_flutter`, the login screen and the hard-coded project URL from the v1 build.

---

## 4. Flutter specifics

### 4.1 Touch, stylus and Apple Pencil
- Flutter distinguishes `touch`, `stylus` and `invertedStylus`. `[V]` https://api.flutter.dev/flutter/dart-ui/PointerDeviceKind.html Pointer events expose pressure, tilt and contact radius. `[V]` https://api.flutter.dev/flutter/gestures/PointerEvent-class.html
- **I found no built-in palm-rejection API.** Projects filter by pointer kind themselves. `[S]` https://github.com/swiftsaneai/sanenotes/issues/295
- Known bug: Pencil **hover** on iPad is reported as `mouse`. Pencil *touch* is reported correctly. Open as of October 2026. `[V]` https://github.com/flutter/flutter/issues/195249 Never switch UI mode on hover.
- **Spec** `[I]`:
  - Finger: touch down shows a magnified loupe with the crosshair offset above the fingertip; drag to refine; lift to place. A fingertip hides the point being plotted.
  - Stylus: the mark goes exactly at the tip, with no offset. For about 500 ms after a stylus event, ignore touches for placement.
  - Two fingers pan and zoom. A second finger landing cancels a pending shot. The current canvas uses only `onPanStart/Update/End` `[L]`, so it cannot tell these cases apart.
  - Always offer 1-tap undo and nudge buttons. Pressure is not needed.

### 4.2 Painter and golden tests
- Pass a `repaint` listenable to the painter to skip build and layout. `semanticsBuilder` makes painted content readable by screen readers. `[V]` https://api.flutter.dev/flutter/rendering/CustomPainter-class.html
- Goldens made on Windows will likely differ on other systems, and `flutter test` uses the block font Ahem by default. `[V]` https://api.flutter.dev/flutter/flutter_test/matchesGoldenFile.html
- Alchemist separates readable platform goldens from CI goldens that replace text with blocks. `[V]` https://pub.dev/packages/alchemist
- **Spec** `[I]`: geometry and scoring are proven by numeric unit tests, never by goldens. Keep about 10–15 goldens, one or two per target family. **Linux CI is the only source of truth,** and a manual workflow regenerates them. Agents on Windows must not run `--update-goldens` to turn a failure green.

### 4.3 Range conditions
- **Wakelock:** `wakelock_plus` needs no permissions, and its author advises against enabling it globally. `[V]` https://pub.dev/packages/wakelock_plus Enable it only on the live shooting screen, with a setting.
- **Contrast:** Flutter's checklist asks for 4.5:1. `[V]` https://docs.flutter.dev/ui/accessibility For sunlight, aim for 7:1 on scores and the active shot, with a dedicated light "Range" theme of near-black on white. `[I]` Respect `MediaQuery.highContrast` (iOS 13+, Android API 34+). `[V]` https://api.flutter.dev/flutter/widgets/MediaQueryData/highContrast.html
- **Haptics:** `HapticFeedback` has light/medium/heavy impact, selection, and success/warning/error methods, but no precise control. `[V]` https://api.flutter.dev/flutter/services/HapticFeedback-class.html Use selection when crossing a ring line and medium on placement. Never make haptics the only signal. `[I]`
- **Save on every shot.** Phones overheat, die and get swapped between apps, so restore the open string on relaunch. `[I]`

### 4.4 Large screens and orientation
- **Android:** with target 36, orientation and resizability locks are ignored at 600 dp and wider. The opt-out disappears at target 37. `[V]` https://developer.android.com/about/versions/16/behavior-changes-16 Edge-to-edge is mandatory on Android 16. `[V]` same page
- **iPad:** `setPreferredOrientations` works only if multitasking is disabled. `[V]` https://api.flutter.dev/flutter/services/SystemChrome/setPreferredOrientations.html `UIRequiresFullScreen`, the key that disables it, is deprecated and will be ignored. From the iOS 27 SDK it no longer prevents resizing **on iPhone either**. `[V]` https://developer.apple.com/documentation/technotes/tn3192-migrating-your-app-from-the-deprecated-uirequiresfullscreen-key
- **Spec** `[I]`: do not lock orientation. Use one breakpoint on available width: a single column below 600, and target plus side panel at 600 and above. Rotating or resizing mid-string must keep the shots, zoom and pending shot. Test at 320×568, 390×844, 844×390, 820×1180 and 1180×820.

### 4.5 Accessibility and export
- Flutter's checklist: 48×48 targets, labelled controls, usable in greyscale and at large text scales, important actions undoable. `[V]` https://docs.flutter.dev/ui/accessibility For cold hands, use 56 or more for main actions. `[I]`
- Add `meetsGuideline` tests for tap targets, labels and contrast. Provide a text shot list next to the plot, plus a non-gesture entry method (value plus clock position). Never code conversion or sighter shots by colour alone. `[I]`
- **PDF:** `pdf` 3.14.0 is pure Dart and works on this toolchain. **Avoid `printing` 6.0.0**, which needs Flutter 3.47+. `[V]` https://pub.dev/api/packages/printing Share the PDF instead of printing it.
- **Image:** `RepaintBoundary.toImage()` at a fixed size and pixel ratio, not the device's. `[I]`
- **CSV:** `csv` 9.0.0. Guard against cells starting with `=`, `+`, `-` or `@`, without breaking negative numbers. `[I]`
- **Share/import:** `share_plus` 13.3.1, passing `sharePositionOrigin` because the iPad sheet is a popover `[V]` https://pub.dev/packages/share_plus, and `file_picker` 13.6.3.

### 4.6 Versions: upgrade or hold?
Latest versions are from the pub.dev API (`https://pub.dev/api/packages/<name>`) `[V]`; the "in repo" column is from `pubspec.lock` `[L]`.

| Package | In repo | Latest | Advice |
|---|---|---|---|
| Flutter | 3.44.3 | 3.50.4 (2026-12-21) `[V]` https://storage.googleapis.com/flutter_infra_release/releases/releases_windows.json | Move to **3.44.9** now (same Dart 3.12.2). Defer 3.50 |
| flutter_riverpod | 2.6.1 | 3.5.0 | **Upgrade now**, while the code is small |
| go_router | 14.8.1 | 18.2.1 | **Go to 17.5.0, not 18** |
| drift / drift_dev | 2.34.x | 2.36.0 | **Upgrade**, and drop `sqlite3_flutter_libs` |

- **Why hold Flutter 3.50:** it formally deprecates the built-in Material and Cupertino libraries in favour of the `material_ui` and `cupertino_ui` packages. `[V]` https://docs.flutter.dev/release/breaking-changes/material-ui-and-cupertino-ui It also needs AGP 9.1.1+ and Gradle 9.3.1+ `[V]` https://docs.flutter.dev/release/breaking-changes/android-build-tool-minimum-versions; the repo has 9.0.1 and 9.1.0 `[L]`. Do this as one isolated task after v1 is stable. Coding agents will also know the old imports better. `[I]`
- **Why not go_router 18:** it depends on `material_ui` `[V]` https://pub.dev/api/packages/go_router, and mixing a migrated dependency with an unmigrated app can crash with "No MaterialLocalizations found" `[V]` (material_ui guide above).
- **Riverpod 3 traps** `[V]` https://riverpod.dev/docs/3.0_migration: failing providers **retry automatically** up to 10 times, off-screen providers pause, `StateProvider` and `StateNotifierProvider` move to `legacy.dart`, and using a `Ref` after disposal throws. Set `retry` to off globally so database errors surface, and check `ref.mounted` after awaits.
- **Proven set** `[L]`: this combination resolved under Flutter 3.44.3: riverpod 3.5.0, go_router 17.5.0, drift 2.36.0, drift_flutter 0.3.1, sqlite3 3.5.2, share_plus 13.3.1, file_picker 13.6.3, wakelock_plus 1.8.2, pdf 3.14.0, csv 9.0.0, alchemist 0.15.0. Only dependency resolution and one drift test were run; **no Android or iOS build was made.**
- **Agent rules** `[I]`: commit `pubspec.lock`, use `--enforce-lockfile` in CI, never bump versions outside a dedicated task, and copy the versions above into the agent instructions, because models tend to write Riverpod 2 and older go_router code.

---

## 5. Camera hole detection and watches

### 5.1 Camera: **NO-GO for v1**
- It is possible, and competitors do it. TargetLog claims on-device detection with tap-to-correct, but publishes no accuracy conditions. `[V]` https://target-log.net/
- Research results are weaker than marketing. One YOLOv8 study reached 96.7% mAP50 on ten unique 26 cm cards and named overlapping holes as future work. `[V]` https://www.mdpi.com/2673-2688/5/1/5 A 25 m rifle study reached 97.0% mAP50 for holes but only **40.3% end to end**. `[V]` https://arxiv.org/html/2601.17062v1
- It is a poor match for this app's core use. In fullbore, the target is hundreds of yards away and each shot is marked, so there is no paper to photograph while plotting. `[I]`
- **Staged path** `[I]`:
  1. After v1: attach a photo, align the rings by hand, tap the holes. No machine learning, and useful for load testing, zeroing and smallbore cards. Shotlog's listing describes this same photo-and-mark approach (§1.2).
  2. Suggested holes, always confirmed by the user, only after collecting several hundred consented, labelled photos. `opencv_dart` 2.3.3 is maintained. `[V]` https://pub.dev/api/packages/opencv_dart
  3. Never fully automatic for a score that counts.

### 5.2 Watch: **NO-GO**
- **Apple Watch:** a search found no official Flutter watchOS support, only a community toolchain in closed beta. `[S]` https://github.com/flutterwatch/flutter-watchos The normal route is a native SwiftUI target built in Xcode, which is a poor fit with no Mac. `[I]`
- **Wear OS:** Flutter can run there as an Android app, but smartwatch support is reportedly not an official goal. `[S]` https://verygood.ventures/blog/building-wear-os-apps-with-flutter-a-very-good-guide/
- Plotting precisely on a watch face is impractical, and match rules on worn devices would need checking. `[I]` Reconsider only for a shot timer or wind note, after clear demand.

---

## 6. Suggested order `[I]`
1. **Now, human:** choose app ID, repo owner and publisher (person or organisation). Enrol with Apple and Google. Start recruiting 15–20 Android testers.
2. **Foundation:** pin Flutter 3.44.9, upgrade the packages in §4.6, take Supabase out, fix signing and IDs, set up drift schema snapshots.
3. **CI:** Linux analyse, test and APK build on every PR; unsigned iOS build on `macos-26`; tag-triggered TestFlight and Play upload. **Prove a trivial build on a real iPhone before building features.**
4. **Data safety:** export/import and backup rules ship before the first outside tester enters real scores.
5. **Beta:** Play closed test and TestFlight together, then submit.
6. **After v1:** Flutter 3.50 and `material_ui`, photo-and-tap, then sync if §3.3's triggers are met.

## 7. Not established
- What Texas SB 2420 or similar laws require from an app with no accounts or purchases.
- Whether Vbull Club was withdrawn, and why.
- Whether the current Supabase project is live or paused. It was not contacted.
- Real CI build times. The macOS cost estimates depend on them.
- Play review experience for this category beyond the live precedents.
- Whether a plugin already merges `INTERNET` into the Android release manifest.
