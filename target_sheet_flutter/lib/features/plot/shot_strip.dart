import 'package:flutter/material.dart';
import 'package:targetsheet_core/core.dart';

import 'sight_text.dart';

/// Every shot as its label and awarded value, then the next one outlined.
class ShotStrip extends StatefulWidget {
  const ShotStrip({
    super.key,
    required this.series,
    required this.openId,
    required this.nextLabel,
    required this.onTap,
    required this.onNext,
  });

  static double heightFor(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(24) + 24;

  final Series series;
  final String? openId;

  /// Null when the series is complete.
  final String? nextLabel;
  final ValueChanged<String> onTap;
  final VoidCallback onNext;

  @override
  State<ShotStrip> createState() => _ShotStripState();
}

class _ShotStripState extends State<ShotStrip> {
  final _scroll = ScrollController();

  @override
  void didUpdateWidget(ShotStrip old) {
    super.didUpdateWidget(old);
    if (old.series.shots.length == widget.series.shots.length) return;
    // Keep the newest and the next in sight.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.jumpTo(_scroll.position.maxScrollExtent);
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final labels = shotLabels(widget.series);
    return SizedBox(
      height: ShotStrip.heightFor(context),
      child: SingleChildScrollView(
        controller: _scroll,
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final (i, shot) in widget.series.shots.indexed)
              _shot(context, i, shot, labels[i]),
            if (widget.nextLabel case final label?)
              _Chip(
                key: const ValueKey('shot-next'),
                label: label,
                semanticLabel: 'Next shot $label',
                square: int.tryParse(label) == null,
                outlined: true,
                onTap: widget.onNext,
              ),
          ],
        ),
      ),
    );
  }

  Widget _shot(BuildContext context, int i, Shot shot, String label) {
    final zone = shot.signalledZone ?? shot.computedZone ?? '';
    final differs =
        shot.signalledZone != null &&
        shot.computedZone != null &&
        shot.signalledZone != shot.computedZone;
    final elev = elevText(shot.elevMoa), wind = windText(shot.windMoa);
    return _Chip(
      key: ValueKey('shot-$i'),
      // An unconverted sighter's label is a letter.
      label: label,
      zone: zone,
      semanticLabel: [
        'Shot $label',
        zone,
        if (elev != null) 'on elevation $elev',
        if (wind != null) 'wind $wind',
        if (shot.excludedFromGroup) 'left out of group',
        if (differs) 'plot differs',
      ].join(', '),
      square: shot.kind != ShotKind.scoring,
      excluded: shot.excludedFromGroup,
      differs: differs,
      selected: shot.id == widget.openId,
      onTap: () => widget.onTap(shot.id),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    super.key,
    required this.label,
    this.zone = '',
    required this.semanticLabel,
    required this.square,
    required this.onTap,
    this.excluded = false,
    this.differs = false,
    this.selected = false,
    this.outlined = false,
  });

  /// The shot's number or letter, and what it scored.
  final String label, zone;
  final String semanticLabel;

  /// Sighters are square, scoring shots round.
  final bool square;
  final bool excluded, differs, selected, outlined;
  final VoidCallback onTap;

  /// The number is small and set apart, so that shot 10 scoring 5 does not
  /// read as 105.
  Widget _text(BuildContext context, Color color) {
    final theme = Theme.of(context).textTheme;
    final big = theme.titleMedium!.copyWith(color: color);
    if (zone.isEmpty) return Text(label, style: big);
    final small = theme.labelSmall!.copyWith(color: color);
    final last = label.length - 1;
    return Text.rich(
      TextSpan(
        style: small,
        children: [
          TextSpan(text: label.substring(0, last)),
          // The gap goes after the last figure only.
          TextSpan(
            text: label.substring(last),
            style: const TextStyle(letterSpacing: 5),
          ),
          TextSpan(
            text: zone,
            style: big.copyWith(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(square ? 4 : 100);
    BoxDecoration ring(double width, Color color) => BoxDecoration(
      borderRadius: radius,
      border: Border.all(color: color, width: width),
    );
    return Semantics(
      button: true,
      selected: selected,
      label: semanticLabel,
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          child: Container(
            margin: const EdgeInsets.all(2),
            padding: const EdgeInsets.all(2),
            // The outer ring of a shot left out of the group.
            decoration: excluded ? ring(1.5, colors.onSurface) : null,
            child: Container(
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: ring(
                outlined ? 3 : 1,
                outlined ? colors.primary : colors.outline,
              ).copyWith(color: selected ? colors.primary : null),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _text(
                    context,
                    selected ? colors.onPrimary : colors.onSurface,
                  ),
                  if (differs)
                    Padding(
                      key: const ValueKey('differs'),
                      padding: const EdgeInsets.only(left: 3),
                      child: Icon(
                        Icons.circle,
                        size: 6,
                        color: selected ? colors.onPrimary : colors.onSurface,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
