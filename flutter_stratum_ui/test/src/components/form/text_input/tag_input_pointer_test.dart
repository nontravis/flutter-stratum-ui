import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_input/stratum_text_input_left_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_input/stratum_text_input_right_item.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge_close_button.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/tag.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/tag_input.dart';
import 'package:flutter_stratum_ui/src/themes/config/animation_config.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';

Finder get _subject => find.byType(StratumTagInput);
Finder get _input =>
    find.descendant(of: _subject, matching: find.byType(EditableText));
Finder get _box =>
    find.descendant(of: _subject, matching: find.byType(ContainerLayout)).first;
Finder _removeOf(String label) => find.descendant(
  of: find.widgetWithText(StratumTag, label),
  matching: find.byType(StratumBadgeCloseButton),
);

final StratumColorBorderDefaultsTokens _borders =
    fakeTheme.color.border.defaults;

/// [child] under the app's default Tab keys and the platform's text editing
/// shortcuts, in a focused scope so the first Tab press reaches them.
Widget _host(Widget child, {StratumThemeData? theme}) => themedHost(
  theme: theme,
  Shortcuts(
    shortcuts: WidgetsApp.defaultShortcuts,
    child: Actions(
      actions: WidgetsApp.defaultActions,
      child: FocusScope(
        autofocus: true,
        child: DefaultTextEditingShortcuts(
          child: SizedBox(width: 320, child: child),
        ),
      ),
    ),
  ),
);

Widget _field({
  List<String> value = const ['alpha', 'beta'],
  FocusNode? focusNode,
  bool disabled = false,
  String? errorText,
  ValueChanged<List<String>>? onChanged,
}) => StratumTagInput(
  label: 'Emails',
  errorText: errorText,
  value: value,
  focusNode: focusNode,
  disabled: disabled,
  onChanged: onChanged ?? (_) {},
);

/// The color of the border the box paints this frame.
Color _paintedBorder(WidgetTester tester) {
  for (final box in tester.widgetList<DecoratedBox>(
    find.descendant(of: _box, matching: find.byType(DecoratedBox)),
  )) {
    final decoration = box.decoration;
    if (decoration is BoxDecoration && decoration.border is Border) {
      return (decoration.border! as Border).top.color;
    }
  }
  throw StateError('The box paints no border.');
}

/// The alpha of the focus ring the field paints, the last `drawDRRect` under
/// it.
double _ringAlpha(WidgetTester tester) {
  late double alpha;
  expect(
    tester.renderObject(
      find.descendant(of: _subject, matching: find.byType(DecoratedBox)).first,
    ),
    paints..everything((method, arguments) {
      if (method == #drawDRRect) {
        alpha = arguments.whereType<Paint>().single.color.a;
      }
      return true;
    }),
  );
  return alpha;
}

/// The fill the box paints this frame, the first unblurred rectangle its
/// fill layer draws.
Color _fill(WidgetTester tester) {
  late Color color;
  expect(
    tester.renderObject(
      find
          .descendant(
            of: _box,
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is DecoratedBox &&
                  widget.decoration is StyleDecoration,
            ),
          )
          .first,
    ),
    paints..something((method, arguments) {
      if (method != #drawRRect && method != #drawRect) return false;
      final paint = arguments.whereType<Paint>().single;
      if (paint.maskFilter != null) return false;
      color = paint.color;
      return true;
    }),
  );
  return color;
}

/// A mouse pointer placed over the box's padding, clear of every tag.
Future<TestGesture> _hover(WidgetTester tester) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: Offset.zero);
  addTearDown(mouse.removePointer);
  await mouse.moveTo(tester.getRect(_box).bottomRight - const Offset(3, 3));
  return mouse;
}

bool _isCaretShown(WidgetTester tester) =>
    tester.state<EditableTextState>(_input).renderEditable.hasFocus;

void main() {
  group('StratumTagInput pointer', () {
    testWidgets('hover draws the Figma hover border', (tester) async {
      await tester.pumpWidget(_host(_field()));
      expect(_paintedBorder(tester), isSameColorAs(_borders.normal));
      await _hover(tester);
      await tester.pumpAndSettle();
      expect(_paintedBorder(tester), isSameColorAs(_borders.hover));
    });

    for (final source in ['a click', 'a tap', 'Tab']) {
      testWidgets('keyboard and focus: focus by click, tap, or Tab draws the '
          'ring and caret: $source', (tester) async {
        final focusNode = FocusNode();
        addTearDown(focusNode.dispose);
        await tester.pumpWidget(_host(_field(focusNode: focusNode)));
        await tester.pumpAndSettle();
        final idle = _ringAlpha(tester);
        final at = tester.getRect(_box).bottomRight - const Offset(3, 3);
        switch (source) {
          case 'a click':
            await tester.tapAt(at, kind: PointerDeviceKind.mouse);
          case 'a tap':
            await tester.tapAt(at);
          default:
            await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        }
        await tester.pumpAndSettle();
        expect(focusNode.hasFocus, isTrue);
        expect(_isCaretShown(tester), isTrue);
        expect(_paintedBorder(tester), isSameColorAs(_borders.active));
        final focusedAlpha = _ringAlpha(tester);
        expect(focusedAlpha, greaterThan(idle));
        focusNode.unfocus();
        if (source == 'a click') {
          final mouse = await tester.createGesture(
            kind: PointerDeviceKind.mouse,
          );
          await mouse.moveTo(Offset.zero);
        }
        await tester.pumpAndSettle();
        expect(_ringAlpha(tester), lessThan(focusedAlpha));
        expect(_paintedBorder(tester), isNot(isSameColorAs(_borders.active)));
      });
    }

    testWidgets("state change runs the theme's fast duration on the sine "
        'curve', (tester) async {
      await tester.pumpWidget(
        _host(
          _field(),
          theme: motionTheme(standard: const StratumNamedCurve('linear')),
        ),
      );
      await _hover(tester);
      await tester.pump();
      await tester.pump(const Duration(microseconds: 19250));
      final t = Curves.easeInOutSine.transform(0.25);
      expect(
        _paintedBorder(tester),
        isSameColorAs(Color.lerp(_borders.normal, _borders.hover, t)!),
      );
      await tester.pump(const Duration(milliseconds: 58));
      expect(_paintedBorder(tester), isSameColorAs(_borders.hover));
      await tester.pumpAndSettle();
      final idleRing = _ringAlpha(tester);
      final focusNode = tester.state<EditableTextState>(_input).widget.focusNode
        ..requestFocus();
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(microseconds: 19250));
      final midRing = _ringAlpha(tester);
      await tester.pumpAndSettle();
      final focusedRing = _ringAlpha(tester);
      expect(midRing, closeTo(idleRing + (focusedRing - idleRing) * t, 0.002));
      focusNode.unfocus();
      await tester.pumpAndSettle();
      final colors = fakeTheme.color.background;
      final plain = _fill(tester);
      expect(plain, isSameColorAs(colors.control.inputOutlined));
      await tester.pumpWidget(
        _host(
          _field(errorText: 'Bad'),
          theme: motionTheme(standard: const StratumNamedCurve('linear')),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(microseconds: 19250));
      expect(
        _fill(tester),
        isSameColorAs(Color.lerp(plain, colors.subtle.negative, t)!),
      );
      await tester.pump(const Duration(milliseconds: 58));
      expect(_fill(tester), isSameColorAs(colors.subtle.negative));
    });

    for (final (source, app) in [('app', true), ('platform', false)]) {
      testWidgets('reduced motion: with $source reduced motion the border, '
          'fill, and ring jump', (tester) async {
        if (!app) {
          tester.platformDispatcher.accessibilityFeaturesTestValue =
              const FakeAccessibilityFeatures(reduceMotion: true);
          addTearDown(
            tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
          );
        }
        final focusNode = FocusNode();
        addTearDown(focusNode.dispose);
        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(disableAnimations: app),
            child: _host(_field(focusNode: focusNode)),
          ),
        );
        await tester.pumpAndSettle();
        final idle = _ringAlpha(tester);
        await _hover(tester);
        await tester.pump();
        expect(_paintedBorder(tester), isSameColorAs(_borders.hover));
        focusNode.requestFocus();
        await tester.pump();
        await tester.pump();
        expect(_paintedBorder(tester), isSameColorAs(_borders.active));
        expect(_ringAlpha(tester), greaterThan(idle));
      });
    }

    testWidgets('tags appear and leave with no transition', (tester) async {
      await tester.pumpWidget(_host(_field(value: const ['alpha'])));
      await tester.pumpWidget(_host(_field(value: const ['alpha', 'beta'])));
      await tester.pump();
      final beta = find.widgetWithText(StratumTag, 'beta');
      expect(beta, findsOneWidget);
      var opacity = 1.0;
      for (final element
          in find
              .ancestor(of: beta, matching: find.byType(FadeTransition))
              .evaluate()) {
        opacity *= (element.widget as FadeTransition).opacity.value;
      }
      expect(opacity, 1);
      expect(
        find.ancestor(
          of: beta,
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is ScaleTransition ||
                widget is SizeTransition ||
                widget is AnimatedSize ||
                widget is AnimatedSwitcher,
          ),
        ),
        findsNothing,
      );
      await tester.pumpWidget(_host(_field(value: const ['alpha'])));
      await tester.pump();
      expect(find.widgetWithText(StratumTag, 'beta'), findsNothing);
    });

    testWidgets(
      'mouse cursor: the pointer shows the text cursor over the box and a tag '
      'body, and the tap-surface cursor over a remove button and an item '
      'button',
      (tester) async {
        Widget host(Widget child) => _host(withCursorSentinel(child));
        final plain = await plainInkWellCursor(tester, host);
        await tester.pumpWidget(host(_field()));
        final box = tester.getRect(_box);
        final spots = {
          'top-left padding': box.topLeft + const Offset(3, 3),
          'bottom-right padding': box.bottomRight - const Offset(3, 3),
          'tag body': tester.getCenter(find.text('alpha')),
          'input': tester.getCenter(_input),
        };
        for (final MapEntry(:key, :value) in spots.entries) {
          expect(
            await cursorAt(tester, value),
            SystemMouseCursors.text,
            reason: key,
          );
        }
        expect(
          await cursorAt(tester, tester.getCenter(_removeOf('beta'))),
          plain,
        );
        await tester.pumpWidget(
          host(
            StratumTagInput(
              label: 'Emails',
              value: const ['alpha'],
              leftItem: StratumTextInputLeftItem.icon(
                icon: Icons.search,
                semanticLabel: 'Search',
                onPressed: () {},
              ),
              rightItem: StratumTextInputRightItem.button(
                label: 'Add',
                onPressed: () {},
              ),
              onChanged: (_) {},
            ),
          ),
        );
        for (final button in [
          find.byIcon(Icons.search),
          find.byType(StratumButton),
        ]) {
          expect(
            await cursorAt(tester, tester.getCenter(button)),
            plain,
            reason: '$button',
          );
        }
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.macOS,
        TargetPlatform.android,
      }),
    );

    testWidgets('pointer and drag: a tap in the box outside a remove button '
        'focuses the input', (tester) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(_host(_field(focusNode: focusNode)));
      await tester.tap(find.text('alpha'));
      await tester.pumpAndSettle();
      expect(focusNode.hasFocus, isTrue);
      focusNode.unfocus();
      await tester.pumpAndSettle();
      await tester.tapAt(tester.getRect(_box).topLeft + const Offset(3, 3));
      await tester.pumpAndSettle();
      expect(focusNode.hasFocus, isTrue);
    });

    testWidgets(
      'pointer and drag: a tap on a remove button removes its tag and '
      'moves no focus',
      (tester) async {
        final focusNode = FocusNode();
        addTearDown(focusNode.dispose);
        final calls = <List<String>>[];
        await tester.pumpWidget(
          _host(_field(focusNode: focusNode, onChanged: calls.add)),
        );
        await tester.tap(_removeOf('alpha'));
        await tester.pumpAndSettle();
        expect(calls, [
          ['beta'],
        ]);
        expect(focusNode.hasFocus, isFalse);
      },
    );
  });
}
