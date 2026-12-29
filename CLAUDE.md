# TargetSheet — CLAUDE.md

Coding principles and project conventions for all agents working in this repo.

---

## Karpathy Principles (non-negotiable)

### 1. Think Before Coding
Don't assume. Don't hide confusion. Surface tradeoffs.
- State assumptions explicitly before implementing.
- If multiple interpretations exist, present them — don't pick silently.
- If a simpler approach exists, say so.
- If something is unclear, stop, name what's confusing, and ask.

### 2. Simplicity First
Minimum code that solves the problem. Nothing speculative.
- No features beyond the current phase.
- No abstractions for single-use code.
- No "flexibility" or "configurability" nobody asked for.
- No error handling for impossible states.
- If you write 200 lines and it could be 50, rewrite it.

### 3. Surgical Changes
Touch only what you must. Clean up only your own mess.
- Don't "improve" adjacent code, comments, or formatting.
- Match existing style within a file even if you'd do it differently.
- Remove only orphans YOUR change created.
- Never leave dead/commented-out code.

### 4. Goal-Driven Execution
Define success criteria. Loop until verified.
- Every increment has a verifiable check (test or observable).
- `flutter analyze` and `flutter test` must be green before moving to the next increment.
- Never declare done until the check passes.

---

## Project Conventions

### Repository layout
```
Target-Sheet-App/
├─ docs/                     # Spec, plan, research. Start at docs/README.md
├─ TargetSheet/              # Python/Tkinter source — historical reference, do not modify
├─ target_sheet_flutter/     # Flutter monorepo root
│  ├─ packages/
│  │  └─ targetsheet_core/   # Pure Dart — NO Flutter import, NO I/O
│  ├─ lib/                   # Flutter app (rendering, screens, state, data)
│  ├─ test/                  # App widget + golden tests
│  └─ pubspec.yaml
└─ CLAUDE.md                 # This file
```

### Coordinate system (invariant)
- **Model space:** real-world millimetres, origin = target centre, x = right (windage), y = UP (elevation).
- **Screen space:** painter applies `Matrix4` transform that flips y and applies scale + pan. y is never
  stored flipped — only flipped at paint time.
- Units (yd/m, inch, MOA) are display-only converters. Never store converted values.

### Core vs app boundary (invariant)
Everything that is pure logic — geometry, scoring, sighter/conversion, dial-to, graph series, models — lives
in `packages/targetsheet_core/` with no Flutter or I/O imports.
The app package (`lib/`) owns rendering, interaction, state (Riverpod), screens, and data (drift).

### Persistence (invariant)
Every persisted entity carries `id` (UUID v4), `createdAt`, `updatedAt` and `deletedAt`, in UTC. One row per shot.
Local store is drift/SQLite in a new file; never open the old `targetsheet.db`. See `docs/spec/03-data-model.md`.

### TargetFace is data, not code (invariant)
Ring geometry is a `TargetFace` value object with a dated edition, seeded from the tables in
`docs/spec/02-domain-rules.md`. Published editions are never edited; saved scores are never silently recomputed.
No hard-coded ring values in painters or scoring logic.

### Scope guard
Build only what `docs/plan/build-plan.md` lists for the current milestone. v1.0 has no backend, accounts, sync,
network code, air rifle, tournaments, squadding or register-keeping. If a task seems to need one, stop and flag it.

### Toolchain
Pinned versions are in `docs/spec/05-architecture.md` §2. Do not change versions or add packages outside a task that says so.
Get dependencies in `packages/targetsheet_core` before analysing the app.

### Source of truth for behaviour
Order: the governing body's current rulebook, `docs/spec/02-domain-rules.md`, the rest of `docs/spec/`, `docs/plan/`.
The Python app is **not** an authority: its NRA ring sizes and its dial-to formula are wrong.
If the documents conflict, stop and report it.

### Git
Push only to `svskaushik/Target-Sheet-App` (`origin`). `424junheelee/Target-Sheet-App` is `upstream`: read only, never push or open pull requests there.
Never commit `current-app/` or `current-app.zip`. Do not use `git add -A`.
