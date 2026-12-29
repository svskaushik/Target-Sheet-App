# 05: Architecture

## 1. Shape

```
target_sheet_flutter/
├─ packages/targetsheet_core/     pure Dart: no Flutter, no files, no database
│  └─ lib/
│     ├─ geometry/    points, distance, MOA
│     ├─ faces/       TargetFace, Zone, registry
│     ├─ scoring/     zones, gauge, format, conversion, totals
│     ├─ sights/      clicks, corrected values, suggestion, graph series
│     ├─ analysis/    group size
│     ├─ model/       Shot, Series, Rifle, Ammunition, SightRecord, Conditions
│     └─ backup/      map to and from backup JSON and CSV text
└─ lib/
   ├─ data/           drift tables, repositories, backup files
   ├─ state/          Riverpod providers and notifiers
   ├─ rendering/      painters, view transform, layout maths
   ├─ features/       shoot/ plot/ book/ rifles/ settings/ onboarding/ export/
   ├─ ui/             theme and shared widgets
   ├─ router.dart
   └─ main.dart
```

Dependencies point one way: `features → state → data → core`, and `features → rendering → core`.
Features do not import each other; shared parts go in `ui/`.

**Flutter stays.** It ships both platforms from one codebase, the custom drawing works, and an iOS build can be made from Windows through a cloud Mac.

## 2. Versions

| Package | Version | Note |
|---|---|---|
| Flutter | **3.44.9** (Dart 3.12.2) | Do not move to 3.50 yet: it deprecates the built-in Material library |
| flutter_riverpod | 3.5.0 | From 2.6 |
| go_router | **17.5.0** | Not 18 |
| drift, drift_dev | 2.36.0 | Remove `sqlite3_flutter_libs` |
| drift_flutter | 0.3.1 | |
| wakelock_plus | 1.8.2 | |
| share_plus | 13.3.1 | |
| file_picker | 13.6.3 | |
| pdf | 3.14.0 | Not `printing` |
| csv | 9.0.0 | |
| alchemist | 0.15.0 | Dev only |
| uuid, path, path_provider | keep current | |

This set resolved together on Flutter 3.44.3, with one database test passing. **No device build has been tried.** Task F1 proves it.
Install 3.44.9 as a separate copy (`C:\dev\flutter-3.44.9`), so the owner's own Flutter is not changed.
ZIP support needs `archive`; F1 picks and pins a version that resolves.

Minimum iOS is **14.0**: `file_picker` 13 needs it.

Remove: `supabase_flutter`, `shared_preferences`, `sqlite3_flutter_libs`. Add nothing else without a decision entry.

**Models often write old APIs. In this repo:** use `Notifier` and `AsyncNotifier`, never `StateNotifier` or `StateProvider`.
Turn off Riverpod's automatic retry at `ProviderScope(retry: (_, _) => null)` so database errors show. After each `await` in a notifier, check `ref.mounted`.

## 3. Core interfaces

These names and types are the contract between parallel tasks. Changing one needs the orchestrator's approval and an edit here first.

```dart
// geometry
final class ModelPoint { final double xMm, yMm; double get magnitude; }          // exists, keep
enum DistanceUnit { yd, m }
final class Distance { final int value; final DistanceUnit unit; double get metres; double get mmPerMoa; }

// faces
enum Tally { none, v }                       // 'x' joins with F-Class in v1.1
enum RuleBody { nraUk, icfra, dcra }
enum TargetSystem { handMarked, electronic }
final class Zone { final String key; final int points; final Tally tally; final double diameterMm; }
final class TargetFace {
  final String id;                           // 'icfra-tr-600y@2024'
  final RuleBody body; final Distance distance; final String edition, label, ruleSource;
  final DateTime validFrom; final double aimMm, frameWidthMm, frameHeightMm;
  final List<Zone> zones;                    // inner to outer: V,5,4,3,2
}
TargetFace? faceById(String id);             // null when unknown
List<TargetFace> currentFaces({RuleBody? body, DistanceUnit? unit});

// scoring
double defaultGaugeMm(RuleBody body, TargetSystem system, {double? bulletMm});
String computeZone(ModelPoint p, TargetFace face, double gaugeMm);   // 'V','5','4','3','2','1','M'
({int points, bool isV}) zoneValue(String zoneKey);
enum ShotKind { sighter, extraSighter, scoring }
enum Conversion { none, last, both }          // Series.conversion is nullable: not chosen yet
enum SeriesStatus { inProgress, finished }
enum EntryMode { live, after, import }
enum ShotCall { good, high, low, left, right, bad }
List<Shot> countingShots(Series s);
List<String> shotLabels(Series s);           // same order as s.shots; '–' when over the limit
ShotKind? nextShotKind(Series s);            // null when complete
List<Conversion> conversionOptions(Series s);
({int points, int v, int fired}) totalOf(Series s);

double stepByClicks(double? moa, int clicks, int clicksPerMoa);   // in sights/; null counts as 0
ModelPoint nudged(ModelPoint from, Distance distance, {int right = 0, int up = 0});  // in sights/; steps of 0.1 MOA
Shot withCall(Shot s, ShotCall? call);       // sets excludedFromGroup as in 02 §5

// sights: wind + is right, elevation + is up
double snapToClicks(double moa, int clicksPerMoa);
({double wind, double elev})? correctedOf(Shot s, double mmPerMoa);
({double wind, double elev, double rawWind, double rawElev, int shots})? suggestedSetting(Series s);

// analysis
enum GroupView { asShot, sightChangesRemoved }
final class GroupStats { final int shots; final double extremeSpreadMoa, meanRadiusMoa, heightMoa, widthMoa; }
GroupStats? groupStats(Series s, GroupView view);      // null below two usable shots

// graphs, in sights/
enum GraphAxis { elevation, wind }
final class GraphPoint { final int slot; final String label; final double valueMoa; final bool joined; }
final class GraphData { final List<GraphPoint> points; final double? meanMoa; final double centreMoa; final int slots; }
GraphData graphData(Series s, GraphAxis axis);
double graphOffsetMoa(GraphAxis axis, double valueMoa, double centreMoa);
// Offset from the graph's centre. Elevation: value − centre, down is +. Wind: centre − value, right is +.
```

### Repositories

`lib/data/repositories/`. Interfaces, so tests can use fakes. `byId` also finds deleted rows, for "(deleted)" names.

```dart
abstract interface class SeriesRepository {
  Stream<List<Series>> watchFinished();      // newest shotAt first; the Book filters in memory
  Stream<List<Series>> watchDeleted();
  Stream<Series?> watchInProgress();
  Future<Series?> byId(String id);
  Future<void> saveSeries(Series s);
  Future<void> deleteSeries(String id);
  Future<void> restoreSeries(String id);
}
abstract interface class RifleRepository {   // AmmunitionRepository has the same shape
  Stream<List<Rifle>> watchAll();
  Future<Rifle?> byId(String id);
  Future<void> save(Rifle r);
  Future<void> delete(String id);
  Future<void> restore(String id);
}
abstract interface class SightRecordRepository {
  Stream<List<SightRecord>> watchForRifle(String rifleId);
  Future<({SightRecord record, bool otherAmmunition})?> current(
      {required String rifleId, String? ammunitionId, required Distance distance});
  Future<void> add(SightRecord r);
  Future<void> delete(String id);
  Future<void> restore(String id);
}
abstract interface class SettingsRepository {
  Stream<AppSettings> watch();               // typed view of the keys in 03 §2, with defaults
  Future<void> save(AppSettings s);
}
abstract interface class SnapshotStore { Future<void> take(); }   // keeps the last three
```

`AppSettings` lives beside the repositories. It has one field per `app_settings` key in [03-data-model.md](03-data-model.md), with the same name:

| Field | Type | Default |
|---|---|---|
| `theme` | `enum ThemeChoice { system, light, sunlight, dark }` | `system` |
| `quietMode`, `suggestWind`, `leftHanded`, `rulesNoticeSeen` | `bool` | `false` |
| `suggestElevation`, `keepAwake`, `haptics` | `bool` | `true` |
| `defaultBody` / `defaultUnit` / `defaultRifleId` | `RuleBody?` / `DistanceUnit?` / `String?` | null |
| `defaultCountingShots` | `int` | 10 |
| `lastExportAt` | `DateTime?` (UTC) | null |
| `seriesSinceExport` | `int` | 0 |

`Shot` and `Series` hold the fields in [03-data-model.md](03-data-model.md), are immutable, and have `copyWith` and value equality.
`copyWith` must be able to set a nullable field to null. **`suggestedSetting` takes no "current setting" argument**, so defect D3 cannot return.
Use plain final classes. Do not add freezed.

## 4. State

- `seriesSessionProvider`: the one open series. Methods: `start`, `logShot`, `logValue`, `updateShot`, `deleteShot`, `setSight`, `setConversion`, `skipSighters`, `undo`, `redo`, `updateDetails`, `changeFace`, `finish`, `discard`, `openForEdit`, `closeEdit`.
- Every method makes a new `Series`, adds the old one to undo, then calls `saveSeries`. `start`, `finish` and `openForEdit` clear undo and redo instead.
- `saveStateProvider`: `saved`, `saving` or `failed`. Drives the banner.
- Book, rifles and settings are streams from repositories.
- Rules live in core. Notifiers coordinate. **Widgets calculate nothing.**

## 5. Drawing

- `ViewTransform` is the only place that flips y or converts mm to pixels. Painters, the magnifier and touch handling share it.
- Target and shots are separate painters behind `RepaintBoundary`. Dragging repaints only shots and the magnifier.
- Use a raw `Listener` or a custom recogniser for placement. `GestureDetector.onPan…` cannot tell one finger from two in time.
- Graph geometry is a pure function returning points, so orientation is tested with numbers.
- The PDF uses the same layout numbers through its own drawing code.

## 6. Testing

| Layer | How |
|---|---|
| Core | Table tests from [02-domain-rules.md](02-domain-rules.md), including every face limit |
| Rules text | A test reads the face tables from the spec file and compares them to the registry |
| Database | In-memory for repositories; real files for kill and migration tests |
| State | Provider tests with a fake repository, including failed saves |
| Screens | Widget tests at the five sizes, at 100% and 200% text |
| Drawing | About 12 images, made and checked **on Linux CI only**, by the manual `update-goldens` workflow. The orchestrator looks at each new image before committing it. Never update them to make a failure pass |
| Whole app | Integration test on an Android emulator: start, log, kill, resume, finish, back up, wipe, restore |

Write the failing test first. Expected scoring values come from the spec or a rulebook, **never from running the code**.

## 7. CI

On each pull request, as parallel jobs, with Flutter pinned and `--enforce-lockfile`:

1. **core:** get, analyse, test
2. **app:** get dependencies for core **and** app, then format check, analyse, test
3. **android:** debug APK
4. **ios:** `flutter build ios --no-codesign` on `macos-26`
5. **guards:** core imports no Flutter; database version matches its committed snapshot; `current-app` is not tracked; no `INTERNET` permission in the release manifest

A sixth workflow, `update-goldens`, is started by hand. It makes the test images on Linux and attaches them to the run.

Signed uploads run only from a tag or by hand, never from a fork's pull request. macOS time is free while the repo is public; if it goes private, run job 4 only on `main` and by hand.

## 8. Privacy and security

- No network code, analytics or crash-reporting service in v1.0. The release manifest has no `INTERNET` permission.
- Crashes: testers use the stores' own reports.
- Treat imported files as hostile: size limits, fixed entry names, full checks, no paths taken from the archive.
- The key in the repo is a Supabase *publishable* key, designed to be public. Remove it with Supabase, and have the owner pause or delete the project if unused.
- iOS: add `PrivacyInfo.xcprivacy`. Label: no data collected.
- No secrets, keystores or `.p8` files in git.
