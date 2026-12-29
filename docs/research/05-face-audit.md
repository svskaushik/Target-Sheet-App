# 05: Face audit (task C5)

Each of the 35 faces in `lib/faces/` checked against the rulebook PDF itself.

**Result: 35 match, 0 mismatch, 0 not checked.**

## Method

- PDFs downloaded from the links in [research 02 section 1](02-geometry-and-rules.md). Table pages were rendered to images and read by eye.
- The tables were typed into `test/audit/rulebook_tables.dart` and committed before `lib/faces/`, its tests or 02 section 2 were opened.
- Compared: aiming mark, the V, 5, 4, 3 and 2 diameters, frame width and height, points and V flag. DCRA inches x 25.4; DCRA frame less a 1 in border all round.
- `test/audit/face_audit_test.dart` repeats the comparison. `test/audit/chain_test.dart` links position, zone, total and corrected value.
- 02 section 2 also agrees with the rulebooks.

## Faces

| # | Face | Result | Rulebook page | Note |
|---|---|---|---|---|
| 1 | `nrauk-tr-300y@2025` | match | NRA UK Handbook 2026, PDF p109 (printed 117) |  |
| 2 | `nrauk-tr-500y@2025` | match | NRA UK Handbook 2026, PDF p109 (printed 117) |  |
| 3 | `nrauk-tr-600y@2025` | match | NRA UK Handbook 2026, PDF p109 (printed 117) |  |
| 4 | `nrauk-tr-800y@2025` | match | NRA UK Handbook 2026, PDF p109 (printed 117) | "Long Range" column |
| 5 | `nrauk-tr-900y@2025` | match | NRA UK Handbook 2026, PDF p109 (printed 117) | "Long Range" column |
| 6 | `nrauk-tr-1000y@2025` | match | NRA UK Handbook 2026, PDF p109 (printed 117) | "Long Range" column |
| 7 | `icfra-tr-300y@2024` | match | ICFRA TR 2024, PDF p37 (T35) |  |
| 8 | `icfra-tr-400y@2024` | match | ICFRA TR 2024, PDF p37 (T35) | frame: D1.2 allows 4 ft or 6 ft |
| 9 | `icfra-tr-500y@2024` | match | ICFRA TR 2024, PDF p37 (T35) |  |
| 10 | `icfra-tr-600y@2024` | match | ICFRA TR 2024, PDF p37 (T35) |  |
| 11 | `icfra-tr-700y@2024` | match | ICFRA TR 2024, PDF p37 (T35) | 600 m column, "And 700 yds" |
| 12 | `icfra-tr-800y@2024` | match | ICFRA TR 2024, PDF p38 (T36) |  |
| 13 | `icfra-tr-900y@2024` | match | ICFRA TR 2024, PDF p38 (T36) |  |
| 14 | `icfra-tr-1000y@2024` | match | ICFRA TR 2024, PDF p38 (T36) |  |
| 15 | `icfra-tr-300m@2024` | match | ICFRA TR 2024, PDF p37 (T35) |  |
| 16 | `icfra-tr-400m@2024` | match | ICFRA TR 2024, PDF p37 (T35) |  |
| 17 | `icfra-tr-500m@2024` | match | ICFRA TR 2024, PDF p37 (T35) |  |
| 18 | `icfra-tr-600m@2024` | match | ICFRA TR 2024, PDF p37 (T35) |  |
| 19 | `icfra-tr-700m@2024` | match | ICFRA TR 2024, PDF p38 (T36) |  |
| 20 | `icfra-tr-800m@2024` | match | ICFRA TR 2024, PDF p38 (T36) |  |
| 21 | `icfra-tr-900m@2024` | match | ICFRA TR 2024, PDF p38 (T36) |  |
| 22 | `dcra-tr-300y@2024` | match | DCRA 2024, Table A, PDF p15 (printed 9) |  |
| 23 | `dcra-tr-400y@2024` | match | DCRA 2024, Table A, PDF p15 (printed 9) |  |
| 24 | `dcra-tr-500y@2024` | match | DCRA 2024, Table A, PDF p15 (printed 9) |  |
| 25 | `dcra-tr-600y@2024` | match | DCRA 2024, Table A, PDF p15 (printed 9) |  |
| 26 | `dcra-tr-800y@2024` | match | DCRA 2024, Table A, PDF p15 (printed 9) |  |
| 27 | `dcra-tr-900y@2024` | match | DCRA 2024, Table A, PDF p15 (printed 9) |  |
| 28 | `dcra-tr-1000y@2024` | match | DCRA 2024, Table A, PDF p15 (printed 9) |  |
| 29 | `dcra-tr-300m@2024` | match | DCRA 2024, Table B, PDF p16 (printed 10) |  |
| 30 | `dcra-tr-400m@2024` | match | DCRA 2024, Table B, PDF p16 (printed 10) |  |
| 31 | `dcra-tr-500m@2024` | match | DCRA 2024, Table B, PDF p16 (printed 10) |  |
| 32 | `dcra-tr-600m@2024` | match | DCRA 2024, Table B, PDF p16 (printed 10) |  |
| 33 | `dcra-tr-700m@2024` | match | DCRA 2024, Table B, PDF p16 (printed 10) |  |
| 34 | `dcra-tr-800m@2024` | match | DCRA 2024, Table B, PDF p16 (printed 10) |  |
| 35 | `dcra-tr-900m@2024` | match | DCRA 2024, Table B, PDF p16 (printed 10) |  |

## Frames

| Body | Page | Read as |
|---|---|---|
| NRA UK | PDF p109 | The Hit row's merged cells were checked on the page image: long range 2997 x 1778; 600 and 500 yd 1778 x 1524; 400, 300 and 200 yd 900 x 920. This confirms the grouping in 02 section 2.3. |
| ICFRA | PDF p37, D1.2 | 300: 1.2 x 1.2 m; 400 m to 700 yd: 1.8 x 1.8 m; long range: 1.8 x 2.4 m. |
| DCRA | PDF p15 and p16 | 4x4, 6x6 and 8x6 ft, less a 1 in border (note 3 of A, note 4 of B). |

## Doubts (none is a mismatch with the spec)

1. **DCRA gauge.** Rule 3.02(4) (PDF p17) prints "0.308\"/7.62mm". The two figures disagree; 02 section 3.1 takes 7.82 mm (0.308 in). Already noted in research 02.
2. **NRAA 400 frames.** The app labels the ICFRA faces "ICFRA / NRAA". NRAA SSR V2.0 (PDF p109 and p110) prints a 1200 x 1200 target size at 400 yd and 400 m, while its own para C.2.b puts 400 m on the 1800 frame. The app uses 1800 x 1800, which ICFRA allows. NRAA rings and aiming marks agree with ICFRA.
3. **NRA UK long range.** The table says "Long Range" without naming distances; offering it as 800, 900 and 1000 yd is the spec's choice.

## Not audited

F-Class, match rifle, US NRA, ISSF 300 m and NRANZ tables are not among the 35 faces. Some were transcribed into `rulebook_tables.dart` for v1.1; no test checks them.
