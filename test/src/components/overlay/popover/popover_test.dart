import 'dart:math' as math;

import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride, kIsWeb;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart' show RendererBinding;
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/popover/stratum_popover_type.dart';
import 'package:flutter_stratum_ui/src/components/common/style/text_style_builder.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/link/link_text.dart';
import 'package:flutter_stratum_ui/src/components/display/image/image.dart';
import 'package:flutter_stratum_ui/src/components/overlay/overlay_bubble_border.dart';
import 'package:flutter_stratum_ui/src/components/overlay/popover/base_popover.dart';
import 'package:flutter_stratum_ui/src/components/overlay/popover/popover.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/cursor_probe.dart'
    show sentinelCursor, withCursorSentinel;
import '../../common/fakes/fake_stratum_theme.dart';

const _title = 'Filters';
const _description = 'Narrow the list to what you need.';
const _linkText = 'Learn more';
const _primary = 'Apply';
const _secondary = 'Reset';
const _tertiary = 'Cancel';
const _figmaWidth = 340.0;
const _textFloor = 4.5;

Finder get _subject => find.byType(StratumPopover);

Finder get _shell =>
    find.descendant(of: _subject, matching: find.byType(StratumBasePopover));

Finder get _shape => find.descendant(
  of: _subject,
  matching: find.byWidgetPredicate(
    (widget) =>
        widget is DecoratedBox &&
        widget.decoration is ShapeDecoration &&
        (widget.decoration as ShapeDecoration).shape is OverlayBubbleBorder,
  ),
);

Finder get _titleText =>
    find.descendant(of: _subject, matching: find.text(_title));

Finder get _descriptionText =>
    find.descendant(of: _subject, matching: find.text(_description));

Finder get _image =>
    find.descendant(of: _subject, matching: find.byType(StratumImage));

Finder get _link =>
    find.descendant(of: _subject, matching: find.byType(StratumLinkText));

Finder get _slot =>
    find.descendant(of: _subject, matching: find.byType(StratumSlot));

Finder _button(String label) => find.ancestor(
  of: find.descendant(of: _subject, matching: find.text(label)),
  matching: find.byType(StratumButton),
);

Finder get _primaryButton => _button(_primary);

Finder get _secondaryButton => _button(_secondary);

Finder get _tertiaryButton => _button(_tertiary);

Widget _widget({
  String? title = _title,
  String? description = _description,
  bool image = true,
  bool link = true,
  bool content = true,
  String? primaryLabel = _primary,
  String? secondaryLabel = _secondary,
  String? tertiaryLabel = _tertiary,
  StratumPopoverType type = StratumPopoverType.full,
  double? customWidth,
  ThemeMode? themeMode,
  VoidCallback? onPrimaryPressed,
  VoidCallback? onSecondaryPressed,
  VoidCallback? onTertiaryPressed,
}) => StratumPopover(
  title: title,
  description: description,
  image: image
      ? const StratumImage(image: null, semanticLabel: 'A filter preview')
      : null,
  link: link ? const StratumLinkText(text: _linkText, onPressed: _noop) : null,
  content: content
      ? const StratumSlot(height: 48, padding: EdgeInsets.zero)
      : null,
  primaryLabel: primaryLabel,
  secondaryLabel: secondaryLabel,
  tertiaryLabel: tertiaryLabel,
  type: type,
  customWidth: customWidth,
  themeMode: themeMode,
  onPrimaryPressed: onPrimaryPressed ?? _noop,
  onSecondaryPressed: onSecondaryPressed ?? _noop,
  onTertiaryPressed: onTertiaryPressed ?? _noop,
);

void _noop() {}

/// [child] under the package default themes, in [mode] and [direction].
Widget _themeHost(
  Widget child, {
  ThemeMode mode = ThemeMode.light,
  TextDirection direction = TextDirection.ltr,
  StratumHighContrastMode highContrast = StratumHighContrastMode.off,
}) => StratumThemeApplication(
  themes: defaultThemeSet,
  themeMode: mode,
  highContrast: highContrast,
  child: Directionality(
    textDirection: direction,
    child: Center(child: child),
  ),
);

/// [child] under the app's default Tab and activation keys, in a focused
/// scope so the first Tab press reaches the keys.
Widget _keyboardHost(Widget child) => _themeHost(
  Shortcuts(
    shortcuts: WidgetsApp.defaultShortcuts,
    child: Actions(
      actions: WidgetsApp.defaultActions,
      child: FocusScope(autofocus: true, child: child),
    ),
  ),
);

/// [child] on the page background of the bundled theme of [mode], so text
/// contrast reads against the surface an app paints behind the popover.
Widget _pageHost(Widget child, {ThemeMode mode = ThemeMode.light}) =>
    _themeHost(
      Builder(
        builder: (context) => ColoredBox(
          color: StratumTheme.of(context).color.background.defaults.normal,
          child: child,
        ),
      ),
      mode: mode,
    );

ShapeDecoration _decoration(WidgetTester tester) =>
    tester.widget<DecoratedBox>(_shape).decoration as ShapeDecoration;

StratumTheme _theme(WidgetTester tester) =>
    StratumTheme.of(tester.element(_subject));

/// The color of the ring [button]'s tap surface paints, the last `drawDRRect`
/// under it.
Color _ringColor(WidgetTester tester, Finder button) {
  late Color color;
  expect(
    tester.renderObject(
      find.descendant(of: button, matching: find.byType(StratumFocusBorder)),
    ),
    paints..everything((method, arguments) {
      if (method == #drawDRRect) {
        color = arguments.whereType<Paint>().single.color;
      }
      return true;
    }),
  );
  return color;
}

/// The WCAG contrast ratio of [text] drawn over [fill].
double _ratio(Color text, Color fill) {
  final top = Color.alphaBlend(text, fill);
  final high = math.max(top.computeLuminance(), fill.computeLuminance());
  final low = math.min(top.computeLuminance(), fill.computeLuminance());
  return (high + 0.05) / (low + 0.05);
}

/// The ratio the popover's [text] draws at on the shell's fill.
double _drawnRatio(WidgetTester tester, Finder text) =>
    _ratio(tester.widget<Text>(text).style!.color!, _decoration(tester).color!);

bool _hasFocus(Finder control) => find
    .descendant(
      of: control,
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is Focus &&
            widget.focusNode == FocusManager.instance.primaryFocus,
      ),
    )
    .evaluate()
    .isNotEmpty;

/// A `testWidgets` on a tall surface, since the full look is taller than the
/// default test screen.
void _test(String description, WidgetTesterCallback body) =>
    testWidgets(description, (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await body(tester);
    });

void main() {
  group('StratumPopover', () {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      _test('draws the full look from the ${mode.name} theme', (tester) async {
        await tester.pumpWidget(
          _themeHost(_widget(content: false, image: false), mode: mode),
        );
        final theme = _theme(tester);
        final decoration = _decoration(tester);
        expect(
          decoration.color,
          isSameColorAs(theme.color.background.control.popover),
        );
        expect(_shell, findsOneWidget);

        final shell = tester.getRect(_subject);
        final title = tester.getRect(_titleText);
        final description = tester.getRect(_descriptionText);
        final link = tester.getRect(_link);
        expect(shell.width, _figmaWidth);
        expect(title.left - shell.left, theme.space.md);
        expect(title.top - shell.top, theme.space.md);
        expect(description.top - title.bottom, theme.space.xs2);
        expect(link.top - description.bottom, theme.space.xs2);

        final context = tester.element(_subject);
        final titleStyle = tester.widget<Text>(_titleText).style!;
        final expectedTitle = StratumTextStyle.header.s18.colorPrimary.build(
          context,
        );
        expect(titleStyle.fontSize, expectedTitle.fontSize);
        expect(titleStyle.fontWeight, expectedTitle.fontWeight);
        expect(titleStyle.color, isSameColorAs(expectedTitle.color!));

        final descriptionStyle = tester.widget<Text>(_descriptionText).style!;
        final expectedDescription = StratumTextStyle
            .paragraph
            .s14
            .regular
            .colorSecondary
            .build(context);
        expect(descriptionStyle.fontSize, expectedDescription.fontSize);
        expect(descriptionStyle.fontWeight, expectedDescription.fontWeight);
        expect(
          descriptionStyle.color,
          isSameColorAs(expectedDescription.color!),
        );
      });
    }

    _test('stacks the full look as drawn: 16 px sides on the image, text, and '
        'buttons, a slot at 0 sides straight under the text, 16 px above '
        'the buttons, a 12 px button row and 8 px between wrapped rows', (
      tester,
    ) async {
      await tester.pumpWidget(_themeHost(_widget()));
      final theme = _theme(tester);
      final shell = tester.getRect(_subject);
      final image = tester.getRect(_image);
      final title = tester.getRect(_titleText);
      final link = tester.getRect(_link);
      final slot = tester.getRect(_slot);
      final primary = tester.getRect(_primaryButton);
      final secondary = tester.getRect(_secondaryButton);
      expect(image.top - shell.top, theme.space.md);
      expect(image.width, _figmaWidth - 2 * theme.space.md);
      expect(title.top - image.bottom, theme.space.md);
      expect(slot.top - link.bottom, 0);
      expect(slot.left - shell.left, 0);
      expect(shell.right - slot.right, 0);
      expect(primary.top - slot.bottom, theme.space.md);
      expect(secondary.left - primary.right, theme.space.sm);
      // Three buttons are 311 px wide, so the third wraps under the first.
      final tertiary = tester.getRect(_tertiaryButton);
      expect(tertiary.top - primary.bottom, theme.space.xs2);
      expect(shell.bottom - tertiary.bottom, theme.space.md);
    });

    _test('puts the buttons 16 px under the text when there is no slot', (
      tester,
    ) async {
      await tester.pumpWidget(_themeHost(_widget(content: false)));
      final theme = _theme(tester);

      expect(
        tester.getRect(_primaryButton).top - tester.getRect(_link).bottom,
        theme.space.md,
      );
    });

    _test('sits the slot 16 px below the box top when there is no image and '
        'no text', (tester) async {
      await tester.pumpWidget(
        _themeHost(
          _widget(
            title: null,
            description: null,
            image: false,
            link: false,
            primaryLabel: null,
            secondaryLabel: null,
            tertiaryLabel: null,
          ),
        ),
      );
      final theme = _theme(tester);

      final shell = tester.getRect(_subject);
      final slot = tester.getRect(_slot);
      expect(slot.top - shell.top, theme.space.md);
      expect(shell.bottom - slot.bottom, theme.space.md);
    });

    _test('draws the compact look as the bare slot alone, hugged at 0', (
      tester,
    ) async {
      await tester.pumpWidget(
        _themeHost(_widget(type: StratumPopoverType.compact)),
      );
      final shell = tester.getRect(_subject);
      final slot = tester.getRect(_slot);
      expect(slot.top - shell.top, 0);
      expect(shell.bottom - slot.bottom, 0);
      expect(slot.left - shell.left, 0);
      expect(shell.right - slot.right, 0);
      expect(shell.height, 48);
      expect(_image, findsNothing);
      expect(_titleText, findsNothing);
      expect(_descriptionText, findsNothing);
      expect(_link, findsNothing);
      expect(
        find.descendant(of: _subject, matching: find.byType(StratumButton)),
        findsNothing,
      );
    });

    final buttonStyles = <(String, StratumButtonStyle)>[
      (_primary, StratumButtonStyle.filledBrand),
      (_secondary, StratumButtonStyle.shaded),
      (_tertiary, StratumButtonStyle.ghost),
    ];
    for (final (label, style) in buttonStyles) {
      _test('draws the $label button in the ${style.name} style', (
        tester,
      ) async {
        await tester.pumpWidget(_themeHost(_widget()));
        expect(tester.widget<StratumButton>(_button(label)).style, style);
      });
    }

    final parts = <String, (Widget Function(bool shown), Finder Function())>{
      'title': (
        (shown) => _widget(title: shown ? _title : null),
        () => _titleText,
      ),
      'description': (
        (shown) => _widget(description: shown ? _description : null),
        () => _descriptionText,
      ),
      'image': ((shown) => _widget(image: shown), () => _image),
      'link': ((shown) => _widget(link: shown), () => _link),
      'content': ((shown) => _widget(content: shown), () => _slot),
      'primary button': (
        (shown) => _widget(primaryLabel: shown ? _primary : null),
        () => _primaryButton,
      ),
      'secondary button': (
        (shown) => _widget(secondaryLabel: shown ? _secondary : null),
        () => _secondaryButton,
      ),
      'tertiary button': (
        (shown) => _widget(tertiaryLabel: shown ? _tertiary : null),
        () => _tertiaryButton,
      ),
    };
    for (final MapEntry(key: name, value: (build, finder)) in parts.entries) {
      _test('shows the $name only when it is given', (tester) async {
        await tester.pumpWidget(_themeHost(build(true)));
        expect(finder(), findsOneWidget);
        await tester.pumpWidget(_themeHost(build(false)));
        expect(finder(), findsNothing);
      });
    }

    _test('shows no text part or button for an empty string', (tester) async {
      Widget host({required String? text}) => _themeHost(
        _widget(
          title: text,
          description: text,
          primaryLabel: text,
          secondaryLabel: text,
          tertiaryLabel: text,
        ),
      );
      await tester.pumpWidget(host(text: null));
      final bare = find.byType(Text).evaluate().length;
      await tester.pumpWidget(host(text: ''));
      expect(find.byType(Text).evaluate().length, bare);
      expect(
        find.descendant(of: _subject, matching: find.byType(StratumButton)),
        findsNothing,
      );
    });

    _test('takes the custom width, else the Figma width', (tester) async {
      await tester.pumpWidget(_themeHost(_widget()));
      expect(tester.getSize(_subject).width, _figmaWidth);
      await tester.pumpWidget(_themeHost(_widget(customWidth: 400)));
      expect(tester.getSize(_subject).width, 400);
    });

    _test('takes the theme mode it is given over the ambient one', (
      tester,
    ) async {
      await tester.pumpWidget(_themeHost(_widget(themeMode: ThemeMode.dark)));
      final dark = StratumTheme.of(
        tester.element(_subject),
        themeMode: ThemeMode.dark,
      );
      expect(
        _decoration(tester).color,
        isSameColorAs(dark.color.background.control.popover),
      );
    });

    _test('wraps the button row on a narrow width and starts it at the '
        'right in right-to-left', (tester) async {
      Widget host(double width, TextDirection direction) =>
          _themeHost(_widget(customWidth: width), direction: direction);

      await tester.pumpWidget(host(200, TextDirection.ltr));
      final theme = _theme(tester);
      final first = tester.getRect(_primaryButton);
      final second = tester.getRect(_secondaryButton);
      final third = tester.getRect(_tertiaryButton);
      expect(
        {first.top, second.top, third.top}.length,
        greaterThan(1),
        reason: 'three buttons do not fit one 200 px row',
      );
      expect(second.left, anyOf(first.left, greaterThan(first.right)));

      await tester.pumpWidget(host(400, TextDirection.ltr));
      expect(
        tester.getRect(_secondaryButton).top,
        tester.getRect(_primaryButton).top,
      );

      await tester.pumpWidget(host(400, TextDirection.rtl));
      final shell = tester.getRect(_subject);
      final start = tester.getRect(_primaryButton);
      final end = tester.getRect(_secondaryButton);
      expect(start.right, shell.right - theme.space.md);
      expect(end.right, lessThan(start.left));
    });

    _test('runs the handler of each pressed button', (tester) async {
      final pressed = <String>[];
      await tester.pumpWidget(
        _themeHost(
          _widget(
            onPrimaryPressed: () => pressed.add('primary'),
            onSecondaryPressed: () => pressed.add('secondary'),
            onTertiaryPressed: () => pressed.add('tertiary'),
          ),
        ),
      );
      await tester.tap(_primaryButton);
      await tester.tap(_secondaryButton);
      await tester.tap(_tertiaryButton);
      expect(pressed, ['primary', 'secondary', 'tertiary']);
    });
  });

  // The popover moves and resizes nothing itself and has no custom style, so
  // the reduced motion and custom style rows have no test.
  group('StratumPopover accessibility gate', () {
    _test('contrast and labels: its own text and labeled tap targets '
        'pass', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_pageHost(_widget()));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      // The link, the buttons, and the slot keep to their own gates and the
      // light description is the Figma look, so each pass reads the text it
      // can hold to the floor.
      for (final (mode, description) in [
        (ThemeMode.light, null),
        (ThemeMode.dark, _description),
      ]) {
        await tester.pumpWidget(
          _pageHost(
            _widget(
              link: false,
              content: false,
              description: description,
              primaryLabel: null,
              secondaryLabel: null,
              tertiaryLabel: null,
            ),
            mode: mode,
          ),
        );
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      }
      handle.dispose();
    });

    _test('keyboard and focus: Tab lands on the controls in order and '
        'shows the ring', (tester) async {
      await tester.pumpWidget(_keyboardHost(_widget()));
      final idle = _ringColor(tester, _primaryButton);

      final order = [_link, _primaryButton, _secondaryButton, _tertiaryButton];
      for (final control in order) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        expect(_hasFocus(control), isTrue);
      }
      expect(_ringColor(tester, _tertiaryButton), isNot(isSameColorAs(idle)));
    });

    _test('text scale: twice the text size shows no overflow and grows '
        'the popover', (tester) async {
      Widget host(double scale) => MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(scale)),
        child: _themeHost(_widget(image: false, content: false)),
      );
      await tester.pumpWidget(host(1));
      final normal = tester.getSize(_subject).height;
      await tester.pumpWidget(host(2));
      expect(tester.takeException(), isNull);
      expect(tester.getSize(_subject).height, greaterThan(normal));
      expect(tester.getSize(_subject).width, _figmaWidth);
    });

    _test('a popover with only buttons has no gap above them', (tester) async {
      await tester.pumpWidget(
        _themeHost(
          _widget(
            title: null,
            description: null,
            image: false,
            link: false,
            content: false,
            secondaryLabel: null,
            tertiaryLabel: null,
          ),
        ),
      );

      final theme = _theme(tester);
      final shell = tester.getRect(_subject);
      final button = tester.getRect(_primaryButton);
      expect(button.top - shell.top, theme.space.md);
      expect(shell.bottom - button.bottom, theme.space.md);
    });

    _test('target size: each control meets the platform size', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_themeHost(_widget()));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      handle.dispose();
    });

    _test('screen reader: each part reads in order, the buttons as '
        'buttons and the link as a link', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_themeHost(_widget()));
      for (final label in [_primary, _secondary, _tertiary]) {
        expect(
          tester.getSemantics(find.bySemanticsLabel(label)),
          matchesSemantics(
            label: label,
            isButton: true,
            hasEnabledState: true,
            isEnabled: true,
            isFocusable: true,
            hasTapAction: true,
            hasFocusAction: true,
          ),
        );
      }
      final link = tester.getSemantics(find.bySemanticsLabel(_linkText));
      expect(link.getSemanticsData().flagsCollection.isLink, isTrue);

      final tops = [
        for (final label in [_title, _description, _linkText, _primary])
          tester.getRect(find.bySemanticsLabel(label)).top,
      ];
      expect(tops, [...tops]..sort());
      handle.dispose();
    });

    _test('contrast in every theme: the title passes everywhere, the '
        'description passes but for the light Figma look', (tester) async {
      final measured = <String, double>{};
      for (final (name, mode, highContrast) in [
        ('light', ThemeMode.light, StratumHighContrastMode.off),
        ('dark', ThemeMode.dark, StratumHighContrastMode.off),
        ('light high', ThemeMode.light, StratumHighContrastMode.on),
        ('dark high', ThemeMode.dark, StratumHighContrastMode.on),
      ]) {
        await tester.pumpWidget(
          _themeHost(_widget(), mode: mode, highContrast: highContrast),
        );
        await tester.pumpAndSettle();
        measured['$name title'] = _drawnRatio(tester, _titleText);
        measured['$name description'] = _drawnRatio(tester, _descriptionText);
      }
      for (final MapEntry(:key, :value) in measured.entries) {
        if (key == 'light description') continue;
        expect(value, greaterThanOrEqualTo(_textFloor), reason: key);
      }
      // figma look: text.default.secondary on background.control.popover
      // 3.95 light, 6.22 dark; the tolerance covers 8-bit rounding of the
      // half-transparent text.
      expect(measured['light description'], closeTo(3.95, 0.05));
      expect(measured['dark description'], closeTo(6.22, 0.05));
    });

    _test('color-only meaning: the shell outline shows as a drawn '
        'stroke under high contrast', (tester) async {
      await tester.pumpWidget(
        _themeHost(_widget(), highContrast: StratumHighContrastMode.on),
      );
      final side = (_decoration(tester).shape as OverlayBubbleBorder).side;
      expect(side.width, greaterThan(0));
      expect(side.color.a, greaterThan(0));
      expect(
        tester.renderObject(_shape),
        paints..something((method, arguments) {
          if (method != #drawPath) return false;
          final paint = arguments.whereType<Paint>().single;
          return paint.style == PaintingStyle.stroke &&
              paint.color.toARGB32() == side.color.toARGB32();
        }),
      );
    });

    _test('pointer and drag: each button and the link complete by one '
        'tap', (tester) async {
      var presses = 0;
      await tester.pumpWidget(
        _themeHost(
          StratumPopover(
            title: _title,
            link: StratumLinkText(text: _linkText, onPressed: () => presses++),
            primaryLabel: _primary,
            secondaryLabel: _secondary,
            tertiaryLabel: _tertiary,
            onPrimaryPressed: () => presses++,
            onSecondaryPressed: () => presses++,
            onTertiaryPressed: () => presses++,
          ),
        ),
      );
      await tester.tap(_link);
      await tester.tap(_primaryButton);
      await tester.tap(_secondaryButton);
      await tester.tap(_tertiaryButton);
      expect(presses, 4);
    });

    _test('mouse cursor: the buttons and the link show the clickable '
        'cursor and the background none of its own', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      await tester.pumpWidget(_themeHost(withCursorSentinel(_widget())));
      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer(location: Offset.zero);
      addTearDown(gesture.removePointer);
      Future<MouseCursor> cursorAt(Offset location) async {
        await gesture.moveTo(location);
        await tester.pump();
        return RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(
          1,
        )!;
      }

      final shell = tester.getRect(_subject);
      expect(
        await cursorAt(shell.topLeft + const Offset(2, 2)),
        sentinelCursor,
      );

      // A button gives the click cursor on web only, and the link on every
      // platform.
      const buttonCursor = kIsWeb
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic;
      expect(await cursorAt(tester.getCenter(_primaryButton)), buttonCursor);
      expect(await cursorAt(tester.getCenter(_tertiaryButton)), buttonCursor);
      expect(await cursorAt(tester.getCenter(_link)), SystemMouseCursors.click);
    });

    _test('theme look: the fill follows the theme', (tester) async {
      await tester.pumpWidget(_themeHost(_widget()));
      final light = _decoration(tester).color!;
      await tester.pumpWidget(_themeHost(_widget(), mode: ThemeMode.dark));
      expect(_decoration(tester).color, isNot(isSameColorAs(light)));
    });
  });
}
