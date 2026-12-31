import 'package:flutter/material.dart';
import 'package:targetsheet_core/core.dart';

import '../../../rendering/target/target_view.dart';
import '../../../ui/score_text.dart';

const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// A day as `Tue 2 Feb 2027`.
String dayText(DateTime at) {
  final day = at.toLocal();
  return '${_weekdays[day.weekday - 1]} ${day.day} ${_months[day.month - 1]} '
      '${day.year}';
}

/// One series: its picture, target and distance, score and rifle.
class SeriesRow extends StatelessWidget {
  const SeriesRow({
    super.key,
    required this.series,
    this.rifle,
    this.date,
    this.onTap,
    this.trailing,
  });

  final Series series;
  final String? rifle;

  /// Shown where there is no day heading.
  final String? date;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final face = faceById(series.faceId);
    final total = totalOf(series);
    final details = [
      ?date,
      ?rifle,
      if (series.title.isNotEmpty) series.title,
      if (series.location.isNotEmpty) series.location,
    ].join(' · ');
    final text = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          spacing: 12,
          children: [
            if (face == null)
              const SizedBox.square(
                dimension: 56,
                child: Icon(Icons.help_outline),
              )
            else
              ExcludeSemantics(
                child: TargetThumbnail(face: face, series: series, size: 56),
              ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 12,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(series.faceLabel, style: text.titleMedium),
                      ScoreText(points: total.points, v: total.v),
                    ],
                  ),
                  if (details.isNotEmpty) Text(details, style: text.bodyMedium),
                ],
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}
