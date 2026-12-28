import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ground_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_ground/media_ground_look.dart';
import 'package:flutter_stratum_ui/src/components/common/model/modal_close_button/stratum_modal_close_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/modal_close_button/stratum_modal_close_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button_frame.dart';
import 'package:flutter_stratum_ui/src/components/control/modal_close_button/modal_close_button.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/simple_tooltip.dart';
import 'package:flutter_stratum_ui/src/themes/config/by_window_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_bars.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/assertion_matchers.dart';
import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/media_ground_pictures.dart';
import '../tooltip_test_helpers.dart';

const _label = 'Close settings';

/// The platforms whose host draws the close glyph, and those that draw the
/// "ESC" hint.
const List<TargetPlatform> _glyphPlatforms = [
  TargetPlatform.iOS,
  TargetPlatform.android,
];
const List<TargetPlatform> _hintPlatforms = [
  TargetPlatform.macOS,
  TargetPlatform.windows,
  TargetPlatform.linux,
];

Finder get _subject => find.byType(StratumModalCloseButton);
Finder get _frame => find.byType(IconButtonFrame);
Finder get _glyph => find.byIcon(PhosphorIconsRegular.x);
Finder get _hint => find.text('ESC');

/// The square box the "ESC" text fits into.
Finder get _hintBox =>
    find.ancestor(of: find.byType(Text), matching: find.byType(SizedBox)).first;

Widget _widget({
  String semanticLabel = _label,
  String? escLabel,
  bool showEscHint = true,
  WidgetSize? size,
  double? customSize,
  FullWidgetState state = FullWidgetState.normal,
  bool disabled = false,
  VoidCallback? onPressed,
  bool pressable = true,
  String? tooltip,
  StratumModalCloseButtonCustomStyle? customStyle,
  ThemeMode? themeMode,
  StratumModalCloseButtonMetrics? metrics,
}) => StratumModalCloseButton(
  semanticLabel: semanticLabel,
  escLabel: escLabel,
  showEscHint: showEscHint,
  size: size,
  customSize: customSize,
  state: state,
  disabled: disabled,
  themeMode: themeMode,
  onPressed: pressable ? (onPressed ?? () {}) : null,
  tooltip: tooltip,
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
Widget _keyboardHost(Widget child) => themedHost(
  Shortcuts(
    shortcuts: WidgetsApp.defaultShortcuts,
    child: Actions(
      actions: WidgetsApp.defaultActions,
      child: FocusScope(autofocus: true, child: child),
    ),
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

Iterable<DecoratedBox> _boxes(WidgetTester tester) =>
    tester.widgetList<DecoratedBox>(
      find.descendant(of: _frame, matching: find.byType(DecoratedBox)),
    );

/// The fills the button paints behind its glyph, outermost first.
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

/// The drop layers the box paints, empty with none.
List<BoxShadow> _bevel(WidgetTester tester) => [
  for (final box in _boxes(tester))
    if (box.decoration case StyleDecoration(:final dropShadow?)) ...dropShadow,
];

/// The color of the close glyph, or of the "ESC" text when that shows.
Color _glyphColor(WidgetTester tester) {
  if (_glyph.evaluate().isNotEmpty) return tester.widget<Icon>(_glyph).color!;
  return tester.widget<Text>(_hint).style!.color!;
}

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

/// The rest glyph color of [theme]: the secondary icon color.
Color _rest(StratumThemeData theme) => theme.color.icon.defaults.secondary;

/// The hovered and pressed glyph color of [theme]: the primary icon color.
Color _active(StratumThemeData theme) => theme.color.icon.defaults.primary;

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

Finder get _tooltipBubble => find.byType(StratumSimpleTooltip);

const _white = Color(0xFFFFFFFF);
const _black = Color(0xFF000000);

/// The pictures a button on a ground is checked over, each with the colors it
/// holds under the button.
final _pictures = <String, (Widget Function(), List<Color>)>{
  'white': (() => solidPicture(_white), [_white]),
  'black': (() => solidPicture(_black), [_black]),
  'half white, half black': (
    () => splitPicture(top: _white, bottom: _black),
    [_white, _black],
  ),
};

/// Shows [button] in the middle of a ground on [picture], and gives the look
/// of its own spot once the picture is read.
Future<MediaGroundLook Function()> _showOnPicture(
  WidgetTester tester,
  Widget button, {
  required Widget picture,
  StratumThemeData? theme,
}) async {
  late MediaGroundLook spot;
  await tester.pumpWidget(
    themedHost(
      SizedBox.square(
        dimension: 240,
        child: MediaGround(
          media: picture,
          child: Center(
            child: Builder(
              builder: (context) {
                spot = MediaGround.maybeOf(context)!;
                return button;
              },
            ),
          ),
        ),
      ),
      theme: theme ?? defaultThemeSet.light,
    ),
  );
  await settleMediaGround(tester);
  await tester.pumpAndSettle();
  return () => spot;
}

void main() {
  group('StratumModalCloseButton', () {
    testWidgets('one look draws no fill, no border, and the secondary glyph', (
      tester,
    ) async {
      await _withTargetPlatform(TargetPlatform.iOS, () async {
        await tester.pumpWidget(themedHost(_widget()));
        await tester.pumpAndSettle();
        expect(_fills(tester).every((fill) => fill.a == 0), isTrue);
        expect(_borderColor(tester), isNull);
        expect(_bevel(tester), isEmpty);
        expect(_glyphColor(tester), isSameColorAs(_rest(fakeTheme)));
      });
    });

    test('an empty semanticLabel asserts in debug builds', () {
      expect(
        () => _widget(semanticLabel: ''),
        throwsAssertionNaming('StratumModalCloseButton.semanticLabel'),
      );
    });

    test('an empty escLabel asserts in debug builds', () {
      expect(
        () => _widget(escLabel: ''),
        throwsAssertionNaming('StratumModalCloseButton.escLabel'),
      );
    });

    for (final (size, side, glyph) in [
      (WidgetSize.small, 28.0, 16.0),
      (WidgetSize.medium, 36.0, 20.0),
      (WidgetSize.extraTiny, 28.0, 16.0),
      (WidgetSize.large, 36.0, 20.0),
      (WidgetSize.extraHuge, 36.0, 20.0),
    ]) {
      testWidgets(
        'a ${size.name} size draws the $side px box and a $glyph px glyph',
        (tester) async {
          await _withTargetPlatform(TargetPlatform.macOS, () async {
            await tester.pumpWidget(themedHost(_widget(size: size)));
            expect(tester.getSize(_frame), Size.square(side));
            expect(tester.getSize(_hintBox), Size.square(glyph));
          });
          await _withTargetPlatform(TargetPlatform.iOS, () async {
            await tester.pumpWidget(themedHost(_widget(size: size)));
            expect(tester.getSize(_glyph), Size.square(glyph));
          });
        },
      );
    }

    testWidgets('an unset size takes the theme default widget size', (
      tester,
    ) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        final themed = fakeTheme.copyWith(
          defaultWidgetSize: const StratumByWindowSize.all(WidgetSize.small),
        );
        await tester.pumpWidget(themedHost(_widget(), theme: themed));
        expect(tester.getSize(_frame), const Size.square(28));
      });
    });

    for (final side in [24.0, 52.0]) {
      testWidgets('a custom size of $side sets the side of the box', (
        tester,
      ) async {
        await _withTargetPlatform(TargetPlatform.macOS, () async {
          await tester.pumpWidget(themedHost(_widget(customSize: side)));
          expect(tester.getSize(_frame), Size.square(side));
        });
      });
    }

    testWidgets('metrics retune the box and the glyph of one button', (
      tester,
    ) async {
      Widget retuned() => _widget(
        metrics: const StratumModalCloseButtonMetrics(side: 52, glyphSide: 24),
      );
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(themedHost(retuned()));
        expect(tester.getSize(_frame), const Size.square(52));
        expect(tester.getSize(_hintBox), const Size.square(24));
      });
      await _withTargetPlatform(TargetPlatform.iOS, () async {
        await tester.pumpWidget(themedHost(retuned()));
        expect(tester.getSize(_glyph), const Size.square(24));
      });
    });

    for (final platform in _glyphPlatforms) {
      for (final state in [
        FullWidgetState.normal,
        FullWidgetState.hovered,
        FullWidgetState.pressed,
      ]) {
        testWidgets(
          'under ${platform.name} the ${state.name} frame draws the close '
          'glyph and no hint',
          (tester) async {
            await _withTargetPlatform(platform, () async {
              await tester.pumpWidget(themedHost(_widget(state: state)));
              await tester.pumpAndSettle();
              expect(_glyph, findsOneWidget);
              expect(_hint, findsNothing);
              expect(
                _glyphColor(tester),
                isSameColorAs(
                  state == FullWidgetState.normal
                      ? _rest(fakeTheme)
                      : _active(fakeTheme),
                ),
              );
            });
          },
        );
      }
    }

    for (final platform in _hintPlatforms) {
      for (final (state, fill) in [
        (FullWidgetState.normal, null),
        (FullWidgetState.hovered, fakeTheme.color.state.hoverLight),
        (FullWidgetState.pressed, fakeTheme.color.state.pressLight),
      ]) {
        testWidgets(
          'under ${platform.name} the ${state.name} frame draws the ESC hint '
          'and no close glyph',
          (tester) async {
            await _withTargetPlatform(platform, () async {
              await tester.pumpWidget(themedHost(_widget(state: state)));
              await tester.pumpAndSettle();
              expect(_hint, findsOneWidget);
              expect(_glyph, findsNothing);
              expect(
                _glyphColor(tester),
                isSameColorAs(
                  fill == null ? _rest(fakeTheme) : _active(fakeTheme),
                ),
              );
              if (fill == null) {
                expect(_fills(tester).every((color) => color.a == 0), isTrue);
              } else {
                expect(_fills(tester), [isSameColorAs(fill)]);
              }
              expect(_bevel(tester), isEmpty);
            });
          },
        );
      }
    }

    for (final platform in _hintPlatforms) {
      testWidgets('under ${platform.name} the hint stays on by default', (
        tester,
      ) async {
        await _withTargetPlatform(platform, () async {
          await tester.pumpWidget(themedHost(_widget()));
          expect(_hint, findsOneWidget);
          expect(_glyph, findsNothing);
        });
      });

      testWidgets(
        'under ${platform.name} the hint off draws the X and no ESC text',
        (tester) async {
          await _withTargetPlatform(platform, () async {
            await tester.pumpWidget(themedHost(_widget(showEscHint: false)));
            expect(_glyph, findsOneWidget);
            expect(_hint, findsNothing);
          });
        },
      );
    }

    testWidgets('a pointer over the button draws the hovered frame', (
      tester,
    ) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(themedHost(_widget()));
        await _hover(tester);
        await tester.pumpAndSettle();
        expect(_fills(tester), [
          isSameColorAs(fakeTheme.color.state.hoverLight),
        ]);
        expect(_glyphColor(tester), isSameColorAs(_active(fakeTheme)));
      });
    });

    testWidgets('an escLabel shows in place of the built-in entry', (
      tester,
    ) async {
      await _withTargetPlatform(TargetPlatform.windows, () async {
        await tester.pumpWidget(themedHost(_widget(escLabel: 'Esc')));
        expect(find.text('Esc'), findsOneWidget);
        expect(_hint, findsNothing);
      });
    });

    testWidgets('the hint keeps the glyph box and never wraps', (tester) async {
      await _withTargetPlatform(TargetPlatform.linux, () async {
        await tester.pumpWidget(
          themedHost(_widget(escLabel: 'Escape the dialog now')),
        );
        expect(tester.takeException(), isNull);
        final box = tester.getRect(_frame);
        expect(box.contains(tester.getRect(find.byType(Text)).topLeft), isTrue);
        expect(tester.getRect(find.byType(Text)).width, lessThanOrEqualTo(20));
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
      await tester.pumpWidget(themedHost(_widget(onPressed: () => presses++)));
      await tester.tap(_frame);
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
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          _keyboardHost(_widget(onPressed: () => presses++)),
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pump();
        expect(presses, 0);
      });
    });

    for (final platform in [..._glyphPlatforms, ..._hintPlatforms]) {
      for (final escLabel in <String?>[null, 'Esc']) {
        testWidgets(
          'under ${platform.name} with escLabel $escLabel one button node '
          'reads only the semantic label',
          (tester) async {
            final handle = tester.ensureSemantics();
            await _withTargetPlatform(platform, () async {
              await tester.pumpWidget(themedHost(_widget(escLabel: escLabel)));
              expect(_buttonNodes(tester), hasLength(1));
              final labeled = _semanticsNodes(tester)
                  .where((node) => node.getSemanticsData().label.isNotEmpty);
              expect(labeled, hasLength(1));
              expect(labeled.single.getSemanticsData().label, _label);
            });
            handle.dispose();
          },
        );
      }
    }

    testWidgets('a null onPressed leaves the idle look under a pointer, takes '
        'no Tab stop, and offers no tap action', (tester) async {
      final handle = tester.ensureSemantics();
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(_keyboardHost(_widget(pressable: false)));
        await _hover(tester);
        await tester.pumpAndSettle();
        expect(_fills(tester).every((color) => color.a == 0), isTrue);
        expect(_glyphColor(tester), isSameColorAs(_rest(fakeTheme)));
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        final data = tester
            .getSemantics(find.bySemanticsLabel(_label))
            .getSemanticsData();
        expect(data.hasAction(SemanticsAction.focus), isFalse);
        expect(data.hasAction(SemanticsAction.tap), isFalse);
      });
      handle.dispose();
    });
  });

  group('StratumModalCloseButton tooltip', () {
    setUp(() {
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(
        () => FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );
    });

    for (final tooltip in <String?>[null, 'Close the settings dialog', '']) {
      final shown = tooltip ?? _label;
      final what = switch (tooltip) {
        null => 'its name',
        '' => 'an empty text',
        _ => 'a set text',
      };
      testWidgets('screen reader: a pointer rest with $what as the tooltip '
          'reads one button node by its name once', (tester) async {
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

    testWidgets('screen reader: the "ESC" hint adds no node and is never read '
        'while the tooltip shows', (tester) async {
      final handle = tester.ensureSemantics();
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(themedHost(_widget()));

        await restOnTooltip(tester, _hover);

        expect(_hint, findsOneWidget);
        expect(tooltipBubbleText(_label), findsOneWidget);
        expect(_buttonNodes(tester), hasLength(1));
        final readings = tooltipReadings(_semanticsNodes(tester));
        expect(readings, hasLength(1));
        expect(readings.single.label, _label);
      });
      handle.dispose();
    });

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
        focused?.context
            ?.findAncestorWidgetOfExactType<StratumModalCloseButton>(),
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

  group('StratumModalCloseButton accessibility gate', () {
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
              child: themedHost(_widget()),
            ),
          );
          await _hover(tester);
          await tester.pump();
          final hovered = fakeTheme.color.state.hoverLight;
          if (reduced) {
            expect(_fills(tester), [isSameColorAs(hovered)]);
          } else {
            expect(_fills(tester), isNot(contains(isSameColorAs(hovered))));
          }
        },
      );
    }

    testWidgets(
      'text scale: the ESC hint keeps its rect at twice the text size',
      (tester) async {
        await _withTargetPlatform(TargetPlatform.macOS, () async {
          Future<Rect> hintRect(TextScaler scaler) async {
            await tester.pumpWidget(
              MediaQuery(
                data: MediaQueryData(textScaler: scaler),
                child: themedHost(_widget(size: WidgetSize.medium)),
              ),
            );
            expect(tester.takeException(), isNull);
            return tester.getRect(_hint);
          }

          final plain = await hintRect(TextScaler.noScaling);
          final scaled = await hintRect(const TextScaler.linear(2));
          expect(scaled, plain);
          expect(tester.getSize(_frame), const Size.square(36));
        });
      },
    );

    testWidgets('target size: the target meets the platform size', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_widget()));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(
        tester,
        meetsGuideline(
          const MinimumTapTargetGuideline(size: Size(24, 24), link: ''),
        ),
      );
      handle.dispose();
    });

    testWidgets(
      'mouse cursor: the button shows the cursor a plain tap surface shows, '
      'a disabled one the forbidden cursor',
      (tester) async {
        final plain = await plainInkWellCursor(tester, themedHost);
        for (final (disabled, cursor) in [
          (false, plain),
          (true, SystemMouseCursors.forbidden),
        ]) {
          await tester.pumpWidget(
            themedHost(withCursorSentinel(_widget(disabled: disabled))),
          );
          expect(await cursorAt(tester, tester.getCenter(_subject)), cursor);
        }
      },
    );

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

    final themes = {
      'light': defaultThemeSet.light,
      'dark': defaultThemeSet.dark,
      'high-contrast light': defaultThemeSet.highContrastLight,
      'high-contrast dark': defaultThemeSet.highContrastDark,
    };

    /// The glyph-to-surface ratio of each frame in every bundled theme.
    Future<Map<String, double>> measure(WidgetTester tester) async {
      final ratios = <String, double>{};
      for (final MapEntry(key: name, value: theme) in themes.entries) {
        final data = theme!;
        final page = data.color.background.defaults.normal;
        await tester.pumpWidget(_pageHost(_widget(), theme: data));
        await tester.pumpAndSettle();
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        for (final (frame, tier, glyph) in [
          ('rest', null, _rest(data)),
          ('hovered', data.color.state.hoverLight, _active(data)),
          ('pressed', data.color.state.pressLight, _active(data)),
        ]) {
          final under = tier == null ? page : Color.alphaBlend(tier, page);
          ratios['$frame in $name'] = _luminanceRatio(
            Color.alphaBlend(glyph, under),
            under,
          );
        }
      }
      return ratios;
    }

    testWidgets(
      'contrast in every theme: the rest, hovered, and pressed glyph meets '
      '3:1 over the page fill in every bundled theme',
      (tester) async {
        final handle = tester.ensureSemantics();
        final ratios = await measure(tester);
        expect(ratios, hasLength(12));
        expect({
          for (final MapEntry(:key, :value) in ratios.entries)
            if (value < 3) key: value,
        }, isEmpty);
        handle.dispose();
      },
    );

    testWidgets(
      'color-only meaning: the button shows a glyph or a hint and a name '
      'under high contrast',
      (tester) async {
        final handle = tester.ensureSemantics();
        for (final platform in [TargetPlatform.iOS, TargetPlatform.macOS]) {
          await _withTargetPlatform(platform, () async {
            await tester.pumpWidget(
              StratumThemeApplication(
                themes: defaultThemeSet,
                themeMode: ThemeMode.light,
                highContrast: StratumHighContrastMode.on,
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Center(child: _widget()),
                ),
              ),
            );
            expect(_glyph.evaluate().length + _hint.evaluate().length, 1);
            expect(find.bySemanticsLabel(_label), findsOneWidget);
          });
        }
        handle.dispose();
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
      'theme look: the glyph color differs between the light and dark themes',
      (tester) async {
        Future<Color> glyph(StratumThemeData theme) async {
          await tester.pumpWidget(_pageHost(_widget(), theme: theme));
          await tester.pumpAndSettle();
          return _glyphColor(tester);
        }

        final light = await glyph(defaultThemeSet.light);
        expect(await glyph(defaultThemeSet.dark!), isNot(isSameColorAs(light)));
      },
    );

    testWidgets(
      'custom style: a foreground replaces the rest and the hovered glyph '
      'color',
      (tester) async {
        const color = Color(0xFF654321);
        for (final platform in [TargetPlatform.iOS, TargetPlatform.macOS]) {
          await _withTargetPlatform(platform, () async {
            for (final state in [
              FullWidgetState.normal,
              FullWidgetState.hovered,
            ]) {
              await tester.pumpWidget(
                themedHost(
                  _widget(
                    state: state,
                    customStyle: const StratumModalCloseButtonCustomStyle(
                      foreground: color,
                    ),
                  ),
                ),
              );
              await tester.pumpAndSettle();
              expect(_glyphColor(tester), isSameColorAs(color));
            }
          });
        }
      },
    );

    testWidgets(
      'custom style: one set field shows and the others keep the theme default',
      (tester) async {
        await _withTargetPlatform(TargetPlatform.macOS, () async {
          await tester.pumpWidget(
            themedHost(
              _widget(
                size: WidgetSize.medium,
                customStyle: const StratumModalCloseButtonCustomStyle(side: 64),
              ),
            ),
          );
          expect(tester.getSize(_frame), const Size.square(64));
          expect(tester.getSize(_hintBox), const Size.square(20));
          await tester.pumpWidget(
            themedHost(
              _widget(
                size: WidgetSize.medium,
                customStyle: const StratumModalCloseButtonCustomStyle(
                  background: Color(0xFF654321),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(_fills(tester), [isSameColorAs(const Color(0xFF654321))]);
          expect(tester.getSize(_frame), const Size.square(36));
          expect(_glyphColor(tester), isSameColorAs(_rest(fakeTheme)));
        });
      },
    );
  });

  group('StratumModalCloseButton on a picture', () {
    for (final platform in [TargetPlatform.iOS, TargetPlatform.macOS]) {
      testWidgets('the close glyph and the ESC text each take the look fill '
          'and glyph color: ${platform.name}', (tester) async {
        final handle = tester.ensureSemantics();
        await _withTargetPlatform(platform, () async {
          final spot = await _showOnPicture(
            tester,
            _widget(),
            picture: solidPicture(_black),
          );

          expect(
            platform == TargetPlatform.iOS ? _glyph : _hint,
            findsOneWidget,
          );
          expect(_fills(tester), [isSameColorAs(spot().fill)]);
          expect(_glyphColor(tester), isSameColorAs(spot().content));
          expect(find.bySemanticsLabel('ESC'), findsNothing);
        });
        handle.dispose();
      });
    }

    testWidgets(
      'a hover and a press darken the fill and keep the glyph color',
      (tester) async {
        await _withTargetPlatform(TargetPlatform.iOS, () async {
          final spot = await _showOnPicture(
            tester,
            _widget(),
            picture: solidPicture(_white),
          );
          final gesture = await _hover(tester);
          await tester.pumpAndSettle();
          expect(_fills(tester), [isSameColorAs(spot().hoverFill)]);
          expect(_glyphColor(tester), isSameColorAs(spot().content));

          await gesture.down(tester.getCenter(_frame));
          await tester.pump(kPressTimeout);
          await tester.pumpAndSettle();
          expect(_fills(tester), [isSameColorAs(spot().pressFill)]);
          expect(_glyphColor(tester), isSameColorAs(spot().content));
          await gesture.up();
        });
      },
    );

    testWidgets(
      'a translucent custom background, and a custom foreground, each '
      'win over the look',
      (tester) async {
        const own = Color(0x80FF0000);
        var spot = await _showOnPicture(
          tester,
          _widget(
            customStyle: const StratumModalCloseButtonCustomStyle(
              background: own,
            ),
          ),
          picture: solidPicture(_black),
        );
        expect(_fills(tester), [isSameColorAs(own)]);
        expect(_glyphColor(tester), isSameColorAs(spot().content));

        await tester.pumpWidget(const SizedBox());
        spot = await _showOnPicture(
          tester,
          _widget(
            customStyle: const StratumModalCloseButtonCustomStyle(
              foreground: own,
            ),
          ),
          picture: solidPicture(_black),
        );
        expect(_fills(tester), [isSameColorAs(spot().fill)]);
        expect(_glyphColor(tester), isSameColorAs(own));
      },
    );

    testWidgets('contrast in every theme: the glyph and the ESC text hold '
        '4.5:1 over a white, a black, and a half white, half black picture', (
      tester,
    ) async {
      final themes = [
        defaultThemeSet.light,
        defaultThemeSet.dark!,
        defaultThemeSet.highContrastLight!,
        defaultThemeSet.highContrastDark!,
      ];
      for (final platform in [TargetPlatform.iOS, TargetPlatform.macOS]) {
        await _withTargetPlatform(platform, () async {
          for (final theme in themes) {
            for (final MapEntry(key: name, value: (picture, colors))
                in _pictures.entries) {
              await _showOnPicture(
                tester,
                _widget(),
                picture: picture(),
                theme: theme,
              );

              for (final color in colors) {
                expect(
                  contrastRatio(
                    _glyphColor(tester),
                    Color.alphaBlend(_fills(tester).single, color),
                  ),
                  greaterThanOrEqualTo(4.5),
                  reason: '${themes.indexOf(theme)} ${platform.name} $name',
                );
              }
              await tester.pumpWidget(const SizedBox());
            }
          }
        });
      }
    });

    testWidgets('with no picture the button keeps its transparent fill and its '
        'icon colors', (tester) async {
      await _withTargetPlatform(TargetPlatform.iOS, () async {
        await tester.pumpWidget(themedHost(_widget()));
        await tester.pumpAndSettle();
        expect(_fills(tester).every((fill) => fill.a == 0), isTrue);
        expect(_glyphColor(tester), isSameColorAs(_rest(fakeTheme)));

        await _hover(tester);
        await tester.pumpAndSettle();
        expect(_glyphColor(tester), isSameColorAs(_active(fakeTheme)));
      });
    });
  });
}
