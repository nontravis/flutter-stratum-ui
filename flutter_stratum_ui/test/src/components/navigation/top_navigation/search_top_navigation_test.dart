import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/close_drawer_button/stratum_drawer_edge.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/caret.dart';
import 'package:flutter_stratum_ui/src/components/control/back_button/back_button.dart';
import 'package:flutter_stratum_ui/src/components/control/back_forward_button/back_forward_button.dart';
import 'package:flutter_stratum_ui/src/components/control/close_button/close_button.dart';
import 'package:flutter_stratum_ui/src/components/control/close_drawer_button/close_drawer_button.dart';
import 'package:flutter_stratum_ui/src/components/control/filter_button/filter_button.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/control/sort_button/sort_button.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/text_input.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/search_top_navigation.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_actions.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_options.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_bars.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';
import 'top_navigation_harness.dart';

const _desktopView = Size(1400, 800);
const _backSide = 40.0;
const _rowInset = 8.0;
const _field = StratumTextInput(placeholder: 'Search', size: WidgetSize.medium);

/// A field with a name of its own, as the screen reader reads it.
const _namedField = StratumTextInput(
  label: 'Search products',
  size: WidgetSize.medium,
);

const _sort = StratumSortButton(semanticLabel: 'Sort', onPressed: noop);
const _filter = StratumFilterButton(semanticLabel: 'Filter', onPressed: noop);
const _close = StratumCloseButton(semanticLabel: 'Close', onPressed: noop);
const _more = StratumIconButton(
  icon: Icons.more_horiz,
  semanticLabel: 'More',
  style: StratumButtonStyle.ghost,
  onPressed: noop,
);

StratumSearchTopNavigation _bar({
  WindowSize window = WindowSize.mobile,
  StratumTopNavigationPosition position = StratumTopNavigationPosition.normal,
  StratumTextInput field = _field,
  VoidCallback? onBack = noop,
  String? backLabel,
  StratumTopNavigationActions? actions,
  bool fullWidth = true,
  bool primary = true,
}) => StratumSearchTopNavigation(
  windowSize: window,
  position: position,
  searchField: field,
  onBack: onBack,
  backLabel: backLabel,
  actions: actions,
  fullWidth: fullWidth,
  primary: primary,
);

/// The nested controls on their own, with the labels the bar gives them.
Widget _backButton() =>
    const StratumBackButton(semanticLabel: 'Back', onPressed: noop);

Widget _closeDrawerButton() => const StratumCloseDrawerButton(
  semanticLabel: 'Back',
  edge: StratumDrawerEdge.end,
  onPressed: noop,
);

/// A look the bar draws, with the control its Back is.
typedef _Look = ({
  String name,
  WindowSize window,
  StratumTopNavigationPosition position,
  Type back,
  Widget Function() nested,
});

const List<_Look> _looks = [
  (
    name: 'phone',
    window: WindowSize.mobile,
    position: StratumTopNavigationPosition.normal,
    back: StratumBackButton,
    nested: _backButton,
  ),
  (
    name: 'right side',
    window: WindowSize.desktop,
    position: StratumTopNavigationPosition.rightSide,
    back: StratumCloseDrawerButton,
    nested: _closeDrawerButton,
  ),
];

Size _viewOf(_Look look) =>
    look.window == WindowSize.mobile ? phoneView : _desktopView;

Finder get _barFinder => find.byType(StratumSearchTopNavigation);

Finder _in(Finder finder) => find.descendant(of: _barFinder, matching: finder);

Finder _byKey(String name) => _in(find.byKey(partKey(name)));

Finder _boxes() => _in(find.byType(ContainerLayout));

/// The inset box the bar puts around the search field.
Finder get _fieldCell => find
    .ancestor(
      of: _in(find.byType(StratumTextInput)),
      matching: find.byType(ContainerLayout),
    )
    .first;

StratumTheme _tokens(WidgetTester tester) =>
    StratumTheme.of(tester.element(_in(find.byType(RowLayout)).first));

SemanticsNode _named(WidgetTester tester, String label) =>
    nodesUnder(tester.getSemantics(_barFinder))
        .singleWhere((node) => node.label == label);

double _startOf(WidgetTester tester, Finder finder) =>
    tester.getTopLeft(finder).dx;

List<String> _reports() => captureReports('StratumSearchTopNavigation');

/// The width of the app's own widget in the right slot of [_crowdedRow].
const _slotWidth = 120.0;

/// A phone row with more in it than a narrow phone holds.
SweepRow _crowdedRow() => SweepRow(
  name: 'phone search',
  bar: _bar(
    actions: const StratumTopNavigationActions(
      sortButton: _sort,
      filterButton: _filter,
      right: SizedBox(key: Key('right'), width: _slotWidth, height: 40),
      moreButton: _more,
    ),
  ),
  parts: {
    'back': _in(find.byType(StratumBackButton)),
    'field': _fieldCell,
    'right': _byKey('right'),
    'sort': _in(find.byType(StratumSortButton)),
    'filter': _in(find.byType(StratumFilterButton)),
    'more': _in(find.byType(StratumIconButton)),
  },
);

/// Expects each button [shot] paints none of to take no focus and have no
/// node, and each other one to have both; returns the hidden ones.
Set<String> _expectHiddenButtonsLeave(
  WidgetTester tester,
  SweepRow row,
  Snapshot shot,
) {
  final hidden = <String>{};
  for (final (name, label) in [
    ('sort', 'Sort'),
    ('filter', 'Filter'),
    ('more', 'More'),
  ]) {
    final isShown = shot.paintedWidth(name) > sweepTolerance;
    if (!isShown) hidden.add(name);
    expect(
      focusableIn(tester, row.parts[name]!),
      isShown ? isNotEmpty : isEmpty,
      reason: name,
    );
    expect(
      nodesUnder(tester.getSemantics(_barFinder))
          .where((node) => node.label == label),
      hasLength(isShown ? 1 : 0),
      reason: name,
    );
  }
  return hidden;
}

/// The search rows the width sweeps pump.
List<SweepRow> _sweepRows() => [
  for (final look in _looks)
    SweepRow(
      name: '${look.name} search',
      bar: _bar(
        window: look.window,
        position: look.position,
        fullWidth: true,
        actions: StratumTopNavigationActions(
          sortButton: _sort,
          moreButton: boxPart('more'),
          showSubMenu: true,
          right: const Text('Right slot caption words', key: Key('right')),
        ),
      ),
      parts: {
        'back': _in(find.byType(look.back)),
        'field': _fieldCell,
        'right': _byKey('right'),
        'sort': _in(find.byType(StratumSortButton)),
        'more': _byKey('more'),
        'caret': _in(find.byType(StratumCaret)),
      },
    ),
];

Widget _inBoundedParent(Widget bar) => SizedBox(
  height: 400,
  child: Align(alignment: Alignment.topCenter, child: bar),
);

Widget _inColumn(Widget bar) =>
    Column(mainAxisSize: MainAxisSize.min, children: [bar]);

void main() {
  testWidgets('the bar draws the phone look at every window size', (
    tester,
  ) async {
    final reports = _reports();
    for (final window in WindowSize.values) {
      await pumpBar(tester, _bar(window: window), view: _desktopView);
      final reason = window.name;

      expect(_in(find.byType(StratumBackButton)), findsOneWidget);
      expect(_in(find.byType(StratumCloseDrawerButton)), findsNothing);
      expect(_in(find.byType(StratumBackForwardButton)), findsNothing);
      expect(tester.getSize(_barFinder).height, 72, reason: reason);
      expect(
        tester.widget<ContainerLayout>(_boxes().first).style!.border,
        isNull,
        reason: reason,
      );
      expect(
        tester.widget<ContainerLayout>(_boxes().at(1)).style!.padding,
        const EdgeInsetsDirectional.symmetric(horizontal: _rowInset),
        reason: reason,
      );
      expect(reports, isEmpty, reason: reason);
    }
  });

  testWidgets(
    'every look keeps the heights and paddings Figma draws, trimming no inset '
    'for a tap target',
    (tester) async {
      for (final look in _looks) {
        for (final primary in [true, false]) {
          final reason = '${look.name} primary $primary';
          await pumpBar(
            tester,
            _bar(
              window: look.window,
              position: look.position,
              primary: primary,
            ),
            view: _viewOf(look),
          );
          final space = _tokens(tester).space;
          final rowStyle = tester
              .widget<ContainerLayout>(_boxes().at(1))
              .style!;

          expect(rowStyle.minHeight, 40, reason: reason);
          expect(
            tester.widget<ContainerLayout>(_boxes().first).style!.padding,
            EdgeInsetsDirectional.only(
              top: primary ? space.lg : space.sm,
              bottom: space.sm,
            ),
            reason: reason,
          );
          expect(
            rowStyle.padding,
            const EdgeInsetsDirectional.symmetric(horizontal: _rowInset),
            reason: reason,
          );
          expect(
            tester.getSize(_barFinder).height,
            primary ? 72 : 64,
            reason: reason,
          );
        }
      }
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
    }),
  );

  testWidgets(
    'the right side draws the close drawer control on a wide window and the '
    'back arrow on a phone',
    (tester) async {
      for (final window in WindowSize.values) {
        await pumpBar(
          tester,
          _bar(
            window: window,
            position: StratumTopNavigationPosition.rightSide,
          ),
          view: _desktopView,
        );
        final isPhone =
            window == WindowSize.watch || window == WindowSize.mobile;
        expect(
          _in(find.byType(StratumCloseDrawerButton)),
          isPhone ? findsNothing : findsOneWidget,
          reason: window.name,
        );
        expect(
          _in(find.byType(StratumBackButton)),
          isPhone ? findsOneWidget : findsNothing,
          reason: window.name,
        );
      }
    },
  );

  testWidgets('null onBack renders no back widget', (tester) async {
    for (final look in _looks) {
      await pumpBar(
        tester,
        _bar(window: look.window, position: look.position, onBack: null),
        view: _viewOf(look),
      );
      expect(_in(find.byType(look.back)), findsNothing, reason: look.name);
    }
  });

  testWidgets(
    'focus on Back stays on the Back control when the bar turns into the right '
    'side look and back',
    (tester) async {
      Future<void> show(StratumTopNavigationPosition position) async {
        await pumpBar(
          tester,
          _bar(window: WindowSize.desktop, position: position),
          view: _desktopView,
        );
        await tester.pump();
      }

      await show(StratumTopNavigationPosition.normal);
      focusableIn(tester, find.byType(StratumBackButton)).first.requestFocus();
      await tester.pump();

      for (final (position, back) in [
        (StratumTopNavigationPosition.rightSide, StratumCloseDrawerButton),
        (StratumTopNavigationPosition.normal, StratumBackButton),
      ]) {
        await show(position);
        expect(
          focusableIn(
            tester,
            find.byType(back),
          ).any((node) => node.hasPrimaryFocus),
          isTrue,
          reason: position.name,
        );
      }
    },
  );

  testWidgets(
    'system bar icons: on a phone page the status bar icons hold 3:1 on the '
    'bar in light and dark mode',
    (tester) => expectStatusIconsHold(
      tester,
      const StratumSearchTopNavigation(
        windowSize: WindowSize.mobile,
        searchField: _field,
      ),
      _barFinder,
    ),
  );

  testWidgets('a search button in the actions is named and not shown', (
    tester,
  ) async {
    final reports = _reports();
    await pumpBar(
      tester,
      _bar(
        actions: StratumTopNavigationActions(
          searchButton: boxPart('search'),
          sortButton: _sort,
          filterButton: _filter,
        ),
      ),
      view: phoneView,
    );

    expect(reports, hasLength(1));
    expect(reports.single, contains('searchButton'));
    expect(_byKey('search'), findsNothing);
    expect(_in(find.byType(StratumSortButton)), findsOneWidget);
    expect(_in(find.byType(StratumFilterButton)), findsOneWidget);
  });

  testWidgets('searchField with another style or size asserts', (tester) async {
    final reports = _reports();
    const shaded = StratumTextInput(style: StratumFieldStyle.shaded);
    const large = StratumTextInput(size: WidgetSize.large);
    const unsized = StratumTextInput();
    for (final field in [_field, unsized]) {
      await pumpBar(tester, _bar(field: field), view: phoneView);
      expect(reports, isEmpty);
    }
    for (final (field, wrong) in [(shaded, 'style'), (large, 'size')]) {
      await pumpBar(tester, _bar(field: field), view: phoneView);
      expect(reports.join(), allOf(contains('searchField'), contains(wrong)));
      expect(find.byWidget(field), findsOneWidget);
      reports.clear();
    }
  });

  testWidgets(
    'each look draws its back control, the field as given, then the trailing '
    'actions',
    (tester) async {
      for (final look in _looks) {
        await pumpBar(
          tester,
          _bar(
            window: look.window,
            position: look.position,
            actions: StratumTopNavigationActions(
              sortButton: _sort,
              filterButton: _filter,
              right: boxPart('right'),
              moreButton: boxPart('more'),
              closeButton: _close,
            ),
          ),
          view: const Size(1000, 800),
        );
        final starts = [
          for (final part in [
            _in(find.byType(look.back)),
            _in(find.byWidget(_field)),
            _in(find.byType(StratumSortButton)),
            _in(find.byType(StratumFilterButton)),
            _byKey('right'),
            _byKey('more'),
            _in(find.byType(StratumCloseButton)),
          ])
            _startOf(tester, part),
        ];

        expect(starts, orderedEquals([...starts]..sort()), reason: look.name);
        expect(
          tester.getSize(_in(find.byWidget(_field))).width,
          greaterThan(300),
          reason: look.name,
        );
      }
    },
  );

  testWidgets(
    'the search field fills the room the fixed parts leave on a 380 px row',
    (tester) async {
      for (final look in _looks) {
        await pumpBar(
          tester,
          _bar(
            window: look.window,
            position: look.position,
            field: const StratumTextInput(),
            actions: const StratumTopNavigationActions(
              sortButton: _sort,
              filterButton: _filter,
              right: SizedBox(key: Key('right'), width: 77, height: 40),
            ),
          ),
          view: const Size(380, 800),
        );

        final right = tester.getRect(find.byKey(const Key('right')));
        expect(
          tester.getSize(find.byType(StratumTextInput)).width,
          149,
          reason: look.name,
        );
        expect(right.left, 295, reason: look.name);
        expect(right.right, 372, reason: look.name);
      }
    },
  );

  testWidgets(
    'a filling slot child leaves the bar at its floor in a bounded parent',
    (tester) async {
      await pumpBar(
        tester,
        SizedBox(
          height: 400,
          child: Align(
            alignment: Alignment.topCenter,
            child: _bar(
              actions: const StratumTopNavigationActions(
                right: Center(child: SizedBox(width: 40, height: 40)),
              ),
            ),
          ),
        ),
      );

      expect(tester.getSize(_barFinder).height, 72);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  testWidgets('the bar is as high in a Column as in a bounded parent', (
    tester,
  ) async {
    final bar = _bar(
      actions: const StratumTopNavigationActions(
        right: Center(child: SizedBox(width: 40, height: 40)),
      ),
    );

    await pumpBar(
      tester,
      Column(mainAxisSize: MainAxisSize.min, children: [bar]),
    );
    final inColumn = tester.getSize(_barFinder).height;
    await pumpBar(
      tester,
      SizedBox(
        height: 400,
        child: Align(alignment: Alignment.topCenter, child: bar),
      ),
    );

    expect(tester.getSize(_barFinder).height, inColumn);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets(
    'a phone look given a 48 px platform-target search control in the right '
    'slot grows by its excess and clips nothing',
    (tester) async {
      await pumpBar(
        tester,
        _bar(
          onBack: null,
          actions: const StratumTopNavigationActions(
            right: StratumIconButton(
              icon: Icons.search,
              semanticLabel: 'Search',
              style: StratumButtonStyle.ghost,
              onPressed: noop,
            ),
          ),
        ),
        view: phoneView,
      );
      final control = tester.getRect(find.byType(StratumIconButton));
      final bar = tester.getRect(_barFinder);

      expect(control.height, 48);
      expect(bar.height, 72 + 8);
      expect(bar.contains(control.topLeft), isTrue);
      expect(bar.contains(control.bottomRight), isTrue);
      expect(tester.takeException(), isNull);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  group('StratumSearchTopNavigation give-way order', () {
    for (final width in [320.0, 360.0]) {
      for (final direction in TextDirection.values) {
        testWidgets(
          'the right slot gives way before the field and the buttons, '
          'on a ${width.toInt()} px phone with ${direction.name} text',
          (tester) async {
            final handle = tester.ensureSemantics();
            final row = _crowdedRow();
            final shot = await takeSnapshot(
              tester,
              row,
              width: width,
              direction: direction,
              scale: 1,
            );
            await tester.pump();

            final least = tester
                .renderObject<RenderBox>(_fieldCell)
                .getMinIntrinsicWidth(double.infinity);
            expect(
              shot.paintedWidth('field'),
              greaterThanOrEqualTo(least - sweepTolerance),
            );
            expect(shot.paintedWidth('right'), lessThan(_slotWidth));
            if (shot.paintedWidth('right') > sweepTolerance) {
              expect(row.parts.keys.where(shot.isClipped), ['right']);
            }
            _expectHiddenButtonsLeave(tester, row, shot);
            handle.dispose();
          },
        );
      }
    }

    testWidgets(
      'a button the row hides takes no focus and has no screen reader '
      'node',
      (tester) async {
        final handle = tester.ensureSemantics();
        final row = _crowdedRow();
        final hidden = <String>{};
        for (final width in [240.0, 200.0, 160.0, 120.0, 80.0]) {
          final shot = await takeSnapshot(
            tester,
            row,
            width: width,
            direction: TextDirection.ltr,
            scale: 1,
          );
          await tester.pump();
          hidden.addAll(_expectHiddenButtonsLeave(tester, row, shot));
        }

        expect(hidden, isNotEmpty);
        handle.dispose();
      },
    );

    testWidgets('width sweep: no two parts paint over each other and the fixed '
        'parts keep their size, at every width down to 0', (tester) async {
      _reports();
      for (final row in _sweepRows()) {
        for (final direction in TextDirection.values) {
          for (final scale in const [1.0, 2.0]) {
            final wide = await takeSnapshot(
              tester,
              row,
              width: bareWidths.first,
              direction: direction,
              scale: scale,
            );
            for (final width in bareWidths) {
              final reason = '${row.name} ${direction.name} x$scale at $width';
              final shot = await takeSnapshot(
                tester,
                row,
                width: width,
                direction: direction,
                scale: scale,
              );
              final names = row.parts.keys.toList();
              for (var first = 0; first < names.length; first++) {
                for (var second = first + 1; second < names.length; second++) {
                  final a = shot.painted[names[first]]!;
                  final b = shot.painted[names[second]]!;
                  if (a.width <= sweepTolerance || b.width <= sweepTolerance) {
                    continue;
                  }
                  expect(
                    a.deflate(0.01).overlaps(b.deflate(0.01)),
                    isFalse,
                    reason: '$reason: ${names[first]} over ${names[second]}',
                  );
                }
              }
              expect(
                shot.laidOut['back']!.size,
                wide.laidOut['back']!.size,
                reason: '$reason: back keeps its size',
              );
            }
          }
        }
      }
    });

    testWidgets(
      'width sweep: a search row gives up its right slot first, the field then '
      'holds its least width, and only then do the end controls clip',
      (tester) async {
        _reports();
        for (final row in _sweepRows()) {
          for (final (direction, scale) in [
            for (final direction in TextDirection.values)
              for (final scale in const [1.0, 2.0]) (direction, scale),
          ]) {
            final wide = await takeSnapshot(
              tester,
              row,
              width: bareWidths.first,
              direction: direction,
              scale: scale,
            );
            final least = tester
                .renderObject<RenderBox>(row.parts['field']!)
                .getMinIntrinsicWidth(double.infinity);
            final rightFull = wide.paintedWidth('right');
            expect(
              wide.paintedWidth('field'),
              greaterThan(least),
              reason: '${row.name} fills at the widest row x$scale',
            );
            expect(rightFull, greaterThan(0));
            for (final width in bareWidths) {
              final reason = '${row.name} ${direction.name} x$scale at $width';
              final shot = await takeSnapshot(
                tester,
                row,
                width: width,
                direction: direction,
                scale: scale,
              );
              final field = shot.paintedWidth('field');
              final rightGone = shot.paintedWidth('right') <= sweepTolerance;
              final rightMoved = shot.paintedWidth('right') < rightFull - 0.5;

              if (field < least - 0.5) {
                expect(
                  rightGone,
                  isTrue,
                  reason: '$reason: field before the right slot',
                );
                expect(
                  shot.paintedWidth('more'),
                  lessThanOrEqualTo(sweepTolerance),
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
              if (shot.isClipped('more')) {
                expect(rightGone, isTrue, reason: '$reason: end after right');
              }
            }
          }
        }
      },
    );
  });

  group('StratumSearchTopNavigation accessibility gate', () {
    testWidgets(
      'contrast and labels: a bar with back, field, and actions passes text '
      'contrast and names every tap target',
      (tester) async {
        final handle = tester.ensureSemantics();
        await pumpHost(
          tester,
          localizedHost(
            _bar(
              field: _namedField,
              actions: const StratumTopNavigationActions(
                sortButton: _sort,
                filterButton: _filter,
              ),
            ),
          ),
        );
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
      },
    );

    testWidgets(
      'keyboard and focus: Tab reaches the back control, the search field, '
      'then the actions, with no focus node of the bar',
      (tester) async {
        for (final look in _looks) {
          await tester.pumpWidget(const SizedBox.shrink());
          await pumpHost(
            tester,
            keyboardHost(
              _bar(
                window: look.window,
                position: look.position,
                actions: const StratumTopNavigationActions(
                  sortButton: _sort,
                  filterButton: _filter,
                ),
              ),
            ),
            view: _viewOf(look),
          );
          final stops = [
            _in(find.byType(look.back)),
            _in(find.byType(StratumTextInput)),
            _in(find.byType(StratumSortButton)),
            _in(find.byType(StratumFilterButton)),
          ];
          for (final (index, stop) in stops.indexed) {
            await tester.sendKeyEvent(LogicalKeyboardKey.tab);
            await tester.pump();
            final focused =
                FocusManager.instance.primaryFocus!.context! as Element;
            expect(
              isWithin(focused, tester.element(stop)),
              isTrue,
              reason: '${look.name} stop $index',
            );
          }
        }
      },
    );

    testWidgets(
      'text scale: at 200 percent a 360 px bar grows taller and its button '
      'glyphs keep their size',
      (tester) async {
        final bar = _bar(
          actions: const StratumTopNavigationActions(
            sortButton: _sort,
            filterButton: _filter,
            moreButton: _more,
          ),
        );
        Finder glyph() => _in(find.byType(Icon));
        await pumpHost(tester, localizedHost(bar), view: const Size(360, 800));
        final glyphs = tester.getSize(glyph().first);
        final height = tester.getSize(_barFinder).height;

        await pumpHost(
          tester,
          scaledBy(localizedHost(bar), 2),
          view: const Size(360, 800),
        );

        expect(tester.takeException(), isNull);
        expect(tester.getSize(_barFinder).height, greaterThan(height));
        expect(tester.getSize(glyph().first), glyphs);
      },
    );

    testWidgets(
      'target size: every control of the bar meets the platform size, and Back '
      'draws 40 px',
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
            await pumpHost(
              tester,
              localizedHost(
                _bar(
                  window: look.window,
                  position: look.position,
                  field: _namedField,
                  actions: const StratumTopNavigationActions(
                    sortButton: _sort,
                    filterButton: _filter,
                    moreButton: _more,
                    closeButton: _close,
                  ),
                ),
              ),
              view: _viewOf(look),
            );
            final size = tester.getSize(_in(find.byType(look.back)));
            expect(size.height, _backSide, reason: reason);
            expect(size.width, greaterThanOrEqualTo(_backSide), reason: reason);
            await pumpHost(
              tester,
              localizedHost(look.nested()),
              view: _viewOf(look),
            );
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
            await pumpHost(
              tester,
              localizedHost(
                _bar(
                  window: look.window,
                  position: look.position,
                  field: _namedField,
                  actions: const StratumTopNavigationActions(
                    sortButton: _sort,
                    filterButton: _filter,
                    moreButton: _more,
                    closeButton: _close,
                  ),
                ),
              ),
              view: _viewOf(look),
            );
            try {
              await expectLater(tester, meetsGuideline(guidelineOf(platform)));
            } on TestFailure catch (failure) {
              fail('$reason: ${failure.message}');
            }
          }
        }
        handle.dispose();
      },
    );

    for (final look in _looks) {
      testWidgets(
        'screen reader: the ${look.name} bar is one container, Back and the '
        'field named, no heading',
        (tester) async {
          final handle = tester.ensureSemantics();
          await pumpHost(
            tester,
            localizedHost(
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _bar(
                    window: look.window,
                    position: look.position,
                    field: _namedField,
                    actions: const StratumTopNavigationActions(
                      sortButton: StratumSortButton(
                        semanticLabel: 'Sort',
                        disabled: true,
                        onPressed: noop,
                      ),
                      filterButton: _filter,
                    ),
                  ),
                  const Text('After the bar'),
                ],
              ),
            ),
            view: _viewOf(look),
          );
          final back = _named(tester, 'Back');
          final barSize = tester.getSize(_barFinder);
          var bar = back.parent!;
          while (bar.rect.size != barSize && bar.parent != null) {
            bar = bar.parent!;
          }
          final nodes = nodesUnder(bar);

          expect(bar.rect.size, barSize);
          expect(bar.label, isEmpty);
          expect(
            nodes.where(
              (node) => node.getSemanticsData().flagsCollection.isHeader,
            ),
            isEmpty,
          );
          expect(nodes.where((node) => node.label == 'After the bar'), isEmpty);
          for (final (label, enabled) in [
            ('Back', true),
            ('Sort', false),
            ('Filter', true),
          ]) {
            expect(
              _named(tester, label),
              isSemantics(
                isButton: true,
                hasEnabledState: true,
                isEnabled: enabled,
              ),
              reason: label,
            );
          }
          expect(
            _named(tester, 'Search products'),
            isSemantics(
              isTextField: true,
              hasEnabledState: true,
              isEnabled: true,
            ),
          );
          handle.dispose();
        },
      );

      for (final (locale, back) in const [
        (Locale('en'), 'Back'),
        (Locale('th'), 'ย้อนกลับ'),
      ]) {
        testWidgets(
          'screen reader: the ${look.name} back control is named by the '
          '${locale.languageCode} built-in Back label',
          (tester) async {
            final handle = tester.ensureSemantics();
            await pumpHost(
              tester,
              localizedHost(
                _bar(window: look.window, position: look.position),
                locale: locale,
              ),
              view: _viewOf(look),
            );
            expect(isButtonNode(_named(tester, back)), isTrue);
            handle.dispose();
          },
        );
      }

      testWidgets(
        'screen reader: backLabel names the ${look.name} back control in '
        'place of the built-in label',
        (tester) async {
          final handle = tester.ensureSemantics();
          await pumpHost(
            tester,
            localizedHost(
              _bar(
                window: look.window,
                position: look.position,
                backLabel: 'Previous page',
              ),
            ),
            view: _viewOf(look),
          );
          expect(isButtonNode(_named(tester, 'Previous page')), isTrue);
          expect(
            nodesUnder(tester.getSemantics(_barFinder))
                .where((node) => node.label == 'Back'),
            isEmpty,
          );
          handle.dispose();
        },
      );
    }

    testWidgets(
      'mouse cursor: the nested back surface shows the adaptive clickable '
      'cursor',
      (tester) async {
        final tapSurface = await plainInkWellCursor(tester, themedHost);
        await pumpHost(tester, localizedHost(withCursorSentinel(_bar())));

        expect(
          await cursorAt(
            tester,
            tester.getCenter(
              find
                  .descendant(
                    of: _in(find.byType(StratumBackButton)),
                    matching: find.byType(StratumInkWell),
                  )
                  .first,
            ),
          ),
          tapSurface,
        );
      },
    );

    testWidgets('theme look: the bar background follows the theme', (
      tester,
    ) async {
      final bar = _bar(window: WindowSize.desktop);
      await pumpBar(tester, bar, theme: defaultThemeSet.light);
      final light = paintedFill(tester, _barFinder);
      await pumpBar(tester, bar, theme: defaultThemeSet.dark);
      await tester.pumpAndSettle();

      expect(paintedFill(tester, _barFinder), isNot(isSameColorAs(light)));
    });

    testWidgets('contrast in every theme: the typed value and the placeholder '
        'reach 4.5:1 on the field in every bundled theme', (tester) async {
      final themes = [
        defaultThemeSet.light,
        defaultThemeSet.dark,
        defaultThemeSet.highContrastLight,
        defaultThemeSet.highContrastDark,
      ].nonNulls;
      for (final (index, theme) in themes.indexed) {
        await pumpWide(
          tester,
          // A new field per theme: one that stays keeps its typed text.
          KeyedSubtree(key: ValueKey(index), child: _bar()),
          view: phoneView,
          theme: theme,
        );
        await tester.pumpAndSettle();
        final field = _in(find.byType(StratumTextInput));
        final under = Color.alphaBlend(
          paintedFill(tester, field),
          paintedFill(tester, _barFinder),
        );
        final placeholder = tester.widget<Text>(
          find.descendant(of: field, matching: find.text('Search')),
        );
        expect(
          contrastRatio(placeholder.style!.color!, under),
          greaterThanOrEqualTo(4.5),
          reason: 'placeholder, theme $index',
        );

        await tester.enterText(find.byType(EditableText), 'shoes');
        await tester.pumpAndSettle();
        expect(
          contrastRatio(
            tester.widget<EditableText>(find.byType(EditableText)).style.color!,
            under,
          ),
          greaterThanOrEqualTo(4.5),
          reason: 'typed value, theme $index',
        );
      }
    });
  });

  testWidgets(
    'content that wraps in the actions grows the search bar, as high in a '
    'bounded parent as in a Column',
    (tester) async {
      final bar = _bar(
        actions: const StratumTopNavigationActions(
          right: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(width: 40, height: 60),
              SizedBox(width: 40, height: 60),
            ],
          ),
        ),
      );
      await pumpBar(tester, _inColumn(bar));
      final inColumn = tester.getSize(_barFinder).height;
      await pumpBar(tester, _inBoundedParent(bar));

      expect(inColumn, greaterThan(120));
      expect(tester.getSize(_barFinder).height, inColumn);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  testWidgets(
    'an actions child that forces infinite height errors in the search bar',
    (tester) async {
      final bar = _bar(
        actions: const StratumTopNavigationActions(
          right: SizedBox(width: 40, height: double.infinity),
        ),
      );
      for (final parent in [_inColumn, _inBoundedParent]) {
        final reported = <Object>[];
        final original = FlutterError.onError;
        FlutterError.onError = (details) => reported.add(details.exception);
        await pumpBar(tester, parent(bar));
        FlutterError.onError = original;

        expect(
          reported.firstOrNull.toString(),
          contains('infinite size'),
          reason: '$parent',
        );
        await tester.pumpWidget(const SizedBox.shrink());
      }
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  testWidgets('keyboard and focus: the focused Back and sort buttons paint '
      'their whole ring, unlike idle', (tester) async {
    final bar = _bar(
      actions: const StratumTopNavigationActions(sortButton: _sort),
    );
    for (final button in [StratumBackButton, StratumSortButton]) {
      await expectPaintedFocusRing(tester, bar, find.byType(button));
    }
  });
}
