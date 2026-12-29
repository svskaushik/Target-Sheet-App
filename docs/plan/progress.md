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
| M0-1 | F1 | see pull request for wave/M0-1 | core analyze clean, 93 tests; app analyze clean, 1 test; debug APK builds; agent checked airplane mode on Pixel_9 |

## Open problems
- `flutter doctor` reports unaccepted Android licences (harmless unless a build fails).
- X1 (M4): core `backup/` may need `csv`/`uuid` in the core pubspec (orchestrator edit).
- F2: iOS build not tried yet; may need a higher deployment target.
- `package_info_plus` still applies the Kotlin Gradle Plugin (future Flutter will reject it).

## Next step
M0 wave 2: F2.
