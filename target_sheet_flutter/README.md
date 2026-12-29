# TargetSheet — Flutter

Flutter rewrite of the TargetSheet fullbore target-rifle scoring app. It works
offline: no account and no network. Start at [docs/README.md](../docs/README.md)
for the spec and build plan.

## Layout

```
lib/
├── data/db/            drift schema
├── data/repositories/  repositories, purge, snapshots
├── features/           screens: onboarding, shoot, plot
├── rendering/          target and graph drawing
├── state/              Riverpod providers and the series session
├── ui/                 themes and shared widgets
├── main.dart
└── router.dart

packages/targetsheet_core/lib/   pure Dart, exported through core.dart
├── analysis/   group size
├── faces/      target faces
├── geometry/   distances and model points
├── model/      series, shots, rifles, ammunition, sight records
├── scoring/    zones, totals, calls
└── sights/     clicks, suggestion, graph data
```

## Commands

Flutter version: see [05-architecture.md](../docs/spec/05-architecture.md) section 2.
Get the core package's dependencies first.

```bash
(cd packages/targetsheet_core && dart pub get --enforce-lockfile) && flutter pub get --enforce-lockfile
(cd packages/targetsheet_core && dart analyze --fatal-infos && dart test)
flutter analyze --no-pub --fatal-infos lib test
flutter test --no-pub
flutter run
```
