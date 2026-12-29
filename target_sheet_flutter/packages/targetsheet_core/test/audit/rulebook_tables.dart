// Target tables copied from the rulebook PDFs (research 02 section 1), read from
// rendered page images. Written before opening lib/faces/, its tests or the
// spec tables, so it is an independent transcription. Do not edit it to match
// the app.
//
// `rings` are scoring-ring diameters, innermost first, as printed. `page` is the
// PDF page, not the printed page number.

enum Unit { mm, inch }

class Table {
  const Table(
    this.page,
    this.rings, {
    this.aimingMark,
    this.frameW,
    this.frameH,
    this.unit = Unit.mm,
  });

  final int page;
  final List<double> rings;
  final double? aimingMark;

  /// Frame or hit-rectangle size in `unit`; null where the table prints none.
  final double? frameW;
  final double? frameH;
  final Unit unit;
}

// ICFRA TR Technical Rules 2024. Rings: V, bull, inner, magpie, outer.
// Frames from D1.2 (p37). D3 footnote: the 600 m column also serves 700 yd.
const icfraTr = <String, Table>{
  '300y': Table(
    37,
    [65, 130, 260, 390, 560],
    aimingMark: 560,
    frameW: 1200,
    frameH: 1200,
  ),
  '400y': Table(37, [85, 175, 350, 520, 745], aimingMark: 745),
  '500y': Table(
    37,
    [130, 260, 600, 915, 1320],
    aimingMark: 915,
    frameW: 1800,
    frameH: 1800,
  ),
  '600y': Table(
    37,
    [145, 290, 600, 915, 1320],
    aimingMark: 915,
    frameW: 1800,
    frameH: 1800,
  ),
  '300m': Table(
    37,
    [70, 140, 280, 420, 600],
    aimingMark: 600,
    frameW: 1200,
    frameH: 1200,
  ),
  '400m': Table(
    37,
    [95, 185, 375, 560, 800],
    aimingMark: 800,
    frameW: 1800,
    frameH: 1800,
  ),
  '500m': Table(
    37,
    [145, 290, 660, 1000, 1320],
    aimingMark: 1000,
    frameW: 1800,
    frameH: 1800,
  ),
  '600m': Table(
    37,
    [160, 320, 660, 1000, 1320],
    aimingMark: 1000,
    frameW: 1800,
    frameH: 1800,
  ),
  'long': Table(
    38,
    [255, 510, 815, 1120, 1830],
    aimingMark: 1120,
    frameW: 2400,
    frameH: 1800,
  ),
};

// ICFRA F-Class Rules 2023 Rev 2. Rings: V, bull, inner, magpie, outer.
// Frames from B1.2 (long range: not less than 1.8 m square). B2.3: 700 yd uses
// the 600 m target; 400 may use the 300 target scaled by 4/3.
const icfraF = <String, Table>{
  '300y': Table(
    33,
    [32, 65, 130, 260, 390],
    aimingMark: 560,
    frameW: 1200,
    frameH: 1200,
  ),
  '500y': Table(
    33,
    [65, 130, 260, 600, 915],
    aimingMark: 915,
    frameW: 1800,
    frameH: 1800,
  ),
  '600y': Table(
    33,
    [72, 145, 290, 600, 915],
    aimingMark: 915,
    frameW: 1800,
    frameH: 1800,
  ),
  '300m': Table(
    33,
    [35, 70, 140, 280, 420],
    aimingMark: 600,
    frameW: 1200,
    frameH: 1200,
  ),
  '500m': Table(
    33,
    [72, 145, 290, 660, 1000],
    aimingMark: 1000,
    frameW: 1800,
    frameH: 1800,
  ),
  '600m': Table(
    33,
    [80, 160, 320, 660, 1000],
    aimingMark: 1000,
    frameW: 1800,
    frameH: 1800,
  ),
  'long': Table(33, [128, 254, 508, 815, 1118], aimingMark: 1118),
};

// NRA UK Handbook 2026, Appendix V, Bisley TR. Rings: V, bull, inner, magpie,
// outer. The Hit row is a rectangle whose merged cells group the distances:
// long range alone; 600 and 500 yd; 400, 300 and 200 yd.
const nraUkTr = <String, Table>{
  'long': Table(
    109,
    [351, 585, 1120, 1830, 2440],
    aimingMark: 1120,
    frameW: 2997,
    frameH: 1778,
  ),
  '600y': Table(
    109,
    [192, 320, 660, 990, 1320],
    aimingMark: 990,
    frameW: 1778,
    frameH: 1524,
  ),
  '500y': Table(
    109,
    [150, 250, 660, 990, 1320],
    aimingMark: 990,
    frameW: 1778,
    frameH: 1524,
  ),
  '400y': Table(
    109,
    [122, 203, 406, 610, 813],
    aimingMark: 813,
    frameW: 900,
    frameH: 920,
  ),
  '300y': Table(
    109,
    [78, 130, 260, 390, 560],
    aimingMark: 560,
    frameW: 900,
    frameH: 920,
  ),
  '200y': Table(
    109,
    [53.4, 89, 178, 267, 406],
    aimingMark: 406,
    frameW: 900,
    frameH: 920,
  ),
};

// NRA UK Handbook 2026, Bisley F Class. Rings: V, bull, inner, magpie, outer,
// hit (all circles).
const nraUkF = <String, Table>{
  'long': Table(110, [128, 255, 510, 815, 1120, 1830], aimingMark: 1120),
  '600y': Table(110, [76, 152, 305, 457, 610, 762], aimingMark: 610),
  '500y': Table(110, [64, 127, 254, 381, 508, 635], aimingMark: 508),
  '400y': Table(110, [51, 102, 203, 305, 406, 508], aimingMark: 406),
  '300y': Table(110, [38, 76, 152, 229, 305, 381], aimingMark: 305),
  '200y': Table(110, [25, 51, 102, 152, 203, 254], aimingMark: 203),
};

// NRA UK Handbook 2026, its ICFRA TR table (cross-check of icfraTr).
const nraUkIcfraTr = <String, Table>{
  'long': Table(110, [255, 510, 815, 1120, 1830], aimingMark: 1120),
  '600y': Table(110, [145, 290, 600, 915, 1320], aimingMark: 915),
  '500y': Table(110, [130, 260, 600, 915, 1320], aimingMark: 915),
  '400y': Table(110, [85, 175, 350, 520, 745], aimingMark: 745),
  '300y': Table(110, [65, 130, 260, 390, 560], aimingMark: 560),
};

// DCRA Fullbore Rules 2024, Tables A and B, inches; frames printed in feet
// (width x height), written here in inches. Rings: V, bull, inner, magpie,
// outer. Long range: 800 yd and more (A), 700 to 900 m (B).
const dcra = <String, Table>{
  '100y': Table(
    15,
    [0.875, 1.75, 3.5, 5.25, 8],
    aimingMark: 8,
    frameW: 48,
    frameH: 48,
    unit: Unit.inch,
  ),
  '200y': Table(
    15,
    [1.75, 3.5, 7, 10.5, 16],
    aimingMark: 16,
    frameW: 48,
    frameH: 48,
    unit: Unit.inch,
  ),
  '300y': Table(
    15,
    [2.75, 5.5, 11, 16.5, 22],
    aimingMark: 22,
    frameW: 48,
    frameH: 48,
    unit: Unit.inch,
  ),
  '400y': Table(
    15,
    [4, 8, 15.25, 22.25, 30],
    aimingMark: 30,
    frameW: 72,
    frameH: 72,
    unit: Unit.inch,
  ),
  '500y': Table(
    15,
    [5.25, 10.5, 26, 39, 52],
    aimingMark: 39,
    frameW: 72,
    frameH: 72,
    unit: Unit.inch,
  ),
  '600y': Table(
    15,
    [6.5, 13, 26, 39, 52],
    aimingMark: 39,
    frameW: 72,
    frameH: 72,
    unit: Unit.inch,
  ),
  'longYards': Table(
    15,
    [12, 24, 48, 72, 96],
    aimingMark: 48,
    frameW: 96,
    frameH: 72,
    unit: Unit.inch,
  ),
  '300m': Table(
    16,
    [3.125, 6.25, 11.25, 16.5, 22],
    aimingMark: 22,
    frameW: 48,
    frameH: 48,
    unit: Unit.inch,
  ),
  '400m': Table(
    16,
    [4.125, 8.25, 15.25, 22.25, 30],
    aimingMark: 30,
    frameW: 72,
    frameH: 72,
    unit: Unit.inch,
  ),
  '500m': Table(
    16,
    [5.875, 11.75, 26, 39, 52],
    aimingMark: 39,
    frameW: 72,
    frameH: 72,
    unit: Unit.inch,
  ),
  '600m': Table(
    16,
    [7.25, 14.5, 26, 39, 52],
    aimingMark: 39,
    frameW: 72,
    frameH: 72,
    unit: Unit.inch,
  ),
  'longMetres': Table(
    16,
    [12, 24, 48, 72, 96],
    aimingMark: 48,
    frameW: 96,
    frameH: 72,
    unit: Unit.inch,
  ),
};

// NRAA SSR V2.0, modified ICFRA. Rings: super V (X), centre (V/6), 5, 4, 3, 2.
const nraa = <String, Table>{
  '300y': Table(
    109,
    [32, 65, 130, 260, 390, 560],
    aimingMark: 560,
    frameW: 1200,
    frameH: 1200,
  ),
  '400y': Table(
    109,
    [43, 85, 175, 350, 520, 745],
    aimingMark: 745,
    frameW: 1200,
    frameH: 1200,
  ),
  '500y': Table(
    109,
    [65, 130, 260, 600, 915, 1320],
    aimingMark: 915,
    frameW: 1800,
    frameH: 1800,
  ),
  '600y': Table(
    109,
    [72, 145, 290, 600, 915, 1320],
    aimingMark: 915,
    frameW: 1800,
    frameH: 1800,
  ),
  '700y': Table(
    109,
    [80, 160, 320, 660, 1000, 1320],
    aimingMark: 1000,
    frameW: 1800,
    frameH: 1800,
  ),
  'longYards': Table(
    109,
    [128, 255, 510, 815, 1120, 1830],
    aimingMark: 1120,
    frameW: 2400,
    frameH: 1800,
  ),
  '300m': Table(
    110,
    [35, 70, 140, 280, 420, 600],
    aimingMark: 600,
    frameW: 1200,
    frameH: 1200,
  ),
  '400m': Table(
    110,
    [46, 95, 185, 375, 560, 800],
    aimingMark: 800,
    frameW: 1200,
    frameH: 1200,
  ),
  '500m': Table(
    110,
    [72, 145, 290, 660, 1000, 1320],
    aimingMark: 1000,
    frameW: 1800,
    frameH: 1800,
  ),
  '600m': Table(
    110,
    [80, 160, 320, 660, 1000, 1320],
    aimingMark: 1000,
    frameW: 1800,
    frameH: 1800,
  ),
  'longMetres': Table(
    110,
    [128, 255, 510, 815, 1120, 1830],
    aimingMark: 1120,
    frameW: 2400,
    frameH: 1800,
  ),
};

// NRAA match rifle. Rings: V, 5, 4, 3; the rest of the target scores 2.
const nraaMatchRifle = Table(
  110,
  [305, 610, 1220, 1800],
  aimingMark: 1020,
  frameW: 2400,
  frameH: 1800,
);

// US NRA High Power 2026, inches. Rings X, 10, 9 ... The aiming mark is the
// largest ring listed under "Aiming Black".
const usHighPower = <String, Table>{
  'SR-1': Table(
    18,
    [1.35, 3.35, 6.35, 9.35, 12.35, 15.35, 18.35],
    aimingMark: 6.35,
    unit: Unit.inch,
  ),
  'SR-21': Table(
    18,
    [0.79, 2.12, 4.12, 6.12, 8.12, 10.12, 12.12],
    aimingMark: 6.12,
    unit: Unit.inch,
  ),
  'MR-31': Table(
    19,
    [0.75, 1.75, 2.75, 3.75, 5.75, 7.75, 9.75],
    aimingMark: 5.75,
    unit: Unit.inch,
  ),
  'SR': Table(19, [3, 7, 13, 19, 25, 31, 37], aimingMark: 13, unit: Unit.inch),
  'SR-42': Table(
    19,
    [1.9, 4.56, 8.56, 12.56, 16.56, 20.56, 24.56],
    aimingMark: 12.56,
    unit: Unit.inch,
  ),
  'MR-52': Table(
    19,
    [1.79, 3.79, 5.79, 7.79, 11.79, 15.79, 19.79],
    aimingMark: 11.79,
    unit: Unit.inch,
  ),
  'SR-3': Table(
    19,
    [3, 7, 13, 19, 25, 31, 37],
    aimingMark: 19,
    unit: Unit.inch,
  ),
  'MR-63': Table(
    19,
    [2.85, 5.85, 8.85, 11.85, 17.85, 23.85, 29.85],
    aimingMark: 17.85,
    unit: Unit.inch,
  ),
  // 4.5 continues onto page 20.
  'MR-65': Table(
    19,
    [5, 10, 15, 20, 25, 30, 36],
    aimingMark: 30,
    unit: Unit.inch,
  ),
  'MR-1': Table(
    20,
    [6, 12, 18, 24, 36, 48, 60],
    aimingMark: 36,
    unit: Unit.inch,
  ),
  // LR: outside the 7 ring is the 6 area, a 72 in square.
  'LR': Table(
    20,
    [10, 20, 30, 44, 60],
    aimingMark: 44,
    frameW: 72,
    frameH: 72,
    unit: Unit.inch,
  ),
};

// US NRA F-Class 2026 centres, inches. Rings X, 10, 9 ... as printed for the
// centre; rings of the underlying target outside them are not listed here.
// MR-65FC prints "(None" under rings in white, so its black runs to 30 in.
const usFClass = <String, Table>{
  'MR-63FC': Table(
    17,
    [1.42, 2.85, 5.85, 8.85, 11.85, 17.85, 23.85],
    aimingMark: 17.85,
    unit: Unit.inch,
  ),
  'MR-65FC': Table(
    17,
    [2.5, 5, 10, 15, 20, 25, 30],
    aimingMark: 30,
    unit: Unit.inch,
  ),
  'MR-1FC': Table(
    18,
    [3, 6, 12, 18, 24, 36, 48],
    aimingMark: 36,
    unit: Unit.inch,
  ),
  'LRFC': Table(
    18,
    [5, 10, 20, 30, 44, 60],
    aimingMark: 44,
    frameW: 72,
    frameH: 72,
    unit: Unit.inch,
  ),
};

// ISSF Rule Book 2026, 6.3.4.1. Rings: inner ten, 10, 9 ... 1. Frame is the
// minimum visible card.
const issf300m = Table(
  195,
  [50, 100, 200, 300, 400, 500, 600, 700, 800, 900, 1000],
  aimingMark: 600,
  frameW: 1300,
  frameH: 1300,
);

// NRANZ Technical Rules, June 2023. Rings: V, bull, inner, magpie, outer.
// D3.2: 500 uses the 600 target.
const nranz = <String, Table>{
  '300y': Table(
    36,
    [65, 130, 260, 390, 560],
    aimingMark: 560,
    frameW: 1200,
    frameH: 1200,
  ),
  '500y600y': Table(
    36,
    [145, 290, 600, 915, 1320],
    aimingMark: 915,
    frameW: 1800,
    frameH: 1800,
  ),
  '300m': Table(
    36,
    [70, 140, 280, 420, 600],
    aimingMark: 600,
    frameW: 1200,
    frameH: 1200,
  ),
  '500m600m': Table(
    36,
    [160, 320, 660, 1000, 1320],
    aimingMark: 1000,
    frameW: 1800,
    frameH: 1800,
  ),
  // NZNRA long range: no outer ring (rest of target) and no hit.
  'longNz': Table(
    37,
    [255, 510, 1120, 1830],
    aimingMark: 1120,
    frameW: 2400,
    frameH: 1800,
  ),
  // "Strict ICFRA" long range as NRANZ prints it: inner is 814.
  'longIcfra': Table(
    37,
    [255, 510, 814, 1120, 1830],
    aimingMark: 1120,
    frameW: 2400,
    frameH: 1800,
  ),
};
