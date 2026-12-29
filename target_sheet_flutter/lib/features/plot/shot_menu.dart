import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:targetsheet_core/core.dart';

import '../../state/session.dart';
import 'dialogs.dart';

Future<void> showShotMenu(BuildContext context, String shotId) =>
    showScrollingSheet<void>(context, (_) => _ShotMenu(shotId));

class _ShotMenu extends ConsumerWidget {
  const _ShotMenu(this.shotId);

  final String shotId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final series = ref.watch(seriesSessionProvider).value;
    final shot = series?.shots.where((s) => s.id == shotId).firstOrNull;
    if (series == null || shot == null) return const SizedBox.shrink();
    final session = ref.read(seriesSessionProvider.notifier);
    final x = shot.xMm, y = shot.yMm;
    // Moving a shot needs its target, to score it again.
    final movable = x != null && faceById(series.faceId) != null;
    final distance = Distance(series.distanceValue, series.distanceUnit);

    void move(int right, int up) {
      final to = nudged(ModelPoint(x!, y!), distance, right: right, up: up);
      session.updateShot(shot.copyWith(xMm: () => to.xMm, yMm: () => to.yMm));
    }

    Widget nudge(String label, IconData icon, int right, int up) =>
        IconButton.outlined(
          tooltip: label,
          style: IconButton.styleFrom(minimumSize: const Size(56, 56)),
          onPressed: movable ? () => move(right, up) : null,
          icon: Icon(icon),
        );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [
            const Text('Nudge'),
            nudge('Nudge left', Icons.arrow_back, -1, 0),
            nudge('Nudge up', Icons.arrow_upward, 0, 1),
            nudge('Nudge down', Icons.arrow_downward, 0, -1),
            nudge('Nudge right', Icons.arrow_forward, 1, 0),
          ],
        ),
        SwitchListTile(
          title: const Text('Leave out of group'),
          value: shot.excludedFromGroup,
          onChanged: (out) =>
              session.updateShot(shot.copyWith(excludedFromGroup: out)),
        ),
        ListTile(
          title: const Text('Use the plotted value'),
          enabled: shot.signalledZone != null && x != null,
          onTap: () =>
              session.updateShot(shot.copyWith(signalledZone: () => null)),
        ),
        ListTile(
          title: const Text('Note'),
          subtitle: shot.note.isEmpty ? null : Text(shot.note),
          onTap: () async {
            final note = await showDialog<String>(
              context: context,
              builder: (_) => _NoteDialog(shot.note),
            );
            if (note != null && context.mounted) {
              session.updateShot(shot.copyWith(note: note));
            }
          },
        ),
        ListTile(
          title: const Text('Delete shot'),
          onTap: () {
            Navigator.pop(context);
            session.deleteShot(shotId);
          },
        ),
      ],
    );
  }
}

class _NoteDialog extends StatefulWidget {
  const _NoteDialog(this.note);

  final String note;

  @override
  State<_NoteDialog> createState() => _NoteDialogState();
}

class _NoteDialogState extends State<_NoteDialog> {
  late final _text = TextEditingController(text: widget.note);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: const Text('Note'),
    content: TextField(controller: _text, autofocus: true, maxLines: null),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(context, _text.text),
        child: const Text('Save'),
      ),
    ],
  );
}
