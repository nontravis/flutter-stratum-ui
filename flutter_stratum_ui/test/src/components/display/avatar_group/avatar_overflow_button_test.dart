import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/avatar_overflow_button/stratum_avatar_overflow_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/style/text_style_builder.dart';
import 'package:flutter_stratum_ui/src/components/display/avatar_group/avatar_overflow_button.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';

StratumThemeData get _light => defaultThemeSet.light;
StratumColorTokens get _tokens => _light.color;

Finder get _subject => find.byType(StratumAvatarOverflowButton);
Finder get _box =>
    find.descendant(of: _subject, matching: find.byType(ContainerLayout)).first;

/// The painted box: the one that fills the surface color.
Finder get _painted => find.byWidgetPredicate(
  (widget) =>
      widget is ContainerLayout &&
      widget.style?.backgroundColor == _tokens.background.defaults.surface,
);

const Map<WidgetSize, double> _sides = {
  WidgetSize.extraTiny: 16.0,
  WidgetSize.tiny: 16.0,
  WidgetSize.small: 24.0,
  WidgetSize.medium: 32.0,
  WidgetSize.large: 48.0,
  WidgetSize.huge: 64.0,
  WidgetSize.extraHuge: 96.0,
};

Widget _host(Widget child) => themedHost(child, theme: _light);

Widget _button({
  int hiddenCount = 9,
  WidgetSize? size,
  String? label,
  VoidCallback? onPressed,
  FullWidgetState state = FullWidgetState.normal,
  bool disabled = false,
}) => StratumAvatarOverflowButton(
  hiddenCount: hiddenCount,
  size: size,
  label: label,
  onPressed: onPressed,
  state: state,
  disabled: disabled,
);

TextStyle _textStyle(WidgetTester tester, String shown) =>
    tester.widget<Text>(find.text(shown)).style!;

/// The Figma regular body text of [fontSize] in the secondary text color.
TextStyle _expectedText(WidgetTester tester, int fontSize) {
  final recipe = fontSize == 12
      ? StratumTextStyle.body.s12
      : StratumTextStyle.body.s14;
  return recipe.regular
      .color(_tokens.text.defaults.secondary)
      .build(tester.element(_subject));
}

/// The colors the button fills as whole areas, the overlay included, in paint
/// order; the rounded border paints as a ring, which this skips.
List<Color> _fills(WidgetTester tester) {
  final fills = <Color>[];
  expect(
    tester.renderObject(_box),
    paints..everything((method, arguments) {
      if (method != #drawRRect && method != #drawRect) return true;
      final paint = arguments.whereType<Paint>().single;
      if (paint.style == PaintingStyle.fill) fills.add(paint.color);
      return true;
    }),
  );
  return fills;
}

Future<TestGesture> _hoverAt(WidgetTester tester, Offset at) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  addTearDown(mouse.removePointer);
  await mouse.addPointer(location: Offset.zero);
  await mouse.moveTo(at);
  return mouse;
}

void main() {
  group('StratumAvatarOverflowButton', () {
    testWidgets('draws the hidden count in its normal look', (tester) async {
      await tester.pumpWidget(_host(_button()));
      final side = _sides[WidgetSize.medium]!;
      expect(tester.getSize(_box), Size.square(side));
      expect(
        tester.renderObject(_box),
        paints
          ..rrect(
            color: _tokens.background.defaults.surface,
            style: PaintingStyle.fill,
          )
          ..drrect(color: _tokens.border.defaults.normal),
      );
      final style = _textStyle(tester, '+9');
      expect(style.color, _tokens.text.defaults.secondary);
      expect(style, _expectedText(tester, 14));
      final border = tester.widget<ContainerLayout>(_box).style!.border!.top;
      expect(border.color, _tokens.border.defaults.normal);
      expect(border.width, _light.border.sm);
    });

    testWidgets('hover and press change only its fill', (tester) async {
      await tester.pumpWidget(_host(_button(onPressed: () {})));
      final normal = _fills(tester).toList();
      final normalText = _textStyle(tester, '+9');

      final mouse = await _hoverAt(tester, tester.getCenter(_box));
      await tester.pumpAndSettle();
      final hovered = _fills(tester).toList();
      expect(_textStyle(tester, '+9'), normalText);

      await mouse.down(tester.getCenter(_box));
      await tester.pumpAndSettle();
      final pressed = _fills(tester).toList();
      expect(_textStyle(tester, '+9'), normalText);
      await mouse.up();

      expect(hovered, isNot(normal));
      expect(pressed, isNot(normal));
      expect(pressed, isNot(hovered));
    });

    testWidgets('a state given from outside draws that fill with no pointer', (
      tester,
    ) async {
      final fills = <FullWidgetState, List<Color>>{};
      for (final state in FullWidgetState.values) {
        await tester.pumpWidget(_host(_button(state: state)));
        await tester.pumpAndSettle();
        fills[state] = _fills(tester).toList();
      }
      expect(
        fills[FullWidgetState.hovered],
        isNot(fills[FullWidgetState.normal]),
      );
      expect(
        fills[FullWidgetState.pressed],
        isNot(fills[FullWidgetState.normal]),
      );
      expect(
        fills[FullWidgetState.pressed],
        isNot(fills[FullWidgetState.hovered]),
      );
    });

    testWidgets('each size takes its side and text size', (tester) async {
      for (final MapEntry(key: size, value: side) in _sides.entries) {
        await tester.pumpWidget(_host(_button(size: size)));
        expect(tester.getSize(_box), Size.square(side), reason: '$size');
        final shown = size <= WidgetSize.tiny ? '···' : '+9';
        expect(
          _textStyle(tester, shown),
          _expectedText(tester, size <= WidgetSize.small ? 12 : 14),
          reason: '$size',
        );
      }
    });

    for (final size in [WidgetSize.tiny, WidgetSize.extraTiny]) {
      testWidgets('draws the ellipsis mark at ${size.name} in place of the '
          'count', (tester) async {
        await tester.pumpWidget(_host(_button(size: size, hiddenCount: 5)));

        expect(find.text('···'), findsOneWidget);
        expect(find.text('+5'), findsNothing);
      });
    }

    testWidgets("the tiny button's semantics label still holds the number", (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(_button(size: WidgetSize.tiny, hiddenCount: 5)),
      );

      expect(find.bySemanticsLabel('Show 5 more people'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('shows 99+ once more than 99 members are hidden', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_button(hiddenCount: 120)));

      expect(find.text('99+'), findsOneWidget);
      expect(find.text('+120'), findsNothing);
    });

    testWidgets('keeps the full count in its screen-reader name above 99', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_button(hiddenCount: 120)));

      expect(find.bySemanticsLabel('Show 120 more people'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('shows +99 at exactly 99', (tester) async {
      await tester.pumpWidget(_host(_button(hiddenCount: 99)));

      expect(find.text('+99'), findsOneWidget);
      expect(find.text('99+'), findsNothing);
    });

    testWidgets('a given metrics replaces the side and the text style', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          StratumAvatarOverflowButton(
            hiddenCount: 3,
            metrics: StratumAvatarOverflowButtonMetrics.of(
              WidgetSize.large,
            ).copyWith(side: 40, textStyle: StratumTextStyle.body.s18.regular),
          ),
        ),
      );
      expect(tester.getSize(_box), const Size.square(40));
      expect(
        _textStyle(tester, '+3').fontSize,
        StratumTextStyle.body.s18.build(tester.element(_subject)).fontSize,
      );
    });

    testWidgets('a press action makes it a button named by its label', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      var pressed = 0;
      await tester.pumpWidget(
        _host(_button(label: 'Open the list', onPressed: () => pressed++)),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Open the list')),
        matchesSemantics(
          label: 'Open the list',
          isButton: true,
          isEnabled: true,
          isFocusable: true,
          hasEnabledState: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      await tester.tap(_box);
      expect(pressed, 1);
      handle.dispose();
    });

    for (final MapEntry(key: size, value: side) in _sides.entries) {
      if (side < 24) continue;
      testWidgets(
        'target size: the overflow button meets the minimum target at '
        'every size it is pressable: ${size.name}',
        (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(_host(_button(size: size, onPressed: () {})));

          await expectLater(
            tester,
            meetsGuideline(
              const MinimumTapTargetGuideline(size: Size(24, 24), link: ''),
            ),
          );
          expect(tester.getSize(_subject), Size.square(side));
          handle.dispose();
        },
      );

      testWidgets('the overflow button looks the same with and without a '
          'press action: ${size.name}', (tester) async {
        await tester.pumpWidget(_host(_button(size: size)));
        final resting = tester.getRect(_painted);
        final restingFills = _fills(tester);

        await tester.pumpWidget(_host(_button(size: size, onPressed: () {})));

        expect(tester.getRect(_painted), resting);
        expect(tester.getSize(_painted), Size.square(side));
        expect(tester.getRect(_subject), resting);
        expect(_fills(tester), restingFills);
      });
    }

    for (final MapEntry(key: size, value: side) in _sides.entries) {
      if (side >= 24) continue;
      testWidgets('a press action on a side under the minimum target fails '
          'a debug assertion naming onPressed: ${size.name}', (tester) async {
        await tester.pumpWidget(_host(_button(size: size, onPressed: () {})));

        expect(
          tester.takeException(),
          isA<AssertionError>().having(
            (error) => '${error.message}',
            'message',
            contains('onPressed'),
          ),
        );
      });
    }

    testWidgets('with no press action it reads as text and takes no focus', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_button(label: 'Open the list')));
      expect(
        tester.getSemantics(find.bySemanticsLabel('Open the list')),
        matchesSemantics(label: 'Open the list'),
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final focused = FocusManager.instance.primaryFocus?.context;
      expect(
        find
            .descendant(
              of: _subject,
              matching: find.byElementPredicate((e) => e == focused),
            )
            .evaluate(),
        isEmpty,
        reason: 'Tab never lands on the button',
      );
      handle.dispose();
    });

    testWidgets('screen reader: the overflow button with an onPressed reads as '
        'a button named by its label, else the built-in text', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_button(onPressed: () {})));
      expect(
        tester.getSemantics(find.bySemanticsLabel('Show 9 more people')),
        isSemantics(label: 'Show 9 more people', isButton: true),
      );

      await tester.pumpWidget(
        _host(_button(label: 'Open the list', onPressed: () {})),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Open the list')),
        isSemantics(label: 'Open the list', isButton: true),
      );
      expect(find.bySemanticsLabel('Show 9 more people'), findsNothing);
      handle.dispose();
    });

    testWidgets('screen reader: the overflow button with no onPressed reads as '
        'a text node with the same name and no button flag', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_button(size: WidgetSize.tiny)));
      expect(
        tester.getSemantics(find.bySemanticsLabel('Show 9 more people')),
        isSemantics(label: 'Show 9 more people', isButton: false),
      );

      await tester.pumpWidget(_host(_button(label: 'Open the list')));
      expect(
        tester.getSemantics(find.bySemanticsLabel('Open the list')),
        isSemantics(label: 'Open the list', isButton: false),
      );
      handle.dispose();
    });

    test('an empty label fails a debug assertion naming it', () {
      expect(
        () => _button(label: ''),
        throwsA(
          isA<AssertionError>().having(
            (error) => error.message,
            'message',
            startsWith('label'),
          ),
        ),
      );
    });

    testWidgets(
      'a disabled button takes no press or focus, reads as disabled, and '
      'keeps no hover overlay',
      (tester) async {
        final handle = tester.ensureSemantics();
        var pressed = 0;
        await tester.pumpWidget(
          _host(
            _button(
              label: 'Show 9 more people',
              onPressed: () => pressed++,
              disabled: true,
              state: FullWidgetState.hovered,
            ),
          ),
        );
        await tester.tap(_box, warnIfMissed: false);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump();
        expect(pressed, 0);
        expect(
          tester.getSemantics(find.bySemanticsLabel('Show 9 more people')),
          matchesSemantics(
            label: 'Show 9 more people',
            isButton: true,
            hasEnabledState: true,
            isEnabled: false,
          ),
        );
        final focused = FocusManager.instance.primaryFocus?.context;
        expect(
          find
              .descendant(
                of: _subject,
                matching: find.byElementPredicate((e) => e == focused),
              )
              .evaluate(),
          isEmpty,
          reason: 'the button takes no focus',
        );
        expect(_fills(tester), isNot(contains(_tokens.state.hover)));
        handle.dispose();
      },
    );

    testWidgets('mouse cursor: a mouse on the button shows the basic cursor on '
        'a native desktop, the forbidden cursor while disabled', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);

      await tester.pumpWidget(
        _host(withCursorSentinel(_button(onPressed: () {}))),
      );
      expect(
        await cursorAt(tester, tester.getCenter(_subject)),
        SystemMouseCursors.basic,
      );

      await tester.pumpWidget(
        _host(withCursorSentinel(_button(onPressed: () {}, disabled: true))),
      );
      await tester.pumpAndSettle();
      expect(
        await cursorAt(tester, tester.getCenter(_subject)),
        SystemMouseCursors.forbidden,
      );
    });
  });
}
