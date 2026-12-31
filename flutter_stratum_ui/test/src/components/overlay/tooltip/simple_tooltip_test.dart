import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart' show RenderParagraph, RendererBinding;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_setup.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_shortcut_hint_visibility.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut_group.dart';
import 'package:flutter_stratum_ui/src/components/overlay/overlay_bubble_border.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/simple_tooltip.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/cursor_probe.dart'
    show sentinelCursor, withCursorSentinel;
import '../../common/fakes/fake_stratum_theme.dart';

const _text = 'Open the menu';
const _minContrast = 4.5;
const _scanStep = 0.25;
const _tailWidth = 10.0;
const _tailHeight = 5.0;

Finder get _subject => find.byType(StratumSimpleTooltip);

Finder get _shape => find.descendant(
  of: _subject,
  matching: find.byWidgetPredicate(
    (widget) => widget is DecoratedBox && widget.decoration is ShapeDecoration,
  ),
);

Finder get _paragraph =>
    find.descendant(of: _subject, matching: find.text(_text));

Finder get _shortcut =>
    find.descendant(of: _subject, matching: find.byType(StratumShortcutGroup));

Widget _widget({
  String? text = _text,
  StratumKeyboardShortcut? shortcut,
  StratumOverlaySide? tailSide,
  double tailOffset = 0.5,
  ThemeMode? themeMode,
}) => StratumSimpleTooltip(
  text: text,
  shortcut: shortcut,
  tailSide: tailSide,
  tailOffset: tailOffset,
  themeMode: themeMode,
);

/// An open-the-menu shortcut that counts its runs in [runs].
StratumKeyboardShortcut _open({List<int>? runs, bool disabled = false}) =>
    StratumKeyboardShortcut(
      id: 'open',
      keys: const [StratumKey.primary(), StratumKey.character('D')],
      disabled: disabled,
      onInvoked: () => runs?.add(1),
    );

/// [child] under a scope declaring [declared], with the caps shown as
/// [visibility] says.
Widget _declared(
  Widget child, {
  List<StratumKeyboardShortcut>? declared,
  StratumShortcutHintVisibility visibility = .always,
}) => ShortcutSetup(
  overrides: const {},
  hintVisibility: visibility,
  child: StratumShortcutScope(shortcuts: declared ?? [_open()], child: child),
);

/// [child] under the package default themes, in [mode] and [direction].
Widget _themeHost(
  Widget child, {
  ThemeMode mode = ThemeMode.light,
  TextDirection direction = TextDirection.ltr,
  StratumHighContrastMode highContrast = StratumHighContrastMode.off,
  StratumShortcutHintVisibility visibility = .always,
  List<StratumKeyboardShortcut>? declared,
}) => StratumThemeApplication(
  themes: defaultThemeSet,
  themeMode: mode,
  highContrast: highContrast,
  child: Directionality(
    textDirection: direction,
    child: Center(
      child: _declared(child, declared: declared, visibility: visibility),
    ),
  ),
);

/// [child] on the page background of [theme], so text contrast reads
/// against the surface an app paints behind the bubble.
Widget _pageHost(Widget child, StratumThemeData theme) => themedHost(
  _declared(
    ColoredBox(color: theme.color.background.defaults.normal, child: child),
  ),
  theme: theme,
);

/// Whether the bubble painted a path that [test] accepts.
PaintPattern _paintsPath(bool Function(Paint paint) test) =>
    paints..something((method, arguments) {
      if (method != #drawPath) return false;
      return test(arguments.whereType<Paint>().single);
    });

ShapeDecoration _decoration(WidgetTester tester) =>
    tester.widget<DecoratedBox>(_shape).decoration as ShapeDecoration;

OverlayBubbleBorder _border(WidgetTester tester) =>
    _decoration(tester).shape as OverlayBubbleBorder;

StratumTheme _theme(WidgetTester tester) =>
    StratumTheme.of(tester.element(_subject));

/// The contrast ratio of the text the bubble draws against the fill it draws
/// behind it, read from the painted widgets: the bubble is hidden from
/// semantics, so no guideline reads it.
double _bubbleContrast(WidgetTester tester) {
  final page = _theme(tester).color.background.defaults.normal;
  final fill = Color.alphaBlend(_decoration(tester).color!, page);
  final text = Color.alphaBlend(
    tester.widget<Text>(_paragraph).style!.color!,
    fill,
  );
  final lighter = text.computeLuminance() > fill.computeLuminance()
      ? text
      : fill;
  final darker = identical(lighter, text) ? fill : text;
  return (lighter.computeLuminance() + 0.05) /
      (darker.computeLuminance() + 0.05);
}

Path _outline(WidgetTester tester, TextDirection direction) => _border(tester)
    .getOuterPath(
      Offset.zero & tester.getSize(_subject),
      textDirection: direction,
    );

/// The centre, along the edge, of the tail that [path] draws on the physical
/// [edge] of a box of [size], read at half the tail's height from the edge;
/// null when no tail-sized run of the path lies there.
double? _tailCentre(Path path, Size size, AxisDirection edge) {
  const depth = _tailHeight / 2;
  final horizontal = edge == AxisDirection.up || edge == AxisDirection.down;
  final length = horizontal ? size.width : size.height;
  final hits = <double>[];
  for (var along = 0.0; along <= length; along += _scanStep) {
    final point = switch (edge) {
      AxisDirection.up => Offset(along, depth),
      AxisDirection.down => Offset(along, size.height - depth),
      AxisDirection.left => Offset(depth, along),
      AxisDirection.right => Offset(size.width - depth, along),
    };
    if (path.contains(point)) hits.add(along);
  }
  if (hits.isEmpty) return null;
  // A run wider than the tail is the bubble's body, not a tail.
  if (hits.last - hits.first > _tailWidth) return null;
  return (hits.first + hits.last) / 2;
}

AxisDirection _physicalEdge(StratumOverlaySide side, TextDirection direction) {
  final rtl = direction == TextDirection.rtl;
  return switch (side) {
    StratumOverlaySide.top => AxisDirection.up,
    StratumOverlaySide.bottom => AxisDirection.down,
    StratumOverlaySide.start => rtl ? AxisDirection.right : AxisDirection.left,
    StratumOverlaySide.end => rtl ? AxisDirection.left : AxisDirection.right,
  };
}

void main() {
  group('StratumSimpleTooltip', () {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets('draws the bubble fill, stroke, radius, padding, gap, '
          'shadow, and text style from the ${mode.name} theme', (tester) async {
        await tester.pumpWidget(
          _themeHost(_widget(shortcut: _open()), mode: mode),
        );
        final theme = _theme(tester);
        final decoration = _decoration(tester);
        final border = _border(tester);
        expect(
          decoration.color,
          isSameColorAs(theme.color.background.control.tooltip),
        );
        expect(
          border.side.color,
          isSameColorAs(
            theme.color.border.defaults.normal.withValues(alpha: 0.1),
          ),
        );
        expect(border.radius, BorderRadius.circular(theme.radius.sm));
        expect(decoration.shadows, theme.shadow.level3);
        expect(
          tester.renderObject(_shape),
          _paintsPath(
            (paint) =>
                paint.style == PaintingStyle.fill &&
                paint.color.toARGB32() ==
                    theme.color.background.control.tooltip.toARGB32(),
          ),
        );

        final bubble = tester.getRect(_subject);
        final text = tester.getRect(_paragraph);
        final shortcut = tester.getRect(_shortcut);
        expect(text.left - bubble.left, theme.space.xs2);
        expect(bubble.right - shortcut.right, theme.space.xs2);
        expect(shortcut.left - text.right, theme.space.xs2);
        expect(text.top - bubble.top, greaterThanOrEqualTo(theme.space.xs4));

        final style = tester.widget<Text>(_paragraph).style!;
        final expected = StratumTextStyle.body.s12.medium.colorPrimaryOnColor
            .build(tester.element(_subject));
        expect(style.fontSize, expected.fontSize);
        expect(style.fontWeight, expected.fontWeight);
        expect(style.fontFamily, expected.fontFamily);
        expect(style.color, isSameColorAs(expected.color!));
      });
    }

    testWidgets('no shortcut draws no group and no gap', (tester) async {
      await tester.pumpWidget(_themeHost(_widget()));
      expect(_shortcut, findsNothing);
      final bare = tester.getSize(_subject);
      await tester.pumpWidget(_themeHost(_widget(shortcut: _open())));
      expect(_shortcut, findsOneWidget);
      expect(tester.getSize(_subject).width, greaterThan(bare.width));
    });

    for (final (platform, name, key) in [
      (TargetPlatform.macOS, 'command', const StratumKey.command()),
      (TargetPlatform.linux, 'control', const StratumKey.control()),
    ]) {
      testWidgets('a primary shortcut draws $name on ${platform.name} in the '
          'on-color look', (tester) async {
        debugDefaultTargetPlatformOverride = platform;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        await tester.pumpWidget(_themeHost(_widget(shortcut: _open())));
        final group = tester.widget<StratumShortcutGroup>(_shortcut);
        expect(group.onColor, isTrue);
        expect(group.keys, [key, const StratumKey.character('D')]);
      });
    }

    testWidgets('hint visibility never draws no group and keeps the text '
        'padding of a bubble with no shortcut', (tester) async {
      await tester.pumpWidget(_themeHost(_widget()));
      final bare = tester.getSize(_subject);
      await tester.pumpWidget(
        _themeHost(
          _widget(shortcut: _open()),
          visibility: StratumShortcutHintVisibility.never,
        ),
      );
      expect(_shortcut, findsNothing);
      expect(tester.getSize(_subject), bare);
      final theme = _theme(tester);
      expect(
        tester.getRect(_subject).right - tester.getRect(_paragraph).right,
        theme.space.xs2,
      );
    });

    testWidgets('a disabled shortcut draws its caps in the disabled look', (
      tester,
    ) async {
      await tester.pumpWidget(_themeHost(_widget(shortcut: _open())));
      expect(StratumDisabled.fadesOf(tester.element(_shortcut)), isFalse);
      await tester.pumpWidget(
        _themeHost(
          _widget(shortcut: _open(disabled: true)),
          declared: [_open(disabled: true)],
        ),
      );
      expect(StratumDisabled.fadesOf(tester.element(_shortcut)), isTrue);
    });

    testWidgets('a tap on the bubble or its caps runs nothing', (tester) async {
      final runs = <int>[];
      await tester.pumpWidget(
        _themeHost(
          _widget(shortcut: _open(runs: runs)),
          declared: [_open(runs: runs)],
        ),
      );
      await tester.tap(_paragraph);
      await tester.tap(_shortcut);
      await tester.pump();
      expect(runs, isEmpty);
    });

    for (final side in StratumOverlaySide.values) {
      for (final direction in TextDirection.values) {
        testWidgets(
          'draws the tail on the ${side.name} side under ${direction.name}',
          (tester) async {
            await tester.pumpWidget(
              _themeHost(
                _widget(tailSide: side, tailOffset: 0.25),
                direction: direction,
              ),
            );
            final size = tester.getSize(_subject);
            final path = _outline(tester, direction);
            final edge = _physicalEdge(side, direction);
            expect(_tailCentre(path, size, edge), isNotNull);
            for (final other in AxisDirection.values.where(
              (each) => each != edge,
            )) {
              expect(_tailCentre(path, size, other), isNull);
            }
          },
        );
      }
    }

    for (final direction in TextDirection.values) {
      testWidgets('puts the top tail at its offset from the visual left under '
          '${direction.name}', (tester) async {
        await tester.pumpWidget(
          _themeHost(
            _widget(tailSide: StratumOverlaySide.top, tailOffset: 0.75),
            direction: direction,
          ),
        );
        final size = tester.getSize(_subject);
        expect(
          _tailCentre(_outline(tester, direction), size, AxisDirection.up),
          closeTo(size.width * 0.75, 0.5),
        );
      });
    }

    testWidgets('draws the tail 5 px out of the body and 10 px wide at its '
        'base', (tester) async {
      await tester.pumpWidget(_themeHost(_widget()));
      final bare = tester.getSize(_subject);
      await tester.pumpWidget(
        _themeHost(_widget(tailSide: StratumOverlaySide.bottom)),
      );
      final size = tester.getSize(_subject);
      expect(size.height, bare.height + _tailHeight);
      expect(size.width, bare.width);
      final path = _outline(tester, TextDirection.ltr);
      final row = size.height - _tailHeight + 0.25;
      final hits = [
        for (var x = 0.0; x <= size.width; x += _scanStep)
          if (path.contains(Offset(x, row))) x,
      ];
      expect(hits.last - hits.first, closeTo(_tailWidth, 1));
    });

    testWidgets('builds nothing for null or empty text', (tester) async {
      for (final text in <String?>[null, '']) {
        await tester.pumpWidget(
          _themeHost(_widget(text: text, shortcut: _open())),
        );
        expect(tester.getSize(_subject), Size.zero, reason: '"$text"');
        expect(
          tester.allRenderObjects.whereType<RenderParagraph>(),
          isEmpty,
          reason: '"$text"',
        );
      }
    });
  });

  group('StratumSimpleTooltip wrapping', () {
    const longText =
        'A longer hint that names the control, says what it does, and keeps '
        'going well past one line of text';
    const maxWidth = 240.0;

    Widget hosted(String text, {BoxConstraints? around}) => _themeHost(
      ConstrainedBox(
        constraints: around ?? const BoxConstraints(),
        child: StratumSimpleTooltip(text: text),
      ),
    );

    // Guard, not RED: a short text already hugs before the cap exists.
    testWidgets('a short text hugs its width', (tester) async {
      await tester.pumpWidget(hosted(_text));
      expect(tester.getSize(_subject).width, lessThan(maxWidth));
      expect(tester.getSize(_paragraph).height, lessThan(20));
    });

    testWidgets('a long text stops at the cap and wraps onto more lines', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(hosted(longText));
      expect(tester.getSize(_subject).width, maxWidth);
      expect(tester.getSize(_subject).height, greaterThan(40));
    });

    testWidgets('the screen cap wins on a narrow screen', (tester) async {
      await tester.pumpWidget(
        hosted(longText, around: const BoxConstraints(maxWidth: 160)),
      );
      expect(tester.getSize(_subject).width, lessThanOrEqualTo(160));
      expect(tester.takeException(), isNull);
    });

    testWidgets('a text taller than the open side caps and scrolls', (
      tester,
    ) async {
      final text = List.filled(12, longText).join(' ');
      await tester.pumpWidget(
        hosted(text, around: const BoxConstraints(maxHeight: 80)),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(_subject).height, lessThanOrEqualTo(80));
      final scrollable = find.descendant(
        of: _subject,
        matching: find.byType(Scrollable),
      );
      expect(scrollable, findsOneWidget);
      final position = tester.state<ScrollableState>(scrollable).position;
      expect(position.maxScrollExtent, greaterThan(0));
    });

    for (final long in [false, true]) {
      testWidgets(
        'on desktop, Tab from the trigger never lands focus in the bubble with '
        'a ${long ? 'long' : 'short'} text',
        (tester) async {
          debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
          addTearDown(() => debugDefaultTargetPlatformOverride = null);
          final text = long ? List.filled(12, longText).join(' ') : _text;
          await tester.pumpWidget(
            _themeHost(
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Focus(autofocus: true, child: SizedBox(width: 20)),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 80),
                    child: StratumSimpleTooltip(text: text),
                  ),
                ],
              ),
            ),
          );
          await tester.pump();
          for (var i = 0; i < 3; i++) {
            await tester.sendKeyEvent(LogicalKeyboardKey.tab);
            await tester.pump();
            final focused = FocusManager.instance.primaryFocus?.context;
            if (focused == null) continue;
            expect(
              find.descendant(
                of: _subject,
                matching: find.byElementPredicate((e) => e == focused),
              ),
              findsNothing,
            );
          }
          expect(
            FocusManager.instance.rootScope.traversalDescendants.where(
              (node) =>
                  node.context != null &&
                  find
                      .descendant(
                        of: _subject,
                        matching: find.byElementPredicate(
                          (e) => e == node.context,
                        ),
                      )
                      .evaluate()
                      .isNotEmpty,
            ),
            isEmpty,
          );
        },
      );
    }

    testWidgets('an over-tall text still scrolls by a pointer drag', (
      tester,
    ) async {
      final text = List.filled(12, longText).join(' ');
      await tester.pumpWidget(
        hosted(text, around: const BoxConstraints(maxHeight: 80)),
      );
      final scrollable = find.descendant(
        of: _subject,
        matching: find.byType(Scrollable),
      );
      await tester.drag(scrollable, const Offset(0, -40));
      await tester.pump();
      expect(tester.state<ScrollableState>(scrollable).position.pixels, 40);
    });
  });

  // The bubble moves and resizes nothing itself and takes no gesture of its
  // own, and it has no custom style, so the reduced motion, pointer and drag,
  // and custom style rows have no test.
  group('StratumSimpleTooltip accessibility gate', () {
    testWidgets(
      'contrast and labels: text contrast and labeled tap targets pass',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _pageHost(_widget(shortcut: _open()), defaultThemeSet.light),
        );
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        expect(_bubbleContrast(tester), greaterThanOrEqualTo(_minContrast));
        handle.dispose();
      },
    );

    testWidgets('keyboard and focus: the bubble adds no focus node', (
      tester,
    ) async {
      await tester.pumpWidget(_themeHost(_widget(shortcut: _open())));
      expect(
        FocusManager.instance.rootScope.traversalDescendants.where(
          (node) => node is! FocusScopeNode,
        ),
        isEmpty,
      );
    });

    testWidgets(
      'text scale: twice the text size shows no overflow and grows the bubble',
      (tester) async {
        Widget host(double scale) => MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(scale)),
          child: _themeHost(
            const SizedBox(
              width: 140,
              child: StratumSimpleTooltip(
                text: 'A long hint that wraps at a larger text scale',
              ),
            ),
          ),
        );
        await tester.pumpWidget(host(1));
        final normal = tester.getSize(_subject).height;
        await tester.pumpWidget(host(2));
        expect(tester.takeException(), isNull);
        expect(tester.getSize(_subject).height, greaterThan(normal));
        expect(tester.getSize(_subject).width, lessThanOrEqualTo(140));
      },
    );

    testWidgets('target size: the bubble adds no tap target', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_themeHost(_widget(shortcut: _open())));
      expect(
        find.descendant(of: _subject, matching: find.byType(GestureDetector)),
        findsNothing,
      );
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      handle.dispose();
    });

    testWidgets(
      'screen reader: the bubble subtree owns no node for the text or the '
      'keys',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _themeHost(
            _widget(tailSide: StratumOverlaySide.bottom, shortcut: _open()),
          ),
        );
        expect(find.bySemanticsLabel(_text), findsNothing);
        expect(find.bySemanticsLabel('Command'), findsNothing);
        expect(find.bySemanticsLabel('Control'), findsNothing);
        expect(
          find.descendant(
            of: _subject,
            matching: find.byType(ExcludeSemantics),
          ),
          findsWidgets,
        );
        handle.dispose();
      },
    );

    testWidgets(
      'contrast in every theme: text contrast passes in every bundled theme',
      (tester) async {
        final handle = tester.ensureSemantics();
        final themes = [
          defaultThemeSet.light,
          defaultThemeSet.dark,
          defaultThemeSet.highContrastLight,
          defaultThemeSet.highContrastDark,
        ].nonNulls;
        for (final theme in themes) {
          await tester.pumpWidget(_pageHost(_widget(), theme));
          await tester.pumpAndSettle();
          await expectLater(tester, meetsGuideline(textContrastGuideline));
          expect(_bubbleContrast(tester), greaterThanOrEqualTo(_minContrast));
        }
        handle.dispose();
      },
    );

    testWidgets(
      'color-only meaning: the bubble outline shows as a drawn stroke under '
      'high contrast',
      (tester) async {
        await tester.pumpWidget(
          _themeHost(
            _widget(tailSide: StratumOverlaySide.bottom),
            highContrast: StratumHighContrastMode.on,
          ),
        );
        final side = _border(tester).side;
        expect(side.width, greaterThan(0));
        expect(side.color.a, greaterThan(0));
        expect(
          tester.renderObject(_shape),
          _paintsPath(
            (paint) =>
                paint.style == PaintingStyle.stroke &&
                paint.color.toARGB32() == side.color.toARGB32(),
          ),
        );
      },
    );

    testWidgets('mouse cursor: no cursor of its own shows over the bubble', (
      tester,
    ) async {
      await tester.pumpWidget(_themeHost(withCursorSentinel(_widget())));
      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(gesture.removePointer);
      await gesture.addPointer(location: tester.getCenter(_subject));
      await tester.pump();
      expect(
        RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
        sentinelCursor,
      );
    });

    testWidgets('theme look: the stroke follows the theme', (tester) async {
      await tester.pumpWidget(_themeHost(_widget()));
      final light = _border(tester).side.color;
      await tester.pumpWidget(_themeHost(_widget(), mode: ThemeMode.dark));
      expect(_border(tester).side.color, isNot(isSameColorAs(light)));
    });

    for (final disabled in [false, true]) {
      testWidgets(
        disabled
            ? 'the dimmed caps of an off shortcut do not sink'
            : 'the caps sink while their keys are down',
        (tester) async {
          final shortcut = _open(disabled: disabled);
          await tester.pumpWidget(
            _themeHost(_widget(shortcut: shortcut), declared: [shortcut]),
          );
          await tester.pumpAndSettle();
          final glyph = find.descendant(
            of: _shortcut,
            matching: find.text('D'),
          );
          final rest = tester.getTopLeft(glyph).dy;

          await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
          await tester.sendKeyDownEvent(LogicalKeyboardKey.keyD);
          await tester.pumpAndSettle();

          expect(
            tester.getTopLeft(glyph).dy,
            disabled ? rest : greaterThan(rest),
          );
          await tester.sendKeyUpEvent(LogicalKeyboardKey.keyD);
          await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
        },
      );
    }
  });

  testWidgets('shortcut press: a bubble whose caps are hidden draws the same', (
    tester,
  ) async {
    final runs = <int>[];
    final shortcut = _open(runs: runs);
    await tester.pumpWidget(
      _themeHost(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Focus(autofocus: true, child: SizedBox.square(dimension: 10)),
            _widget(shortcut: shortcut),
          ],
        ),
        declared: [shortcut],
        visibility: StratumShortcutHintVisibility.never,
      ),
    );
    await tester.pumpAndSettle();
    final decoration = _decoration(tester);
    final bounds = tester.getRect(_subject);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyD);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pump();

    expect(runs, hasLength(1));
    expect(_decoration(tester), decoration);
    expect(tester.getRect(_subject), bounds);
    await tester.pump(const Duration(milliseconds: 100));
  });
}
