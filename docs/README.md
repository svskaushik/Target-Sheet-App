# TargetSheet documentation

Start here. This folder defines what TargetSheet is, how it must behave, and the order it gets built in.

| Read | File | What it settles |
|---|---|---|
| 1 | [spec/00-product.md](spec/00-product.md) | Who it is for, what it must do, what it must not do |
| 2 | [spec/01-current-state.md](spec/01-current-state.md) | The repo against the recovered build: what to keep, fix and drop |
| 3 | [spec/02-domain-rules.md](spec/02-domain-rules.md) | Scoring, sighters, sight maths, graphs. **Normative, with test fixtures** |
| 4 | [spec/03-data-model.md](spec/03-data-model.md) | Tables, saving, backup file format |
| 5 | [spec/04-ux.md](spec/04-ux.md) | Every screen and interaction |
| 6 | [spec/05-architecture.md](spec/05-architecture.md) | Packages, versions, layers, shared Dart interfaces, testing |
| 7 | [plan/roadmap.md](plan/roadmap.md) | Milestones and the gate at the end of each |
| 8 | [plan/build-plan.md](plan/build-plan.md) | Task cards for Sonnet subagents, and how to run them |
| 9 | [plan/decisions.md](plan/decisions.md) | Decisions made, and the ones waiting for the owner |
| 10 | [plan/kickoff-prompt.md](plan/kickoff-prompt.md) | The prompt that starts or resumes the build in a new chat |

Supporting material:

- [research/](research/): four cited reports (competitors, geometry and rules, users, platform).
- [reference/recovered-build/](reference/recovered-build/): screenshots of the recovered app. They show ideas, not layouts to copy.
- [archive/](archive/): the June 2026 roadmap and Phase 1 plan. History only.

## When two sources disagree

1. The governing body's current rulebook
2. `spec/02-domain-rules.md`
3. The other `spec/` files
4. `plan/`
5. `research/`
6. Existing Flutter code
7. The recovered build
8. The Python app in `TargetSheet/`

If you find a conflict between levels 1 to 4, stop and report it. Do not pick a side silently.

## Status

Spec written and approved 2026-12-29. Build progress is in `plan/progress.md`, created when building starts.
Questions still open for the owner are in [plan/decisions.md](plan/decisions.md).
