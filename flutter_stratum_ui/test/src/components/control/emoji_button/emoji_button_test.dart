import 'dart:math' as math;

import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/progress_bar/stratum_progress_bar_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/spinner/stratum_spinner_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/control/button_look.dart';
import 'package:flutter_stratum_ui/src/components/control/button_space.dart';
import 'package:flutter_stratum_ui/src/components/control/emoji_button/emoji_button.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button_frame.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/simple_tooltip.dart';
import 'package:flutter_stratum_ui/src/themes/config/by_window_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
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

const _label = 'React with thumbs up';
const _emoji = '👍';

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

const List<FullWidgetState> _states = [
  FullWidgetState.normal,
  FullWidgetState.hovered,
  FullWidgetState.pressed,
];

/// The drawn steps: the widget size, the box side, and the glyph side.
const List<(WidgetSize, double, double)> _steps = [
  (WidgetSize.small, 32, 16),
  (WidgetSize.medium, 40, 20),
  (WidgetSize.large, 48, 24),
];

Finder get _subject => find.byType(StratumEmojiButton);
Finder get _frame => find.byType(IconButtonFrame);
Finder get _text => find.text(_emoji);
Finder get _richText =>
    find.descendant(of: _text, matching: find.byType(RichText));
Finder get _spinner => find.byType(StratumSpinnerIndeterminate);
Finder get _bar => find.descendant(
  of: _subject,
  matching: find.byType(LinearProgressIndicator),
);

Widget _widget({
  String emoji = _emoji,
  String semanticLabel = _label,
  StratumButtonStyle? style,
  WidgetSize? size,
  double? customSize,
  FullWidgetState state = FullWidgetState.normal,
  bool disabled = false,
  bool loading = false,
  String? loadingLabel,
  double? progress,
  ThemeMode? themeMode,
  VoidCallback? onPressed,
  bool pressable = true,
  String? tooltip,
  StratumIconButtonCustomStyle? customStyle,
  StratumIconButtonMetrics? metrics,
  StratumSpinnerMetrics? spinnerMetrics,
  StratumProgressBarMetrics? progressBarMetrics,
}) => style == null
    ? StratumEmojiButton(
        emoji: emoji,
        semanticLabel: semanticLabel,
        size: size,
        customSize: customSize,
        state: state,
        disabled: disabled,
        loading: loading,
        loadingLabel: loadingLabel,
        progress: progress,
        themeMode: themeMode,
        onPressed: pressable ? (onPressed ?? () {}) : null,
        tooltip: tooltip,
        customStyle: customStyle,
        metrics: metrics,
        spinnerMetrics: spinnerMetrics,
        progressBarMetrics: progressBarMetrics,
      )
    : StratumEmojiButton(
        emoji: emoji,
        semanticLabel: semanticLabel,
        style: style,
        size: size,
        customSize: customSize,
        state: state,
        disabled: disabled,
        loading: loading,
        loadingLabel: loadingLabel,
        progress: progress,
        themeMode: themeMode,
        onPressed: pressable ? (onPressed ?? () {}) : null,
        tooltip: tooltip,
        customStyle: customStyle,
        metrics: metrics,
        spinnerMetrics: spinnerMetrics,
        progressBarMetrics: progressBarMetrics,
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
Widget _keyboardHost(Widget child) => themedHost(
  Shortcuts(
    shortcuts: WidgetsApp.defaultShortcuts,
    child: Actions(
      actions: WidgetsApp.defaultActions,
      child: FocusScope(autofocus: true, child: child),
    ),
  ),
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

/// Runs [body] on macOS, where the tap target grows no box, restored before
/// this returns.
Future<void> _onDesktop(Future<void> Function() body) async {
  debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
  try {
    await body();
  } finally {
    debugDefaultTargetPlatformOverride = null;
  }
}

Iterable<DecoratedBox> _boxes(WidgetTester tester) =>
    tester.widgetList<DecoratedBox>(
      find.descendant(of: _frame, matching: find.byType(DecoratedBox)),
    );

/// The fills the button paints behind its emoji, outermost first.
List<Color> _fills(WidgetTester tester) => [
  for (final box in _boxes(tester))
    if (box.decoration case StyleDecoration(:final color?)) color,
];

/// The color of the border the button paints, or null with no border.
Color? _borderColor(WidgetTester tester) {
  for (final box in _boxes(tester)) {
    if (box.decoration case BoxDecoration(:final border?)) {
      return (border as Border).top.color;
    }
  }
  return null;
}

/// The drop and inner layers the box paints, empty with none.
List<BoxShadow> _bevel(WidgetTester tester) => [
  for (final box in _boxes(tester))
    if (box.decoration case StyleDecoration(
      :final dropShadow,
      :final innerShadow,
    )) ...[
      ...?dropShadow,
      ...?innerShadow,
    ],
];

/// The look [style] draws in the theme the mounted button reads.
StratumButtonLook _look(WidgetTester tester, StratumButtonStyle style) =>
    buttonLookOf(style, StratumTheme.of(tester.element(_frame)));

/// The package default theme data of [mode].
StratumThemeData _themeOf(ThemeMode mode) =>
    mode == ThemeMode.dark ? defaultThemeSet.dark! : defaultThemeSet.light;

/// The color of the arc the busy spinner draws.
Color _arcColor(WidgetTester tester) => tester
    .widget<CircularProgressIndicator>(
      find.descendant(
        of: _spinner,
        matching: find.byType(CircularProgressIndicator),
      ),
    )
    .valueColor!
    .value!;

TextStyle _emojiStyle(WidgetTester tester) => tester.widget<Text>(_text).style!;

Color? _emojiColor(WidgetTester tester) => _emojiStyle(tester).color;

/// The color of the ring the button's tap surface paints, the last
/// `drawDRRect` under it.
Color _ringColor(WidgetTester tester) {
  late Color color;
  expect(
    tester.renderObject(
      find.descendant(of: _subject, matching: find.byType(StratumFocusBorder)),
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

/// The stroke width of the arc the busy spinner draws now.
double _arcStroke(WidgetTester tester) {
  late double width;
  expect(
    find.descendant(
      of: _subject,
      matching: find.byType(CircularProgressIndicator),
    ),
    paints..something((method, arguments) {
      if (method != #drawArc) return false;
      final paint = arguments[4] as Paint;
      if (paint.color.a == 0) return false;
      width = paint.strokeWidth;
      return true;
    }),
  );
  return width;
}

String _loadingLabel(WidgetTester tester) =>
    builtInLabelsOf(tester.element(_subject)).loadingLabel;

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

Iterable<SemanticsNode> _buttonNodes(WidgetTester tester) =>
    _semanticsNodes(tester)
        .where((node) => node.getSemanticsData().flagsCollection.isButton);

Iterable<SemanticsNode> _busyNodes(WidgetTester tester) => _semanticsNodes(
  tester,
).where((node) => node.getSemanticsData().role == SemanticsRole.loadingSpinner);

double _luminanceRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final lighter = la > lb ? la : lb;
  final darker = la > lb ? lb : la;
  return (lighter + 0.05) / (darker + 0.05);
}

Future<TestGesture> _hover(WidgetTester tester) async {
  final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await gesture.addPointer(location: Offset.zero);
  addTearDown(gesture.removePointer);
  await gesture.moveTo(tester.getCenter(_frame));
  return gesture;
}

void expectCentered(WidgetTester tester, Finder mark) {
  final center = tester.getCenter(_frame);
  final at = tester.getCenter(mark);
  expect(at.dx, closeTo(center.dx, 0.5));
  expect(at.dy, closeTo(center.dy, 0.5));
}

Finder get _tooltipBubble => find.byType(StratumSimpleTooltip);

void main() {
  group('StratumEmojiButton', () {
    for (final (size, side, glyph) in _steps) {
      for (final style in _styles) {
        testWidgets(
          'the ${size.name} ${style.name} button draws the emoji centered at '
          'a $glyph px glyph side in every state',
          (tester) async {
            await _onDesktop(() async {
              for (final state in _states) {
                await tester.pumpWidget(
                  themedHost(_widget(style: style, size: size, state: state)),
                );
                await tester.pumpAndSettle();
                expect(tester.getSize(_frame), Size.square(side));
                expect(_text, findsOneWidget, reason: state.name);
                expect(_emojiStyle(tester).fontSize, glyph);
                expectCentered(tester, _text);
              }
              await tester.pumpWidget(
                themedHost(_widget(style: style, size: size, disabled: true)),
              );
              await tester.pumpAndSettle();
              expect(_text, findsOneWidget);
              expect(_emojiStyle(tester).fontSize, glyph);
              expectCentered(tester, _text);
              await tester.pumpWidget(
                themedHost(_widget(style: style, size: size, loading: true)),
              );
              expect(_text, findsNothing);
              expect(_spinner, findsOneWidget);
              expect(tester.getSize(_spinner), Size.square(glyph));
              expect(tester.getSize(_frame), Size.square(side));
              expectCentered(tester, _spinner);
              await tester.pumpWidget(
                themedHost(
                  _widget(
                    style: style,
                    size: size,
                    loading: true,
                    progress: 0.4,
                  ),
                ),
              );
              expect(_text, findsNothing);
              expect(_bar, findsOneWidget);
              expect(tester.getSize(_bar).width, glyph);
              expect(tester.getSize(_frame), Size.square(side));
              expectCentered(tester, _bar);
            });
          },
        );
      }
    }

    for (final style in _styles) {
      testWidgets('${style.name} draws its fill and border, no emoji color', (
        tester,
      ) async {
        await tester.pumpWidget(themedHost(_widget(style: style)));
        await tester.pumpAndSettle();
        final look = _look(tester, style);
        expect(_fills(tester), [
          if (look.fill != null) isSameColorAs(look.fill!),
        ]);
        expect(
          _borderColor(tester),
          look.border == null ? isNull : isSameColorAs(look.border!),
        );
        expect(_emojiColor(tester), isNull);
      });

      testWidgets('${style.name} draws its hover fill and bevel, then its '
          'press fill with no bevel', (tester) async {
        await tester.pumpWidget(
          themedHost(_widget(style: style, state: FullWidgetState.hovered)),
        );
        await tester.pumpAndSettle();
        final look = _look(tester, style);
        expect(_fills(tester), [isSameColorAs(look.hoverFill!)]);
        expect(_bevel(tester), look.hoverBevel);
        await tester.pumpWidget(
          themedHost(_widget(style: style, state: FullWidgetState.pressed)),
        );
        await tester.pumpAndSettle();
        expect(_fills(tester), [isSameColorAs(look.pressFill!)]);
        expect(_bevel(tester), isEmpty);
      });
    }

    testWidgets('an unset style draws the outline look', (tester) async {
      await tester.pumpWidget(themedHost(_widget()));
      await tester.pumpAndSettle();
      final look = _look(tester, StratumButtonStyle.outline);
      expect(_fills(tester), [isSameColorAs(look.fill!)]);
      expect(_borderColor(tester), isSameColorAs(look.border!));
    });

    for (final style in _undrawnStyles) {
      test('the ${style.name} style asserts in debug builds', () {
        expect(
          () => _widget(style: style),
          throwsAssertionNaming('StratumEmojiButton.style'),
        );
      });
    }

    for (final (name, build) in <(String, Widget Function())>[
      ('emoji', () => _widget(emoji: '')),
      ('semanticLabel', () => _widget(semanticLabel: '')),
      ('loadingLabel', () => _widget(loadingLabel: '')),
    ]) {
      test('an empty $name asserts in debug builds', () {
        expect(build, throwsAssertionNaming('StratumEmojiButton.$name'));
      });
    }

    for (final (size, side, glyph) in _steps) {
      testWidgets('the ${size.name} size draws a $side px box and a $glyph '
          'px emoji', (tester) async {
        await _onDesktop(() async {
          await tester.pumpWidget(themedHost(_widget(size: size)));
          expect(tester.getSize(_frame), Size.square(side));
          expect(_emojiStyle(tester).fontSize, glyph);
        });
      });
    }

    for (final (size, side, glyph) in [
      (WidgetSize.extraTiny, 32.0, 16.0),
      (WidgetSize.tiny, 32.0, 16.0),
      (WidgetSize.huge, 48.0, 24.0),
      (WidgetSize.extraHuge, 48.0, 24.0),
    ]) {
      testWidgets('the undrawn ${size.name} size takes the nearest step', (
        tester,
      ) async {
        await _onDesktop(() async {
          await tester.pumpWidget(themedHost(_widget(size: size)));
          expect(tester.getSize(_frame), Size.square(side));
          expect(_emojiStyle(tester).fontSize, glyph);
        });
      });
    }

    testWidgets("the tiny and extra tiny sizes keep the small step's radius "
        'and padding', (tester) async {
      await _onDesktop(() async {
        await tester.pumpWidget(themedHost(_widget(size: WidgetSize.small)));
        final small = tester
            .widget<ContainerLayout>(
              find.descendant(
                of: _frame,
                matching: find.byType(ContainerLayout),
              ),
            )
            .style!;
        for (final size in [WidgetSize.tiny, WidgetSize.extraTiny]) {
          await tester.pumpWidget(themedHost(_widget(size: size)));
          final style = tester
              .widget<ContainerLayout>(
                find.descendant(
                  of: _frame,
                  matching: find.byType(ContainerLayout),
                ),
              )
              .style!;
          expect(style.borderRadius, small.borderRadius);
          expect(style.padding, small.padding);
        }
      });
    });

    testWidgets('an unset size draws the theme default size', (tester) async {
      await _onDesktop(() async {
        final themed = fakeTheme.copyWith(
          defaultWidgetSize: const StratumByWindowSize.all(WidgetSize.large),
        );
        await tester.pumpWidget(themedHost(_widget(), theme: themed));
        expect(tester.getSize(_frame), const Size.square(48));
        expect(_emojiStyle(tester).fontSize, 24);
      });
    });

    for (final side in [28.0, 52.0]) {
      testWidgets('a custom size of $side sets the side of the box', (
        tester,
      ) async {
        await _onDesktop(() async {
          await tester.pumpWidget(themedHost(_widget(customSize: side)));
          expect(tester.getSize(_frame), Size.square(side));
        });
      });
    }

    for (final style in _styles) {
      testWidgets('${style.name} draws no space beside its box', (
        tester,
      ) async {
        await _onDesktop(() async {
          await tester.pumpWidget(themedHost(_widget(style: style)));
          expect(find.byType(ButtonSpace), findsNothing);
          expect(tester.getSize(_subject), tester.getSize(_frame));
        });
      });
    }

    for (final (size, _, glyph) in _steps) {
      testWidgets('the ${size.name} emoji draws the Figma letter spacing of '
          '-0.006 times its side on one line', (tester) async {
        await tester.pumpWidget(themedHost(_widget(size: size)));
        final style = _emojiStyle(tester);
        expect(style.letterSpacing, closeTo(-0.006 * glyph, 1e-9));
        final text = tester.widget<Text>(_text);
        expect(text.maxLines, 1);
        expect(text.softWrap, isFalse);
      });
    }

    testWidgets('a two-emoji string keeps the box size and raises no overflow '
        'error', (tester) async {
      await _onDesktop(() async {
        await tester.pumpWidget(
          themedHost(_widget(emoji: '👍👍', size: WidgetSize.small)),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(tester.getSize(_frame), const Size.square(32));
      });
    });

    testWidgets('the emoji resolves through a color emoji family first, never '
        'the text font its ancestors name', (tester) async {
      await _onDesktop(() async {
        await tester.pumpWidget(
          themedHost(
            DefaultTextStyle(
              style: const TextStyle(
                fontFamily: 'Inter',
                fontFamilyFallback: ['Inter Fallback'],
              ),
              child: _widget(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final style = tester.widget<RichText>(_richText).text.style!;
        final families = [style.fontFamily, ...?style.fontFamilyFallback];
        expect(style.fontFamily, 'Apple Color Emoji');
        expect(families, containsAll(['Noto Color Emoji', 'Segoe UI Emoji']));
        expect(families, isNot(contains('Inter')));
        expect(families, isNot(contains('Inter Fallback')));
      });
    });

    testWidgets('an emoji drawn wider than its glyph side shrinks whole into '
        'the slot, centered, never clipped', (tester) async {
      const wide = '👍👍';
      await _onDesktop(() async {
        for (final (size, _, glyph) in _steps) {
          await tester.pumpWidget(themedHost(_widget(emoji: wide, size: size)));
          await tester.pumpAndSettle();
          final paragraph = tester.renderObject<RenderParagraph>(
            find.text(wide),
          );
          expect(
            paragraph.size.width,
            greaterThanOrEqualTo(
              paragraph.getMaxIntrinsicWidth(double.infinity),
            ),
            reason: size.name,
          );
          expect(
            tester.getRect(find.text(wide)).width,
            lessThanOrEqualTo(glyph),
          );
          expectCentered(tester, find.text(wide));
        }
      });
    });

    testWidgets(
      'a disabled button dims to the theme opacity and runs nothing',
      (tester) async {
        var presses = 0;
        await tester.pumpWidget(
          themedHost(_widget(disabled: true, onPressed: () => presses++)),
        );
        await tester.pumpAndSettle();
        await tester.tap(_subject, warnIfMissed: false);
        expect(presses, 0);
        final dimming = find
            .descendant(of: _subject, matching: find.byType(AnimatedOpacity))
            .first;
        expect(
          tester.widget<AnimatedOpacity>(dimming).opacity,
          fakeTheme.opacity.disabled,
        );
      },
    );

    testWidgets('a tap runs onPressed once', (tester) async {
      var presses = 0;
      await tester.pumpWidget(
        _keyboardHost(_widget(onPressed: () => presses++)),
      );
      await tester.tap(_frame);
      await tester.pump();
      expect(presses, 1);
    });

    for (final (name, key) in [
      ('Enter', LogicalKeyboardKey.enter),
      ('Space', LogicalKeyboardKey.space),
    ]) {
      testWidgets('$name on the focused button runs onPressed once', (
        tester,
      ) async {
        var presses = 0;
        await tester.pumpWidget(
          _keyboardHost(_widget(onPressed: () => presses++)),
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        await tester.sendKeyEvent(key);
        await tester.pump();
        expect(presses, 1);
      });
    }

    testWidgets('Escape on the focused button runs nothing', (tester) async {
      var presses = 0;
      await tester.pumpWidget(
        _keyboardHost(_widget(onPressed: () => presses++)),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(presses, 0);
    });

    testWidgets('one button node reads the label and the emoji adds none', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_widget()));
      expect(_buttonNodes(tester), hasLength(1));
      final labeled = _semanticsNodes(tester)
          .where((node) => node.getSemanticsData().label.isNotEmpty);
      expect(labeled, hasLength(1));
      expect(labeled.single.getSemanticsData().label, _label);
      expect(find.bySemanticsLabel(_emoji), findsNothing);
      expect(
        tester.getSemantics(find.bySemanticsLabel(_label)),
        matchesSemantics(
          label: _label,
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('a null onPressed leaves the idle look under a pointer, takes '
        'no Tab stop, and offers no tap action', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _keyboardHost(
          _widget(style: StratumButtonStyle.outline, pressable: false),
        ),
      );
      final look = _look(tester, StratumButtonStyle.outline);
      await _hover(tester);
      await tester.pumpAndSettle();
      expect(_bevel(tester), isEmpty);
      expect(_fills(tester), [isSameColorAs(look.fill!)]);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final data = tester
          .getSemantics(find.bySemanticsLabel(_label))
          .getSemanticsData();
      expect(data.hasAction(SemanticsAction.focus), isFalse);
      expect(data.hasAction(SemanticsAction.tap), isFalse);
      expect(
        FocusManager.instance.primaryFocus?.context
            ?.findAncestorWidgetOfExactType<StratumEmojiButton>(),
        isNull,
      );
      handle.dispose();
    });
  });

  group('StratumEmojiButton busy and progress', () {
    for (final (size, side, _) in _steps) {
      testWidgets('the ${size.name} button keeps its size while loading and '
          'with a progress', (tester) async {
        await _onDesktop(() async {
          await tester.pumpWidget(themedHost(_widget(size: size)));
          final idle = tester.getSize(_subject);
          expect(idle.width, side);
          await tester.pumpWidget(
            themedHost(_widget(size: size, loading: true)),
          );
          expect(tester.getSize(_subject), idle);
          await tester.pumpWidget(
            themedHost(_widget(size: size, loading: true, progress: 0.4)),
          );
          expect(tester.getSize(_subject), idle);
        });
      });
    }

    testWidgets('a busy button draws the spinner in place of the emoji', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(_widget(loading: true)));
      expect(_spinner, findsOneWidget);
      expect(_text, findsNothing);
      expect(_bar, findsNothing);
      expectCentered(tester, _spinner);
    });

    testWidgets('a progress value draws the bar at that fraction in place of '
        'the spinner', (tester) async {
      await tester.pumpWidget(
        themedHost(_widget(loading: true, progress: 0.4)),
      );
      expect(_bar, findsOneWidget);
      expect(_spinner, findsNothing);
      expect(_text, findsNothing);
      expect(tester.widget<LinearProgressIndicator>(_bar).value, 0.4);
    });

    testWidgets('a progress value draws nothing while the button is idle', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(_widget(progress: 0.4)));
      expect(_bar, findsNothing);
      expect(_spinner, findsNothing);
      expect(_text, findsOneWidget);
    });

    for (final (progress, bar, percent) in [
      (0.0, 0.0, '0%'),
      (1.0, 1.0, '100%'),
      (-0.5, 0.0, '0%'),
      (1.7, 1.0, '100%'),
      (double.infinity, 1.0, '100%'),
      (double.nan, null, null),
    ]) {
      testWidgets('a progress of $progress draws '
          '${bar == null ? 'the spinner with no bar' : 'a bar at $bar'} and '
          'reads ${percent ?? 'the loading label'}', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          themedHost(_widget(loading: true, progress: progress)),
        );
        expect(tester.takeException(), isNull);
        if (bar == null) {
          expect(_bar, findsNothing);
          expect(_spinner, findsOneWidget);
          expect(_busyNodes(tester).single.label, _loadingLabel(tester));
        } else {
          expect(tester.widget<LinearProgressIndicator>(_bar).value, bar);
          expect(_spinner, findsNothing);
          expect(_busyNodes(tester).single.value, percent);
        }
        handle.dispose();
      });
    }

    for (final style in _styles) {
      testWidgets('the busy ${style.name} spinner draws the Figma arc color '
          'and its bar the Figma fill on the default border track', (
        tester,
      ) async {
        await tester.pumpWidget(
          themedHost(_widget(style: style, loading: true)),
        );
        expect(
          _arcColor(tester),
          isSameColorAs(fakeTheme.color.icon.defaults.tertiary),
        );
        await tester.pumpWidget(
          themedHost(_widget(style: style, loading: true, progress: 0.4)),
        );
        final bar = tester.widget<LinearProgressIndicator>(_bar);
        expect(
          bar.color,
          isSameColorAs(fakeTheme.color.background.defaults.normalInverse),
        );
        expect(
          bar.backgroundColor,
          isSameColorAs(fakeTheme.color.border.defaults.normal),
        );
      });
    }

    testWidgets('a forced theme mode drives the fill, the '
        'spinner, and the bar over the ambient mode', (tester) async {
      Future<void> pumpIn(Widget button) => tester.pumpWidget(
        StratumThemeApplication(
          themes: defaultThemeSet,
          themeMode: ThemeMode.light,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Center(child: button),
          ),
        ),
      );
      final dark = _themeOf(ThemeMode.dark);
      final light = _themeOf(ThemeMode.light);
      await pumpIn(_widget(themeMode: ThemeMode.dark));
      expect(
        _fills(tester).single,
        isSameColorAs(dark.color.background.control.input),
      );
      expect(
        dark.color.background.control.input,
        isNot(isSameColorAs(light.color.background.control.input)),
      );
      await pumpIn(_widget(loading: true, themeMode: ThemeMode.dark));
      expect(
        _arcColor(tester),
        isSameColorAs(dark.color.icon.defaults.tertiary),
      );
      await pumpIn(
        _widget(loading: true, progress: 0.4, themeMode: ThemeMode.dark),
      );
      expect(
        tester.widget<LinearProgressIndicator>(_bar).color,
        isSameColorAs(dark.color.background.defaults.normalInverse),
      );
    });

    testWidgets('a busy button runs nothing on a tap, Enter, or Space', (
      tester,
    ) async {
      var presses = 0;
      await tester.pumpWidget(
        _keyboardHost(_widget(loading: true, onPressed: () => presses++)),
      );
      await tester.tap(_subject);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(presses, 0);
    });

    testWidgets('turning loading off restores the emoji and the input', (
      tester,
    ) async {
      var presses = 0;
      await tester.pumpWidget(
        _keyboardHost(_widget(loading: true, onPressed: () => presses++)),
      );
      await tester.pumpWidget(
        _keyboardHost(_widget(onPressed: () => presses++)),
      );
      expect(_text, findsOneWidget);
      expect(_spinner, findsNothing);
      await tester.tap(_subject);
      await tester.pump();
      expect(presses, 1);
    });

    testWidgets('a busy button with no onPressed never takes focus on Tab', (
      tester,
    ) async {
      await tester.pumpWidget(
        _keyboardHost(_widget(loading: true, pressable: false)),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(
        FocusManager.instance.primaryFocus?.context
            ?.findAncestorWidgetOfExactType<StratumEmojiButton>(),
        isNull,
      );
    });

    testWidgets('a button turned busy while focused keeps its focus, button '
        'role, and Tab stop', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_keyboardHost(_widget()));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final focused = FocusManager.instance.primaryFocus;
      expect(focused, isNotNull);
      await tester.pumpWidget(_keyboardHost(_widget(loading: true)));
      await tester.pump();
      expect(FocusManager.instance.primaryFocus, same(focused));
      expect(focused!.hasFocus, isTrue);
      expect(
        tester.getSemantics(find.bySemanticsLabel(_label)),
        matchesSemantics(
          label: _label,
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          isFocused: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(FocusManager.instance.primaryFocus!.hasFocus, isTrue);
      expect(
        tester.getSemantics(find.bySemanticsLabel(_label)),
        matchesSemantics(
          label: _label,
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          isFocused: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('screen reader: the name, then the loading label, in one '
        'button node', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_widget(loading: true)));
      expect(_buttonNodes(tester), hasLength(1));
      expect(_buttonNodes(tester).single.label, contains(_label));
      final busy = _busyNodes(tester).single;
      expect(busy.label, _loadingLabel(tester));
      final reads = tester.semantics
          .simulatedAccessibilityTraversal()
          .map((node) => node.getSemanticsData().label)
          .where((label) => label.isNotEmpty)
          .toList();
      expect(
        reads.indexWhere((read) => read.contains(_label)),
        lessThan(reads.indexOf(_loadingLabel(tester))),
      );
      handle.dispose();
    });

    testWidgets('screen reader: the name, then a given loading label', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(_widget(loading: true, loadingLabel: 'Sending')),
      );
      expect(_buttonNodes(tester).single.label, contains(_label));
      expect(_busyNodes(tester).single.label, 'Sending');
      handle.dispose();
    });

    testWidgets('screen reader: the name, then the percent while progress '
        'shows', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          _widget(loading: true, loadingLabel: 'Sending', progress: 0.4),
        ),
      );
      expect(_buttonNodes(tester), hasLength(1));
      final busy = _busyNodes(tester).single;
      expect(busy.value, '40%');
      expect(busy.label, isNot(contains('Sending')));
      handle.dispose();
    });

    testWidgets('spinnerMetrics draws the arc at its stroke in the glyph box, '
        'while a sibling with none keeps the step arc', (tester) async {
      final metrics = StratumSpinnerMetrics.of(WidgetSize.medium)
          .copyWith(side: 40, stroke: 4);
      await tester.pumpWidget(
        themedHost(
          _widget(
            size: WidgetSize.medium,
            loading: true,
            spinnerMetrics: metrics,
          ),
        ),
      );
      expect(tester.getSize(_spinner), const Size.square(20));
      expect(_arcStroke(tester), 4);
      await tester.pumpWidget(
        themedHost(_widget(size: WidgetSize.medium, loading: true)),
      );
      expect(_arcStroke(tester), 2);
    });

    testWidgets('progressBarMetrics draws the bar at its thickness across the '
        'glyph box, while a sibling with none keeps the small step', (
      tester,
    ) async {
      final metrics = StratumProgressBarMetrics.of(WidgetSize.small)
          .copyWith(thickness: 6);
      await tester.pumpWidget(
        themedHost(
          _widget(
            size: WidgetSize.medium,
            loading: true,
            progress: 0.4,
            progressBarMetrics: metrics,
          ),
        ),
      );
      expect(tester.widget<LinearProgressIndicator>(_bar).minHeight, 6);
      expect(tester.getSize(_bar).width, 20);
      await tester.pumpWidget(
        themedHost(
          _widget(size: WidgetSize.medium, loading: true, progress: 0.4),
        ),
      );
      expect(tester.widget<LinearProgressIndicator>(_bar).minHeight, 2);
    });
  });

  group('StratumEmojiButton metrics', () {
    testWidgets('metrics with another side and glyph side draw them, while a '
        'sibling with none keeps the step', (tester) async {
      await _onDesktop(() async {
        const metrics = StratumIconButtonMetrics(side: 60, glyphSide: 30);
        await tester.pumpWidget(
          themedHost(_widget(size: WidgetSize.medium, metrics: metrics)),
        );
        expect(tester.getSize(_frame), const Size.square(60));
        expect(_emojiStyle(tester).fontSize, 30);
        await tester.pumpWidget(themedHost(_widget(size: WidgetSize.medium)));
        await tester.pumpAndSettle();
        expect(tester.getSize(_frame), const Size.square(40));
        expect(_emojiStyle(tester).fontSize, 20);
      });
    });

    testWidgets('a custom style side and glyph side win over the step', (
      tester,
    ) async {
      await _onDesktop(() async {
        await tester.pumpWidget(
          themedHost(
            _widget(
              customStyle: const StratumIconButtonCustomStyle(
                side: 64,
                glyphSide: 32,
              ),
            ),
          ),
        );
        expect(tester.getSize(_frame), const Size.square(64));
        expect(_emojiStyle(tester).fontSize, 32);
      });
    });

    testWidgets('a custom style background and border color replace the '
        "style's", (tester) async {
      const background = Color(0xFF123456);
      const border = Color(0xFF654321);
      await tester.pumpWidget(
        themedHost(
          _widget(
            customStyle: const StratumIconButtonCustomStyle(
              background: background,
              borderColor: border,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(_fills(tester), [isSameColorAs(background)]);
      expect(_borderColor(tester), isSameColorAs(border));
    });
  });

  group('StratumEmojiButton tooltip', () {
    setUp(() {
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(
        () => FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );
    });

    for (final tooltip in <String?>[null, 'Like this post', '']) {
      final shown = tooltip ?? _label;
      final what = switch (tooltip) {
        null => 'its name',
        '' => 'an empty text',
        _ => 'a set text',
      };
      testWidgets('screen reader: a pointer rest with $what as the tooltip '
          'reads one button node by its name once, the emoji adds no node', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(themedHost(_widget(tooltip: tooltip)));

        await restOnTooltip(tester, _hover);

        expect(tester.takeException(), isNull);
        if (tooltip == '') {
          expect(_tooltipBubble, findsNothing);
        } else {
          expect(_tooltipBubble, findsOneWidget);
          expect(tooltipBubbleText(shown), findsOneWidget);
          expect(
            tooltipBubbleText(_label),
            tooltip == null ? findsOneWidget : findsNothing,
          );
        }
        expect(_buttonNodes(tester), hasLength(1));
        final readings = tooltipReadings(_semanticsNodes(tester));
        expect(readings, hasLength(1));
        expect(readings.single.label, _label);
        expect(readings.single.tooltip, tooltip ?? '');
        handle.dispose();
      });
    }

    testWidgets('keyboard and focus: the first Escape closes only the tooltip, '
        'the next reaches the surface, and focus stays on the button', (
      tester,
    ) async {
      var surfaceEscapes = 0;
      await tester.pumpWidget(
        escapeOwningHost(_widget(), onEscape: () => surfaceEscapes++),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(_tooltipBubble, findsOneWidget);
      final focused = FocusManager.instance.primaryFocus;
      expect(
        focused?.context?.findAncestorWidgetOfExactType<StratumEmojiButton>(),
        isNotNull,
      );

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
  });

  group('StratumEmojiButton accessibility gate', () {
    testWidgets(
      'mouse cursor: the basic cursor on a native desktop, enabled or '
      'loading, the forbidden cursor while disabled',
      (tester) async {
        await _onDesktop(() async {
          Future<SystemMouseCursor> cursor({
            bool disabled = false,
            bool loading = false,
          }) async {
            await tester.pumpWidget(
              themedHost(
                withCursorSentinel(
                  _widget(disabled: disabled, loading: loading),
                ),
              ),
            );
            await tester.pump(const Duration(seconds: 1));
            return cursorAt(tester, tester.getCenter(_subject));
          }

          expect(await cursor(), SystemMouseCursors.basic);
          expect(await cursor(loading: true), SystemMouseCursors.basic);
          expect(await cursor(disabled: true), SystemMouseCursors.forbidden);
        });
      },
    );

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

    testWidgets(
      'keyboard and focus: Tab reaches the button and shows the ring',
      (tester) async {
        await tester.pumpWidget(_keyboardHost(_widget()));
        final idle = _ringColor(tester);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        expect(_ringColor(tester), isNot(isSameColorAs(idle)));
        expect(_ringColor(tester), isSameColorAs(fakeTheme.focus.outsideColor));
      },
    );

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
          await _hover(tester);
          await tester.pump();
          final look = _look(tester, StratumButtonStyle.outline);
          expect(_fills(tester), [
            isSameColorAs(reduced ? look.hoverFill! : look.fill!),
          ]);
        },
      );
    }

    testWidgets('reduced motion: the spinner stops on a still frame', (
      tester,
    ) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: themedHost(_widget(loading: true)),
        ),
      );
      final indicator = tester.widget<CircularProgressIndicator>(
        find.descendant(
          of: _spinner,
          matching: find.byType(CircularProgressIndicator),
        ),
      );
      expect(indicator.value, isNotNull);
      expect(tester.hasRunningAnimations, isFalse);
    });

    for (final (_, side, glyph) in _steps) {
      testWidgets('text scale: the emoji rect and the box keep their sides '
          'at twice the text size on the $side px step', (tester) async {
        await _onDesktop(() async {
          final size = _steps.firstWhere((step) => step.$2 == side).$1;
          await tester.pumpWidget(themedHost(_widget(size: size)));
          await tester.pumpAndSettle();
          final emoji = tester.getRect(_text);
          final box = tester.getRect(_frame);
          tester.platformDispatcher.textScaleFactorTestValue = 2;
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          await tester.pumpWidget(themedHost(_widget(size: size)));
          await tester.pumpAndSettle();
          expect(MediaQuery.textScalerOf(tester.element(_text)).scale(10), 20);
          expect(tester.takeException(), isNull);
          expect(tester.getRect(_text), emoji);
          expect(
            tester.renderObject<RenderParagraph>(_text).textScaler.scale(glyph),
            glyph,
          );
          expect(tester.getRect(_frame), box);
          expect(_emojiStyle(tester).fontSize, glyph);
        });
      });
    }

    testWidgets(
      'text scale: twice the text size at a custom size between two steps '
      'keeps the emoji rect and the box with no clipping or overflow',
      (tester) async {
        await _onDesktop(() async {
          Future<(Rect, Rect)> rects(TextScaler scaler) async {
            await tester.pumpWidget(
              MediaQuery(
                data: MediaQueryData(textScaler: scaler),
                child: themedHost(_widget(customSize: 44)),
              ),
            );
            await tester.pumpAndSettle();
            return (tester.getRect(_frame), tester.getRect(_text));
          }

          final plain = await rects(TextScaler.noScaling);
          final scaled = await rects(const TextScaler.linear(2));
          expect(tester.takeException(), isNull);
          expect(tester.getSize(_frame), const Size.square(44));
          expect(scaled, plain);
          expect(plain.$1.contains(plain.$2.topLeft), isTrue);
          expect(plain.$1.contains(plain.$2.bottomRight), isTrue);
        });
      },
    );

    for (final (platform, minimum) in [
      (TargetPlatform.iOS, 44.0),
      (TargetPlatform.android, 48.0),
      (TargetPlatform.macOS, 24.0),
    ]) {
      for (final (size, side, _) in _steps) {
        testWidgets('target size: the ${size.name} button grows its target to '
            '$minimum px on ${platform.name} and draws its $side px side', (
          tester,
        ) async {
          debugDefaultTargetPlatformOverride = platform;
          addTearDown(() => debugDefaultTargetPlatformOverride = null);
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(themedHost(_widget(size: size)));
          final target = tester.getSize(_frame);
          expect(target.width, math.max(side, minimum));
          expect(target.height, math.max(side, minimum));
          await expectLater(
            tester,
            meetsGuideline(switch (platform) {
              TargetPlatform.iOS => iOSTapTargetGuideline,
              TargetPlatform.android => androidTapTargetGuideline,
              _ => const MinimumTapTargetGuideline(
                size: Size(24, 24),
                link: '',
              ),
            }),
          );
          handle.dispose();
        });
      }
    }

    testWidgets(
      'screen reader: one button node reads the label with its enabled state',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(themedHost(_widget()));
        expect(find.bySemanticsLabel(_label), findsOneWidget);
        expect(
          tester.getSemantics(find.bySemanticsLabel(_label)),
          matchesSemantics(
            label: _label,
            isButton: true,
            hasEnabledState: true,
            isEnabled: true,
            isFocusable: true,
            hasTapAction: true,
            hasFocusAction: true,
          ),
        );
        handle.dispose();
      },
    );

    testWidgets('screen reader: the focused button reads focused', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_keyboardHost(_widget()));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(
        tester.getSemantics(find.bySemanticsLabel(_label)),
        matchesSemantics(
          label: _label,
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          isFocused: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('screen reader: the disabled button reads disabled', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_widget(disabled: true)));
      expect(
        tester.getSemantics(find.bySemanticsLabel(_label)),
        matchesSemantics(
          label: _label,
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
        ),
      );
      handle.dispose();
    });

    testWidgets('contrast in every theme: the busy bar meets 3:1 on its fill', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final themes = {
        'light': defaultThemeSet.light,
        'dark': defaultThemeSet.dark,
        'highContrastLight': defaultThemeSet.highContrastLight,
        'highContrastDark': defaultThemeSet.highContrastDark,
      };
      final failures = <String>[];
      void check(String name, Color mark, Color fill) {
        final ratio = _luminanceRatio(Color.alphaBlend(mark, fill), fill);
        if (ratio < 3) failures.add('$name ${ratio.toStringAsFixed(2)}');
      }

      for (final MapEntry(key: themeName, value: theme) in themes.entries) {
        if (theme == null) continue;
        final page = theme.color.background.defaults.normal;
        Color fillOf() {
          final fills = _fills(tester);
          return fills.isEmpty ? page : Color.alphaBlend(fills.single, page);
        }

        for (final style in _styles) {
          final name = '$themeName ${style.name}';
          await tester.pumpWidget(
            _pageHost(
              _widget(style: style, loading: true, progress: 0.4),
              theme: theme,
            ),
          );
          await tester.pump(const Duration(seconds: 1));
          final bar = tester.widget<LinearProgressIndicator>(_bar);
          check('$name bar', bar.color!, fillOf());
        }
      }
      expect(failures, isEmpty);
      handle.dispose();
    });

    testWidgets(
      'color-only meaning: the busy mark shows its spinner shape and bar '
      'length under high contrast',
      (tester) async {
        await tester.pumpWidget(_highContrastHost(_widget(loading: true)));
        expect(_spinner, findsOneWidget);
        await tester.pumpWidget(
          _highContrastHost(_widget(loading: true, progress: 0.25)),
        );
        expect(tester.widget<LinearProgressIndicator>(_bar).value, 0.25);
        await tester.pumpWidget(_highContrastHost(_widget()));
        expect(_text, findsOneWidget);
        expect(find.bySemanticsLabel(_label), findsOneWidget);
      },
    );

    testWidgets('pointer and drag: a tap and Enter run the same action', (
      tester,
    ) async {
      var presses = 0;
      await tester.pumpWidget(
        _keyboardHost(_widget(onPressed: () => presses++)),
      );
      await tester.tap(_frame);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(presses, 2);
    });

    testWidgets(
      'theme look: the fill differs between the light and dark themes',
      (tester) async {
        Future<Color> fill(StratumThemeData theme) async {
          await tester.pumpWidget(
            _pageHost(_widget(style: StratumButtonStyle.shaded), theme: theme),
          );
          await tester.pumpAndSettle();
          return _fills(tester).single;
        }

        final light = await fill(defaultThemeSet.light);
        expect(await fill(defaultThemeSet.dark!), isNot(isSameColorAs(light)));
      },
    );

    testWidgets(
      'custom style: a foreground leaves the emoji its own color at rest and '
      'hovered',
      (tester) async {
        for (final state in [FullWidgetState.normal, FullWidgetState.hovered]) {
          await tester.pumpWidget(
            themedHost(
              _widget(
                state: state,
                customStyle: const StratumIconButtonCustomStyle(
                  foreground: Color(0xFF654321),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(_emojiColor(tester), isNull);
        }
      },
    );
  });
}
