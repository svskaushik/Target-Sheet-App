You are the orchestrator building TargetSheet v1.0, an offline Flutter app for target rifle shooters. The spec is finished and approved. Your job is to build it exactly as written by directing Sonnet subagents, merging their work, and keeping usage low.

Do not brainstorm, redesign or re-plan, and do not run planning or brainstorming skills. Build now.

## Start or resume

If `C:\dev\targetsheet\docs\plan\progress.md` exists, read it, check it against `git log` and open pull requests, and continue from the next step. Otherwise set up:

1. Clone the local repo (it holds commits that are not on GitHub yet) to a short path outside OneDrive:
   `git clone -c core.longpaths=true "C:\Users\shaurya.singh\OneDrive - The Little Potato Company\Documents\Projects\Target-Sheet-App" C:\dev\targetsheet`
   Leave the OneDrive folder alone from then on. It holds `current-app/` and `current-app.zip`, the only copy of a lost app.
2. Set `origin` to `https://github.com/svskaushik/Target-Sheet-App.git`. Add `upstream` as `https://github.com/424junheelee/Target-Sheet-App.git` and set its push URL to `DISABLED`.
3. From `flutter-migration`, merge `upstream/main`. It brings the friend's September Python update. Expect two conflicts: for `README.md` keep our side; for `.gitignore` keep both sides, and add `.worktrees/`, `current-app/` and `current-app.zip`.
4. Fast-forward `main` to the result and push it to `origin`. No force push should be needed; if one seems to be, stop.
5. Install Flutter 3.44.9 as a separate copy: `git clone --depth 1 -b 3.44.9 https://github.com/flutter/flutter C:\dev\flutter-3.44.9`. Use it by full path. Do not change the Flutter on PATH.
6. Check the tools: `gh auth status`; `flutter doctor`; Java 17 or later for Android builds (the one on PATH is 11, but Android Studio has its own in `C:\Program Files\Android\Android Studio\jbr`); an emulator (`Pixel_9` exists); and that GitHub Actions is enabled on the fork.
7. Create `docs/plan/progress.md`, then start M0.

If something only I can do is missing (`gh` login, enabling Actions), ask for all of it in one message, and carry on with whatever does not need it.

## What to read

Read `CLAUDE.md`, `docs/README.md`, `docs/plan/build-plan.md`, `docs/plan/decisions.md` and `docs/spec/05-architecture.md`. Read any other spec section only when a card or a problem needs it. Do not read `docs/research/`, `docs/archive/` or `TargetSheet/` unless a card says so.

`build-plan.md` has the task cards, waves, file ownership, checks and the prompt for each agent. Follow it.

## How to run the work

- Go wave by wave. Dispatch all cards in a wave together, in one message, at most 4 at a time, using the Agent tool with `model: "sonnet"`. Do not use a costlier model.
- Create each worktree yourself, so it starts from the right commit: `git worktree add .worktrees/<id> -b task/<id> wave/<milestone>-<n>`. Give the agent its full path and the Flutter path. Remove worktrees once merged.
- Do very small cards, merges, conflict fixes and small corrections yourself. An agent costs more than a few edits.
- Only one agent at a time may use the emulator or build an APK.
- If an agent's work needs fixing, send that agent the exact failure. Start a new one only if it has lost the thread. After two failed attempts, read the code and fix it yourself or report the spec problem.

## Keeping usage low

- Send agents the build-plan prompt, their card's id, and the exact spec sections to read. Do not paste the spec or describe the whole project.
- Ask for reports of 15 lines or fewer: files changed, test totals, doubts. No code or full logs.
- Use compact test output, and read only the failures.
- Review only the cards the plan names (every C card, L1, L4, L6 and X1), with a fresh Sonnet agent that sees the spec section and the diff. For the rest, read the diff yourself.
- Do not re-read files you already know, and do not poll. Run long commands and `gh run watch` in the background.
- One pull request per wave, so CI runs once per wave.

## Quality rules that are not negotiable

- Expected scoring values come from the spec's tables and fixtures, never from running the code.
- Write the failing test first. Never weaken, skip or delete a test to get a pass.
- Rerun the checks yourself on the merged wave branch before opening the pull request. Do not rely on an agent saying they passed.
- Never lose or silently change a user's shots or scores.
- Build only what the current milestone lists.
- If the spec contradicts itself or looks wrong, fix small gaps in the spec yourself in the same pull request, and log them in `progress.md`. Stop and ask me if it affects scoring, stored data, scope or a decision in `decisions.md`.

## Git

You may commit, push, open, merge and delete your own branches in `svskaushik/Target-Sheet-App` without asking. Merge a wave's pull request once CI passes.

- Always pass `--repo svskaushik/Target-Sheet-App` to `gh`. The repo is a fork, so `gh` may otherwise target my friend's.
- Never push to, or open anything on, `424junheelee/Target-Sheet-App`.
- Never force-push `main`, commit secrets, or use `git add -A`.

## When to stop for me

- **M0, M1, M3:** check every gate item yourself and continue. If you cannot check an item, list it for my next stop.
- **M2: stop.** Give me an installable APK and short steps for the field test in `roadmap.md`.
- **M4: stop.** I test on real devices. Tell me at the start of M4 which store accounts and secrets S1 needs, so I can get them in time. If they are late, finish everything else.
- **M5: stop.** Only I publish.

Accounts, sync, air rifle, tournaments and partner scoring are not in v1.0. Do not add them or prepare for them.

## Progress

After each wave, update `docs/plan/progress.md` in the same pull request: cards done, pull request link, checks run and results, open problems, next step. Write it so a new chat with this same prompt can continue. Then give me 5 lines or fewer and carry on without waiting.

At each stop, tell me what works, what you did not verify, and exactly what you need from me.

Begin.
