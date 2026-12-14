import 'package:flutter/widgets.dart' show Locale, Size;
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_widgetbook/kit/docs/catalog_text.dart';
import 'package:stratum_ui_widgetbook/kit/docs/catalog_usage.dart';
import 'package:stratum_ui_widgetbook/kit/docs/usage_box.dart';
import 'package:widgetbook/widgetbook.dart' show Component, WidgetbookState;

import '../support/open_catalog_path.dart';
import 'render_cases.dart';

const _localeName = 'th';
const _locale = Locale(_localeName);

const _toolbar = {
  'viewport': {'name': 'mobile'},
  'locale': {'name': _localeName},
};

/// The window a Docs page opens in; a story takes the toolbar's viewport.
const _docsWindow = Size(390, 844);

/// Long enough for a timer a page starts at build to fire.
const _lateWindow = Duration(seconds: 1);

/// Opens [c] in a catalog of its component alone under [toolbar], and fails
/// when the route does not reach the case's own page, or the page throws, even
/// after the first frame, or leaves a route on the root navigator.
///
/// A Docs page also taps each Run button once.
Future<void> expectOpens(
  WidgetTester tester,
  RenderCase c, {
  Map<String, Map<String, String>> toolbar = _toolbar,
}) async {
  final state = await openCatalogPath(
    tester,
    c.route,
    toolbar: toolbar,
    catalog: [c.component],
    windowSize: c.kind == RenderKind.docs ? _docsWindow : null,
  );
  _expectReached(state, c);
  if (c.kind == RenderKind.docs) await _tapRunButtons(tester);
  await tester.pump(_lateWindow);
  expect(tester.takeException(), isNull, reason: c.label);
}

/// Fails when the app opened on another page than [c]'s: an unresolved route
/// opens the home page, and a repeated name opens the first of its twins.
void _expectReached(WidgetbookState state, RenderCase c) {
  final reached = switch (c.kind) {
    RenderKind.story => identical(state.story, c.story),
    RenderKind.scenario => identical(state.scenario, c.scenario),
    RenderKind.docs =>
      state.docs != null && identical(state.component, c.component),
  };
  if (!reached) {
    fail(
      '"${c.route}" did not open its own page; the app is at '
      '"${state.path}", which holds ${state.activeNode?.data.runtimeType}.',
    );
  }
}

/// Taps each Run button of a Docs page once, and fails unless the page draws
/// one for each of its Run examples.
Future<void> _tapRunButtons(WidgetTester tester) async {
  final runs = find.text(CatalogText.run.resolve(_locale));
  final count = runs.evaluate().length;
  expect(
    count,
    _runExampleCount(tester),
    reason: 'Run buttons drawn, against Run examples on the page',
  );
  for (var i = 0; i < count; i++) {
    await tester.ensureVisible(runs.at(i));
    final target = runs.at(i).hitTestable();
    expect(target, findsOneWidget, reason: 'a Run button no tap can reach');
    await tester.tap(target);
    await tester.pump();
    await tester.pump(_lateWindow);
  }
}

int _runExampleCount(WidgetTester tester) => find
    .byType(UsageBox)
    .evaluate()
    .where((box) => (box.widget as UsageBox).usage is RunUsage)
    .length;

/// Declares one test per case of [section], named by its label.
void renderSection(List<Component> section) {
  for (final c in renderCases(section)) {
    testWidgets(c.label, (tester) => expectOpens(tester, c));
  }
}
