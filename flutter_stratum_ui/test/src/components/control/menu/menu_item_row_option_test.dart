import 'package:flutter/foundation.dart'
    show TargetPlatform, debugDefaultTargetPlatformOverride;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/semantics.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_item_row.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_surface.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/item_icon_probes.dart';

final Finder _row = find.byType(MenuItemRow);

Widget _host({bool? isHighlighted, bool? isSelected}) => themedHost(
  SizedBox(
    width: 320,
    child: MenuItemRow(
      item: StratumMenuItem.radio(
        label: 'Berlin',
        value: isSelected ?? false,
        onChanged: (_) {},
      ),
      size: WidgetSize.medium,
      isHighlighted: isHighlighted,
      isSelected: isSelected,
    ),
  ),
);

StratumTheme _theme(WidgetTester tester) =>
    StratumTheme.of(tester.element(_row));

Iterable<StratumFocusBorder> _rings(WidgetTester tester) =>
    tester.widgetList<StratumFocusBorder>(
      find.descendant(of: _row, matching: find.byType(StratumFocusBorder)),
    );

/// The fills the row's boxes draw.
List<Color> _fills(WidgetTester tester) => [
  for (final box in tester.widgetList<ContainerLayout>(
    find.descendant(of: _row, matching: find.byType(ContainerLayout)),
  ))
    ?box.style?.backgroundColor,
];

void main() {
  group('MenuItemRow highlight', () {
    testWidgets('a highlighted row draws the hover tint and, while the '
        'keyboard drives focus, the focus ring', (tester) async {
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(
        () => FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );
      await tester.pumpWidget(_host(isHighlighted: true));
      await tester.pump(const Duration(seconds: 1));

      expect(_rings(tester).first.state, FullWidgetState.focused);
      expect(_fills(tester), contains(_theme(tester).color.state.hoverLight));
    });

    testWidgets('a highlighted row draws the hover tint and no focus ring '
        'while touch drives focus', (tester) async {
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTouch;
      addTearDown(
        () => FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );
      await tester.pumpWidget(_host(isHighlighted: true));
      await tester.pump(const Duration(seconds: 1));

      expect(_rings(tester).first.state, FullWidgetState.normal);
      expect(_fills(tester), contains(_theme(tester).color.state.hoverLight));
    });

    testWidgets('a row that is not highlighted draws no tint and a resting '
        'ring', (tester) async {
      await tester.pumpWidget(_host(isHighlighted: false));
      await tester.pump(const Duration(seconds: 1));

      expect(_rings(tester).first.state, FullWidgetState.normal);
      expect(
        _fills(tester),
        isNot(contains(_theme(tester).color.state.hoverLight)),
      );
    });

    testWidgets('a row that is not highlighted draws no tint under the '
        'pointer', (tester) async {
      await tester.pumpWidget(_host(isHighlighted: false));
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: tester.getCenter(_row));
      await tester.pump();
      await mouse.moveTo(tester.getCenter(_row) + const Offset(1, 0));
      await tester.pump(const Duration(seconds: 1));

      expect(
        _fills(tester),
        isNot(contains(_theme(tester).color.state.hoverLight)),
      );
      await mouse.removePointer();
    });

    testWidgets('a row with no highlight input adds no ring of its own', (
      tester,
    ) async {
      await tester.pumpWidget(_host());
      final own = _rings(tester).length;
      await tester.pumpWidget(_host(isHighlighted: false));

      expect(_rings(tester).length, own + 1);
    });
  });

  group('MenuItemRow forced state', () {
    final items = <(String, StratumMenuItem)>[
      ('action', StratumMenuItem.action(label: 'A', onPressed: () {})),
      (
        'slot',
        StratumMenuItem.slot(
          semanticLabel: 'A',
          onPressed: () {},
          child: const SizedBox(height: 24),
        ),
      ),
    ];
    Widget host(StratumMenuItem item, [FullWidgetState? forced]) => themedHost(
      SizedBox(
        width: 320,
        child: MenuItemRow(
          item: item,
          size: WidgetSize.medium,
          forcedState: forced,
        ),
      ),
    );

    for (final (kind, item) in items) {
      for (final state in const [
        FullWidgetState.hovered,
        FullWidgetState.pressed,
      ]) {
        testWidgets('a $kind row forced to ${state.name} draws the fill a real '
            'pointer gives it', (tester) async {
          await tester.pumpWidget(host(item, state));
          await tester.pumpAndSettle();
          final forced = paintedFill(tester, _row);
          await tester.pumpWidget(const SizedBox());

          await tester.pumpWidget(host(item));
          expect(paintedFill(tester, _row), isNull);
          final gesture = state == FullWidgetState.pressed
              ? await pressPart(tester, _row)
              : null;
          if (gesture == null) await hoverOver(tester, _row);
          await tester.pump(const Duration(seconds: 1));

          expect(forced, isNotNull);
          expect(forced, paintedFill(tester, _row));
          await gesture?.up();
        });
      }
    }
  });

  group('MenuItemRow selected reading', () {
    testWidgets('an option row reads selected, not checked, and holds no '
        'radio role', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(isSelected: true));

      final node = tester.getSemantics(find.bySemanticsLabel('Berlin'));

      expect(
        node,
        isSemantics(
          label: 'Berlin',
          isSelected: true,
          hasSelectedState: true,
          hasCheckedState: false,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
        ),
      );
      expect(node.getSemanticsData().role, SemanticsRole.none);
      handle.dispose();
    });

    testWidgets('an option row that is not the pick reads not selected', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(isSelected: false));

      expect(
        tester.getSemantics(find.bySemanticsLabel('Berlin')),
        isSemantics(
          label: 'Berlin',
          hasSelectedState: true,
          hasCheckedState: false,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
        ),
      );
      handle.dispose();
    });
  });

  group('Menu surface', () {
    testWidgets('draws the popover fill, border, radius, shadow, and the '
        'padding of its step', (tester) async {
      await tester.pumpWidget(_host());
      final theme = _theme(tester);

      final style = menuSurfaceStyle(
        tester.element(find.byType(MenuItemRow)),
        theme,
        WidgetSize.medium,
        width: 200,
      );

      expect(style.width, 200);
      expect(style.backgroundColor, theme.color.background.control.popover);
      expect(
        style.border,
        Border.all(
          color: theme.color.border.defaults.normal,
          width: theme.border.sm,
        ),
      );
      expect(style.borderRadius, BorderRadius.circular(theme.radius.xl2));
      expect(style.dropShadow, theme.shadow.level3);
      expect(style.padding, EdgeInsetsDirectional.all(theme.space.xs3));
    });

    test('a touch platform lifts a smaller step to the large one', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);

      expect(menuStepFor(WidgetSize.small), WidgetSize.large);
      expect(menuStepFor(WidgetSize.huge), WidgetSize.huge);
    });
  });
}
