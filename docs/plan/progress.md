# Build progress

Resume with `docs/plan/kickoff-prompt.md`. Workspace `C:\dev\targetsheet`.

## Environment
- Flutter: `C:\dev\flutter-3.44.9\bin\flutter` (full path; PATH Flutter untouched).
- Android builds: `JAVA_HOME="C:/Program Files/Android/Android Studio/jbr"`.
- gh: `C:\Program Files\GitHub CLI\gh.exe` (not on PATH), always with `--repo svskaushik/Target-Sheet-App`. The clone's local git credential helper uses it.

## Setup (done)
- upstream/main merged into flutter-migration; `main` fast-forwarded and pushed (2a50cbb).

## Waves
| Wave | Cards | PR | Checks |
|---|---|---|---|
| M0-1 | F1 | [#1](https://github.com/svskaushik/Target-Sheet-App/pull/1) merged | core analyze clean, 93 tests; app analyze clean, 1 test; debug APK builds; agent checked airplane mode on Pixel_9 |
| M0-2 | F2 | [#2](https://github.com/svskaushik/Target-Sheet-App/pull/2) merged | core 93 tests, app 1 test, analyze and format clean; guards shown to fail locally |
| M0-3 | F3 | wave/M0-3 | all tests, analyze, format, debug APK; release manifest has no INTERNET; opens on Pixel_9 in airplane mode |
| M1-1 | C0 | wave/M1-1 | reviewed, no defects |
| M1-2 | C1 to C4 | wave/M1-2 | each reviewed, no defects |
| M1-3 | C5 | wave/M1-3 | 35 of 35 faces match the rulebooks; 301 core tests |
| M2-1 | L1, L2, L3 | wave/M2-1 | L1 reviewed, two defects fixed; images made on Linux CI and checked |
| M2-2 | L4, L5 | wave/M2-2 | L4 reviewed, no defects; 160 app tests |
| M2-3 | L6 | wave/M2-3 | reviewed; 5 defects fixed; 305 core tests |
| M2-4 | L7, L8a, L8b | wave/M2-4 | follow-ups added: full shot table on wide layouts, extra sighter in quick table, stepper at 200% text, conversion asked before "Finish it" |
| M2-5 | L9 | wave/M2-5 | old code removed; 217 core and 314 app tests |
| M2-6 | L10 | wave/M2-6 | whole-app test 3 of 3 with a real process kill, airplane mode; two bugs it found are fixed; 318 app tests |

## Spec gaps filled
- 05 §2: minimum iOS 14.0 (`file_picker` requires it; CI iOS build failed at 13.0).
- 05 §3: named the `AppSettings` fields, types and defaults (needed by L1).
- 02 §2.1: `TargetFace` has no `discipline` field in v1.0 (05 §3 omits it).
- 05 §3: added `withCall` for the call rules in 02 §5.
- C1: the spec gives `validFrom` only for NRA UK; ICFRA and DCRA use 2024-01-01 as a placeholder. Face labels are `<body> <distance>`.
- 03 §4: restoring a deleted in-progress series while another is open makes it `finished`. **Tell the owner at the M2 stop.**
- 05 §3: added `stepByClicks` and `nudged` so widgets do no sight arithmetic.

## Open problems
- Whole-app test: `dart test_driver/m2.dart test 3` with an emulator running (needs `FLUTTER`, `JAVA_HOME`, `ANDROID_HOME`); CI does not run it.
- Small polish for after the field test: call arrows are small; shot chips run label and value together; the Fit button covers the frame's corner.
- B5/B6: the Settings gear (04 §2) is missing until there is a settings screen.
- Shoot tab: "el" on a Start-again row is the saved setting, not the elevation last fired. Check in the field test.
- Shot table does not show the plot-differs mark (the strip does).
- B3: show "Average corrected" for finished series (02 §6.1; the plot screen does not).
- X6: screen reader does not read a shot's offset ("0.25 right", 04 §13).
- Phone Graphs view puts the elevation graph below the wind graph, not level with the target (04 §5); check in the M2 field test.
- L7: read `startupProvider` from main (runs the purge); don't block launch if it fails. After restoring a series elsewhere, invalidate `seriesSessionProvider`.
- B2/B3/L7: call `closeEdit()` before deleting a series that is open, or a later edit brings it back.
- X2: reset `seriesSinceExport` on export (`finish` increments it).
- `test/data/generated/schema_v1.dart`: re-add its `ignore_for_file` after regenerating.
- For the owner (from `docs/research/05-face-audit.md`): NRAA tables give a 1200 mm target at 400 while its text says 1800; the app uses 1800 (ICFRA). NRA UK's long-range column names no distances; 800/900/1000 yd is the spec's reading.
- L5: the whole-MOA graph shift when a point would leave the view (02 §7) is the renderer's job; core does not do it.
- L6/L7: the UI hides the suggestion (quiet mode, past series, finished); `suggestedSetting` does not check.
- L1/L4: scoring assumes `Series.shots` holds only live (not deleted) shots, in `seq` order; the session sets `sightersDone`.
- X1: `Conditions.fromJson` throws `ArgumentError` on an unknown light/weather/mirage value; backup import must turn that into a typed error.
- Cards: `Distance(value, unit)` is positional; `copyWith` clears a field with `field: () => null`.
- `flutter doctor` reports unaccepted Android licences (harmless unless a build fails).
- X1 (M4): core `backup/` may need `csv`/`uuid` in the core pubspec (orchestrator edit).
- Release builds need an untracked `android/key.properties` (storeFile, storePassword, keyAlias, keyPassword); S1.
- A `--no-pub` release build right after a debug build fails on a stale plugin registrant; omit `--no-pub`.
- Builds rewrite generated linux/macos/windows plugin files (line endings); restore them, don't commit.
- `package_info_plus` still applies the Kotlin Gradle Plugin (future Flutter will reject it).

## Next step
M1 gate passed (all three items). **STOPPED: waiting for the owner's M2 field test** (roadmap M2). Then M3 wave 1: B1 to B4. Fix the plot screen first if the timing targets are missed.

## Waiting on the owner (M2 stop)
- Field test on a real phone with the APK in `C:\dev\targetsheet-handover\`.
- Confirm: restoring a deleted in-progress series while another is open makes it `finished`.

## Tablet check (2026-12-29, after the M2 stop)

The owner's friend will test on an Android tablet as well as a phone. Branch `task/tablet-keyboard`, merged by pull request.

- Upright tablets now use the phone layout with the shot table under the controls (04 §5.2 changed). The side-by-side layout left an 8-inch target about 140 dp wide.
- Fixed: graphs threw while drawing when the keyboard squeezed them on a small landscape tablet.
- Checked: 329 app tests; screen walk-through on an emulator at 600x960, 800x1280, 960x600 and 1280x800 dp (light theme).
- Not checked: a real tablet. In 8-inch landscape the target is about 290 dp, smaller than on a phone.

## M3 (from 2026-12-31)

Started after tablet feedback from the owner's friend. The M2 timing results were not reported.

- Field fixes, pull request #14: typed wind is a number plus Left or Right; no stylus handwriting on number fields; Android navigation buttons hidden.
- Wave 1: B1 to B4 merged in `wave/M3-1`. 413 app tests, format and analyze clean.
- Open: Book empty state lacks its two buttons (B6); each typed character in Conditions is one undo step; series page and Book not yet checked on a device.
- Next: B5, then B6 (include: tapping a finished shoot shows its results), then the UI/UX review and a new APK.
- Wave 2 (B5) and wave 3 (B6) done, then a UI review. 463 app tests plus the timing test pass; format and analyze clean; `m2.dart join` passed on the emulator. APK: `C:\dev\targetsheet-handover\targetsheet-m3.apk` (profile build, no database change since the M2 build).
- M3 gate: saved elevation fills in (checked on the emulator); 500 series in the Book under 500 ms (host). **Owner:** time the Book on a phone (M4 stop).
- Review fixes: shot chips separate number and score; rounded-rectangle buttons; "Choose a distance"; "Other distance"; "Add setting"; one date format; Back returns to Shoot.
- Open: on a phone the value row can scroll out of view after answering the conversion; a tablet's target shrinks behind the keyboard in landscape; Book filters take much of a small phone; each typed character in Conditions is one undo step.

**Next:** the owner and friend try the M3 APK. Then M4; at its start, list the store accounts and secrets S1 needs.
