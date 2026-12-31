import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/breadcrumb/stratum_breadcrumb_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/caret.dart';
import 'package:flutter_stratum_ui/src/components/control/back_button/back_button.dart';
import 'package:flutter_stratum_ui/src/components/control/back_forward_button/back_forward_button.dart';
import 'package:flutter_stratum_ui/src/components/control/close_button/close_button.dart';
import 'package:flutter_stratum_ui/src/components/control/close_drawer_button/close_drawer_button.dart';
import 'package:flutter_stratum_ui/src/components/control/filter_button/filter_button.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/control/sort_button/sort_button.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/text_input.dart';
import 'package:flutter_stratum_ui/src/components/navigation/breadcrumb/breadcrumb.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_end.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_options.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_slots.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

const _wide = Size(1600, 800);
const _phone = Size(400, 800);
const _title = 'Settings';
const _iconBox = 24.0;
const _logoBox = 40.0;
const _hairline = 0.5;

const _reportPrefix = 'StratumTopNavigation: ';
const _field = StratumTextInput(placeholder: 'Search', size: WidgetSize.medium);

void _noop() {}

Key _key(String name) => Key(name);

/// A fixed 40 x 40 stand-in for a part the bar holds as a plain widget.
Widget _stub(String name) => SizedBox(key: _key(name), width: 40, height: 40);

const _sort = StratumSortButton(semanticLabel: 'Sort', onPressed: _noop);
const _filter = StratumFilterButton(semanticLabel: 'Filter', onPressed: _noop);
const _close = StratumCloseButton(semanticLabel: 'Close', onPressed: _noop);
const _minimize = StratumIconButton(
  icon: Icons.minimize,
  semanticLabel: 'Minimize',
  style: StratumButtonStyle.ghost,
  size: WidgetSize.large,
  onPressed: _noop,
);
const _badge = StratumBadge(label: 'Beta');
const _crumbs = StratumBreadcrumb(
  items: [
    StratumBreadcrumbItem(label: 'Home', onPressed: _noop),
    StratumBreadcrumbItem(label: 'Docs'),
  ],
);

/// The gap between the cells of a desktop row.
const double _desktopGap = 12;

/// The width in px a center slot keeps before the start cell takes room.
const double _centerFloor = 200;

/// How far two layout positions may differ and still count as equal.
const double _tolerance = 0.01;

/// Where a slot row and its start, center, and end cells sit on screen.
class _SlotRow {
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

/// The innermost slot row of the bar, or the outermost when not
/// [innermost].
_SlotRow _slotRow(
  WidgetTester tester,
  TextDirection direction, {
  bool innermost = true,
}) {
  final rows = _in(find.byType(TopNavigationSlots));
  final slots = tester.renderObject<RenderTopNavigationSlots>(
    innermost ? rows.last : rows.first,
  );
  Rect rectOf(RenderBox box) => box.localToGlobal(Offset.zero) & box.size;
  final start = slots.firstChild!;
  return _SlotRow(
    row: rectOf(slots),
    start: rectOf(start),
    center: rectOf(slots.childAfter(start)!),
    end: rectOf(slots.lastChild!),
    direction: direction,
  );
}

/// Expects the start and end cells at the row's edges and the center
/// filling the room between them, [gap] from each.
void _expectCenterFills(_SlotRow slots, {required double gap, String? reason}) {
  expect(slots.startOf(slots.start), closeTo(0, _tolerance), reason: reason);
  expect(slots.endOf(slots.end), closeTo(0, _tolerance), reason: reason);
  expect(
    slots.center.width,
    closeTo(
      slots.row.width - slots.start.width - slots.end.width - 2 * gap,
      _tolerance,
    ),
    reason: reason,
  );
  expect(
    slots.startOf(slots.center),
    closeTo(slots.start.width + gap, _tolerance),
    reason: reason,
  );
}

/// A bar that passes only the parts named in [parts], so a look is given
/// nothing it does not draw.
StratumTopNavigation _bar({
  required WindowSize window,
  required StratumTopNavigationType type,
  StratumTopNavigationPosition position = StratumTopNavigationPosition.normal,
  bool fullWidth = true,
  Set<String> parts = const {},
  bool showSubMenu = false,
  Widget? left,
  Widget? center,
  Widget? right,
  Widget? brand,
  StratumTextInput? searchField,
}) => StratumTopNavigation(
  windowSize: window,
  type: type,
  position: position,
  fullWidth: fullWidth,
  title: parts.contains('title') ? _title : null,
  onBack: parts.contains('back') ? _noop : null,
  left: left,
  center: center,
  right: right,
  brand: brand,
  searchField: searchField,
  icon: parts.contains('icon')
      ? const Icon(Icons.home, key: Key('icon'))
      : null,
  badge: parts.contains('badge') ? _badge : null,
  breadcrumbs: parts.contains('breadcrumbs') ? _crumbs : null,
  sortButton: parts.contains('sort') ? _sort : null,
  filterButton: parts.contains('filter') ? _filter : null,
  closeButton: parts.contains('close') ? _close : null,
  minimizeButton: parts.contains('minimize') ? _minimize : null,
  searchButton: parts.contains('search') ? _stub('search') : null,
  infoButton: parts.contains('info') ? _stub('info') : null,
  moreButton: parts.contains('more') ? _stub('more') : null,
  showSubMenu: showSubMenu,
);

Future<void> _pump(
  WidgetTester tester,
  Widget bar, {
  Size view = _wide,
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

final Finder _barFinder = find.byType(StratumTopNavigation);

StratumTopNavigation _minimizeBar(StratumIconButton button) =>
    StratumTopNavigation(
      windowSize: WindowSize.desktop,
      type: StratumTopNavigationType.title,
      title: _title,
      minimizeButton: button,
    );

Rect _rectOf(RenderBox box) => box.localToGlobal(Offset.zero) & box.size;

Finder _in(Finder finder) => find.descendant(of: _barFinder, matching: finder);

Finder _byKey(String name) => _in(find.byKey(_key(name)));

double _startOf(WidgetTester tester, Finder finder) =>
    tester.getTopLeft(finder).dx;

/// The names of [parts], ordered by where each one starts in the row.
List<String> _drawnOrder(WidgetTester tester, Map<String, Finder> parts) {
  final drawn = {
    for (final entry in parts.entries)
      if (entry.value.evaluate().isNotEmpty)
        entry.key: _startOf(tester, entry.value.first),
  };
  return (drawn.keys.toList()..sort((a, b) => drawn[a]!.compareTo(drawn[b]!)));
}

Map<String, Finder> _namedParts() => {
  'minimize': _in(find.byWidget(_minimize)),
  'icon': _byKey('icon'),
  'title': _in(find.text(_title)),
  'badge': _in(find.byType(StratumBadge)),
  'info': _byKey('info'),
  'breadcrumbs': _in(find.byType(StratumBreadcrumb)),
  'center': _byKey('center'),
  'right': _byKey('right'),
  'search': _byKey('search'),
  'sort': _in(find.byType(StratumSortButton)),
  'filter': _in(find.byType(StratumFilterButton)),
  'more': _byKey('more'),
  'close': _in(find.byType(StratumCloseButton)),
  'caret': _in(find.byType(StratumCaret)),
  'brand': _byKey('brand'),
  'field': _in(find.byWidget(_field)),
};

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

/// A right or left slot that wraps at the space between its words, so it has a
/// least width below its own.
Widget _caption(String key) => Text(
  '${key[0].toUpperCase()}${key.substring(1)} slot caption words',
  key: Key(key),
);

/// The inset box the bar puts around the search field; the center cell is as
/// wide as it.
final Finder _fieldCell = find
    .ancestor(
      of: _in(find.byWidget(_field)),
      matching: find.byType(ContainerLayout),
    )
    .first;

/// A bar with no title that the give-way sweep pumps, and where each part it
/// draws is.
class _BareRow {
  const new({
    required this.name,
    required this.bar,
    required this.parts,
    required this.fixed,
    required this.slot,
    this.center,
  });

  final String name;
  final StratumTopNavigation bar;
  final Map<String, Finder> parts;

  /// The parts the row never resizes: the start-edge controls, the brand, the
  /// minimize button.
  final List<String> fixed;

  /// The part that gives up room last among the three the order names: the
  /// left slot or the search field, which holds its least width.
  final String slot;

  /// The center part that gives up room first, if the look has one.
  final String? center;
}

List<_BareRow> _bareRows() => [
  _BareRow(
    name: 'desktop base',
    bar: _bar(
      window: WindowSize.desktop,
      type: StratumTopNavigationType.base,
      parts: const {'minimize'},
      left: _caption('left'),
      center: const SizedBox(key: Key('center'), width: 400, height: 40),
      right: _caption('right'),
    ),
    parts: {
      'minimize': _in(find.byWidget(_minimize)),
      'left': _byKey('left'),
      'center': _byKey('center'),
      'right': _byKey('right'),
    },
    fixed: const ['minimize'],
    slot: 'left',
    center: 'center',
  ),
  _BareRow(
    name: 'desktop brand',
    bar: _bar(
      window: WindowSize.desktop,
      type: StratumTopNavigationType.brand,
      parts: const {'minimize'},
      brand: _stub('brand'),
      center: const SizedBox(key: Key('center'), width: 400, height: 40),
      right: _caption('right'),
    ),
    parts: {
      'minimize': _in(find.byWidget(_minimize)),
      'brand': _byKey('brand'),
      'center': _byKey('center'),
      'right': _byKey('right'),
    },
    fixed: const ['minimize', 'brand'],
    slot: 'brand',
    center: 'center',
  ),
  _BareRow(
    name: 'mobile base',
    bar: _bar(
      window: WindowSize.mobile,
      type: StratumTopNavigationType.base,
      left: _caption('left'),
      center: const SizedBox(key: Key('center'), width: 400, height: 40),
      right: _caption('right'),
    ),
    parts: {
      'left': _byKey('left'),
      'center': _byKey('center'),
      'right': _byKey('right'),
    },
    fixed: const [],
    slot: 'left',
    center: 'center',
  ),
  _BareRow(
    name: 'right side base',
    bar: _bar(
      window: WindowSize.desktop,
      type: StratumTopNavigationType.base,
      position: StratumTopNavigationPosition.rightSide,
      left: _caption('left'),
      right: _caption('right'),
    ),
    parts: {'left': _byKey('left'), 'right': _byKey('right')},
    fixed: const [],
    slot: 'left',
  ),
  _BareRow(
    name: 'right side brand',
    bar: _bar(
      window: WindowSize.desktop,
      type: StratumTopNavigationType.brand,
      position: StratumTopNavigationPosition.rightSide,
      brand: _stub('brand'),
      right: _caption('right'),
    ),
    parts: {'brand': _byKey('brand'), 'right': _byKey('right')},
    fixed: const ['brand'],
    slot: 'brand',
  ),
  _BareRow(
    name: 'mobile brand with no title',
    bar: _bar(
      window: WindowSize.mobile,
      type: StratumTopNavigationType.brand,
      parts: const {'badge', 'info'},
      brand: const Icon(Icons.star, key: Key('logo')),
      right: _caption('right'),
    ),
    parts: {
      'logo': _byKey('logo'),
      'badge': _in(find.byType(StratumBadge)),
      'info': _byKey('info'),
      'right': _byKey('right'),
    },
    fixed: const ['logo'],
    slot: 'badge',
  ),
  _BareRow(
    name: 'right side search',
    bar: _bar(
      window: WindowSize.desktop,
      type: StratumTopNavigationType.search,
      position: StratumTopNavigationPosition.rightSide,
      parts: const {'back', 'sort', 'more'},
      showSubMenu: true,
      searchField: _field,
      right: _caption('right'),
    ),
    parts: {
      'back': _in(find.byType(StratumCloseDrawerButton)),
      'field': _fieldCell,
      'right': _byKey('right'),
      'sort': _in(find.byType(StratumSortButton)),
      'more': _byKey('more'),
      'caret': _in(find.byType(StratumCaret)),
    },
    fixed: const ['back'],
    slot: 'field',
  ),
  _BareRow(
    name: 'mobile search',
    bar: _bar(
      window: WindowSize.mobile,
      type: StratumTopNavigationType.search,
      parts: const {'back', 'sort', 'more'},
      showSubMenu: true,
      searchField: _field,
      right: _caption('right'),
    ),
    parts: {
      'back': _in(find.byType(StratumBackButton)),
      'field': _fieldCell,
      'right': _byKey('right'),
      'sort': _in(find.byType(StratumSortButton)),
      'more': _byKey('more'),
      'caret': _in(find.byType(StratumCaret)),
    },
    fixed: const ['back'],
    slot: 'field',
  ),
];

/// [bar] in a row [width] px wide at the start of a wide view.
Widget _inRow(Widget bar, double width) => Align(
  alignment: AlignmentDirectional.topStart,
  child: SizedBox(width: width, child: bar),
);

/// The rect [box] paints in: its layout rect cut by the row's clip and
/// every clip of an end cell above it, since `getRect` knows no clip.
Rect _paintedRect(RenderBox box) {
  var rect = _rectOf(box);
  RenderObject child = box;
  for (var node = box.parent; node != null; node = node.parent) {
    if (node is RenderTopNavigationSlots && node.clipsOverflow) {
      rect = rect.intersect(_rectOf(node));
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

/// Where each part of a bare row sits at one width.
class _BareShot {
  const new({required this.painted, required this.laidOut});

  final Map<String, Rect> painted;
  final Map<String, Rect> laidOut;

  double paintedWidth(String part) => math.max(0.0, painted[part]!.width);
}

Future<_BareShot> _bareShot(
  WidgetTester tester,
  _BareRow row, {
  required double width,
  required TextDirection direction,
  required double scale,
}) async {
  await _pump(
    tester,
    _inRow(row.bar, width),
    view: const Size(4000, 800),
    textScale: scale,
    textDirection: direction,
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
  return _BareShot(
    painted: boxes.map((name, box) => MapEntry(name, _paintedRect(box))),
    laidOut: boxes.map((name, box) => MapEntry(name, _rectOf(box))),
  );
}

/// The widths a bare row sweep steps through, from a full row down to 0.
final List<double> _bareWidths = [
  3000,
  2000,
  for (var width = 1400.0; width > 300; width -= 60) width,
  for (var width = 300.0; width > 60; width -= 20) width,
  for (var width = 60.0; width > 0; width -= 6) width,
  0,
];

Iterable<({_BareRow row, TextDirection direction, double scale})>
_bareCases() sync* {
  for (final row in _bareRows()) {
    for (final direction in TextDirection.values) {
      for (final scale in const [1.0, 2.0]) {
        yield (row: row, direction: direction, scale: scale);
      }
    }
  }
}

/// A bar given a part its look does not draw.
class _DropCase {
  const new({
    required this.part,
    required this.variant,
    required this.bar,
    required this.dropped,
  });

  final String part;
  final String variant;
  final StratumTopNavigation bar;
  final Finder dropped;
}

void main() {
  group('StratumTopNavigation part placement', () {
    testWidgets('a capped row with no room beside it keeps the minimize button '
        'clear of the back control and the left slot', (tester) async {
      final looks = {
        'title': (
          bar: _bar(
            window: WindowSize.desktop,
            type: StratumTopNavigationType.title,
            parts: const {'back', 'title', 'minimize'},
            fullWidth: false,
          ),
          neighbor: _in(find.byType(StratumBackForwardButton)),
        ),
        'base': (
          bar: _bar(
            window: WindowSize.desktop,
            type: StratumTopNavigationType.base,
            parts: const {'minimize'},
            fullWidth: false,
            left: _stub('left'),
          ),
          neighbor: _byKey('left'),
        ),
      };
      for (final width in [800.0, 1000.0]) {
        for (final direction in TextDirection.values) {
          _captureReports();
          for (final MapEntry(key: name, value: look) in looks.entries) {
            await _pump(
              tester,
              look.bar,
              view: Size(width, 800),
              textDirection: direction,
            );
            final minimize = tester.getRect(_in(find.byWidget(_minimize)));
            final neighbor = tester.getRect(look.neighbor);
            expect(
              minimize.overlaps(neighbor),
              isFalse,
              reason: '$name $width ${direction.name}',
            );
          }
        }
      }
    });

    testWidgets(
      'base draws only its slots on mobile, and the minimize button as well on '
      'desktop',
      (tester) async {
        for (final window in [WindowSize.mobile, WindowSize.desktop]) {
          await _pump(
            tester,
            _bar(
              window: window,
              type: StratumTopNavigationType.base,
              parts: window == WindowSize.desktop
                  ? const {'minimize'}
                  : const {},
              left: _stub('left'),
              center: _stub('center'),
              right: _stub('right'),
            ),
          );
          final isDesktop = window == WindowSize.desktop;
          final order = _drawnOrder(tester, {
            ..._namedParts(),
            'left': _byKey('left'),
          });
          expect(order, [
            if (isDesktop) 'minimize',
            'left',
            'center',
            'right',
          ], reason: window.name);
        }
      },
    );

    testWidgets(
      'a bar with a center slot hugs its height inside a loose tall parent',
      (tester) async {
        await _pump(
          tester,
          Center(
            child: _bar(
              window: WindowSize.desktop,
              type: StratumTopNavigationType.base,
              center: _stub('center'),
            ),
          ),
        );
        expect(tester.getSize(_barFinder).height, 64);
      },
    );
  });

  group('StratumTopNavigation brand, search, and right side looks', () {
    testWidgets(
      'desktop brand draws the minimize button, the brand, then the center '
      'and right slots',
      (tester) async {
        await _pump(
          tester,
          _bar(
            window: WindowSize.desktop,
            type: StratumTopNavigationType.brand,
            parts: const {'minimize'},
            brand: _stub('brand'),
            center: _stub('center'),
            right: _stub('right'),
          ),
        );
        expect(_drawnOrder(tester, _namedParts()), [
          'minimize',
          'brand',
          'center',
          'right',
        ]);
      },
    );

    testWidgets(
      'mobile brand draws the logo, title, badge, and info, then the actions '
      'and the caret, and no back control',
      (tester) async {
        await _pump(
          tester,
          _bar(
            window: WindowSize.mobile,
            type: StratumTopNavigationType.brand,
            parts: const {
              'title',
              'badge',
              'info',
              'search',
              'sort',
              'filter',
              'more',
              'close',
            },
            brand: _stub('brand'),
            right: _stub('right'),
            showSubMenu: true,
          ),
          view: const Size(1000, 800),
        );
        expect(_drawnOrder(tester, _namedParts()), [
          'brand',
          'title',
          'badge',
          'info',
          'search',
          'sort',
          'filter',
          'right',
          'more',
          'close',
          'caret',
        ]);
        expect(find.byType(StratumBackButton), findsNothing);
      },
    );

    testWidgets(
      'brand renders in the left spot on desktop and as a 40 px logo before '
      'the title on mobile',
      (tester) async {
        await _pump(
          tester,
          _bar(
            window: WindowSize.desktop,
            type: StratumTopNavigationType.brand,
            brand: _stub('brand'),
          ),
        );
        final space = StratumTheme.of(tester.element(_barFinder)).space;
        expect(_startOf(tester, _byKey('brand')), space.xs + space.pageSpace);
        expect(tester.getSize(_byKey('brand')), const Size(40, 40));

        await _pump(
          tester,
          _bar(
            window: WindowSize.mobile,
            type: StratumTopNavigationType.brand,
            parts: const {'title'},
            brand: _stub('brand'),
          ),
          view: _phone,
        );
        expect(tester.getSize(_byKey('brand')), const Size(_logoBox, _logoBox));
        expect(
          _startOf(tester, _byKey('brand')),
          lessThan(_startOf(tester, _in(find.text(_title)))),
        );
      },
    );

    testWidgets(
      'mobile search draws the back control, the field as given, then the '
      'trailing actions',
      (tester) async {
        await _pump(
          tester,
          _bar(
            window: WindowSize.mobile,
            type: StratumTopNavigationType.search,
            parts: const {'back', 'sort', 'filter', 'more', 'close'},
            searchField: _field,
            right: _stub('right'),
          ),
          view: const Size(1000, 800),
        );
        expect(_drawnOrder(tester, _namedParts()), [
          'field',
          'sort',
          'filter',
          'right',
          'more',
          'close',
        ]);
        expect(find.byWidget(_field), findsOneWidget);
        expect(
          _startOf(tester, _in(find.byType(StratumBackButton))),
          lessThan(_startOf(tester, _in(find.byWidget(_field)))),
        );
        expect(
          tester.getSize(_in(find.byWidget(_field))).width,
          greaterThan(300),
        );
        expect(tester.getSize(_barFinder).height, greaterThanOrEqualTo(72));
      },
    );

    testWidgets(
      'desktop search at the right side draws the close drawer control, the '
      'field, then the trailing actions',
      (tester) async {
        await _pump(
          tester,
          _bar(
            window: WindowSize.desktop,
            type: StratumTopNavigationType.search,
            position: StratumTopNavigationPosition.rightSide,
            parts: const {'back', 'sort', 'filter', 'more', 'close'},
            searchField: _field,
            right: _stub('right'),
          ),
        );
        expect(_drawnOrder(tester, _namedParts()), [
          'field',
          'sort',
          'filter',
          'right',
          'more',
          'close',
        ]);
        expect(
          _startOf(tester, _in(find.byType(StratumCloseDrawerButton))),
          lessThan(_startOf(tester, _in(find.byWidget(_field)))),
        );
        expect(tester.getSize(_barFinder).height, greaterThanOrEqualTo(72));
      },
    );

    testWidgets('desktop brand with brand and left set asserts', (
      tester,
    ) async {
      final reports = _captureReports();
      await _pump(
        tester,
        _bar(
          window: WindowSize.desktop,
          type: StratumTopNavigationType.brand,
          brand: _stub('brand'),
          left: _stub('left'),
        ),
      );
      expect(reports.join(), allOf(contains('left'), contains('brand')));
      expect(_byKey('brand'), findsOneWidget);
      expect(_byKey('left'), findsNothing);
    });

    testWidgets('searchField with another style or size asserts', (
      tester,
    ) async {
      final reports = _captureReports();
      const shaded = StratumTextInput(style: StratumFieldStyle.shaded);
      const large = StratumTextInput(size: WidgetSize.large);
      const unsized = StratumTextInput();
      for (final field in [_field, unsized]) {
        await _pump(
          tester,
          _bar(
            window: WindowSize.mobile,
            type: StratumTopNavigationType.search,
            searchField: field,
          ),
        );
        expect(reports, isEmpty);
      }
      for (final (field, wrong) in [(shaded, 'style'), (large, 'size')]) {
        await _pump(
          tester,
          _bar(
            window: WindowSize.mobile,
            type: StratumTopNavigationType.search,
            searchField: field,
          ),
        );
        expect(reports.join(), allOf(contains('searchField'), contains(wrong)));
        expect(find.byWidget(field), findsOneWidget);
        reports.clear();
      }
    });

    testWidgets('a minimize button that is not ghost and large asserts', (
      tester,
    ) async {
      final reports = _captureReports();
      const drawn = StratumIconButton(
        icon: Icons.minimize,
        semanticLabel: 'Minimize',
        style: StratumButtonStyle.ghost,
        size: WidgetSize.large,
        onPressed: _noop,
      );
      await _pump(tester, _minimizeBar(drawn));
      expect(reports, isEmpty);

      const filled = StratumIconButton(
        icon: Icons.minimize,
        semanticLabel: 'Minimize',
        size: WidgetSize.large,
        onPressed: _noop,
      );
      const small = StratumIconButton(
        icon: Icons.minimize,
        semanticLabel: 'Minimize',
        style: StratumButtonStyle.ghost,
        size: WidgetSize.medium,
        onPressed: _noop,
      );
      const unsized = StratumIconButton(
        icon: Icons.minimize,
        semanticLabel: 'Minimize',
        style: StratumButtonStyle.ghost,
        onPressed: _noop,
      );
      for (final (button, wrong) in [
        (filled, 'style'),
        (small, 'size'),
        (unsized, 'size'),
      ]) {
        await _pump(tester, _minimizeBar(button));
        expect(
          reports.join(),
          allOf(contains('minimizeButton'), contains(wrong)),
        );
        expect(find.byWidget(button), findsOneWidget);
        reports.clear();
      }
    });

    testWidgets('undrawn combinations fall back and assert', (tester) async {
      final reports = _captureReports();
      await _pump(
        tester,
        _bar(
          window: WindowSize.mobile,
          type: StratumTopNavigationType.title,
          position: StratumTopNavigationPosition.rightSide,
          parts: const {'title', 'back'},
        ),
        view: _phone,
      );
      expect(reports.join(), allOf(contains('mobile'), contains('position')));
      expect(find.byType(StratumBackButton), findsOneWidget);
      expect(find.byType(StratumCloseDrawerButton), findsNothing);
      reports.clear();

      await _pump(
        tester,
        _bar(
          window: WindowSize.desktop,
          type: StratumTopNavigationType.search,
          parts: const {'back', 'sort'},
          searchField: _field,
          right: _stub('right'),
        ),
      );
      expect(reports.join(), allOf(contains('search'), contains('normal')));
      expect(find.byType(StratumBackForwardButton), findsOneWidget);
      expect(
        _startOf(tester, _in(find.byType(StratumBackForwardButton))),
        lessThan(_startOf(tester, _in(find.byWidget(_field)))),
      );
      expect(_in(find.byType(StratumSortButton)), findsOneWidget);
      await _pump(
        tester,
        _bar(
          window: WindowSize.desktop,
          type: StratumTopNavigationType.search,
          searchField: _field,
        ),
      );
      expect(tester.getSize(_barFinder).height, 64);

      for (final type in [
        StratumTopNavigationType.base,
        StratumTopNavigationType.brand,
      ]) {
        reports.clear();
        await _pump(
          tester,
          _bar(
            window: WindowSize.desktop,
            type: type,
            position: StratumTopNavigationPosition.rightSide,
            brand: type == StratumTopNavigationType.brand
                ? _stub('brand')
                : null,
            left: type == StratumTopNavigationType.base ? _stub('left') : null,
          ),
        );
        expect(
          reports.join(),
          allOf(contains(type.name), contains('right side')),
          reason: type.name,
        );
        expect(
          _byKey(type == StratumTopNavigationType.brand ? 'brand' : 'left'),
          findsOneWidget,
          reason: type.name,
        );
        expect(tester.getSize(_barFinder).height, 72, reason: type.name);
      }
    });

    testWidgets('parts outside the variant are dropped and assert', (
      tester,
    ) async {
      final reports = _captureReports();
      final cases = [
        _DropCase(
          part: 'sortButton',
          variant: 'desktop base',
          bar: _bar(
            window: WindowSize.desktop,
            type: StratumTopNavigationType.base,
            parts: const {'sort'},
          ),
          dropped: _in(find.byType(StratumSortButton)),
        ),
        _DropCase(
          part: 'breadcrumbs',
          variant: 'mobile title',
          bar: _bar(
            window: WindowSize.mobile,
            type: StratumTopNavigationType.title,
            parts: const {'title', 'breadcrumbs'},
          ),
          dropped: _in(find.byType(StratumBreadcrumb)),
        ),
        _DropCase(
          part: 'minimizeButton',
          variant: 'desktop title',
          bar: _bar(
            window: WindowSize.desktop,
            type: StratumTopNavigationType.title,
            position: StratumTopNavigationPosition.rightSide,
            parts: const {'title', 'minimize'},
          ),
          dropped: _in(find.byWidget(_minimize)),
        ),
        _DropCase(
          part: 'onBack',
          variant: 'desktop brand',
          bar: _bar(
            window: WindowSize.desktop,
            type: StratumTopNavigationType.brand,
            parts: const {'back'},
          ),
          dropped: _in(find.byType(StratumBackForwardButton)),
        ),
        _DropCase(
          part: 'left',
          variant: 'mobile title',
          bar: _bar(
            window: WindowSize.mobile,
            type: StratumTopNavigationType.title,
            left: _stub('left'),
          ),
          dropped: _byKey('left'),
        ),
        _DropCase(
          part: 'title',
          variant: 'mobile base',
          bar: _bar(
            window: WindowSize.mobile,
            type: StratumTopNavigationType.base,
            parts: const {'title'},
          ),
          dropped: _in(find.text(_title)),
        ),
        _DropCase(
          part: 'brand',
          variant: 'mobile title',
          bar: _bar(
            window: WindowSize.mobile,
            type: StratumTopNavigationType.title,
            brand: _stub('brand'),
          ),
          dropped: _byKey('brand'),
        ),
        _DropCase(
          part: 'searchField',
          variant: 'mobile base',
          bar: _bar(
            window: WindowSize.mobile,
            type: StratumTopNavigationType.base,
            searchField: _field,
          ),
          dropped: _in(find.byWidget(_field)),
        ),
        _DropCase(
          part: 'center',
          variant: 'mobile brand',
          bar: _bar(
            window: WindowSize.mobile,
            type: StratumTopNavigationType.brand,
            center: _stub('center'),
          ),
          dropped: _byKey('center'),
        ),
        _DropCase(
          part: 'center',
          variant: 'desktop title at the right side',
          bar: _bar(
            window: WindowSize.desktop,
            type: StratumTopNavigationType.title,
            position: StratumTopNavigationPosition.rightSide,
            center: _stub('center'),
          ),
          dropped: _byKey('center'),
        ),
        _DropCase(
          part: 'showSubMenu',
          variant: 'desktop title',
          bar: _bar(
            window: WindowSize.desktop,
            type: StratumTopNavigationType.title,
            showSubMenu: true,
          ),
          dropped: _in(find.byType(StratumCaret)),
        ),
        _DropCase(
          part: 'onForward',
          variant: 'mobile title',
          bar: const StratumTopNavigation(
            windowSize: WindowSize.mobile,
            type: StratumTopNavigationType.title,
            onBack: _noop,
            onForward: _noop,
          ),
          dropped: _in(find.byType(StratumBackForwardButton)),
        ),
        _DropCase(
          part: 'onForward',
          variant: 'desktop title',
          bar: const StratumTopNavigation(
            windowSize: WindowSize.desktop,
            type: StratumTopNavigationType.title,
            onForward: _noop,
          ),
          dropped: _in(find.byType(StratumBackForwardButton)),
        ),
        _DropCase(
          part: 'forwardLabel',
          variant: 'desktop title',
          bar: const StratumTopNavigation(
            windowSize: WindowSize.desktop,
            type: StratumTopNavigationType.title,
            forwardLabel: 'Onward',
          ),
          dropped: _in(find.byType(StratumBackForwardButton)),
        ),
        _DropCase(
          part: 'center',
          variant: 'desktop search',
          bar: _bar(
            window: WindowSize.desktop,
            type: StratumTopNavigationType.search,
            position: StratumTopNavigationPosition.rightSide,
            searchField: _field,
            center: _stub('center'),
          ),
          dropped: _byKey('center'),
        ),
      ];
      for (final entry in cases) {
        reports.clear();
        await _pump(tester, entry.bar);
        expect(
          reports.join(),
          allOf(contains(entry.part), contains(entry.variant)),
          reason: entry.part,
        );
        expect(entry.dropped, findsNothing, reason: entry.part);
      }
    });
  });

  group('StratumTopNavigation accessibility gate', () {
    testWidgets(
      'contrast in every theme: the title draws text.default.primary, the '
      'icon icon.default.primary, the desktop hairline border.default.normal, '
      'and the brand icon.color.brand',
      (tester) async {
        final handle = tester.ensureSemantics();
        final themes = [
          defaultThemeSet.light,
          defaultThemeSet.dark,
          defaultThemeSet.highContrastLight,
          defaultThemeSet.highContrastDark,
        ].nonNulls;
        for (final theme in themes) {
          await _pump(
            tester,
            ColoredBox(
              color: theme.color.background.defaults.normal,
              child: const StratumTopNavigation(
                windowSize: WindowSize.mobile,
                type: StratumTopNavigationType.title,
                fullWidth: true,
                title: _title,
                icon: Icon(Icons.home, key: Key('icon')),
              ),
            ),
            view: _phone,
            theme: theme,
          );
          expect(
            tester.widget<Text>(_in(find.text(_title))).style?.color,
            theme.color.text.defaults.primary,
          );
          expect(
            IconTheme.of(tester.element(_byKey('icon'))).color,
            theme.color.icon.defaults.primary,
          );
          expect(
            tester.getSize(_byKey('icon')),
            const Size(_iconBox, _iconBox),
          );
          await expectLater(tester, meetsGuideline(textContrastGuideline));

          await _pump(
            tester,
            _bar(
              window: WindowSize.desktop,
              type: StratumTopNavigationType.brand,
              brand: const Icon(Icons.star, key: Key('brand')),
            ),
            theme: theme,
          );
          expect(
            tester
                .widget<ContainerLayout>(
                  _in(find.byType(ContainerLayout)).first,
                )
                .style!
                .border,
            Border(
              bottom: BorderSide(
                color: theme.color.border.defaults.normal,
                width: _hairline,
              ),
            ),
          );
          expect(
            IconTheme.of(tester.element(_byKey('brand'))).color,
            theme.color.icon.color.brand,
          );
        }
        handle.dispose();
      },
    );
  });

  group('StratumTopNavigation slot row yields in order', () {
    testWidgets(
      'a full-width center field keeps the left slot at its own width and '
      'fills the rest',
      (tester) async {
        for (final direction in TextDirection.values) {
          await _pump(
            tester,
            _bar(
              window: WindowSize.desktop,
              type: StratumTopNavigationType.base,
              fullWidth: false,
              left: const SizedBox(key: Key('left'), width: 300, height: 40),
              center: _field,
              right: const SizedBox(key: Key('right'), width: 120, height: 40),
            ),
            view: const Size(900, 800),
            textDirection: direction,
          );
          expect(tester.takeException(), isNull, reason: direction.name);
          expect(tester.getSize(_byKey('left')).width, 300);
          expect(tester.getSize(_byKey('right')).width, 120);
          _expectCenterFills(
            _slotRow(tester, direction),
            gap: _desktopGap,
            reason: direction.name,
          );
        }
      },
    );

    testWidgets(
      'a left slot that answers no intrinsic size lays out beside a center',
      (tester) async {
        final lefts = {
          'layout builder': LayoutBuilder(
            builder: (context, constraints) =>
                const SizedBox(key: Key('left'), width: 100, height: 40),
          ),
          'list view': SizedBox(
            key: const Key('left'),
            width: 240,
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (var index = 0; index < 4; index++)
                  const SizedBox(width: 80, height: 40),
              ],
            ),
          ),
        };
        for (final direction in TextDirection.values) {
          for (final MapEntry(key: name, value: left) in lefts.entries) {
            final reason = '${direction.name} $name';
            await _pump(
              tester,
              _bar(
                window: WindowSize.desktop,
                type: StratumTopNavigationType.base,
                left: left,
                center: _stub('center'),
                right: _stub('right'),
              ),
              view: const Size(900, 800),
              textDirection: direction,
            );
            expect(tester.takeException(), isNull, reason: reason);
            expect(_byKey('left'), findsOneWidget, reason: reason);
            expect(_byKey('center'), findsOneWidget, reason: reason);
            expect(
              tester.getSize(_byKey('center')).width,
              greaterThan(0),
              reason: reason,
            );
          }
        }
      },
    );

    testWidgets(
      'when every cell fits the center sits on the bar middle, and a capped '
      'row beside the minimize button stays centred',
      (tester) async {
        for (final direction in TextDirection.values) {
          await _pump(
            tester,
            _bar(
              window: WindowSize.desktop,
              type: StratumTopNavigationType.base,
              left: _stub('left'),
              center: const SizedBox(
                key: Key('center'),
                width: 200,
                height: 40,
              ),
              right: const SizedBox(key: Key('right'), width: 120, height: 40),
            ),
            textDirection: direction,
          );
          final barMiddle = tester.getRect(_barFinder).center.dx;
          expect(
            tester.getRect(_byKey('center')).center.dx,
            closeTo(barMiddle, _tolerance),
            reason: direction.name,
          );

          await _pump(
            tester,
            _bar(
              window: WindowSize.desktop,
              type: StratumTopNavigationType.base,
              fullWidth: false,
              parts: const {'minimize'},
              left: _stub('left'),
              right: _stub('right'),
            ),
            textDirection: direction,
          );
          final outer = _slotRow(tester, direction, innermost: false);
          expect(
            outer.center.center.dx,
            closeTo(tester.getRect(_barFinder).center.dx, _tolerance),
            reason: '${direction.name} capped',
          );
        }
      },
    );

    testWidgets(
      'mobile base draws its left, center, and right slots with the center on '
      'the bar middle',
      (tester) async {
        final reports = _captureReports();
        for (final direction in TextDirection.values) {
          await _pump(
            tester,
            _bar(
              window: WindowSize.mobile,
              type: StratumTopNavigationType.base,
              left: _stub('left'),
              center: _stub('center'),
              right: _stub('right'),
            ),
            view: _phone,
            textDirection: direction,
          );
          expect(reports, isEmpty, reason: direction.name);
          for (final name in ['left', 'center', 'right']) {
            expect(_byKey(name), findsOneWidget, reason: name);
          }
          expect(
            tester.getRect(_byKey('center')).center.dx,
            closeTo(tester.getRect(_barFinder).center.dx, _tolerance),
            reason: direction.name,
          );
        }
      },
    );
  });

  group('the title keeps its room before the breadcrumbs', () {
    testWidgets(
      'a row too narrow for the center floor shrinks the center below it and '
      'keeps the left and right slots whole',
      (tester) async {
        await _pump(
          tester,
          _bar(
            window: WindowSize.desktop,
            type: StratumTopNavigationType.base,
            left: _stub('left'),
            center: _field,
            right: const SizedBox(key: Key('right'), width: 120, height: 40),
          ),
          view: const Size(300, 800),
        );

        final slots = _slotRow(tester, TextDirection.ltr);
        expect(tester.takeException(), isNull);
        expect(slots.start.width, 40);
        expect(slots.end.width, 120);
        expect(
          slots.center.width,
          closeTo(slots.row.width - 40 - 120 - 2 * _desktopGap, _tolerance),
        );
        expect(slots.center.width, lessThan(_centerFloor));
      },
    );

    testWidgets(
      'a base look with a wide left slot and a center gives the center up '
      'first, then the right slot, before the left slot clips',
      (tester) async {
        await _pump(
          tester,
          _bar(
            window: WindowSize.desktop,
            type: StratumTopNavigationType.base,
            left: const SizedBox(key: Key('left'), width: 2000, height: 40),
            center: _field,
            right: _stub('right'),
          ),
          view: const Size(900, 800),
        );

        final slots = _slotRow(tester, TextDirection.ltr);
        expect(tester.takeException(), isNull);
        expect(slots.center.width, 0);
        expect(slots.end.width, 0);
        expect(slots.start.width, lessThan(2000));
        expect(slots.start.right, lessThanOrEqualTo(slots.end.left));
      },
    );

    testWidgets(
      'a mobile base bar with a left slot and a center keeps its floor height '
      'with no center floor',
      (tester) async {
        await _pump(
          tester,
          _bar(
            window: WindowSize.mobile,
            type: StratumTopNavigationType.base,
            left: const SizedBox(key: Key('left'), width: 160, height: 40),
            center: _field,
            right: _stub('right'),
          ),
          view: _phone,
        );

        final slots = _slotRow(tester, TextDirection.ltr);
        expect(tester.takeException(), isNull);
        expect(slots.start.width, 160);
        expect(tester.getSize(_barFinder).height, 72);
      },
    );
  });

  group('StratumTopNavigation give-way order of a bar with no title', () {
    testWidgets('width sweep: no two parts paint over each other and the fixed '
        'parts keep their size, at every width down to 0', (tester) async {
      _captureReports();
      for (final test in _bareCases()) {
        final wide = await _bareShot(
          tester,
          test.row,
          width: _bareWidths.first,
          direction: test.direction,
          scale: test.scale,
        );
        for (final width in _bareWidths) {
          final reason =
              '${test.row.name} ${test.direction.name} x${test.scale} '
              'at $width';
          final shot = await _bareShot(
            tester,
            test.row,
            width: width,
            direction: test.direction,
            scale: test.scale,
          );
          final names = test.row.parts.keys.toList();
          for (var first = 0; first < names.length; first++) {
            for (var second = first + 1; second < names.length; second++) {
              final a = shot.painted[names[first]]!;
              final b = shot.painted[names[second]]!;
              if (a.width <= _tolerance || b.width <= _tolerance) continue;
              expect(
                a.deflate(0.01).overlaps(b.deflate(0.01)),
                isFalse,
                reason: '$reason: ${names[first]} over ${names[second]}',
              );
            }
          }
          for (final name in test.row.fixed) {
            expect(
              shot.laidOut[name]!.size,
              wide.laidOut[name]!.size,
              reason: '$reason: $name keeps its size',
            );
          }
        }
      }
    });

    testWidgets(
      'width sweep: the center gives up room first, then the right slot, then '
      'the left slot or the search field, each down to nothing before the next '
      'moves',
      (tester) async {
        _captureReports();
        for (final test in _bareCases()) {
          final row = test.row;
          final wide = await _bareShot(
            tester,
            row,
            width: _bareWidths.first,
            direction: test.direction,
            scale: test.scale,
          );
          final rightFull = wide.paintedWidth('right');
          final slotFull = row.slot == 'field'
              ? tester
                    .renderObject<RenderBox>(row.parts['field']!)
                    .getMinIntrinsicWidth(double.infinity)
              : wide.paintedWidth(row.slot);
          for (final width in _bareWidths) {
            final reason =
                '${row.name} ${test.direction.name} x${test.scale} '
                'at $width';
            final shot = await _bareShot(
              tester,
              row,
              width: width,
              direction: test.direction,
              scale: test.scale,
            );
            final centerGone =
                row.center == null ||
                shot.paintedWidth(row.center!) <= _tolerance;
            final rightMoved = shot.paintedWidth('right') < rightFull - 0.5;
            final rightGone = shot.paintedWidth('right') <= _tolerance;
            final slotMoved = shot.paintedWidth(row.slot) < slotFull - 0.5;
            if (rightMoved) {
              expect(
                centerGone,
                isTrue,
                reason: '$reason: right before center',
              );
            }
            if (slotMoved) {
              expect(
                centerGone && rightGone,
                isTrue,
                reason:
                    '$reason: ${row.slot} before the center and the right slot',
              );
            }
          }
        }
      },
    );

    testWidgets(
      'width sweep: a search row gives up its right slot first, the field then '
      'holds its least width, and only then do the end controls clip',
      (tester) async {
        _captureReports();
        for (final row in _bareRows().where((row) => row.slot == 'field')) {
          for (final direction in TextDirection.values) {
            final wide = await _bareShot(
              tester,
              row,
              width: _bareWidths.first,
              direction: direction,
              scale: 1,
            );
            final least = tester
                .renderObject<RenderBox>(row.parts['field']!)
                .getMinIntrinsicWidth(double.infinity);
            final rightFull = wide.paintedWidth('right');
            expect(
              wide.paintedWidth('field'),
              greaterThan(least),
              reason: '${row.name} fills at the widest row',
            );
            for (final width in _bareWidths) {
              final reason = '${row.name} ${direction.name} at $width';
              final shot = await _bareShot(
                tester,
                row,
                width: width,
                direction: direction,
                scale: 1,
              );
              final field = shot.paintedWidth('field');
              final rightGone = shot.paintedWidth('right') <= _tolerance;
              final rightMoved = shot.paintedWidth('right') < rightFull - 0.5;
              final endClipped =
                  shot.painted['more']!.width <
                  shot.laidOut['more']!.width - _tolerance;

              if (field < least - 0.5) {
                expect(
                  shot.paintedWidth('more'),
                  lessThanOrEqualTo(_tolerance),
                  reason: '$reason: field cut only by the row edge',
                );
              }
              if (rightMoved) {
                expect(
                  field,
                  lessThanOrEqualTo(least + 0.5),
                  reason: '$reason: right',
                );
              }
              if (endClipped) {
                expect(rightGone, isTrue, reason: '$reason: end after right');
              }
            }
          }
        }
      },
    );

    testWidgets(
      'a left slot that fills the width it is given takes the room the center '
      'and the right slot give up, and paints over nothing',
      (tester) async {
        await _pump(
          tester,
          _inRow(
            _bar(
              window: WindowSize.desktop,
              type: StratumTopNavigationType.base,
              left: Row(children: [_stub('left')]),
              center: const SizedBox(
                key: Key('center'),
                width: 300,
                height: 40,
              ),
              right: const SizedBox(key: Key('right'), width: 120, height: 40),
            ),
            900,
          ),
          view: const Size(1200, 800),
        );
        expect(tester.takeException(), isNull);
        expect(
          _paintedRect(tester.renderObject(_byKey('center'))).width,
          lessThan(0.5),
        );
        expect(
          _paintedRect(tester.renderObject(_byKey('right'))).width,
          lessThan(0.5),
        );
        expect(tester.getRect(_byKey('left')).right, lessThanOrEqualTo(900));
      },
    );

    testWidgets(
      'a left slot that answers no intrinsic size lays out in a row with room, '
      'on every look that draws it',
      (tester) async {
        final builder = LayoutBuilder(
          builder: (context, constraints) =>
              const SizedBox(key: Key('left'), width: 100, height: 40),
        );
        final looks = {
          'mobile base': (
            WindowSize.mobile,
            StratumTopNavigationPosition.normal,
          ),
          'desktop base': (
            WindowSize.desktop,
            StratumTopNavigationPosition.normal,
          ),
          'right side base': (
            WindowSize.desktop,
            StratumTopNavigationPosition.rightSide,
          ),
        };
        _captureReports();
        for (final MapEntry(key: name, value: look) in looks.entries) {
          await _pump(
            tester,
            _bar(
              window: look.$1,
              type: StratumTopNavigationType.base,
              position: look.$2,
              left: builder,
              right: _stub('right'),
            ),
            view: const Size(900, 800),
          );
          expect(tester.takeException(), isNull, reason: name);
          expect(tester.getSize(_byKey('left')).width, 100, reason: name);
        }
      },
    );

    testWidgets(
      'a mobile brand bar with no title keeps the logo its size in a narrow '
      'row, whole in the part its cell never clips',
      (tester) async {
        final bar = _bar(
          window: WindowSize.mobile,
          type: StratumTopNavigationType.brand,
          parts: const {'badge'},
          brand: const Icon(Icons.star, key: Key('logo')),
          right: _caption('right'),
        );
        await _pump(tester, _inRow(bar, 3000), view: const Size(4000, 800));
        final full = tester.getSize(_byKey('logo'));
        for (final width in [200.0, 80.0, 60.0, 52.0, 48.0, 44.0]) {
          await _pump(tester, _inRow(bar, width), view: const Size(4000, 800));
          expect(tester.takeException(), isNull, reason: '$width');
          final logo = tester.renderObject<RenderBox>(_byKey('logo'));
          expect(logo.size, full, reason: 'logo size at $width');
          RenderObject child = logo;
          while (child.parent is! RenderTopNavigationEnd) {
            child = child.parent!;
          }
          final cell = child.parent! as RenderTopNavigationEnd;
          expect(
            child,
            same(cell.firstChild),
            reason: 'the logo sits in the part the cell clips at $width',
          );
          expect(cell.clipRectOf(child as RenderBox), isNull, reason: '$width');
        }
      },
    );

    testWidgets('a left slot clipped to nothing leaves the focus order and the '
        'semantics tree, and one clipped in part keeps both', (tester) async {
      final handle = tester.ensureSemantics();
      final node = FocusNode(debugLabel: 'left');
      addTearDown(node.dispose);
      final row = _BareRow(
        name: 'desktop base',
        bar: _bar(
          window: WindowSize.desktop,
          type: StratumTopNavigationType.base,
          left: Semantics(
            label: 'Left control',
            button: true,
            child: Focus(
              key: const Key('left'),
              focusNode: node,
              child: const SizedBox(width: 120, height: 40),
            ),
          ),
          center: const SizedBox(width: 400, height: 40),
          right: const SizedBox(width: 80, height: 40),
        ),
        parts: {'left': _byKey('left')},
        fixed: const [],
        slot: 'left',
      );
      Future<_BareShot> at(double width) async {
        final shot = await _bareShot(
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
      for (final width in _bareWidths) {
        final shot = await at(width);
        if (shot.paintedWidth('left') > _tolerance &&
            shot.laidOut['left']!.width - shot.paintedWidth('left') > 1) {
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
      expect(_in(find.bySemanticsLabel('Left control')), findsOneWidget);

      var hiddenWidth = -1.0;
      for (final width in _bareWidths) {
        final shot = await at(width);
        if (shot.laidOut['left']!.width > _tolerance &&
            shot.paintedWidth('left') <= _tolerance) {
          hiddenWidth = width;
          break;
        }
      }
      expect(hiddenWidth, greaterThanOrEqualTo(0));
      expect(node.hasFocus, isFalse, reason: 'clipped to nothing');
      expect(_in(find.bySemanticsLabel('Left control')), findsNothing);
      handle.dispose();
    });
  });
}
