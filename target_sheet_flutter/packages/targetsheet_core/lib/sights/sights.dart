/// Sight values are MOA: wind + is right, elevation + is up.
library;

import '../model/series.dart';
import '../model/shot.dart';

double snapToClicks(double moa, int clicksPerMoa) => throw UnimplementedError();

({double wind, double elev})? correctedOf(Shot s, double mmPerMoa) =>
    throw UnimplementedError();

({double wind, double elev, double rawWind, double rawElev, int shots})?
suggestedSetting(Series s) => throw UnimplementedError();
