# TargetSheet

**A fullbore target-rifle scoring and analysis app for DCRA / NRA shooters.**

---

## Status

**A new product spec and build plan are in [docs/](docs/README.md). Read that first.** The code has not been changed to match it yet.

The Flutter port described below runs, but has known faults, including **wrong ring sizes on every NRA face**.
See [docs/spec/01-current-state.md](docs/spec/01-current-state.md) before relying on any score.

---

## Flutter app (`target_sheet_flutter/`)

The primary app. Cross-platform (Windows, macOS, Linux, iOS, Android, web).

### What's built

- **Live target canvas** — plot shots on any regulation face; zoom and pan with pinch/scroll; drag-to-place with real-time scoring
- **22 target faces** — NRA (UK Bisley) Fig 11/12, ICFRA TR (DCRA) in yards and metres at 300–1000, plus ISSF 10 m air rifle
- **Decimal scoring** — ISSF inner-10 mode (10.9 at centre, −0.1 per 0.25 mm out) for the air rifle face
- **Sighters with conversion** — A/B sighters; convert none/B/A+B into scored count; labels and totals update automatically
- **Dial-to recommendation** — computes the wind/elevation that would centre your group; one-tap apply
- **Wind & elevation graphs** — per-shot suggested-correction graphs, live during shooting and in the analysis view
- **Shot calls** — annotate each shot (↑↓←→ ✓✕)
- **Draft auto-save** — in-progress string survives an app restart
- **Scorecard list** — saved strings with score totals and V-bull counts; tap to open analysis
- **Analysis view** — interactive zoom/pan target canvas, extreme spread, mean radius (both in MOA), call breakdown, shot table, and ballistic graphs per saved string
- **Sight presets** — save wind/elevation/aperture per target face; one-tap apply
- **Options** — default match length (10/15), show/hide dial-to and graphs toggles
- **Auth / sync** — Supabase Auth integration; sign up, sign in, offline mode; "Sign in later" from Options; `owner_id` on all rows for future PowerSync sync

### Stack

| Layer | Choice |
|---|---|
| UI | Flutter 3.44.3 / Dart 3.12.2 |
| State | Riverpod 2 (`AsyncNotifier` / `ConsumerWidget`) |
| Routing | go_router |
| Local DB | drift + SQLite (`targetsheet.db`) |
| Auth | supabase_flutter 2.15 |
| Offline flag | shared_preferences |
| Core logic | `packages/targetsheet_core/` (pure Dart, no Flutter) |

### Repository layout

```
target_sheet_flutter/
├── lib/
│   ├── auth/              auth provider + prefs helpers
│   ├── data/              drift database, scorecard & preset repositories
│   ├── providers/         session state, options state
│   ├── rendering/         target painter, shot painter, graph painter, view controller
│   ├── screens/
│   │   ├── auth/          first-run, sign-in, sign-up screens
│   │   ├── menu/          main menu
│   │   ├── options/       options + sight presets
│   │   ├── scorecard_list/ list + analysis view
│   │   ├── select/        distance / standard picker
│   │   └── shoot/         live shoot screen + target canvas
│   ├── router.dart        go_router config with auth redirect
│   └── main.dart          Supabase.initialize + ProviderScope
└── packages/
    └── targetsheet_core/  pure Dart — scoring, geometry, analysis, disciplines
        ├── geometry/       MOA math, model ↔ screen transforms
        ├── disciplines/    TargetFace models + all 22 face definitions
        ├── scoring/        ring scoring, sighter conversion, dial-to
        └── analysis/       group stats, graph series, windLabel/elevLabel
```

### Running locally

```bash
cd target_sheet_flutter
flutter pub get
flutter run -d windows   # or macos / linux / chrome
```

Supabase credentials are in `lib/main.dart`. The app works fully offline — first-run offers "Use offline" which skips auth entirely. Supabase is only required for cross-device sync.

### Tests

```bash
cd target_sheet_flutter
flutter test                               # widget tests
cd packages/targetsheet_core
dart test                                  # 109 unit tests
```

### Coordinate system (invariant)

- **Model space:** real-world millimetres, origin = target centre, x = right (windage), y = UP (elevation).
- **Screen space:** `Matrix4` transform applied at paint time flips y and applies scale + pan.
- Units (yd/m, inch, MOA) are display-only converters. Stored values are always mm.

---

## Python reference app (`TargetSheet/`)

The original Tkinter proof-of-concept. **Do not modify.** Kept for history. It is not an authority for ring sizes or formulas.

### Running

```bash
python TargetSheet/target_sheet.py
```

Requires Python 3.8+ with Tkinter (included in the standard library on Windows and macOS).

---

## Key documents

| File | Purpose |
|---|---|
| `CLAUDE.md` | Coding principles and conventions for all agents and contributors |
| `docs/README.md` | Index to the spec, build plan, decisions and research |

---

## License

No license has been specified for this project.
