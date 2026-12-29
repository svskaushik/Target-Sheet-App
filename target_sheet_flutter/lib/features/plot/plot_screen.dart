/// The plot screen (04 §5).
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:targetsheet_core/core.dart';

import '../../data/repositories/settings_repository.dart';
import '../../rendering/graphs/shot_graph.dart';
import '../../rendering/target/target_style.dart';
import '../../rendering/target/view_controller.dart';
import '../../rendering/target/view_transform.dart';
import '../../state/save_queue.dart';
import '../../state/session.dart';
import '../../ui/choice_row.dart';
import '../../ui/score_text.dart';
import '../../ui/status_banner.dart';
import 'controls.dart';
import 'dialogs.dart';
import 'finish/finish_sheet.dart';
import 'more_menu.dart';
import 'plot_providers.dart';
import 'quick_table/quick_table.dart';
import 'series_details.dart';
import 'shot_strip.dart';
import 'shot_table.dart';
import 'target_pad.dart';
import 'wide/wide_layout.dart';

/// The smallest the target shrinks to on a phone.
const double _minTarget = 280;

/// What the lower part is left with, if possible, and at the very least.
const double _wantedLower = 160, _minLower = 96;

/// An upright tablet has height to spare for the values, call and sight rows,
/// so that logging a shot and changing a sight need no scrolling.
const double _wantedLowerTablet = 360;

/// Shows the series of [seriesSessionProvider], and leaves when it closes.
class PlotScreen extends ConsumerStatefulWidget {
  const PlotScreen({super.key});

  @override
  ConsumerState<PlotScreen> createState() => _PlotScreenState();
}

class _PlotScreenState extends ConsumerState<PlotScreen>
    with WidgetsBindingObserver {
  final _view = ViewController();
  final _transform = ValueNotifier<ViewTransform?>(null);
  final _padKey = GlobalKey();

  /// Null until a shot is tapped in the strip.
  String? _openId;

  /// The next shot logged is an extra sighter.
  bool _extra = false;
  bool _graphs = false;

  late final Future<void> Function(bool) _wakeLock;
  bool _awake = false;
  bool _inForeground = true;

  SeriesSession get _session => ref.read(seriesSessionProvider.notifier);
  Series? get _series => ref.read(seriesSessionProvider).value;

  @override
  void initState() {
    super.initState();
    _wakeLock = ref.read(wakeLockProvider);
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _setAwake(false);
    _transform.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _inForeground = state == AppLifecycleState.resumed;
    _syncAwake();
  }

  /// Live shoots in progress only (04 §5.6).
  void _syncAwake() {
    final series = _series;
    final settings = ref.read(plotSettingsProvider).value;
    _setAwake(
      _inForeground &&
          (settings?.keepAwake ?? false) &&
          series?.entryMode == EntryMode.live &&
          series?.status == SeriesStatus.inProgress,
    );
  }

  void _setAwake(bool on) {
    if (on == _awake) return;
    _awake = on;
    // A device that cannot do this just sleeps as usual.
    _wakeLock(on).catchError((Object _) {});
  }

  void _log(ModelPoint point) {
    _session.logShot(point, extraSighter: _extra);
    setState(() => _extra = false);
  }

  void _moveShot(String id, ModelPoint to) {
    final shot = _series!.shots.firstWhere((s) => s.id == id);
    _session.updateShot(shot.copyWith(xMm: () => to.xMm, yMm: () => to.yMm));
  }

  /// Leaving a finished series goes back to the one in progress.
  void _popped(Series? series) {
    if (series?.status == SeriesStatus.finished) _session.closeEdit();
  }

  void _leave() => Navigator.of(context).maybePop();

  Future<void> _done() async {
    final series = _series!;
    if (series.status == SeriesStatus.finished) return _leave();
    var number = series.targetNumber, notes = series.notes;
    final session = _session;
    final finish = await showScrollingSheet<bool>(
      context,
      (_) => FinishSheet(
        targetNumber: number,
        notes: notes,
        onTargetNumber: (text) => number = text,
        onNotes: (text) => notes = text,
      ),
    );
    if (!mounted || _series?.id != series.id) return;
    // Typed text is kept however the sheet was closed.
    await session.updateDetails(targetNumber: number, notes: notes);
    if ((finish ?? false) && mounted) {
      session.finish();
      _leave();
    }
  }

  Future<void> _more() async {
    final action = await showMoreMenu(
      context,
      series: _series!,
      extraArmed: _extra,
      canRedo: _session.canRedo,
    );
    if (action == null || !mounted) return;
    switch (action) {
      case MoreAction.addByValue:
        await _addByValue();
      case MoreAction.extraSighter:
        setState(() {
          _extra = !_extra;
          _openId = null;
        });
      case MoreAction.goToScore:
        _session.skipSighters();
      case MoreAction.conversion:
        await _changeConversion();
      case MoreAction.details:
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            fullscreenDialog: true,
            builder: (_) => SeriesDetails(series: _series!),
          ),
        );
      case MoreAction.changeTarget:
        await _changeTarget();
      case MoreAction.redo:
        _session.redo();
      case MoreAction.discard:
        final yes = await confirm(
          context,
          message: 'Discard this unfinished series?',
          action: 'Discard',
          cancel: 'Keep',
        );
        if (!yes || !mounted) return;
        _session.discard();
        _leave();
    }
  }

  Future<T?> _choose<T>(String title, List<Choice<T>> choices, T? selected) =>
      showDialog<T>(
        context: context,
        builder: (context) => SimpleDialog(
          title: Text(title),
          contentPadding: const EdgeInsets.all(16),
          children: [
            ChoiceRow<T>(
              choices: choices,
              selected: selected,
              onSelected: (value) => Navigator.pop(context, value),
            ),
          ],
        ),
      );

  Future<void> _addByValue() async {
    final zone = await _choose<String>('Value', zoneChoices, null);
    if (zone == null || !mounted) return;
    final shot = _session.logValue(zone, extraSighter: _extra);
    setState(() {
      _extra = false;
      _openId = null;
    });
    if (shot == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Series complete. Add an extra sighter or tap Done.'),
        ),
      );
    }
  }

  Future<void> _changeConversion() async {
    final series = _series!;
    final choice = await _choose<Conversion>(
      'Convert',
      conversionChoices(series),
      series.conversion,
    );
    if (choice == null || choice == series.conversion || !mounted) return;
    if (series.conversion != null) {
      final yes = await confirm(
        context,
        message: 'Change which sighters count?',
        action: 'Change',
      );
      if (!yes || !mounted) return;
    }
    _session.setConversion(choice);
  }

  Future<void> _changeTarget() async {
    final series = _series!;
    final id = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Change target'),
        children: [
          for (final face in currentFaces())
            SimpleDialogOption(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              onPressed: () => Navigator.pop(context, face.id),
              child: Text(face.label),
            ),
        ],
      ),
    );
    if (id == null || id == series.faceId || !mounted) return;
    if (series.shots.isNotEmpty) {
      final yes = await confirm(
        context,
        message:
            'Change the target? Values worked out from the plot are '
            'worked out again. Signalled values stay.',
        action: 'Change',
      );
      if (!yes || !mounted) return;
    }
    await _session.changeFace(id);
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(seriesSessionProvider);
    final settings =
        ref.watch(plotSettingsProvider).value ?? const AppSettings();
    final saveState = ref.watch(saveStateProvider);
    final series = session.value;
    // After the frame: this calls out to the platform.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _syncAwake();
    });

    if (series == null) {
      return Scaffold(
        appBar: AppBar(),
        body: session.isLoading
            ? const Center(child: CircularProgressIndicator())
            : null,
      );
    }

    final total = totalOf(series);
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) _popped(series);
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              _header(context, series, total),
              if (saveState == SaveState.failed)
                StatusBanner(
                  message: 'Not saved. Storage may be full.',
                  actionLabel: 'Try again',
                  onAction: () => ref.read(saveStateProvider.notifier).retry(),
                ),
              Expanded(child: _body(context, series, settings)),
              _bottomBar(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header(
    BuildContext context,
    Series series,
    ({int points, int v, int fired}) total,
  ) => Row(
    children: [
      const BackButton(),
      Expanded(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            series.faceLabel,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
      ),
      const SizedBox(width: 8),
      Flexible(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: ScoreText(
            points: total.points,
            v: total.v,
            fired: total.fired,
            of: series.countingShots,
          ),
        ),
      ),
      const SizedBox(width: 8),
    ],
  );

  /// Landscape (04 §5.2). An upright tablet stacks like a phone, or the target
  /// would be squeezed beside the controls.
  static bool _isWide(Size size) =>
      size.width > size.height &&
      (size.width >= 600 || WideLayout.isPhone(size));

  Widget _bottomBar() {
    final size = MediaQuery.sizeOf(context);
    // A large screen in landscape always shows both graphs.
    final graphsButton = !_isWide(size) || WideLayout.isPhone(size);
    Widget button(String label, VoidCallback? onPressed, {bool main = false}) {
      const style = ButtonStyle(
        minimumSize: WidgetStatePropertyAll(Size(48, 56)),
        padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 4)),
      );
      final child = FittedBox(fit: BoxFit.scaleDown, child: Text(label));
      return Expanded(
        child: Padding(
          padding: const EdgeInsets.all(2),
          child: main
              ? FilledButton(onPressed: onPressed, style: style, child: child)
              : TextButton(onPressed: onPressed, style: style, child: child),
        ),
      );
    }

    return Row(
      children: [
        button('Undo', _session.canUndo ? _session.undo : null),
        if (graphsButton)
          button(
            'Graphs',
            () => setState(() => _graphs = !_graphs),
            main: _graphs,
          ),
        button('More', _more),
        button('Done', _done),
      ],
    );
  }

  Widget _body(BuildContext context, Series series, AppSettings settings) {
    final face = faceById(series.faceId);
    final labels = shotLabels(series);
    final openIndex = series.shots.indexWhere((s) => s.id == _openId);
    final open = openIndex < 0 ? null : series.shots[openIndex];
    // A deleted shot that comes back is not open.
    if (open == null) _openId = null;
    final next = _extra ? ShotKind.extraSighter : nextShotKind(series);
    final style = settings.theme == ThemeChoice.sunlight
        ? TargetStyle.sunlight
        : TargetStyle.standard;

    final target = face == null
        ? const Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: Text(
                'This series uses a target this version does not know. '
                'Scores are kept.',
              ),
            ),
          )
        : TargetPad(
            key: _padKey,
            face: face,
            series: series,
            openShot: open,
            openLabel: open == null ? null : labels[openIndex],
            canLog: next != null,
            view: _view,
            transform: _transform,
            style: style,
            haptics: settings.haptics,
            onLog: _log,
            onMove: _moveShot,
          );

    final nextLabel = next == null ? null : nextShotLabel(series, next);
    void toggle(String id) =>
        setState(() => _openId = id == _openId ? null : id);
    void close() => setState(() => _openId = null);
    final strip = ShotStrip(
      series: series,
      openId: open?.id,
      nextLabel: nextLabel,
      onTap: toggle,
      onNext: close,
    );

    // A past shoot's quick table is its shot table.
    final table = series.entryMode == EntryMode.live
        ? ShotTable(
            series: series,
            currentId: open?.id,
            nextLabel: nextLabel,
            onShot: toggle,
            onNext: close,
          )
        : null;
    final size = MediaQuery.sizeOf(context);

    Widget controls = PlotControls(
      series: series,
      openShot: open,
      settings: settings,
    );
    if (series.entryMode != EntryMode.live) {
      controls = QuickTable(
        openShotId: open?.id,
        onOpenShot: (id) => setState(() => _openId = id),
        extraArmed: _extra,
        onExtraLogged: () => setState(() => _extra = false),
        child: controls,
      );
    }

    Widget graph(GraphAxis axis) => ValueListenableBuilder<ViewTransform?>(
      valueListenable: _transform,
      builder: (context, transform, _) => transform == null
          ? const SizedBox.shrink()
          : ShotGraph(
              series: series,
              axis: axis,
              transform: transform,
              style: style,
            ),
    );

    if (_isWide(size)) {
      return WideLayout(
        target: target,
        elevationGraph: graph(GraphAxis.elevation),
        windGraph: graph(GraphAxis.wind),
        shotStrip: strip,
        controls: controls,
        shotTable: table,
        showGraphs: _graphs,
        leftHanded: settings.leftHanded,
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final room = constraints.maxHeight - ShotStrip.heightFor(context);
        // The keyboard and the banner may take it below the usual smallest.
        final side = math.max(
          0.0,
          math.min(
            math.min(
              constraints.maxWidth,
              math.max(
                _minTarget,
                room -
                    (size.shortestSide >= 600
                        ? _wantedLowerTablet
                        : _wantedLower),
              ),
            ),
            room - _minLower,
          ),
        );
        return Column(
          children: [
            SizedBox.square(dimension: side, child: side > 0 ? target : null),
            strip,
            Expanded(
              child: SingleChildScrollView(
                // Each view starts at its own top.
                key: ValueKey(_graphs),
                // The graphs go edge to edge, to line up with the target.
                padding: _graphs
                    ? EdgeInsets.zero
                    : const EdgeInsets.symmetric(horizontal: 8),
                child: _graphs
                    ? Column(
                        children: [
                          SizedBox(
                            width: side,
                            height: 200,
                            child: graph(GraphAxis.wind),
                          ),
                          SizedBox(
                            height: side,
                            child: graph(GraphAxis.elevation),
                          ),
                        ],
                      )
                    // An upright tablet has room for every shot as well.
                    : table != null && size.shortestSide >= 600
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [controls, const Divider(), table],
                      )
                    : controls,
              ),
            ),
          ],
        );
      },
    );
  }
}
