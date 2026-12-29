# 02: Domain rules (normative)

Code in `packages/targetsheet_core` must match this file. Every fixture here becomes a unit test.
Rule citations are in [research 02](../research/02-geometry-and-rules.md).

## 1. Units and axes

- Model space is **millimetres**, origin at target centre, **x right, y up**. Never store pixels or flipped y.
- Distance is stored as published: a number and `yd` or `m`. `1 yd = 0.9144 m` exactly.
- `mmPerMoa = metres × 1000 × tan(1/60°)`. Replace the old rounded constants.

| Distance | mm per MOA |
|---|---|
| 300 yd | 79.7965 |
| 300 m | 87.2665 |
| 500 yd | 132.9941 |
| 600 yd | 159.5929 |
| 600 m | 174.5329 |
| 800 yd | 212.7905 |
| 900 m | 261.7994 |
| 1000 yd | 265.9882 |

Tolerance ±0.0001.

**Sight values** are MOA. Wind: **positive = right (R), negative = left (L)**, 0 shows as `0`. Elevation: up is positive.
A right wind setting moves the shot right. Elevation is the number on the shooter's own sight scale, so it can be any value
(for example 32.5 at 600 yd).

**Clicks.** Each rifle has `clicksPerMoa`: 2, 4 (default), 8 or 12. Snap with `round(v × clicksPerMoa) / clicksPerMoa`,
halves away from zero. Store the snapped double. Show quarters and eighths as decimals, and twelfths to 2 places.

## 2. Target faces

### 2.1 Faces are data

In v1.0 the discipline is always target rifle, so `TargetFace` has no field for it.

A face has: id, body, discipline, distance, edition, first valid date, rule source, aiming-mark diameter, frame size, and a list of
zones from the inside out. Each zone has a key, points, tally flag and **diameter as published**.

- Ids look like `nrauk-tr-300y@2025`. The part after `@` is the edition.
- **Editions are never edited or deleted.** A rule change adds a new edition. The picker offers the newest; old series keep theirs.
- An unknown id must not crash. Show the series read-only with its stored scores and "Target not recognised".

### 2.2 v1.0 faces: diameters in mm

Order: aiming mark, then V, 5, 4, 3, 2.

**NRA UK**, edition `2025`, valid from 2025-01-01 (Handbook 2026, Appendix V)

| Face | Aim | V | 5 | 4 | 3 | 2 |
|---|---|---|---|---|---|---|
| 300y | 560 | 78 | 130 | 260 | 390 | 560 |
| 500y | 990 | 150 | 250 | 660 | 990 | 1320 |
| 600y | 990 | 192 | 320 | 660 | 990 | 1320 |
| 800y, 900y, 1000y | 1120 | 351 | 585 | 1120 | 1830 | 2440 |

**ICFRA**, edition `2024` (TR Technical Rules 2024, Annex T/D). Label it "ICFRA / NRAA".

| Face | Aim | V | 5 | 4 | 3 | 2 |
|---|---|---|---|---|---|---|
| 300y | 560 | 65 | 130 | 260 | 390 | 560 |
| 400y | 745 | 85 | 175 | 350 | 520 | 745 |
| 500y | 915 | 130 | 260 | 600 | 915 | 1320 |
| 600y | 915 | 145 | 290 | 600 | 915 | 1320 |
| 700y | 1000 | 160 | 320 | 660 | 1000 | 1320 |
| 800y, 900y, 1000y | 1120 | 255 | 510 | 815 | 1120 | 1830 |
| 300m | 600 | 70 | 140 | 280 | 420 | 600 |
| 400m | 800 | 95 | 185 | 375 | 560 | 800 |
| 500m | 1000 | 145 | 290 | 660 | 1000 | 1320 |
| 600m | 1000 | 160 | 320 | 660 | 1000 | 1320 |
| 700m, 800m, 900m | 1120 | 255 | 510 | 815 | 1120 | 1830 |

**DCRA**, edition `2024` (Rulebook 2024, rule 3.01). Published in **inches**: seed inches × 25.4.

| Face | Aim | V | 5 | 4 | 3 | 2 |
|---|---|---|---|---|---|---|
| 300y | 22 | 2.75 | 5.5 | 11 | 16.5 | 22 |
| 400y | 30 | 4 | 8 | 15.25 | 22.25 | 30 |
| 500y | 39 | 5.25 | 10.5 | 26 | 39 | 52 |
| 600y | 39 | 6.5 | 13 | 26 | 39 | 52 |
| 800y, 900y, 1000y | 48 | 12 | 24 | 48 | 72 | 96 |
| 300m | 22 | 3.125 | 6.25 | 11.25 | 16.5 | 22 |
| 400m | 30 | 4.125 | 8.25 | 15.25 | 22.25 | 30 |
| 500m | 39 | 5.875 | 11.75 | 26 | 39 | 52 |
| 600m | 39 | 7.25 | 14.5 | 26 | 39 | 52 |
| 700m, 800m, 900m | 48 | 12 | 24 | 48 | 72 | 96 |

Total: **6 NRA UK + 15 ICFRA + 14 DCRA = 35 faces.** Each distance is its own face, even where dimensions repeat.

Left out because no rulebook basis was found: NRA UK 700y, DCRA 700y, any 1000 m face. NRA UK 400y is published but not offered at Bisley.

**Canada uses both sets.** The picker says "DCRA" and "ICFRA / NRAA", and the DCRA group shows: "Many Canadian matches use ICFRA targets. Check your programme."

### 2.3 The 1-point hit

Every body scores 1 for a hit on the target outside the 2 ring. If the point is outside every ring but inside the frame, the computed zone is `1`.
**The frame is tested first.** Outside it is `M` (0), even inside a ring's circle: the long-range 2 ring runs off the top and bottom of the target, and a bullet out there hit nothing.
The test is on the bullet's centre, and the edge itself counts as inside.

| Body | Frame, width × height mm |
|---|---|
| ICFRA | 300: 1200×1200 · 400 m to 700 yd, and 400y: 1800×1800 · long range: 2400×1800 |
| NRA UK | 300: 900×920 · 500, 600: 1778×1524 · long range: 2997×1778 |
| DCRA (less a 1 in border all round) | 300: 1168.4×1168.4 · 400 to 600: 1778×1778 · long range: 2387.6×1778 |

The NRA UK distance grouping was read from page layout, and the September 2026 Python version read it the same way. Task C1 still rechecks it in the Handbook.

Fixtures: on nrauk-tr-1000y, (0, 889) is `3` and (0, 889.1) is `M`; (1223.9, 0) is `2` and (1400, 0) is `1`.

## 3. Scoring

### 3.1 Computed zone

```
limit(zone) = zone.diameterMm / 2 + gaugeMm / 2
computed    = M if |x| > frameWidth / 2 or |y| > frameHeight / 2
              else innermost zone where hypot(x, y) <= limit(zone) + 1e-6
              else 1
```

Ring diameters are taken as the **outer edge** of the line. ICFRA F-Class says so; the Target Rifle rules are silent (assumption).

| Body | Hand-marked gauge | Electronic gauge |
|---|---|---|
| ICFRA / NRAA | 7.82 | 7.82 |
| NRA UK | 7.82 | 7.82 (assumed; no rule found) |
| DCRA | 7.82 | the shooter's actual bullet diameter, default 7.82 |

Save the gauge on the series, so later changes never affect it.

**Fixtures.** Largest centre distance, in mm, that still scores each zone at gauge 7.82. Test each limit exactly and at +0.01, along a line 30° above horizontal, which stays inside every frame.

| Face | V | 5 | 4 | 3 | 2 |
|---|---|---|---|---|---|
| nrauk-tr-300y | 42.91 | 68.91 | 133.91 | 198.91 | 283.91 |
| nrauk-tr-500y | 78.91 | 128.91 | 333.91 | 498.91 | 663.91 |
| nrauk-tr-1000y | 179.41 | 296.41 | 563.91 | 918.91 | 1223.91 |
| icfra-tr-300y | 36.41 | 68.91 | 133.91 | 198.91 | 283.91 |
| icfra-tr-1000y | 131.41 | 258.91 | 411.41 | 563.91 | 918.91 |
| dcra-tr-300y | 38.835 | 73.76 | 143.61 | 213.46 | 283.31 |
| dcra-tr-1000y | 156.31 | 308.71 | 613.51 | 918.31 | 1223.11 |

### 3.2 The signalled value wins

On a hand-marked target the butts' signal is official, and the plot is an estimate.

- Each shot stores `computedZone` (null if no position) and `signalledZone` (null if not set).
- **Awarded zone = signalled if set, otherwise computed.** Everything shown and totalled uses the awarded zone.
- Moving a shot recomputes `computedZone` and keeps `signalledZone`.
- If the two differ, show a small neutral mark. Do not warn or correct.
- A shot needs a position or a signalled value. It may have only the value, for quick copying.
- Changing the face of a series that has shots asks first, then recomputes `computedZone` only.

### 3.3 Totals

- V scores 5 and adds one to the V count. Write `50.7` for 50 with 7 Vs.
- Compare by points, then by V count.
- Always show how many shots count, for example `19.1 · 4 of 10`.

## 4. Sighters and conversion

A series has a **format**: `convertibleSighters` (0, 1 or 2) and `countingShots` (1 to 50; presets 7, 10, 15, 20).

| Shot kind | Meaning | Scores? |
|---|---|---|
| `sighter` | Convertible sighter, in order A then B | Only if converted |
| `extraSighter` | Non-convertible, for example after a delay | Never |
| `scoring` | Shot for score | Yes |

| Choice | Format has 2, both fired | Format has 1, fired | Format has 2, only A fired |
|---|---|---|---|
| None | nothing | nothing | nothing |
| Last | B becomes shot 1 | A becomes shot 1 | not available |
| Both | A becomes 1, B becomes 2 | not available | not available |

The first of two sighters can never count alone, so skipping B leaves only None.

- Sighters are optional. "Go to score" skips any that remain.
- `conversion` is null until a choice is made, and null **counts as None**. The choice shows while it is null and more than one option exists. It never blocks the next shot.
- Live: logging the first scoring shot sets a null choice to `none`. After the shoot: it stays null, and Finish asks, because a card is often typed straight down.
- Logging any scoring shot sets `sightersDone`. A later shot is then never made a sighter by accident.
- Deleting a sighter sets `conversion` back to null, so the choice is offered again if any option remains. Other shots keep their kind.
- Later changes are allowed as an edit, with a confirmation, because people make mistakes and copy cards afterwards.
- Counting shots = converted sighters in order, then scoring shots in order, **limited to `countingShots`**.
- **Next shot:** sighters until used or skipped, then scoring until the counting shots are full, then complete.
- If converting makes the count exceed the limit, the last scoring shots stay on the plot, marked "not counted".
- Deleting a shot closes the gap and renumbers.

**Labels:** unconverted sighters `A`, `B`; extra sighters `S1`, `S2`; counting shots `1..n`. A converted sighter shows its new number, with its old letter in the shot list. A scoring shot over the limit is labelled `–`.

Fixtures: A=V, B=4, then scoring shots 5, V, 3.

| Format, choice | Counting | Score | Next shot |
|---|---|---|---|
| 2+10, None | 5, V, 3 | 13.1 of 10 (3 fired) | 4 |
| 2+10, Last | 4, 5, V, 3 | 17.1 (4 fired) | 5 |
| 2+10, Both | V, 4, 5, V, 3 | 22.2 (5 fired) | 6 |
| 2+4, Both | V, 4, 5, V; the 3 is not counted | 19.2 (4 fired) | complete |

## 5. Calls and bad shots

A shot may have one call: `good`, `high`, `low`, `left`, `right`, `bad`.

- Choosing `high`, `low`, `left`, `right` or `bad` sets `excludedFromGroup = true`. `good` or clearing the call sets it to false. The user can flip it separately.
- An excluded shot **still scores and is still drawn**, with a ring round it. It is left out of averages, suggestions and group size.
- Misses with no position, and shots with only a value, are always left out.

## 6. Corrected values: the core calculation

For each shot, the setting that would have centred it:

```
correctedWind = dialledWind − x / mmPerMoa
correctedElev = dialledElev − y / mmPerMoa
```

From the coaching manual:

- Fired on elevation 12, lands 1 MOA high: corrected **11**.
- Fired on 1L (−1), lands 1 MOA right: corrected **2L** (−2).

### 6.1 Suggested setting

```
suggested = mean of the corrected values of included shots, snapped to the rifle's clicks
```

Included = has a position and is not excluded. Sighters and extra sighters count.

- **It never depends on the sight's current setting.** Applying it twice changes nothing. This fixes defect D3.
- Show it from two included shots. The manual says never to alter on only the last shot.
- Show the number of shots used, and the unsnapped mean on request.
- **Elevation is on by default. Wind is off by default**, because wind changes between shots and an average can mislead.
- Quiet mode, after-the-shoot mode and finished series show no suggestion. Finished series show "Average corrected" instead.
- Do not weight, smooth or predict.

### 6.2 Worked series (fixture)

ICFRA 600y, `mmPerMoa` 159.59291, gauge 7.82, 4 clicks per MOA. Offsets in MOA.

| Shot | Wind | Elev | x | y | Excluded | Zone | Corrected wind | Corrected elev |
|---|---|---|---|---|---|---|---|---|
| A | −1 | 12 | +1.0 | +1.0 | no | 4 | −2.0 | 11.0 |
| B | −2 | 11 | +0.5 | −0.25 | no | 5 | −2.5 | 11.25 |
| 1 | −2.5 | 11.25 | 0 | +0.25 | no | V | −2.5 | 11.0 |
| 2 | −2.5 | 11 | −1.5 | 0 | **yes** | 4 | −1.0 | 11.0 |
| 3 | −2.5 | 11 | +0.25 | 0 | no | V | −2.75 | 11.0 |

Raw means: wind −2.4375, elevation 11.0625. **Suggested: 2.5L and 11.**

## 7. Graphs

These orientations look backwards to a programmer. They are correct. Do not "fix" them.

**Elevation graph:** beside the target. Shots run left to right. The scale runs **upside down**: larger values lower. A shot that landed high therefore sits high on the graph.

**Wind graph:** below the target. Shots run top to bottom. **R on the left, L on the right.** A shot that landed right therefore sits right on the graph.

- One MOA is the same number of pixels on the graphs and the target, and gridlines line up with the target in the fit view.
- Axis labels: wind as `2R … 0 … 2L`, never signed numbers. Elevation as scale values.
- Plot corrected values. Join included shots with a line. Draw excluded shots hollow and unjoined.
- Dashed line at the mean of included shots, with its value.
- Centre each axis on the first included shot, rounded to a whole MOA. Shift by whole MOA if a new point would leave the view.
- Provide room for every shot in the format, plus extras. Never assume 12.

Orientation tests: a shot 1 MOA high has a smaller pixel y than a centred shot on the same dial. A shot 1 MOA right has a larger pixel x.

## 8. Group size

Two views, always labelled:

| View | Position used |
|---|---|
| **As shot** | `x`, `y` |
| **Sight changes removed** (default) | `x + (refWind − dialledWind) × mmPerMoa`, same for elevation; ref = the last included shot's setting |

This second view is the "plot-o-matic" idea: where shots would have landed on one unchanged setting.

- Extreme spread: largest distance between any two included shots; needs 2.
- Mean radius: average distance from the group centre; needs 2.
- Height and width: range in y and in x.
- Show MOA to 2 places, with mm on request.

Fixture, section 6.2's four included shots, ref wind −2.5, elevation 11:

| | Extreme spread | Mean radius |
|---|---|---|
| As shot | 1.3463 | 0.5478 |
| Sight changes removed | 0.7500 | 0.2617 |

## 9. Saved sight settings

- Keyed by **rifle + distance + ammunition** (ammunition may be blank). Not by face, since the target does not change the sight.
- Hold elevation, wind zero, aperture, note, date and the series they came from.
- Saving adds a new row. The newest is current; older ones are the history.
- Lookup: exact match, then the same rifle and distance with any ammunition, marked "from *ammo name*". Never guess across rifles or distances.
- A new **live** series starts at the record's `elevationMoa` and `windZeroMoa`. It never copies the previous series' wind. With no record, both start as **not set**.
- A **past** shoot always starts as not set. Prefilling would store a guess as a fact.
- `recordedAt` is the series' `shotAt`, so saving from an old card never replaces a newer setting. For a setting added by hand it is now.
- Finishing a series that has a rifle and an average corrected elevation offers "Save 11 as your 600y elevation?" using the snapped average corrected elevation. Wind zero is never offered, because one day's average includes that day's wind.

## 10. Not in v1.0

Tie-breaking and countback differ by body and are not built. Shot order, V flags and dates are stored, so they can be added. F-Class faces are in research 02 §6.2 and §6.3 and arrive in v1.1.

## 11. Open rule questions

None blocks v1.0. The default stands until someone answers.

| Question | Default |
|---|---|
| Is a ring measured to the outer edge of its line? | Yes |
| Gauge on NRA UK electronic targets | 7.82 |
| NRA UK 700y face | Not offered |
| Two sighters allowed but only one fired: may it convert? | No |
| Does a software suggestion count as coaching? | Quiet mode exists; make no claim |
