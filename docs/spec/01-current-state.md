# 01: Current state

Evidence tags: **Ran** = observed by running it on 2026-12-29. **Read** = seen in source or in the compiled strings. **Inferred** = reasoned.

## 1. Three versions exist

| | Python app | Repo (`flutter-migration`) | Recovered build (`current-app/`) |
|---|---|---|---|
| What it is | Original prototype | Flutter port, June 2026 | Compiled Android app; source lost |
| Source | Yes | Yes | **No.** File names, symbols and text survive in the binary |
| Standards | NRA, DCRA | NRA, "DCRA", ISSF | NRA UK, ICFRA, DCRA, ISSF id |
| Accounts | None | Supabase sign-in | **None** (no Supabase in the binary) |
| Layout | Desktop | Phone and wide | Landscape only, tablet-shaped |

`current-app.zip` is the original signed APK, renamed. It installs and runs. **It is the only copy: back it up outside this
folder, and do not commit it** (57 MB, public repo).

It is signed with an Android *debug* key from another computer. See
[decisions.md](../plan/decisions.md) O3 for how that computer might still yield the source.

**A fourth version turned up on 2026-12-29.** The friend's repository has a September 2026 update of the Python app (`upstream/main`, commits `b450b95` and `bb122cc`).
Its targets were redone from the rulebooks. All 31 of its faces match our tables exactly; we add four 400 yd/m faces. It is a useful cross-check, especially `tests/test_target_specs.py`, but it ignores bullet width.
Everything below about the Python app's wrong rings refers to the June version. The source of the recovered *Android* app is still missing.

## 2. What your friend's version added

All **Ran** unless marked.

| Feature | Verdict | Where it goes |
|---|---|---|
| Correct NRA UK (2025), ICFRA and DCRA faces | **Adopt the correction.** All 93 visible dimensions match the rulebooks. Seed from the rulebooks | M1 |
| Several rifles, each with click value, sight settings per distance and fit measurements | **Adopt**, keyed by rifle, distance and ammunition. Fit becomes free notes | M3 |
| Series picker showing last score and saved sight per distance | **Adopt** the idea; rebuild for phones | M2, M3 |
| Conditions: wind clock, flag strength, weather, light, mirage, temperature, "same as last" | **Adopt**, trimmed | M3 |
| Average line on both graphs; auto-centre | **Adopt** | M2 |
| Graphs with elevation inverted and right wind on the left | **Keep.** It matches coaching material | M1, M2 |
| Resume after a force-quit | **Keep.** It worked | M2 |
| Book grouped by day, with daily aggregate | **Adopt** | M3 |
| Folders with a plan of targets, progress and aggregate | **Adopt** as Events | v1.1 |
| Six colour schemes named by light | **Simplify to three**: light, sunlight, dark | M2 |
| Left-handed layout | **Adopt** on tablet and landscape | M2 |
| Full graphing view: pencil, eraser, hand plotting, compare with the app | **Defer.** Distinctive for teaching, but tablet-only | Later |
| Per-shot scorebook columns under the graph | **Adopt** in the tablet layout | M2 |

What it lacked:

- **Ran:** a usable phone layout. The target is tiny and the shot table falls off screen ([screenshot](../reference/recovered-build/11-phone-plot.png)).
- **Read:** any app text for export, import or backup. None was found.
- **Ran:** a warning when saving an unfinished series. 4 of 10 shots saved without comment.
- **Ran:** a fresh start on wind. A new series opened with the last one's wind still dialled.

## 3. Defects to fix

### 3.1 Wrong results

| # | Defect | Where | Evidence |
|---|---|---|---|
| D1 | **Every NRA UK ring is the wrong size.** At 1000 yd the bull is 381 mm; the rulebook says 585 mm | `target_faces.dart` | Read; [research 02 §2](../research/02-geometry-and-rules.md) |
| D2 | "DCRA" faces are really ICFRA faces, several at the wrong distance | same | Read |
| D3 | **The suggested setting runs away.** With no new shot fired, tapping Apply moved wind 0.75L, 1.5L, 2.25L. The formula ignores what each shot was fired with | `dialToRecommendation` | Ran in the recovered build; the repo has the same formula (Read) |
| D4 | Bullet width is ignored, so line-touching shots score low | `scoreShot` | Read |
| D5 | A hit outside the 2 ring scores 0; the rules give 1 | `scoreShot` | Read |
| D6 | ISSF rings are shifted by one and one ring is missing | `target_faces.dart` | Read |
| D7 | Group size mixes shots fired on different settings, so a sight change looks like a bad group | `computeGroupStats` | Read |
| D8 | The tests assert the wrong NRA and ISSF numbers, so passing tests prove nothing here | `target_faces_test.dart` | Read |

D1 to D3 come from the rule "Python source wins". That rule is withdrawn.

### 3.2 Data safety

| # | Defect | Where |
|---|---|---|
| D9 | Undo, calls, sight changes and conversion do not save the draft; only adding a shot does | `session_provider.dart` |
| D10 | Loading a card re-scores it from today's ring table, so correcting a face would silently change old scores | `scorecard_repository.dart` |
| D11 | An unknown face id crashes the load (`kTargetFaces[row.faceId]!`) | same |
| D12 | Changing distance keeps the shots but not their scores | `setFace` |
| D13 | Options live only in memory and reset on restart | `options_provider.dart` |
| D14 | Shots are one JSON blob per card, unsafe for any later sync | `database.dart` |
| D15 | Hand-written migrations, no migration tests, no export | `database.dart` |

### 3.3 Usability

- D16: The live target cannot zoom or pan. The code exists but only the analysis screen calls it. The README says otherwise.
- D17: Only the last shot can be corrected, by undo. No move, edit or delete.
- D18: Always exactly two sighters, and only 10 or 15 shots. Graphs are sized for 12 shots even in a 15-shot match.
- D19: The app waits for Supabase to initialise before it draws anything.

### 3.4 Build and release

- D20: **CI analyses the app before installing the core package's dependencies.** In a clean copy that order gave 322 errors. With the dependencies installed there were none.
- D21: Flutter is unpinned in CI, and CI never builds an app.
- D22: App ids are `com.example.*`, and release builds use the debug key.
- D23: Inside OneDrive, `flutter pub get` failed on a locked folder. Outside it, the same project worked.
- D24: Accounts can be created but not deleted, which both stores reject.

Health on 2026-12-29, clean copy outside OneDrive: analysis clean, 109 core tests pass, and the app's single test passes. No Android or iOS build of the repo was attempted.

## 4. Approach

| Option | For | Against |
|---|---|---|
| A. Recreate the recovered build | Familiar target | Rebuilds a tablet-only design, the runaway suggestion and no backup |
| B. Start again | Clean | Throws away good geometry, painting and test structure |
| **C. Evolve the repo and take the best ideas from the recovered build** | Keeps working code, fixes the base first | Screens need rework |

**Chosen: C.** Decompiling was rejected. The binary gives names and constants, not maintainable source, and the rulebooks are a better authority.

## 5. What happens to today's code

| Code | Action |
|---|---|
| `geometry/`, `view_transform.dart`, `view_controller.dart` | Keep, extend |
| `disciplines/`, `scoring/`, `analysis/` | Rewrite against [02-domain-rules.md](02-domain-rules.md) |
| Painters | Keep the approach, adapt to the new face model |
| `data/` | Replace with the new schema |
| `auth/`, `screens/auth/`, Supabase, `shared_preferences` | Delete |
| Shoot, select, list and options screens | Replace |
| `TargetSheet/` (Python) | Leave untouched, reference only |
