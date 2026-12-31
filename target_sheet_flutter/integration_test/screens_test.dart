/// Visits every screen in one theme and has the host take a picture of each.
/// Run by `test_driver/m2.dart`, which writes the theme into the `theme` file.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:target_sheet/data/repositories/settings_repository.dart';
import 'package:target_sheet/main.dart' as app;
import 'package:target_sheet/state/providers.dart';
import 'package:target_sheet/ui/value_stepper.dart';
import 'package:targetsheet_core/core.dart';

import 'support.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('every screen', (tester) async {
    final theme = ThemeChoice.values.byName(
      (await appFile('theme')).readAsStringSync().trim(),
    );
    Future<void> snap(String name) => screenshot(tester, name);

    /// Closes the sheet, dialog or page on top.
    Future<void> back() async {
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
    }

    /// Scrolls whatever is under [finder] to its end.
    Future<void> toEnd(Finder finder) async {
      await tester.drag(finder, const Offset(0, -1500), warnIfMissed: false);
      await tester.pumpAndSettle();
    }

    Future<void> more(String item) async {
      await tapText(tester, 'More');
      await tapText(tester, item);
    }

    final start = find.widgetWithText(FilledButton, 'Start');

    app.main();
    await waitFor(tester, find.text('I understand'));
    final settings = containerOf(tester).read(settingsRepositoryProvider);
    await settings.save((await settings.watch().first).copyWith(theme: theme));
    await tester.pumpAndSettle();

    await snap('01_first_run');
    await tapText(tester, 'ICFRA / NRAA');
    await tapText(tester, 'I understand');
    await waitFor(tester, find.text('Your shoots will appear here.'));
    await snap('02_shoot_empty');

    await tapText(tester, 'Enter a past shoot');
    await snap('03_past_sheet');
    await tap(tester, find.byKey(const ValueKey('date')));
    await snap('04_date_picker');
    await tapText(tester, 'OK');
    await snap('05_time_picker');
    await back();
    await back();

    await tapText(tester, 'New series');
    await snap('06_new_series_sheet');
    await tapText(tester, '600y');
    await toEnd(find.text('Sighters'));
    await snap('07_new_series_sheet_end');
    await tap(tester, start);
    await waitFor(tester, target);
    await snap('08_plot_empty');

    await tap(
      tester,
      find
          .descendant(
            of: find.byWidgetPredicate(
              (w) => w is ValueStepper && w.label == 'Wind',
            ),
            matching: find.byType(InkWell),
          )
          .at(1),
    );
    await tester.pump(const Duration(seconds: 1));
    await snap('08a_wind_keypad');
    await tapText(tester, 'Cancel');

    final finger = await tester.startGesture(
      onTarget(tester, const ModelPoint(150, 120)),
    );
    await tester.pump();
    await snap('09_plot_placing');
    await finger.cancel();
    await tester.pumpAndSettle();

    await step(tester, 'elev-null', Icons.add, 3);
    await step(tester, 'wind-null', Icons.remove, 2);
    await shoot(tester, const ModelPoint(0, 0));
    await shoot(tester, const ModelPoint(0, -110));
    await tap(tester, inKey('values', find.text('4')));
    await tester.ensureVisible(find.text('Convert:'));
    await snap('10_plot_conversion');

    await shoot(tester, const ModelPoint(110, 60));
    await shoot(tester, const ModelPoint(-200, 90));
    await shoot(tester, const ModelPoint(40, -30));
    await snap('11_plot_shots');
    await toEnd(find.byKey(const ValueKey('values')));
    await snap('12_plot_shots_lower');

    // Large screens always show the graphs and have no button for them.
    if (find.text('Graphs').evaluate().isNotEmpty) {
      await tapText(tester, 'Graphs');
      await snap('13_plot_graphs');
      // The lower of the two graphs.
      await tester.dragFrom(
        tester.getCenter(find.text('More')) - const Offset(0, 80),
        const Offset(0, -1500),
      );
      await tester.pumpAndSettle();
      await snap('14_plot_graphs_end');
      await tapText(tester, 'Graphs');
    }

    await tapText(tester, 'More');
    await snap('15_more_menu');
    await toEnd(find.text('Series details'));
    await snap('16_more_menu_end');
    await tapText(tester, 'Series details');
    await snap('17_series_details');
    await toEnd(find.text('Title'));
    await snap('18_series_details_end');
    await back();
    await more('Change target');
    await snap('19_change_target');
    await back();
    await more('Add shot by value');
    await snap('20_add_by_value');
    await back();
    await more('Conversion');
    await snap('21_conversion_dialog');
    await back();
    await more('Discard series');
    await snap('22_discard_confirm');
    await tapText(tester, 'Keep');

    await tap(tester, find.byTooltip('Shot menu'));
    await snap('23_shot_menu');
    await tapText(tester, 'Note');
    await snap('24_note_dialog');
    await tapText(tester, 'Cancel');
    await back();
    await tap(tester, find.byKey(const ValueKey('shot-0')));
    await snap('25_plot_shot_open');
    await tap(tester, find.byKey(const ValueKey('shot-next')));
    await tapText(tester, 'Done');
    await snap('26_finish_shots_missing');
    await back();

    await tap(tester, find.byType(BackButton));
    await waitFor(tester, find.text('Resume'));
    await snap('27_shoot_in_progress');
    await tapText(tester, 'New series');
    await tap(tester, start);
    await snap('28_series_already_open');
    await tapText(tester, 'Cancel');

    await tapText(tester, 'Resume');
    await waitFor(tester, target);
    // Three of ten are scored; "None" converted when the first one landed.
    for (var i = 0; i < 7; i++) {
      await shoot(tester, ModelPoint(-90.0 + 30 * i, 50.0 - 15 * i));
    }
    await shoot(tester, const ModelPoint(0, 200));
    await snap('29_plot_complete');
    // Let the message go.
    await tester.pump(const Duration(seconds: 5));
    await tapText(tester, 'Done');
    await snap('30_finish_sheet');
    await tap(tester, find.widgetWithText(FilledButton, 'Finish'));
    await waitFor(tester, find.textContaining('Today:'));
    await snap('31_shoot_history');

    Future<void> tab(String name) => tap(
      tester,
      find.descendant(
        of: find.byWidgetPredicate(
          (w) => w is NavigationBar || w is NavigationRail,
        ),
        matching: find.text(name),
      ),
    );
    await tab('Book');
    await snap('31a_book');
    await tap(
      tester,
      find.byWidgetPredicate((w) => '${w.key}'.startsWith("[<'series-")).first,
    );
    await snap('31b_series_page');
    await toEnd(find.byType(SingleChildScrollView).hitTestable().last);
    await snap('31c_series_page_end');
    if (find.byType(NavigationBar).hitTestable().evaluate().isEmpty &&
        find.byType(NavigationRail).hitTestable().evaluate().isEmpty) {
      await back();
    }
    await tab('Rifles');
    await snap('31d_rifles');
    await tapText(tester, 'My rifle');
    await snap('31e_rifle_page');
    await tap(tester, find.byTooltip('Add setting').first);
    await snap('31f_sight_form');
    await back();
    await back();
    await tab('Shoot');
    await tap(tester, find.byTooltip('Settings').hitTestable());
    await snap('31g_settings');
    await back();

    await tapText(tester, 'Enter a past shoot');
    await tap(tester, start);
    await waitFor(tester, target);
    await snap('32_quick_table_empty');
    await shoot(tester, const ModelPoint(60, 40));
    for (final value in ['5', 'V', '4', '5']) {
      await tap(tester, inKey('values', find.text(value)));
    }
    await snap('33_quick_table');
    await toEnd(find.byKey(const ValueKey('values')));
    await snap('34_quick_table_end');

    // Landscape, with the past shoot and then with a live one.
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
    ]);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    await snap('35_landscape_quick_table');
    await tap(tester, find.byType(BackButton));
    await waitFor(tester, find.text('Resume'));
    await snap('36_landscape_shoot');
    await tapText(tester, 'Resume');
    await more('Discard series');
    await tapText(tester, 'Discard');
    await tapText(tester, 'New series');
    await snap('37_landscape_new_series');
    await tap(tester, start);
    await waitFor(tester, target);
    await shoot(tester, const ModelPoint(0, 0));
    await shoot(tester, const ModelPoint(150, -100));
    await snap('38_landscape_plot');
    await SystemChrome.setPreferredOrientations([]);
  });
}
