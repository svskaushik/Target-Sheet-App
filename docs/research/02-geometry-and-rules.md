# 02 — Target geometry and scoring rules (primary-source audit)

Researched 2026-12-29. Tags: **[verified primary]** = read in the governing body's own rulebook; **[secondary]** = third party; **[unresolved]** = not settled. "pdf p." = page index of the PDF file, not the printed page number.

## 0. Bottom line

1. **"Python source wins" is wrong.** Every ring of every NRA UK face in the repo is wrong, and no published NRA table we read (2024, 2025 or 2026 edition) contains those numbers.
2. **The repo's "DCRA" faces are ICFRA faces**, and the yard versions use the wrong ones: 300y uses the 300 m face, 500y and 500m use the 600 m face, and 700y uses the long-range face. DCRA's own published faces are a separate set of dimensions.
3. **The recovered build is right wherever it can be checked.** All 93 published figures (31 faces x V, 5 and outer) equal the official diameter converted to MOA, at the precision printed. It gives no inner (4) or magpie (3) values, no aiming marks and no gauging rule, so those remain unverified. Seed from the rulebook, not from the build.
4. **The gauging rule is wrong under every body examined.** `d <= ringRadius` ignores the bullet. TR and F-Class under ICFRA, NRA UK, DCRA and NRAA gauge every calibre at 0.308 in, so the test is `d <= D/2 + 3.91 mm`.
5. **ISSF air rifle rings are shifted by one**: the repo's "10" is the official 9 ring.
6. **Phones are banned or restricted on the firing point in competition by every body examined.** ICFRA, DCRA, NRAA and NRANZ ban personal electronic devices from the firing point by default. See section 5.

## 1. Sources

| Key | Document | URL |
|---|---|---|
| ICFRA-TR | TR Technical Rules 2024. Linked from icfra.com's rules page; its cover still reads "approved by Council on xx/xx/2024" | https://icfra.com/wp-content/uploads/2025/03/TR_Technical_rules-2024.pdf |
| ICFRA-F | F-Class Rules 2023 Rev 2 (1 June 2024) | https://icfra.com/wp-content/uploads/2024/11/FC_Rules_2023-Rev-2.pdf |
| ICFRA-LRWC | TR Long Range World Championship conditions 2024 | https://icfra.com/wp-content/uploads/2025/03/LRWC_Conditions_2024.pdf |
| NRA-UK | NRA Handbook 2026, effective 3 April 2026 | https://nra.org.uk/wp-content/uploads/Bible-Main-2026.pdf |
| NRA-UK-3VOL | Same handbook, volumes 1-3 with match programme | https://nra.org.uk/wp-content/uploads/NRA-Handbook-2026-volumes-1-3-the-Bisley-bible-complete.pdf |
| NRA-UK-2024 | 2024 edition (superseded dimensions) | https://nra.org.uk/wp-content/uploads/Bible-Main-2024.pdf |
| DCRA | Fullbore Rules 2024; newest edition linked from dcra.ca/rules | https://dcra.ca/wp-content/uploads/2024/07/2024-DCRA-Rulebook.pdf |
| DCRA-CFRC25 | 2025 CFRC programme | https://dcra.ca/wp-content/uploads/2025/08/CFRC-Program-Book-2025.pdf |
| NRAA | SSR V2.0, 1 Jan 2026 | https://nraa.com.au/wp-content/uploads/2025/12/SSR-PART-1-7_-All-Chap_v2.0_Jan-26.pdf |
| US-HP | US NRA High Power Rules 2026 | https://competitions.nra.org/media/10581/2026_high_power_rifle_rules.pdf |
| US-F | US NRA F-Class Rules 2026 | https://competitions.nra.org/media/10591/2026-f-class-rulebook.pdf |
| ISSF | Rule Book, effective 1 July 2026. Copy hosted by the Polish federation | https://www.pzss.org.pl/assets/files/dokumenty/przepisy/kolegium-sedziow/issf/issf-2026/issf-rule-book-2026-edition-2025-second-print-07-2026-effective-1-july-2026.pdf |
| ISSF-PAPER | Rules for Paper Target Scoring (2022 edition) | https://backoffice.issf-sports.org/getfile.aspx?mod=docf&pane=1&inst=31&iist=29&file=ISSF-Rules-for-Paper-Target-Scoring.pdf |
| NRANZ | NZ Technical Rules, June 2023 | https://www.nranz.org.nz/assets/Rules/2023-06-19-NRANZ-Rules-2021-edition-June-2023-V1.pdf |

Tables were extracted from the PDF text layer and column alignment was cross-checked with a second extraction mode. The NRA UK rows were also checked against the MOA values the handbook prints beside each diameter. No page was inspected as an image.

## 2. Verdict: repo vs recovered build vs official

Cell format: **repo diameter mm / recovered build MOA diameter + check / official diameter mm (bold)**. "ok" means the official diameter, converted to true MOA, rounds to exactly the build's figure. "–" means the build gives no value for that ring. "Repo wrong on" lists rings more than 1 mm out in diameter. All values are DIAMETERS; the repo stores inch radii, so repo diameter = 2 x 25.4 x radius.

**NRA UK 2026 Appendix V (repo `*-nra`)**

| Dist | V | 5 | 4 | 3 | 2 | Repo wrong on |
|---|---|---|---|---|---|---|
| 300y | 51 / 0.98′ ok / **78** | 152 / 1.63′ ok / **130** | 305 / – / **260** | 610 / – / **390** | 1118 / 7.0′ ok / **560** | V, 5, 4, 3, 2 |
| 500y | 127 / 1.13′ ok / **150** | 381 / 1.88′ ok / **250** | 762 / – / **660** | 1219 / – / **990** | 1829 / 9.9′ ok / **1320** | V, 5, 4, 3, 2 |
| 600y | 127 / 1.2′ ok / **192** | 381 / 2.01′ ok / **320** | 762 / – / **660** | 1219 / – / **990** | 1829 / 8.3′ ok / **1320** | V, 5, 4, 3, 2 |
| 700y | 127 / – / **351** | 381 / – / **585** | 762 / – / **1120** | 1219 / – / **1830** | 1829 / – / **2440** | V, 5, 4, 3, 2 |
| 800y | 127 / 1.65′ ok / **351** | 381 / 2.75′ ok / **585** | 762 / – / **1120** | 1219 / – / **1830** | 1829 / 11.5′ ok / **2440** | V, 5, 4, 3, 2 |
| 900y | 127 / 1.47′ ok / **351** | 381 / 2.44′ ok / **585** | 762 / – / **1120** | 1219 / – / **1830** | 1829 / 10.2′ ok / **2440** | V, 5, 4, 3, 2 |
| 1000y | 127 / 1.32′ ok / **351** | 381 / 2.2′ ok / **585** | 762 / – / **1120** | 1219 / – / **1830** | 1829 / 9.2′ ok / **2440** | V, 5, 4, 3, 2 |

**ICFRA TR 2024 Annex T/D, yards (repo `*-dcra` yard faces, labelled "DCRA (ICFRA)")**

| Dist | V | 5 | 4 | 3 | 2 | Repo wrong on |
|---|---|---|---|---|---|---|
| 300y | 70 / 0.81′ ok / **65** | 140 / 1.63′ ok / **130** | 280 / – / **260** | 420 / – / **390** | 600 / 7.0′ ok / **560** | V, 5, 4, 3, 2 |
| 500y | 160 / 0.98′ ok / **130** | 320 / 1.95′ ok / **260** | 660 / – / **600** | 1000 / – / **915** | 1320 / 9.9′ ok / **1320** | V, 5, 4, 3 |
| 600y | 160 / 0.91′ ok / **145** | 320 / 1.82′ ok / **290** | 660 / – / **600** | 1000 / – / **915** | 1320 / 8.3′ ok / **1320** | V, 5, 4, 3 |
| 700y | 255 / 0.86′ ok / **160** | 510 / 1.72′ ok / **320** | 815 / – / **660** | 1120 / – / **1000** | 1830 / 7.1′ ok / **1320** | V, 5, 4, 3, 2 |
| 800y | 255 / 1.2′ ok / **255** | 510 / 2.4′ ok / **510** | 815 / – / **815** | 1120 / – / **1120** | 1830 / 8.6′ ok / **1830** | none |
| 900y | 255 / 1.07′ ok / **255** | 510 / 2.13′ ok / **510** | 815 / – / **815** | 1120 / – / **1120** | 1830 / 7.6′ ok / **1830** | none |
| 1000y | 255 / 0.96′ ok / **255** | 510 / 1.92′ ok / **510** | 815 / – / **815** | 1120 / – / **1120** | 1830 / 6.9′ ok / **1830** | none |

**ICFRA TR 2024 Annex T/D, metres (repo `*-dcra` metric faces, "DCRA (ICFRA metric)")**

| Dist | V | 5 | 4 | 3 | 2 | Repo wrong on |
|---|---|---|---|---|---|---|
| 300m | 70 / 0.8′ ok / **70** | 140 / 1.6′ ok / **140** | 280 / – / **280** | 420 / – / **420** | 600 / 6.9′ ok / **600** | none |
| 500m | 160 / 1.0′ ok / **145** | 320 / 1.99′ ok / **290** | 660 / – / **660** | 1000 / – / **1000** | 1320 / 9.1′ ok / **1320** | V, 5 |
| 600m | 160 / 0.92′ ok / **160** | 320 / 1.83′ ok / **320** | 660 / – / **660** | 1000 / – / **1000** | 1320 / 7.6′ ok / **1320** | none |
| 700m | 255 / 1.25′ ok / **255** | 510 / 2.5′ ok / **510** | 815 / – / **815** | 1120 / – / **1120** | 1830 / 9.0′ ok / **1830** | none |
| 800m | 255 / 1.1′ ok / **255** | 510 / 2.19′ ok / **510** | 815 / – / **815** | 1120 / – / **1120** | 1830 / 7.9′ ok / **1830** | none |
| 900m | 255 / 0.97′ ok / **255** | 510 / 1.95′ ok / **510** | 815 / – / **815** | 1120 / – / **1120** | 1830 / 7.0′ ok / **1830** | none |

**DCRA 2024 rule 3.01 Table A, yards (same repo faces)**

| Dist | V | 5 | 4 | 3 | 2 | Repo wrong on |
|---|---|---|---|---|---|---|
| 300y | 70 / 0.88′ ok / **69.85** | 140 / 1.75′ ok / **139.7** | 280 / – / **279.4** | 420 / – / **419.1** | 600 / 7.0′ ok / **558.8** | 2 |
| 500y | 160 / 1.0′ ok / **133.35** | 320 / 2.01′ ok / **266.7** | 660 / – / **660.4** | 1000 / – / **990.6** | 1320 / 9.9′ ok / **1320.8** | V, 5, 3 |
| 600y | 160 / 1.03′ ok / **165.1** | 320 / 2.07′ ok / **330.2** | 660 / – / **660.4** | 1000 / – / **990.6** | 1320 / 8.3′ ok / **1320.8** | V, 5, 3 |
| 800y | 255 / 1.43′ ok / **304.8** | 510 / 2.86′ ok / **609.6** | 815 / – / **1219.2** | 1120 / – / **1828.8** | 1830 / 11.5′ ok / **2438.4** | V, 5, 4, 3, 2 |
| 900y | 255 / 1.27′ ok / **304.8** | 510 / 2.55′ ok / **609.6** | 815 / – / **1219.2** | 1120 / – / **1828.8** | 1830 / 10.2′ ok / **2438.4** | V, 5, 4, 3, 2 |
| 1000y | 255 / 1.15′ ok / **304.8** | 510 / 2.29′ ok / **609.6** | 815 / – / **1219.2** | 1120 / – / **1828.8** | 1830 / 9.2′ ok / **2438.4** | V, 5, 4, 3, 2 |

**DCRA 2024 rule 3.01 Table B, metres (same repo faces)**

| Dist | V | 5 | 4 | 3 | 2 | Repo wrong on |
|---|---|---|---|---|---|---|
| 300m | 70 / 0.91′ ok / **79.38** | 140 / 1.82′ ok / **158.75** | 280 / – / **285.75** | 420 / – / **419.1** | 600 / 6.4′ ok / **558.8** | V, 5, 4, 2 |
| 500m | 160 / 1.03′ ok / **149.22** | 320 / 2.05′ ok / **298.45** | 660 / – / **660.4** | 1000 / – / **990.6** | 1320 / 9.1′ ok / **1320.8** | V, 5, 3 |
| 600m | 160 / 1.06′ ok / **184.15** | 320 / 2.11′ ok / **368.3** | 660 / – / **660.4** | 1000 / – / **990.6** | 1320 / 7.6′ ok / **1320.8** | V, 5, 3 |
| 700m | 255 / 1.5′ ok / **304.8** | 510 / 2.99′ ok / **609.6** | 815 / – / **1219.2** | 1120 / – / **1828.8** | 1830 / 12.0′ ok / **2438.4** | V, 5, 4, 3, 2 |
| 800m | 255 / 1.31′ ok / **304.8** | 510 / 2.62′ ok / **609.6** | 815 / – / **1219.2** | 1120 / – / **1828.8** | 1830 / 10.5′ ok / **2438.4** | V, 5, 4, 3, 2 |
| 900m | 255 / 1.16′ ok / **304.8** | 510 / 2.33′ ok / **609.6** | 815 / – / **1219.2** | 1120 / – / **1828.8** | 1830 / 9.3′ ok / **2438.4** | V, 5, 4, 3, 2 |

Notes:

- **Repo NRA faces.** The code cites "NRA Figure 11 / Figure 12". In NRA-UK Appendix V, Figures 11 and 12 are Service figure targets, not TR bullseyes. The numbers' origin is unknown. At 500y the repo's 5 ring is 381 mm against 250 mm, so it over-scores; at 1000y it is 381 mm against 585 mm, so it under-scores.
- **NRA UK 700y.** Appendix V has a "Long Range" column but does not define where long range starts, and 700y is not mentioned. The 700y row above assumes the long-range face. **[unresolved]** The recovered build omits 700y.
- **DCRA 700y.** Table A long range is "800 yards and more" (note 1) and there is no 700y column. **DCRA 1000m:** Table B long range is 700-900 m only (note 1). ICFRA long range is "700m - 1000 yds". The repo's `1000m-dcra` face therefore has no rulebook basis found.
- **Which set does Canada shoot?** Both. DCRA rule 3.01 Tables A/B are the default; note 8 permits the ICFRA system for TR events with prior notification at the CFRC, and at provincial discretion. The 2025 CFRC programme (pdf p.6) states "ICFRA targets will be used at all ranges." **[verified primary]** A "DCRA" label alone is ambiguous: ship both and let the user choose.
- **Recovered build.** Its NRA figures are the post-1 January 2025 set. The pre-2025 500y bull (10.2 in) would print about 1.95, not 1.88.

### 2.1 ROADMAP section 15

| ROADMAP claim | Verdict |
|---|---|
| NRA 300y 78/130/260/390/560 | Numbers correct, but its header calls them "5/4/3/2/scoring edge". They are **V/5/4/3/2**. |
| NRA 500y 156/260/..., 600y 198.1/330.2/..., long range 365.8/609.6/... | **Superseded.** This is the pre-2025 set (NRA-UK-2024 Appendix V, in inches). |
| NRA V = 0.6 x bull | Correct (351/585, 192/320, 150/250, 78/130). |
| ICFRA rows labelled V/5/4/3/2, e.g. 300m 35/70/140/280/420 | **Shifted by one ring.** The first value is the F-Class V ("super V"). Read as super-V/V/5/4/3 the numbers match TR (long range within 1 mm). The TR outer (2) is missing. |
| "Proposed" NRA 300y 75/125/250/375/560 | Not adopted: the 2025 and 2026 editions keep 78/130. |
| ISSF: 10 ring 0.5, 9 ring 5.5, total 45.5 | Correct. |

PLAN.md section 3 therefore resolved the NRA rows the wrong way. It was right that the 300 m ICFRA outer is 600 mm.

### 2.2 ISSF 10 m air rifle

ISSF rule 6.3.4.3 (pdf p.197) **[verified primary]**

| Ring | Official diameter mm | Repo diameter mm | Verdict |
|---|---|---|---|
| 10 | 0.5 | 5.5 | wrong, this is the 9 ring |
| 9 | 5.5 | 10.5 | wrong by one ring |
| 8 | 10.5 | 15.5 | wrong by one ring |
| 7 | 15.5 | 20.5 | wrong by one ring |
| 6 | 20.5 | 25.5 | wrong by one ring |
| 5 | 25.5 | 30.5 | wrong by one ring |
| 4 | 30.5 | 35.5 | wrong by one ring |
| 3 | 35.5 | 40.5 | wrong by one ring |
| 2 | 40.5 | 45.5 | wrong by one ring |
| 1 | 45.5 | absent | missing |

Black: 30.5 mm (rings 4 to 9). Because the repo also omits the pellet, the errors nearly cancel. With a 4.5 mm pellet a hit scores ring D when `d <= D/2 + 2.25`, giving effective centre radii of 2.5 (10), 5.0 (9), ... 25.0 mm (1). The repo uses 2.75, 5.25, ... 22.75 mm, so it is 0.25 mm generous per ring and calls every shot between 22.75 and 25.0 mm a miss.

- `10.9 - floor(d/0.25) x 0.1` agrees with "divide one full ring into ten" (6.3.3.1) within the 10. The clamp to 10.0 then wrongly awards 10.0 for 2.5 < d <= 2.75 mm, where the value is 9.9.
- Decimals apply to every ring (6.3.3.1), but the repo returns decimals only for tens.
- The repo's "X" at 10.9 is not the ISSF inner ten. That is a separate gauge test: an Air Pistol outward gauge must not extend beyond the 7 ring (ISSF-PAPER 1.4.5).

## 3. Scoring rules

### 3.1 Line touch and calibre

| Body | Rule | Gauge |
|---|---|---|
| ICFRA TR | T12.9: a touch gets the higher value; "irrespective of the calibre in use" (pdf p.19) | 7.82 mm (0.308 in) |
| ICFRA F | F12.7 (pdf p.17), same wording | 7.82 mm |
| ICFRA electronic | TR D5.1 (pdf p.38), F B4.1: targets "must be set to employ a bullet diameter of 7.82mm" | 7.82 mm |
| NRA UK | Paras 306, 311 (pdf pp.81, 83) | .308 in / 7.82 mm |
| DCRA, hand-marked | 3.02(4) (pdf p.17), 3.07(4)(a) | "0.308"/7.62mm". The two figures disagree; 0.308 in is 7.82 mm |
| DCRA, electronic | Rule 14 Annex B (pdf p.124): set to "the bullet diameter currently being used by the competitor" | **Actual calibre** |
| NRAA | Chapter 5, butts marking (pdf p.49) | 7.82 mm, irrespective of cartridge |
| US NRA HP / F | 14.3 (pdf p.52 / p.40): by the diameter of the bullet fired; touching the *outside* of the ring gets the higher value | Actual calibre: .224 / .243 / .264 / .284 / .308 |
| ISSF | ISSF-PAPER 5.2: touching the outside edge of the ring | 4.5 mm air rifle |

All **[verified primary]**.

**Is the app's `d <= ringRadius` right? No, for either target type.**

- Correct geometry: `d <= ringDiameter/2 + gaugeDiameter/2`, with the gauge diameter a property of rule set and target type. For ICFRA, NRA UK and NRAA the allowance is **3.91 mm** on every ring, including V. On the ICFRA 300y V (radius 32.5 mm) that is 12% more radius.
- **Hand-marked targets:** computed scores are only estimates. The shooter plots a spotting disc through a scope, with placement error that can exceed 3.91 mm. The official score is the value *signalled* from the butts; a disc that unmistakably disagrees is referred to the RO (ICFRA T10.3, NRA UK 316). **The app must store the signalled value separately from the plotted position, let it override geometry, and never silently rescore it.**
- **Electronic targets:** the system applies the gauge and reports a value. Import or enter that value. If only x,y is available, use the event's gauge setting.
- The override must also cover: out-of-turn shots (one point deducted, a V or bull scored as an inner: ICFRA T11.3), wrong target (miss: T11.2), two discs (higher value: T12.14), and the 1-point hit.
- **[unresolved]** Whether TR ring diameters are measured to the outer edge of the line. ICFRA-F B2.1 says "to the outer edge of the scoring line" and US-HP 14.3 uses the outside of the ring, but ICFRA-TR, NRA UK and DCRA do not say. Printed line widths are 4 to 12 mm in NRAA Appendix C, so this matters as much as the gauge does. Recommended assumption: outer edge.

### 3.2 The missing 1-point "Hit"

All fullbore bodies above score 1 for a hit on the target outside the outer ring. The repo has no such zone and returns a miss (0).

| Body | Hit zone |
|---|---|
| ICFRA TR | Rest of target. Frames (height x width): 1.2 x 1.2 m at 300; 1.8 x 1.8 m from 400m to 700y; 1.8 x 2.4 m long range. 25 mm non-scoring edge on wooden-framed targets (D1.2, D4) |
| NRA UK TR | 900w x 920h at 200-400y; 1778w x 1524h at 500/600y; 2997w x 1778h long range (mm). The column grouping is inferred from the layout; check before coding |
| NRA UK F | Circular hit ring, see 6.3 |
| DCRA | Rest of target less a 1 in border: 4x4 ft to 300, 6x6 ft at 400-600, long range 8 ft wide x 6 ft high |

### 3.3 V, X and F-Class ladders

| System | Ladder, centre outwards | Source |
|---|---|---|
| TR, all bodies | V (5, counted), 5, 4, 3, 2, 1. Written `48.4`; 50.7 beats 50.6 beats 49.9 | ICFRA T10.7, T20.2; NRA UK 507 |
| ICFRA F | V (5, half the TR V), 5 (= TR V ring), 4, 3, 2, 1 | F Annex B2/B3 |
| Shared TR/F target | "Supervee" ignored for TR; counts 5.1 for F | ICFRA TR D3.1 |
| NRA UK F | V, 5, 4, 3, 2, 1 on **its own ring set**, not ICFRA's below long range | Appendix V |
| DCRA F | TR V becomes the bull (5), a half-size V is added, other rings drop one. The ICFRA system may be used at the CFRC | 3.01 note 7 |
| NRAA F | X = 6.1 (super V), 6 (= TR V ring), 5, 4, 3, 2, 1. Max 60.10 for ten shots | 5.1.5; Appendix C 9-10 |
| US NRA HP | X, 10, 9, 8, 7, 6, 5 | 4.x |
| US NRA F | New half-size X; old X becomes 10, old 10 becomes 9, etc. | F 4 note |

**The F-Class ladder is not universal:** the same shot is 5.1 under ICFRA, 6.1 in Australia and 10-X in the US. NRAA F Standard is a domestic discipline (chapter 10). The target table applies the V/6 and X values to F-Class without separating F Standard, and whether F Standard scores the X is **[unresolved]**.

HPS means highest possible score, e.g. 50 for ten shots. NRA UK crosses are awarded on ordinary bulls (310a) for ten or more shots (886), so V count is irrelevant to an HPS.

### 3.4 Sighters and conversion

| Body | Rule |
|---|---|
| ICFRA | Standard is two convertible sighters at every distance (T9). Count the second, or both; never the first alone. Declare **before any further shot**; silence means not converted. If conditions specify one sighter, that one may be converted. Extra sighters are non-convertible. |
| NRA UK | 299, same options. A single team sighter may be converted (299b). Surplus shots after conversion do not score (299d). An extra non-convertible sighter is allowed after a move of target or 10 minutes' delay (298). |
| DCRA | 11.12-11.13: two **non-compulsory** sighters. Convert both or the second only. Interruption of 5 minutes or more gives one non-convertible sighter. |
| NRAA | 3.11: as ICFRA, but a break of more than 5 minutes after the *first* sighter allows a further two convertible sighters. 3.12: one non-convertible sighter after a 5 minute interruption. |
| US NRA | 9.2: conversion only where the programme allows; keep the second, or both. Unlimited sighters may be allowed in 20-shot 600/1000y matches and the 800y stage of the Palma course. |

The repo's none / B / A+B model is correct for the two-sighter case. **Gaps:** it forces exactly two sighters (some matches have none or one, and DCRA's are optional), has no extra or repeated non-convertible sighter, and supports only 10 or 15 shots.

### 3.5 Match lengths

| Body | Lengths | Source |
|---|---|---|
| NRA UK | 2+7, 2+10, 2+15, 2+20; also 1+7, 1+10, 1+15 and matches with no sighters | NRA-UK-3VOL, e.g. pdf pp.258, 205, 171, 191, 288, 277 |
| ICFRA | 2+15 at 800/900/1000y or 700/800/900m | ICFRA-LRWC L5.1 |
| DCRA | 2+7, 2+10, 2+15 | DCRA-CFRC25, daily schedule pdf p.6 and match conditions |
| NRAA | 7, 10, 15 or 20, with two sighters (one permissible) | 7.11.1 |
| US NRA | 10 or 20; Palma 15 at each of 800/900/1000y; Bisley-style 2+15 and 2+20 | 7.18; US-F 7.23 |

### 3.6 Ties

- **ICFRA** T20.4-T20.6 and **NRAA** 3.20: tie shoot of two convertible sighters plus five, then sudden death. Otherwise count out by: stage (last first); distance totals (longest first); each shot at the longest distance in reverse order; then the next longest. V beats 5.
- **NRA UK** 507a: stage; distance totals; then *individual shoot scores*, longest distance first and latest shoot first; then shots from the last at the longest distance.
- **DCRA** 16.03, 16.06: stage or distance totals, then shots in reverse from the longest distance. **Teams differ** (16.04): distance totals, fewest misses, fewest hits, fewest outers, fewest magpies, then aggregate of members' shots in order from the last.

Countback must be a per-body strategy. It needs shot order, V flags and stage or shoot order stored.

### 3.7 Register keeping

- Converted sighters are struck through diagonally and transferred to the first scoring boxes. Boxes left blank or marked "C" score zero (ICFRA T10.4, NRA UK 342, DCRA 11.13).
- The keeper calls target or name, shot number, zone and value; records total and V count; checks the rifle is clear; signs. The competitor initials (ICFRA T10, NRA UK 342-343).
- No erasures. Strike out, rewrite and initial; the RO verifies (ICFRA T10, NRA UK 348-349). An undo that destroys history is incompatible with a register.
- Objections must be made on the firing point at the time (NRA UK 347).
- With electronic targets a **manual record is still required**. It has primacy at NRA UK (340), DCRA and NRAA. ICFRA is the exception: where the system compiles scores and aggregates online, the monitor score takes precedence (T10.12).
- NRAA: "Scorers are forbidden from using personal electronic devices when performing scoring duties" (chapter 5.1 and 5.3.11.1). A digital register app is ruled out there.

## 4. MOA and sight conventions

| Quantity | mm per MOA |
|---|---|
| True MOA, 100 m | 29.0888 |
| Repo, 100 m | 29.0832 |
| True MOA, 100 yd | 26.5988 |
| Repo, 100 yd | 26.5938 |

- The repo is 0.019% low, from the rounded 1.047 in and 1.09361. That is about 0.05 mm per MOA at 1000y: **harmless**. The cleaner form is `rangeMetres x 1000 x tan(1/60 deg)` with 1 yd = 0.9144 m exactly.
- **True MOA is the correct convention.** NRA-UK Appendix V prints each ring's apparent size, and its figures match true MOA (1120 mm at 1000y = 4.21), not 1 in per 100 yd, which would give 4.41. **[verified primary, by calculation]**
- No rule was found prescribing sight click value, so it is equipment, not rules. 1/4 MOA is commonly reported: a TargetTalk post says it of the RPA Trakker "from memory" (https://www.targettalk.org/viewtopic.php?t=58564) **[secondary]**. Other values exist. The hard-coded 0.25 snap should be a per-rifle setting, default 1/4. Manufacturer figures for RPA, Centra and others: **[unresolved]**.
- No rule was found fixing wind notation (L/R, zero or sign). **[unresolved]** Treat as a display preference.

## 5. Phones and electronic devices on the firing point

| Body | In a match, may a competitor plot on their own phone or tablet? | Rule |
|---|---|---|
| **ICFRA TR and F** | **No by default.** "No personal electronic device(s) may be taken to the firing point except timers and electronic earmuffs." Exception: devices explicitly permitted by organisers for electronic targetry or spectator systems, with screens open to inspection. Switching such a device to communication mode on the firing point is an infringement. | TR T6.10 (pdf p.11), D5.2.7 (pdf p.39); F (pdf p.10), B4.2.7 |
| **DCRA** | **No by default**, same text. Where the electronic target system does not rely on wireless, any device capable of communicating is banned **even with communication turned off**. Where it does, devices may be used only for scoring, check scoring and administering the target system. | 9.16 (pdf p.64); 14.05 (pdf p.98) |
| **NRAA** | **No by default**, same text. Scorers are separately banned from using personal devices. | 3.10.2 (pdf p.26); 5.1 (pdf p.45); 5.3.11.1 (pdf p.47) |
| **NRA UK** | **Not without organiser permission.** Phones may be on the point with communications disabled, e.g. flight mode, but "Hardware or software for shot or score recording or assisting with the process of the competition is forbidden, unless issued or explicitly permitted by the competition organisers." | Para 309 (pdf p.82) |
| **NRANZ** | No by default, ICFRA text. | T6.10 (pdf p.11) |
| **US NRA High Power** | **Phones allowed in airplane mode.** The rule does not mention plotting apps. | 3.22(c) (pdf pp.17-18) |
| **US NRA F-Class** | **No**, except devices used exclusively for scoring electronic targets or timing, in airplane mode. | 3.22 (pdf p.16) |
| **ISSF** | **No.** Phones are not permitted on the field of play. | 6.7.4.4 (pdf p.233), 6.11.8 f |
| **South Africa (SABU)** | No by default, ICFRA text. 2020 appendix, currency not checked. | ET3.10, https://sabisley.com/wp-content/uploads/2020/10/SABU-Rulebook-Appendix-L-Electronic-Targets.pdf |

All **[verified primary]** except as marked. These are competition rules; none was found banning phones in private practice, but range orders were only checked for Bisley (NSC Range Regulations v1.0/2026, no phone clause found).

**Coaching.** In individual matches, giving or receiving wind advice is banned (ICFRA T6.10, NRA UK 269, NRAA 3.10.2, DCRA 10.10). DCRA defines coaching as assistance "from any other person". Whether a dial-to suggestion generated by software counts as coaching is not addressed by any rule read: **[unresolved]**. DCRA 9.14(3) permits "wind charts and calculators", but that does not override 9.16.

**Teams.** Coaches and plotters are recognised, and team communication networks are allowed (ICFRA T14.11, NRA UK 368, DCRA 13.06, NRAA 3.18.11). The device ban sits in the individual-competition coaching rule at ICFRA and NRAA. Whether a team plotter may use a tablet app is not stated: **[unresolved]**. NRA UK 309 is not limited to individuals.

**Product consequences**

1. Do not market live in-match plotting as generally legal. Position the app for practice, coaching, club shoots with permission, and post-shoot entry from a paper plot or card.
2. Make fast after-the-event entry a first-class flow.
3. Provide a "match mode" reminder naming the body and rule, and telling the user to get organiser permission.
4. A mode that hides dial-to suggestions would make permission easier to seek. It does not itself make use legal.
5. Work fully offline in airplane mode, which the more permissive rules require.
6. To be usable in matches, the app needs explicit approval from NRA UK, DCRA, ICFRA and NRAA. Asking is a business task.

## 6. Machine-copyable tables (mm DIAMETER)

`aim` is the aiming-mark diameter, **not** a scoring ring, though it often coincides with one: the black extends to the outer (2) at 300, to the magpie (3) at 500/600, and to the inner (4) on NRA UK and DCRA long range. ICFRA long-range black extends to the magpie (3).

### 6.1 Target Rifle

```csv
face_id,aim,V,5,4,3,2
nrauk-tr-200y,406,53.4,89,178,267,406
nrauk-tr-300y,560,78,130,260,390,560
nrauk-tr-400y,813,122,203,406,610,813
nrauk-tr-500y,990,150,250,660,990,1320
nrauk-tr-600y,990,192,320,660,990,1320
nrauk-tr-longrange,1120,351,585,1120,1830,2440
icfra-tr-300y,560,65,130,260,390,560
icfra-tr-400y,745,85,175,350,520,745
icfra-tr-500y,915,130,260,600,915,1320
icfra-tr-600y,915,145,290,600,915,1320
icfra-tr-700y,1000,160,320,660,1000,1320
icfra-tr-300m,600,70,140,280,420,600
icfra-tr-400m,800,95,185,375,560,800
icfra-tr-500m,1000,145,290,660,1000,1320
icfra-tr-600m,1000,160,320,660,1000,1320
icfra-tr-longrange-700m-1000y,1120,255,510,815,1120,1830
dcra-tr-100y,203.2,22.23,44.45,88.9,133.35,203.2
dcra-tr-200y,406.4,44.45,88.9,177.8,266.7,406.4
dcra-tr-300y,558.8,69.85,139.7,279.4,419.1,558.8
dcra-tr-400y,762,101.6,203.2,387.35,565.15,762
dcra-tr-500y,990.6,133.35,266.7,660.4,990.6,1320.8
dcra-tr-600y,990.6,165.1,330.2,660.4,990.6,1320.8
dcra-tr-longrange-800y+,1219.2,304.8,609.6,1219.2,1828.8,2438.4
dcra-tr-300m,558.8,79.38,158.75,285.75,419.1,558.8
dcra-tr-400m,762,104.78,209.55,387.35,565.15,762
dcra-tr-500m,990.6,149.22,298.45,660.4,990.6,1320.8
dcra-tr-600m,990.6,184.15,368.3,660.4,990.6,1320.8
dcra-tr-longrange-700m-900m,1219.2,304.8,609.6,1219.2,1828.8,2438.4
```

- DCRA publishes **inches** (diameters); the mm above are converted and rounded. Seed from the inch originals:

```csv
face_id,aim_in,V_in,5_in,4_in,3_in,2_in
dcra-tr-100y,8,.875,1.75,3.5,5.25,8
dcra-tr-200y,16,1.75,3.5,7,10.5,16
dcra-tr-300y,22,2.75,5.5,11,16.5,22
dcra-tr-400y,30,4,8,15.25,22.25,30
dcra-tr-500y,39,5.25,10.5,26,39,52
dcra-tr-600y,39,6.5,13,26,39,52
dcra-tr-longrange-yards,48,12,24,48,72,96
dcra-tr-300m,22,3.125,6.25,11.25,16.5,22
dcra-tr-400m,30,4.125,8.25,15.25,22.25,30
dcra-tr-500m,39,5.875,11.75,26,39,52
dcra-tr-600m,39,7.25,14.5,26,39,52
dcra-tr-longrange-metres,48,12,24,48,72,96
```

- DCRA long range on a 6x6 ft frame may have the inner and aiming mark reduced to 39 in (notes A6, B6).
- NRA UK 400y is listed but "will not be available at Bisley". The 2025 edition printed 559/259/389 at 300y where 2026 prints 560/260/390.
- NRAA Appendix C (pdf pp.109-110) uses the ICFRA TR rings. It adds the 700y face, based on the 600 m target.
- ICFRA 700y is the 600 m face (footnote to D3, "And 700 yds"; also D2.1.2).
- NRANZ uses the 600 face at 500 as well (D3.2). Its long-range table is ambiguous in the extracted text: **[unresolved]**.

### 6.2 F-Class, ICFRA and NRAA

ICFRA values V,5,4,3,2; remainder of target = 1.

```csv
face_id,aim,V,5,4,3,2
icfra-f-300y,560,32,65,130,260,390
icfra-f-500y,915,65,130,260,600,915
icfra-f-600y,915,72,145,290,600,915
icfra-f-300m,600,35,70,140,280,420
icfra-f-500m,1000,72,145,290,660,1000
icfra-f-600m,1000,80,160,320,660,1000
icfra-f-longrange-700m-1000y,1118,128,254,508,815,1118
```

ICFRA F 700y uses the 600 m face; 400y/m scales the 300 face by 4/3 (B2.3).

NRAA values X=6.1, then 6,5,4,3,2; remainder = 1.

```csv
face_id,aim,X,6,5,4,3,2
nraa-f-300y,560,32,65,130,260,390,560
nraa-f-400y,745,43,85,175,350,520,745
nraa-f-500y,915,65,130,260,600,915,1320
nraa-f-600y,915,72,145,290,600,915,1320
nraa-f-700y,1000,80,160,320,660,1000,1320
nraa-f-800-1000y,1120,128,255,510,815,1120,1830
nraa-f-300m,600,35,70,140,280,420,600
nraa-f-400m,800,46,95,185,375,560,800
nraa-f-500m,1000,72,145,290,660,1000,1320
nraa-f-600m,1000,80,160,320,660,1000,1320
nraa-f-700-900m,1120,128,255,510,815,1120,1830
```

### 6.3 F-Class, NRA UK (Appendix V, pdf p.110)

```csv
face_id,aim,V,5,4,3,2,1
nrauk-f-200y,203,25,51,102,152,203,254
nrauk-f-300y,305,38,76,152,229,305,381
nrauk-f-400y,406,51,102,203,305,406,508
nrauk-f-500y,508,64,127,254,381,508,635
nrauk-f-600y,610,76,152,305,457,610,762
nrauk-f-longrange,1120,128,255,510,815,1120,1830
```

### 6.4 US NRA (converted from published inch diameters)

```csv
face_id,X,10,9,8,7,6,5
usnra-MR63-300y,72.39,148.59,224.79,300.99,453.39,605.79,758.19
usnra-SR3-300y,76.2,177.8,330.2,482.6,635,787.4,939.8
usnra-MR65-500y,127,254,381,508,635,762,914.4
usnra-MR1-600y,152.4,304.8,457.2,609.6,914.4,1219.2,1524
usnra-LR-800-1000y,254,508,762,1117.6,1524,,
usnra-MR63FC-300y,36.07,72.39,148.59,224.79,300.99,453.39,605.79
usnra-MR65FC-500y,63.5,127,254,381,508,635,762
usnra-MR1FC-600y,76.2,152.4,304.8,457.2,609.6,914.4,1219.2
usnra-LRFC-800-1000y,127,254,508,762,1117.6,1524,
```

LR (6) and LRFC (5) have a 72 x 72 in square as the lowest zone. MR-63 is the 300y prone reduction of the 600y target; SR-3 is the 300y rapid-fire target.

### 6.5 ISSF 10 m air rifle

```csv
face_id,aim,10,9,8,7,6,5,4,3,2,1
issf-ar10,30.5,0.5,5.5,10.5,15.5,20.5,25.5,30.5,35.5,40.5,45.5
```

### 6.6 Gauge diameter by rule set (mm)

```csv
ruleset,hand_marked,electronic
icfra-tr,7.82,7.82
icfra-f,7.82,7.82
nrauk,7.82,unresolved
dcra,7.82,actual_calibre
nraa,7.82,unresolved
usnra,actual_calibre,actual_calibre
issf-ar10,4.5,4.5
```

`dcra` hand-marked uses 0.308 in; the rulebook also prints "7.62mm". `usnra` electronic is inferred from rule 14.3's "diameter of the bullet fired"; no separate electronic setting was looked up.

## 7. Required code and document changes

1. Replace all `_nra*` radii. Split the DCRA faces into an ICFRA set and a DCRA 3.01 set, each with per-distance faces rather than SR/MR/LR bands.
2. Store published diameters and the unit as published; derive radii. Add the aiming mark, hit zone, source rule and edition to `TargetFace`.
3. Version faces by effective date: NRA UK changed on 1 January 2025 and will review "no later than September 2028" (Appendix V). Saved strings must keep the face version they were scored on.
4. Pass gauge diameter into `scoreShot`; add the 1-point zone; store the signalled value separately and let it override.
5. Rewrite `target_faces_test.dart`, which currently **asserts the wrong NRA and ISSF numbers**, using section 6 as fixtures.
6. Existing saved NRA scores were computed on wrong rings. Do not silently rescore; flag them.
7. Remove "Python source wins" for geometry from CLAUDE.md and PLAN.md; correct ROADMAP section 15.

## 8. Unresolved

- Whether TR diameters are measured to the outer edge of the ring line (ICFRA-TR, NRA UK, DCRA silent).
- The NRA UK face for 700y, and an exact definition of "Long Range".
- Any rulebook basis for a 1000 m TR face.
- NRA UK and NRAA electronic-target bullet-diameter setting: no explicit rule found.
- Whether the ICFRA TR 2024 text was formally approved (cover date is a placeholder), and whether a 2025 or 2026 edition exists: none linked on icfra.com.
- Whether DCRA has amended its rules since 2024, and whether the 2026 CFRC also used ICFRA faces. The 2026 programme was not found.
- Whether team plotters may use tablets, and whether software advice counts as coaching.
- Scoring of X in NRAA F Standard; the NRANZ long-range table; manufacturer sight click values.
- Recovered build: inner and magpie rings, aiming marks and gauging rule not visible in the evidence supplied.
