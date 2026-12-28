import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_variant.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item_badge.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_input/stratum_text_input_left_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/caret.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_item_row.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/counter.dart';
import 'package:flutter_stratum_ui/src/components/display/divider/divider.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/text_input.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/item_icon_probes.dart';

/// What the design draws at one size step for the heading, divider, text
/// field, and slot rows.
class _Step {
  const new({
    required this.size,
    required this.radius,
    required this.slotRadius,
    required this.firstLine,
    required this.labelType,
    required this.headingHeight,
    required this.heading,
    required this.dividerHeight,
    required this.divider,
    required this.textFieldHeight,
    required this.textField,
    required this.fieldHeight,
    required this.slotHeight,
    required this.slot,
  });

  final WidgetSize size;

  /// The corners of the heading, divider, and text field rows, and of the
  /// content of a slot row.
  final double Function(StratumTheme theme) radius;
  final double Function(StratumTheme theme) slotRadius;
  final double firstLine;
  final StratumTextStyle labelType;
  final double headingHeight;
  final EdgeInsets Function(StratumTheme theme) heading;
  final double dividerHeight;
  final EdgeInsets Function(StratumTheme theme) divider;
  final double textFieldHeight;
  final EdgeInsets Function(StratumTheme theme) textField;
  final double fieldHeight;
  final double slotHeight;
  final double Function(StratumTheme theme) slot;
}

final List<_Step> _steps = [
  _Step(
    size: WidgetSize.large,
    radius: (t) => t.radius.xs,
    slotRadius: (t) => t.radius.lg,
    firstLine: 24,
    labelType: StratumTextStyle.body.s16,
    headingHeight: 46,
    heading: (t) =>
        EdgeInsets.fromLTRB(t.space.md, t.space.md, t.space.md, t.space.xs3),
    dividerHeight: 25,
    divider: (t) =>
        EdgeInsets.symmetric(horizontal: t.space.sm, vertical: t.space.sm),
    textFieldHeight: 80,
    textField: (t) =>
        EdgeInsets.symmetric(horizontal: t.space.sm, vertical: t.space.md),
    fieldHeight: 48,
    slotHeight: 72,
    slot: (t) => t.space.sm,
  ),
  _Step(
    size: WidgetSize.medium,
    radius: (t) => t.radius.xs,
    slotRadius: (t) => t.radius.lg,
    firstLine: 24,
    labelType: StratumTextStyle.body.s14,
    headingHeight: 40,
    heading: (t) =>
        EdgeInsets.fromLTRB(t.space.sm, t.space.xs, t.space.sm, t.space.xs3),
    dividerHeight: 25,
    divider: (t) =>
        EdgeInsets.symmetric(horizontal: t.space.xs2, vertical: t.space.sm),
    textFieldHeight: 56,
    textField: (t) =>
        EdgeInsets.symmetric(horizontal: t.space.xs, vertical: t.space.xs2),
    fieldHeight: 40,
    slotHeight: 64,
    slot: (t) => t.space.xs2,
  ),
  _Step(
    size: WidgetSize.small,
    radius: (t) => t.radius.xs2,
    slotRadius: (t) => t.radius.md,
    firstLine: 16,
    labelType: StratumTextStyle.body.s12,
    headingHeight: 32,
    heading: (t) =>
        EdgeInsets.fromLTRB(t.space.sm, t.space.xs, t.space.sm, t.space.xs3),
    dividerHeight: 17,
    divider: (t) => EdgeInsets.all(t.space.xs2),
    textFieldHeight: 44,
    textField: (t) =>
        EdgeInsets.symmetric(horizontal: t.space.xs, vertical: t.space.xs3),
    fieldHeight: 32,
    slotHeight: 64,
    slot: (t) => t.space.xs2,
  ),
];

const _slotChildHeight = 48.0;
const _slotChild = Key('slot-child');

Widget _host(
  StratumMenuItem item, {
  WidgetSize size = WidgetSize.large,
  TextDirection textDirection = TextDirection.ltr,
  double textScale = 1,
}) => themedHost(
  textDirection: textDirection,
  Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(textScale)),
      child: SizedBox(
        width: 320,
        child: MenuItemRow(item: item, size: size),
      ),
    ),
  ),
);

const _slotItem = StratumMenuItem.slot(
  child: SizedBox(
    key: _slotChild,
    height: _slotChildHeight,
    child: ColoredBox(color: Color(0xFFFF0000)),
  ),
);

final Finder _row = find.byType(MenuItemRow);

StratumTheme _theme(WidgetTester tester) =>
    StratumTheme.of(tester.element(_row));

Rect _rowRect(WidgetTester tester) => tester.getRect(_row);

/// The face of the row: the layout that holds the padding and the radius.
ContainerLayout _face(WidgetTester tester) => tester.widget<ContainerLayout>(
  find
      .descendant(
        of: _row,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is ContainerLayout &&
              widget.style?.borderRadius != null &&
              widget.style?.padding != null,
        ),
      )
      .first,
);

/// The widgets under the row that take a press or a focus.
Finder get _focusables => find.descendant(
  of: _row,
  matching: find.byWidgetPredicate(
    (widget) =>
        (widget is Focus && widget.canRequestFocus && !widget.skipTraversal) ||
        (widget is ContainerLayout && widget.interaction != null),
  ),
);

Text _text(WidgetTester tester, String text) =>
    tester.widget<Text>(find.text(text));

Color? _dividerColor(WidgetTester tester) {
  final box = find.descendant(
    of: find.byType(StratumDivider),
    matching: find.byWidgetPredicate(
      (widget) =>
          widget is DecoratedBox && widget.decoration is StyleDecoration,
    ),
  );
  return (tester.widget<DecoratedBox>(box.first).decoration as StyleDecoration)
      .color;
}

void main() {
  for (final step in _steps) {
    group('the ${step.size.name} group heading row', () {
      const heading = StratumMenuItem.groupHeading('Favorites');

      testWidgets('is ${step.headingHeight} px high with or without a count', (
        tester,
      ) async {
        await tester.pumpWidget(_host(heading, size: step.size));

        expect(_rowRect(tester).height, step.headingHeight);

        await tester.pumpWidget(
          _host(
            const StratumMenuItem.groupHeading(
              'Favorites',
              badge: StratumMenuItemBadge.count(3),
            ),
            size: step.size,
          ),
        );

        expect(_rowRect(tester).height, step.headingHeight);
      });

      for (final direction in TextDirection.values) {
        testWidgets('insets its label and badge by the design padding under '
            '${direction.name}', (tester) async {
          await tester.pumpWidget(
            _host(
              const StratumMenuItem.groupHeading(
                'Favorites',
                badge: StratumMenuItemBadge.count(3),
              ),
              size: step.size,
              textDirection: direction,
            ),
          );
          final padding = step.heading(_theme(tester));
          final row = _rowRect(tester);
          final label = tester.getRect(find.text('Favorites'));
          final badge = tester.getRect(find.byType(StratumCounter));
          final ltr = direction == TextDirection.ltr;

          expect(
            ltr ? label.left - row.left : row.right - label.right,
            padding.left,
          );
          expect(
            ltr ? row.right - badge.right : badge.left - row.left,
            padding.right,
          );
          expect(
            ltr ? badge.left - label.right : label.left - badge.right,
            _theme(tester).space.xs2,
          );
          expect(label.center.dy, row.top + padding.top + step.firstLine / 2);
        });
      }

      testWidgets('draws its label in secondary text at the step type', (
        tester,
      ) async {
        await tester.pumpWidget(_host(heading, size: step.size));
        final label = _text(tester, 'Favorites');

        expect(label.style?.color, fakeTheme.color.text.defaults.secondary);
        expect(
          label.style?.fontSize,
          step.labelType.build(tester.element(_row)).fontSize,
        );
        expect(label.maxLines, 1);
        expect(label.overflow, TextOverflow.ellipsis);
      });

      testWidgets('shows its badge only with a count, medium at large and '
          'medium and small at small', (tester) async {
        await tester.pumpWidget(_host(heading, size: step.size));

        expect(find.byType(StratumCounter), findsNothing);

        await tester.pumpWidget(
          _host(
            const StratumMenuItem.groupHeading(
              'Favorites',
              badge: StratumMenuItemBadge.count(12),
            ),
            size: step.size,
          ),
        );

        expect(find.text('12'), findsOneWidget);
        expect(
          tester.widget<StratumCounter>(find.byType(StratumCounter)).size,
          step.size == WidgetSize.small ? WidgetSize.small : WidgetSize.medium,
        );
      });

      testWidgets('draws a text badge subtle and black', (tester) async {
        await tester.pumpWidget(
          _host(
            const StratumMenuItem.groupHeading(
              'Favorites',
              badge: StratumMenuItemBadge.text('New'),
            ),
            size: step.size,
          ),
        );
        final badge = tester.widget<StratumBadge>(find.byType(StratumBadge));

        expect(badge.variant, StratumBadgeVariant.subtle);
        expect(badge.badgeColor, StratumBadgeColor.black);
      });

      testWidgets(
        'with no submenu, draws no caret and takes no press or focus',
        (tester) async {
          await tester.pumpWidget(
            _host(
              const StratumMenuItem.groupHeading(
                'Favorites',
                badge: StratumMenuItemBadge.count(3),
              ),
              size: step.size,
            ),
          );

          expect(find.byType(StratumCaret), findsNothing);
          expect(_focusables, findsNothing);
        },
      );

      testWidgets('rounds its corners by the size step', (tester) async {
        await tester.pumpWidget(_host(heading, size: step.size));

        expect(
          _face(tester).style?.borderRadius,
          BorderRadius.circular(step.radius(_theme(tester))),
        );
      });

      testWidgets('reads as a heading with its count as the value', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _host(
            const StratumMenuItem.groupHeading(
              'Favorites',
              badge: StratumMenuItemBadge.count(3),
            ),
            size: step.size,
          ),
        );

        expect(
          tester.getSemantics(
            find.descendant(
              of: _row,
              matching: find.byWidgetPredicate(
                (widget) =>
                    widget is Semantics && widget.properties.header == true,
              ),
            ),
          ),
          matchesSemantics(label: 'Favorites', value: '3', isHeader: true),
        );
        handle.dispose();
      });
    });

    group('the ${step.size.name} divider row', () {
      const divider = StratumMenuItem.divider();

      testWidgets('is ${step.dividerHeight} px high', (tester) async {
        await tester.pumpWidget(_host(divider, size: step.size));

        expect(_rowRect(tester).height, step.dividerHeight);
      });

      for (final direction in TextDirection.values) {
        testWidgets('draws a 1 px line inset by the design padding under '
            '${direction.name}', (tester) async {
          await tester.pumpWidget(
            _host(divider, size: step.size, textDirection: direction),
          );
          final padding = step.divider(_theme(tester));
          final row = _rowRect(tester);
          final line = tester.getRect(find.byType(StratumDivider));

          expect(line.height, 1);
          expect(line.left - row.left, padding.left);
          expect(row.right - line.right, padding.right);
          expect(line.top - row.top, padding.top);
          expect(row.bottom - line.bottom, padding.bottom);
        });
      }

      testWidgets('draws the line in the normal border color', (tester) async {
        await tester.pumpWidget(_host(divider, size: step.size));

        expect(_dividerColor(tester), fakeTheme.color.border.defaults.normal);
      });

      testWidgets('takes no press or focus', (tester) async {
        await tester.pumpWidget(_host(divider, size: step.size));

        expect(_focusables, findsNothing);
      });

      testWidgets('rounds its corners by the size step', (tester) async {
        await tester.pumpWidget(_host(divider, size: step.size));

        expect(
          _face(tester).style?.borderRadius,
          BorderRadius.circular(step.radius(_theme(tester))),
        );
      });
    });

    group('the ${step.size.name} text field row', () {
      StratumMenuItem field({
        TextEditingController? controller,
        ValueChanged<String>? onChanged,
      }) => StratumMenuItem.textField(
        controller: controller,
        placeholder: 'Find an item',
        semanticLabel: 'Search items',
        onChanged: onChanged,
      );

      testWidgets('is ${step.textFieldHeight} px high', (tester) async {
        await tester.pumpWidget(_host(field(), size: step.size));

        expect(_rowRect(tester).height, step.textFieldHeight);
        expect(
          tester.getSize(find.byType(StratumTextInput)).height,
          step.fieldHeight,
        );
      });

      for (final direction in TextDirection.values) {
        testWidgets('insets its field by the design padding under '
            '${direction.name}', (tester) async {
          await tester.pumpWidget(
            _host(field(), size: step.size, textDirection: direction),
          );
          final padding = step.textField(_theme(tester));
          final row = _rowRect(tester);
          final input = tester.getRect(find.byType(StratumTextInput));

          expect(input.left - row.left, padding.left);
          expect(row.right - input.right, padding.right);
          expect(input.top - row.top, padding.top);
        });
      }

      testWidgets('nests an outline Text input at the row step with a '
          'magnifier', (tester) async {
        await tester.pumpWidget(_host(field(), size: step.size));
        final input = tester.widget<StratumTextInput>(
          find.byType(StratumTextInput),
        );

        expect(input.size, step.size);
        expect(input.style, StratumFieldStyle.outline);
        expect(
          input.leftItem,
          const StratumTextInputLeftItem.icon(
            icon: PhosphorIconsRegular.magnifyingGlass,
          ),
        );
        expect(
          find.byIcon(PhosphorIconsRegular.magnifyingGlass),
          findsOneWidget,
        );
        expect(find.text('Find an item'), findsOneWidget);
      });

      testWidgets('is named by its label and takes typed text', (tester) async {
        final handle = tester.ensureSemantics();
        final controller = TextEditingController();
        addTearDown(controller.dispose);
        final changes = <String>[];
        await tester.pumpWidget(
          _host(
            field(controller: controller, onChanged: changes.add),
            size: step.size,
          ),
        );

        expect(find.bySemanticsLabel('Search items'), findsOneWidget);

        await tester.enterText(find.byType(EditableText), 'abc');

        expect(controller.text, 'abc');
        expect(changes, ['abc']);
        handle.dispose();
      });

      testWidgets('rounds its corners by the size step', (tester) async {
        await tester.pumpWidget(_host(field(), size: step.size));

        expect(
          _face(tester).style?.borderRadius,
          BorderRadius.circular(step.radius(_theme(tester))),
        );
      });
    });

    group('the ${step.size.name} slot row', () {
      testWidgets('is ${step.slotHeight} px high around a 48 px child', (
        tester,
      ) async {
        await tester.pumpWidget(_host(_slotItem, size: step.size));

        expect(_rowRect(tester).height, step.slotHeight);
      });

      for (final direction in TextDirection.values) {
        testWidgets('insets its child by the design padding under '
            '${direction.name}', (tester) async {
          await tester.pumpWidget(
            _host(_slotItem, size: step.size, textDirection: direction),
          );
          final inset = step.slot(_theme(tester));
          final row = _rowRect(tester);
          final child = tester.getRect(find.byKey(_slotChild));

          expect(child.left - row.left, inset);
          expect(row.right - child.right, inset);
          expect(child.top - row.top, inset);
          expect(row.bottom - child.bottom, inset);
        });
      }

      testWidgets('clips its child at the corner the design gives the content, '
          'so a child that has it draws whole', (tester) async {
        await tester.pumpWidget(_host(_slotItem, size: step.size));
        final clip = tester.widget<ClipRRect>(
          find
              .ancestor(
                of: find.byKey(_slotChild),
                matching: find.byType(ClipRRect),
              )
              .first,
        );

        expect(
          clip.borderRadius,
          BorderRadius.circular(step.radius(_theme(tester))),
        );
        expect(
          _face(tester).style?.borderRadius,
          BorderRadius.circular(step.slotRadius(_theme(tester))),
        );
      });

      testWidgets('reads its semantic label and runs onPressed on a tap', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        var pressed = 0;
        await tester.pumpWidget(
          _host(
            StratumMenuItem.slot(
              child: const SizedBox(height: _slotChildHeight),
              semanticLabel: 'Pick a color',
              onPressed: () => pressed++,
            ),
            size: step.size,
          ),
        );

        expect(find.bySemanticsLabel('Pick a color'), findsOneWidget);

        await tester.tap(_row);

        expect(pressed, 1);
        handle.dispose();
      });

      testWidgets('draws no tint under a pointer without onPressed', (
        tester,
      ) async {
        await tester.pumpWidget(_host(_slotItem, size: step.size));
        await hoverOver(tester, _row);
        await tester.pump(const Duration(seconds: 1));

        expect(paintedFill(tester, _row), isNull);
      });

      testWidgets('draws the hover and press tints with onPressed', (
        tester,
      ) async {
        await tester.pumpWidget(
          _host(
            StratumMenuItem.slot(
              child: const SizedBox(height: _slotChildHeight),
              semanticLabel: 'Pick a color',
              onPressed: () {},
            ),
            size: step.size,
          ),
        );

        expect(paintedFill(tester, _row), isNull);

        await hoverOver(tester, _row);
        await tester.pump(const Duration(seconds: 1));

        expect(paintedFill(tester, _row), fakeTheme.color.state.hoverLight);

        final gesture = await pressPart(tester, _row);
        await tester.pump(const Duration(seconds: 1));

        expect(paintedFill(tester, _row), fakeTheme.color.state.pressLight);
        await gesture.up();
      });

      testWidgets('fades a disabled slot to half, with no press or tint', (
        tester,
      ) async {
        var pressed = 0;
        await tester.pumpWidget(
          _host(
            StratumMenuItem.slot(
              child: const SizedBox(key: _slotChild, height: _slotChildHeight),
              semanticLabel: 'Pick a color',
              disabled: true,
              onPressed: () => pressed++,
            ),
            size: step.size,
          ),
        );
        await hoverOver(tester, _row);
        await tester.pump(const Duration(seconds: 1));
        await tester.tap(_row);

        expect(pressed, 0);
        expect(paintedFill(tester, _row), isNull);
        expect(paintedOpacity(tester, find.byKey(_slotChild)), 0.5);
      });
    });
  }

  group('a size step the design does not draw', () {
    const field = StratumMenuItem.textField(semanticLabel: 'Search items');
    final nearest = {
      WidgetSize.extraTiny: WidgetSize.small,
      WidgetSize.tiny: WidgetSize.small,
      WidgetSize.huge: WidgetSize.large,
      WidgetSize.extraHuge: WidgetSize.large,
    };
    for (final MapEntry(:key, :value) in nearest.entries) {
      testWidgets('takes the ${value.name} text field at ${key.name}', (
        tester,
      ) async {
        await tester.pumpWidget(_host(field, size: key));

        expect(
          tester.widget<StratumTextInput>(find.byType(StratumTextInput)).size,
          value,
        );
      });
    }
  });

  group('at 200% text', () {
    final items = <String, StratumMenuItem>{
      'heading': const StratumMenuItem.groupHeading(
        'A rather long group heading that must wrap or clip, never overflow',
        badge: StratumMenuItemBadge.count(12),
      ),
      'divider': const StratumMenuItem.divider(),
      'text field': const StratumMenuItem.textField(
        placeholder: 'Find an item',
        semanticLabel: 'Search items',
      ),
      'slot': _slotItem,
    };
    for (final MapEntry(:key, :value) in items.entries) {
      testWidgets('the $key row overflows nothing', (tester) async {
        for (final step in _steps) {
          await tester.pumpWidget(_host(value, size: step.size, textScale: 2));

          expect(tester.takeException(), isNull);
        }
      });
    }

    testWidgets('the heading row grows taller', (tester) async {
      const heading = StratumMenuItem.groupHeading(
        'Favorites',
        badge: StratumMenuItemBadge.count(3),
      );
      await tester.pumpWidget(_host(heading));
      final normal = _rowRect(tester).height;

      await tester.pumpWidget(_host(heading, textScale: 2));

      expect(_rowRect(tester).height, greaterThan(normal));
    });
  });
}
