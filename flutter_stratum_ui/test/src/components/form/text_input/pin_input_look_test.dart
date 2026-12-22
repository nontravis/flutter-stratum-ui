import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/pin_input.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/pin_input_cells.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/pin_input_look.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

/// The colors the first cell paints, in paint order.
Future<List<Color>> _paintedCell(
  WidgetTester tester,
  StratumThemeData theme,
) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pumpWidget(
    themedHost(
      const SizedBox(width: 400, child: StratumPinInput(semanticLabel: 'Code')),
      theme: theme,
    ),
  );
  await tester.pumpAndSettle();
  final colors = <Color>[];
  final cell = find.descendant(
    of: find.byType(PinInputCells),
    matching: find.byType(ContainerLayout),
  );
  expect(
    tester.renderObject(cell.first),
    paints..everything((method, arguments) {
      colors.addAll(arguments.whereType<Paint>().map((paint) => paint.color));
      return true;
    }),
  );
  return colors;
}

void main() {
  group('PinCellLook', () {
    testWidgets(
      'outline and shaded cells take their fill and border from the theme',
      (tester) async {
        late BuildContext context;
        await tester.pumpWidget(
          themedHost(
            Builder(
              builder: (builderContext) {
                context = builderContext;
                return const SizedBox.shrink();
              },
            ),
          ),
        );
        final tokens = StratumTheme.of(context);
        final fill = tokens.color.background;
        final border = tokens.color.border;
        const outside = BorderSide.strokeAlignOutside;
        const inside = BorderSide.strokeAlignInside;
        const outline = StratumFieldStyle.outline;
        const shaded = StratumFieldStyle.shaded;
        final rows = [
          (
            outline,
            PinCellState.normal,
            false,
            fill.control.inputOutlined,
            border.defaults.normal,
            outside,
          ),
          (
            outline,
            PinCellState.hovered,
            false,
            fill.control.inputOutlined,
            border.defaults.hover,
            outside,
          ),
          (
            outline,
            PinCellState.focused,
            false,
            fill.control.inputOutlined,
            border.defaults.active,
            outside,
          ),
          (
            outline,
            PinCellState.focused,
            true,
            fill.subtle.negative,
            border.color.negative,
            outside,
          ),
          (
            shaded,
            PinCellState.normal,
            false,
            fill.control.inputShaded,
            border.control.shaded,
            inside,
          ),
          (
            shaded,
            PinCellState.hovered,
            false,
            fill.control.inputShaded,
            border.defaults.hover,
            outside,
          ),
          (
            shaded,
            PinCellState.focused,
            false,
            fill.control.inputShaded,
            border.defaults.active,
            outside,
          ),
          (
            shaded,
            PinCellState.normal,
            true,
            fill.control.inputShaded,
            border.color.negative,
            outside,
          ),
        ];

        for (final (style, state, isNegative, fillColor, line, align) in rows) {
          final look = PinCellLook.resolve(
            context,
            style: style,
            state: state,
            isNegative: isNegative,
          );

          final row = '${style.name} ${state.name} negative: $isNegative';
          expect(look.fill, fillColor, reason: row);
          expect(look.borderColor, line, reason: row);
          expect(look.borderAlign, align, reason: row);
          expect(look.borderWidth, tokens.border.md, reason: row);
          expect(look.radius, BorderRadius.circular(tokens.radius.md));
        }
      },
    );

    testWidgets(
      'a negative cell takes the negative border, and the negative fill only '
      'when outlined',
      (tester) async {
        late BuildContext context;
        await tester.pumpWidget(
          themedHost(
            Builder(
              builder: (builderContext) {
                context = builderContext;
                return const SizedBox.shrink();
              },
            ),
          ),
        );
        final colors = StratumTheme.of(context).color;

        for (final style in StratumFieldStyle.values) {
          for (final state in PinCellState.values) {
            final look = PinCellLook.resolve(
              context,
              style: style,
              state: state,
              isNegative: true,
            );

            final row = '${style.name} ${state.name}';
            expect(look.borderColor, colors.border.color.negative, reason: row);
            expect(
              look.fill,
              style == StratumFieldStyle.shaded
                  ? colors.background.control.inputShaded
                  : colors.background.subtle.negative,
              reason: row,
            );
          }
        }
      },
    );

    testWidgets('a shaded field paints the shaded cell', (tester) async {
      await tester.pumpWidget(
        themedHost(
          const SizedBox(
            width: 400,
            child: StratumPinInput(
              semanticLabel: 'Code',
              style: StratumFieldStyle.shaded,
            ),
          ),
        ),
      );
      final fills = <(RRect, Color)>[];
      final borders = <Color>[];
      final cell = find.descendant(
        of: find.byType(PinInputCells),
        matching: find.byType(ContainerLayout),
      );
      expect(
        tester.renderObject(cell.first),
        paints..everything((method, arguments) {
          if (method == #drawRRect) {
            final paint = arguments[1] as Paint;
            fills.add((arguments[0] as RRect, paint.color));
          }
          if (method == #drawDRRect) {
            borders.add((arguments[2] as Paint).color);
          }
          return true;
        }),
      );

      final theme = StratumTheme.of(tester.element(cell.first));
      final tokens = theme.color;
      final (box, fill) = fills.single;
      expect(fill, isSameColorAs(tokens.background.control.inputShaded));
      expect(box.tlRadiusX, closeTo(theme.radius.md, 1));
      expect(borders.single, isSameColorAs(tokens.border.control.shaded));
    });

    testWidgets('theme look: the cells follow the theme', (tester) async {
      final light = await _paintedCell(tester, defaultThemeSet.light);
      final dark = await _paintedCell(tester, defaultThemeSet.dark!);

      expect(light, isNotEmpty);
      expect(dark, isNot(equals(light)));
    });
  });
}
