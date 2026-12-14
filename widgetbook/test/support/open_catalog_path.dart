import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/shell/catalog_config.dart';
import 'package:widgetbook/src/core/widgetbook_app.dart';
import 'package:widgetbook/src/core/workbench/workbench.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import 'catalog_theme.dart';

const _defaultWindow = Size(1200, 800);

/// Opens the catalog route [path] (a story, a scenario, or a Docs page) in
/// [catalog] with [toolbar] set, and returns the state the app opened with.
/// Fails when a route sits on Widgetbook's root navigator, then or on any
/// later frame.
///
/// [toolbar] sets toolbar addons by their query key, each to that addon's own
/// query fields: `{'viewport': {'name': 'desktop'}}`,
/// `{'locale': {'name': 'th'}}`, `{'right-to-left': {'enabled': 'true'}}`.
/// A value that does not decode to itself fails, as the addon would fall back
/// to its default and the test would pass on the wrong setting.
///
/// The state's `story`, `scenario`, and `docs` tell which page [path]
/// resolved to; a path that resolves to none opens the home page, which this
/// does not fail on.
///
/// [catalog] holds the pages the test opens, so its imports name each one.
///
/// [windowSize] is the window the app opens in, 1200x800 when null; below
/// 840 px wide Widgetbook switches to its phone layout, whose workbench fills
/// the window. A Docs page sits outside the viewport addon, so only the window
/// sets its width.
///
/// A frame callback does the later check, as a test teardown runs after the
/// tree is gone; so a route opened by a test's last action shows only if the
/// test pumps after it. A test that expects the failure takes it with
/// `tester.takeException()`.
///
/// Uses `dart:io` through the theme loader, so it runs on the VM only.
Future<WidgetbookState> openCatalogPath(
  WidgetTester tester,
  String path, {
  Map<String, Map<String, String>> toolbar = const {},
  required List<Component> catalog,
  Size? windowSize,
}) async {
  tester.view.physicalSize = windowSize ?? _defaultWindow;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final set = await loadDefaultThemeSet();
  final route = Uri(
    path: '/',
    queryParameters: {
      'path': path,
      for (final MapEntry(:key, :value) in toolbar.entries)
        key: QueryGroup(value).toParam(),
    },
  ).toString();
  final config = catalogConfig(
    components: catalog,
    themes: {'default': set},
    initialRoute: route,
  );
  _expectToolbar(config.addons ?? const [], toolbar);
  NavigatorState? rootNavigator;
  var watching = true;
  var reported = false;
  tester.binding.addPersistentFrameCallback((_) {
    final navigator = rootNavigator;
    if (!watching || reported || navigator == null) return;
    if (!navigator.mounted || !navigator.canPop()) return;
    reported = true;
    _expectNoRootRoute(navigator, path);
  });
  addTearDown(() => watching = false);
  await tester.pumpWidget(WidgetbookApp(key: UniqueKey(), config: config));
  await _settle(tester);

  rootNavigator = Navigator.of(_workbench(tester), rootNavigator: true);
  _expectNoRootRoute(rootNavigator, path);
  return WidgetbookState.of(_workbench(tester));
}

/// Fails when a [toolbar] value did not reach its addon: the addon is not on
/// the toolbar, or it reads the value as another one.
void _expectToolbar(
  List<Addon<dynamic>> toolbarAddons,
  Map<String, Map<String, String>> toolbar,
) {
  final addons = {for (final addon in toolbarAddons) addon.groupName: addon};
  for (final MapEntry(:key, :value) in toolbar.entries) {
    final addon = addons[key];
    if (addon == null) {
      fail('No toolbar addon "$key"; there are ${addons.keys}.');
    }
    final group = QueryGroup(value);
    expect(
      addon.valueToQueryGroup(addon.valueFromQueryGroup(group)).toParam(),
      group.toParam(),
      reason: 'Toolbar "$key" did not decode $value.',
    );
  }
}

/// The element of Widgetbook's workbench, the one page of its root navigator;
/// no public widget sits in that page.
BuildContext _workbench(WidgetTester tester) =>
    // ignore: invalid_use_of_internal_member
    tester.element(find.byType(Workbench));

const _settleStep = Duration(milliseconds: 16);
const _settleBound = Duration(seconds: 2);

const _imageLoadStep = Duration(milliseconds: 10);
const _imageLoadBound = Duration(seconds: 5);

/// Pumps at least one [_settleStep], then until no frame is scheduled, or
/// [_settleBound] passes; then, while pictures are still loading, waits for
/// them in real time (up to [_imageLoadBound]) and settles again.
///
/// The first step advances fake time, so a ready timer fires even when no
/// frame is scheduled. Unlike `pumpAndSettle`, it does not throw on an
/// animation that loops without end, such as a spinner or a shimmer.
Future<void> _settle(WidgetTester tester) async {
  await _pumpUntilIdle(tester);
  if (imageCache.pendingImageCount == 0) return;
  await _awaitPendingImages(tester);
  await _pumpUntilIdle(tester);
}

Future<void> _pumpUntilIdle(WidgetTester tester) async {
  var elapsed = Duration.zero;
  do {
    await tester.pump(_settleStep);
    elapsed += _settleStep;
  } while (tester.binding.hasScheduledFrame && elapsed < _settleBound);
}

/// Asset pictures load through real I/O, which fake time never advances, so a
/// loading placeholder's ticker would stay scheduled until a real wait ends.
Future<void> _awaitPendingImages(WidgetTester tester) async {
  var waited = Duration.zero;
  while (imageCache.pendingImageCount > 0 && waited < _imageLoadBound) {
    await tester.runAsync(() => Future<void>.delayed(_imageLoadStep));
    waited += _imageLoadStep;
  }
}

/// Fails when a route sits on Widgetbook's [rootNavigator] above its one
/// page, for the route at [path].
///
/// A route pushed there (a `showDialog` with the default root navigator)
/// escapes every toolbar setting, and no wrapper can intercept it, so a story
/// opens its routes with `useRootNavigator: false`. A [rootNavigator] no
/// longer mounted passes, as it holds no route.
void _expectNoRootRoute(NavigatorState rootNavigator, String path) {
  if (!rootNavigator.mounted) return;
  if (rootNavigator.canPop()) {
    fail(
      'Story "$path" left a route on the root navigator. Open it with '
      '`useRootNavigator: false` so it stays under the toolbar settings.',
    );
  }
}
