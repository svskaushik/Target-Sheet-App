# Decisions

## Waiting for the owner

If you do not answer, the build uses the default.

| # | Question | Default | Needed |
|---|---|---|---|
| **O1** | Will you write to NRA UK, DCRA and NRAA, asking if a phone in airplane mode may be used to plot in matches? | Assume no. Nothing in v1.0 depends on a yes | Soon; replies take time |
| **O2** | Happy with the app id `io.github.svskaushik.targetsheet`, and with publishing as a person rather than an organisation? The id is permanent once published | Yes. Free to change until the first store upload | Before S1 |
| **O3** | Can your friend search the old computer? See below | Assume the source is gone | **Before that computer is wiped** |
| **O4** | Does anyone have real scores in the June repo version? | No. The old file is left untouched and never read | Before L1 |
| **O5** | Suggested **wind** off by default, elevation on? | Yes | Before B5 |
| **O6** | Who tests SC: Plotter by hand? Our view of it comes from public pages | Nobody; spec stands | Before M2 |
| **O7** | Paid later, or free for good? | Free; no payment code | After beta |
| **O8** | Is "TargetSheet" free to use as a name? Not checked | Keep as working title | Before S2 |
| **O10** | Has `424junheelee` agreed to you publishing an app built from their repository? It has no licence file, so by default the rights to their code stay with them. Get a yes in writing, or a licence added | Build continues; do not publish without it | Before S1 |

### O3: where the lost source might still be

The APK was signed with a debug key from another computer, so that computer built it. Ask your friend to look for, **before deleting or reinstalling anything**:

1. The project's `build` and `.dart_tool` folders. A Flutter debug build leaves files named `app.dill`, which can contain the full source text.
2. Editor history: `%APPDATA%\Code\User\History` on Windows, or `~/Library/Application Support/Code/User/History` on a Mac. JetBrains editors have Local History.
3. AI assistant history, such as `~/.claude/projects`, which records files as they were written.
4. Cloud version history or bin (OneDrive, iCloud, Google Drive), Time Machine, Windows File History.
5. `~/.android/debug.keystore`. **Keep this file.** Only an app with the same id and key can update the installed one and read its saved scores.
6. Any phone or tablet with the app installed. **Do not uninstall it**; its scores live only there.

If the source turns up, compare it with this spec. The faces, sight presets and pencil work would save time. The spec still stands.

## Made

| # | Decision | Why |
|---|---|---|
| D-01 | Improve the repo; do not rebuild the recovered app | It is tablet-only, has the runaway suggestion, and has no export |
| D-02 | Rulebooks outrank the Python app | Every NRA UK ring in Python is wrong; 2025 dimensions differ again |
| D-03 | Live, after-the-shoot and import are equal | Most bodies restrict phones on the firing point |
| D-04 | No accounts or server in v1.0 | No need, no cost, less store review, nothing to pause off-season |
| D-05 | Remove ISSF air rifle | Wrong face, crowded market, no wind or sight correction |
| D-06 | Shelve register-keeping, squadding and results | Rules forbid or limit it, and it needs an organiser's permission |
| D-07 | Signalled value beats geometry | The butts' signal is official |
| D-08 | Suggestion = mean corrected value, bad shots left out | Matches coaching practice and does not run away |
| D-09 | One row per shot; new database file | Safe for later sync; no risk to old data |
| D-10 | Three themes, not six | Same benefit, half the testing |
| D-11 | Pencil and hand plotting later | Tablet-only, large, no evidence of demand yet |
| D-12 | Crosshair under the finger with a magnifier, no offset | A quick tap must land where it was tapped. Check in the M2 field test |
| D-13 | Hold Flutter at 3.44.9 | 3.50 changes the Material library; upgrade after v1.0 as its own task |
| D-14 | Flutter for both platforms | One codebase; iOS can be built from Windows through a cloud Mac |
| D-15 | Work in `svskaushik/Target-Sheet-App`; app id `io.github.svskaushik.targetsheet` on both platforms | Owner's decision, 2026-12-29 (repository). The id follows from it; see O2 |
| D-16 | Accounts, air rifle, register-keeping, squadding and results are out (closes O9) | Owner agreed if partner scoring could not work in matches. It cannot: the rules ban or restrict the phone, need a paper record anyway, and where a phone is allowed it must be offline, so two phones could not sync live |
| D-17 | Agents may commit, push, open and merge pull requests in the owner's repository | Owner's decision, 2026-12-29. Never in the friend's |
| D-18 | A shot outside the frame is a miss, even inside a ring's circle | The bullet hit nothing. The September Python version agrees |
