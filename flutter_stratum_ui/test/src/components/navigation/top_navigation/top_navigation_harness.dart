import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/model/breadcrumb/stratum_breadcrumb_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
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
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_fill.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_options.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_slots.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_title_split.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_bar_fill.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_bars.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../../themes/system/system_style_fakes.dart';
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

/// The rect [box] paints in: its layout rect cut by every clip of a row or an
/// end cell above it, since `getRect` knows no clip.
Rect paintedRect(RenderBox box) {
  var rect = boxRect(box);
  RenderObject child = box;
  for (var node = box.parent; node != null; node = node.parent) {
    if (node is RenderTopNavigationSlots && node.clipsOverflow) {
      rect = rect.intersect(boxRect(node));
    }
    if (node is RenderTopNavigationSlots && child is RenderBox) {
      // The center is the row's second child.
      final center = node.childAfter(node.firstChild!);
      final clip = identical(child, center) ? node.centerClipRect : null;
      if (clip != null) {
        rect = rect.intersect(clip.shift(node.localToGlobal(Offset.zero)));
      }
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

/// The row of the start, center, and end cells of [bar], the innermost one.
RenderTopNavigationSlots rowOf(WidgetTester tester, Finder bar) =>
    tester.renderObject(
      find.descendant(of: bar, matching: find.byType(TopNavigationSlots)).last,
    );

/// Where a slot row and its start, center, and end cells sit on screen.
class SlotRow {
  const new({
    required this.row,
    required this.start,
    required this.center,
    required this.end,
    required this.direction,
  });

  final Rect row;
  final Rect start;
  final Rect center;
  final Rect end;
  final TextDirection direction;

  /// How far [rect] begins from the row's start edge in reading order.
  double startOf(Rect rect) => direction == TextDirection.ltr
      ? rect.left - row.left
      : row.right - rect.right;

  /// How far [rect] ends from the row's end edge in reading order.
  double endOf(Rect rect) => direction == TextDirection.ltr
      ? row.right - rect.right
      : rect.left - row.left;
}

/// The innermost slot row of [bar], or the outermost when not [innermost].
SlotRow slotRowOf(
  WidgetTester tester,
  TextDirection direction, {
  required Finder bar,
  bool innermost = true,
}) {
  final rows = find.descendant(
    of: bar,
    matching: find.byType(TopNavigationSlots),
  );
  final slots = tester.renderObject<RenderTopNavigationSlots>(
    innermost ? rows.last : rows.first,
  );
  final start = slots.firstChild!;
  return SlotRow(
    row: boxRect(slots),
    start: boxRect(start),
    center: boxRect(slots.childAfter(start)!),
    end: boxRect(slots.lastChild!),
    direction: direction,
  );
}

/// Expects the start and end cells at the row's edges and the center
/// filling the room between them, [gap] from each.
void expectCenterFills(SlotRow slots, {required double gap, String? reason}) {
  expect(
    slots.startOf(slots.start),
    closeTo(0, layoutTolerance),
    reason: reason,
  );
  expect(slots.endOf(slots.end), closeTo(0, layoutTolerance), reason: reason);
  expect(
    slots.center.width,
    closeTo(
      slots.row.width - slots.start.width - slots.end.width - 2 * gap,
      layoutTolerance,
    ),
    reason: reason,
  );
  expect(
    slots.startOf(slots.center),
    closeTo(slots.start.width + gap, layoutTolerance),
    reason: reason,
  );
}

/// A bar with a focus stop in every start-side slot its look draws, and
/// where each of those parts is.
class StartFocusLook {
  const new({
    required this.name,
    required this.bar,
    required this.parts,
    this.gapped = const {},
  });

  final String name;
  final Widget bar;
  final Map<String, Finder> parts;

  /// The parts that open with a gap holding no stop.
  final Set<String> gapped;
}

/// Pumps [bar] in a row [width] px wide under the app's keys, then the frame
/// in which the bar settles which parts take focus.
Future<void> pumpStartFocus(
  WidgetTester tester,
  Widget bar,
  double width,
  TextDirection direction,
) async {
  await pumpHost(
    tester,
    keyboardHost(inRow(bar, width), textDirection: direction),
    view: const Size(4000, 800),
  );
  await tester.pump();
}

/// Narrows each of [looks], in both directions, and expects a start part of
/// [bar] to take focus only while the row shows one of its stops.
Future<void> sweepStartFocus(
  WidgetTester tester,
  List<StartFocusLook> looks, {
  required Finder bar,
}) async {
  for (final look in looks) {
    for (final direction in TextDirection.values) {
      await tester.pumpWidget(const SizedBox());
      await pumpStartFocus(tester, look.bar, 1400, direction);
      final nodes = {
        for (final MapEntry(:key, :value) in look.parts.entries)
          key: focusableIn(tester, value),
      };
      final hidden = <String>{};
      final showsNoStop = <String>{};
      for (var width = 600.0; width >= 0; width -= 4) {
        await pumpStartFocus(tester, look.bar, width, direction);
        final row = rowOf(tester, bar);
        for (final MapEntry(key: name, value: partNodes) in nodes.entries) {
          expect(partNodes, isNotEmpty, reason: '${look.name} $name');
          final part = look.parts[name]!;
          final shows = paintedRect(tester.renderObject(part))
              .intersect(roomOf(tester, part));
          final isShown = partNodes.any(
            (node) => node.rect.intersect(shows).width > sweepTolerance,
          );
          if (!isShown) hidden.add(name);
          if (!isShown && shows.width > sweepTolerance) showsNoStop.add(name);
          for (final node in partNodes) {
            expect(
              node.canRequestFocus,
              isShown,
              reason:
                  '${look.name} ${direction.name} $name at $width: '
                  '${node.rect} vs ${boxRect(row)}',
            );
          }
        }
      }
      expect(
        hidden,
        look.parts.keys.toSet(),
        reason: '${look.name} ${direction.name}: every part clips away',
      );
      expect(
        showsNoStop,
        containsAll(look.gapped),
        reason: '${look.name} ${direction.name}: a cell shows a gap only',
      );
    }
  }
}

/// Expects the status bar icons to hold 3:1 on [bar], in light and dark mode,
/// with its own fill and under a [TopNavigationFill]. The page behind declares
/// the color the icons of the other side would be picked for.
Future<void> expectStatusIconsHold(
  WidgetTester tester,
  Widget bar,
  Finder finder,
) async {
  systemBarsView(tester);
  const white = Color(0xFFFFFFFF);
  const black = Color(0xFF000000);
  for (final (mode, behind, fill) in [
    (ThemeMode.light, black, null),
    (ThemeMode.dark, white, null),
    (ThemeMode.light, white, black),
    (ThemeMode.dark, black, white),
  ]) {
    await tester.pumpWidget(
      systemStyleApp(
        themeMode: mode,
        home: SystemBarFill(
          color: behind,
          child: ColoredBox(
            color: behind,
            child: Align(
              alignment: Alignment.topCenter,
              child: fill == null
                  ? bar
                  : TopNavigationFill(color: fill, child: bar),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      contrastRatio(latestStatusIconColor(), paintedFill(tester, finder)),
      greaterThanOrEqualTo(3),
      reason: '${mode.name}, fill $fill',
    );
  }
}

/// Narrows the bar [build] makes around a center part, and expects the part to
/// keep its focus stop and screen reader node while any of it shows, to have
/// neither once it shows none, and to come back with the same state.
Future<void> expectSqueezedCenterLeaves(
  WidgetTester tester,
  Widget Function(Widget center) build,
) async {
  final handle = tester.ensureSemantics();
  final node = FocusNode(debugLabel: 'center');
  addTearDown(node.dispose);
  final bar = build(namedStop('center', node));
  final center = find.byKey(partKey('center'));
  Future<void> show(double width) =>
      pumpStartFocus(tester, bar, width, TextDirection.ltr);
  Iterable<String> readOut() => tester.semantics
      .simulatedAccessibilityTraversal()
      .map((read) => read.label);

  await show(1400);
  final state = tester.state(center);
  final seen = <bool>{};
  for (var width = 600.0; width >= 0; width -= 4) {
    await show(width);
    final shown = paintedRect(tester.renderObject(center)).width;
    if (shown > sweepTolerance && shown < 40 - sweepTolerance) {
      seen.add(true);
      expect(node.canRequestFocus, isTrue, reason: 'in part at $width');
      expect(readOut(), contains('center'), reason: 'in part at $width');
    } else if (shown <= sweepTolerance) {
      seen.add(false);
      expect(node.canRequestFocus, isFalse, reason: 'none at $width');
      expect(await tabLabels(tester, 3), isNot(contains('center')));
      expect(readOut(), isNot(contains('center')), reason: 'none at $width');
    }
  }
  expect(seen, {true, false}, reason: 'shown in part, then not at all');

  await show(1400);
  expect(tester.state(center), same(state));
  expect(node.canRequestFocus, isTrue);
  expect(readOut(), contains('center'));
  handle.dispose();
}

/// Tabs to the button [button] finds in [bar], and expects its focus ring on
/// screen: all four sides paint something the idle look does not.
Future<void> expectPaintedFocusRing(
  WidgetTester tester,
  Widget bar,
  Finder button,
) async {
  const boundary = Key('boundary');
  await tester.pumpWidget(const SizedBox.shrink());
  await pumpHost(
    tester,
    keyboardHost(
      RepaintBoundary(
        key: boundary,
        child: ColoredBox(
          color: fakeTheme.color.background.defaults.normal,
          child: Center(child: bar),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();

  Future<ByteData> capture() async => (await tester.runAsync(() async {
    final image = await tester
        .renderObject<RenderRepaintBoundary>(find.byKey(boundary))
        .toImage();
    final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    image.dispose();
    return bytes!;
  }))!;

  final idle = await capture();
  bool hasFocus() => focusableIn(tester, button).any((n) => n.hasPrimaryFocus);
  for (var step = 0; step < 10 && !hasFocus(); step++) {
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
  }
  expect(hasFocus(), isTrue, reason: 'Tab reaches the button');
  final focused = await capture();

  final ring = tester.renderObject<RenderBox>(
    find.descendant(of: button, matching: find.byType(StratumFocusBorder)),
  );
  late RRect outer;
  late RRect inner;
  expect(
    ring,
    paints..everything((method, arguments) {
      if (method == #drawDRRect) {
        outer = arguments[0] as RRect;
        inner = arguments[1] as RRect;
      }
      return true;
    }),
  );
  final width = tester.view.physicalSize.width.round();
  for (final (side, point) in [
    ('top', Offset(outer.center.dx, (outer.top + inner.top) / 2)),
    ('bottom', Offset(outer.center.dx, (outer.bottom + inner.bottom) / 2)),
    ('left', Offset((outer.left + inner.left) / 2, outer.center.dy)),
    ('right', Offset((outer.right + inner.right) / 2, outer.center.dy)),
  ]) {
    final pixel = ring.localToGlobal(point);
    final index = (pixel.dy.floor() * width + pixel.dx.floor()) * 4;
    expect(
      focused.getUint32(index),
      isNot(idle.getUint32(index)),
      reason: '$side of the ring at $pixel',
    );
  }
}
