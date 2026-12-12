import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/form/common/clear_button.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

Widget _button({
  VoidCallback? onPressed,
  WidgetSize size = WidgetSize.large,
  double side = 36,
  double glyphSize = 24,
}) => StratumThemeApplication(
  themes: StratumThemeSet(light: fakeTheme),
  themeMode: ThemeMode.light,
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: Center(
      child: ClearButton(
        label: 'Clear',
        onPressed: onPressed ?? () {},
        size: size,
        side: side,
        glyphSize: glyphSize,
      ),
    ),
  ),
);

Finder get _glyph => find.byType(Icon);

Icon _icon(WidgetTester tester) => tester.widget<Icon>(_glyph);

Finder get _iconButton => find.byType(StratumIconButton);

StratumIconButton _widget(WidgetTester tester) =>
    tester.widget<StratumIconButton>(_iconButton);

Iterable<DecoratedBox> _boxes(WidgetTester tester) =>
    tester.widgetList<DecoratedBox>(
      find.descendant(of: _iconButton, matching: find.byType(DecoratedBox)),
    );

List<Color> _fills(WidgetTester tester) => [
  for (final box in _boxes(tester))
    if (box.decoration case StyleDecoration(:final color?)) color,
];

Finder get _frame =>
    find.descendant(of: _iconButton, matching: find.byType(ContainerLayout));

double? _radius(WidgetTester tester) => tester
    .widget<ContainerLayout>(_frame)
    .style
    ?.borderRadius
    ?.resolve(TextDirection.ltr)
    .topLeft
    .x;

void main() {
  group('ClearButton', () {
    testWidgets('is a ghost icon button with the filled x-circle and the '
        'Clear name', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_button());
      expect(_widget(tester).style, StratumButtonStyle.ghost);
      expect(_icon(tester).icon, PhosphorIconsFill.xCircle);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Clear')),
        isSemantics(
          label: 'Clear',
          isButton: true,
          isEnabled: true,
          hasEnabledState: true,
          hasTapAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('draws the frame, glyph, and corner of each field size', (
      tester,
    ) async {
      for (final (size, side, glyph, radius) in [
        (WidgetSize.large, 36.0, 24.0, 10.0),
        (WidgetSize.medium, 32.0, 20.0, 10.0),
        (WidgetSize.small, 24.0, 16.0, 8.0),
      ]) {
        await tester.pumpWidget(
          _button(size: size, side: side, glyphSize: glyph),
        );
        expect(tester.getSize(_frame), Size.square(side));
        expect(_icon(tester).size, glyph);
        expect(_radius(tester), radius);
        expect(tester.getCenter(_glyph), tester.getCenter(_frame));
      }
    });

    testWidgets('keeps the tertiary icon color at rest, on hover, and while '
        'pressed, and shows the state as a ghost background', (tester) async {
      await tester.pumpWidget(_button());
      final tertiary = fakeTheme.color.icon.defaults.tertiary;
      final state = fakeTheme.color.state;
      expect(_icon(tester).color, isSameColorAs(tertiary));
      expect(_fills(tester), isEmpty);

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(_glyph));
      await tester.pumpAndSettle();
      expect(_icon(tester).color, isSameColorAs(tertiary));
      expect(_fills(tester), [isSameColorAs(state.hoverLight)]);

      await mouse.down(tester.getCenter(_glyph));
      await tester.pumpAndSettle();
      expect(_icon(tester).color, isSameColorAs(tertiary));
      expect(_fills(tester), [isSameColorAs(state.pressLight)]);

      await mouse.up();
      await mouse.moveTo(const Offset(1, 1));
      await tester.pumpAndSettle();
      expect(_fills(tester), isEmpty);
    });

    testWidgets('calls onPressed on tap and takes no Tab stop', (tester) async {
      var pressed = 0;
      await tester.pumpWidget(_button(onPressed: () => pressed++));
      await tester.tap(_glyph);
      expect(pressed, 1);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(FocusManager.instance.primaryFocus?.context, isNull);
    });

    testWidgets('reads as a button that is not focusable, and Tab from the '
        'field before it skips it', (tester) async {
      final handle = tester.ensureSemantics();
      final fieldFocus = FocusNode();
      final nextFocus = FocusNode();
      addTearDown(fieldFocus.dispose);
      addTearDown(nextFocus.dispose);
      await tester.pumpWidget(
        StratumThemeApplication(
          themes: StratumThemeSet(light: fakeTheme),
          themeMode: ThemeMode.light,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Focus(
                    focusNode: fieldFocus,
                    child: const SizedBox.square(dimension: 10),
                  ),
                  ClearButton(
                    label: 'Clear',
                    onPressed: () {},
                    size: WidgetSize.large,
                    side: 36,
                    glyphSize: 24,
                  ),
                  Focus(
                    focusNode: nextFocus,
                    child: const SizedBox.square(dimension: 10),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      fieldFocus.requestFocus();
      await tester.pump();

      expect(
        tester.getSemantics(find.bySemanticsLabel('Clear')),
        isSemantics(label: 'Clear', isButton: true, isFocusable: false),
      );
      fieldFocus.nextFocus();
      await tester.pump();
      expect(nextFocus.hasPrimaryFocus, isTrue);
      handle.dispose();
    });

    testWidgets('a press dragged off the button does not call onPressed', (
      tester,
    ) async {
      var pressed = 0;
      await tester.pumpWidget(_button(onPressed: () => pressed++));
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      await mouse.down(tester.getCenter(_glyph));
      await tester.pumpAndSettle();
      await mouse.moveTo(const Offset(1, 1));
      await tester.pumpAndSettle();
      await mouse.up();
      await tester.pumpAndSettle();

      expect(pressed, 0);
      expect(_fills(tester), isEmpty);
    });

    testWidgets('keeps a hit box of at least 24 by 24 around the smallest '
        'frame', (tester) async {
      await tester.pumpWidget(
        _button(size: WidgetSize.small, side: 24, glyphSize: 16),
      );
      final hit = tester.getSize(find.byType(StratumInkWell).first);
      expect(hit.width, greaterThanOrEqualTo(24));
      expect(hit.height, greaterThanOrEqualTo(24));
    });
  });

  group('tertiary icon tokens', () {
    test('hover and pressed tint black in light and white in dark', () {
      final light = defaultThemeSet.light.color.icon.defaults;
      final dark = defaultThemeSet.dark!.color.icon.defaults;
      expect(light.tertiaryHover, isSameColorAs(const Color(0x59000000)));
      expect(light.tertiaryPressed, isSameColorAs(const Color(0x80000000)));
      expect(dark.tertiaryHover, isSameColorAs(const Color(0x59FFFFFF)));
      expect(dark.tertiaryPressed, isSameColorAs(const Color(0x80FFFFFF)));
    });
  });
}
