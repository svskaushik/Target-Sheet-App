# Build plan for Sonnet subagents

**Approved by the owner on 2026-12-29**, including pushing, opening and merging pull requests in `svskaushik/Target-Sheet-App`. This file is written for one orchestrator and several Sonnet subagents.

## 1. How to run it

1. **Work outside OneDrive**, in `C:\dev\targetsheet`. OneDrive locks broke `flutter pub get` in the old folder. Keep the path short: Android builds hit Windows' path limit.
2. The orchestrator dispatches one **wave** at a time, at most 4 agents, each in its own git worktree, `.worktrees/<id>` on branch `task/<id>`, cut from the current wave branch.
3. An agent edits only the files its card **owns**. If it needs another file, it stops and reports.
4. Each card goes: failing tests, then code, then checks, then a report. The orchestrator reads the diff and reruns the checks itself before merging.
5. A **different** agent reviews every C, L1, L4, L6 and X1 card. The reviewer gets the spec section and the diff, not the builder's explanation.
6. Each wave has a branch `wave/<milestone>-<n>`. Merge its task branches there, run all checks, then open **one** pull request to `main` in `svskaushik/Target-Sheet-App`. Merge it when CI passes. Never push to `upstream`.
7. Gates: check M0, M1 and M3 yourself and continue. **Stop for the owner at M2** (field test), **M4** (real devices, including M3's phone timing) **and M5**.
8. If a repository method is missing from 05 §3, the agent stops and asks. The orchestrator adds it to the spec, `lib/data/` and the fake.
9. A feature card may add its own providers in `lib/state/<feature>_providers.dart`, but never edits the session.
10. Keep `docs/plan/progress.md` up to date after every wave: cards done, pull request, open problems, next step. A new chat resumes from it.

**Only the orchestrator edits:** `docs/spec/`, `pubspec.yaml`, lockfiles, `lib/router.dart` after L7, `docs/plan/progress.md` and `CLAUDE.md`.

### Checks

Install dependencies for **both** packages first, or analysis reports hundreds of false errors.

```bash
cd target_sheet_flutter
(cd packages/targetsheet_core && dart pub get --enforce-lockfile) && flutter pub get --enforce-lockfile
# then at the same time:
(cd packages/targetsheet_core && dart analyze --fatal-infos && dart test)
flutter analyze --no-pub --fatal-infos lib test
flutter test --no-pub --exclude-tags timing
flutter test --no-pub --tags timing   # alone: it reads the clock
```

### Prompt for each agent

```
You are building task <ID> of TargetSheet in worktree <path>.
Read first: CLAUDE.md, docs/plan/build-plan.md sections 1 and 2, your card, and the spec sections it lists.
Edit only the files your card owns. Write the failing tests first.
Expected scoring values come from the spec, never from running the code.
Use the exact names in docs/spec/05-architecture.md section 3.
If the spec is unclear, contradicts itself, or seems wrong: stop and report. Do not guess.
Finish with: files changed, test output, anything unfinished, any doubts.
```

## 2. Rules that catch agents out

1. Elevation graphs run upside down and the wind graph has R on the left. **This is correct.**
2. The suggested setting must not depend on the sight's current setting.
3. Awarded zone = signalled, otherwise computed. Never total computed zones directly.
4. Ring numbers are **diameters**.
5. A null sight setting is not zero.
6. Never re-score a stored shot unless the user moves it or changes the target.
7. Never open the old `targetsheet.db`.
8. Do not copy the recovered build's layout. It fails on phones.
9. Do not change versions, add packages, or update test images to get a pass.
10. Never use `git add -A`: `current-app/` and `current-app.zip` must not be committed.
11. Do not weaken or delete a failing test. Report it.

## 3. M0 Foundations

**Wave 1: F1.** **Wave 2: F2.** **Wave 3: F3.**

### F1. Clean base
- **Read:** 05 §2, 01 §5
- **Owns:** both `pubspec.yaml` and lockfiles, `lib/main.dart`, `lib/router.dart`, `lib/auth/`, `lib/screens/auth/`, `lib/screens/options/`, `lib/screens/menu/`, core `lib/disciplines/` and `test/disciplines/` (ISSF removal only), existing files that fail to compile after the upgrade, `.gitignore`
- **Do:** set the versions in 05 §2 and add the SDK's `integration_test` as a dev dependency. Delete sign-in, Supabase and `shared_preferences`. Remove the ISSF face and its tests. Move to Riverpod 3 and go_router 17 without changing behaviour. Ignore `current-app/` and `current-app.zip`.
- **Done when:** checks pass; debug APK builds; the app opens in airplane mode; searching `lib` for `supabase` finds nothing.

### F2. CI
- **Read:** 05 §7 · **Depends:** F1
- **Owns:** `.github/workflows/`, `tool/ci/`
- **Do:** the five parallel jobs, the guard scripts and the manual `update-goldens` workflow. Install core dependencies **before** analysing the app.
- **Done when:** all jobs pass on a pull request opened by the orchestrator; each guard is shown to fail on a deliberate break, then restored.

### F3. App identity
- **Read:** 05 §8 · **Depends:** F2. Use the ids in decision D-15
- **Owns:** `android/`, `ios/`
- **Do:** app id and display name; release signing read from an untracked properties file, failing clearly when absent; no `INTERNET` permission in release; `PrivacyInfo.xcprivacy`; Android backup rules that exclude only `snapshots/` (03 §5); allow all orientations.
- **Done when:** the merged release manifest is checked and quoted in the report; the unsigned iOS CI job passes.

## 4. M1 Correct rules

New code goes in new folders and is exported from a **new file, `lib/core.dart`**. The old `targetsheet_core.dart` stays until L9, so the app keeps compiling.
`scoring/scoring.dart`, `analysis/analysis.dart`, `geometry/coordinate_system.dart`, `geometry/moa_calculator.dart` and their tests are **old files in shared folders**: M1 cards leave them alone and add new files beside them. Keep `ModelPoint` by exporting it from where it is.

**Wave 1: C0.** **Wave 2: C1, C2, C3, C4.** **Wave 3: C5.**

### C0. Shared types
- **Read:** 05 §3, 03 §2 and §3
- **Owns:** `packages/targetsheet_core/lib/core.dart`, `lib/model/`, `lib/geometry/distance.dart`, and signature stubs in `faces/`, `scoring/`, `sights/`, `analysis/`
- **Do:** every type and signature in 05 §3. Functions throw `UnimplementedError`. Model classes are complete, with equality and `copyWith` that can clear nullable fields.
- **Done when:** analysis is clean; model tests pass; `mmPerMoa` matches 02 §1.

### C1. Target faces
- **Read:** 02 §2, research 02 §6 · **Depends:** C0 · **Owns:** `faces/`, `test/faces/`
- **Do:** the 35 faces with editions; DCRA seeded from inches. **Open the NRA UK Handbook and check the frame table's distance grouping**; report the page. Add the test that compares the registry to the tables in the spec file.
- **Done when:** 35 faces; diameters increase outward; unknown id returns null.

### C2. Scoring and series
- **Read:** 02 §3 to §5 · **Depends:** C0 · **Owns:** `scoring/`, `test/scoring/`
- **Do:** gauge, zones, totals, conversion, next shot, labels, call rules. Use hand-built faces in tests; do not wait for C1.
- **Done when:** both fixture tables pass; limits tested at the exact value and +0.01; covers 0, 1 and 2 sighters, skipped and extra sighters, and too many shots after converting.

### C3. Sight maths and graphs
- **Read:** 02 §6, §7 · **Depends:** C0 · **Owns:** `sights/`, `test/sights/`
- **Do:** clicks, corrected values, suggestion, and graph data (points, range, mean, orientation) in MOA.
- **Done when:** both manual examples and the worked series pass; tests show the suggestion ignores the current sight, needs two shots, and skips excluded and null-setting shots; orientation tests pass.

### C4. Group size
- **Read:** 02 §8 · **Depends:** C0 · **Owns:** `analysis/group_stats.dart`, `test/analysis/`
- **Done when:** the fixture passes in both views to 4 places; the second view's spread does not depend on the chosen reference.

### C5. Independent check
- **Read:** the rulebook PDFs linked in research 02 §1, then 02 · **Depends:** C1 to C4 · **Owns:** `test/audit/`, `docs/research/05-face-audit.md`
- **Do:** copy the face tables from the PDFs and commit them **before** opening `faces/`, so git history shows the order. Then compare to the registry. Write tests linking the parts: point, zone, total, corrected value.
- **Done when:** every face is listed as match or mismatch with its page. Any mismatch stops the milestone.

## 5. M2 Log a shoot

**Wave 1: L1, L2, L3.** **Wave 2: L4, L5.** **Wave 3: L6.** **Wave 4: L7, L8a, L8b.** **Wave 5: L9.** **Wave 6: L10.**

### L1. Database
- **Read:** 03, 05 §3 · **Depends:** M1 · **Owns:** `lib/data/db/`, `lib/data/repositories/`, `drift_schemas/`, `test/data/`
- **Do:** all tables; repositories for series, rifles, ammunition, sight records and settings; snapshots and purge; migration test setup. Implement the interfaces in 05 §3 and supply in-memory fakes in `test/data/fakes/`.
- **Done when:** every test in 03 §7 except backup and the banner passes; the file is at the path in 03 §1; a real-file test closes without cleanup between two shots and keeps the first.

### L2. Theme and shared widgets
- **Read:** 04 §1, §11, §12 · **Depends:** M1 · **Owns:** `lib/ui/`, `test/ui/`
- **Do:** three themes; stepper with press-and-hold and direct typing; choice row; status banner; empty state; score text.
- **Done when:** contrast tests pass in all themes; controls work at 200% text.

### L3. Target drawing
- **Read:** 04 §11, 05 §5 · **Depends:** M1 · **Owns:** `lib/rendering/target/`, matching tests
- **Do:** target and frame, 1 MOA grid, shots, small thumbnail, magnifier contents, zoom limits, and a new `ViewTransform` and controller, all in `rendering/target/`. Do not touch the old files in `lib/rendering/`; the old screens use them until L9.
- **Done when:** round trip from mm to pixels and back is exact to 0.001 mm at every zoom; image tests cover each body, long range, and a crowded group. Images come from the `update-goldens` workflow, not from the agent's machine.

### L4. Session state
- **Read:** 05 §4, 03 §4, 02 §4 · **Depends:** L1 · **Owns:** `lib/state/`, `test/state/`
- **Do:** all session methods, undo and redo, ordered saves, failed-save state, resume.
- **Done when:** a test calls **every** method and shows it saved; a failing repository shows `failed`, then recovers with nothing lost; a live series starts at the saved elevation and `windZeroMoa`; a past one starts not set; deleting a sighter follows 02 §4; undo cannot un-finish a series; opening a finished series leaves the one in progress untouched.

### L5. Graph drawing
- **Read:** 02 §7, 04 §5.2 · **Depends:** L3 · **Owns:** `lib/rendering/graphs/`, tests
- **Done when:** gridlines line up with the target within 1 px in the fit view; 22 shots fit; labels never overlap at 320 px wide.

### L6. Plot screen, phone
- **Read:** 04 §5 · **Depends:** L2 to L5 · **Owns:** `lib/features/plot/` except `wide/` and `quick_table/`, tests
- **Do:** everything in 04 §5.1 and §5.3 to §5.6, except saving the elevation (B5) and conditions (B4). Put the finish sheet in `finish/`. Create three placeholder widgets and mount them: `wide/wide_layout.dart`, `quick_table/quick_table.dart` and `conditions/conditions_entry.dart`. L8 and B4 replace their contents, so they never edit the plot screen.
- **Done when:** gesture tests cover lift, tap, second finger cancelling, zoom, stylus rejection and edit-drag; a full 2+10 can be logged with no dragging; five shots tapped on the same spot give five shots and move none; every item in More, Series details and the shot menu works; portrait phone sizes pass at both text scales.

### L7. Shoot tab, new series, first run
- **Read:** 04 §2 to §4 · **Depends:** L6 · **Owns:** `lib/features/shoot/`, `lib/features/onboarding/`, `lib/router.dart`, `lib/main.dart`, tests
- **Do:** everything in 04 §2 to §4, except the Book and Rifles tabs, which B6 adds.
- **Done when:** a repeat shoot starts in two taps; the rules notice shows once; starting a series while one is open asks first.

### L8. Wide layout and quick table
- Two agents. **Depends:** L6
- **L8a** owns `lib/features/plot/wide/` (04 §5.2). Done when rotating mid-placement loses nothing and left-handed swaps the sides, and all five sizes pass at both text scales.
- **L8b** owns `lib/features/plot/quick_table/` (04 §6). Done when a 2+10 can be entered with 12 value taps plus sight changes, and Finish then asks about conversion.

### L9. Remove the old code
- **Depends:** L8 · **Owns:** `lib/screens/`, `lib/providers/`, the old files directly in `lib/data/` and `lib/rendering/`, core `disciplines/`, the old core files named in section 4 with their tests, `targetsheet_core.dart`, `target_sheet_flutter/README.md`
- **Do:** move `ModelPoint` into a new geometry file before deleting the old one.
- **Done when:** only `core.dart` is exported, nothing refers to the old API, and checks pass.

### L10. Whole-app test
- **Depends:** L9 · **Owns:** `integration_test/`
- **Do:** start, log, kill, resume, convert, finish, on an Android emulator in airplane mode. Screenshots of every screen in each theme.
- **Done when:** it passes three times in a row, and the screenshots are handed to the owner for the field test.

## 6. M3 Remember

**Wave 1: B1, B2, B3, B4.** **Wave 2: B5.** **Wave 3: B6.**

| Card | Owns | Build | Done when |
|---|---|---|---|
| **B1. Rifles** | `features/rifles/` | 04 §8: rifles, ammunition, sight table, history | Lookup order in 02 §9 is tested; deleting a used rifle keeps its series readable |
| **B2. Book** | `features/book/list/` | 04 §7 list, filters, search, swipe delete, recently deleted | A host test loads, filters and builds the list from 500 series and 6,000 shots in under 500 ms; undo restores the shots. The owner times it on a phone at the gate |
| **B3. Series page** | `features/book/detail/` | 04 §7 page, both group views, edit entry | Editing a finished series keeps it finished; unknown target opens read-only |
| **B4. Conditions** | `features/plot/conditions/` | 04 §9 | Unknown JSON fields survive a save; "same as last" works across an app restart |
| **B5. Settings, finish sheet** | `features/settings/`, `features/plot/finish/` | 04 §10, §5.5 | Quiet mode hides every suggestion on every screen; wind zero is never offered |
| **B6. Join up** | `integration_test/`, router via orchestrator | Tabs, side rail, links between screens | One integration test: shoot, save elevation, new series fills it in, reopen and correct the first series |

All depend on M2. B5 also depends on B1.

## 7. M4 Own your data

**Wave 1: X1, X3, X4.** **Wave 2: X2, X5.** **Wave 3: X6.**

| Card | Owns | Build | Done when |
|---|---|---|---|
| **X1. Backup format** | core `backup/` | 03 §5 mapping and checks, 03 §6 CSV text | Round trip equal for random series; bad input always gives a typed error, never a crash |
| **X2. Back up and restore** | `data/backup/`, `features/export/backup/` | ZIP, share, file picker, preview, snapshot, merge | All backup tests in 03 §7; a failure halfway leaves the database byte-equal in content |
| **X3. PDF card and image** | `features/export/card/` | 03 §6 card | 22 shots fit one page and 50 continue onto a second; graphs match the screen's orientation |
| **X4. Blank sheets** | `features/export/blank/` | All 35 faces, A4 | Each prints on one page with face edition and app name |
| **X5. Reminders and links** | `features/book/`, `features/settings/` | Backup card; entries in Book and Settings; Share actions on the Series page | Appears after 10, never as a pop-up; iPad share works |
| **X6. Final sweep** | `integration_test/`, fixes by the owning card | 04 §13 checks, wipe and restore test, slow-phone check | Everything passes on emulator; list of known issues written |

X2 depends on X1; X5 depends on X2 to X4. **S1 (section 8) runs beside wave 3**, because the M4 gate needs a signed build on the owner's iPhone.

## 8. M5 Beta and launch

S1 is built during M4.

| Card | Build | Done when |
|---|---|---|
| **S1. Release workflows** | Tag-triggered signed builds to Play internal testing and TestFlight, using repository secrets | Both arrive on real devices |
| **S2. Store material** | Icon, screenshots, description, privacy page, age answers. Targets and plots only; include the rules notice | Owner approves |
| **S3. Beta fixes** | Triage tester reports into cards like these | M5 gate |

Only the owner can create store accounts, keys, secrets and listings, or press publish.

## 9. v1.1 outline

Not ready to build. Write cards after the beta, using what testers say.

- **ShotMarker CSV:** read columns by header name; choose from many strings; keep the reported score as `signalledZone`; then a quick pass to add sights and calls. Get real files first. Format notes in research 03 §4.2.
- **F-Class:** add tally `x` and 6-point zones. The same hit is 5.1 (ICFRA), 6.1 (NRAA) or 10-X (US), so the ladder belongs to the face.
- **Events:** `events` and `event_stages` tables; plan distances in order; progress and aggregate.
- **Trends:** group size, corrected elevation, and calls against results, by rifle and distance.
