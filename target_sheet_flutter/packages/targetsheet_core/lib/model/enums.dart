enum ShotKind { sighter, extraSighter, scoring }

/// Which sighters count. `Series.conversion` is null until chosen.
enum Conversion { none, last, both }

enum SeriesStatus { inProgress, finished }

enum EntryMode { live, after, import }

enum ShotCall { good, high, low, left, right, bad }
