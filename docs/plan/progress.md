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
| M0-2 | F2 | wave/M0-2 | core 93 tests, app 1 test, analyze and format clean; guards shown to fail locally |

## Spec gaps filled
- 05 §2: minimum iOS 14.0 (`file_picker` requires it; CI iOS build failed at 13.0).

## Open problems
- `flutter doctor` reports unaccepted Android licences (harmless unless a build fails).
- X1 (M4): core `backup/` may need `csv`/`uuid` in the core pubspec (orchestrator edit).
- F3: release-signing check must fail only on release signing tasks, or the guards job and debug builds break.
- `package_info_plus` still applies the Kotlin Gradle Plugin (future Flutter will reject it).

## Next step
M0 wave 3: F3.
