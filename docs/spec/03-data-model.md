# 03: Data model and backup

## 1. Rules

1. SQLite through drift, in a **new file**: `targetsheet_v2.sqlite` in `getApplicationSupportDirectory()`. Set this with `DriftNativeOptions(databaseDirectory: …)`; the package default is the documents folder. Snapshots go in `snapshots/` beside it. Leave the old `targetsheet.db` alone: never open, migrate or delete it. (See decision O4.)
2. Every table has `id` (UUID v4 text), `createdAt`, `updatedAt` and `deletedAt` (nullable). Times are UTC, stored as integer milliseconds.
3. **One row per shot.** No JSON shot lists.
4. Deletes set `deletedAt`. Every normal query filters it out. The user can undo for 10 seconds, and restore from "Recently deleted" for 30 days. Older rows are purged at app start, after a snapshot, except rifles, ammunition and series that a remaining row still points to. Set `sourceSeriesId` to null before purging a series.
   Deleting a series stamps it and its live shots with the same time. Restoring brings back only shots with that stamp, not ones deleted earlier.
5. Only repositories touch the database. Every multi-row write is one transaction.
6. Foreign keys are on. Nothing cascades; repositories handle children.
7. `schemaVersion` starts at 1. Every change commits a drift schema snapshot, a step-by-step migration and a test that carries real rows across.

## 2. Tables

Common columns are not repeated. `?` means nullable.

**rifles:** `name`, `clicksPerMoa` (default 4), `bulletDiameterMm` (default 7.82), `notes`, `sortOrder`

**ammunition:** `name`, `notes`. Free text only. No recipe fields.

**sight_records**

| Column | Note |
|---|---|
| `rifleId` | |
| `ammunitionId?` | |
| `distanceValue`, `distanceUnit` | 600, `yd` |
| `elevationMoa` | |
| `windZeroMoa` | default 0 |
| `aperture` | text |
| `note` | text |
| `sourceSeriesId?` | |
| `recordedAt` | newest is current |

**series**

| Column | Note |
|---|---|
| `status` | `inProgress` or `finished` |
| `entryMode` | `live`, `after` or `import` |
| `shotAt` | when it was fired; editable |
| `faceId` | with edition |
| `faceLabel`, `distanceValue`, `distanceUnit` | copied, so lists work if the face is unknown |
| `targetSystem` | `handMarked` or `electronic` |
| `gaugeMm` | copied at creation |
| `clicksPerMoa` | copied at creation |
| `convertibleSighters`, `countingShots` | |
| `conversion?` | `none`, `last` or `both`; null means not chosen, and counts as none |
| `sightersDone` | true after "Go to score" or the first scoring shot |
| `rifleId?`, `ammunitionId?` | |
| `currentWindMoa?`, `currentElevMoa?` | the sight now, for resuming; null means not set |
| `aperture`, `location`, `targetNumber`, `title`, `notes` | text |
| `conditionsJson` | section 3 |
| `eventId?`, `eventStageId?` | unused until v1.1; no foreign key yet |

**shots**

| Column | Note |
|---|---|
| `seriesId` | indexed |
| `seq` | order, from 0; unique among a series' live shots, enforced by the repository |
| `kind` | `sighter`, `extraSighter`, `scoring` |
| `xMm?`, `yMm?` | both or neither |
| `computedZone?`, `signalledZone?` | at least one set |
| `windMoa?`, `elevMoa?` | the setting used; null means not recorded |
| `call?` | |
| `excludedFromGroup` | |
| `note` | |
| `importedJson?` | raw velocity and similar, v1.1 |

A null setting is not zero. Such shots are drawn and scored but left out of corrected values.

**app_settings:** `key` (primary key), `valueJson`, `updatedAt`. No UUID. Keys: `theme`, `quietMode`, `suggestElevation`, `suggestWind`, `leftHanded`, `keepAwake`, `haptics`, `defaultBody`, `defaultUnit`, `defaultCountingShots`, `defaultRifleId`, `rulesNoticeSeen`, `lastExportAt`, `seriesSinceExport`.

## 3. Conditions JSON

```json
{"v":1,"windFrom":9,"flag":3,"light":"bright","weather":["warm"],"mirage":"slowRight","tempC":18.5,"notes":""}
```

`windFrom` is a clock hour 1 to 12, with the target at 12. `flag` is 0 to 5. `light`: `bright`, `dull` or `changing`.
`weather`: any of `hot`, `warm`, `cool`, `cold`, `rain`. `mirage`: `none`, `slowLeft`, `slowRight`, `fastLeft`, `fastRight`, `boiling`.
Every field is optional. Unknown fields are kept when saving.

## 4. Saving

- `Series` is an immutable object with its shots. Every action makes a new one.
- `saveSeries` writes the series and **all** its shots in one transaction, updating by id and soft-deleting any that are gone. A shot in the list always has `deletedAt` cleared, so undoing a delete works. It **always** sets the series' `updatedAt`, even if only a shot changed; restore depends on this.
- The screen updates at once, and the write starts at once. Writes run in order. **A failed write shows a banner that stays until a retry succeeds.** Never hide it.
- One series at most is `inProgress`. Starting another, live or past, asks to finish or discard the first.
- Restoring a deleted in-progress series while another is in progress brings it back as `finished` (as import does, §5 rule 8).
- Editing a finished series keeps its status. A series in progress stays untouched in the database and can still be resumed.
- Undo is a list of earlier `Series` values in memory. Undoing saves too. After a restart the list is empty, but shots can still be edited. Starting, finishing or opening a series also empties it, so undo can never un-finish a series.

## 5. Backup file

A `.tsheet` file is a ZIP holding `manifest.json` and `data.json`.

```json
{"format":"targetsheet-backup","formatVersion":1,"appVersion":"1.0.0","exportedAt":"2027-03-01T18:00:00Z",
 "counts":{"rifles":2,"ammunition":3,"sightRecords":14,"series":41,"shots":489}}
```

`data.json` has one array per table with the column names above. Times are ISO 8601 UTC. It includes soft-deleted rows and settings,
except `lastExportAt` and `seriesSinceExport`.

**Restoring**

1. Read and check everything first: format, version, counts, ids, references, value ranges. Limits: 50 MB unpacked, only those two entries.
2. A newer `formatVersion` stops with "Update TargetSheet to open this backup".
3. Preview: "Adds 12 series, updates 3, leaves 26 unchanged".
4. Snapshot the database with `VACUUM INTO`; keep the last three.
5. Merge in one transaction by `id`. The newer `updatedAt` wins; equal means no change. Shots travel with their series as a unit, so two versions never mix. Any error rolls everything back.
6. Importing the same file twice changes nothing.
7. Settings are restored only into an **empty app**: no series, sight records or ammunition, and no rifle except the untouched "My rifle" from first run. Remove that rifle first.
8. If the phone already has a series in progress, an imported one is saved as `finished`, with its `updatedAt` unchanged.

**Reminders:** after 10 finished series since the last export, show a dismissible card in the Book. Never a pop-up.

**System backup:** iOS device backup covers the support folder. On Android, Auto Backup covers it too (domain `file`); add rules that only exclude `snapshots/`, in both the old and new rule formats. Its limit is 25 MB.

## 6. Other exports

- **CSV**, one row per shot: `series_id, shot_at, location, face, distance, unit, rifle, ammunition, shot_label, kind, counts, awarded, computed, signalled, x_mm, y_mm, x_moa, y_moa, wind_moa, elev_moa, corrected_wind, corrected_elev, call, excluded, note`. UTF-8 with BOM and a `.` decimal. Prefix a **text** cell starting with `=`, `+`, `-` or `@` with an apostrophe. Never alter numbers.
- **PDF card:** one A4 page per series up to 22 shots; longer shot tables continue on a second page. Target, both graphs, shot table, score, settings, conditions.
- **Blank sheets:** A4 PDF per face, same layout, with 1 MOA grids and the face edition printed.

## 7. Tests that must exist

- Save and reload a series with every field set, and with every nullable field empty
- Kill between two shots: the first survives
- Failed write: banner shows, retry succeeds, nothing is lost
- Export, wipe, restore: equal data
- Import twice: no change. Damaged, truncated or oversized file: refused, database untouched
- Unknown face id: list and detail still open
- Changing the face registry never changes a stored score
- Delete a shot, then undo; delete a shot, then delete and restore its series: only the right shots return
- Purge with a deleted rifle still used by a series: the app starts and the name remains
- Edit one shot, back up, restore over an older copy: the edit wins
