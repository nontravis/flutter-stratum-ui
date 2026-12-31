import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/model/breadcrumb/stratum_breadcrumb_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/control/close_button/close_button.dart';
import 'package:flutter_stratum_ui/src/components/control/filter_button/filter_button.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/control/sort_button/sort_button.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge.dart';
import 'package:flutter_stratum_ui/src/components/navigation/breadcrumb/breadcrumb.dart';
import 'package:flutter_stratum_ui/src/components/navigation/breadcrumb/breadcrumb_fit.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/title_top_navigation.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_actions.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_clip_focus.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_end.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_options.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_slots.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_title_split.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

/// The view of a phone.
const phoneView = Size(400, 800);

/// How far two widths may differ and still count as equal.
const sweepTolerance = 0.5;

/// The messages the bar named [widgetName] reports while building; any other
/// error still reaches the test.
List<String> captureReports(String widgetName) {
  final reports = <String>[];
  final previous = FlutterError.onError;
  FlutterError.onError = (details) {
    final message = details.exceptionAsString();
    if (message.startsWith('$widgetName: ')) {
      reports.add(message);
    } else {
      previous?.call(details);
    }
  };
  addTearDown(() => FlutterError.onError = previous);
  return reports;
}

/// Pumps [host] in a view of [view].
Future<void> pumpHost(
  WidgetTester tester,
  Widget host, {
  Size view = phoneView,
}) async {
  tester.view.physicalSize = view;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(host);
}

/// Pumps [bar] in the themed host, in a view of [view] when given.
Future<void> pumpBar(
  WidgetTester tester,
  Widget bar, {
  Size? view,
  TextDirection textDirection = TextDirection.ltr,
  StratumThemeData? theme,
}) async {
  if (view != null) {
    tester.view.physicalSize = view;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }
  await tester.pumpWidget(
    themedHost(bar, textDirection: textDirection, theme: theme),
  );
}

Widget localizedHost(
  Widget bar, {
  Locale locale = const Locale('en'),
  TextDirection textDirection = TextDirection.ltr,
}) => themedHost(
  Localizations(
    locale: locale,
    delegates: const [DefaultWidgetsLocalizations.delegate],
    child: Directionality(textDirection: textDirection, child: bar),
  ),
  textDirection: textDirection,
);

/// [bar] under the app's default Tab keys, in a focused scope so the first
/// Tab press reaches the keys.
Widget keyboardHost(
  Widget bar, {
  TextDirection textDirection = TextDirection.ltr,
}) => themedHost(
  Shortcuts(
    shortcuts: WidgetsApp.defaultShortcuts,
    child: Actions(
      actions: WidgetsApp.defaultActions,
      child: FocusScope(autofocus: true, child: bar),
    ),
  ),
  textDirection: textDirection,
);

/// A focus stop the bar's slot holds, named [node]'s debug label.
Widget focusStop(FocusNode node) =>
    Focus(focusNode: node, child: const SizedBox(width: 40, height: 40));

/// Presses Tab [count] times and returns the debug label each press reaches.
Future<List<String?>> tabLabels(WidgetTester tester, int count) async {
  final labels = <String?>[];
  for (var step = 0; step < count; step++) {
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    labels.add(FocusManager.instance.primaryFocus?.debugLabel);
  }
  return labels;
}

/// The tap target guideline of [platform].
AccessibilityGuideline guidelineOf(TargetPlatform platform) =>
    switch (platform) {
      TargetPlatform.android => androidTapTargetGuideline,
      TargetPlatform.iOS => iOSTapTargetGuideline,
      _ => const MinimumTapTargetGuideline(size: Size(24, 24), link: ''),
    };

/// The semantics nodes under [node], itself first, in tree order.
List<SemanticsNode> nodesUnder(SemanticsNode node) {
  final nodes = <SemanticsNode>[];
  void visit(SemanticsNode current) {
    nodes.add(current);
    current.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  visit(node);
  return nodes;
}

bool isButtonNode(SemanticsNode node) =>
    node.getSemanticsData().flagsCollection.isButton;

/// [host] under a text scale of [scale].
Widget scaledBy(Widget host, double scale) => MediaQuery(
  data: MediaQueryData(textScaler: TextScaler.linear(scale)),
  child: host,
);

/// A fixed 40 x 40 stand-in for a part the bar holds as a plain widget.
Widget boxPart(String name) => SizedBox(key: Key(name), width: 40, height: 40);

/// A title row the sweep pumps: the bar, and where each part it draws is.
class SweepRow {
  const new({required this.name, required this.bar, required this.parts});

  final String name;
  final Widget bar;
  final Map<String, Finder> parts;

  bool get hasCenter => parts.containsKey('center');
}

/// [bar] in a row [width] px wide at the start of a wide view.
Widget inRow(Widget bar, double width) => Align(
  alignment: AlignmentDirectional.topStart,
  child: SizedBox(width: width, child: bar),
);

/// A box's rect on screen.
Rect boxRect(RenderBox box) => box.localToGlobal(Offset.zero) & box.size;

/// A plain focus stop the bar holds as a part, keyed [name].
Widget focusPart(String name) => Focus(
  key: Key(name),
  debugLabel: name,
  child: const SizedBox(width: 40, height: 40),
);

/// A focusable, named 40 px part.
Widget namedStop(String name, FocusNode node) => Semantics(
  label: name,
  button: true,
  child: Focus(
    key: Key(name),
    focusNode: node,
    child: const SizedBox(width: 40, height: 40),
  ),
);

/// A slot keyed [name]: a 16 px gap, then three focus stops, so a cell that
/// shows the slot's start can show some of it and none of its stops.
Widget stopRow(String name) => Row(
  key: Key(name),
  mainAxisSize: MainAxisSize.min,
  children: [
    const SizedBox(width: 16, height: 40),
    for (var index = 0; index < 3; index++) focusPart('$name$index'),
  ],
);

/// The focus nodes under [part] that take focus now.
List<FocusNode> focusableIn(WidgetTester tester, Finder part) {
  final element = tester.element(part);
  return [
    for (final node in FocusManager.instance.rootScope.descendants)
      if (node.canRequestFocus &&
          node.context is Element &&
          isWithin(node.context! as Element, element))
        node,
  ];
}

bool isWithin(Element element, Element ancestor) {
  var isWithin = identical(element, ancestor);
  if (isWithin) return true;
  element.visitAncestorElements((parent) {
    isWithin = identical(parent, ancestor);
    return !isWithin;
  });
  return isWithin;
}

/// The room on screen the bar's layout gives [part].
Rect roomOf(WidgetTester tester, Finder part) {
  final guard = find.ancestor(
    of: part,
    matching: find.byType(TopNavigationClipFocus),
  );
  return boxRect(
    tester.renderObject(guard.evaluate().isEmpty ? part : guard.first),
  );
}

/// Whether [node]'s focus rect holds some width of [row].
bool isInRow(FocusNode node, RenderBox row) =>
    node.rect.intersect(boxRect(row)).width > sweepTolerance;

/// The rect [box] paints in: its layout rect cut by every clip of an
/// end cell above it, since `getRect` knows no clip.
Rect paintedRect(RenderBox box) {
  var rect = boxRect(box);
  RenderObject child = box;
  for (var node = box.parent; node != null; node = node.parent) {
    if (node is RenderTopNavigationSlots && node.clipsOverflow) {
      rect = rect.intersect(boxRect(node));
    }
    if (node is RenderTopNavigationEnd && child is RenderBox) {
      final clip = node.clipRectOf(child);
      if (clip != null) {
        rect = rect.intersect(clip.shift(node.localToGlobal(Offset.zero)));
      }
    }
    child = node;
  }
  return rect;
}

/// Where each part of a row sits at one width.
class Snapshot {
  const new({required this.painted, required this.laidOut});

  final Map<String, Rect> painted;
  final Map<String, Rect> laidOut;

  double paintedWidth(String part) => math.max(0.0, painted[part]!.width);

  /// Whether [part] paints less than it lays out.
  bool isClipped(String part) =>
      painted[part]!.width < laidOut[part]!.width - sweepTolerance;
}

Future<Snapshot> takeSnapshot(
  WidgetTester tester,
  SweepRow row, {
  required double width,
  required TextDirection direction,
  required double scale,
}) async {
  await pumpHost(
    tester,
    scaledBy(
      localizedHost(inRow(row.bar, width), textDirection: direction),
      scale,
    ),
    view: const Size(4000, 800),
  );
  expect(
    tester.takeException(),
    isNull,
    reason: '${row.name} ${direction.name} x$scale at $width',
  );
  // Each search walks the whole tree, so a part is looked up once.
  final boxes = row.parts.map(
    (name, part) => MapEntry(name, tester.renderObject<RenderBox>(part)),
  );
  return Snapshot(
    painted: boxes.map((name, box) => MapEntry(name, paintedRect(box))),
    laidOut: boxes.map((name, box) => MapEntry(name, boxRect(box))),
  );
}

/// A minimize button in the look the bar asks for.
const barMinimizeButton = StratumIconButton(
  icon: Icons.minimize,
  semanticLabel: 'Minimize',
  style: StratumButtonStyle.ghost,
  size: WidgetSize.large,
  onPressed: noop,
);

/// Pumps [bar] in the themed host, in a [view] at [textScale].
Future<void> pumpWide(
  WidgetTester tester,
  Widget bar, {
  Size view = wideView,
  StratumThemeData? theme,
  double textScale = 1,
  TextDirection textDirection = TextDirection.ltr,
}) async {
  tester.view.physicalSize = view;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
      child: themedHost(bar, theme: theme, textDirection: textDirection),
    ),
  );
}

/// A desktop title bar at the normal position with [title] and [breadcrumbs]
/// and the title parts passed.
StratumTitleTopNavigation titleBar({
  String title = pageTitle,
  StratumBreadcrumb? breadcrumbs,
  Widget? icon,
  StratumBadge? badge,
  Widget? infoButton,
  StratumIconButton? minimizeButton,
  WindowSize window = WindowSize.desktop,
}) => StratumTitleTopNavigation(
  windowSize: window,
  fullWidth: true,
  title: title,
  icon: icon,
  badge: badge,
  infoButton: infoButton,
  breadcrumbs: breadcrumbs,
  minimizeButton: minimizeButton,
);

/// The part keyed [name] in the title bar.
Finder byKeyInBar(String name) => inBar(find.byKey(partKey(name)));

/// [finder] inside the title bar.
Finder inBar(Finder finder) => find.descendant(of: barFinder, matching: finder);

/// A bar that passes only the parts named in [parts], so a look is given
/// nothing it does not draw.
StratumTitleTopNavigation partsBar({
  required WindowSize window,
  StratumTopNavigationPosition position = StratumTopNavigationPosition.normal,
  bool fullWidth = true,
  Set<String> parts = const {},
  bool showSubMenu = false,
  Widget? center,
  Widget? right,
}) => StratumTitleTopNavigation(
  windowSize: window,
  position: position,
  fullWidth: fullWidth,
  title: parts.contains('title') ? pageTitle : null,
  onBack: parts.contains('back') ? noop : null,
  center: center,
  icon: parts.contains('icon')
      ? const Icon(Icons.home, key: Key('icon'))
      : null,
  badge: parts.contains('badge') ? betaBadge : null,
  breadcrumbs: parts.contains('breadcrumbs') ? shortTrail : null,
  minimizeButton: parts.contains('minimize') ? barMinimizeButton : null,
  infoButton: parts.contains('info') ? boxPart('info') : null,
  actions: StratumTopNavigationActions(
    right: right,
    sortButton: parts.contains('sort') ? barSortButton : null,
    filterButton: parts.contains('filter') ? barFilterButton : null,
    closeButton: parts.contains('close') ? barCloseButton : null,
    searchButton: parts.contains('search') ? boxPart('search') : null,
    moreButton: parts.contains('more') ? boxPart('more') : null,
    showSubMenu: showSubMenu,
  ),
);

/// How far two layout positions may differ and still count as equal.
const double layoutTolerance = 0.01;

/// A trail of two sections.
const shortTrail = StratumBreadcrumb(
  items: [
    StratumBreadcrumbItem(label: 'Home', onPressed: noop),
    StratumBreadcrumbItem(label: 'Docs'),
  ],
);

/// A badge.
const betaBadge = StratumBadge(label: 'Beta');

/// A close button.
const barCloseButton = StratumCloseButton(
  semanticLabel: 'Close',
  onPressed: noop,
);

/// A filter button.
const barFilterButton = StratumFilterButton(
  semanticLabel: 'Filter',
  onPressed: noop,
);

/// A sort button.
const barSortButton = StratumSortButton(semanticLabel: 'Sort', onPressed: noop);

/// The key of the part [name].
Key partKey(String name) => Key(name);

/// A title long enough to be cut in a narrow row.
const longPageTitle = 'A very long page title for the settings area of the app';

/// A short page title.
const pageTitle = 'Settings';

/// The view of a desktop wide enough for every part.
const wideView = Size(1600, 800);

/// The title bar under test.
Finder get barFinder => find.byType(StratumTitleTopNavigation);

/// A callback that does nothing.
void noop() {}

/// The drawn side of an end button.
const actionSide = 40.0;

/// The fitted trail of the title bar.
RenderBreadcrumbFitRow breadcrumbFitRow(WidgetTester tester) => tester
    .renderObject<RenderBreadcrumbFitRow>(inBar(find.byType(BreadcrumbFitRow)));

/// The split of the trail and the title group of the title bar.
RenderTopNavigationTitleSplit titleSplit(WidgetTester tester) =>
    tester.renderObject<RenderTopNavigationTitleSplit>(
      inBar(find.byType(TopNavigationTitleSplit)),
    );

/// The number of sections in the trail the split tests use.
const sectionCount = 6;

/// The messages the title bar reports while building.
List<String> titleReports() => captureReports('StratumTitleTopNavigation');

/// The widths a give-way sweep steps through, from a full row down to 0.
final List<double> bareWidths = [
  3000,
  2000,
  for (var width = 1400.0; width > 300; width -= 60) width,
  for (var width = 300.0; width > 60; width -= 20) width,
  for (var width = 60.0; width > 0; width -= 6) width,
  0,
];

/// The color of the box the bar [bar] finds paints.
Color paintedFill(WidgetTester tester, Finder bar) => tester
    .widgetList<DecoratedBox>(
      find.descendant(of: bar, matching: find.byType(DecoratedBox)),
    )
    .map((box) => box.decoration)
    .whereType<StyleDecoration>()
    .map((decoration) => decoration.color)
    .whereType<Color>()
    .first;
