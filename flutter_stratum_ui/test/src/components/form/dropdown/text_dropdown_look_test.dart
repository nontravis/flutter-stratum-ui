import 'package:flutter_stratum_ui/src/components/common/model/dropdown/stratum_dropdown_option.dart';
import 'package:flutter_stratum_ui/src/components/common/model/dropdown/stratum_text_dropdown_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_content.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/caret.dart';
import 'package:flutter_stratum_ui/src/components/display/icon_logo/stratum_icon.dart';
import 'package:flutter_stratum_ui/src/components/form/dropdown/text_dropdown.dart';
import 'package:flutter_stratum_ui/src/components/form/dropdown/text_dropdown_look.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

late StratumTheme _tokens;

Future<TextDropdownLook> _resolve(
  WidgetTester tester, {
  StratumTextDropdownStyle style = StratumTextDropdownStyle.ghost,
  WidgetSize size = WidgetSize.large,
  bool isExpanded = false,
  bool isHovered = false,
  bool isDisabled = false,
}) async {
  late TextDropdownLook look;
  await tester.pumpWidget(
    themedHost(
      Builder(
        builder: (context) {
          _tokens = StratumTheme.of(context);
          look = TextDropdownLook.resolve(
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
  final button = fakeTheme.color.button;

  group('TextDropdownLook', () {
    for (final (style, rest, expanded, hovered, disabled, fill) in [
      (StratumTextDropdownStyle.ghost, 'normal', false, false, false, null),
      (
        StratumTextDropdownStyle.ghost,
        'expanded',
        true,
        false,
        false,
        button.secondary.active,
      ),
      (
        StratumTextDropdownStyle.ghost,
        'hovered',
        false,
        true,
        false,
        button.secondary.hover,
      ),
      (StratumTextDropdownStyle.ghost, 'disabled', false, false, true, null),
      (
        StratumTextDropdownStyle.shaded,
        'normal',
        false,
        false,
        false,
        button.shaded.normal,
      ),
      (
        StratumTextDropdownStyle.shaded,
        'expanded',
        true,
        false,
        false,
        button.shaded.active,
      ),
      (
        StratumTextDropdownStyle.shaded,
        'hovered',
        false,
        true,
        false,
        button.shaded.hover,
      ),
      (
        StratumTextDropdownStyle.shaded,
        'disabled',
        true,
        true,
        true,
        button.shaded.normal,
      ),
    ]) {
      testWidgets('fill: ${style.name} $rest takes its theme token', (
        tester,
      ) async {
        final look = await _resolve(
          tester,
          style: style,
          isExpanded: expanded,
          isHovered: hovered,
          isDisabled: disabled,
        );

        expect(look.fill, fill);
      });
    }

    testWidgets('border: ghost draws none, shaded draws its faint line even '
        'while disabled', (tester) async {
      final ghost = await _resolve(tester);
      final shaded = await _resolve(
        tester,
        style: StratumTextDropdownStyle.shaded,
        isDisabled: true,
      );

      expect(ghost.border, BorderSide.none);
      expect(shaded.border.color, fakeTheme.color.border.control.shaded);
      expect(shaded.border.width, _tokens.data.border.md);
    });

    for (final (size, isLarge, isSmall) in [
      (WidgetSize.large, true, false),
      (WidgetSize.medium, false, false),
      (WidgetSize.small, false, true),
    ]) {
      testWidgets('size: ${size.name} resolves its padding, radius, text, '
          'gap, and caret', (tester) async {
        final look = await _resolve(tester, size: size);
        final side = isLarge ? _tokens.space.md : _tokens.space.xs;
        final radius = isSmall ? _tokens.radius.sm : _tokens.radius.md;
        final vertical = isLarge ? _tokens.space.sm : _tokens.space.xs2;

        expect(look.padding.start, side);
        expect(look.padding.end, side);
        expect(look.padding.top, vertical);
        expect(look.padding.bottom, vertical);
        expect(look.radius, BorderRadius.circular(radius));
        expect(look.textStyle.color, _tokens.color.text.defaults.primary);
        expect(look.gap, isLarge ? _tokens.space.xs2 : _tokens.space.xs3);
        expect(look.caretSize, 16);
        expect(look.caretWidth, 12);
      });
    }

    testWidgets('size: the text steps down from large to medium to small', (
      tester,
    ) async {
      final large = await _resolve(tester, size: WidgetSize.large);
      final medium = await _resolve(tester, size: WidgetSize.medium);
      final small = await _resolve(tester, size: WidgetSize.small);

      expect(large.textStyle.fontSize, greaterThan(medium.textStyle.fontSize!));
      expect(medium.textStyle.fontSize, greaterThan(small.textStyle.fontSize!));
    });

    testWidgets('right to left: the lead sits at the start and the caret at '
        'the end', (tester) async {
      await tester.pumpWidget(
        themedHost(
          textDirection: TextDirection.rtl,
          const SizedBox(
            width: 300,
            child: StratumTextDropdown<int>(
              semanticLabel: 'Sort by',
              lead: StratumIconContent.icon(PhosphorIconsRegular.gear),
              value: 0,
              options: [StratumDropdownOption(value: 0, label: 'Newest first')],
            ),
          ),
        ),
      );

      final lead = tester.getCenter(find.byType(StratumIcon));
      final label = tester.getCenter(find.text('Newest first'));
      final caret = tester.getCenter(find.byType(StratumCaret));

      expect(lead.dx, greaterThan(label.dx));
      expect(caret.dx, lessThan(label.dx));
    });
  });
}
