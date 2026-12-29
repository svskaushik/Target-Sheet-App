# 03: Users, workflow, adoption

Researched 2026-12-29. Evidence tags on each claim:

- **[V]** verified: page or PDF opened. PDFs marked *(text read)* were read directly, so quotes are exact. Web pages were read through a summarising fetch tool, so treat quotes from them as near-verbatim.
- **[S]** search snippet only: not opened, or the open failed.
- **[I]** inference: my reasoning, not a sourced fact.

## 0. What matters most for the spec

1. **Most of the target associations' competition rules restrict or ban a phone plotting app on the firing point.** This is the largest product risk found (§1). NRA UK, ICFRA, NRAA and DCRA rules all restrict it. CMP (US) expressly allows it.
2. **The corrected elevation and wind graphs are the point of the sheet, not the dots on the target.** UK teaching material says so directly (§2.2). An app that only plots and scores misses the job.
3. **Electronic targets (ETs) take over "where did it land and what did it score".** They do not record sight settings, wind called, shot calls or conditions. ShotMarker's CSV is well documented and is the best import target (§4).
4. **The core audience is thousands of people, not tens of thousands**, and entries at its main event are a live worry (§3).
5. **F-Class is the closest expansion. US High Power / CMP is the next, and the friendliest on device rules.** (§3.3)

## 1. Rules on using a device at the firing point

| Body | What the rule says | Live phone plotting in competition? |
|---|---|---|
| **NRA UK** Handbook 2026, para 309 | Phones may not be used on or near the firing point unless communication functions are disabled, e.g. flight mode. Devices may be taken there if unable to receive wireless. But: "Hardware or software for shot or score recording or assisting with the process of the competition is forbidden, unless issued or explicitly permitted by the competition organisers." [V, text read] [R1] | **No, unless organisers explicitly permit it** |
| **ICFRA** TR Technical Rules 2024, T6.10 | "No personal electronic device(s) may be taken to the firing point except timers and electronic earmuffs". Exception: organiser-provided or explicitly permitted equipment for ET or spectator systems. [V, text read] [R2] | **No** |
| **ICFRA** F-Class 2023 rev 2 | Same wording. [V, text read] [R3] | **No** |
| **NRAA** SSR v2.0, 1 Jan 2026, 3.10.2 | Same ban, same ET exception. But 7.8.12 allows "Scorebooks or other plotting devices" and 7.8.13 allows a phone as a timer in flight mode. [V, text read] [R4] | **Apparently no; the text is ambiguous. Ask NRAA** |
| **DCRA** Rulebook 2024, 9.12, 9.16, 14.05 | "Scorebooks or other plotting devices may be used", but 9.16 bans personal electronic devices except timers and earmuffs. Wireless devices are allowed for ET scoring if that is their only purpose. [V, text read] [R5] | **Apparently no. Ask DCRA** |
| **CMP** Highpower 2026, 5.5.8 | Phones and tablets allowed "only to keep time, record shots or compute sight adjustments", silent and in airplane mode. [V, text read] [R6] | **Yes** |
| **NRA (US)** High Power 2026, 3.22(c) | Phones in airplane mode "are permitted on the line and in the pits". [V, text read] [R7] | **Appears yes** |
| **NRA (US)** F-Class 2026, 3.22 | Devices forward of the ready line "must be used exclusively for the scoring of electronic targets and/or timing", airplane mode. [V, text read] [R8] | **No, for manual plotting** |

Notes:

- An older NRAA rule set (v7.0(b)) reportedly said electronic plotting devices may not be wireless/telephone capable, implying plotting devices were contemplated. [S] [R9] I did not find that phrase in v2.0.
- I searched the NRA UK 2026 competition conditions PDF for phone / tablet / electronic-device terms and found no blanket permission. [V, text search only] [R10] Permission could exist elsewhere (match notices, meeting programme).
- These are competition rules. Club practice, zeroing, coaching and informal shoots are governed locally. [I]

**Implications [I]**

- Do not market the app as a drop-in replacement for the paper plot sheet at the Imperial Meeting or a Palma match.
- Support three entry modes as equals: **live** (practice, club, CMP), **after the shoot** (fast transcription from paper), **import** (ET file).
- Work fully offline. Make no network calls in a session. Show a "check your match rules" note, not a claim of legality.
- Keep live wind *advice* out of the app. Recording and graphing what the shooter did is easier to defend than recommending a hold.
- A **print-quality blank plot sheet and a card PDF export** stay useful wherever the phone is banned.
- Non-code action for the owner: ask NRA UK, DCRA and NRAA for a written view on a flight-mode plotting app. A "yes" from one body is worth more than any feature.

## 2. How shooters use the plot sheet

### 2.1 Workflow by stage

Main sources: ACF Target Rifle Coaching Course, section 14 [V, text read] [W1]; Nic Boyde's full-bore plotting guide hosted by SERC [V, text read] [W2].

| Stage | What is taught | Source |
|---|---|---|
| Night before / early | Enter event, date, rifle, sight settings, target. Set the sights to match. | W1 1410 |
| On arrival | Time, weather, ammunition batch. Be there 15 minutes early to assess wind. | W1 1411-1412 |
| Before each shot | Write **elevation** as soon as it is decided, before firing. | W1 1414 |
| Straight after firing | Write **wind used**, because it may change while in the aim. **Call** a bad shot before the target comes back up. | W1 1415, 1417 |
| Target up | Plot one symbol: A, B for sighters, 1, 2... for score. Then score, then elevation graph, then wind graph. | W1 1413; W2 |
| Deciding | Correct as soon as it is obvious. Never alter on a bad shot, or on only the last shot. | W1 1420 |
| Bad shot | Still plotted, but circled and left out when working out the group centre (MPI). | W1 1421 |
| No sight change | Leave the box empty: the previous value still applies. | W1 1418 |
| End of shoot | Remarks (e.g. sloped firing point). Work out **average elevation for next time at that distance**. | W1 1422-1423, 1428 |
| Later | Review sheets for patterns: always under-calling wind; growing groups (barrel wear?). | W1 1424 |
| Selection | Captains "often like to see more than just scores". | W1 1402(f) |

### 2.2 The graph conventions (easy to get wrong)

- Boyde calls plotting only the fall of shot on the roundel a "folly" that "will tell you nothing useful unless you never adjust your sights". [V, text read] [W2]
- **Corrected elevation graph:** the scale runs **upside down**. A shot fired on 12 that lands 1 minute high plots on the 11 line. [V, text read] [W1 1430-1431]
- **Corrected wind graph:** "R" at the left end, "L" at the right end. A shot fired on 1 left that lands 1 minute right plots 1 minute right of the "1 left" line, i.e. at 2 left. [V, text read] [W1 1434-1435]
- Boyde's method is a visual one: put the pencil on the setting used, then move by the shot's offset. "No sums." [V, text read] [W2] The app does this for free, which is its clearest live benefit. [I]
- Common beginner error: writing elevation or wind against the wrong shot. [V, text read] [W1 1416] So the UI should make "which shot am I on" unmistakable. [I]
- What a sheet must have: target diagram; elevation, estimated wind, call and score per shot; graph areas; a wind table; rifle, component and weather details. Some include true wind and flag direction. [V, text read] [W1 1406]

### 2.3 Time and physical conditions

- NRA UK individual deliberate: **45 seconds** per shot, from when the target is clear and available. Sight adjustment is not an excuse for delay. [V, text read] [R1, para 351]
- ICFRA and NRAA: **45 s** with three on a target, **60 s** with two or one plus register keeper. [V, text read] [R2] [R4] DCRA uses 45 s and 60 s limits too. [V, text read] [R5]
- DCRA and NRAA: keeping a scorebook is no excuse for overrunning. [V, text read] [R5] [R4]
- With two or three sharing a target "there is time to do paperwork". A coach working with a cadet has to be fast. [V, text read] [W1 1425]
- In Bisley-style shooting the non-firing shooter often also keeps another competitor's register. [V, text read] [R1, para 339] So plotting competes with that duty. [I]
- Rain: the course mentions wet-weather sheets written on in soft pencil "even under water", then copied to paper afterwards. [V, text read] [W1 1405] Post-shoot transcription is therefore already normal behaviour. [I]
- Sheets are held on a board with bands or clips. [V, text read] [W1 1403] The phone needs a layout that works lying flat beside the shooter, reachable by the non-trigger hand. [I]
- **Not found:** direct shooter testimony on glare, gloves or sling reach with a phone. Treat those as sensible design assumptions to field-test. [I]

UI targets derived from the above [I]: complete entry of a normal shot in about 10 seconds with one hand; carry sight settings forward; call optional and one tap; undo always visible; high-contrast light theme by default; no small targets or drag-only actions.

### 2.4 Not everyone plots during the string

Shooting Sports USA asked several US shooters about score books. [V] [W3]

- Nancy Tompkins does not write during long-range strings: "you don't want the distraction of writing in a book."
- Art Merrill finds the book a distraction in long range once zeroed.
- David Tubb records settings by density altitude for each rifle, not scores.
- Sherri Gallagher records calls to compare with where shots landed, but does not plot long-range strings.
- Paul Nordquist plots every shot and records calls and sight changes.

A US high-power site puts zero tracking first, wants a start zero and a new zero on every page, and complains that commercial books carry unused fields and lack needed ones. [V] [W4]

F-Class view: one AccurateShooter poster says call and light fields matter to sling and iron-sight shooters but "don't make a lot of difference to scoped F class shooters". [V] [W5] In teams, the plotter tells the coach when consecutive shots drift above or below waterline. [V] [W5]

**So [I]:** only shot position should be required. Elevation and wind default to the last value. Everything else is optional and can be hidden or filled in later.

### 2.5 What they wish were better

Direct evidence is thin. What was found:

- People lose or rebuild their own sheets. One poster lost printable sheets when a computer died; others share home-made files. [V] [W5]
- ShotMarker users want to **view strings offline later** and are frustrated by CSV-only or undecodable .tar exports. [V] [E3] [E4]
- One wanted image **and** data together and rejected running two iPads with a data-book app. [V] [E4]
- Some prefer a hard copy; others already use generic note apps or photos. [S] [W6]
- An Australian F-Class poster on an iPad/iPhone plotting app in 2017: "Never need paper again." [V] [W7] One person, nine years ago.

### 2.6 User jobs, ranked

Ranking is my judgement [I], from how strongly teaching material stresses the job and how poorly alternatives serve it.

1. **"What do I put on the sights?"** Last good elevation (and no-wind zero) for this rifle, ammunition and distance.
2. **"Where is my group really, and should I change?"** Corrected elevation and wind graphs during the shoot, bad calls excluded.
3. **"Record this shot fast without disturbing my shooting."**
4. **"What did I learn?"** Review: wind calls against actual, call accuracy, trends by distance, rifle, batch.
5. **"Keep and show my cards."** Searchable, backed up, shareable with coach or selector.
6. **"Get my ET string into my records"** and add settings, wind and calls to it.
7. **"Score it correctly, with sighter conversion."** Table stakes: must be right, but the register card or ET is the official source.

## 3. Audience size

### 3.1 Figures found

| Group | Figure | Evidence |
|---|---|---|
| NRA UK individual members | 10,011 (end 2025); 10,061 (end 2024). All disciplines, not just TR | [V, text read] [A1] |
| NRA UK affiliates | 670 clubs, 29 schools, 38 associations | [V, text read] [A1] |
| Imperial Meeting 2025, all disciplines | 1,971 competitors, 43 countries | [V, text read] [A1] |
| Imperial 2025 by event | **Target Rifle 894** (857 in 2024); Schools 380; Match Rifle 144; F Class 71 | [V, text read] [A1] |
| Imperial 2026 | TR 828 entries; Grand Aggregate 645; King's Prize stage one 745; F-Class 60; Match Rifle 140 | [V, text read] [A2] |
| NRAA (Australia) | 6,376 members (2021). Earlier 5,946 (2017-18); of these 1,421 took part in prize meetings | [V, text read] [A3] / [S] [A4] |
| DCRA (Canada) | About 4,000, per a lobbying registration roughly two years old. Looks high for active TR shooters; may count affiliates | [S] [A5] |
| F-Class World Championships 2026 | F-Open and F-TR result sheets show entry counts of about 200-212 **each** | [V, text read] [A6] |
| CMP National Matches 2025 | P100 883; NTI 837 | [V] [A7] |
| NSRA (UK smallbore) | 3,009 individual members (2024) | [S] [A8] |
| UK cadet forces, 1 Apr 2026 | 137,110 total, incl. CCF 48,240, ACF 39,490, ATC 35,190. **Strength, not shooters** | [V] [A9] |
| US youth three-position air rifle | 250,000-300,000 a year (council estimate) | [S] [A10] |

The 2025 and 2026 Imperial numbers may be counted differently ("participants" vs "entries"), so do not read the change as an exact decline.

**Not found:** TR/F-Class split of NRAA members; DCRA championship entries; US High Power, F-Class or Palma totals; New Zealand, South Africa, other ICFRA nations; Canadian cadet fullbore numbers; 2024 Palma entries.

**Order-of-magnitude estimate [I], low confidence:** active sling TR competitors worldwide are probably in the low thousands. F-Class adds a comparable or larger group; I could not size it. Plan for hundreds of active users as a good first-year result, not tens of thousands.

### 3.2 Trends that change the plan

- **UK cadet fullbore has effectively stopped.** NRA UK says the L81A2 Cadet Target Rifle was decommissioned effective 1 January 2026 and fullbore was removed as a recognised cadet activity, so the ISCRM and CCF Schools' Meeting can no longer run. A Youth Imperial Meeting for ages 14-24 replaced them, open to schools, clubs and universities. [V] [A11]
  - Do not build a UK cadet rollout plan. Youth, school and university clubs remain an opening, but a smaller one. [I]
- **Meeting numbers and cost are a live worry.** At the July 2026 Bisley General Meeting one competitor said "We are in a death spiral right now"; another cited cost as the main reason club members stay away. These are members' opinions from the floor, not NRA findings. [V, text read] [A2]
- NRA UK's own report still describes a "healthy membership". [V, text read] [A1]

### 3.3 Which adjacent segment next?

| Segment | Extra rule work | Fit | Verdict [I] |
|---|---|---|---|
| **F-Class** (F-Open, F-TR) | Low: same ranges and distances, tighter rings, 10/X or 6/V-type scoring by nation | Scope clicks and hold-off instead of iron sights; calls matter less | **First.** Shares ICFRA, NRAA, DCRA and Bisley contacts |
| **US CMP / NRA High Power, Palma, mid/long-range prone** | Medium: different faces, 10/X scoring, course-of-fire variants, rapid fire | Strong data-book culture; CMP rules allow recording on a phone | **Second.** Start with slow-fire prone at 600-1,000 yd |
| Match Rifle | Low-medium | Same people as TR | Cheap add; tiny |
| Smallbore prone 50 m / 100 yd | Medium: decimal scoring, multi-bull cards | Little wind-dial logging; photo-scoring apps already serve it | Later |
| ISSF / 3-position air rifle | High; different product | Largest numbers, crowded apps, no wind | **No** |

The large air-rifle numbers are tempting but do not need this app's core value, which is wind and elevation correction. [I]

## 4. Electronic targets

### 4.1 Adoption

- **Bisley:** three ET brands (Intarso, Kongsberg, ShotMarker) on Short Siberia, Century and Stickledown, about 100-1,000 yd, plus F-Class ShotMarker lanes. [V] [E1]
  - A member's question in 2026 says ET bookings are being declined for lack of supply. The reply says ETs must be balanced with demand for manually marked targets. [V, text read] [E2]
  - I found no statement that Imperial TR events moved to ETs. The July 2026 proceedings thank the markers for their work through the meeting. [V, text read] [A2]
- **US:** 2025 was the "First year for eTargets!" at the CMP National Matches, which reports matches about 25% faster. [V] [A7] The 2025 NRA long-range championship used ShotMarker across all stages for the first time. [S] [E5]
- **Canada:** Nova Scotia's association uses ETs, with shooters viewing shots on a tablet or phone. [V] [E6] DCRA rules allow any system meeting their requirements. [V, text read] [R5]
- **Australia:** Hexta is in use at clubs such as Roseville [S] [E7]; NSW grants approved in 2026 funded ShotMarker and other ET installs. [S] [E8] One forum poster said "most clubs have them or are planning the move" in their region, in a thread from about 2016. [V] [E9]
- **ShotMarker:** over 1,000 sold in 15 countries in its first year (to April 2019). [S] [E10] No later total found.

Direction is clear; no source gives a share of TR shoots on ETs. [I]

### 4.2 Exports

| System | How a string gets off it | Format |
|---|---|---|
| **ShotMarker** | Runs in a browser over the unit's own Wi-Fi at 192.168.100.1. "Export CSV" exports saved strings for a recent period; a separate export makes a file for another unit. [V, text read] [E11] [E12] | CSV and .tar (below) |
| **Silver Mountain** (SOLO, 2018 guide) | Storage menu; tap the shot count to download a .csv; several strings can go into one report. [V, text read] [E13] | CSV; columns not verified. The R package `shotGroups` reads it [S] [E14] |
| **Kongsberg** | Range-side eScore/eControl exports to Excel/CSV [S] [E15]. Shooter Journal cloud stores a shooter's data by ID; no export described. [V] [E16] | Mostly operator-controlled |
| **Hexta** | Browser-based; results viewable on the vendor's site. [S] [E7] | No export found |
| **SIUS, Intarso** | Not established | Unknown |

**ShotMarker CSV**, from real sample files in an open-source parser [V, text read] [E17]:

```
ShotMarker Archived Data (generated Jan 07 2025)
Exported 53 strings from Jan 07 of 53 total in archive

Jan 07 2025,String 1,16,600y,200-14X

,time,id,tags,score,x (mm),y (mm),x (inch),y (inch),x (moa),y (moa),x (mil),y (mil),v (m/s),v (fps),yaw (deg), pitch (deg),quality
,6:57:23 pm,S1,sighter,10,72,10,2.85,0.39,0.45,0.06,0.13,0.02,611.1,2005,-0.6,-3.2,,
```

- One file holds **many strings, often from many shooters**. Import needs a picker. The header carries date, string name, shot or label field, distance and total.
- `tags` include `sighter` and `hidden/warning-angle`; ids can look like `(S1+)`. Do not drop these silently.
- x/y in mm from centre; the design document below says **y is up**, matching our model space. [V, text read] [E18]
- Columns vary by version: another project describes a CSV with different headers (`temp C`, `x mm`, `xy_err`). Parse by header name, never by position. [V, text read] [E18]
- The .tar holds `archive.txt` (JSON index) and `string-<id>.z` (zlib JSON) with face id, distance and shots. Richer, but undocumented by the maker. Do CSV first. [V, text read] [E18]
- There is no sight setting, wind or call in either format, as far as these sources show. [V, text read] [E17] [E18]

**Practical trap:** the phone is on the target's Wi-Fi, not the internet, while downloading. Another: Bisley's guide warns stored data is cleared annually and says to record your data on the day. [V, text read] [E12] The realistic flow is: download the CSV or get it from the match director later, then share it to our app through the OS share sheet or file picker. One forum poster notes downloads can slow the system mid-match. [V] [E4]

### 4.3 If the ET plots the shot, what is our app for?

**The threat is real.** On an ET lane, tapping shot positions into a phone by hand duplicates what the screen shows. A plot-and-score-only app loses its purpose there. ShotMarker's maker said in January 2023 that an unreleased version had "plot-o-matic" (wind-corrected plotting). [V] [E19] The April 2026 release notes list team scoring, custom faces and match management, and do not mention it. [V] [E20] If it ships widely, it competes with our live graphs.

**What the ET leaves open [I]:**

- **Sight settings and wind called.** Without them the corrected graph cannot be drawn. The ET knows where the shot went, not what was dialled.
- **The call**, and so the split between shooter error and wind error.
- **One history across** manual targets, several ET brands, ranges and countries.
- **Next-time elevation** per rifle, ammunition and distance.
- **Ownership.** ET data sits on the range's box; the shooter wants a copy.

**Position:** "The target tells you where it went. TargetSheet tells you what you dialled, what you called and what to do next time."

**Suggested order [I]:** (1) manual plot done well; (2) ShotMarker CSV import plus a quick "add elevation, wind, call" pass over imported shots; (3) Silver Mountain CSV once a real sample is in hand. Skip live Wi-Fi integration for now: it is undocumented and touches the rules in §1.

## 5. Adoption and money

### 5.1 Existing apps: what happened

| App | Status | Lesson [I] |
|---|---|---|
| **SC: Plotter** (Tim Pope), iPhone/iPad | $9.99 one-off. v2.0.1 released 7 Nov 2026. 1 US rating. Traditional and Plot-o-matic plotting, Bisley/ICFRA/DCRA faces, graphs, iCloud, CSV export. [V] [M1] | The live direct competitor, actively updated. **No Android version found** |
| **Fullbore** (V. Vyshemirsky), iOS | Free, $14.99 unlock. Still v1.0 from August 2015. 1 US, 3 UK ratings. [V] [M2] | Built, never maintained, never spread |
| **ShotPlot**, iOS | v1.4; last date seen March 2015. [S] [M3] No longer returned by Apple's US/AU lookup. [V] | Liked, then abandoned |
| **Vbull Club**, iOS | An e-scorebook for fullbore, match and F-Class that could connect to ShotMarker; last version seen 0.4.0, May 2024. [S] [M4] Store page now 404 and lookup empty in GB, US and AU. [V] | Closest to our idea; appears withdrawn. Reason unknown |
| **Creedmoor Data Book**, iOS and Android | Free from a retailer, copies its printed book. The 2022 write-up suggests airplane mode or an iPod Touch because some matches ban devices. [V] [M5] Current status not confirmed | Rules friction is long-standing |
| **Strelok Pro** (ballistics) | Removed from app stores in 2023 over sanctions; users reported lost profiles. [S] [M6] | Data loss is remembered. Offer export from day one |

Store rating counts are weak proxies for users, but they are uniformly tiny. The pattern is hobby projects by one person, one platform, then silence. [I]

**The openings [I]:** Android; correct per-nation faces and sighter rules; ET import with sight data; visible maintenance; data that can always be exported.

### 5.2 Willingness to pay

- Creedmoor's printed data book is listed at $16.95. [S] [M7]
- Fultons of Bisley sells TR and Match Rifle score cards and binders for 300-1,200 yd; no price online. [V] [M8]
- App prices found: $9.99 one-off and $14.99 unlock. [V] [M1] [M2] Whether many people paid is unknown.
- Shooters are cost-sensitive about entry fees: one speaker refused a "£900 entry fee". [V, text read] [A2] That does not show they would refuse a £10 app. [I]

**Recommendation [I]:** free to use fully, with no account needed. If revenue is wanted later, a one-off unlock around the price of a paper book fits what this group already buys. Avoid subscriptions at launch, and never lock saved cards. With this audience size, income will be small; treat it as a community product.

### 5.3 Channels

No source measured what drives adoption here; this section is mostly inference.

- **Clubs first.** NRA UK alone lists 670 affiliated clubs. [V, text read] [A1] HPRPC takes up to 24 shooters a month to shoot on ETs at 200-1,000 yd and coaches plotting. [V] [M9] Clubs like that are ideal pilots. [I]
- **Coaches and team plotters.** They teach plotting and ask to see cards. Make sharing a readable card (PDF or image) trivial, so each shared card shows the app. [I]
- **Association and club sites.** Truebore's score cards and a how-to presentation are hosted for free download. [V] [M10] Offer our own free printable sheets, matched to the app, to earn those links. [I]
- **Imperial Meeting (July)** and the DCRA and NRAA championships: concentrated audience, but the app cannot be used live there without permission. Pitch it as the place to put your cards each evening. [I]
- **Forums:** AccurateShooter, OzFclass, UKVarminting all have plot-sheet or plotting-app threads. [V] [W5] [W7] / [S] [W8]
- **Timing:** release and pilot in early spring for northern clubs, before the July meeting. [I]

## 6. Design consequences for the spec

1. Three equal entry modes: live, after-shoot transcription, ET import.
2. Corrected graphs with coaching-standard orientation (elevation inverted, wind R-left / L-right). Test against the W1 worked examples.
3. Per-shot: position required; elevation and wind carry forward; call and note optional.
4. A "bad shot" flag that keeps the score but excludes the shot from group centre and suggested elevation.
5. End-of-shoot prompt: "Save average elevation for next time?" tied to rifle + ammunition + distance.
6. Opening a new card proposes last time's settings.
7. Offline, no account, backup and export (CSV + PDF) in the first release.
8. Printable blank sheets.
9. Per-discipline shot timer (45 s / 60 s) is cheap and timers are allowed by most rules, but a phone used as a timer may still not be used to plot.
10. Android and iOS at equal quality from launch.

## 7. Confidence and gaps

**Strong:** rule texts; taught workflow and graph conventions; NRA UK numbers; ShotMarker CSV layout; end of UK cadet fullbore.

**Weak:**

- Everything about preference for phone vs paper in TR specifically. No Reddit, Stirton, usrifleteams or Long Range Hunting threads on it surfaced.
- Glare, gloves, rain with a phone: no testimony.
- DCRA membership; all US participation totals; NRAA figures after 2021.
- Hexta, Kongsberg, SIUS and Intarso exports from the shooter's side.
- Willingness to pay; adoption drivers.
- US coaching opinion (W3, W4) is over-represented against UK, Canadian and Australian.

**Cheapest ways to close the gaps:** interview 8-10 club shooters, including two who no longer plot and two on ETs; watch three people plot a live shoot and time them; email the three associations about para 309 / 9.16 / 3.10.2; collect real CSVs from ShotMarker and Silver Mountain users.

## Sources

**Rules**
- R1 NRA UK Handbook 2026 (paras 309, 339, 351): https://nra.org.uk/wp-content/uploads/Bible-Main-2026.pdf
- R2 ICFRA TR 2024: https://icfra.com/wp-content/uploads/2025/03/TR_Technical_rules-2024.pdf
- R3 ICFRA F-Class: https://icfra.com/wp-content/uploads/2024/11/FC_Rules_2023-Rev-2.pdf
- R4 NRAA SSR v2.0: https://nraa.com.au/wp-content/uploads/2025/12/SSR-PART-1-7_-All-Chap_v2.0_Jan-26.pdf
- R5 DCRA 2024: https://dcra.ca/wp-content/uploads/2024/07/2024-DCRA-Rulebook.pdf
- R6 CMP Highpower 2026: https://thecmp.org/wp-content/uploads/2026/05/2026-Highpower-Rifle.pdf
- R7 NRA (US) High Power 2026: https://competitions.nra.org/media/10581/2026_high_power_rifle_rules.pdf
- R8 NRA (US) F-Class 2026: https://competitions.nra.org/media/10591/2026-f-class-rulebook.pdf
- R9 NRAA SSR v7.0(b): https://qldrifle.com/wp-content/uploads/2021/06/SSRs-v.-7.0-b-1-4.pdf
- R10 NRA UK competitions 2026: https://nra.org.uk/wp-content/uploads/Bible-competitions-2026.pdf

**Workflow**
- W1 https://ccrs.org.uk/wp-content/uploads/2019/11/2019-Complete-Course-Folder.pdf
- W2 https://serc.org.uk/files/How-to-do-Full-Bore-Plotting-by-Nic-Boyde.pdf
- W3 https://www.ssusa.org/content/expert-forum-score-books/
- W4 https://sw-hearing.com/konrad/thoughts/data_books.html · W5 https://forum.accurateshooter.com/threads/need-f-class-plot-sheets.3901250/
- W6 https://www.snipershide.com/shooting/threads/data-book-app.6959304/ ; https://ukvarminting.com/topic/40762-data-book/ · W7 https://www.ozfclass.com/forum/viewtopic.php?t=9411 · W8 https://ukvarminting.com/topic/42375-plot-o-matic-scoring-strategy/ (open blocked)

**Audience**
- A1 https://nra.org.uk/wp-content/uploads/National-Rifle-Association-Annual-Report-2025.pdf
- A2 https://nra.org.uk/wp-content/uploads/Proceedings-of-Bisley-General-Meeting-July-2026-Signed.pdf
- A3 https://nraa.com.au/wp-content/uploads/2021/10/MemberUpdateNotice52.pdf
- A4 https://nraa.com.au/wp-content/uploads/2020/02/Members-Annual-Update-2018.pdf (open failed)
- A5 https://lobbycanada.gc.ca/app/secure/ocl/lrs/do/vwRg?regId=497377&cno=11860 (open blocked) · A6 https://nra.org.uk/wp-content/uploads/historical/2026/results/Worlds/204.pdf ; https://sabisley.com/wp-content/uploads/2026/08/FTR-F-Class-World-Championships-Final-1000x.pdf
- A7 https://thecmp.org/ceo-update-fall-2025/
- A8 https://static1.squarespace.com/static/667570e3a7522e577cf7cab4/t/68e4d3a0c1b7573a7211066f/1759826848446/National+Small-Bore+Rifle+Association+Group+SOFA+2024+-+signed+Rouse.pdf · A9 https://www.gov.uk/government/statistics/mod-sponsored-cadet-forces-statistics-2026/mod-sponsored-cadet-forces-1-april-2026
- A10 https://www.theoutdoorwire.com/releases/726419af-7174-43bd-8448-9e901f600f44/ ; https://thecmp.org/air/3par-faq/ · A11 https://nra.org.uk/youth-imperial-meeting/

**Electronic targets**
- E1 https://www.nationalshootingcentre.co.uk/ranges/targetry/electronic-targets/ · E2 https://nra.org.uk/wp-content/uploads/NRA-General-Council-Minutes-05-06-2026.pdf (item 2.6)
- E3 https://forum.accurateshooter.com/threads/viewing-shotmarker-strings-later.4006597/ · E4 https://forum.accurateshooter.com/threads/shot-marker-export-targets.4056690/
- E5 https://www.ssusa.org/content/results-2025-nra-national-high-power-long-range-championship/ · E6 https://www.nsrifle.org/tr-ftr
- E7 https://rosevillerc.com/about/what-is-fullbore-target-shooting/ ; https://www.hexsystems.com.au/latest-events/hexta-real-time-shooting-online-take-a-tour/
- E8 https://www.nsw.gov.au/grants-and-funding/safe-shooting-grant-program-ssgp-2025/26-category-1/recipients
- E9 https://forum.accurateshooter.com/threads/electronic-targets-the-end-of-f-class.3919007/ · E10 https://forum.accurateshooter.com/threads/shotmarker-company-update-over-1000-systems-sold-in-1st-year.3976569/
- E11 ShotMarker manual, Apr 2020: https://cdn.shopify.com/s/files/1/0525/7235/6768/files/11_-_ShotMarker_Manual_Apr2020.pdf
- E12 https://www.nscbisley.co.uk/media/2otjpljo/shotmarker-user-guide.pdf
- E13 https://www.silvermountaintargets.com/uploads/1/1/7/5/117527890/solo_users_guide_v2.01.pdf · E14 https://mirror.las.iastate.edu/CRAN/web/packages/shotGroups/vignettes/shotGroups.pdf
- E15 https://docs.kongsbergtargets.com/1472534-export-of-results · E16 https://docs.kongsbergtargets.com/shooterjournal-mpx?kb_language=en_US
- E17 https://github.com/stillriversoftware/chrono_import (test/fixtures/files/third_party/shotmarker/)
- E18 https://github.com/xquizitclaw-creator/GRT-Shotmarker-Importer (docs/superpowers/specs/2026-09-21-shotmarker-import-design.md)
- E19 https://autotrickler.com/pages/jan-2023-update · E20 https://autotrickler.com/pages/downloads

**Market**
- M1 https://apps.apple.com/us/app/sc-plotter/id1496775421 (version date from Apple's lookup API) · M2 https://apps.apple.com/us/app/fullbore/id1021625517 (same)
- M3 https://appadvice.com/app/shotplot/382440117
- M4 https://apps.apple.com/us/app/vbull-club/id6502668121
- M5 https://bulletin.accurateshooter.com/2022/01/free-data-book-app-records-match-practice-scores/
- M6 https://www.rimfirecentral.com/threads/strelok-removed-from-play-store-and-app-store-and-will-be-uninstalled-from-your-phone-if-updated.1303835/ ; https://loaddevelopment.com/the-best-strelok-pro-alternatives/
- M7 https://www.creedmoorsports.com/product/rifle-data-score-book/ · M8 https://fultonsofbisley.com/misc/score-cards-binders
- M9 https://www.hprpc.co.uk/fullbore · M10 https://www.reloading.org.uk/score_card.htm
