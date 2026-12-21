import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/semantics.dart' show SemanticsAction, SemanticsNode;
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/breadcrumb/stratum_breadcrumb_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/breadcrumb/stratum_breadcrumb_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/breadcrumb/stratum_breadcrumb_separator.dart';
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
import 'package:flutter_stratum_ui/src/components/navigation/breadcrumb/breadcrumb_fit.dart';
import 'package:flutter_stratum_ui/src/components/navigation/breadcrumb/breadcrumb_separator.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_options.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_parts.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_title_split.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

const _wide = Size(1600, 800);
const _phone = Size(400, 800);
const _title = 'Settings';
const _actionSide = 40.0;
const _iconBox = 24.0;
const _hairline = 0.5;

/// Where the drawn minimize button's center sits from its cell's start.
const double _minimizeDrawnCenter = 8 + _actionSide / 2;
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

/// The keys of three 40 px actions in the right slot.
const _actionKeys = ['action 1', 'action 2', 'action 3'];

/// A breadcrumb trail about 500 px wide at the default text scale.
final _longCrumbs = StratumBreadcrumb(
  items: [
    for (var index = 0; index < 5; index++)
      StratumBreadcrumbItem(label: 'Section number $index', onPressed: _noop),
  ],
);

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

/// The parts a mobile or right side title look draws.
const _roomyTitleParts = {
  'title',
  'back',
  'icon',
  'badge',
  'info',
  'search',
  'sort',
  'filter',
  'more',
  'close',
};

/// The parts a desktop title look at the normal position draws.
const _desktopTitleParts = {
  'title',
  'back',
  'icon',
  'badge',
  'info',
  'breadcrumbs',
  'minimize',
};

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

/// A breadcrumb trail of [count] sections, each about 110 px wide at the
/// default text scale.
StratumBreadcrumb _trail(int count) => StratumBreadcrumb(
  items: [
    for (var index = 0; index < count; index++)
      StratumBreadcrumbItem(label: 'Section number $index', onPressed: _noop),
  ],
);

/// A long enough title to be cut in a narrow row.
const _longTitle = 'A very long page title for the settings area of the app';

/// A desktop title bar at the normal position with [title] and [breadcrumbs]
/// and the title parts passed.
StratumTopNavigation _titleBar({
  String title = _title,
  StratumBreadcrumb? breadcrumbs,
  Widget? icon,
  StratumBadge? badge,
  Widget? infoButton,
  WindowSize window = WindowSize.desktop,
}) => StratumTopNavigation(
  windowSize: window,
  type: StratumTopNavigationType.title,
  fullWidth: true,
  title: title,
  icon: icon,
  badge: badge,
  infoButton: infoButton,
  breadcrumbs: breadcrumbs,
);

RenderTopNavigationTitleSplit _split(WidgetTester tester) =>
    tester.renderObject<RenderTopNavigationTitleSplit>(
      _in(find.byType(TopNavigationTitleSplit)),
    );

Rect _rectOf(RenderBox box) => box.localToGlobal(Offset.zero) & box.size;

RenderBreadcrumbFitRow _fitRow(WidgetTester tester) => tester
    .renderObject<RenderBreadcrumbFitRow>(_in(find.byType(BreadcrumbFitRow)));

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

void main() {
  group('StratumTopNavigation part placement', () {
    testWidgets(
      'mobile title draws the icon and title with badge and info, then the '
      'actions and the caret',
      (tester) async {
        await _pump(
          tester,
          _bar(
            window: WindowSize.mobile,
            type: StratumTopNavigationType.title,
            parts: _roomyTitleParts,
            right: _stub('right'),
            showSubMenu: true,
          ),
          view: const Size(1000, 800),
        );
        expect(_drawnOrder(tester, _namedParts()), [
          'icon',
          'title',
          'badge',
          'info',
          'right',
          'search',
          'sort',
          'filter',
          'more',
          'close',
          'caret',
        ]);
      },
    );

    testWidgets(
      'desktop title draws the minimize button, breadcrumbs, icon, title, '
      'badge, and info',
      (tester) async {
        await _pump(
          tester,
          _bar(
            window: WindowSize.desktop,
            type: StratumTopNavigationType.title,
            parts: _desktopTitleParts,
            right: _stub('right'),
          ),
        );
        expect(_drawnOrder(tester, _namedParts()), [
          'minimize',
          'breadcrumbs',
          'icon',
          'title',
          'badge',
          'info',
          'right',
        ]);
      },
    );

    testWidgets(
      'desktop title with a capped row draws the minimize button at the bar '
      'start outside the row, and with a full row inside it',
      (tester) async {
        final capped = _bar(
          window: WindowSize.desktop,
          type: StratumTopNavigationType.title,
          parts: _desktopTitleParts,
          fullWidth: false,
        );
        await _pump(tester, capped);
        final cap = StratumTheme.of(tester.element(_barFinder))
            .layouts
            .maxWidthContent;
        final rowStart = (_wide.width - cap) / 2;
        final minimize = _in(find.byWidget(_minimize));
        expect(_startOf(tester, minimize), lessThan(rowStart));
        expect(
          tester.getCenter(minimize).dx,
          StratumTheme.of(tester.element(_barFinder)).space.xs2 +
              _minimizeDrawnCenter,
        );

        await _pump(
          tester,
          _bar(
            window: WindowSize.desktop,
            type: StratumTopNavigationType.title,
            parts: _desktopTitleParts,
          ),
        );
        expect(
          _startOf(tester, _in(find.byWidget(_minimize))),
          lessThan(_startOf(tester, _byKey('icon'))),
        );
      },
    );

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

    testWidgets('desktop title keeps its center and right slots', (
      tester,
    ) async {
      await _pump(
        tester,
        _bar(
          window: WindowSize.desktop,
          type: StratumTopNavigationType.title,
          parts: const {'title', 'back'},
          center: _stub('center'),
          right: _stub('right'),
        ),
      );
      expect(_byKey('center'), findsOneWidget);
      expect(_byKey('right'), findsOneWidget);
    });

    testWidgets(
      'searchButton infoButton and moreButton render in their drawn spots and '
      'nothing renders when null',
      (tester) async {
        await _pump(
          tester,
          _bar(
            window: WindowSize.mobile,
            type: StratumTopNavigationType.title,
            parts: _roomyTitleParts,
            right: _stub('right'),
          ),
          view: const Size(1000, 800),
        );
        expect(
          _startOf(tester, _byKey('info')),
          greaterThan(_startOf(tester, _in(find.text(_title)))),
        );
        expect(
          _startOf(tester, _byKey('info')),
          lessThan(_startOf(tester, _byKey('right'))),
        );
        expect(
          _startOf(tester, _byKey('search')),
          greaterThan(_startOf(tester, _byKey('right'))),
        );
        expect(
          _startOf(tester, _byKey('more')),
          greaterThan(_startOf(tester, _byKey('search'))),
        );

        await _pump(
          tester,
          _bar(
            window: WindowSize.mobile,
            type: StratumTopNavigationType.title,
            parts: const {'title', 'back'},
          ),
        );
        for (final name in ['search', 'info', 'more']) {
          expect(_byKey(name), findsNothing, reason: name);
        }
        expect(_in(find.byType(StratumCaret)), findsNothing);
      },
    );

    testWidgets('showSubMenu renders a trailing caret with no tap action', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        _bar(
          window: WindowSize.mobile,
          type: StratumTopNavigationType.title,
          parts: const {'title', 'back'},
          showSubMenu: true,
          right: _stub('right'),
        ),
      );
      final caret = _in(find.byType(StratumCaret));
      expect(caret, findsOneWidget);
      expect(
        _startOf(tester, caret),
        greaterThan(_startOf(tester, _byKey('right'))),
      );
      final widget = tester.widget<StratumCaret>(caret);
      expect(widget.direction, StratumCaretDirection.end);
      expect(widget.style, StratumCaretGlyph.light);

      await tester.tap(caret, warnIfMissed: false);
      await tester.pump();
      expect(
        find.descendant(of: caret, matching: find.byType(StratumInkWell)),
        findsNothing,
      );
      final tappable = _nodesUnder(
        tester.getSemantics(_barFinder),
      ).where((node) => node.getSemanticsData().hasAction(SemanticsAction.tap));
      expect(tappable.map((node) => node.label), ['Back']);
      handle.dispose();
    });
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
          'right',
          'search',
          'sort',
          'filter',
          'more',
          'close',
          'caret',
        ]);
        expect(find.byType(StratumBackButton), findsNothing);
      },
    );

    testWidgets(
      'brand renders in the left spot on desktop and as a 24 px logo before '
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
        expect(tester.getSize(_byKey('brand')), const Size(_iconBox, _iconBox));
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
          'right',
          'sort',
          'filter',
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
          'right',
          'sort',
          'filter',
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

    testWidgets(
      'desktop title at the right side draws the icon, title, badge, and '
      'info, then the actions and the caret',
      (tester) async {
        await _pump(
          tester,
          _bar(
            window: WindowSize.desktop,
            type: StratumTopNavigationType.title,
            position: StratumTopNavigationPosition.rightSide,
            parts: _roomyTitleParts,
            right: _stub('right'),
            showSubMenu: true,
          ),
        );
        expect(_drawnOrder(tester, _namedParts()), [
          'icon',
          'title',
          'badge',
          'info',
          'right',
          'search',
          'sort',
          'filter',
          'more',
          'close',
          'caret',
        ]);
        expect(find.byType(StratumCloseDrawerButton), findsOneWidget);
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
      'text scale: at 200 percent the title keeps one ellipsized line, the '
      'bar grows, and nothing overflows',
      (tester) async {
        const look = StratumTopNavigation(
          windowSize: WindowSize.mobile,
          type: StratumTopNavigationType.title,
          fullWidth: true,
          title: 'A very long page title A very long page title A very long',
          sortButton: _sort,
          filterButton: _filter,
          closeButton: _close,
        );
        const titleOnly = StratumTopNavigation(
          windowSize: WindowSize.mobile,
          type: StratumTopNavigationType.title,
          fullWidth: true,
          title: _title,
        );
        await _pump(tester, titleOnly, view: _phone);
        final normalHeight = tester.getSize(_barFinder).height;
        // The row holds the platform's tap line, so a title below it fits
        // the floor; a larger scale pushes the bar past it.
        await _pump(tester, titleOnly, view: _phone, textScale: 3);
        expect(tester.getSize(_barFinder).height, greaterThan(normalHeight));

        await _pump(tester, look, view: _phone, textScale: 2);
        final text = tester.widget<Text>(_in(find.byType(Text)).first);
        expect(text.maxLines, 1);
        expect(text.overflow, TextOverflow.ellipsis);
        expect(tester.takeException(), isNull);
        final actions = {
          find.byType(StratumSortButton): _sort,
          find.byType(StratumFilterButton): _filter,
          find.byType(StratumCloseButton): _close,
        };
        final inBar = {
          for (final entry in actions.entries)
            entry.value: tester.getSize(_in(entry.key)),
        };
        for (final entry in actions.entries) {
          await _pump(tester, entry.value, view: _phone, textScale: 2);
          final alone = tester.getSize(find.byWidget(entry.value));
          expect(inBar[entry.value], alone);
          expect(alone.shortestSide, greaterThanOrEqualTo(_actionSide));
        }
      },
    );

    testWidgets(
      'text scale: at 200 percent a desktop title with a long breadcrumb trail '
      'shows no overflow',
      (tester) async {
        await _pump(
          tester,
          StratumTopNavigation(
            windowSize: WindowSize.desktop,
            type: StratumTopNavigationType.title,
            fullWidth: true,
            title: 'A very long page title',
            breadcrumbs: StratumBreadcrumb(
              items: [
                for (var index = 0; index < 8; index++)
                  StratumBreadcrumbItem(
                    label: 'Section number $index',
                    onPressed: _noop,
                  ),
              ],
            ),
          ),
          view: const Size(900, 800),
          textScale: 2,
        );
        expect(tester.takeException(), isNull);
      },
    );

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

    testWidgets(
      'contrast: a dark bar in a light app draws its title in the dark '
      "theme's text.default.primary",
      (tester) async {
        final handle = tester.ensureSemantics();
        tester.view.physicalSize = _phone;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          StratumThemeApplication(
            themes: defaultThemeSet,
            themeMode: ThemeMode.light,
            child: const Directionality(
              textDirection: TextDirection.ltr,
              child: Center(
                child: StratumTopNavigation(
                  windowSize: WindowSize.mobile,
                  type: StratumTopNavigationType.title,
                  themeMode: ThemeMode.dark,
                  title: _title,
                ),
              ),
            ),
          ),
        );
        expect(
          tester.widget<Text>(_in(find.text(_title))).style?.color,
          defaultThemeSet.dark!.color.text.defaults.primary,
        );
        await expectLater(tester, meetsGuideline(textContrastGuideline));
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
      'text scale: at 200 percent a desktop title with every start part, a '
      'center slot, and three actions keeps the actions whole and shows no '
      'overflow',
      (tester) async {
        for (final direction in TextDirection.values) {
          for (final fullWidth in [true, false]) {
            final reason = '${direction.name} fullWidth $fullWidth';
            await _pump(
              tester,
              _bar(
                window: WindowSize.desktop,
                type: StratumTopNavigationType.title,
                fullWidth: fullWidth,
                parts: const {
                  'back',
                  'title',
                  'minimize',
                  'icon',
                  'badge',
                  'info',
                  'breadcrumbs',
                },
                center: const SizedBox(width: 120, height: 40),
                right: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final name in _actionKeys)
                      SizedBox(key: Key(name), width: 40, height: 40),
                  ],
                ),
              ),
              view: const Size(1024, 800),
              textScale: 2,
              textDirection: direction,
            );
            expect(tester.takeException(), isNull, reason: reason);
            for (final name in _actionKeys) {
              expect(
                tester.getSize(_byKey(name)),
                const Size(_actionSide, _actionSide),
                reason: '$reason $name',
              );
            }
          }
        }
      },
    );

    testWidgets(
      'a desktop title with a long breadcrumb trail leaves a full-width center '
      'field all the room the start and end cells leave',
      (tester) async {
        for (final direction in TextDirection.values) {
          await _pump(
            tester,
            StratumTopNavigation(
              windowSize: WindowSize.desktop,
              type: StratumTopNavigationType.title,
              fullWidth: true,
              onBack: _noop,
              title: _title,
              icon: const Icon(Icons.home, key: Key('icon')),
              badge: _badge,
              infoButton: _stub('info'),
              breadcrumbs: _longCrumbs,
              center: _field,
              right: const SizedBox(key: Key('right'), width: 120, height: 40),
            ),
            view: const Size(1280, 800),
            textDirection: direction,
          );
          expect(tester.takeException(), isNull, reason: direction.name);
          final slots = _slotRow(tester, direction);
          expect(slots.center.width, greaterThan(0), reason: direction.name);
          _expectCenterFills(slots, gap: _desktopGap, reason: direction.name);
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

  group('StratumTopNavigation row under pressure', () {
    testWidgets(
      'a wide center leaves the desktop title its fixed parts whole and clear '
      'of the center',
      (tester) async {
        Future<Map<String, Rect>> rectsWith(Widget? center) async {
          await _pump(
            tester,
            _bar(
              window: WindowSize.desktop,
              type: StratumTopNavigationType.title,
              parts: const {'back', 'title', 'icon', 'badge', 'info'},
              center: center,
            ),
            view: const Size(900, 800),
          );
          expect(tester.takeException(), isNull);
          return {
            'back': tester.getRect(_in(find.byType(StratumBackForwardButton))),
            'icon': tester.getRect(_byKey('icon')),
            'badge': tester.getRect(_in(find.byType(StratumBadge))),
            'info': tester.getRect(_byKey('info')),
          };
        }

        final alone = await rectsWith(null);
        final squeezed = await rectsWith(
          const SizedBox(key: Key('center'), width: 2000, height: 40),
        );
        final center = tester.getRect(_byKey('center'));
        for (final MapEntry(key: name, value: rect) in squeezed.entries) {
          expect(rect.size, alone[name]!.size, reason: name);
          expect(rect.right, lessThanOrEqualTo(center.left), reason: name);
        }
      },
    );

    testWidgets(
      'keyboard: the minimize button keeps focus and a center field keeps its '
      'text while the window grows past the room beside the row',
      (tester) async {
        await _pump(
          tester,
          _bar(
            window: WindowSize.desktop,
            type: StratumTopNavigationType.title,
            parts: const {'back', 'title', 'minimize'},
            fullWidth: false,
            center: const StratumTextInput(placeholder: 'Find'),
          ),
          view: const Size(1000, 800),
        );
        await tester.enterText(_in(find.byType(EditableText)), 'kept');
        bool minimizeHasFocus() =>
            FocusManager.instance.primaryFocus?.context
                ?.findAncestorWidgetOfExactType<StratumIconButton>() ==
            _minimize;
        final minimize = _in(find.byWidget(_minimize));
        final element = tester.element(minimize);
        Focus.of(
          tester.element(
            find.descendant(of: minimize, matching: find.byType(Icon)),
          ),
        ).requestFocus();
        await tester.pump();
        expect(minimizeHasFocus(), isTrue);
        final node = FocusManager.instance.primaryFocus;

        tester.view.physicalSize = const Size(1300, 800);
        await tester.pump();

        expect(tester.element(minimize), same(element));
        expect(FocusManager.instance.primaryFocus, same(node));
        expect(_in(find.text('kept')), findsOneWidget);
      },
    );
  });

  group('the title keeps its room before the breadcrumbs', () {
    testWidgets(
      'a short title leaves the breadcrumbs all the room it does not use',
      (tester) async {
        await _pump(
          tester,
          _titleBar(breadcrumbs: _trail(6)),
          view: const Size(740, 800),
        );

        final split = _split(tester);
        final group = split.lastChild!;
        final trail = split.firstChild!;
        final room = split.constraints.maxWidth;
        expect(tester.takeException(), isNull);
        expect(
          trail.size.width,
          lessThan(trail.getMaxIntrinsicWidth(double.infinity)),
        );
        expect(
          group.size.width,
          closeTo(group.getMaxIntrinsicWidth(double.infinity), _tolerance),
        );
        final gap = _rectOf(group).left - _rectOf(trail).right;
        expect(gap, greaterThan(0));
        expect(
          group.size.width + gap + trail.size.width,
          closeTo(room, _tolerance),
        );
        expect(split.size.width, closeTo(room, _tolerance));
        expect(_rectOf(group).right, closeTo(_rectOf(split).right, _tolerance));
      },
    );

    testWidgets(
      'the breadcrumbs shrink to their least width before the title cuts',
      (tester) async {
        await _pump(
          tester,
          _titleBar(title: _longTitle, breadcrumbs: _trail(6)),
          view: const Size(600, 800),
        );

        final split = _split(tester);
        final trail = split.firstChild!;
        expect(tester.takeException(), isNull);
        expect(
          trail.size.width,
          closeTo(trail.getMinIntrinsicWidth(double.infinity), _tolerance),
        );
        expect(
          tester
              .renderObject<RenderParagraph>(_in(find.text(_longTitle)))
              .didExceedMaxLines,
          isTrue,
        );
        expect(_fitRow(tester).scrolls, isFalse);
      },
    );

    testWidgets('a title and breadcrumbs that fit both keep their own widths', (
      tester,
    ) async {
      await _pump(tester, _titleBar(breadcrumbs: _crumbs), view: _wide);

      final split = _split(tester);
      final group = split.lastChild!;
      final trail = split.firstChild!;
      expect(
        group.size.width,
        closeTo(group.getMaxIntrinsicWidth(double.infinity), _tolerance),
      );
      expect(
        trail.size.width,
        closeTo(trail.getMaxIntrinsicWidth(double.infinity), _tolerance),
      );
      expect(split.size.width, lessThan(split.constraints.maxWidth));
      expect(split.size.width, closeTo(split.getMaxIntrinsicWidth(0), 1));
    });

    testWidgets(
      'a row narrower than the breadcrumbs least width scrolls the trail '
      'inside the row',
      (tester) async {
        final bar = _titleBar(title: _longTitle, breadcrumbs: _trail(6));
        await _pump(tester, bar, view: _wide);
        final least = _split(tester).getMinIntrinsicWidth(double.infinity);

        await _pump(tester, bar, view: Size(least - 40, 800));

        final split = _split(tester);
        expect(tester.takeException(), isNull);
        expect(split.size.width, lessThanOrEqualTo(split.constraints.maxWidth));
        expect(_fitRow(tester).scrolls, isTrue);
        expect(
          split.lastChild!.size.width,
          closeTo(split.lastChild!.getMinIntrinsicWidth(double.infinity), 1),
        );
      },
    );

    testWidgets(
      'the title group keeps its icon, badge, and info control at its floor',
      (tester) async {
        await _pump(
          tester,
          _titleBar(
            title: _longTitle,
            icon: const Icon(Icons.home, key: Key('icon')),
            badge: _badge,
            infoButton: _stub('info'),
            breadcrumbs: _trail(6),
          ),
          view: const Size(430, 800),
        );

        final group = _split(tester).lastChild!;
        expect(tester.takeException(), isNull);
        expect(
          group.size.width,
          closeTo(group.getMinIntrinsicWidth(double.infinity), 1),
        );
        expect(tester.getSize(_byKey('icon')), const Size(_iconBox, _iconBox));
        expect(tester.getSize(_byKey('info')), const Size(40, 40));
        expect(_in(find.byType(StratumBadge)), findsOneWidget);
        final titleText = _in(find.text(_longTitle));
        final ellipsis = breadcrumbEllipsisWidth(
          tester.element(titleText),
          tester.widget<Text>(titleText).style!,
        );
        expect(
          tester.getSize(titleText).width,
          closeTo(ellipsis, 1),
          reason: 'the title shrinks to an ellipsis and no further',
        );
        expect(
          tester
              .renderObject<RenderParagraph>(_in(find.text(_longTitle)))
              .didExceedMaxLines,
          isTrue,
        );
      },
    );

    testWidgets(
      'a caller part in the title group that answers no intrinsic size lays '
      'out beside the breadcrumbs and the title keeps its room first',
      (tester) async {
        final builder = LayoutBuilder(
          builder: (context, constraints) =>
              const SizedBox(key: Key('part'), width: 40, height: 40),
        );
        final bars = {
          'info button': _titleBar(
            title: _longTitle,
            infoButton: builder,
            breadcrumbs: _trail(6),
          ),
          'badge icon': _titleBar(
            title: _longTitle,
            badge: StratumBadge(label: 'Beta', icon: builder),
            breadcrumbs: _trail(6),
          ),
          'icon': _titleBar(
            title: _longTitle,
            icon: builder,
            breadcrumbs: _trail(6),
          ),
        };

        for (final entry in bars.entries) {
          await _pump(tester, entry.value, view: const Size(720, 800));

          final split = _split(tester);
          final trail = split.firstChild!;
          expect(tester.takeException(), isNull, reason: entry.key);
          expect(_byKey('part'), findsOneWidget, reason: entry.key);
          expect(
            trail.size.width,
            closeTo(trail.getMinIntrinsicWidth(double.infinity), _tolerance),
            reason: entry.key,
          );
          expect(
            _rectOf(trail).right,
            lessThanOrEqualTo(_rectOf(split.lastChild!).left),
            reason: entry.key,
          );
          expect(
            tester
                .renderObject<RenderParagraph>(_in(find.text(_longTitle)))
                .didExceedMaxLines,
            isTrue,
            reason: entry.key,
          );
        }
      },
    );

    testWidgets(
      'a caller part that answers no intrinsic size lays out beside the '
      'breadcrumbs and a center field, which keeps 200 px',
      (tester) async {
        final builder = LayoutBuilder(
          builder: (context, constraints) =>
              const SizedBox(key: Key('part'), width: 40, height: 40),
        );
        for (final width in [900.0, 1200.0]) {
          await _pump(
            tester,
            StratumTopNavigation(
              windowSize: WindowSize.desktop,
              type: StratumTopNavigationType.title,
              fullWidth: true,
              title: _longTitle,
              infoButton: builder,
              breadcrumbs: _trail(6),
              center: _field,
            ),
            view: Size(width, 800),
          );

          expect(tester.takeException(), isNull, reason: '$width');
          expect(_byKey('part'), findsOneWidget, reason: '$width');
          expect(
            _slotRow(tester, TextDirection.ltr).center.width,
            greaterThanOrEqualTo(_centerFloor - _tolerance),
            reason: '$width',
          );
        }
      },
    );

    testWidgets(
      'the title group draws its icon, title, badge, and info control in '
      'that order from the start edge, a gap after the icon and a smaller one '
      'between the others',
      (tester) async {
        for (final direction in TextDirection.values) {
          await _pump(
            tester,
            _titleBar(
              icon: const Icon(Icons.home, key: Key('icon')),
              badge: _badge,
              infoButton: _stub('info'),
              breadcrumbs: _trail(2),
            ),
            view: _wide,
            textDirection: direction,
          );

          final space = StratumTheme.of(tester.element(_barFinder)).space;
          final parts = [
            _rectOf(tester.renderObject(_byKey('icon'))),
            _rectOf(tester.renderObject(_in(find.text(_title)))),
            _rectOf(tester.renderObject(_in(find.byType(StratumBadge)))),
            _rectOf(tester.renderObject(_byKey('info'))),
          ];
          double gapBetween(int before) => direction == TextDirection.ltr
              ? parts[before + 1].left - parts[before].right
              : parts[before].left - parts[before + 1].right;
          expect(tester.takeException(), isNull, reason: direction.name);
          expect(gapBetween(0), closeTo(space.xs4, _tolerance));
          expect(gapBetween(1), closeTo(space.xs2, _tolerance));
          expect(gapBetween(2), closeTo(space.xs2, _tolerance));
        }
      },
    );

    testWidgets(
      'with a center field the breadcrumbs stay at their least width and the '
      'center takes the rest of the row',
      (tester) async {
        await _pump(
          tester,
          StratumTopNavigation(
            windowSize: WindowSize.desktop,
            type: StratumTopNavigationType.title,
            fullWidth: true,
            title: _title,
            breadcrumbs: _trail(6),
            center: _field,
          ),
          view: const Size(1400, 800),
        );

        final split = _split(tester);
        final trail = split.firstChild!;
        final slots = _slotRow(tester, TextDirection.ltr);
        expect(tester.takeException(), isNull);
        expect(
          trail.size.width,
          closeTo(trail.getMinIntrinsicWidth(double.infinity), _tolerance),
        );
        expect(
          split.lastChild!.size.width,
          closeTo(
            split.lastChild!.getMaxIntrinsicWidth(double.infinity),
            _tolerance,
          ),
        );
        expect(slots.center.width, greaterThan(trail.size.width));
        _expectCenterFills(slots, gap: _desktopGap);
      },
    );

    testWidgets(
      'with a center field a long title is cut and the trail stays at its '
      'least width before the center drops under 200 px',
      (tester) async {
        for (final width in [900.0, 1200.0]) {
          await _pump(
            tester,
            StratumTopNavigation(
              windowSize: WindowSize.desktop,
              type: StratumTopNavigationType.title,
              fullWidth: true,
              title: _longTitle,
              breadcrumbs: _trail(6),
              center: _field,
            ),
            view: Size(width, 800),
          );

          final split = _split(tester);
          final slots = _slotRow(tester, TextDirection.ltr);
          expect(tester.takeException(), isNull, reason: '$width');
          expect(
            slots.center.width,
            greaterThanOrEqualTo(_centerFloor - _tolerance),
            reason: '$width',
          );
          expect(
            split.firstChild!.size.width,
            closeTo(
              split.firstChild!.getMinIntrinsicWidth(double.infinity),
              _tolerance,
            ),
            reason: '$width',
          );
          expect(
            tester
                .renderObject<RenderParagraph>(_in(find.text(_longTitle)))
                .didExceedMaxLines,
            isTrue,
            reason: '$width',
          );
        }
      },
    );

    testWidgets(
      'with a center field a row the title floor and the breadcrumbs least '
      'width already fill still leaves the center 200 px',
      (tester) async {
        final bar = StratumTopNavigation(
          windowSize: WindowSize.desktop,
          type: StratumTopNavigationType.title,
          fullWidth: true,
          title: _longTitle,
          breadcrumbs: _trail(6),
          center: _field,
        );
        await _pump(tester, bar, view: _wide);
        final least = _split(tester).getMinIntrinsicWidth(double.infinity);

        await _pump(tester, bar, view: Size(least - 40, 800));

        expect(tester.takeException(), isNull);
        expect(_slotRow(tester, TextDirection.ltr).center.width, _centerFloor);
      },
    );

    testWidgets(
      'a row the end cell leaves less than 200 px gives the center all of it',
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
        expect(slots.start.width, 0);
        expect(
          slots.center.width,
          closeTo(
            slots.row.width - slots.end.width - 2 * _desktopGap,
            _tolerance,
          ),
        );
      },
    );

    testWidgets(
      'a base look with a wide left slot and a center keeps the center 200 px',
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
        expect(slots.center.width, greaterThanOrEqualTo(_centerFloor));
        expect(slots.start.width, lessThan(2000));
        expect(slots.center.left, greaterThanOrEqualTo(slots.start.right));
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

    testWidgets('a Thai title with breadcrumbs lays out clear of the trail', (
      tester,
    ) async {
      await _pump(
        tester,
        _titleBar(
          title: 'การตั้งค่าบัญชีผู้ใช้งานและความปลอดภัยของระบบทั้งหมด',
          breadcrumbs: _trail(6),
        ),
        view: const Size(560, 800),
      );

      final split = _split(tester);
      expect(tester.takeException(), isNull);
      expect(split.size.width, lessThanOrEqualTo(split.constraints.maxWidth));
      expect(
        _rectOf(split.firstChild!).right,
        lessThanOrEqualTo(_rectOf(split.lastChild!).left),
      );
    });

    testWidgets(
      'right to left with a center slot mirrors the split and keeps the '
      'center 200 px',
      (tester) async {
        for (final direction in TextDirection.values) {
          await _pump(
            tester,
            StratumTopNavigation(
              windowSize: WindowSize.desktop,
              type: StratumTopNavigationType.title,
              fullWidth: true,
              title: _longTitle,
              breadcrumbs: _trail(6),
              center: _field,
            ),
            view: const Size(900, 800),
            textDirection: direction,
          );

          final split = _split(tester);
          final slots = _slotRow(tester, direction);
          final group = _rectOf(split.lastChild!);
          final trail = _rectOf(split.firstChild!);
          expect(tester.takeException(), isNull, reason: direction.name);
          expect(
            slots.center.width,
            greaterThanOrEqualTo(_centerFloor - _tolerance),
            reason: direction.name,
          );
          if (direction == TextDirection.ltr) {
            expect(trail.right, lessThan(group.left));
            expect(group.right, lessThanOrEqualTo(slots.center.left));
          } else {
            expect(group.right, lessThan(trail.left));
            expect(slots.center.right, lessThanOrEqualTo(group.left));
          }
        }
      },
    );

    testWidgets('a trail of one, two, or no sections lays out without error', (
      tester,
    ) async {
      for (final count in [0, 1, 2]) {
        await _pump(
          tester,
          _titleBar(breadcrumbs: _trail(count)),
          view: const Size(500, 800),
        );

        final split = _split(tester);
        expect(tester.takeException(), isNull, reason: '$count');
        expect(split.size.width, lessThanOrEqualTo(split.constraints.maxWidth));
        expect(
          _rectOf(split.firstChild!).right,
          lessThanOrEqualTo(_rectOf(split.lastChild!).left),
          reason: '$count',
        );
      }
    });

    testWidgets('right to left mirrors the split', (tester) async {
      for (final direction in TextDirection.values) {
        await _pump(
          tester,
          _titleBar(breadcrumbs: _trail(6)),
          view: const Size(700, 800),
          textDirection: direction,
        );

        final split = _split(tester);
        final group = _rectOf(split.lastChild!);
        final trail = _rectOf(split.firstChild!);
        final whole = _rectOf(split);
        expect(tester.takeException(), isNull, reason: direction.name);
        if (direction == TextDirection.ltr) {
          expect(trail.left, closeTo(whole.left, _tolerance));
          expect(group.right, closeTo(whole.right, _tolerance));
          expect(trail.right, lessThan(group.left));
        } else {
          expect(trail.right, closeTo(whole.right, _tolerance));
          expect(group.left, closeTo(whole.left, _tolerance));
          expect(group.right, lessThan(trail.left));
        }
      }
    });

    testWidgets(
      'the mobile title look is unchanged and a bar with only the title or '
      'only the breadcrumbs keeps a plain row',
      (tester) async {
        await _pump(
          tester,
          _titleBar(
            window: WindowSize.mobile,
            icon: const Icon(Icons.home),
            badge: _badge,
          ),
          view: _phone,
        );
        expect(_in(find.byType(TopNavigationTitleSplit)), findsNothing);

        await _pump(tester, _titleBar(), view: _wide);
        expect(_in(find.byType(TopNavigationTitleSplit)), findsNothing);

        await _pump(
          tester,
          StratumTopNavigation(
            windowSize: WindowSize.desktop,
            type: StratumTopNavigationType.title,
            fullWidth: true,
            breadcrumbs: _trail(3),
          ),
          view: _wide,
        );
        expect(_in(find.byType(TopNavigationTitleSplit)), findsNothing);
        expect(_in(find.byType(StratumBreadcrumb)), findsOneWidget);
      },
    );
  });

  group('the desktop title look draws the trail before the title', () {
    StratumTopNavigation trailBar(StratumBreadcrumb trail) =>
        StratumTopNavigation(
          windowSize: WindowSize.desktop,
          type: StratumTopNavigationType.title,
          fullWidth: true,
          title: _title,
          icon: const Icon(Icons.home, key: Key('icon')),
          onBack: _noop,
          onForward: _noop,
          breadcrumbs: trail,
        );

    testWidgets(
      'back and forward, the trail, one separator, the icon, and the title '
      'run start to end, and mirror right to left',
      (tester) async {
        for (final direction in TextDirection.values) {
          await _pump(tester, trailBar(_crumbs), textDirection: direction);

          final trailing = find.descendant(
            of: _in(find.byType(TopNavigationTitleSplit)),
            matching: find.byType(BreadcrumbSeparator),
          );
          final parts = {
            'back and forward': _in(find.byType(StratumBackForwardButton)),
            'trail': _in(find.byType(StratumBreadcrumb)),
            'separator': trailing.last,
            'icon': _byKey('icon'),
            'title': _in(find.text(_title)),
          };
          final centers = {
            for (final entry in parts.entries)
              entry.key: tester.getCenter(entry.value.first).dx,
          };
          final drawn = centers.keys.toList()
            ..sort((a, b) => centers[a]!.compareTo(centers[b]!));
          expect(tester.takeException(), isNull, reason: direction.name);
          expect(
            direction == TextDirection.ltr ? drawn : drawn.reversed.toList(),
            ['back and forward', 'trail', 'separator', 'icon', 'title'],
            reason: direction.name,
          );
        }
      },
    );

    testWidgets('a slash trail ends in a slash before the title', (
      tester,
    ) async {
      await _pump(
        tester,
        trailBar(
          const StratumBreadcrumb(
            separator: StratumBreadcrumbSeparator.slash(),
            items: [
              StratumBreadcrumbItem(label: 'Home', onPressed: _noop),
              StratumBreadcrumbItem(label: 'Docs', onPressed: _noop),
            ],
          ),
        ),
      );

      final slashes = _in(find.text('/'));
      final mark = tester.getCenter(slashes.last).dx;
      expect(tester.takeException(), isNull);
      expect(slashes, findsNWidgets(2));
      expect(
        mark,
        greaterThan(tester.getRect(_in(find.byType(StratumBreadcrumb))).right),
      );
      expect(mark, lessThan(tester.getCenter(_byKey('icon')).dx));
    });

    testWidgets('the trailing separator follows the trail metrics', (
      tester,
    ) async {
      final metrics = StratumBreadcrumbMetrics.of(WidgetSize.medium)
          .copyWith(separatorBox: 40);
      await _pump(
        tester,
        trailBar(
          StratumBreadcrumb(
            metrics: metrics,
            items: const [
              StratumBreadcrumbItem(label: 'Home', onPressed: _noop),
              StratumBreadcrumbItem(label: 'Docs', onPressed: _noop),
            ],
          ),
        ),
      );

      final trailing = find.descendant(
        of: _in(find.byType(TopNavigationTitleSplit)),
        matching: find.byType(BreadcrumbSeparator),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(trailing.last).height, 40);
      expect(tester.getSize(trailing.first).height, 40);
    });
  });
}
