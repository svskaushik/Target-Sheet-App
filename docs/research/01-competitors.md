# 01 — Competitive landscape

Researched 2026-12-29. Scope: digital plot sheets, scorebooks, diaries and target analysis tools relevant to fullbore Target Rifle (TR), F-Class and neighbours.

**Evidence tags**
- **[V]** verified: I opened the page, PDF, or store record.
- **[S]** search snippet only: the page itself was not opened, or failed to load.
- **[I]** my inference.

Apple ratings and dates come from Apple's public lookup API (`https://itunes.apple.com/lookup?id=<ID>&country=<cc>`), cited as **API:ID**. Ratings are per country. Google Play data was read from the listing HTML. Most WebFetch reads pass through a summarising model, so check any quote before publishing it externally.

---

## 1. Conclusions

1. **There is a direct, live competitor: SC: Plotter.** iPhone/iPad only, £9.99 one-off, v2.0.1 released 2026-11-07. It covers TR and F-Class, traditional plot and Plot-o-matic, graphs, iCloud sync, CSV and custom targets. It has almost no visible traction (1 US rating; none in GB, CA, AU, NZ, ZA).
2. **I found no maintained Android app that is a TR plot book.** The nearest is High Power Wind Lab (100+ Play downloads), which is a wind-hold tool with plotting attached.
3. **Competition rules restrict using any phone app on the firing point.** This is the largest strategic risk found (§2). ICFRA, DCRA, NRANZ and NRAA texts prohibit it; NRA UK forbids shot/score-recording software unless organisers permit it. US High Power is the notable exception (airplane-mode phones allowed).
4. **So the product cannot rest on "replace the paper on the point in competition".** It must be excellent at (a) practice and club shoots where allowed, (b) fast transcription after the shoot from paper or a monitor, and (c) being the long-term memory of sight settings and wind. [I]
5. **The niche is small, and niche apps die.** ShotPlot, Vbull Club and Creedmoor Data Book are not in the stores I checked; Fullbore has been frozen since 2015. Trust, export and longevity are selling points. [I]

---

## 2. Rules on using a device at the firing point

| Body | What the text says | Effect on a plotting app |
|---|---|---|
| **NRA UK 2026, para 309** | Phones only if communication functions are disabled, "eg by placing in 'flight mode'". Then: "Hardware or software for shot or score recording or assisting with the process of the competition is forbidden, unless issued or explicitly permitted by the competition organisers." [V] [Handbook](https://nra.org.uk/wp-content/uploads/NRA-Handbook-2026-volumes-1-3-the-Bisley-bible-complete.pdf) | Banned in competition unless permitted. Flight mode alone is not enough. |
| **ICFRA TR 2024, T6.10** | "No personal electronic device(s) may be taken to the firing point except timers and electronic earmuffs". Exceptions for organiser-provided or explicitly permitted e-target equipment. [V] [TR rules](https://icfra.com/wp-content/uploads/2025/03/TR_Technical_rules-2024.pdf) | Banned |
| **ICFRA F-Class 2023 rev 2, F6.8** | Same wording. [V] [FC rules](https://icfra.com/wp-content/uploads/2024/11/FC_Rules_2023-Rev-2.pdf) | Banned |
| **DCRA 2024, 9.12 / 9.16 / 14.05** | "Scorebooks or other plotting devices may be used in deliberate fire events", but 9.16 repeats the ICFRA device ban. 14.05(2): where e-targets are not wireless, no communicating device "even if the communication capability has been turned off". [V] [Rulebook](https://dcra.ca/wp-content/uploads/2024/07/2024-DCRA-Rulebook.pdf) | Banned. "Plotting devices" in 9.12 is not a safe loophole. [I] |
| **NRAA SSR v7.3 (July 2023)** | No phone or any device "capable of communicating", even if switched off. Team officials: electronic devices for "scoring or plotting" not allowed if wireless-capable. Exception for wireless e-target scoring, for that purpose only. [V] [Club-hosted copy](https://www.busseltonrifleclub.com.au/uploads/1/0/2/4/102440990/3._nraa_standard_shooting_rules__ssrs_.pdf) | Banned. **Check for a newer edition.** |
| **NRANZ (June 2023)** | ICFRA wording. [V] [Rules](https://mail.nranz.com/assets/Rules/2023-06-19-NRANZ-Rules-2021-edition-June-2023-V1.pdf) | Banned |
| **US NRA High Power 2026, 3.22** | Phones "rendered incapable from communicating ('airplane mode') are permitted on the line and in the pits". [V] [Rulebook](https://competitions.nra.org/media/10581/2026_high_power_rifle_rules.pdf) | **Allowed offline** |
| **US NRA F-Class 2026, 3.22** | No personal devices forward of the Ready Line except listed items; tablets/phones only for scoring e-targets or timing. [V] [Rulebook](https://competitions.nra.org/media/10591/2026-f-class-rulebook.pdf) | Banned |

These are competition rules. I did not establish how clubs treat practice, or how strictly any of this is enforced. **Ask real shooters and range officers.**

**Design consequences [I]**
- Fully offline, with no feature needing a network at the range.
- "Transcribe a finished shoot" should be a first-class, fast flow, not only live entry.
- A printable plot sheet matching the app's layout keeps the user in the system where phones are banned.
- State the rules position plainly in onboarding. Do not market the app as competition-legal.
- An organiser-permission route may exist (NRA UK, ICFRA e-target clauses), but needs a conversation with the bodies.

**Related rules facts**
- NRA UK target dimensions changed on 1 Jan 2025 (Handbook 2026, Appendix V [V], same PDF). GBRT gives the long-range bull as 24" → 585 mm and the aiming mark as 48" → 1120 mm [S] ([GBRT](https://gbrt.org.uk/info/about-the-sport)). **Any ring constants from the older Python source need re-checking.** Faces need a version/effective date so old sessions still score as shot. [I]
- NRA UK para 299: after the second sighter a shooter may count the second, or both, and must declare before another shot is fired. Counting only the first is not offered. [V] (same PDF)

---

## 3. Direct competitors (TR / F-Class plotting)

### SC: Plotter — the one to beat
- **Platform / price:** iPhone and iPad, iOS 17+. £9.99, US$9.99, C$12.99, A$14.99, NZ$19.99, R199.99, one-off; no IAP listed. [V] API:1496775421, [GB listing](https://apps.apple.com/gb/app/sc-plotter/id1496775421)
- **Updates:** first released 2020-11-17; updates to May 2022; then v2 in November 2026 (2.0.1 on 2026-11-07). [V] API, [US listing](https://apps.apple.com/us/app/sc-plotter/id1496775421). No update is listed between those, a gap of about 4.5 years.
- **Ratings:** US 5.0 from 1; GB, CA, AU, NZ, ZA none. No written reviews found. [V] API
- **Features [V]** ([site](https://shootingcompanion.com/), [guide](https://shootingcompanion.com/guide.html)): tap aim point → tap impact → save; toggle traditional / Plot-o-matic; elevation and wind graphs; MOA or mil clicks; group ES (total, H, V); brackets; per-shot notes; unlimited sighters; custom targets; suggests last elevation used on that target; iCloud sync that can be switched off; CSV export.
- **Gaps visible in the public guide:**
  - No Android version found. [V for listing/site]
  - The guide does not describe competition-style sighter conversion. Shots are flagged as sighters and excluded from score. [V: absent from guide]
  - No rifle/barrel/ammunition profiles described. Elevation recall is by target, not rifle + distance + load. [V: absent; I]
  - No PDF or printable sheet, no wind-call vs actual analysis, no cross-session trends described. [V: absent]
  - No dedicated backup beyond iCloud and CSV; no import described. [V: absent]
- **Read:** active again, credible, made by an F-Class shooter as a hobby. Its v2 raises the baseline. **Buy it and use it before freezing the spec** — I judged it only from public pages.

### High Power Wind Lab (Accuracy Software)
- iOS US$12.99, 3.57 from 7 US ratings, v2.0.17 on 2025-11-13. [V] API:1449945790. Android £11.99, 100+ downloads, updated 2026-10-15. [V] [Play](https://play.google.com/store/apps/details?id=com.accuracysoftware.highpowerwindlab_android&hl=en&gl=GB)
- Wind-to-correction visualiser with a TR and F-Class target library (ICFRA added in 2.0.3), custom ammunition, shot plotting, score calculation, record keeping. [V] [US listing](https://apps.apple.com/us/app/high-power-wind-lab/id1449945790)
- **Complaints:** titles include "App Crashes immediately" (2020) and "needs work" (2022); one says "Worked fine for a while, what happened?" [V] same listing
- **Read:** the only maintained cross-platform app in the niche I found. Wind-first, not a scorebook.

### Fullbore (Nuwaste / V. Vyshemirsky)
- iOS. Free, with £14.99 "Unlimited Sessions" IAP. 3.3 from 3 GB ratings. Version 1.0, released 2015-08-27, **never updated**. [V] API:1021625517, [GB listing](https://apps.apple.com/gb/app/fullbore/id1021625517)
- UK and USA fullbore targets, session database, print/email. Only visible review (April 2025): "This app doesn't work." [V] same listing

### Vbull Club (Lee Harman)
- Billed as an e-scorebook for fullbore target, match and F-Class; per-shot windage and elevation; automatic scoring; ICFRA 300–1200 yd; e-target integration "upcoming". £4.99 GB, iPadOS 17+. [S] [listing](https://apps.apple.com/gb/app/vbull-club/id6502668121)
- **Appears withdrawn:** the GB and US pages return 404, and API:6502668121 returns nothing in GB/US/CA/AU/NZ/ZA. [V] Reason unknown.
- **Read:** someone tried nearly this product recently and it is gone. Worth contacting the developer.

### ShotPlot (M. Pridham)
- Paid iOS app, v1.4, 2010; AU/CA/UK TR and F-Class; digital Plot-o-matic. [S] [soft112](https://shotplot-ios.soft112.com/) Absent from the API in GB/US/AU/CA. [V] API:382440117
- A 2012 thread shows unmet Android demand: a UK TR/F-Class shooter would "await some clever devil to write an app for Android system!", then returned to paper. [V] [AccurateShooter forum](https://forum.accurateshooter.com/threads/plotiing-prog-app.3779769/)

### Rifle Target (Enfilade Studios)
- Shooting database with plotting, call and sight settings, tags/filters, and scatter analysis across sessions (e.g. upwind vs downwind). Covers Australian, Bisley, Canadian, ICFRA, Palma, NRA and NSRA disciplines. 30-day trial. v3.1. [V] [site](https://enfiladestudios.com/)
- Platform, price and last update are not stated on the page; probably desktop. [I]
- **Read:** richest analysis model in the niche. Its tag-and-aggregate scatter is worth learning from.

### Creedmoor Data Book
- Free, iOS and Android; plots shots; wind, light and elevation; splits 20-shot strings; sighters. [V] [AccurateShooter 2022](https://bulletin.accurateshooter.com/2022/08/free-creedmoor-data-book-scoring-app-for-android-ios-apple/)
- Google Play showed 4.6 from 15 reviews. [S] [Play](https://play.google.com/store/apps/details?id=com.picom.Creedmoor&hl=fil&gl=US). That page now returns 404 for GB/US requests, and the app did not appear in an Apple search. [V]
- **Read:** even a free, vendor-backed data book appears to have lapsed. It was US High Power, not TR.

---

## 4. Electronic target systems

| System | What matters | Source |
|---|---|---|
| **ShotMarker** | Runs in a browser, no app install. ShotMarker One US$799; bundles from US$1,575. | [S] [Phoenix RC](https://www.phoenixrifleclub.com/2025/04/14/shooting-electronic-targets-with-the-shotmarker-system/), [Autotrickler](https://autotrickler.com/products/shotmarker-one) |
| ShotMarker export | CSV export. A screenshot "does not show all the speeds etc." Shooters are advised to ask the match director for the file. | [V] [forum](https://forum.accurateshooter.com/threads/shot-marker-export-targets.4056690/) |
| ShotMarker ecosystem | Third parties already parse the `.tar` and CSV: GRT importer, reloading-app, E-Target Viewer. | [S] [GRT importer](https://github.com/XquiziT-Arms/GRT-Shotmarker-Importer), [reloading-app](https://github.com/cody0303/reloading-app), [viewer](https://etarget-viewer.bruzilla.com/) |
| **Silver Mountain** | "No app is needed, just your device's browser"; the site calls SOLO "a $1000 system". | [V] [site](https://www.silvermountaintargets.com/) |
| Silver Mountain plot mode | A 2015 guide describes a plot mode recording scope settings per shot as a memory aid. | [S] [V2 guide](http://www.silvermountaintargets.com/uploads/6/3/4/4/63444023/v2_software_reference_guide_1.pdf) |
| **Hexta** | Used for the 2026 Australia Match; spectators followed on phones, via the Hexta site or an enhanced app by Dr Paul Sykes (UK). | [V] [ICFRA report](https://icfra.com/the-australia-ma026-match-report/) |
| **Kongsberg, SIUS** | No relevant shooter-facing companion app surfaced in Apple search. Not researched further. | [V] Apple search API; weak |

**Read [I]:** these systems own shot *position* and *score*. They generally do not know what was dialled, what the shooter saw, or why. That joined record (position + sight setting + wind call) is the opening. Import would remove the plotting chore. ShotMarker CSV/`.tar` is the most tractable first target; Hexta and Silver Mountain export formats are unverified. Beware an unrelated 2026 iOS app also named "ShotMarker" (API:6765859836).

---

## 5. Diaries and target scanners (mostly ISSF / smallbore)

| App | Platform / price | Rating, freshness | Notes |
|---|---|---|---|
| **TargetScan** | iOS £17.99 / US$17.99 one-off | GB 4.74 (384), US 4.75 (349); v8.0.0 2026-10-02 [V] API:448045769 | 230+ faces, diary, PDF/CSV, iCloud backup, no account. **v8 removed old iCloud sync between devices**. [V] [listing](https://apps.apple.com/gb/app/targetscan-pistol-rifle/id448045769) |
| **Shotlog** | iOS + Android; free, Pro £4.99/mo, £29.99/yr | AU 4.5 (2), CA 5 (1); v5.6.0 2026-10-22; Play 5K+ [V] API:1445374487 | Keypad scoring, photo scoring, cloud, email-code sign-in, CSV. Privacy label includes tracking identifiers. [V] [listing](https://apps.apple.com/gb/app/shotlog-shooting-logbook/id1445374487) |
| **Notch** | iOS; free, IAPs £3.99 and £29.99 | GB 4.25 (4), CA 1.0 (1); 2026-12-15 [V] API:6747980153 | On-device ML scoring, ICFRA F-Class face, Apple Watch, no data collected. [V] [listing](https://apps.apple.com/gb/app/notch-target-scoring-tracker/id6747980153) |
| **Shooter: Target Scanner & Log** | iOS + Android; free download | No iOS ratings; Play 100+; Dec 2026 [V] API:6770471321 | Local-only; its help page warns sessions go with a lost phone unless backed up. [S] [help](https://getshooter.app/shooter-app/features/back-up-and-restore) |
| **TargetLog** | Android; free download | Play 1K+; 2026-12-15 [V] [Play](https://play.google.com/store/apps/details?id=net.bclean.targetlog) | ISSF photo scoring |
| **MyShots** | Android; free | 2.3 (732), 100K+; **last updated 2017-03-23** [V] [Play](https://play.google.com/store/apps/details?id=nl.myshots&hl=en&gl=GB) | Drag-and-drop plotting. Reviewer: "Not sure if it is still in active development." |

- **Why TargetScan is loved [V]** ([GB review feed](https://itunes.apple.com/gb/rss/customerreviews/id=448045769/sortBy=mostRecent/json)): it saves time ("hours and hours sticking scores in a spreadsheet which took me minutes"), good records and PDF export. On price: "it is not cheap but I think it is very much worth it."
- **What it is criticised for [V]** (same feed): wrong target selection causing failed scans, missed shots, wanting folders and zoom.
- **Crowding:** Apple search returned many small diary/logbook/scanner apps first released in 2026 with zero or one rating (e.g. API:6763117375, 6755699694, 6762545196, 6775184172). [V] "Generic shooting log" is saturated. [I]

---

## 6. Ballistics, group measurement and match tools

| App | Price | US rating (n), last update [V: API] | Relevance |
|---|---|---|---|
| Hornady Ballistics | Free | 4.76 (44,458), 2026-12-24 · 1183535443 | Free solvers are abundant |
| AB Quantum | Free + paid tiers | 4.75 (3,171), 2026-12-23 · 785619104; Play 4.4 (2,340), 100K+ | Entitlement and data-loss complaints, §9 |
| Strelok Pro (new listing) | Free | 4.15 (68), 2026-12-23 · 6759365438 | Provenance vs the original not verified |
| Kestrel LiNK | Free | 2.85 (66), 2026-10-07 · 1059522399 | Hardware pairing app |
| Ballistic-X | $7.99 | 3.90 (182), 2026-11-14 · 1441335342; Play 3.6 (362) | Group measurement from photos |
| SubMOA / SubMOA Pro | Free / $4.99 | 3.10 (48) / 1.50 (12), both 2022-10-14 · 972446951 / 1079101633 | Stale |
| Range Buddy | Free | 4.84 (19), 2026-11-21 · 1668988325 | This one is practical-shooting drills |
| MantisX | Free, needs sensor | 4.31 (362), 2026-12-18 · 1050791268 | Hardware-led coaching |
| PractiScore Competitor | $9.99 + $1.99/mo or $14.99/yr | 3.24 (97), 2026-11-14 · 1191380081 | Match results; practical disciplines |

- **ScoresR:** no matching app found in Apple search. [V: absent] It may exist under another name.
- **Ballistic-X:** praised for quick measurement ("So nice to quickly measure group and keep track of my data") [V] [Play](https://play.google.com/store/apps/details?id=com.ballisticx.ballisticxapp&hl=en&gl=GB). Criticised over access changes: "This is not what I paid for." [V] [AU reviews](https://apps.apple.com/au/app/ballistic-x/id1441335342?see-all=reviews&platform=iphone)
- **Do not build a ballistic solver to compete here.** [I]

---

## 7. Paper: the real incumbent

| Product | Price | Source |
|---|---|---|
| Creedmoor Rifle Data/Score Book (200/300/600 yd, enlarged overlays, check-off fields) | $11.87 sale, $16.95 list | [V] [Creedmoor](https://www.creedmoorsports.com/rifle-data-score-book) |
| FCP Plot Book (100 spiral pages, F-Class/team) | $30 sale | [V] [F-Class Products](https://fclassproducts.com/fcpplot-book/) |
| Steele Precision sheets: NRA GB, DCRA, ICFRA, HBSA, ISSF; yd and m; TR/MR/F | PDF downloads, no price listed | [V] [Steele](https://steeleengineering.co.uk/scoresheets) |
| GB F-Class sheets | Downloadable | [S] [GBFCA](https://gbfclass.com/plot-sheets/) |
| OC Rifle Club sheets for 2025+ NRA faces | PDF | [S] [OCRC](https://www.ocrifleclub.com/resources/) |
| Alex Henderson Bisley sheets, 300–1200 yd | PDF | [S] [site](http://www.akhenderson.co.uk/score-sheets/bisley/pdf) |

I found no current UK retail price for a bound Bisley scorebook.

**Read [I]:** paper is free or cheap, legal on the point, sunlight-readable and needs no battery. An app wins only on what paper cannot do: add up history, recall a setting instantly, re-plot as if the setting had been right, and never be lost.

---

## 8. Feature matrix

Y = documented; – = not documented on the public pages I read (not proof of absence); ? = unknown. TargetSheet column is the *proposed* position.

| Feature | SC: Plotter | HP Wind Lab | Fullbore | Rifle Target | TargetScan | Shotlog | Paper | **TargetSheet** |
|---|---|---|---|---|---|---|---|---|
| iOS | Y | Y | Y (broken?) | ? | Y | Y | n/a | **Y** |
| Android | – | Y | – | ? | – | Y | n/a | **Y** |
| TR faces (NRA UK / ICFRA / DCRA / NRAA) | Y "many" | Y some | UK, US | Y | – | – | Y | **Y, dated versions** |
| Plot + auto V/5/4/3/2 score | Y | Y | ? | Y | ISSF style | keypad | manual | **Y** |
| Sighters | Y | ? | ? | ? | – | – | manual | **Y** |
| Rule-aware conversion (2nd or both) | – | – | – | – | – | – | manual | **Y** |
| Sight setting per shot | Y | Y | ? | Y | – | – | manual | **Y** |
| Plot-o-matic / corrected plot | Y | – | – | – | – | – | special sheet | **Y** |
| Wind and elevation graphs | Y | Y wind | – | Y stats | – | – | manual | **Y** |
| Zero recall by rifle + distance + load | by target | custom loads | – | – | – | – | look up | **Y** |
| Cross-session analysis | – | – | – | Y | Y scores | Y scores | no | **Y (later)** |
| Fast post-shoot transcription | – | – | – | Y | scan | Y | n/a | **Y** |
| E-target import | – | – | – | – | – | – | n/a | **later** |
| PDF / printable matching sheet | – | – | print/email | ? | PDF | – | Y | **Y** |
| CSV export | Y | – | – | export | Y | Y | no | **Y** |
| No account needed | Y | Y | Y | ? | Y | email sign-in | Y | **Y** |

---

## 9. The gap, table stakes and pricing

### The genuine gap [I]
A **cross-platform, offline-first TR notebook** that joins three things nobody was seen joining: rules-correct scoring (convertible sighters, dated national faces), the dialled setting and wind for every shot, and settings recall by rifle, distance and load. Differentiators, in order:
1. Android and iOS parity, with a file that moves between them.
2. "What did I need last time?" answered in one tap, by rifle/distance/load.
3. A transcription flow quick enough to do straight after leaving the point.
4. Correct sighter conversion and correct *current* faces for each association.
5. Later: ShotMarker import, then wind-call vs actual analysis across sessions.

Plotting on its own is **not** a gap on iOS any more.

### Table stakes
- Auto scoring with V count; undo and edit any shot; sighters.
- Traditional and Plot-o-matic views; elevation and wind graphs.
- ¼ and ⅛ MOA clicks, plus mil for F-Class; yards and metres.
- Precise placement by finger (zoom, offset cursor or nudge). One SubMOA user complained the cursor does not line up. [S] [SnipersHide](https://www.snipershide.com/shooting/threads/app-to-measure-group-size.6890901/)
- Fully offline; no account; backup and restore; CSV and PDF export.
- Last-setting recall; custom targets; dark mode; tablet layout.

### Pricing patterns
| Pattern | Examples (sources above) |
|---|---|
| One-off, £10–18 | SC: Plotter £9.99, High Power Wind Lab $12.99, TargetScan £17.99 |
| Free with one unlock | Fullbore £14.99 |
| Subscription | Shotlog £29.99/yr, PractiScore Competitor $14.99/yr on top of $9.99 |
| Free, subsidised by hardware or brand | Hornady, MantisX, Creedmoor |

**Recommendation [I]:** free download with a real free tier, and a one-off unlock around £10–15. The one-off apps here are accepted (TargetScan, 384 GB ratings at 4.74), while subscriptions on top of a purchase draw anger. Never lock existing data or export behind payment. Reserve recurring fees for things with recurring cost, such as future sync or club features. Expect modest revenue: SC: Plotter's single US rating suggests a small market, although ratings are a poor proxy for sales.

### Cautionary tales
| Lesson | Evidence |
|---|---|
| **Abandonment is normal here** | Fullbore frozen at 1.0 since 2015, still selling an IAP [V]; Vbull Club, ShotPlot and Creedmoor Data Book gone from stores checked [V]; MyShots untouched since 2017 with 100K+ downloads [V] |
| **Updates that lose data** | AB Quantum: forum users report saved data deleted by an update [S] ([AR15.com](https://www.ar15.com/forums/t_16_7/13754_Applied-Ballistics-Quantum-is-garbage.html)). Test migrations against real old databases. |
| **Repricing existing buyers** | AB Quantum: "since the AB Quantum rollout I have lost many features. I purchased AB in Dec. 2014 for $29.99." [V] [Play](https://play.google.com/store/apps/details?id=com.appliedballisticsllc.appliedballistics&hl=en&gl=GB). |
| **Sync is easy to promise, hard to keep** | TargetScan 8 removed device sync pending a rewrite [V]; SubMOA Pro: "reloaded cloud support which does not work" [V] ([listing](https://apps.apple.com/us/app/submoa-pro/id1079101633)) |
| **Local-only with no backup** | Shooter's own help page warns of loss with the phone [S] |
| **Platform dependency** | Strelok Pro was removed from Google Play and the Samsung store after its developer was sanctioned [V] ([developer page](https://www.strelokpro.online/StrelokPro/android/default.asp)). Users need a file they own. |
| **Broken basics kill trust** | High Power Wind Lab launch crash; Fullbore "doesn't work" [V] |
| **Redesigns that remove density** | PractiScore 2025: "a significant amount of screen space is wasted to completely blank areas." [V] ([listing](https://apps.apple.com/us/app/practiscore-competitor/id1191380081)) |

I found no strong evidence of anger about *forced accounts* specifically, beyond one snippet about Ballistic-X registration. Avoiding accounts is sensible because of range connectivity and trust, not because reviews prove it.

---

## 10. Not found, weak, or to verify

- **Practice use and enforcement of device rules:** unknown. This matters most. Interview shooters at Bisley, Connaught and an NRAA club.
- **Current NRAA rules:** only a July 2023 copy, hosted by a club, was read.
- **SC: Plotter hands-on:** not tested. "Not documented" items may exist.
- **Market size:** no download or sales numbers found for any TR app except coarse Play bands.
- **Vbull Club:** features known only from snippets; reason for withdrawal unknown.
- **Reddit, Facebook groups and Stickledown/UKV forums:** not reviewed (UKVarminting and SnipersHide blocked reading), so community sentiment here is thin.
- **ShotMarker, Hexta, Silver Mountain export formats:** need real sample files.
- **Store coverage:** Apple ratings outside US/GB/CA/AU/NZ/ZA and most review texts were not retrievable.
