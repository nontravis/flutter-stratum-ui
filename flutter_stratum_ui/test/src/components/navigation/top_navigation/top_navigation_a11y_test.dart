import 'dart:math' as math;

import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:flutter/rendering.dart'
    show RenderBox, RenderObject, RenderParagraph, SemanticsNode;
import 'package:flutter/semantics.dart' show SemanticsRole;
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/model/breadcrumb/stratum_breadcrumb_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/close_drawer_button/stratum_drawer_edge.dart';
import 'package:flutter_stratum_ui/src/components/control/back_button/back_button.dart';
import 'package:flutter_stratum_ui/src/components/control/back_forward_button/back_forward_button.dart';
import 'package:flutter_stratum_ui/src/components/control/close_button/close_button.dart';
import 'package:flutter_stratum_ui/src/components/control/close_drawer_button/close_drawer_button.dart';
import 'package:flutter_stratum_ui/src/components/control/filter_button/filter_button.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/control/sort_button/sort_button.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge.dart';
import 'package:flutter_stratum_ui/src/components/navigation/breadcrumb/breadcrumb.dart';
import 'package:flutter_stratum_ui/src/components/navigation/breadcrumb/breadcrumb_fit.dart';
import 'package:flutter_stratum_ui/src/components/navigation/breadcrumb/breadcrumb_trailing_separator.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_clip_focus.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_end.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_options.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_slots.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_title_split.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';

const _view = Size(400, 800);
const _desktopView = Size(1400, 800);
const _pageTitle = 'Settings';
const _backSide = 40.0;
const _reportPrefix = 'StratumTopNavigation: ';

void _noop() {}

const _minimize = StratumIconButton(
  icon: Icons.minimize,
  semanticLabel: 'Minimize',
  style: StratumButtonStyle.ghost,
  size: WidgetSize.large,
  onPressed: _noop,
);

/// The messages the bar reports while building; any other error still
/// reaches the test.
List<String> _captureReports() {
  final reports = <String>[];
  final previous = FlutterError.onError;
  FlutterError.onError = (details) {
    final message = details.exceptionAsString();
    if (message.startsWith(_reportPrefix)) {
      reports.add(message);
    } else {
      previous?.call(details);
    }
  };
  addTearDown(() => FlutterError.onError = previous);
  return reports;
}

/// The nested controls on their own, with the labels the bar gives them.
Widget _backButton() =>
    const StratumBackButton(semanticLabel: 'Back', onPressed: _noop);

Widget _closeDrawerButton() => const StratumCloseDrawerButton(
  semanticLabel: 'Back',
  edge: StratumDrawerEdge.end,
  onPressed: _noop,
);

Widget _backForwardButton() => const StratumBackForwardButton(
  previousSemanticLabel: 'Back',
  nextSemanticLabel: 'Next',
  onPreviousPressed: _noop,
  onNextPressed: _noop,
);

/// A bar look that draws a Back control, with the control it draws.
class _Look {
  const new({
    required this.name,
    required this.window,
    required this.type,
    required this.position,
    required this.back,
    required this.nested,
    this.drawsCenter = false,
  });

  final String name;
  final WindowSize window;
  final StratumTopNavigationType type;
  final StratumTopNavigationPosition position;
  final Type back;
  final Widget Function() nested;

  /// Whether the look draws the center slot.
  final bool drawsCenter;
}

const List<_Look> _looks = [
  _Look(
    name: 'mobile title',
    window: WindowSize.mobile,
    type: StratumTopNavigationType.title,
    position: StratumTopNavigationPosition.normal,
    back: StratumBackButton,
    nested: _backButton,
  ),
  _Look(
    name: 'mobile search',
    window: WindowSize.mobile,
    type: StratumTopNavigationType.search,
    position: StratumTopNavigationPosition.normal,
    back: StratumBackButton,
    nested: _backButton,
  ),
  _Look(
    name: 'right side',
    window: WindowSize.desktop,
    type: StratumTopNavigationType.title,
    position: StratumTopNavigationPosition.rightSide,
    back: StratumCloseDrawerButton,
    nested: _closeDrawerButton,
  ),
  _Look(
    name: 'desktop title',
    window: WindowSize.desktop,
    type: StratumTopNavigationType.title,
    position: StratumTopNavigationPosition.normal,
    back: StratumBackForwardButton,
    nested: _backForwardButton,
    drawsCenter: true,
  ),
];

StratumTopNavigation _bar({
  required _Look look,
  String? title = _pageTitle,
  String? backLabel,
  String? forwardLabel,
  VoidCallback? onBack = _noop,
  VoidCallback? onForward = _noop,
  Widget? left,
  Widget? center,
  Widget? right,
}) => StratumTopNavigation(
  windowSize: look.window,
  type: look.type,
  position: look.position,
  fullWidth: true,
  title: look.type == StratumTopNavigationType.search ? null : title,
  backLabel: backLabel,
  forwardLabel: forwardLabel,
  onBack: onBack,
  onForward: look.back == StratumBackForwardButton ? onForward : null,
  left: left,
  center: center,
  right: right,
);

Widget _host(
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
Widget _keyboardHost(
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
Widget _stop(FocusNode node) =>
    Focus(focusNode: node, child: const SizedBox(width: 40, height: 40));

/// Presses Tab [count] times and returns the debug label each press reaches.
Future<List<String?>> _tabLabels(WidgetTester tester, int count) async {
  final labels = <String?>[];
  for (var step = 0; step < count; step++) {
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    labels.add(FocusManager.instance.primaryFocus?.debugLabel);
  }
  return labels;
}

Future<void> _pump(
  WidgetTester tester,
  Widget host, {
  Size view = _view,
}) async {
  tester.view.physicalSize = view;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(host);
}

/// The tap target guideline of [platform].
AccessibilityGuideline _guidelineOf(TargetPlatform platform) =>
    switch (platform) {
      TargetPlatform.android => androidTapTargetGuideline,
      TargetPlatform.iOS => iOSTapTargetGuideline,
      _ => const MinimumTapTargetGuideline(size: Size(24, 24), link: ''),
    };

Size _viewOf(_Look look) =>
    look.window == WindowSize.mobile ? _view : _desktopView;

Finder get _barFinder => find.byType(StratumTopNavigation);

Finder _back(_Look look) =>
    find.descendant(of: _barFinder, matching: find.byType(look.back));

/// The semantics nodes under [node], itself first, in tree order.
List<SemanticsNode> _nodesUnder(SemanticsNode node) {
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

SemanticsNode _named(WidgetTester tester, String label) =>
    _nodesUnder(tester.getSemantics(_barFinder))
        .singleWhere((node) => node.label == label);

bool _isButton(SemanticsNode node) =>
    node.getSemanticsData().flagsCollection.isButton;

/// A title long enough to be cut in a narrow row.
const _longTitle = 'A very long page title for the settings area of the app';

/// The number of sections in the trail the split tests use.
const _sections = 6;

/// A desktop title bar at the normal position with a long title and
/// [_sections] sections; each linked section reports its index to [onPressed].
StratumTopNavigation _crumbBar({
  String title = _longTitle,
  Widget? icon,
  StratumBadge? badge,
  Widget? infoButton,
  void Function(int index)? onPressed,
}) => StratumTopNavigation(
  windowSize: WindowSize.desktop,
  type: StratumTopNavigationType.title,
  fullWidth: true,
  title: title,
  icon: icon,
  badge: badge,
  infoButton: infoButton,
  breadcrumbs: StratumBreadcrumb(
    items: [
      for (var index = 0; index < _sections; index++)
        StratumBreadcrumbItem(
          label: 'Section number $index',
          onPressed: () => onPressed?.call(index),
        ),
    ],
  ),
);

/// [host] under a text scale of [scale].
Widget _scaled(Widget host, double scale) => MediaQuery(
  data: MediaQueryData(textScaler: TextScaler.linear(scale)),
  child: host,
);

RenderTopNavigationTitleSplit _split(WidgetTester tester) =>
    tester.renderObject<RenderTopNavigationTitleSplit>(
      find.descendant(
        of: _barFinder,
        matching: find.byType(TopNavigationTitleSplit),
      ),
    );

RenderBreadcrumbFitRow _fitRow(WidgetTester tester) =>
    tester.renderObject<RenderBreadcrumbFitRow>(
      find.descendant(of: _barFinder, matching: find.byType(BreadcrumbFitRow)),
    );

RenderParagraph _titleParagraph(WidgetTester tester) =>
    tester.renderObject<RenderParagraph>(
      find.descendant(of: _barFinder, matching: find.text(_longTitle)),
    );

/// The width in px a center slot holds before the row gives it up.
const _centerHolds = 200.0;

/// How far two widths may differ and still count as equal.
const _tol = 0.5;

/// A fixed 40 x 40 stand-in for a part the bar holds as a plain widget.
Widget _part(String name) => SizedBox(key: Key(name), width: 40, height: 40);

/// A right slot that wraps at the space between its words, so it has a least
/// width below its own.
const _rightCaption = Text('Right slot caption words', key: Key('right'));

/// A title row the sweep pumps: the bar, and where each part it draws is.
class _SweepRow {
  const new({required this.name, required this.bar, required this.parts});

  final String name;
  final StratumTopNavigation bar;
  final Map<String, Finder> parts;

  bool get hasCenter => parts.containsKey('center');
}

Finder _inBar(Finder finder) =>
    find.descendant(of: _barFinder, matching: finder);

StratumBreadcrumb _sweepTrail() => StratumBreadcrumb(
  items: [
    for (var index = 0; index < _sections; index++)
      StratumBreadcrumbItem(label: 'Section number $index', onPressed: _noop),
  ],
);

/// The three title looks the sweep covers: the desktop one with a trail, a
/// center, and a right slot, and the mobile title and brand ones with a right
/// slot and three controls.
List<_SweepRow> _sweepRows() => [
  _SweepRow(
    name: 'desktop title',
    bar: StratumTopNavigation(
      windowSize: WindowSize.desktop,
      type: StratumTopNavigationType.title,
      fullWidth: true,
      title: _longTitle,
      icon: const Icon(Icons.home, key: Key('icon')),
      badge: const StratumBadge(label: 'Beta'),
      infoButton: _part('info'),
      onBack: _noop,
      breadcrumbs: _sweepTrail(),
      center: const SizedBox(key: Key('center'), width: 400, height: 40),
      right: _rightCaption,
    ),
    parts: {
      'back': _inBar(find.byType(StratumBackForwardButton)),
      'icon': _inBar(find.byKey(const Key('icon'))),
      'trail': _inBar(find.byType(StratumBreadcrumb)),
      'title': _inBar(find.text(_longTitle)),
      'badge': _inBar(find.byType(StratumBadge)),
      'info': _inBar(find.byKey(const Key('info'))),
      'center': _inBar(find.byKey(const Key('center'))),
      'right': _inBar(find.byKey(const Key('right'))),
    },
  ),
  _SweepRow(
    name: 'mobile title',
    bar: StratumTopNavigation(
      windowSize: WindowSize.mobile,
      type: StratumTopNavigationType.title,
      fullWidth: true,
      title: _longTitle,
      icon: const Icon(Icons.home, key: Key('icon')),
      badge: const StratumBadge(label: 'Beta'),
      infoButton: _part('info'),
      onBack: _noop,
      right: _rightCaption,
      searchButton: _part('search'),
      moreButton: _part('more'),
      closeButton: const StratumCloseButton(
        semanticLabel: 'Close',
        onPressed: _noop,
      ),
    ),
    parts: {
      'back': _inBar(find.byType(StratumBackButton)),
      'icon': _inBar(find.byKey(const Key('icon'))),
      'title': _inBar(find.text(_longTitle)),
      'badge': _inBar(find.byType(StratumBadge)),
      'info': _inBar(find.byKey(const Key('info'))),
      'right': _inBar(find.byKey(const Key('right'))),
      'search': _inBar(find.byKey(const Key('search'))),
      'more': _inBar(find.byKey(const Key('more'))),
      'close': _inBar(find.byType(StratumCloseButton)),
    },
  ),
  _SweepRow(
    name: 'mobile brand',
    bar: StratumTopNavigation(
      windowSize: WindowSize.mobile,
      type: StratumTopNavigationType.brand,
      fullWidth: true,
      title: _longTitle,
      brand: const Icon(Icons.star, key: Key('logo')),
      badge: const StratumBadge(label: 'Beta'),
      infoButton: _part('info'),
      right: _rightCaption,
      searchButton: _part('search'),
      moreButton: _part('more'),
      closeButton: const StratumCloseButton(
        semanticLabel: 'Close',
        onPressed: _noop,
      ),
    ),
    parts: {
      'logo': _inBar(find.byKey(const Key('logo'))),
      'title': _inBar(find.text(_longTitle)),
      'badge': _inBar(find.byType(StratumBadge)),
      'info': _inBar(find.byKey(const Key('info'))),
      'right': _inBar(find.byKey(const Key('right'))),
      'search': _inBar(find.byKey(const Key('search'))),
      'more': _inBar(find.byKey(const Key('more'))),
      'close': _inBar(find.byType(StratumCloseButton)),
    },
  ),
];

/// [bar] in a row [width] px wide at the start of a wide view.
Widget _inRow(Widget bar, double width) => Align(
  alignment: AlignmentDirectional.topStart,
  child: SizedBox(width: width, child: bar),
);

/// A box's rect on screen.
Rect _boxRect(RenderBox box) => box.localToGlobal(Offset.zero) & box.size;

/// A plain focus stop the bar holds as a part, keyed [name].
Widget _focusPart(String name) => Focus(
  key: Key(name),
  debugLabel: name,
  child: const SizedBox(width: 40, height: 40),
);

/// A focusable, named 40 px part.
Widget _namedStop(String name, FocusNode node) => Semantics(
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
Widget _stopRow(String name) => Row(
  key: Key(name),
  mainAxisSize: MainAxisSize.min,
  children: [
    const SizedBox(width: 16, height: 40),
    for (var index = 0; index < 3; index++) _focusPart('$name$index'),
  ],
);

/// A bar with a focus stop in every start-side slot its look draws, and
/// where each of those parts is.
class _StartFocusLook {
  const new({
    required this.name,
    required this.bar,
    required this.parts,
    this.gapped = const {},
  });

  final String name;
  final StratumTopNavigation bar;
  final Map<String, Finder> parts;

  /// The parts that open with a gap holding no stop.
  final Set<String> gapped;
}

/// The looks whose start side clips below its floor, desktop title first.
List<_StartFocusLook> _startFocusLooks() => [
  _StartFocusLook(
    name: 'desktop title',
    bar: StratumTopNavigation(
      windowSize: WindowSize.desktop,
      type: StratumTopNavigationType.title,
      fullWidth: true,
      title: _longTitle,
      onBack: _noop,
      onForward: _noop,
      minimizeButton: _minimize,
      icon: _focusPart('icon'),
      breadcrumbs: _sweepTrail(),
      infoButton: _focusPart('info'),
    ),
    parts: {
      'minimize': _inBar(find.byWidget(_minimize)),
      'pair': _inBar(find.byType(StratumBackForwardButton)),
      'icon': _inBar(find.byKey(const Key('icon'))),
      'trail': _inBar(find.byType(StratumBreadcrumb)),
      'info': _inBar(find.byKey(const Key('info'))),
    },
  ),
  _StartFocusLook(
    name: 'mobile title',
    bar: StratumTopNavigation(
      windowSize: WindowSize.mobile,
      type: StratumTopNavigationType.title,
      fullWidth: true,
      title: _longTitle,
      onBack: _noop,
      icon: _focusPart('icon'),
      infoButton: _focusPart('info'),
    ),
    parts: {
      'back': _inBar(find.byType(StratumBackButton)),
      'icon': _inBar(find.byKey(const Key('icon'))),
      'info': _inBar(find.byKey(const Key('info'))),
    },
  ),
  _StartFocusLook(
    name: 'mobile brand',
    bar: StratumTopNavigation(
      windowSize: WindowSize.mobile,
      type: StratumTopNavigationType.brand,
      fullWidth: true,
      title: _longTitle,
      brand: _focusPart('brand'),
      infoButton: _focusPart('info'),
    ),
    parts: {
      'brand': _inBar(find.byKey(const Key('brand'))),
      'info': _inBar(find.byKey(const Key('info'))),
    },
  ),
  _StartFocusLook(
    name: 'desktop brand',
    bar: StratumTopNavigation(
      windowSize: WindowSize.desktop,
      type: StratumTopNavigationType.brand,
      fullWidth: true,
      minimizeButton: _minimize,
      brand: _focusPart('brand'),
    ),
    parts: {
      'minimize': _inBar(find.byWidget(_minimize)),
      'brand': _inBar(find.byKey(const Key('brand'))),
    },
  ),
  _StartFocusLook(
    name: 'desktop base',
    bar: StratumTopNavigation(
      windowSize: WindowSize.desktop,
      type: StratumTopNavigationType.base,
      fullWidth: true,
      minimizeButton: _minimize,
      left: _stopRow('left'),
      right: _stopRow('right'),
    ),
    parts: {
      'minimize': _inBar(find.byWidget(_minimize)),
      'left': _inBar(find.byKey(const Key('left'))),
      'right': _inBar(find.byKey(const Key('right'))),
    },
    gapped: const {'left', 'right'},
  ),
];

/// Pumps [bar] in a row [width] px wide under the app's keys, then the frame
/// in which the bar settles which parts take focus.
Future<void> _pumpStartFocus(
  WidgetTester tester,
  StratumTopNavigation bar,
  double width,
  TextDirection direction,
) async {
  await _pump(
    tester,
    _keyboardHost(_inRow(bar, width), textDirection: direction),
    view: const Size(4000, 800),
  );
  await tester.pump();
}

/// The row of the bar's start, center, and end cells.
RenderTopNavigationSlots _titleRow(WidgetTester tester) =>
    tester.renderObject(_inBar(find.byType(TopNavigationSlots)));

/// The focus nodes under [part] that take focus now.
List<FocusNode> _focusableIn(WidgetTester tester, Finder part) {
  final element = tester.element(part);
  return [
    for (final node in FocusManager.instance.rootScope.descendants)
      if (node.canRequestFocus &&
          node.context is Element &&
          _isWithin(node.context! as Element, element))
        node,
  ];
}

bool _isWithin(Element element, Element ancestor) {
  var isWithin = identical(element, ancestor);
  if (isWithin) return true;
  element.visitAncestorElements((parent) {
    isWithin = identical(parent, ancestor);
    return !isWithin;
  });
  return isWithin;
}

/// The room on screen the bar's layout gives [part].
Rect _roomOf(WidgetTester tester, Finder part) {
  final guard = find.ancestor(
    of: part,
    matching: find.byType(TopNavigationClipFocus),
  );
  return _boxRect(
    tester.renderObject(guard.evaluate().isEmpty ? part : guard.first),
  );
}

/// Whether [node]'s focus rect holds some width of [row].
bool _isInRow(FocusNode node, RenderBox row) =>
    node.rect.intersect(_boxRect(row)).width > _tol;

/// The rect [box] paints in: its layout rect cut by every clip of an
/// end cell above it, since `getRect` knows no clip.
Rect _paintedRect(RenderBox box) {
  var rect = _boxRect(box);
  RenderObject child = box;
  for (var node = box.parent; node != null; node = node.parent) {
    if (node is RenderTopNavigationSlots && node.clipsOverflow) {
      rect = rect.intersect(_boxRect(node));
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

/// Expects the title to paint inside the row whenever the row is as wide as its
/// start cell's least width; a narrower row clips at its own bounds instead.
void _expectTitleInRow(WidgetTester tester, _Snapshot shot, String reason) {
  final slots = tester.renderObject<RenderBox>(
    _inBar(find.byType(TopNavigationSlots)),
  );
  final start = tester.renderObject<RenderTopNavigationStart>(
    _inBar(find.byType(TopNavigationStart)),
  );
  if (slots.size.width < start.widths.scrolled) return;
  final row = _boxRect(slots).inflate(_tol);
  final title = shot.painted['title']!;
  expect(
    row.contains(title.topLeft) && row.contains(title.bottomRight),
    isTrue,
    reason: '$reason: the title paints outside the row',
  );
}

/// Where each part of a row sits at one width.
class _Snapshot {
  const new({required this.painted, required this.laidOut});

  final Map<String, Rect> painted;
  final Map<String, Rect> laidOut;

  double paintedWidth(String part) => math.max(0.0, painted[part]!.width);

  /// Whether [part] paints less than it lays out.
  bool isClipped(String part) =>
      painted[part]!.width < laidOut[part]!.width - _tol;
}

/// The floor of [title] in the row: its first four characters and an
/// ellipsis, measured in the style the bar paints it in.
double _floorOf(WidgetTester tester, String title, double scale) {
  final text = tester.widget<Text>(_inBar(find.text(title)));
  final style = DefaultTextStyle.of(tester.element(_inBar(find.text(title))))
      .style
      .merge(text.style);
  final painter = TextPainter(
    text: TextSpan(text: '${title.characters.take(4)}…', style: style),
    textDirection: TextDirection.ltr,
    textScaler: TextScaler.linear(scale),
    maxLines: 1,
  )..layout();
  final width = painter.width.ceilToDouble();
  painter.dispose();
  return width;
}

Future<_Snapshot> _snapshot(
  WidgetTester tester,
  _SweepRow row, {
  required double width,
  required TextDirection direction,
  required double scale,
}) async {
  await _pump(
    tester,
    _scaled(_host(_inRow(row.bar, width), textDirection: direction), scale),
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
  return _Snapshot(
    painted: boxes.map((name, box) => MapEntry(name, _paintedRect(box))),
    laidOut: boxes.map((name, box) => MapEntry(name, _boxRect(box))),
  );
}

/// The widths a sweep steps through, from a full row down to 0.
final List<double> _sweepWidths = [
  3200,
  2600,
  for (var width = 2000.0; width > 400; width -= 50) width,
  for (var width = 400.0; width > 40; width -= 20) width,
  for (var width = 40.0; width > 0; width -= 8) width,
  0,
];

/// Every combination the sweep tests run over.
Iterable<({_SweepRow row, TextDirection direction, double scale})>
_sweepCases() sync* {
  for (final row in _sweepRows()) {
    for (final direction in TextDirection.values) {
      for (final scale in const [1.0, 2.0]) {
        yield (row: row, direction: direction, scale: scale);
      }
    }
  }
}

void main() {
  group('StratumTopNavigation back control', () {
    testWidgets('null onBack renders no back widget', (tester) async {
      for (final look in _looks) {
        await _pump(
          tester,
          _host(_bar(look: look, onBack: null, onForward: null)),
          view: _viewOf(look),
        );
        expect(_back(look), findsNothing, reason: look.name);
      }
    });

    testWidgets('rightSide renders StratumCloseDrawerButton', (tester) async {
      final look = _looks.singleWhere((look) => look.name == 'right side');
      await _pump(tester, _host(_bar(look: look)), view: _viewOf(look));
      final button = tester.widget<StratumCloseDrawerButton>(_back(look));
      expect(button.edge, StratumDrawerEdge.end);
      expect(find.byType(StratumBackButton), findsNothing);
      expect(find.byType(StratumBackForwardButton), findsNothing);
    });

    testWidgets('a mobile or normal look renders StratumBackButton alone', (
      tester,
    ) async {
      for (final look in _looks.where(
        (look) => look.back == StratumBackButton,
      )) {
        await _pump(tester, _host(_bar(look: look)), view: _viewOf(look));
        expect(_back(look), findsOneWidget, reason: look.name);
        expect(find.byType(StratumBackForwardButton), findsNothing);
        expect(find.byType(StratumCloseDrawerButton), findsNothing);
      }
    });

    testWidgets('a base or brand bar draws no back control', (tester) async {
      final reports = _captureReports();
      for (final window in [WindowSize.mobile, WindowSize.desktop]) {
        for (final type in [
          StratumTopNavigationType.base,
          StratumTopNavigationType.brand,
        ]) {
          for (final position in StratumTopNavigationPosition.values) {
            await _pump(
              tester,
              _host(
                StratumTopNavigation(
                  windowSize: window,
                  type: type,
                  position: position,
                  onBack: _noop,
                ),
              ),
              view: window == WindowSize.mobile ? _view : _desktopView,
            );
            final reason = '${window.name} ${type.name} ${position.name}';
            expect(reports.join(), contains('onBack'), reason: reason);
            reports.clear();
            expect(
              find.byType(StratumBackButton),
              findsNothing,
              reason: reason,
            );
            expect(
              find.byType(StratumBackForwardButton),
              findsNothing,
              reason: reason,
            );
            expect(
              find.byType(StratumCloseDrawerButton),
              findsNothing,
              reason: reason,
            );
          }
        }
      }
    });

    testWidgets('desktop search renders StratumBackForwardButton', (
      tester,
    ) async {
      _captureReports();
      await _pump(
        tester,
        _host(
          const StratumTopNavigation(
            windowSize: WindowSize.desktop,
            type: StratumTopNavigationType.search,
            onBack: _noop,
          ),
        ),
        view: _desktopView,
      );
      expect(find.byType(StratumBackForwardButton), findsOneWidget);
    });

    testWidgets(
      'desktop title renders StratumBackForwardButton with next disabled when '
      'onForward is null',
      (tester) async {
        final look = _looks.singleWhere((look) => look.name == 'desktop title');
        await _pump(
          tester,
          _host(_bar(look: look, onForward: null)),
          view: _viewOf(look),
        );
        final pair = tester.widget<StratumBackForwardButton>(_back(look));
        expect(pair.onPreviousPressed, isNotNull);
        expect(pair.onNextPressed, isNull);
      },
    );

    testWidgets('onBack and onForward reach the back and next parts', (
      tester,
    ) async {
      final look = _looks.singleWhere((look) => look.name == 'desktop title');
      var back = 0;
      var forward = 0;
      await _pump(
        tester,
        _host(
          _bar(look: look, onBack: () => back++, onForward: () => forward++),
        ),
        view: _viewOf(look),
      );
      final pair = tester.widget<StratumBackForwardButton>(_back(look));
      pair.onPreviousPressed!();
      pair.onNextPressed!();
      expect((back, forward), (1, 1));
    });
  });

  group('StratumTopNavigation accessibility gate', () {
    for (final look in _looks.where(
      (look) => look.type != StratumTopNavigationType.search,
    )) {
      testWidgets(
        'screen reader: the ${look.name} bar reads as one container node '
        'holding the title as a header',
        (tester) async {
          final handle = tester.ensureSemantics();
          await _pump(
            tester,
            _host(
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _bar(look: look),
                  const Text('After the bar'),
                ],
              ),
            ),
            view: _viewOf(look),
          );
          final title = _named(tester, _pageTitle);
          final barSize = tester.getSize(_barFinder);
          var bar = title.parent!;
          while (bar.rect.size != barSize && bar.parent != null) {
            bar = bar.parent!;
          }
          expect(title.getSemanticsData().flagsCollection.isHeader, isTrue);
          expect(bar.rect.size, barSize);
          expect(_nodesUnder(bar), contains(same(_named(tester, 'Back'))));
          expect(bar.label, isEmpty);
          expect(bar.getSemanticsData().flagsCollection.isHeader, isFalse);
          expect(bar.getSemanticsData().flagsCollection.isButton, isFalse);
          expect(
            _nodesUnder(bar).where((node) => node.label == 'After the bar'),
            isEmpty,
          );
          handle.dispose();
        },
      );
    }

    testWidgets(
      'screen reader: an empty title builds the same tree as no title',
      (tester) async {
        final handle = tester.ensureSemantics();
        final look = _looks.first;
        List<String> labels() => [
          for (final node in _nodesUnder(tester.getSemantics(_barFinder)))
            '${node.label}|${node.getSemanticsData().flagsCollection.isHeader}',
        ];

        await _pump(tester, _host(_bar(look: look, title: null)));
        final none = labels();
        await _pump(tester, _host(_bar(look: look, title: '')));

        expect(labels(), none);
        expect(
          find.descendant(of: _barFinder, matching: find.byType(Text)),
          findsNothing,
        );
        handle.dispose();
      },
    );

    testWidgets(
      'contrast and labels: a bar with back, title, and actions passes text '
      'contrast and names every tap target',
      (tester) async {
        final handle = tester.ensureSemantics();
        await _pump(
          tester,
          _host(
            const StratumTopNavigation(
              windowSize: WindowSize.mobile,
              type: StratumTopNavigationType.title,
              fullWidth: true,
              title: _pageTitle,
              onBack: _noop,
              sortButton: StratumSortButton(
                semanticLabel: 'Sort',
                onPressed: _noop,
              ),
              filterButton: StratumFilterButton(
                semanticLabel: 'Filter',
                onPressed: _noop,
              ),
              closeButton: StratumCloseButton(
                semanticLabel: 'Close',
                onPressed: _noop,
              ),
            ),
          ),
        );
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
      },
    );

    for (final look in _looks) {
      for (final (locale, back, next) in const [
        (Locale('en'), 'Back', 'Next'),
        (Locale('th'), 'ย้อนกลับ', 'ถัดไป'),
      ]) {
        testWidgets(
          'screen reader: the ${look.name} back control is named by the '
          '${locale.languageCode} built-in Back label',
          (tester) async {
            final handle = tester.ensureSemantics();
            await _pump(
              tester,
              _host(_bar(look: look), locale: locale),
              view: _viewOf(look),
            );
            expect(_isButton(_named(tester, back)), isTrue);
            if (look.back == StratumBackForwardButton) {
              expect(_isButton(_named(tester, next)), isTrue);
            }
            handle.dispose();
          },
        );
      }

      testWidgets(
        'screen reader: backLabel names the ${look.name} back control in '
        'place of the built-in label',
        (tester) async {
          final handle = tester.ensureSemantics();
          await _pump(
            tester,
            _host(_bar(look: look, backLabel: 'Previous page')),
            view: _viewOf(look),
          );
          expect(_isButton(_named(tester, 'Previous page')), isTrue);
          expect(
            _nodesUnder(tester.getSemantics(_barFinder))
                .where((node) => node.label == 'Back'),
            isEmpty,
          );
          handle.dispose();
        },
      );
    }

    testWidgets(
      'screen reader: forwardLabel names the next half of the pair in place '
      'of the built-in label',
      (tester) async {
        final handle = tester.ensureSemantics();
        final look = _looks.singleWhere((look) => look.name == 'desktop title');
        await _pump(
          tester,
          _host(_bar(look: look, forwardLabel: 'Next page')),
          view: _viewOf(look),
        );
        expect(_isButton(_named(tester, 'Next page')), isTrue);
        handle.dispose();
      },
    );

    testWidgets(
      'keyboard and focus: Tab reaches the back control, then the slot '
      'controls, then the trailing parts, with no focus node of the bar',
      (tester) async {
        for (final look in _looks) {
          final hasCenter = look.drawsCenter;
          final names = [if (hasCenter) 'center', 'right'];
          final nodes = [for (final name in names) FocusNode(debugLabel: name)];
          addTearDown(() {
            for (final node in nodes) {
              node.dispose();
            }
          });
          await tester.pumpWidget(const SizedBox.shrink());
          await _pump(
            tester,
            _keyboardHost(
              _bar(
                look: look,
                center: hasCenter ? _stop(nodes.first) : null,
                right: _stop(nodes.last),
              ),
            ),
            view: _viewOf(look),
          );
          final backStops = look.back == StratumBackForwardButton ? 2 : 1;
          final order = await _tabLabels(tester, backStops + names.length);
          expect(
            order.take(backStops),
            everyElement(isNot(anyOf('center', 'right'))),
            reason: look.name,
          );
          expect(order.skip(backStops), names, reason: look.name);
        }
      },
    );

    for (final direction in TextDirection.values) {
      testWidgets(
        'right to left: with ${direction.name} text the back control sits at '
        'the start edge and its arrow '
        '${direction == TextDirection.rtl ? 'mirrors' : 'keeps its direction'}',
        (tester) async {
          final look = _looks.first;
          await _pump(
            tester,
            _host(_bar(look: look), textDirection: direction),
          );
          final isLtr = direction == TextDirection.ltr;
          final back = tester.getRect(_back(look));
          expect(
            isLtr ? back.left : _view.width - back.right,
            lessThan(_view.width / 4),
          );
          final mirrored = find
              .descendant(
                of: _back(look),
                matching: find.byWidgetPredicate(
                  (widget) =>
                      widget is Transform && widget.transform.storage[0] == -1,
                ),
              )
              .evaluate()
              .isNotEmpty;
          expect(mirrored, !isLtr);
        },
      );
    }

    testWidgets('right to left: Tab still runs from the start to the end', (
      tester,
    ) async {
      final nodes = [
        for (final name in ['center', 'right']) FocusNode(debugLabel: name),
      ];
      addTearDown(() {
        for (final node in nodes) {
          node.dispose();
        }
      });
      await _pump(
        tester,
        _keyboardHost(
          _bar(
            look: _looks.last,
            center: _stop(nodes[0]),
            right: _stop(nodes[1]),
          ),
          textDirection: TextDirection.rtl,
        ),
        view: _desktopView,
      );
      expect((await _tabLabels(tester, 4)).skip(2), ['center', 'right']);
    });

    testWidgets(
      'target size: the back control draws its own box on every platform, '
      'never larger than its nested button, and its hit area meets the '
      'guideline',
      (tester) async {
        final handle = tester.ensureSemantics();
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        for (final platform in [
          TargetPlatform.android,
          TargetPlatform.iOS,
          TargetPlatform.macOS,
          TargetPlatform.windows,
        ]) {
          debugDefaultTargetPlatformOverride = platform;
          for (final look in _looks) {
            final reason = '${look.name} $platform';
            await _pump(tester, _host(_bar(look: look)), view: _viewOf(look));
            final size = tester.getSize(_back(look));
            expect(size.height, _backSide, reason: reason);
            expect(size.width, greaterThanOrEqualTo(_backSide), reason: reason);
            await _pump(tester, _host(look.nested()), view: _viewOf(look));
            final nested = tester.getSize(find.byType(look.back));
            expect(
              nested.height,
              greaterThanOrEqualTo(size.height),
              reason: reason,
            );
            expect(
              nested.width,
              greaterThanOrEqualTo(size.width),
              reason: reason,
            );
            await _pump(tester, _host(_bar(look: look)), view: _viewOf(look));
            try {
              await expectLater(tester, meetsGuideline(_guidelineOf(platform)));
            } on TestFailure catch (failure) {
              fail('$reason: ${failure.message}');
            }
          }
        }
        handle.dispose();
      },
    );

    testWidgets(
      'target size: the minimize button and the trailing actions meet the '
      'platform size inside the bar',
      (tester) async {
        final handle = tester.ensureSemantics();
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        final bars = <String, (StratumTopNavigation, Size)>{
          for (final fullWidth in [true, false])
            for (final width in [800.0, 1600.0])
              'desktop title fullWidth $fullWidth at $width': (
                StratumTopNavigation(
                  windowSize: WindowSize.desktop,
                  type: StratumTopNavigationType.title,
                  fullWidth: fullWidth,
                  title: _pageTitle,
                  onBack: _noop,
                  minimizeButton: _minimize,
                ),
                Size(width, 800),
              ),
          'mobile title actions': (
            const StratumTopNavigation(
              windowSize: WindowSize.mobile,
              type: StratumTopNavigationType.title,
              fullWidth: true,
              title: _pageTitle,
              onBack: _noop,
              sortButton: StratumSortButton(
                semanticLabel: 'Sort',
                onPressed: _noop,
              ),
              filterButton: StratumFilterButton(
                semanticLabel: 'Filter',
                onPressed: _noop,
              ),
              closeButton: StratumCloseButton(
                semanticLabel: 'Close',
                onPressed: _noop,
              ),
              moreButton: StratumIconButton(
                icon: Icons.more_horiz,
                semanticLabel: 'More',
                onPressed: _noop,
              ),
            ),
            _view,
          ),
        };
        for (final platform in [
          TargetPlatform.android,
          TargetPlatform.iOS,
          TargetPlatform.macOS,
          TargetPlatform.windows,
        ]) {
          debugDefaultTargetPlatformOverride = platform;
          for (final MapEntry(key: name, value: (bar, view)) in bars.entries) {
            await _pump(tester, _host(bar), view: view);
            try {
              await expectLater(tester, meetsGuideline(_guidelineOf(platform)));
            } on TestFailure catch (failure) {
              fail('$name $platform: ${failure.message}');
            }
          }
        }
        handle.dispose();
      },
    );

    testWidgets(
      'mouse cursor: the nested back surface shows the adaptive clickable '
      'cursor and the title shows none',
      (tester) async {
        final look = _looks.first;
        final tapSurface = await plainInkWellCursor(tester, themedHost);
        await _pump(tester, _host(withCursorSentinel(_bar(look: look))));
        expect(
          await cursorAt(
            tester,
            tester.getCenter(
              find
                  .descendant(
                    of: _back(look),
                    matching: find.byType(StratumInkWell),
                  )
                  .first,
            ),
          ),
          tapSurface,
        );
        expect(
          await cursorAt(tester, tester.getCenter(find.text(_pageTitle))),
          sentinelCursor,
        );
      },
    );

    testWidgets('title is one line that ends in an ellipsis', (tester) async {
      final look = _looks.first;
      await _pump(
        tester,
        _host(_bar(look: look, title: 'A very long page title ' * 12)),
      );
      final text = tester.widget<Text>(find.byType(Text));
      expect(text.maxLines, 1);
      expect(text.overflow, TextOverflow.ellipsis);
      expect(tester.takeException(), isNull);
    });
  });

  group('StratumTopNavigation title and breadcrumbs gate', () {
    testWidgets(
      'text scale: at 200 percent the breadcrumbs reach their least width '
      'before the title cuts, and the title stays one line',
      (tester) async {
        await _pump(
          tester,
          _scaled(_host(_crumbBar()), 2),
          view: const Size(1600, 800),
        );

        final split = _split(tester);
        final trail = split.firstChild!;
        expect(tester.takeException(), isNull);
        expect(
          trail.size.width,
          closeTo(trail.getMinIntrinsicWidth(double.infinity), 0.01),
        );
        expect(_titleParagraph(tester).didExceedMaxLines, isTrue);
        expect(
          tester
              .widget<Text>(
                find.descendant(
                  of: _barFinder,
                  matching: find.text(_longTitle),
                ),
              )
              .maxLines,
          1,
        );
      },
    );

    testWidgets(
      'text scale: at 300 percent the bar with breadcrumbs grows past its '
      'floor with no overflow',
      (tester) async {
        await _pump(
          tester,
          _scaled(_host(_crumbBar()), 1),
          view: const Size(1600, 800),
        );
        final normalHeight = tester.getSize(_barFinder).height;

        // The bar holds a tap-sized floor, so a larger scale pushes it past.
        await _pump(
          tester,
          _scaled(_host(_crumbBar()), 3),
          view: const Size(1600, 800),
        );

        expect(tester.takeException(), isNull);
        expect(tester.getSize(_barFinder).height, greaterThan(normalHeight));
      },
    );

    testWidgets(
      'text scale: at 200 percent an icon, a badge, and an info control '
      'beside a long title and a long trail show no overflow',
      (tester) async {
        await _pump(
          tester,
          _scaled(
            _host(
              _crumbBar(
                icon: const Icon(Icons.home),
                badge: const StratumBadge(label: 'Beta'),
                infoButton: const SizedBox(width: 40, height: 40),
              ),
            ),
            2,
          ),
          view: const Size(640, 800),
        );

        final group = _split(tester).lastChild!;
        expect(tester.takeException(), isNull);
        expect(
          group.size.width,
          closeTo(group.getMinIntrinsicWidth(double.infinity), 1),
        );
        expect(_fitRow(tester).scrolls, isTrue);
      },
    );

    testWidgets(
      'keyboard and focus: with the trail cut and scrolling, Tab still '
      'reaches each section link from start to end, before the title '
      "group's controls",
      (tester) async {
        final info = FocusNode(debugLabel: 'info');
        addTearDown(info.dispose);
        final pressed = <int>[];
        await _pump(
          tester,
          _keyboardHost(
            _crumbBar(infoButton: _stop(info), onPressed: pressed.add),
          ),
          view: const Size(520, 800),
        );
        expect(_fitRow(tester).scrolls, isTrue);

        for (var step = 0; step < _sections; step++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
          await tester.sendKeyEvent(LogicalKeyboardKey.enter);
          await tester.pump();
        }

        expect(pressed, [
          for (var index = 0; index < _sections; index++) index,
        ]);
        expect((await _tabLabels(tester, 1)).single, 'info');
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'screen reader: the bar with breadcrumbs still reads as one container '
      'node, the title a header, each section link named',
      (tester) async {
        final handle = tester.ensureSemantics();
        await _pump(tester, _host(_crumbBar()), view: const Size(900, 800));

        final title = _named(tester, _longTitle);
        final barSize = tester.getSize(_barFinder);
        var bar = title.parent!;
        while (bar.rect.size != barSize && bar.parent != null) {
          bar = bar.parent!;
        }
        expect(title.getSemanticsData().flagsCollection.isHeader, isTrue);
        expect(bar.rect.size, barSize);
        expect(bar.label, isEmpty);
        for (var index = 0; index < _sections; index++) {
          expect(
            _nodesUnder(bar)
                .where((node) => node.label.contains('Section number $index')),
            isNotEmpty,
            reason: 'section $index',
          );
        }
        handle.dispose();
      },
    );
  });

  group('StratumTopNavigation trail ends at a parent', () {
    testWidgets(
      'screen reader: the trail region holds neither the separator nor the '
      'title, and the title is the heading',
      (tester) async {
        final handle = tester.ensureSemantics();
        await _pump(tester, _host(_crumbBar()), view: const Size(1600, 800));

        final nodes = _nodesUnder(tester.getSemantics(_barFinder));
        final region = nodes.singleWhere(
          (node) => node.getSemanticsData().role == SemanticsRole.navigation,
        );
        final title = _named(tester, _longTitle);
        expect(
          _nodesUnder(region).where((node) => node.label == _longTitle),
          isEmpty,
        );
        expect(title.getSemanticsData().flagsCollection.isHeader, isTrue);
        expect(
          find.descendant(
            of: find.byType(SingleChildScrollView),
            matching: find.byType(BreadcrumbTrailingSeparator),
          ),
          findsNothing,
        );
        expect(
          find.descendant(
            of: find.byType(BreadcrumbTrailingSeparator),
            matching: find.byType(ExcludeSemantics),
          ),
          findsWidgets,
        );
        handle.dispose();
      },
    );

    testWidgets('screen reader: every section is a link and no node reads the '
        'current page marker', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, _host(_crumbBar()), view: const Size(1600, 800));

      final nodes = _nodesUnder(tester.getSemantics(_barFinder));
      final links = nodes.where(
        (node) => node.getSemanticsData().flagsCollection.isLink,
      );
      expect(links, hasLength(_sections));
      expect(
        nodes.where((node) => node.label.contains('current page')),
        isEmpty,
      );
      handle.dispose();
    });

    testWidgets(
      'keyboard and focus: Tab runs back, forward, every trail link, then '
      "the title group's controls",
      (tester) async {
        final info = FocusNode(debugLabel: 'info');
        addTearDown(info.dispose);
        final pressed = <String>[];
        await _pump(
          tester,
          _keyboardHost(
            StratumTopNavigation(
              windowSize: WindowSize.desktop,
              type: StratumTopNavigationType.title,
              fullWidth: true,
              title: _pageTitle,
              infoButton: _stop(info),
              onBack: () => pressed.add('back'),
              onForward: () => pressed.add('forward'),
              breadcrumbs: StratumBreadcrumb(
                items: [
                  for (var index = 0; index < _sections; index++)
                    StratumBreadcrumbItem(
                      label: 'Section number $index',
                      onPressed: () => pressed.add('section $index'),
                    ),
                ],
              ),
            ),
          ),
          view: _desktopView,
        );

        for (var step = 0; step < _sections + 2; step++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
          await tester.sendKeyEvent(LogicalKeyboardKey.enter);
          await tester.pump();
        }

        expect(pressed, [
          'back',
          'forward',
          for (var index = 0; index < _sections; index++) 'section $index',
        ]);
        expect((await _tabLabels(tester, 1)).single, 'info');
      },
    );

    testWidgets('screen reader: a one-item trail gives one link and one silent '
        'separator', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        _host(
          const StratumTopNavigation(
            windowSize: WindowSize.desktop,
            type: StratumTopNavigationType.title,
            fullWidth: true,
            title: _pageTitle,
            breadcrumbs: StratumBreadcrumb(
              items: [StratumBreadcrumbItem(label: 'Home', onPressed: _noop)],
            ),
          ),
        ),
        view: _desktopView,
      );

      final nodes = _nodesUnder(tester.getSemantics(_barFinder));
      final links = nodes.where(
        (node) => node.getSemanticsData().flagsCollection.isLink,
      );
      expect(links.map((node) => node.label), ['Home']);
      expect(find.byType(BreadcrumbTrailingSeparator), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(BreadcrumbTrailingSeparator),
          matching: find.byType(ExcludeSemantics),
        ),
        findsWidgets,
      );
      handle.dispose();
    });

    testWidgets('the trail scrolls while the title stays put', (tester) async {
      await _pump(tester, _host(_crumbBar()), view: const Size(520, 800));
      expect(_fitRow(tester).scrolls, isTrue);

      final scrollable = find
          .ancestor(
            of: find.byType(BreadcrumbFitRow),
            matching: find.byType(Scrollable),
          )
          .first;
      final titleBefore = tester.getRect(
        find.descendant(of: _barFinder, matching: find.text(_longTitle)),
      );
      final separatorBefore = tester.getRect(
        find.byType(BreadcrumbTrailingSeparator),
      );

      await tester.drag(scrollable, const Offset(-200, 0));
      await tester.pump();

      expect(
        tester.state<ScrollableState>(scrollable).position.pixels,
        greaterThan(0),
      );
      expect(
        tester.getRect(
          find.descendant(of: _barFinder, matching: find.text(_longTitle)),
        ),
        titleBefore,
      );
      expect(
        tester.getRect(find.byType(BreadcrumbTrailingSeparator)),
        separatorBefore,
      );
    });
  });

  group('StratumTopNavigation give-way order of a title row', () {
    testWidgets(
      'width sweep: no two parts paint over each other, and the title keeps '
      'its floor and is never clipped, at every width down to 0',
      (tester) async {
        for (final test in _sweepCases()) {
          for (final width in _sweepWidths) {
            final reason =
                '${test.row.name} ${test.direction.name} x${test.scale} '
                'at $width';
            final shot = await _snapshot(
              tester,
              test.row,
              width: width,
              direction: test.direction,
              scale: test.scale,
            );
            final titleFloor = _floorOf(tester, _longTitle, test.scale);

            final names = test.row.parts.keys.toList();
            for (var first = 0; first < names.length; first++) {
              for (var second = first + 1; second < names.length; second++) {
                final a = shot.painted[names[first]]!;
                final b = shot.painted[names[second]]!;
                if (a.width <= _tol || b.width <= _tol) continue;
                expect(
                  a.deflate(0.01).overlaps(b.deflate(0.01)),
                  isFalse,
                  reason: '$reason: ${names[first]} over ${names[second]}',
                );
              }
            }
            expect(
              shot.laidOut['title']!.width,
              greaterThanOrEqualTo(titleFloor - _tol),
              reason: '$reason: title floor',
            );
            _expectTitleInRow(tester, shot, reason);
          }
        }
      },
    );

    testWidgets(
      'width sweep: the parts give up room in order, each at its floor '
      'before the next moves, and the end cell clips only after them all',
      (tester) async {
        for (final test in _sweepCases()) {
          final wide = await _snapshot(
            tester,
            test.row,
            width: _sweepWidths.first,
            direction: test.direction,
            scale: test.scale,
          );
          final titleFloor = _floorOf(tester, _longTitle, test.scale);
          final trail = test.row.parts['trail'];
          final trailLeast = trail == null
              ? 0.0
              : tester
                    .renderObject<RenderBox>(trail)
                    .getMinIntrinsicWidth(double.infinity);
          final rightLeast = tester
              .renderObject<RenderBox>(test.row.parts['right']!)
              .getMinIntrinsicWidth(double.infinity);
          final rightFull = wide.paintedWidth('right');
          final titleFull = wide.paintedWidth('title');
          final endParts = [
            for (final name in const ['right', 'search', 'more', 'close'])
              if (test.row.parts.containsKey(name)) name,
          ];

          for (final width in _sweepWidths) {
            final reason =
                '${test.row.name} ${test.direction.name} x${test.scale} '
                'at $width';
            final shot = await _snapshot(
              tester,
              test.row,
              width: width,
              direction: test.direction,
              scale: test.scale,
            );

            final trailAtLeast =
                trail == null ||
                shot.paintedWidth('trail') <= trailLeast + _tol;
            final centerMoved =
                test.row.hasCenter &&
                shot.paintedWidth('center') < _centerHolds - _tol;
            final centerAtFloor =
                !test.row.hasCenter || shot.paintedWidth('center') <= _tol;
            final rightMoved = shot.paintedWidth('right') < rightFull - _tol;
            final rightAtLeast =
                shot.paintedWidth('right') <= rightLeast + _tol;
            final titleMoved = shot.paintedWidth('title') < titleFull - _tol;
            final titleAtFloor =
                shot.paintedWidth('title') <= titleFloor + _tol;
            final endClipped = endParts.any(shot.isClipped);

            if (centerMoved) expect(trailAtLeast, isTrue, reason: reason);
            if (rightMoved) {
              expect(trailAtLeast && centerAtFloor, isTrue, reason: reason);
            }
            if (titleMoved) {
              expect(
                trailAtLeast && centerAtFloor && rightAtLeast,
                isTrue,
                reason: reason,
              );
            }
            if (endClipped) {
              expect(
                trailAtLeast && centerAtFloor && rightAtLeast && titleAtFloor,
                isTrue,
                reason: '$reason: the end cell clipped before the rest',
              );
            }
          }
        }
      },
    );

    testWidgets(
      'the right slot clips before the end-cell controls, and the controls '
      'clip off the row end edge only when the right slot shows nothing',
      (tester) async {
        final row = _sweepRows()[1];
        var rightClippedFirst = false;
        var controlsClipped = false;
        for (final direction in TextDirection.values) {
          for (final width in _sweepWidths) {
            final shot = await _snapshot(
              tester,
              row,
              width: width,
              direction: direction,
              scale: 1,
            );
            final controls = ['search', 'more', 'close'];
            if (controls.any(shot.isClipped)) {
              controlsClipped = true;
              expect(shot.paintedWidth('right'), lessThanOrEqualTo(_tol));
            }
            if (shot.isClipped('right') &&
                !controls.any(shot.isClipped) &&
                shot.paintedWidth('right') > _tol) {
              rightClippedFirst = true;
            }
          }
        }
        expect(rightClippedFirst, isTrue);
        expect(controlsClipped, isTrue);
      },
    );

    testWidgets(
      'text scale: at 200 percent a 320 px mobile row with back, an icon, '
      'a title, a badge, an info control, and three end-cell controls paints '
      'no part over another and holds the title floor',
      (tester) async {
        for (final direction in TextDirection.values) {
          for (final row in _sweepRows().skip(1)) {
            final shot = await _snapshot(
              tester,
              row,
              width: 320,
              direction: direction,
              scale: 2,
            );
            final reason = '${row.name} ${direction.name}';
            final names = row.parts.keys.toList();
            for (var first = 0; first < names.length; first++) {
              for (var second = first + 1; second < names.length; second++) {
                final a = shot.painted[names[first]]!;
                final b = shot.painted[names[second]]!;
                if (a.width <= _tol || b.width <= _tol) continue;
                expect(
                  a.deflate(0.01).overlaps(b.deflate(0.01)),
                  isFalse,
                  reason: '$reason: ${names[first]} over ${names[second]}',
                );
              }
            }
            expect(
              shot.laidOut['title']!.width,
              greaterThanOrEqualTo(_floorOf(tester, _longTitle, 2) - _tol),
              reason: reason,
            );
            _expectTitleInRow(tester, shot, reason);
          }
        }
      },
    );

    testWidgets(
      'a title row answers a dry layout the size it lays out at, wide and '
      'under the sum of its floors',
      (tester) async {
        for (final row in _sweepRows()) {
          for (final width in const [3200.0, 1200.0, 700.0, 300.0, 40.0]) {
            await _snapshot(
              tester,
              row,
              width: width,
              direction: TextDirection.ltr,
              scale: 1,
            );
            final slots = tester.renderObject<RenderBox>(
              _inBar(find.byType(TopNavigationSlots)),
            );
            expect(
              slots.getDryLayout(slots.constraints),
              slots.size,
              reason: '${row.name} at $width',
            );
          }
        }
      },
    );

    testWidgets(
      'a control clipped to nothing leaves the focus order and the semantics '
      'tree, and one clipped in part keeps both',
      (tester) async {
        final handle = tester.ensureSemantics();
        final row = _sweepRows()[1];
        var sawPartial = false;
        for (final width in const [40.0, 0.0]) {
          await _snapshot(
            tester,
            row,
            width: width,
            direction: TextDirection.ltr,
            scale: 1,
          );
          await tester.pump();
          expect(
            _inBar(find.bySemanticsLabel('Close')).evaluate(),
            isEmpty,
            reason: 'semantics at $width',
          );
          expect(
            _focusableIn(tester, _inBar(find.byType(StratumCloseButton))),
            isEmpty,
            reason: 'focus at $width',
          );
        }
        // Steps finer than the narrowest control, so one lands inside it.
        for (final width in [for (var w = 2000.0; w > 400; w -= 10) w]) {
          final shot = await _snapshot(
            tester,
            row,
            width: width,
            direction: TextDirection.ltr,
            scale: 1,
          );
          await tester.pump();
          if (shot.isClipped('close') && shot.paintedWidth('close') > _tol) {
            sawPartial = true;
            expect(
              _inBar(find.bySemanticsLabel('Close')).evaluate(),
              isNotEmpty,
              reason: 'partly shown at $width',
            );
          }
        }
        expect(sawPartial, isTrue);
        handle.dispose();
      },
    );

    testWidgets(
      'a start part clipped to nothing leaves the Tab order: every stop sits '
      'inside the bar below the start floor',
      (tester) async {
        const info = StratumIconButton(
          icon: Icons.info_outline,
          semanticLabel: 'Info',
          style: StratumButtonStyle.ghost,
          onPressed: _noop,
        );
        final bars = [
          StratumTopNavigation(
            windowSize: WindowSize.desktop,
            type: StratumTopNavigationType.title,
            fullWidth: true,
            title: _longTitle,
            onBack: _noop,
            onForward: _noop,
            minimizeButton: _minimize,
            breadcrumbs: _sweepTrail(),
            infoButton: info,
          ),
          const StratumTopNavigation(
            windowSize: WindowSize.mobile,
            type: StratumTopNavigationType.title,
            fullWidth: true,
            title: _longTitle,
            onBack: _noop,
            infoButton: info,
          ),
        ];
        for (final bar in bars) {
          await tester.pumpWidget(const SizedBox());
          await _pumpStartFocus(tester, bar, 1400, TextDirection.ltr);
          for (final width in const [300.0, 200.0, 120.0, 90.0, 60.0, 0.0]) {
            await _pumpStartFocus(tester, bar, width, TextDirection.ltr);
            final row = _titleRow(tester);
            for (var press = 0; press <= 12; press++) {
              if (press > 0) {
                await tester.sendKeyEvent(LogicalKeyboardKey.tab);
                await tester.pump();
              }
              final focus = FocusManager.instance.primaryFocus;
              if (focus == null || focus.context == null) continue;
              final isInBar =
                  focus.context!
                      .findAncestorWidgetOfExactType<StratumTopNavigation>() !=
                  null;
              if (!isInBar) continue;
              expect(
                _isInRow(focus, row),
                isTrue,
                reason:
                    'press $press at $width: ${focus.rect} vs '
                    '${_boxRect(row)}',
              );
            }
          }
        }
      },
    );

    testWidgets(
      'keyboard and focus: a start part the row clips or squeezes to nothing '
      'takes no focus, and one that shows any of itself takes it, in both '
      'directions',
      (tester) async {
        for (final look in _startFocusLooks()) {
          for (final direction in TextDirection.values) {
            await tester.pumpWidget(const SizedBox());
            await _pumpStartFocus(tester, look.bar, 1400, direction);
            final nodes = {
              for (final MapEntry(:key, :value) in look.parts.entries)
                key: _focusableIn(tester, value),
            };
            final hidden = <String>{};
            final showsNoStop = <String>{};
            for (var width = 600.0; width >= 0; width -= 4) {
              await _pumpStartFocus(tester, look.bar, width, direction);
              final row = _titleRow(tester);
              for (final MapEntry(key: name, value: partNodes)
                  in nodes.entries) {
                expect(partNodes, isNotEmpty, reason: '${look.name} $name');
                final part = look.parts[name]!;
                final shows = _paintedRect(tester.renderObject(part))
                    .intersect(_roomOf(tester, part));
                final isShown = partNodes.any(
                  (node) => node.rect.intersect(shows).width > _tol,
                );
                if (!isShown) hidden.add(name);
                if (!isShown && shows.width > _tol) showsNoStop.add(name);
                for (final node in partNodes) {
                  expect(
                    node.canRequestFocus,
                    isShown,
                    reason:
                        '${look.name} ${direction.name} $name at $width: '
                        '${node.rect} vs ${_boxRect(row)}',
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
      },
    );

    testWidgets(
      'keyboard and focus: arrow keys never reach a start part the row clips '
      'to nothing',
      (tester) async {
        final look = _startFocusLooks().first;
        for (final direction in TextDirection.values) {
          await tester.pumpWidget(const SizedBox());
          await _pumpStartFocus(tester, look.bar, 200, direction);
          final row = _titleRow(tester);
          expect(row.clipsOverflow, isTrue);
          _focusableIn(tester, look.parts['minimize']!).first.requestFocus();
          await tester.pump();
          for (final key in [
            LogicalKeyboardKey.arrowRight,
            LogicalKeyboardKey.arrowLeft,
          ]) {
            for (var press = 0; press < 8; press++) {
              await tester.sendKeyEvent(key);
              await tester.pump();
              final focus = FocusManager.instance.primaryFocus!;
              expect(
                _isInRow(focus, row),
                isTrue,
                reason:
                    '${direction.name} ${key.keyLabel} $press: '
                    '${focus.debugLabel} ${focus.rect} vs ${_boxRect(row)}',
              );
            }
          }
        }
      },
    );

    testWidgets(
      'keyboard and focus: a start part the row clips to nothing refuses a '
      'focus request, gives up the focus it holds, and takes focus again once '
      'the row shows it',
      (tester) async {
        final look = _startFocusLooks().first;
        const clippedAt = {'info': 200.0, 'minimize': 0.0};
        for (final direction in TextDirection.values) {
          for (final MapEntry(key: name, value: narrow) in clippedAt.entries) {
            final at = '${direction.name} $name';
            await tester.pumpWidget(const SizedBox());
            await _pumpStartFocus(tester, look.bar, 1400, direction);
            final stop = _focusableIn(tester, look.parts[name]!).first;

            await _pumpStartFocus(tester, look.bar, narrow, direction);
            stop.requestFocus();
            await tester.pump();
            expect(stop.hasFocus, isFalse, reason: '$at: request while hidden');

            await _pumpStartFocus(tester, look.bar, 1400, direction);
            stop.requestFocus();
            await tester.pump();
            expect(stop.hasFocus, isTrue, reason: '$at: request while shown');

            await _pumpStartFocus(tester, look.bar, narrow, direction);
            expect(stop.hasFocus, isFalse, reason: '$at: held as row shrinks');

            await _pumpStartFocus(tester, look.bar, 1400, direction);
            stop.requestFocus();
            await tester.pump();
            expect(stop.hasFocus, isTrue, reason: '$at: after the row widens');
          }
        }
      },
    );

    testWidgets(
      'keyboard and focus: a focused start part the row clips only in part '
      'keeps focus',
      (tester) async {
        final look = _startFocusLooks().first;
        await _pumpStartFocus(tester, look.bar, 1400, TextDirection.ltr);
        final info = _focusableIn(tester, look.parts['info']!).single
          ..requestFocus();
        await tester.pump();
        var sawPartial = false;
        for (var width = 600.0; width >= 0 && !sawPartial; width -= 2) {
          await _pumpStartFocus(tester, look.bar, width, TextDirection.ltr);
          final shown = info.rect.intersect(_boxRect(_titleRow(tester))).width;
          if (shown <= _tol || shown >= info.rect.width - _tol) continue;
          sawPartial = true;
          expect(info.hasFocus, isTrue, reason: '$shown px shown at $width');
        }
        expect(sawPartial, isTrue);
      },
    );

    testWidgets(
      'a layout builder in the right slot lays out in a row with room, with no '
      'intrinsic query',
      (tester) async {
        final builder = LayoutBuilder(
          builder: (context, constraints) =>
              const SizedBox(key: Key('right'), width: 40, height: 40),
        );
        for (final window in [WindowSize.mobile, WindowSize.desktop]) {
          await _pump(
            tester,
            _host(
              StratumTopNavigation(
                windowSize: window,
                type: StratumTopNavigationType.title,
                fullWidth: true,
                title: _pageTitle,
                right: builder,
              ),
            ),
            view: const Size(800, 800),
          );
          expect(tester.takeException(), isNull, reason: window.name);
          expect(find.byKey(const Key('right')), findsOneWidget);
        }
      },
    );

    testWidgets(
      'a row narrower than its start cell floor clips at the bar edge and '
      'nothing paints outside it',
      (tester) async {
        for (final row in _sweepRows()) {
          for (final width in const [60.0, 24.0, 0.0]) {
            final shot = await _snapshot(
              tester,
              row,
              width: width,
              direction: TextDirection.ltr,
              scale: 1,
            );
            final slots = tester.renderObject<RenderBox>(
              _inBar(find.byType(TopNavigationSlots)),
            );
            expect(
              slots,
              paints..clipRect(rect: Offset.zero & slots.size),
              reason: '${row.name} at $width: the row clips at its bounds',
            );
            final bounds = _boxRect(slots).inflate(_tol);
            for (final entry in shot.painted.entries) {
              final rect = entry.value;
              if (rect.width <= _tol) continue;
              expect(
                bounds.contains(rect.topLeft) &&
                    bounds.contains(rect.bottomRight),
                isTrue,
                reason: '${row.name} ${entry.key} at $width',
              );
            }
          }
        }
      },
    );

    testWidgets(
      'focus: a focused end control that the row clips to nothing loses focus '
      'after the next frame, and one clipped only in part keeps it',
      (tester) async {
        final node = FocusNode(debugLabel: 'search');
        addTearDown(node.dispose);
        final row = _SweepRow(
          name: 'mobile title',
          bar: StratumTopNavigation(
            windowSize: WindowSize.mobile,
            type: StratumTopNavigationType.title,
            fullWidth: true,
            title: _longTitle,
            onBack: _noop,
            searchButton: Focus(
              key: const Key('search'),
              focusNode: node,
              child: const SizedBox(width: 40, height: 40),
            ),
            moreButton: _part('more'),
          ),
          parts: {'search': _inBar(find.byKey(const Key('search')))},
        );
        Future<_Snapshot> at(double width) async {
          final shot = await _snapshot(
            tester,
            row,
            width: width,
            direction: TextDirection.ltr,
            scale: 1,
          );
          await tester.pump();
          return shot;
        }

        var partialWidth = -1.0;
        for (final width in _sweepWidths) {
          final shot = await at(width);
          if (shot.isClipped('search') && shot.paintedWidth('search') > _tol) {
            partialWidth = width;
            break;
          }
        }
        expect(partialWidth, greaterThanOrEqualTo(0));

        node.requestFocus();
        await tester.pump();
        expect(node.hasFocus, isTrue);
        await at(partialWidth);
        expect(node.hasFocus, isTrue, reason: 'clipped in part');

        await at(0);
        expect(node.hasFocus, isFalse, reason: 'clipped to nothing');
      },
    );

    testWidgets(
      'end cell clips the right slot first, then the controls after it off '
      'the end edge, then the controls before it, and a control clipped to '
      'nothing leaves the focus order and the semantics tree',
      (tester) async {
        final handle = tester.ensureSemantics();
        final nodes = {
          for (final name in ['search', 'more', 'right'])
            name: FocusNode(debugLabel: name),
        };
        addTearDown(() {
          for (final node in nodes.values) {
            node.dispose();
          }
        });
        Widget stub(String name) => Semantics(
          label: name,
          button: true,
          child: Focus(
            key: Key(name),
            focusNode: nodes[name],
            child: const SizedBox(width: 40, height: 40),
          ),
        );
        final row = _SweepRow(
          name: 'mobile title',
          bar: StratumTopNavigation(
            windowSize: WindowSize.mobile,
            type: StratumTopNavigationType.title,
            fullWidth: true,
            title: _longTitle,
            onBack: _noop,
            searchButton: stub('search'),
            sortButton: const StratumSortButton(
              semanticLabel: 'sort',
              onPressed: _noop,
            ),
            filterButton: const StratumFilterButton(
              semanticLabel: 'filter',
              onPressed: _noop,
            ),
            right: stub('right'),
            moreButton: stub('more'),
            closeButton: const StratumCloseButton(
              semanticLabel: 'close',
              onPressed: _noop,
            ),
          ),
          parts: {
            'search': _inBar(find.byKey(const Key('search'))),
            'sort': _inBar(find.byType(StratumSortButton)),
            'filter': _inBar(find.byType(StratumFilterButton)),
            'right': _inBar(find.byKey(const Key('right'))),
            'more': _inBar(find.byKey(const Key('more'))),
            'close': _inBar(find.byType(StratumCloseButton)),
          },
        );
        const before = ['search', 'sort', 'filter'];
        const after = ['more', 'close'];
        final clippedAt = <String, bool>{};
        for (final direction in TextDirection.values) {
          for (final focused in ['search', 'more', 'right']) {
            for (final width in _sweepWidths) {
              final shot = await _snapshot(
                tester,
                row,
                width: width,
                direction: direction,
                scale: 1,
              );
              await tester.pump();
              final reason = '${direction.name} $focused at $width';
              final labels = {
                for (final node in _nodesUnder(tester.getSemantics(_barFinder)))
                  node.label,
              };
              for (final name in row.parts.keys) {
                final isShown = shot.paintedWidth(name) > _tol;
                expect(labels.contains(name), isShown, reason: '$name $reason');
              }
              if (nodes.containsKey(focused)) {
                if (shot.paintedWidth(focused) > _tol) {
                  nodes[focused]!.requestFocus();
                  await tester.pump();
                  expect(nodes[focused]!.hasFocus, isTrue, reason: reason);
                } else {
                  expect(nodes[focused]!.hasFocus, isFalse, reason: reason);
                }
              }
              final isAfterClipped = after.any(shot.isClipped);
              final isBeforeClipped = before.any(shot.isClipped);
              if (isAfterClipped) {
                expect(shot.paintedWidth('right'), 0, reason: reason);
                clippedAt['after'] = true;
              }
              if (isBeforeClipped) {
                for (final name in after) {
                  expect(shot.paintedWidth(name), 0, reason: '$name $reason');
                }
                clippedAt['before'] = true;
              }
              if (shot.isClipped('right')) clippedAt['right'] = true;
              if (shot.isClipped('right') && !isAfterClipped) {
                for (final name in [...before, ...after]) {
                  expect(shot.isClipped(name), isFalse, reason: reason);
                }
              }
            }
          }
        }
        expect(clippedAt.keys, containsAll(['right', 'after', 'before']));
        handle.dispose();
      },
    );

    for (final width in const [320.0, 360.0]) {
      for (final direction in TextDirection.values) {
        testWidgets('keyboard and focus: on a ${width.toInt()} px phone with '
            '${direction.name} text each end button leaves the focus order and '
            'the semantics tree alone once none of it shows', (tester) async {
          final handle = tester.ensureSemantics();
          final nodes = {
            for (final name in ['search', 'right', 'more'])
              name: FocusNode(debugLabel: name),
          };
          addTearDown(() {
            for (final node in nodes.values) {
              node.dispose();
            }
          });
          final row = _SweepRow(
            name: 'mobile title',
            bar: StratumTopNavigation(
              windowSize: WindowSize.mobile,
              type: StratumTopNavigationType.title,
              fullWidth: true,
              title: _longTitle,
              onBack: _noop,
              infoButton: _part('info'),
              searchButton: _namedStop('search', nodes['search']!),
              sortButton: const StratumSortButton(
                semanticLabel: 'sort',
                onPressed: _noop,
              ),
              filterButton: const StratumFilterButton(
                semanticLabel: 'filter',
                onPressed: _noop,
              ),
              right: _namedStop('right', nodes['right']!),
              moreButton: _namedStop('more', nodes['more']!),
              closeButton: const StratumCloseButton(
                semanticLabel: 'close',
                onPressed: _noop,
              ),
            ),
            parts: {
              'search': _inBar(find.byKey(const Key('search'))),
              'sort': _inBar(find.byType(StratumSortButton)),
              'filter': _inBar(find.byType(StratumFilterButton)),
              'right': _inBar(find.byKey(const Key('right'))),
              'more': _inBar(find.byKey(const Key('more'))),
              'close': _inBar(find.byType(StratumCloseButton)),
            },
          );

          final shot = await _snapshot(
            tester,
            row,
            width: width,
            direction: direction,
            scale: 1,
          );
          await tester.pump();

          final labels = {
            for (final node in _nodesUnder(tester.getSemantics(_barFinder)))
              node.label,
          };
          for (final name in row.parts.keys) {
            final isShown = shot.paintedWidth(name) > _tol;
            expect(labels.contains(name), isShown, reason: name);
            expect(
              _focusableIn(tester, row.parts[name]!),
              isShown ? isNotEmpty : isEmpty,
              reason: name,
            );
          }
          if (width == 320) {
            expect(
              row.parts.keys.where((name) => shot.paintedWidth(name) <= _tol),
              isNotEmpty,
            );
            expect(
              row.parts.keys.where(
                (name) =>
                    shot.isClipped(name) && shot.paintedWidth(name) > _tol,
              ),
              isNotEmpty,
            );
          }
          handle.dispose();
        });
      }
    }

    testWidgets(
      'keyboard and focus: a button that comes or goes leaves the focus of the '
      'buttons beside it',
      (tester) async {
        final node = FocusNode(debugLabel: 'more');
        addTearDown(node.dispose);
        Future<void> pumpBar({
          required bool hasSort,
          required bool hasFilter,
        }) async {
          await _pump(
            tester,
            _host(
              StratumTopNavigation(
                windowSize: WindowSize.mobile,
                type: StratumTopNavigationType.title,
                fullWidth: true,
                title: _pageTitle,
                onBack: _noop,
                sortButton: hasSort
                    ? const StratumSortButton(
                        semanticLabel: 'sort',
                        onPressed: _noop,
                      )
                    : null,
                filterButton: hasFilter
                    ? const StratumFilterButton(
                        semanticLabel: 'filter',
                        onPressed: _noop,
                      )
                    : null,
                moreButton: _namedStop('more', node),
              ),
            ),
          );
          await tester.pump();
        }

        await pumpBar(hasSort: true, hasFilter: false);
        node.requestFocus();
        await tester.pump();
        expect(node.hasPrimaryFocus, isTrue);

        await pumpBar(hasSort: true, hasFilter: true);
        expect(node.hasPrimaryFocus, isTrue, reason: 'filter added');

        await pumpBar(hasSort: false, hasFilter: true);
        expect(node.hasPrimaryFocus, isTrue, reason: 'sort removed');
      },
    );

    testWidgets(
      'keyboard and focus: a button removed from a group leaves the focus of '
      'the button after it in that group',
      (tester) async {
        Future<void> pumpBar({required bool hasSort}) async {
          await _pump(
            tester,
            _host(
              StratumTopNavigation(
                windowSize: WindowSize.mobile,
                type: StratumTopNavigationType.title,
                fullWidth: true,
                title: _pageTitle,
                onBack: _noop,
                sortButton: hasSort
                    ? const StratumSortButton(
                        semanticLabel: 'sort',
                        onPressed: _noop,
                      )
                    : null,
                filterButton: const StratumFilterButton(
                  semanticLabel: 'filter',
                  onPressed: _noop,
                ),
              ),
            ),
          );
          await tester.pump();
        }

        await pumpBar(hasSort: true);
        final node = _focusableIn(
          tester,
          _inBar(find.byType(StratumFilterButton)),
        ).single..requestFocus();
        await tester.pump();
        expect(node.hasPrimaryFocus, isTrue);

        await pumpBar(hasSort: false);
        expect(node.hasPrimaryFocus, isTrue, reason: 'sort removed');
      },
    );
  });
}
