# 00: Product

## 1. The idea in one sentence

**The target tells you where the shot went. TargetSheet remembers what you dialled, what you called, and what to set next time.**

It is an offline notebook for fullbore Target Rifle shooters on iPhone, iPad and Android.

## 2. What the research changed

The June 2026 roadmap assumed shooters would plot live in matches, then moved on to accounts, digital
register-keeping, squadding and results. Four findings overturn that.

| Finding | Consequence |
|---|---|
| Most fullbore bodies ban or restrict personal devices on the firing point in competition: ICFRA T6.10, DCRA 9.16, NRAA 3.10.2, NRA UK para 309. US NRA High Power and CMP allow phones in airplane mode. ([research 02 §5](../research/02-geometry-and-rules.md), [03 §1](../research/03-users-and-adoption.md)) | Live plotting is for practice, permitted club shoots and the US. **Entering a shoot afterwards is an equal, first-class way in.** |
| NRAA forbids scorers to use personal devices, and a manual record is still required with electronic targets. | Digital register-keeping, squadding and results are **shelved**, not next. |
| An active iOS competitor, SC: Plotter (£9.99), already plots, graphs and syncs. No maintained Android plot book was found. ([research 01](../research/01-competitors.md)) | Plotting alone is not enough. Win on Android, correct rules, settings recall and data the user owns. |
| Teaching material says the corrected elevation and wind graphs are the point of a plot sheet, not the dots. ([research 03 §2.2](../research/03-users-and-adoption.md)) | Graphs and sight settings are the core. The target picture is an input. |

## 3. Who it is for

| Priority | User | Needs |
|---|---|---|
| Primary | Club Target Rifle shooter, 300 to 1000 yd/m, aperture sights | Right settings at each distance; an honest record |
| Primary | Developing shooter being coached | To see the group behind the sight changes; to show a coach |
| Secondary | Coach or team captain | Readable cards from several shooters (PDF or image) |
| Next (v1.1) | F-Class shooter | Same ranges and settings recall, tighter rings, X or V centres |
| Later | US High Power and Palma prone | Same job; friendlier device rules |

The audience is small. The 2025 Imperial Meeting had 894 Target Rifle participants. **Several hundred active users would be
a good first year** (our estimate). The plan therefore avoids running costs and work that only pays off at scale.

UK cadet fullbore ended on 1 January 2026, so there is no cadet rollout plan.

## 4. Jobs, in priority order

1. **What do I put on the sights?** The last good elevation, wind zero and aperture for this rifle, ammunition and distance.
2. **Where is my group really, and should I change?** Corrected graphs, with bad shots left out.
3. **Record this shot quickly** without disturbing my shooting.
4. **What did I learn?** Review of groups, calls and settings over time.
5. **Keep and show my cards.** Backed up, exportable, shareable.
6. **Get my electronic-target string into my records**, then add settings and calls to it.
7. **Score it correctly.** Expected, and fatal if wrong.

## 5. Three ways in

| Mode | When | Difference |
|---|---|---|
| **Live** | Practice, permitted shoots | Screen stays awake; suggestions available |
| **After the shoot** | Copying from a paper sheet or register card | Date editable; position optional per shot; no suggestions |
| **Import** (v1.1) | ShotMarker CSV | Positions and scores filled in; the user adds sights and calls |

All three create the same record.

## 6. Principles

1. **Never lose a shot.** Every change is saved before the screen confirms it.
2. **Never be wrong about a score.** Rulebook dimensions, dated faces, and the signalled value always beats our geometry.
3. **Never quietly rewrite history.** Old series keep the face and score they were shot with.
4. **Only position is needed to log a shot.** Settings carry forward. Everything else is optional.
5. **Phone in one hand first.** Tablet gets more room, not more features.
6. **No account, no server, no network use, no tracking.**
7. **The user owns the data.** Export is free, always.
8. **Honest about the rules.** We never say the app is legal in a match.

## 7. Scope

### v1.0

- NRA UK, ICFRA (also used by NRAA for Target Rifle) and DCRA Target Rifle faces, 300 to 1000 yd and 300 to 900 m where the body publishes them
- 0, 1 or 2 convertible sighters, optional extra sighters; 7, 10, 15, 20 or custom shot counts
- Live and after-the-shoot entry; edit, move or delete any shot; undo
- Signalled value override; calls; bad shots left out of the group
- Corrected elevation and wind graphs in the standard coaching orientation
- Suggested setting that is stable when applied
- Rifles, ammunition labels, sight settings by distance with history
- Book of past series: filter, review, edit, delete with undo
- Conditions and notes
- Backup file, restore, CSV, PDF card, printable blank plot sheets
- Phone and tablet, portrait and landscape; light, sunlight and dark themes

### v1.1

- ShotMarker CSV import
- F-Class faces (ICFRA, NRAA, NRA UK)
- Events with a plan of distances and aggregate totals (idea from the recovered build)
- Trends by rifle and distance; called against actual

### Later, only on evidence

| Item | What would trigger it |
|---|---|
| Freehand pencil layer and plot-by-hand teaching mode (in the recovered build) | Coaches or tablet users ask for it |
| US NRA/CMP faces and mil adjustments | US testers join |
| Photo of a target, with taps to mark holes | Requests for zeroing or smallbore use |
| Sync between devices | Repeated requests, and income covering about $74 a month |
| Score for a partner: put a shooter's name on a series and send that one series to their phone as a file, with no account | Club shooters ask for it in the beta. First in line after v1.1 |
| Official register-keeping, squadding, results | **Written permission from a governing body**, plus a club that commits to a trial |

### Not doing

ISSF air rifle, ballistic solver, live wind advice, load recipes, shop links, social feed, watch apps,
camera auto-scoring, ads, subscriptions, desktop and web releases.

Air rifle is removed because the repo's face is wrong (rings shifted by one, one ring missing), that market is
crowded, and it does not use wind or sight correction, which is what this app is good at.

## 8. Rules notice

First run, Settings and the store listing say:

> Many associations restrict phones and score-recording apps on the firing point during competition.
> Check your match rules and ask the organisers before using TargetSheet live. You can always enter a shoot afterwards.

**Quiet mode** hides every suggested setting. It may make permission easier to ask for. It does not make the app legal.

## 9. Money

v1.0 is free with every feature. If the owner wants income later: a one-off unlock near the price of a paper data book
(about £10 to £15) for *new* features. Never charge for existing records, backup or export. No subscription.

## 10. How we will know it works

Measured with testers, not tracking code.

| Measure | Target | When |
|---|---|---|
| Time to log a normal live shot, one hand, lying prone | Median 10 s or less | M2 field test |
| Time to copy a finished 2+10 from paper | 3 minutes or less | M2 field test |
| Shots lost in the crash and force-quit test | 0 | Every milestone |
| Score differences against 20 real cards using signalled values | 0 | M4 |
| Testers who log 3 or more shoots in 4 weeks | At least half | Beta |
| Testers who look up a past setting before a shoot | At least half | Beta |

If the last two miss, change the product before launching it.

## 11. Getting it to shooters

1. **Pilot** with one or two clubs and a coach. Android testers matter most: Google requires 12 for 14 days on a new personal account.
2. **Free printable plot sheets** with the current NRA UK faces, which changed on 1 January 2025. Useful with no app, and each carries the app's name.
3. **Shared PDF cards.** Each card a shooter sends a coach shows the app.
4. **Club and association pages** that already host plot sheets.
5. **Timing.** Aim for early spring, before the July Imperial Meeting. Pitch: "put your cards in each evening."

## 12. Main risks

| Risk | Response |
|---|---|
| Device rules make live use rarer than hoped | Entry afterwards is in v1.0; owner writes to NRA UK, DCRA and NRAA now |
| The market is too small to sustain it | No running costs; success is club use, not revenue |
| Shooters prefer paper | Printable sheets and quick copying keep them in the system |
| SC: Plotter adds Android or profiles | Test it first; compete on correctness, recall and openness |
| One maintainer stops | Documented open backup format; users can always leave with their data |
