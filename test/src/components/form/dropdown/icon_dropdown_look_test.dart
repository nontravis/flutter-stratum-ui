import 'package:flutter_stratum_ui/src/components/common/model/dropdown/stratum_dropdown_option.dart';
import 'package:flutter_stratum_ui/src/components/common/model/dropdown/stratum_icon_dropdown_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/caret.dart';
import 'package:flutter_stratum_ui/src/components/form/dropdown/icon_dropdown.dart';
import 'package:flutter_stratum_ui/src/components/form/dropdown/icon_dropdown_look.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

late StratumTheme _tokens;

Future<IconDropdownLook> _resolve(
  WidgetTester tester, {
  StratumIconDropdownStyle style = StratumIconDropdownStyle.outline,
  WidgetSize size = WidgetSize.large,
  bool isExpanded = false,
  bool isHovered = false,
  bool isDisabled = false,
}) async {
  late IconDropdownLook look;
  await tester.pumpWidget(
    themedHost(
      Builder(
        builder: (context) {
          _tokens = StratumTheme.of(context);
          look = IconDropdownLook.resolve(
            context,
            style: style,
            size: size,
            isExpanded: isExpanded,
            isHovered: isHovered,
            isDisabled: isDisabled,
          );
          return const SizedBox.shrink();
        },
      ),
    ),
  );
  return look;
}

void main() {
  const shaded = StratumIconDropdownStyle.shaded;
  const simple = StratumIconDropdownStyle.simple;

  group('IconDropdownLook', () {
    testWidgets('fill: outline keeps its input fill and lays the tier over '
        'it', (tester) async {
      final normal = await _resolve(tester);
      expect(normal.fill, _tokens.color.background.control.inputOutlined);
      expect(normal.hoverOverlay, isNull);

      final expanded = await _resolve(tester, isExpanded: true);
      expect(expanded.fill, _tokens.color.background.control.inputOutlined);
      expect(expanded.hoverOverlay, _tokens.color.button.secondary.active);

      final hovered = await _resolve(tester, isHovered: true);
      expect(hovered.fill, _tokens.color.background.control.inputOutlined);
      expect(hovered.hoverOverlay, _tokens.color.button.secondary.hover);
      expect(
        hovered.composedFill,
        Color.alphaBlend(
          _tokens.color.button.secondary.hover,
          _tokens.color.background.control.inputOutlined,
        ),
      );

      final disabled = await _resolve(tester, isDisabled: true);
      expect(disabled.fill, _tokens.color.background.control.inputDisabled);
      expect(disabled.hoverOverlay, isNull);
    });

    testWidgets('fill: shaded replaces its fill by the tier', (tester) async {
      final normal = await _resolve(tester, style: shaded);
      final expanded = await _resolve(tester, style: shaded, isExpanded: true);
      final hovered = await _resolve(tester, style: shaded, isHovered: true);
      final disabled = await _resolve(tester, style: shaded, isDisabled: true);

      expect(normal.fill, _tokens.color.button.shaded.normal);
      expect(expanded.fill, _tokens.color.button.shaded.active);
      expect(hovered.fill, _tokens.color.button.shaded.hover);
      expect(disabled.fill, _tokens.color.background.control.inputDisabled);
      expect(expanded.hoverOverlay, isNull);
    });

    testWidgets('fill: simple draws none until the tier fills it, and none '
        'while disabled', (tester) async {
      final normal = await _resolve(tester, style: simple);
      final expanded = await _resolve(tester, style: simple, isExpanded: true);
      final hovered = await _resolve(tester, style: simple, isHovered: true);
      final disabled = await _resolve(tester, style: simple, isDisabled: true);

      expect(normal.fill, isNull);
      expect(expanded.fill, _tokens.color.button.secondary.active);
      expect(hovered.fill, _tokens.color.button.secondary.hover);
      expect(disabled.fill, isNull);
    });

    testWidgets('border: outline follows its state, shaded keeps its faint '
        'line, simple draws none', (tester) async {
      final normal = await _resolve(tester);
      final hovered = await _resolve(tester, isHovered: true);
      final expanded = await _resolve(tester, isExpanded: true);
      final disabled = await _resolve(tester, isDisabled: true);
      final shadedHovered = await _resolve(
        tester,
        style: shaded,
        isHovered: true,
      );
      final shadedDisabled = await _resolve(
        tester,
        style: shaded,
        isDisabled: true,
      );
      final simpleExpanded = await _resolve(
        tester,
        style: simple,
        isExpanded: true,
      );

      expect(normal.border.color, _tokens.color.border.defaults.normal);
      expect(hovered.border.color, _tokens.color.border.defaults.hover);
      expect(expanded.border.color, _tokens.color.border.defaults.active);
      expect(disabled.border.color, _tokens.color.border.defaults.normal);
      expect(normal.border.width, _tokens.data.border.md);
      expect(shadedHovered.border.color, _tokens.color.border.control.shaded);
      expect(shadedHovered.border.width, _tokens.data.border.md);
      expect(shadedDisabled.border.color, _tokens.color.border.control.shaded);
      expect(simpleExpanded.border, BorderSide.none);
    });

    for (final (size, icon) in [
      (WidgetSize.large, 24.0),
      (WidgetSize.medium, 20.0),
      (WidgetSize.small, 16.0),
    ]) {
      testWidgets('size: ${size.name} resolves its padding, gap, radius, icon, '
          'and caret', (tester) async {
        final look = await _resolve(tester, size: size);
        final space = _tokens.space;
        final expectedPadding = switch (size) {
          WidgetSize.large => EdgeInsetsDirectional.symmetric(
            horizontal: space.md,
            vertical: space.sm,
          ),
          WidgetSize.medium => EdgeInsetsDirectional.all(space.xs),
          _ => EdgeInsetsDirectional.all(space.xs2),
        };

        expect(look.padding, expectedPadding);
        expect(look.gap, size == WidgetSize.large ? space.xs2 : space.xs3);
        expect(look.caretSize, 16);
        expect(
          look.radius,
          BorderRadius.circular(
            size == WidgetSize.small ? _tokens.radius.sm : _tokens.radius.md,
          ),
        );
        expect(look.iconSize, icon);
      });
    }

    testWidgets('opacity: only a disabled trigger fades its icon and badge', (
      tester,
    ) async {
      final enabled = await _resolve(tester);
      final disabled = await _resolve(tester, isDisabled: true);

      expect(enabled.iconOpacity, 1);
      expect(disabled.iconOpacity, fakeTheme.opacity.disabled);
    });

    testWidgets('right to left: the icon sits at the start and the caret at '
        'the end', (tester) async {
      await tester.pumpWidget(
        themedHost(
          textDirection: TextDirection.rtl,
          const SizedBox(
            width: 300,
            child: StratumIconDropdown<int>(
              semanticLabel: 'Sort by',
              icon: Icons.settings,
              options: [StratumDropdownOption(value: 0, label: 'Newest first')],
            ),
          ),
        ),
      );

      final icon = tester.getCenter(find.byIcon(Icons.settings));
      final caret = tester.getCenter(find.byType(StratumCaret));

      expect(icon.dx, greaterThan(caret.dx));
    });
  });
}
