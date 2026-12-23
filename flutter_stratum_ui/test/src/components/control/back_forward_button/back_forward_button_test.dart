import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart' show RenderAnimatedOpacity;
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart';
import 'package:flutter_stratum_ui/src/components/common/button_bar_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/hit_only_region.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/target_split_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/tooltip_trigger.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/control/back_forward_button/back_forward_button.dart';
import 'package:flutter_stratum_ui/src/components/control/button_space.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button_frame.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/simple_tooltip.dart';
import 'package:flutter_stratum_ui/src/themes/config/by_window_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/assertion_matchers.dart';
import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';
import '../tooltip_test_helpers.dart';

const _previousLabel = 'Previous month';
const _nextLabel = 'Next month';

const List<StratumButtonStyle> _styles = [
  StratumButtonStyle.ghost,
  StratumButtonStyle.outline,
  StratumButtonStyle.shaded,
];

const List<StratumButtonStyle> _undrawnStyles = [
  StratumButtonStyle.filledBrand,
  StratumButtonStyle.filled,
  StratumButtonStyle.destructive,
];

/// The two parts by index: 0 previous, 1 next.
const List<int> _parts = [0, 1];

Finder get _subject => find.byType(StratumBackForwardButton);
Finder get _frames => find.byType(IconButtonFrame);
Finder _part(int index) => _frames.at(index);
Finder _glyph(int index) =>
    find.descendant(of: _part(index), matching: find.byType(Icon));

Widget _widget({
  String previousSemanticLabel = _previousLabel,
  String nextSemanticLabel = _nextLabel,
  StratumButtonStyle style = StratumButtonStyle.ghost,
  double? customSize,
  FullWidgetState state = FullWidgetState.normal,
  bool disabled = false,
  VoidCallback? onPreviousPressed,
  VoidCallback? onNextPressed,
  bool previousBlocked = false,
  bool nextBlocked = false,
  String? previousTooltip,
  String? nextTooltip,
  StratumIconButtonCustomStyle? customStyle,
  ThemeMode? themeMode,
  StratumIconButtonMetrics? metrics,
}) => StratumBackForwardButton(
  previousSemanticLabel: previousSemanticLabel,
  nextSemanticLabel: nextSemanticLabel,
  style: style,
  customSize: customSize,
  state: state,
  disabled: disabled,
  themeMode: themeMode,
  onPreviousPressed: previousBlocked ? null : (onPreviousPressed ?? () {}),
  onNextPressed: nextBlocked ? null : (onNextPressed ?? () {}),
  previousTooltip: previousTooltip,
  nextTooltip: nextTooltip,
  customStyle: customStyle,
  metrics: metrics,
);

/// [child] on the page background of [theme], else [fakeTheme]: contrast
/// reads against the surface an app paints behind the widget.
Widget _pageHost(Widget child, {StratumThemeData? theme}) {
  final data = theme ?? fakeTheme;
  return themedHost(
    ColoredBox(color: data.color.background.defaults.normal, child: child),
    theme: data,
  );
}

/// [child] under the app's default Tab and activation keys, in a focused
/// scope so the first Tab press reaches the keys.
Widget _keyboardHost(
  Widget child, {
  TextDirection textDirection = TextDirection.ltr,
}) => themedHost(
  Shortcuts(
    shortcuts: WidgetsApp.defaultShortcuts,
    child: Actions(
      actions: WidgetsApp.defaultActions,
      child: FocusScope(autofocus: true, child: child),
    ),
  ),
  textDirection: textDirection,
);

/// [child] under the package default's high-contrast light theme.
Widget _highContrastHost(Widget child) => StratumThemeApplication(
  themes: defaultThemeSet,
  themeMode: ThemeMode.light,
  highContrast: StratumHighContrastMode.on,
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: Center(child: child),
  ),
);

/// Runs [body] with [defaultTargetPlatform] overridden to [platform],
/// restored before this returns.
Future<void> _withTargetPlatform(
  TargetPlatform platform,
  Future<void> Function() body,
) async {
  debugDefaultTargetPlatformOverride = platform;
  try {
    await body();
  } finally {
    debugDefaultTargetPlatformOverride = null;
  }
}

Iterable<DecoratedBox> _boxes(WidgetTester tester, int part) =>
    tester.widgetList<DecoratedBox>(
      find.descendant(of: _part(part), matching: find.byType(DecoratedBox)),
    );

/// The fills [part] paints behind its glyph, outermost first.
List<Color> _fills(WidgetTester tester, int part) => [
  for (final box in _boxes(tester, part))
    if (box.decoration case StyleDecoration(:final color?)) color,
];

/// The color of the border [part] paints, or null with no border.
Color? _borderColor(WidgetTester tester, int part) {
  for (final box in _boxes(tester, part)) {
    if (box.decoration case BoxDecoration(:final border?)) {
      return (border as Border).top.color;
    }
  }
  return null;
}

/// The drop layers [part] paints, empty with none.
List<BoxShadow> _bevel(WidgetTester tester, int part) => [
  for (final box in _boxes(tester, part))
    if (box.decoration case StyleDecoration(:final dropShadow?)) ...dropShadow,
];

/// The corners [part] paints, as physical corners under [direction].
BorderRadius _corners(
  WidgetTester tester,
  int part, {
  TextDirection direction = TextDirection.ltr,
}) {
  for (final box in _boxes(tester, part)) {
    if (box.decoration case StyleDecoration(:final borderRadius?)) {
      return borderRadius.resolve(direction);
    }
  }
  throw StateError('part $part paints no corners');
}

Color _glyphColor(WidgetTester tester, int part) =>
    tester.widget<Icon>(_glyph(part)).color!;

/// The opacity [part] draws its glyph at: the fades above it, multiplied.
double _opacityOf(WidgetTester tester, int part) => [
  for (final fade in tester.widgetList<AnimatedOpacity>(
    find.ancestor(of: _glyph(part), matching: find.byType(AnimatedOpacity)),
  ))
    fade.opacity,
].fold(1.0, (product, opacity) => product * opacity);

/// The color of the ring the tap surface of [part] paints, the last
/// `drawDRRect` under it.
Color _ringColor(WidgetTester tester, int part) {
  late Color color;
  expect(
    tester.renderObject(
      find.descendant(
        of: _part(part),
        matching: find.byType(StratumFocusBorder),
      ),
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

/// Every node of the semantics tree, parents first.
List<SemanticsNode> _semanticsNodes(WidgetTester tester) {
  final found = <SemanticsNode>[];
  void visit(SemanticsNode node) {
    found.add(node);
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  visit(
    tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!,
  );
  return found;
}

/// The button nodes a screen reader meets: those not merged into a parent.
Iterable<SemanticsNode> _buttonNodes(WidgetTester tester) =>
    _semanticsNodes(tester).where(
      (node) =>
          !node.isMergedIntoParent &&
          node.getSemanticsData().flagsCollection.isButton,
    );

/// The idle fill, border, and glyph colors [style] draws in [theme].
({Color? fill, Color? border, Color glyph}) _idle(
  StratumButtonStyle style,
  StratumThemeData theme,
) {
  final color = theme.color;
  final pale = color.icon.defaults.secondary;
  return switch (style) {
    StratumButtonStyle.ghost => (fill: null, border: null, glyph: pale),
    StratumButtonStyle.outline => (
      fill: color.background.control.input,
      border: color.border.defaults.normal,
      glyph: pale,
    ),
    StratumButtonStyle.shaded => (
      fill: color.button.shaded.normal,
      border: color.border.control.shaded,
      glyph: pale,
    ),
    _ => throw ArgumentError.value(style, 'style', 'is not drawn'),
  };
}

/// The glyph, hover and press tiers, and hover bevel [style] draws hovered
/// and pressed in [theme].
({Color glyph, Color hover, Color press, List<BoxShadow> bevel}) _active(
  StratumButtonStyle style,
  StratumThemeData theme,
) {
  final state = theme.color.state;
  final shadow = theme.shadow;
  final dark = theme.color.icon.defaults.primary;
  return switch (style) {
    StratumButtonStyle.ghost => (
      glyph: dark,
      hover: state.hoverLight,
      press: state.pressLight,
      bevel: const <BoxShadow>[],
    ),
    StratumButtonStyle.outline || StratumButtonStyle.shaded => (
      glyph: dark,
      hover: state.hoverLight,
      press: state.pressLight,
      bevel: shadow.hoverLight,
    ),
    _ => throw ArgumentError.value(style, 'style', 'is not drawn'),
  };
}

double _luminanceRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final lighter = la > lb ? la : lb;
  final darker = la > lb ? lb : la;
  return (lighter + 0.05) / (darker + 0.05);
}

/// [tier] laid over [idle], or alone over no fill.
Color _laid(Color tier, Color? idle) =>
    idle == null ? tier : Color.alphaBlend(tier, idle);

Future<TestGesture> _hover(WidgetTester tester, int part) async {
  final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await gesture.addPointer(location: Offset.zero);
  addTearDown(gesture.removePointer);
  await gesture.moveTo(tester.getCenter(_part(part)));
  return gesture;
}

/// The point [dx] logical px from the left edge of [part]'s drawn box, at its
/// vertical center.
Offset _insideLeft(WidgetTester tester, int part, double dx) {
  final rect = tester.getRect(_part(part));
  return Offset(rect.left + dx, rect.center.dy);
}

Offset _insideRight(WidgetTester tester, int part, double dx) {
  final rect = tester.getRect(_part(part));
  return Offset(rect.right - dx, rect.center.dy);
}

/// The x scale the glyph of [part] paints with: -1 mirrored, 1 not.
double _glyphScaleX(WidgetTester tester, int part) => tester
    .renderObject(
      find.descendant(of: _glyph(part), matching: find.byType(RichText)),
    )
    .getTransformTo(null)
    .entry(0, 0);

Finder get _tooltipBubble => find.byType(StratumSimpleTooltip);

/// Every node a screen reader meets that reads a name or a tooltip.
List<SemanticsData> _readings(WidgetTester tester) => [
  for (final node in _semanticsNodes(tester))
    if (!node.isMergedIntoParent)
      if (node.getSemanticsData() case final data
          when data.label.isNotEmpty || data.tooltip.isNotEmpty)
        data,
];

/// Rests [mouse] on [part] until its tooltip has had time to open.
Future<void> _restOnPart(
  WidgetTester tester,
  TestGesture mouse,
  int part,
) async {
  await mouse.moveTo(tester.getCenter(_part(part)));
  await tester.pump(tooltipHoverDelay + const Duration(milliseconds: 1));
  await tester.pumpAndSettle();
}

/// A mouse far from both parts, the pointer a test moves onto each part.
Future<TestGesture> _mouse(WidgetTester tester) async {
  final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await gesture.addPointer(location: Offset.zero);
  addTearDown(gesture.removePointer);
  return gesture;
}

/// [node]'s rect in logical pixels of the screen, [pixelRatio] undone.
Rect _globalRect(SemanticsNode node, double pixelRatio) {
  var rect = node.rect;
  for (SemanticsNode? n = node; n != null; n = n.parent) {
    final transform = n.transform;
    if (transform != null) rect = MatrixUtils.transformRect(transform, rect);
  }
  return Rect.fromLTRB(
    rect.left / pixelRatio,
    rect.top / pixelRatio,
    rect.right / pixelRatio,
    rect.bottom / pixelRatio,
  );
}

void main() {
  group('StratumBackForwardButton', () {
    for (final style in _styles) {
      testWidgets('${style.name} draws each part with its fill, border, and '
          'pale glyph', (tester) async {
        await tester.pumpWidget(themedHost(_widget(style: style)));
        await tester.pumpAndSettle();
        final look = _idle(style, fakeTheme);
        for (final part in _parts) {
          expect(_fills(tester, part), [
            if (look.fill != null) isSameColorAs(look.fill!),
          ]);
          expect(
            _borderColor(tester, part),
            look.border == null ? isNull : isSameColorAs(look.border!),
          );
          expect(_glyphColor(tester, part), isSameColorAs(look.glyph));
        }
      });
    }

    testWidgets('an unset style draws the ghost look', (tester) async {
      await tester.pumpWidget(
        themedHost(
          const StratumBackForwardButton(
            previousSemanticLabel: _previousLabel,
            nextSemanticLabel: _nextLabel,
          ),
        ),
      );
      await tester.pumpAndSettle();
      for (final part in _parts) {
        expect(_fills(tester, part), isEmpty);
        expect(_borderColor(tester, part), isNull);
        expect(
          _glyphColor(tester, part),
          isSameColorAs(_idle(StratumButtonStyle.ghost, fakeTheme).glyph),
        );
      }
    });

    for (final style in _undrawnStyles) {
      test('the ${style.name} style asserts in debug builds', () {
        expect(
          () => _widget(style: style),
          throwsAssertionNaming('StratumBackForwardButton.style'),
        );
      });
    }

    for (final (name, build) in <(String, Widget Function())>[
      ('previousSemanticLabel', () => _widget(previousSemanticLabel: '')),
      ('nextSemanticLabel', () => _widget(nextSemanticLabel: '')),
    ]) {
      test('an empty $name asserts in debug builds', () {
        expect(build, throwsAssertionNaming('StratumBackForwardButton.$name'));
      });
    }

    for (final (style, width) in [
      (StratumButtonStyle.ghost, 80.0),
      (StratumButtonStyle.outline, 88.0),
      (StratumButtonStyle.shaded, 88.0),
    ]) {
      testWidgets('${style.name} draws the pair ${width.toInt()} px wide of '
          'two 40 px parts, the space on the end side included', (
        tester,
      ) async {
        await _withTargetPlatform(TargetPlatform.macOS, () async {
          await tester.pumpWidget(themedHost(_widget(style: style)));
          expect(tester.getSize(_subject), Size(width, 40));
          final previous = tester.getRect(_part(0));
          final next = tester.getRect(_part(1));
          expect(previous.size, const Size.square(40));
          expect(next.size, const Size.square(40));
          expect(previous.right, next.left);
          expect(next.right - previous.left, 80);
        });
      });
    }

    testWidgets('a part rounds its outer corners only, the previous part on '
        'its start side and the next part on its end side', (tester) async {
      // An idle ghost paints no box, so the outline style shows the corners.
      await tester.pumpWidget(
        themedHost(_widget(style: StratumButtonStyle.outline)),
      );
      final radius = Radius.circular(
        StratumTheme.of(tester.element(_subject)).radius.md,
      );
      expect(_corners(tester, 0), BorderRadius.horizontal(left: radius));
      expect(_corners(tester, 1), BorderRadius.horizontal(right: radius));
    });

    testWidgets('the outline style draws both 1 px borders meeting at the '
        'seam as a divider', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          themedHost(_widget(style: StratumButtonStyle.outline)),
        );
        final border = fakeTheme.color.border.defaults.normal;
        for (final part in _parts) {
          expect(_borderColor(tester, part), isSameColorAs(border));
          final box = _boxes(tester, part).firstWhere(
            (box) => switch (box.decoration) {
              BoxDecoration(:final border?) => border is Border,
              _ => false,
            },
          );
          expect(
            ((box.decoration as BoxDecoration).border! as Border).top.width,
            1,
          );
        }
        expect(tester.getRect(_part(0)).right, tester.getRect(_part(1)).left);
      });
    });

    for (final platform in [TargetPlatform.android, TargetPlatform.macOS]) {
      testWidgets('on ${platform.name} a tap 1 px inside each part on each '
          'side of the seam runs that part only', (tester) async {
        await _withTargetPlatform(platform, () async {
          var previous = 0;
          var next = 0;
          await tester.pumpWidget(
            themedHost(
              _widget(
                onPreviousPressed: () => previous++,
                onNextPressed: () => next++,
              ),
            ),
          );
          await tester.tapAt(_insideRight(tester, 0, 1));
          expect((previous, next), (1, 0));
          await tester.tapAt(_insideLeft(tester, 1, 1));
          expect((previous, next), (1, 1));
          await tester.tapAt(_insideLeft(tester, 0, 1));
          expect((previous, next), (2, 1));
          await tester.tapAt(_insideRight(tester, 1, 1));
          expect((previous, next), (2, 2));
        });
      });
    }

    testWidgets('on Android the parts gain no gap and grow their targets to '
        '48 px away from the seam', (tester) async {
      await _withTargetPlatform(TargetPlatform.android, () async {
        var previous = 0;
        var next = 0;
        await tester.pumpWidget(
          themedHost(
            _widget(
              onPreviousPressed: () => previous++,
              onNextPressed: () => next++,
            ),
          ),
        );
        expect(tester.getRect(_part(0)).right, tester.getRect(_part(1)).left);
        final left = tester.getRect(_part(0)).left;
        final right = tester.getRect(_part(1)).right;
        await tester.tapAt(Offset(left - 4, tester.getCenter(_part(0)).dy));
        expect((previous, next), (1, 0));
        await tester.tapAt(Offset(right + 4, tester.getCenter(_part(1)).dy));
        expect((previous, next), (1, 1));
        await tester.tapAt(
          Offset(left + 20, tester.getCenter(_part(0)).dy - 24),
        );
        expect((previous, next), (2, 1));
      });
    });

    testWidgets('two Tab presses reach previous then next, and Enter runs '
        'the focused part only', (tester) async {
      var previous = 0;
      var next = 0;
      await tester.pumpWidget(
        _keyboardHost(
          _widget(
            onPreviousPressed: () => previous++,
            onNextPressed: () => next++,
          ),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect((previous, next), (1, 0));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect((previous, next), (1, 1));
    });

    testWidgets('the previous part paints over the next part only while it '
        'holds focus, so its ring shows whole', (tester) async {
      bool previousOnTop() => tester
          .widget<TargetSplitLayout>(find.byType(TargetSplitLayout))
          .mainOnTop;
      await tester.pumpWidget(_keyboardHost(_widget()));
      expect(previousOnTop(), isFalse);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(previousOnTop(), isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(previousOnTop(), isFalse);
    });

    for (final (name, key) in [
      ('Enter', LogicalKeyboardKey.enter),
      ('Space', LogicalKeyboardKey.space),
    ]) {
      for (final part in _parts) {
        testWidgets('$name on the focused ${part == 0 ? 'previous' : 'next'} '
            'part runs its callback once', (tester) async {
          final counts = [0, 0];
          await tester.pumpWidget(
            _keyboardHost(
              _widget(
                onPreviousPressed: () => counts[0]++,
                onNextPressed: () => counts[1]++,
              ),
            ),
          );
          for (var i = 0; i <= part; i++) {
            await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          }
          await tester.pump();
          await tester.sendKeyEvent(key);
          await tester.pump();
          expect(counts[part], 1);
          expect(counts[1 - part], 0);
        });
      }
    }

    for (final part in _parts) {
      testWidgets('a tap on the ${part == 0 ? 'previous' : 'next'} part runs '
          'its callback once', (tester) async {
        final counts = [0, 0];
        await tester.pumpWidget(
          themedHost(
            _widget(
              onPreviousPressed: () => counts[0]++,
              onNextPressed: () => counts[1]++,
            ),
          ),
        );
        await tester.tap(_part(part));
        expect(counts[part], 1);
        expect(counts[1 - part], 0);
      });
    }

    testWidgets('under right-to-left text the previous part sits on the '
        'right, both carets mirror, and Tab reaches previous first', (
      tester,
    ) async {
      var previous = 0;
      var next = 0;
      await tester.pumpWidget(
        _keyboardHost(
          _widget(
            onPreviousPressed: () => previous++,
            onNextPressed: () => next++,
          ),
          textDirection: TextDirection.rtl,
        ),
      );
      expect(
        tester.getCenter(_part(0)).dx,
        greaterThan(tester.getCenter(_part(1)).dx),
      );
      expect(_glyphScaleX(tester, 0), -1);
      expect(_glyphScaleX(tester, 1), -1);
      expect(find.byIcon(PhosphorIconsRegular.caretLeft), findsOneWidget);
      expect(find.byIcon(PhosphorIconsRegular.caretRight), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect((previous, next), (1, 0));
    });

    testWidgets('under left-to-right text the previous part sits on the left '
        'and both carets keep their direction', (tester) async {
      await tester.pumpWidget(themedHost(_widget()));
      expect(
        tester.getCenter(_part(0)).dx,
        lessThan(tester.getCenter(_part(1)).dx),
      );
      expect(_glyphScaleX(tester, 0), 1);
      expect(_glyphScaleX(tester, 1), 1);
      expect(
        tester.widget<Icon>(_glyph(0)).icon,
        PhosphorIconsRegular.caretLeft,
      );
      expect(
        tester.widget<Icon>(_glyph(1)).icon,
        PhosphorIconsRegular.caretRight,
      );
    });

    testWidgets('under right-to-left text each part rounds the corners of '
        'its outer side', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _widget(style: StratumButtonStyle.outline),
          textDirection: TextDirection.rtl,
        ),
      );
      final radius = Radius.circular(
        StratumTheme.of(tester.element(_subject)).radius.md,
      );
      expect(
        _corners(tester, 0, direction: TextDirection.rtl),
        BorderRadius.horizontal(right: radius),
      );
      expect(
        _corners(tester, 1, direction: TextDirection.rtl),
        BorderRadius.horizontal(left: radius),
      );
    });

    for (final part in _parts) {
      final blocked = part == 0 ? 'onPreviousPressed' : 'onNextPressed';
      final other = 1 - part;
      testWidgets('a null $blocked draws that part at half opacity in its '
          'place and size, skips it on Tab, and reads it disabled', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        var presses = 0;
        await tester.pumpWidget(
          _keyboardHost(_widget(onPreviousPressed: () => presses++)),
        );
        final placed = [tester.getRect(_part(0)), tester.getRect(_part(1))];
        await tester.pumpWidget(
          _keyboardHost(
            _widget(
              previousBlocked: part == 0,
              nextBlocked: part == 1,
              onPreviousPressed: () => presses++,
              onNextPressed: () => presses += 100,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.getRect(_part(0)), placed[0]);
        expect(tester.getRect(_part(1)), placed[1]);
        expect(_opacityOf(tester, part), fakeTheme.opacity.disabled);
        expect(_opacityOf(tester, other), 1);
        final label = part == 0 ? _previousLabel : _nextLabel;
        expect(
          tester.getSemantics(find.bySemanticsLabel(label)),
          matchesSemantics(
            label: label,
            isButton: true,
            hasEnabledState: true,
            isEnabled: false,
          ),
        );
        final otherLabel = part == 0 ? _nextLabel : _previousLabel;
        expect(
          tester.getSemantics(find.bySemanticsLabel(otherLabel)),
          matchesSemantics(
            label: otherLabel,
            isButton: true,
            hasEnabledState: true,
            isEnabled: true,
            isFocusable: true,
            hasTapAction: true,
            hasFocusAction: true,
          ),
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump();
        expect(presses, part == 0 ? 100 : 1);
        handle.dispose();
      });

      testWidgets('a null $blocked leaves the idle look under a pointer on '
          'that part and runs nothing on a tap', (tester) async {
        var presses = 0;
        await tester.pumpWidget(
          themedHost(
            _widget(
              style: StratumButtonStyle.outline,
              previousBlocked: part == 0,
              nextBlocked: part == 1,
              onPreviousPressed: () => presses++,
              onNextPressed: () => presses++,
            ),
          ),
        );
        final idle = _idle(StratumButtonStyle.outline, fakeTheme);
        await _hover(tester, part);
        await tester.pumpAndSettle();
        expect(_bevel(tester, part), isEmpty);
        expect(_fills(tester, part), [isSameColorAs(idle.fill!)]);
        expect(_glyphColor(tester, part), isSameColorAs(idle.glyph));
        await tester.tap(_part(part), warnIfMissed: false);
        expect(presses, 0);
      });
    }

    testWidgets('a custom size sets the side of each part', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        for (final side in [28.0, 52.0]) {
          await tester.pumpWidget(themedHost(_widget(customSize: side)));
          await tester.pumpAndSettle();
          for (final part in _parts) {
            expect(tester.getSize(_part(part)), Size.square(side));
          }
          expect(tester.getSize(_subject), Size(side * 2, side));
          expect(tester.getRect(_part(0)).right, tester.getRect(_part(1)).left);
        }
      });
    });

    testWidgets('the parts are the 40 px medium side whatever the default '
        'size', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        final themed = fakeTheme.copyWith(
          defaultWidgetSize: const StratumByWindowSize.all(WidgetSize.huge),
        );
        await tester.pumpWidget(themedHost(_widget(), theme: themed));
        for (final part in _parts) {
          expect(tester.getSize(_part(part)), const Size.square(40));
          expect(tester.getSize(_glyph(part)), const Size.square(20));
        }
      });
    });

    for (final style in _styles) {
      for (final direction in TextDirection.values) {
        testWidgets('${style.name} draws its space on the end side under '
            '${direction.name} text', (tester) async {
          await _withTargetPlatform(TargetPlatform.macOS, () async {
            await tester.pumpWidget(
              themedHost(_widget(style: style), textDirection: direction),
            );
            final spaces = find.byType(ButtonSpace);
            if (style == StratumButtonStyle.ghost) {
              expect(spaces, findsNothing);
              return;
            }
            final pair = tester
                .getRect(_part(0))
                .expandToInclude(tester.getRect(_part(1)));
            final space = tester.getRect(spaces);
            expect(space.width, 8);
            expect(
              direction == TextDirection.ltr
                  ? space.left == pair.right
                  : space.right == pair.left,
              isTrue,
            );
          });
        });
      }
    }

    for (final style in _styles) {
      for (final part in _parts) {
        testWidgets('${style.name} draws the active glyph, hover fill, and '
            'bevel on the hovered ${part == 0 ? 'previous' : 'next'} part '
            'only', (tester) async {
          final active = _active(style, fakeTheme);
          final idle = _idle(style, fakeTheme);
          await tester.pumpWidget(themedHost(_widget(style: style)));
          expect(_bevel(tester, part), isEmpty);
          await _hover(tester, part);
          await tester.pumpAndSettle();
          expect(_bevel(tester, part), active.bevel);
          expect(_fills(tester, part), [
            isSameColorAs(_laid(active.hover, idle.fill)),
          ]);
          expect(_glyphColor(tester, part), isSameColorAs(active.glyph));
          final other = 1 - part;
          expect(_bevel(tester, other), isEmpty);
          expect(_glyphColor(tester, other), isSameColorAs(idle.glyph));
        });
      }

      testWidgets('${style.name} draws the active glyph and hover fill on '
          'both parts under a forced hovered state', (tester) async {
        final active = _active(style, fakeTheme);
        final idle = _idle(style, fakeTheme).fill;
        await tester.pumpWidget(
          themedHost(_widget(style: style, state: FullWidgetState.hovered)),
        );
        await tester.pumpAndSettle();
        for (final part in _parts) {
          expect(_bevel(tester, part), active.bevel);
          expect(_fills(tester, part), [
            isSameColorAs(_laid(active.hover, idle)),
          ]);
          expect(_glyphColor(tester, part), isSameColorAs(active.glyph));
        }
      });

      testWidgets('${style.name} draws the active glyph and press fill with '
          'no bevel under a forced pressed state', (tester) async {
        final active = _active(style, fakeTheme);
        final idle = _idle(style, fakeTheme).fill;
        await tester.pumpWidget(
          themedHost(_widget(style: style, state: FullWidgetState.pressed)),
        );
        await tester.pumpAndSettle();
        for (final part in _parts) {
          expect(_fills(tester, part), [
            isSameColorAs(_laid(active.press, idle)),
          ]);
          expect(_glyphColor(tester, part), isSameColorAs(active.glyph));
          expect(_bevel(tester, part), isEmpty);
        }
      });
    }

    testWidgets('a disabled pair dims both parts to the theme opacity and '
        'runs nothing', (tester) async {
      var presses = 0;
      await tester.pumpWidget(
        themedHost(
          _widget(
            disabled: true,
            onPreviousPressed: () => presses++,
            onNextPressed: () => presses++,
          ),
        ),
      );
      await tester.pumpAndSettle();
      for (final part in _parts) {
        await tester.tap(_part(part), warnIfMissed: false);
        expect(_opacityOf(tester, part), fakeTheme.opacity.disabled);
      }
      expect(presses, 0);
    });

    testWidgets('Escape on a focused part runs nothing', (tester) async {
      var presses = 0;
      await tester.pumpWidget(
        _keyboardHost(
          _widget(
            onPreviousPressed: () => presses++,
            onNextPressed: () => presses++,
          ),
        ),
      );
      for (var i = 0; i < 2; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      }
      await tester.pump();
      expect(presses, 0);
    });

    testWidgets('one button node per part reads its label and the glyphs add '
        'no node', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_widget()));
      expect(_buttonNodes(tester), hasLength(2));
      expect(
        _buttonNodes(tester).map((node) => node.getSemanticsData().label),
        unorderedEquals([_previousLabel, _nextLabel]),
      );
      handle.dispose();
    });

    testWidgets("a part that turns blocked while focused keeps the pair's "
        'size and leaves the other part focusable', (tester) async {
      var previous = 0;
      await tester.pumpWidget(
        _keyboardHost(_widget(onPreviousPressed: () => previous++)),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final size = tester.getSize(_subject);
      await tester.pumpWidget(
        _keyboardHost(
          _widget(onPreviousPressed: () => previous++, nextBlocked: true),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(tester.getSize(_subject), size);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(previous, 1);
    });

    for (final part in _parts) {
      testWidgets('a ${part == 0 ? 'previous' : 'next'} callback that turns '
          'null and back while hovered keeps the part mounted and fades '
          'instead of jumping', (tester) async {
        Widget pair({required bool blocked}) => _keyboardHost(
          _widget(
            style: StratumButtonStyle.outline,
            previousBlocked: part == 0 && blocked,
            nextBlocked: part == 1 && blocked,
          ),
        );
        final surfaceFinder = find
            .descendant(of: _part(part), matching: find.byType(ContainerLayout))
            .first;
        Element surface() => tester.element(surfaceFinder);
        // The fade nearest the surface: the part's own, below the tooltip's
        // wrapper, which never fades.
        double fade() => tester
            .renderObject<RenderAnimatedOpacity>(
              find
                  .ancestor(
                    of: surfaceFinder,
                    matching: find.byType(AnimatedOpacity),
                  )
                  .first,
            )
            .opacity
            .value;
        await tester.pumpWidget(pair(blocked: false));
        await _hover(tester, part);
        await tester.pumpAndSettle();
        final before = surface();
        expect(fade(), 1);
        await tester.pumpWidget(pair(blocked: true));
        await tester.pump(const Duration(milliseconds: 20));
        expect(identical(surface(), before), isTrue);
        expect(fade(), inExclusiveRange(fakeTheme.opacity.disabled, 1));
        await tester.pumpAndSettle();
        expect(fade(), fakeTheme.opacity.disabled);
        await tester.pumpWidget(pair(blocked: false));
        await tester.pump(const Duration(milliseconds: 20));
        expect(identical(surface(), before), isTrue);
        expect(fade(), inExclusiveRange(fakeTheme.opacity.disabled, 1));
        await tester.pumpAndSettle();
        expect(fade(), 1);
      });
    }

    testWidgets('a previous part that turns blocked while focused keeps the '
        "pair's size and leaves the next part focusable", (tester) async {
      var next = 0;
      await tester.pumpWidget(
        _keyboardHost(_widget(onNextPressed: () => next++)),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final size = tester.getSize(_subject);
      await tester.pumpWidget(
        _keyboardHost(
          _widget(previousBlocked: true, onNextPressed: () => next++),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(tester.getSize(_subject), size);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(next, 1);
    });

    testWidgets('a forced theme mode draws each part in that mode over the '
        'ambient one', (tester) async {
      await tester.pumpWidget(
        StratumThemeApplication(
          themes: defaultThemeSet,
          themeMode: ThemeMode.light,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Center(
              child: _widget(
                style: StratumButtonStyle.shaded,
                themeMode: ThemeMode.dark,
              ),
            ),
          ),
        ),
      );
      final dark = defaultThemeSet.dark!;
      final light = defaultThemeSet.light;
      for (final part in _parts) {
        expect(
          _fills(tester, part).single,
          isSameColorAs(dark.color.button.shaded.normal),
        );
        expect(
          _glyphColor(tester, part),
          isSameColorAs(_idle(StratumButtonStyle.shaded, dark).glyph),
        );
      }
      expect(
        dark.color.button.shaded.normal,
        isNot(isSameColorAs(light.color.button.shaded.normal)),
      );
    });

    testWidgets('metrics set the side and glyph side of each part, and a '
        'custom size still wins over the side', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        final metrics = StratumIconButtonMetrics.of(WidgetSize.medium)
            .copyWith(side: 52, glyphSide: 28);
        await tester.pumpWidget(themedHost(_widget(metrics: metrics)));
        for (final part in _parts) {
          expect(tester.getSize(_part(part)), const Size.square(52));
          expect(tester.getSize(_glyph(part)), const Size.square(28));
        }
        expect(tester.getSize(_subject), const Size(104, 52));
        await tester.pumpWidget(
          themedHost(_widget(metrics: metrics, customSize: 44)),
        );
        await tester.pumpAndSettle();
        expect(tester.getSize(_subject), const Size(88, 44));
      });
    });

    testWidgets('a custom style side wins over the metrics side and sizes '
        'the pair', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          themedHost(
            _widget(
              metrics: StratumIconButtonMetrics.of(WidgetSize.medium)
                  .copyWith(side: 52),
              customStyle: const StratumIconButtonCustomStyle(side: 64),
            ),
          ),
        );
        for (final part in _parts) {
          expect(tester.getSize(_part(part)), const Size.square(64));
        }
        expect(tester.getSize(_subject), const Size(128, 64));
      });
    });

    testWidgets('the labels name the parts: previousSemanticLabel the left '
        'one and nextSemanticLabel the right one', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          _widget(
            previousSemanticLabel: 'Earlier week',
            nextSemanticLabel: 'Later week',
          ),
        ),
      );
      expect(
        tester
            .getSemantics(find.bySemanticsLabel('Earlier week'))
            .rect
            .center
            .dx,
        lessThan(
          tester
              .getSemantics(find.bySemanticsLabel('Later week'))
              .rect
              .center
              .dx,
        ),
      );
      handle.dispose();
    });
  });

  group('StratumBackForwardButton tooltip', () {
    setUp(() {
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(
        () => FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );
    });

    const labelOf = [_previousLabel, _nextLabel];
    const otherText = 'Text of the other part';

    for (final part in _parts) {
      for (final tooltip in <String?>[null, 'Go to the earlier month', '']) {
        final shown = tooltip ?? labelOf[part];
        final what = switch (tooltip) {
          null => 'its name',
          '' => 'an empty text',
          _ => 'a set text',
        };
        testWidgets('screen reader: a pointer rest on the '
            '${part == 0 ? 'previous' : 'next'} part with $what as the '
            'tooltip shows only its own bubble and reads each part by its '
            'name once', (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(
            themedHost(
              _widget(
                previousTooltip: part == 0 ? tooltip : otherText,
                nextTooltip: part == 1 ? tooltip : otherText,
              ),
            ),
          );

          await _restOnPart(tester, await _mouse(tester), part);

          expect(tester.takeException(), isNull);
          if (tooltip == '') {
            expect(_tooltipBubble, findsNothing);
          } else {
            expect(_tooltipBubble, findsOneWidget);
            expect(tooltipBubbleText(shown), findsOneWidget);
            expect(tooltipBubbleText(otherText), findsNothing);
            expect(
              tooltipBubbleText(labelOf[part]),
              tooltip == null ? findsOneWidget : findsNothing,
            );
          }
          expect(_buttonNodes(tester), hasLength(2));
          final readings = _readings(tester);
          expect(readings.map((data) => data.label), labelOf);
          expect(readings[part].tooltip, tooltip ?? '');
          expect(readings[1 - part].tooltip, otherText);
          handle.dispose();
        });
      }
    }

    testWidgets('screen reader: an empty text on one part turns off only '
        'that part and the other part keeps its name', (tester) async {
      await tester.pumpWidget(themedHost(_widget(previousTooltip: '')));

      final mouse = await _mouse(tester);
      await _restOnPart(tester, mouse, 0);
      expect(_tooltipBubble, findsNothing);

      await _restOnPart(tester, mouse, 1);
      expect(_tooltipBubble, findsOneWidget);
      expect(tooltipBubbleText(_nextLabel), findsOneWidget);
    });

    testWidgets('screen reader: a pointer moving from one part to the other '
        'leaves one bubble, the name of the part it rests on', (tester) async {
      await tester.pumpWidget(themedHost(_widget()));

      final mouse = await _mouse(tester);
      await _restOnPart(tester, mouse, 0);
      expect(tooltipBubbleText(_previousLabel), findsOneWidget);

      await _restOnPart(tester, mouse, 1);
      expect(_tooltipBubble, findsOneWidget);
      expect(tooltipBubbleText(_nextLabel), findsOneWidget);
      expect(tooltipBubbleText(_previousLabel), findsNothing);
    });

    testWidgets('screen reader: a part with no callback shows its name as '
        'a tooltip on a pointer rest', (tester) async {
      await tester.pumpWidget(themedHost(_widget(previousBlocked: true)));

      await _restOnPart(tester, await _mouse(tester), 0);

      expect(tooltipBubbleText(_previousLabel), findsOneWidget);
    });

    for (final part in _parts) {
      testWidgets('keyboard and focus: the first Escape closes only the '
          'tooltip of the ${part == 0 ? 'previous' : 'next'} part, the next '
          'reaches the surface, and focus stays on the part', (tester) async {
        var surfaceEscapes = 0;
        await tester.pumpWidget(
          escapeOwningHost(_widget(), onEscape: () => surfaceEscapes++),
        );
        for (var tab = 0; tab <= part; tab++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pumpAndSettle();
        }
        expect(_tooltipBubble, findsOneWidget);
        expect(tooltipBubbleText(labelOf[part]), findsOneWidget);
        final focused = FocusManager.instance.primaryFocus;

        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(_tooltipBubble, findsNothing);
        expect(surfaceEscapes, 0);
        expect(FocusManager.instance.primaryFocus, same(focused));

        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(surfaceEscapes, 1);
        expect(FocusManager.instance.primaryFocus, same(focused));
      });
    }
  });

  group('StratumBackForwardButton accessibility gate', () {
    testWidgets('mouse cursor: the enabled tap cursor, no cursor of its '
        'own on a part with no callback, the forbidden cursor while disabled, '
        'on both parts', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        for (final part in _parts) {
          Future<SystemMouseCursor> cursor({
            bool disabled = false,
            bool blocked = false,
          }) async {
            await tester.pumpWidget(
              themedHost(
                withCursorSentinel(
                  _widget(
                    disabled: disabled,
                    previousBlocked: blocked && part == 0,
                    nextBlocked: blocked && part == 1,
                  ),
                ),
              ),
            );
            await tester.pumpAndSettle();
            return cursorAt(tester, tester.getCenter(_part(part)));
          }

          expect(await cursor(), enabledTapCursor, reason: 'part $part');
          expect(
            await cursor(disabled: true),
            SystemMouseCursors.forbidden,
            reason: 'part $part',
          );
          expect(
            await cursor(blocked: true),
            sentinelCursor,
            reason: 'part $part',
          );
        }
      });
    });

    testWidgets(
      'contrast and labels: text contrast and labeled tap targets pass',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_pageHost(_widget()));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
      },
    );

    for (final part in _parts) {
      testWidgets('keyboard and focus: Tab reaches the '
          '${part == 0 ? 'previous' : 'next'} part and shows its ring only', (
        tester,
      ) async {
        await tester.pumpWidget(_keyboardHost(_widget()));
        final idle = _ringColor(tester, part);
        for (var i = 0; i <= part; i++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        }
        await tester.pumpAndSettle();
        expect(_ringColor(tester, part), isNot(isSameColorAs(idle)));
        expect(
          _ringColor(tester, part),
          isSameColorAs(fakeTheme.focus.outsideColor),
        );
        expect(_ringColor(tester, 1 - part), isSameColorAs(idle));
      });
    }

    for (final (source, app, platform) in [
      ('no', false, false),
      ('app', true, false),
      ('platform', false, true),
    ]) {
      final reduced = app || platform;
      testWidgets(
        'reduced motion: with $source reduced motion one frame after the '
        'pointer arrives the hovered look '
        "${reduced ? 'shows' : 'is still fading in'}",
        (tester) async {
          if (platform) {
            tester.platformDispatcher.accessibilityFeaturesTestValue =
                const FakeAccessibilityFeatures(reduceMotion: true);
            addTearDown(
              tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
            );
          }
          await tester.pumpWidget(
            MediaQuery(
              data: MediaQueryData(disableAnimations: app),
              child: themedHost(_widget(style: StratumButtonStyle.outline)),
            ),
          );
          await _hover(tester, 1);
          await tester.pump();
          final hovered = _laid(
            fakeTheme.color.state.hoverLight,
            fakeTheme.color.background.control.input,
          );
          final idle = fakeTheme.color.background.control.input;
          expect(_fills(tester, 1), [isSameColorAs(reduced ? hovered : idle)]);
        },
      );
    }

    testWidgets('text scale: the glyphs keep their side at twice the text '
        'size', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: themedHost(_widget()),
          ),
        );
        expect(tester.takeException(), isNull);
        for (final part in _parts) {
          expect(tester.getSize(_glyph(part)), const Size.square(20));
          expect(tester.getSize(_part(part)), const Size.square(40));
        }
      });
    });

    testWidgets(
      'text scale: twice the text size at a custom size between two steps '
      'keeps the pair as wide as two parts and one part tall with no '
      'clipping or overflow',
      (tester) async {
        await _withTargetPlatform(TargetPlatform.macOS, () async {
          await tester.pumpWidget(
            MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(2)),
              child: themedHost(_widget(customSize: 44)),
            ),
          );
          expect(tester.takeException(), isNull);
          expect(tester.getSize(_subject), const Size(88, 44));
          for (final part in _parts) {
            expect(tester.getSize(_part(part)), const Size.square(44));
            expect(
              tester
                  .getRect(_part(part))
                  .contains(tester.getRect(_glyph(part)).topLeft),
              isTrue,
            );
            expect(
              tester
                  .getRect(_part(part))
                  .contains(tester.getRect(_glyph(part)).bottomRight),
              isTrue,
            );
          }
        });
      },
    );

    for (final (platform, minimum) in [
      (TargetPlatform.android, 48.0),
      (TargetPlatform.iOS, 44.0),
      (TargetPlatform.macOS, 24.0),
    ]) {
      testWidgets('target size: each part meets the ${minimum.toInt()} px '
          'minimum on ${platform.name}, grown away from the seam', (
        tester,
      ) async {
        await _withTargetPlatform(platform, () async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(themedHost(_widget()));
          await expectLater(
            tester,
            meetsGuideline(switch (platform) {
              TargetPlatform.android => androidTapTargetGuideline,
              TargetPlatform.iOS => iOSTapTargetGuideline,
              _ => MinimumTapTargetGuideline(
                size: Size(minimum, minimum),
                link: '',
              ),
            }),
          );
          final previous = tester.getRect(_part(0));
          final next = tester.getRect(_part(1));
          expect(previous.right, next.left);
          final growth = (minimum - 40).clamp(0, double.infinity);
          expect(
            tester.getSize(_subject).width,
            80 + 2 * growth,
            reason: 'both targets grow outward',
          );
          expect(previous.left, tester.getTopLeft(_subject).dx + growth);
          handle.dispose();
        });
      });
    }

    testWidgets('screen reader: each part reads one button node with its '
        'label and enabled state', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_widget()));
      for (final label in [_previousLabel, _nextLabel]) {
        expect(find.bySemanticsLabel(label), findsOneWidget);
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
      handle.dispose();
    });

    testWidgets('screen reader: a disabled pair reads both parts disabled', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_widget(disabled: true)));
      for (final label in [_previousLabel, _nextLabel]) {
        expect(
          tester.getSemantics(find.bySemanticsLabel(label)),
          matchesSemantics(
            label: label,
            isButton: true,
            hasEnabledState: true,
            isEnabled: false,
          ),
        );
      }
      handle.dispose();
    });

    testWidgets(
      'contrast in every theme: text contrast passes and each glyph meets '
      '3:1 on its fill at rest, hovered, and pressed in every bundled theme',
      (tester) async {
        final handle = tester.ensureSemantics();
        final themes = [
          defaultThemeSet.light,
          defaultThemeSet.dark,
          defaultThemeSet.highContrastLight,
          defaultThemeSet.highContrastDark,
        ].nonNulls;
        for (final theme in themes) {
          final page = theme.color.background.defaults.normal;
          for (final style in _styles) {
            for (final state in FullWidgetState.values.where(
              (state) =>
                  state == FullWidgetState.normal ||
                  state == FullWidgetState.hovered ||
                  state == FullWidgetState.pressed,
            )) {
              await tester.pumpWidget(
                _pageHost(
                  _widget(style: style, state: state),
                  theme: theme,
                ),
              );
              await tester.pumpAndSettle();
              if (state == FullWidgetState.normal) {
                await expectLater(
                  tester,
                  meetsGuideline(textContrastGuideline),
                );
              }
              for (final part in _parts) {
                final fill = _fills(
                  tester,
                  part,
                ).fold(page, (under, color) => Color.alphaBlend(color, under));
                final glyph = Color.alphaBlend(_glyphColor(tester, part), fill);
                expect(
                  _luminanceRatio(glyph, fill),
                  greaterThanOrEqualTo(3),
                  reason:
                      '${style.name} ${state.name} part $part in '
                      '${theme.runtimeType}',
                );
              }
            }
          }
        }
        handle.dispose();
      },
    );

    testWidgets('color-only meaning: the caret shapes and the blocked '
        "part's opacity show under high contrast", (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _highContrastHost(
          _widget(style: StratumButtonStyle.outline, nextBlocked: true),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byIcon(PhosphorIconsRegular.caretLeft), findsOneWidget);
      expect(find.byIcon(PhosphorIconsRegular.caretRight), findsOneWidget);
      expect(_opacityOf(tester, 1), lessThan(_opacityOf(tester, 0)));
      expect(find.bySemanticsLabel(_nextLabel), findsOneWidget);
      handle.dispose();
    });

    testWidgets('pointer and drag: a tap and Enter run the same action on '
        'each part', (tester) async {
      final counts = [0, 0];
      await tester.pumpWidget(
        _keyboardHost(
          _widget(
            onPreviousPressed: () => counts[0]++,
            onNextPressed: () => counts[1]++,
          ),
        ),
      );
      await tester.tap(_part(0));
      await tester.tap(_part(1));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(counts, [2, 2]);
    });

    testWidgets(
      'theme look: the fill differs between the light and dark themes',
      (tester) async {
        Future<Color> fill(StratumThemeData theme) async {
          await tester.pumpWidget(
            _pageHost(_widget(style: StratumButtonStyle.shaded), theme: theme),
          );
          await tester.pumpAndSettle();
          return _fills(tester, 0).single;
        }

        final light = await fill(defaultThemeSet.light);
        expect(await fill(defaultThemeSet.dark!), isNot(isSameColorAs(light)));
      },
    );

    testWidgets(
      'custom style: a foreground replaces the rest and the hovered glyph '
      'color of both parts',
      (tester) async {
        const color = Color(0xFF654321);
        for (final state in [FullWidgetState.normal, FullWidgetState.hovered]) {
          await tester.pumpWidget(
            themedHost(
              _widget(
                state: state,
                customStyle: const StratumIconButtonCustomStyle(
                  foreground: color,
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          for (final part in _parts) {
            expect(_glyphColor(tester, part), isSameColorAs(color));
          }
        }
      },
    );

    testWidgets('custom style: a background and a border color replace the '
        "style's on both parts", (tester) async {
      await tester.pumpWidget(
        themedHost(
          _widget(
            style: StratumButtonStyle.outline,
            customStyle: const StratumIconButtonCustomStyle(
              background: Color(0xFF123456),
              borderColor: Color(0xFF111111),
            ),
          ),
        ),
      );
      for (final part in _parts) {
        expect(_fills(tester, part), [isSameColorAs(const Color(0xFF123456))]);
        expect(
          _borderColor(tester, part),
          isSameColorAs(const Color(0xFF111111)),
        );
      }
    });

    testWidgets('custom style: a glyph side set on the parts '
        'while a radius replaces the outer corners', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          themedHost(
            _widget(
              style: StratumButtonStyle.outline,
              customStyle: const StratumIconButtonCustomStyle(
                glyphSide: 12,
                borderRadius: BorderRadius.all(Radius.circular(3)),
              ),
            ),
          ),
        );
        for (final part in _parts) {
          expect(tester.getSize(_glyph(part)), const Size.square(12));
          expect(tester.getSize(_part(part)), const Size.square(40));
          expect(
            _corners(tester, part),
            const BorderRadius.all(Radius.circular(3)),
          );
        }
      });
    });
  });

  group('StratumBackForwardButton hit-only target', () {
    /// The pair under the hit-only rule a bar sets, centred in a region that
    /// reaches past it, as the bar's own does.
    Widget hitOnlyPair({
      required VoidCallback onPrevious,
      required VoidCallback onNext,
    }) => themedHost(
      SizedBox(
        width: 400,
        height: 200,
        child: HitOnlyRegion(
          child: Center(
            child: ButtonBarScope(
              tapTargetSize: TapTargetSize.hitOnly,
              child: _widget(
                onPreviousPressed: onPrevious,
                onNextPressed: onNext,
              ),
            ),
          ),
        ),
      ),
    );

    for (final (platform, reach) in [
      (TargetPlatform.android, 4.0),
      (TargetPlatform.iOS, 2.0),
    ]) {
      testWidgets('hit only: on ${platform.name} the pair keeps its drawn '
          '80 x 40 and a tap just outside its outer edges runs the nearer '
          'part', (tester) async {
        await _withTargetPlatform(platform, () async {
          var previous = 0;
          var next = 0;
          await tester.pumpWidget(
            hitOnlyPair(onPrevious: () => previous++, onNext: () => next++),
          );
          final rect = tester.getRect(_subject);
          final outsideSide = 2 * reach - 1;
          final outsideEnd = reach - 1;

          expect(rect.size, const Size(80, 40));
          expect(tester.getRect(_part(0)).right, tester.getRect(_part(1)).left);
          await tester.tapAt(rect.centerLeft - Offset(outsideSide, 0));
          expect((previous, next), (1, 0));
          await tester.tapAt(rect.centerRight + Offset(outsideSide, 0));
          expect((previous, next), (1, 1));
          await tester.tapAt(rect.topCenter - Offset(20, outsideEnd));
          expect((previous, next), (2, 1));
          await tester.tapAt(rect.bottomCenter + Offset(20, outsideEnd));
          expect((previous, next), (2, 2));
          await tester.tapAt(rect.centerLeft - Offset(2 * reach + 2, 0));
          expect((previous, next), (2, 2));
        });
      });

      testWidgets('hit only: on ${platform.name} a tap 1 px each side of the '
          'seam runs that part only', (tester) async {
        await _withTargetPlatform(platform, () async {
          var previous = 0;
          var next = 0;
          await tester.pumpWidget(
            hitOnlyPair(onPrevious: () => previous++, onNext: () => next++),
          );
          final rect = tester.getRect(_subject);
          final seam = rect.center.dx;

          await tester.tapAt(Offset(seam - 1, rect.center.dy));
          expect((previous, next), (1, 0));
          await tester.tapAt(Offset(seam + 1, rect.center.dy));
          expect((previous, next), (1, 1));
          await tester.tapAt(Offset(seam - 1, rect.top - (reach - 1)));
          expect((previous, next), (2, 1));
          await tester.tapAt(Offset(seam + 1, rect.top - (reach - 1)));
          expect((previous, next), (2, 2));
        });
      });

      testWidgets('hit only: on ${platform.name} the pair reads exactly two '
          'button nodes, each grown only away from its neighbour', (
        tester,
      ) async {
        await _withTargetPlatform(platform, () async {
          final handle = tester.ensureSemantics();
          var previousTaps = 0;
          var nextTaps = 0;
          await tester.pumpWidget(
            hitOnlyPair(
              onPrevious: () => previousTaps++,
              onNext: () => nextTaps++,
            ),
          );
          final pair = tester.getRect(_subject);
          final nodes = _buttonNodes(tester).toList();
          final ratio = tester.view.devicePixelRatio;
          final byLabel = {
            for (final node in nodes)
              node.getSemanticsData().label: _globalRect(node, ratio),
          };

          expect(nodes, hasLength(2));
          expect(byLabel.keys, unorderedEquals([_previousLabel, _nextLabel]));
          final y = pair.center.dy;
          for (final (label, edge, inward, taps) in [
            (
              _previousLabel,
              byLabel[_previousLabel]!.left,
              1.0,
              () => previousTaps,
            ),
            (_nextLabel, byLabel[_nextLabel]!.right, -1.0, () => nextTaps),
          ]) {
            final before = taps();
            await tester.tapAt(Offset(edge + inward, y));
            expect(
              taps(),
              before + 1,
              reason: '$label: a tap 1 px inside the node edge runs it',
            );
            await tester.tapAt(Offset(edge - inward, y));
            expect(
              taps(),
              before + 1,
              reason: '$label: a tap 1 px outside the node edge runs nothing',
            );
          }

          expect(
            byLabel[_previousLabel],
            Rect.fromLTRB(
              pair.left - 2 * reach,
              pair.top - reach,
              pair.center.dx,
              pair.bottom + reach,
            ),
          );
          expect(
            byLabel[_nextLabel],
            Rect.fromLTRB(
              pair.center.dx,
              pair.top - reach,
              pair.right + 2 * reach,
              pair.bottom + reach,
            ),
          );
          handle.dispose();
        });
      });

      testWidgets('hit only: on ${platform.name} each part meets the tap '
          'target guideline with its node grown away from the seam only', (
        tester,
      ) async {
        await _withTargetPlatform(platform, () async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(
            hitOnlyPair(onPrevious: () {}, onNext: () {}),
          );
          await expectLater(
            tester,
            meetsGuideline(
              platform == TargetPlatform.android
                  ? androidTapTargetGuideline
                  : iOSTapTargetGuideline,
            ),
          );
          final pair = tester.getRect(_subject);
          final previous = _globalRect(
            tester.getSemantics(find.bySemanticsLabel(_previousLabel)),
            tester.view.devicePixelRatio,
          );
          final next = _globalRect(
            tester.getSemantics(find.bySemanticsLabel(_nextLabel)),
            tester.view.devicePixelRatio,
          );

          expect(previous.left, pair.left - 2 * reach);
          expect(previous.right, pair.center.dx);
          expect(next.left, pair.center.dx);
          expect(next.right, pair.right + 2 * reach);
          expect(previous.height, 40 + 2 * reach);
          expect(next.height, 40 + 2 * reach);
          handle.dispose();
        });
      });
    }
  });
}
