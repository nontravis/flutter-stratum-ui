import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/responsive/window_size_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/control/back_button/back_button.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/button_look.dart';
import 'package:flutter_stratum_ui/src/components/control/button_space.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button_frame.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/simple_tooltip.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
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

const _label = 'Back to cart';
const _title = 'Cart';
const _longTitle =
    'Your shopping cart with every saved item and the delivery notes you wrote';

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

/// The layouts the widget draws: the arrow alone, and the arrow with the
/// previous title, each with the window size that draws it.
const List<({String name, String? title, WindowSize window})> _layouts = [
  (name: 'arrow-only', title: null, window: WindowSize.mobile),
  (name: 'arrow-and-title', title: _title, window: WindowSize.desktop),
];

const Map<WindowSize, Size> _windowOf = {
  WindowSize.watch: Size(250, 250),
  WindowSize.mobile: Size(400, 800),
  WindowSize.tablet: Size(800, 1000),
  WindowSize.desktop: Size(1300, 800),
  WindowSize.bigDesktop: Size(1700, 900),
};

Finder get _subject => find.byType(StratumBackButton);
Finder get _frame => find.byType(IconButtonFrame);
Finder get _wideButton => find.byType(StratumButton);
Finder get _arrow => find.byWidgetPredicate(
  (widget) =>
      widget is Icon &&
      widget.icon?.codePoint == PhosphorIconsRegular.arrowBack.codePoint,
);

/// The widget that takes the pointer and the keys in each layout.
Finder _surface(WidgetTester tester) =>
    _wideButton.evaluate().isNotEmpty ? _wideButton : _frame;

Widget _widget({
  String semanticLabel = _label,
  String? previousTitle,
  StratumButtonStyle style = StratumButtonStyle.ghost,
  double? customSize,
  FullWidgetState state = FullWidgetState.normal,
  bool disabled = false,
  VoidCallback? onPressed,
  bool pressable = true,
  String? tooltip,
  StratumIconButtonCustomStyle? customStyle,
  StratumIconButtonMetrics? metrics,
  StratumButtonCustomStyle? titleCustomStyle,
  StratumButtonMetrics? titleMetrics,
  WindowSize? windowSize,
  ThemeMode? themeMode,
}) => StratumBackButton(
  semanticLabel: semanticLabel,
  previousTitle: previousTitle,
  style: style,
  customSize: customSize,
  state: state,
  disabled: disabled,
  themeMode: themeMode,
  onPressed: pressable ? (onPressed ?? () {}) : null,
  tooltip: tooltip,
  customStyle: customStyle,
  metrics: metrics,
  titleCustomStyle: titleCustomStyle,
  titleMetrics: titleMetrics,
  windowSize: windowSize,
);

/// Sizes the test view to a window of [window]; reset after the test, and a
/// later call resizes it mid-test.
void _view(WidgetTester tester, WindowSize window) {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = _windowOf[window]!;
  addTearDown(tester.view.reset);
}

/// [child] under a `WindowSizeScope` of [scope] whose own `MediaQuery` reads
/// that window, while the `MediaQuery` below it reads [media]: a widget that
/// takes its layout from the scope follows [scope], one that reads the
/// `MediaQuery` width follows [media].
Widget _scoped(WindowSize scope, WindowSize media, Widget child) => MediaQuery(
  data: MediaQueryData(size: _windowOf[scope]!),
  child: WindowSizeScope(
    child: MediaQuery(
      data: MediaQueryData(size: _windowOf[media]!),
      child: child,
    ),
  ),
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
      find.descendant(of: _subject, matching: find.byType(DecoratedBox)),
    );

/// The fills the button paints behind its content, outermost first.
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

Color _arrowColor(WidgetTester tester) => tester.widget<Icon>(_arrow).color!;

/// The primary icon color of the theme the button draws in.
Color _primaryOf(WidgetTester tester) =>
    StratumTheme.of(tester.element(_subject)).color.icon.defaults.primary;

Color _titleColor(WidgetTester tester) =>
    tester.widget<Text>(find.text(_title)).style!.color!;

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
  await gesture.moveTo(tester.getCenter(_surface(tester)));
  return gesture;
}

/// Whether the arrow's paint is mirrored by the icon.
bool _arrowMirrored(WidgetTester tester) => find
    .descendant(
      of: _arrow,
      matching: find.byWidgetPredicate(
        (widget) => widget is Transform && widget.transform.storage[0] == -1,
      ),
    )
    .evaluate()
    .isNotEmpty;

Finder get _tooltipBubble => find.byType(StratumSimpleTooltip);

void main() {
  group('StratumBackButton window size', () {
    for (final window in WindowSize.values) {
      for (final title in [null, _title]) {
        final wide = title != null && window >= WindowSize.tablet;
        testWidgets(
          'a ${window.name} window with${title == null ? 'out' : ''} a title '
          'draws ${wide ? 'the arrow and the title' : 'the arrow alone'}',
          (tester) async {
            _view(tester, window);
            await tester.pumpWidget(themedHost(_widget(previousTitle: title)));
            expect(_wideButton, wide ? findsOneWidget : findsNothing);
            expect(_frame, wide ? findsNothing : findsOneWidget);
            expect(find.text(_title), wide ? findsOneWidget : findsNothing);
            expect(_arrow, findsOneWidget);
          },
        );
      }
    }

    for (final layout in _layouts) {
      for (final direction in TextDirection.values) {
        testWidgets('the ${layout.name} layout draws the arrow '
            '${direction == TextDirection.rtl ? 'mirrored' : 'unmirrored'} '
            'under ${direction.name} text', (tester) async {
          _view(tester, layout.window);
          await tester.pumpWidget(
            themedHost(
              _widget(previousTitle: layout.title),
              textDirection: direction,
            ),
          );
          expect(_arrowMirrored(tester), direction == TextDirection.rtl);
        });
      }
    }

    testWidgets('the arrow glyph is the Phosphor regular arrow back glyph', (
      tester,
    ) async {
      _view(tester, WindowSize.mobile);
      await tester.pumpWidget(themedHost(_widget()));
      final icon = tester.widget<Icon>(_arrow).icon!;
      expect(icon.fontFamily, PhosphorIconsRegular.arrowBack.fontFamily);
      expect(icon.fontPackage, PhosphorIconsRegular.arrowBack.fontPackage);
    });

    for (final side in [28.0, 52.0]) {
      testWidgets('a custom size of $side sets the side of the arrow-only '
          'box', (tester) async {
        _view(tester, WindowSize.mobile);
        await _withTargetPlatform(TargetPlatform.macOS, () async {
          await tester.pumpWidget(themedHost(_widget(customSize: side)));
          expect(tester.getSize(_frame), Size.square(side));
        });
      });
    }

    for (final height in [52.0, 64.0]) {
      testWidgets('a custom size of $height sets the height of the wide '
          'layout', (tester) async {
        _view(tester, WindowSize.desktop);
        await _withTargetPlatform(TargetPlatform.macOS, () async {
          await tester.pumpWidget(
            themedHost(_widget(previousTitle: _title, customSize: height)),
          );
          await tester.pumpAndSettle();
          expect(tester.getSize(_wideButton).height, height);
        });
      });
    }

    testWidgets(
      'a resize across the mobile and tablet breakpoint swaps the layout and '
      'keeps focus',
      (tester) async {
        final handle = tester.ensureSemantics();
        _view(tester, WindowSize.mobile);
        await tester.pumpWidget(_keyboardHost(_widget(previousTitle: _title)));
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(_frame, findsOneWidget);
        expect(
          FocusManager.instance.primaryFocus!.context!
              .findAncestorWidgetOfExactType<StratumBackButton>(),
          isNotNull,
        );

        final held = FocusManager.instance.primaryFocus;
        _view(tester, WindowSize.tablet);
        await tester.pump();

        expect(_wideButton, findsOneWidget);
        expect(_frame, findsNothing);
        expect(FocusManager.instance.primaryFocus, same(held));
        expect(
          FocusManager.instance.primaryFocus!.context!
              .findAncestorWidgetOfExactType<StratumBackButton>(),
          isNotNull,
        );
        await tester.pumpAndSettle();
        expect(FocusManager.instance.primaryFocus, same(held));
        expect(_buttonNodes(tester), hasLength(1));
        expect(_buttonNodes(tester).single.getSemanticsData().label, _label);
        handle.dispose();
      },
    );

    for (final (scope, media, wide) in [
      (WindowSize.tablet, WindowSize.mobile, true),
      (WindowSize.mobile, WindowSize.desktop, false),
    ]) {
      testWidgets(
        'a ${scope.name} window size scope in a ${media.name} media query '
        'draws ${wide ? 'the arrow and the title' : 'the arrow alone'}',
        (tester) async {
          await tester.pumpWidget(
            _scoped(scope, media, themedHost(_widget(previousTitle: _title))),
          );
          expect(_wideButton, wide ? findsOneWidget : findsNothing);
          expect(_frame, wide ? findsNothing : findsOneWidget);
        },
      );
    }

    testWidgets(
      'a desktop window size shows the previous title under a mobile scope',
      (tester) async {
        await tester.pumpWidget(
          _scoped(
            WindowSize.mobile,
            WindowSize.mobile,
            themedHost(
              _widget(previousTitle: _title, windowSize: WindowSize.desktop),
            ),
          ),
        );
        expect(_wideButton, findsOneWidget);
        expect(_frame, findsNothing);
        expect(find.text(_title), findsOneWidget);
      },
    );

    testWidgets(
      'a mobile window size hides the previous title under a desktop scope',
      (tester) async {
        await tester.pumpWidget(
          _scoped(
            WindowSize.desktop,
            WindowSize.desktop,
            themedHost(
              _widget(previousTitle: _title, windowSize: WindowSize.mobile),
            ),
          ),
        );
        expect(_wideButton, findsNothing);
        expect(_frame, findsOneWidget);
        expect(find.text(_title), findsNothing);
      },
    );

    testWidgets(
      'a desktop window size with no previous title draws only the arrow',
      (tester) async {
        await tester.pumpWidget(
          _scoped(
            WindowSize.desktop,
            WindowSize.desktop,
            themedHost(_widget(windowSize: WindowSize.desktop)),
          ),
        );
        expect(_frame, findsOneWidget);
        expect(_wideButton, findsNothing);
        expect(_arrow, findsOneWidget);
        expect(find.byType(Text), findsNothing);
      },
    );

    testWidgets(
      'a change of the window size scope swaps the layout and keeps focus',
      (tester) async {
        final handle = tester.ensureSemantics();
        Widget host(WindowSize scope) => _scoped(
          scope,
          WindowSize.mobile,
          _keyboardHost(_widget(previousTitle: _title)),
        );
        await tester.pumpWidget(host(WindowSize.mobile));
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        final held = FocusManager.instance.primaryFocus;
        expect(_frame, findsOneWidget);

        await tester.pumpWidget(host(WindowSize.tablet));
        await tester.pump();

        expect(_wideButton, findsOneWidget);
        expect(_frame, findsNothing);
        expect(FocusManager.instance.primaryFocus, same(held));
        expect(_buttonNodes(tester), hasLength(1));
        handle.dispose();
      },
    );

    testWidgets('metrics set the side and glyph side of the arrow-alone box, '
        'and a custom size and a custom style value win over them', (
      tester,
    ) async {
      _view(tester, WindowSize.mobile);
      final medium = StratumIconButtonMetrics.of(WidgetSize.medium);
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        Future<void> pump({
          double? customSize,
          StratumIconButtonCustomStyle? customStyle,
        }) async {
          await tester.pumpWidget(
            themedHost(
              _widget(
                metrics: medium.copyWith(side: 56, glyphSide: 28),
                customSize: customSize,
                customStyle: customStyle,
              ),
            ),
          );
          await tester.pumpAndSettle();
        }

        await pump();
        expect(tester.getSize(_frame), const Size.square(56));
        expect(tester.getSize(_arrow), const Size.square(28));

        await pump(customSize: 52);
        expect(tester.getSize(_frame), const Size.square(52));

        await pump(
          customSize: 52,
          customStyle: const StratumIconButtonCustomStyle(
            side: 64,
            glyphSide: 32,
          ),
        );
        expect(tester.getSize(_frame), const Size.square(64));
        expect(tester.getSize(_arrow), const Size.square(32));
      });
    });

    testWidgets('titleMetrics set the height and label padding of the wide '
        'layout, and a custom size and a custom style value win over them', (
      tester,
    ) async {
      _view(tester, WindowSize.desktop);
      final medium = StratumButtonMetrics.of(WidgetSize.medium);
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        Future<Size> pump({
          StratumButtonMetrics? titleMetrics,
          double? customSize,
          StratumButtonCustomStyle? titleCustomStyle,
        }) async {
          await tester.pumpWidget(
            themedHost(
              _widget(
                previousTitle: _title,
                titleMetrics: titleMetrics,
                customSize: customSize,
                titleCustomStyle: titleCustomStyle,
              ),
            ),
          );
          await tester.pumpAndSettle();
          return tester.getSize(_wideButton);
        }

        final plain = await pump();
        final padded = await pump(
          titleMetrics: medium.copyWith(labelPadding: medium.labelPadding + 6),
        );
        expect(padded.width, greaterThan(plain.width));

        final tall = await pump(titleMetrics: medium.copyWith(height: 52));
        expect(tall.height, 52);

        final sized = await pump(
          titleMetrics: medium.copyWith(height: 52),
          customSize: 64,
        );
        expect(sized.height, 64);

        final styled = await pump(
          titleMetrics: medium.copyWith(height: 52),
          customSize: 64,
          titleCustomStyle: const StratumButtonCustomStyle(height: 72),
        );
        expect(styled.height, 72);
      });
    });

    testWidgets('a resize across the breakpoint moves no focus the button '
        'did not hold', (tester) async {
      _view(tester, WindowSize.mobile);
      await tester.pumpWidget(_keyboardHost(_widget(previousTitle: _title)));
      final before = FocusManager.instance.primaryFocus;

      _view(tester, WindowSize.tablet);
      await tester.pumpAndSettle();

      expect(FocusManager.instance.primaryFocus, before);
    });
  });

  group('StratumBackButton look', () {
    for (final layout in _layouts) {
      for (final style in _styles) {
        testWidgets(
          '${style.name} in the ${layout.name} layout draws its fill, border, '
          'primary rest arrow, and title color',
          (tester) async {
            _view(tester, layout.window);
            await tester.pumpWidget(
              themedHost(_widget(style: style, previousTitle: layout.title)),
            );
            await tester.pumpAndSettle();
            final look = buttonLookOf(
              style,
              StratumTheme.of(tester.element(_subject)),
            );
            expect(_fills(tester), [
              if (look.fill != null) isSameColorAs(look.fill!),
            ]);
            expect(
              _borderColor(tester),
              look.border == null ? isNull : isSameColorAs(look.border!),
            );
            expect(_arrowColor(tester), isSameColorAs(_primaryOf(tester)));
            if (layout.title != null) {
              expect(
                _titleColor(tester),
                isSameColorAs(fakeTheme.color.text.defaults.primary),
              );
            }
          },
        );
      }

      for (final style in _styles) {
        for (final state in [
          FullWidgetState.hovered,
          FullWidgetState.pressed,
        ]) {
          testWidgets('${style.name} in the ${layout.name} layout draws the '
              'primary arrow ${state.name} and keeps the title color', (
            tester,
          ) async {
            _view(tester, layout.window);
            await tester.pumpWidget(
              themedHost(
                _widget(
                  style: style,
                  state: state,
                  previousTitle: layout.title,
                ),
              ),
            );
            await tester.pumpAndSettle();
            expect(_arrowColor(tester), isSameColorAs(_primaryOf(tester)));
            if (layout.title != null) {
              expect(
                _titleColor(tester),
                isSameColorAs(fakeTheme.color.text.defaults.primary),
              );
            }
          });
        }
      }

      testWidgets('the ${layout.name} layout keeps the primary arrow under a '
          'pointer', (tester) async {
        _view(tester, layout.window);
        await tester.pumpWidget(
          themedHost(
            _widget(
              style: StratumButtonStyle.outline,
              previousTitle: layout.title,
            ),
          ),
        );
        final rest = _arrowColor(tester);
        await _hover(tester);
        await tester.pumpAndSettle();
        expect(rest, isSameColorAs(_primaryOf(tester)));
        expect(_arrowColor(tester), isSameColorAs(rest));
      });

      testWidgets(
        'a disabled ${layout.name} layout dims to the theme opacity and runs '
        'nothing',
        (tester) async {
          _view(tester, layout.window);
          var presses = 0;
          await tester.pumpWidget(
            themedHost(
              _widget(
                disabled: true,
                previousTitle: layout.title,
                onPressed: () => presses++,
              ),
            ),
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

      testWidgets('the ${layout.name} layout shows the ring on keyboard '
          'focus', (tester) async {
        _view(tester, layout.window);
        await tester.pumpWidget(
          _keyboardHost(_widget(previousTitle: layout.title)),
        );
        final idle = _ringColor(tester);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        expect(_ringColor(tester), isNot(isSameColorAs(idle)));
        expect(_ringColor(tester), isSameColorAs(fakeTheme.focus.outsideColor));
      });
    }

    testWidgets('an unset style draws the ghost look', (tester) async {
      _view(tester, WindowSize.mobile);
      await tester.pumpWidget(
        themedHost(const StratumBackButton(semanticLabel: _label)),
      );
      await tester.pumpAndSettle();
      expect(_fills(tester), isEmpty);
      expect(_borderColor(tester), isNull);
    });

    for (final style in _undrawnStyles) {
      test('the ${style.name} style asserts in debug builds', () {
        expect(
          () => _widget(style: style),
          throwsAssertionNaming('StratumBackButton.style'),
        );
      });
    }

    test('an empty semanticLabel asserts in debug builds', () {
      expect(
        () => _widget(semanticLabel: ''),
        throwsAssertionNaming('StratumBackButton.semanticLabel'),
      );
    });

    test('an empty previousTitle asserts in debug builds', () {
      expect(
        () => _widget(previousTitle: ''),
        throwsAssertionNaming('StratumBackButton.previousTitle'),
      );
    });

    for (final layout in _layouts) {
      for (final style in _styles) {
        for (final direction in TextDirection.values) {
          testWidgets(
            '${style.name} in the ${layout.name} layout draws its end space '
            'under ${direction.name} text',
            (tester) async {
              _view(tester, layout.window);
              await _withTargetPlatform(TargetPlatform.macOS, () async {
                await tester.pumpWidget(
                  themedHost(
                    _widget(style: style, previousTitle: layout.title),
                    textDirection: direction,
                  ),
                );
                final button = tester.getRect(
                  layout.title == null ? _frame : _wideButton,
                );
                final spaces = find.byType(ButtonSpace);
                if (style == StratumButtonStyle.ghost) {
                  expect(spaces, findsNothing);
                  return;
                }
                expect(spaces, findsOneWidget);
                final space = tester.getRect(spaces);
                expect(space.width, 8);
                if (direction == TextDirection.ltr) {
                  expect(space.left, button.right);
                } else {
                  expect(space.right, button.left);
                }
              });
            },
          );
        }
      }
    }
  });

  group('StratumBackButton behavior', () {
    for (final layout in _layouts) {
      for (final (name, key) in [
        ('Enter', LogicalKeyboardKey.enter),
        ('Space', LogicalKeyboardKey.space),
      ]) {
        testWidgets('$name on the focused ${layout.name} layout runs '
            'onPressed once', (tester) async {
          _view(tester, layout.window);
          var presses = 0;
          await tester.pumpWidget(
            _keyboardHost(
              _widget(previousTitle: layout.title, onPressed: () => presses++),
            ),
          );
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
          await tester.sendKeyEvent(key);
          await tester.pump();
          expect(presses, 1);
        });
      }

      testWidgets('Escape on the focused ${layout.name} layout runs nothing', (
        tester,
      ) async {
        _view(tester, layout.window);
        var presses = 0;
        await tester.pumpWidget(
          _keyboardHost(
            _widget(previousTitle: layout.title, onPressed: () => presses++),
          ),
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pump();
        expect(presses, 0);
      });

      testWidgets('the ${layout.name} layout meets one button node named by '
          'the semantic label', (tester) async {
        final handle = tester.ensureSemantics();
        _view(tester, layout.window);
        await tester.pumpWidget(
          themedHost(_widget(previousTitle: layout.title)),
        );
        expect(_buttonNodes(tester), hasLength(1));
        expect(
          _semanticsNodes(tester)
              .where((node) => node.getSemanticsData().label.isNotEmpty),
          hasLength(1),
        );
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

      testWidgets('a null onPressed leaves the idle look in the '
          '${layout.name} layout, takes no Tab stop, and offers no tap '
          'action', (tester) async {
        final handle = tester.ensureSemantics();
        _view(tester, layout.window);
        await tester.pumpWidget(
          _keyboardHost(
            _widget(
              style: StratumButtonStyle.outline,
              previousTitle: layout.title,
              pressable: false,
            ),
          ),
        );
        final idle = buttonLookOf(
          StratumButtonStyle.outline,
          StratumTheme.of(tester.element(_subject)),
        );
        await _hover(tester);
        await tester.pumpAndSettle();
        expect(_fills(tester), [isSameColorAs(idle.fill!)]);
        expect(_arrowColor(tester), isSameColorAs(_primaryOf(tester)));
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        final data = tester
            .getSemantics(find.bySemanticsLabel(_label))
            .getSemanticsData();
        expect(data.hasAction(SemanticsAction.focus), isFalse);
        expect(data.hasAction(SemanticsAction.tap), isFalse);
        handle.dispose();
      });
    }
  });

  group('StratumBackButton tooltip', () {
    setUp(() {
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(
        () => FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );
    });

    for (final tooltip in <String?>[null, 'Return to the cart', '']) {
      final shown = tooltip ?? _label;
      final what = switch (tooltip) {
        null => 'its name',
        '' => 'an empty text',
        _ => 'a set text',
      };
      for (final title in <String?>[null, _title]) {
        testWidgets(
          'screen reader: a pointer rest on the arrow alone in a narrow '
          'window${title == null ? '' : ' with a title'} and $what as the '
          'tooltip reads one button node by its name once',
          (tester) async {
            _view(tester, WindowSize.mobile);
            final handle = tester.ensureSemantics();
            await tester.pumpWidget(
              themedHost(_widget(previousTitle: title, tooltip: tooltip)),
            );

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
          },
        );
      }
    }

    for (final tooltip in <String?>[null, 'Return to the cart']) {
      testWidgets(
        'screen reader: a pointer rest on the arrow and title in a wide '
        'window with ${tooltip == null ? 'no tooltip text' : 'a tooltip text'}'
        ' shows no tooltip and reads one button node by its name once',
        (tester) async {
          _view(tester, WindowSize.desktop);
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(
            themedHost(_widget(previousTitle: _title, tooltip: tooltip)),
          );

          await restOnTooltip(tester, _hover);

          expect(_wideButton, findsOneWidget);
          expect(_tooltipBubble, findsNothing);
          expect(_buttonNodes(tester), hasLength(1));
          expect(
            tooltipReadings(_semanticsNodes(tester))
                .where((data) => data.tooltip.isNotEmpty),
            isEmpty,
          );
          handle.dispose();
        },
      );
    }

    testWidgets('keyboard and focus: the first Escape closes only the '
        'tooltip, the next reaches the surface, and focus stays on the '
        'button', (tester) async {
      _view(tester, WindowSize.mobile);
      var surfaceEscapes = 0;
      await tester.pumpWidget(
        escapeOwningHost(_widget(), onEscape: () => surfaceEscapes++),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(_tooltipBubble, findsOneWidget);
      final focused = FocusManager.instance.primaryFocus;
      expect(
        focused?.context?.findAncestorWidgetOfExactType<StratumBackButton>(),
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

  group('StratumBackButton accessibility gate', () {
    testWidgets(
      'mouse cursor: the basic cursor on a native desktop, the forbidden '
      'cursor while disabled, in every layout',
      (tester) async {
        await _withTargetPlatform(TargetPlatform.macOS, () async {
          for (final layout in _layouts) {
            _view(tester, layout.window);
            Future<SystemMouseCursor> cursor({bool disabled = false}) async {
              await tester.pumpWidget(
                themedHost(
                  withCursorSentinel(
                    _widget(previousTitle: layout.title, disabled: disabled),
                  ),
                ),
              );
              await tester.pumpAndSettle();
              return cursorAt(tester, tester.getCenter(_surface(tester)));
            }

            expect(
              await cursor(),
              SystemMouseCursors.basic,
              reason: layout.name,
            );
            expect(
              await cursor(disabled: true),
              SystemMouseCursors.forbidden,
              reason: layout.name,
            );
          }
        });
      },
    );

    for (final layout in _layouts) {
      testWidgets(
        'contrast and labels: the title and the labeled target pass in the '
        '${layout.name} layout',
        (tester) async {
          final handle = tester.ensureSemantics();
          _view(tester, layout.window);
          await tester.pumpWidget(
            _pageHost(_widget(previousTitle: layout.title)),
          );
          await expectLater(tester, meetsGuideline(textContrastGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          handle.dispose();
        },
      );

      testWidgets(
        'keyboard and focus: Tab reaches the ${layout.name} layout and shows '
        'the ring',
        (tester) async {
          _view(tester, layout.window);
          await tester.pumpWidget(
            _keyboardHost(_widget(previousTitle: layout.title)),
          );
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pumpAndSettle();
          expect(
            FocusManager.instance.primaryFocus!.context!
                .findAncestorWidgetOfExactType<StratumBackButton>(),
            isNotNull,
          );
          expect(
            _ringColor(tester),
            isSameColorAs(fakeTheme.focus.outsideColor),
          );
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
          'pointer arrives the hovered ${layout.name} look '
          "${reduced ? 'shows' : 'is still fading in'}",
          (tester) async {
            _view(tester, layout.window);
            if (platform) {
              tester.platformDispatcher.accessibilityFeaturesTestValue =
                  const FakeAccessibilityFeatures(reduceMotion: true);
              addTearDown(
                tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
              );
            }
            await tester.pumpWidget(
              MediaQuery(
                data: MediaQueryData(
                  size: _windowOf[layout.window]!,
                  disableAnimations: app,
                ),
                child: themedHost(
                  _widget(
                    style: StratumButtonStyle.outline,
                    previousTitle: layout.title,
                  ),
                ),
              ),
            );
            final look = buttonLookOf(
              StratumButtonStyle.outline,
              StratumTheme.of(tester.element(_subject)),
            );
            await _hover(tester);
            await tester.pump();
            expect(_fills(tester), [
              isSameColorAs(reduced ? look.hoverFill! : look.fill!),
            ]);
          },
        );
      }

      testWidgets(
        'target size: the target of the ${layout.name} layout meets the '
        'platform size',
        (tester) async {
          final handle = tester.ensureSemantics();
          _view(tester, layout.window);
          await tester.pumpWidget(
            themedHost(_widget(previousTitle: layout.title)),
          );
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
          await expectLater(
            tester,
            meetsGuideline(
              const MinimumTapTargetGuideline(size: Size(24, 24), link: ''),
            ),
          );
          handle.dispose();
        },
      );

      testWidgets(
        'screen reader: the ${layout.name} layout reads the label as a '
        'button',
        (tester) async {
          final handle = tester.ensureSemantics();
          _view(tester, layout.window);
          await tester.pumpWidget(
            themedHost(_widget(previousTitle: layout.title)),
          );
          expect(find.bySemanticsLabel(_label), findsOneWidget);
          handle.dispose();
        },
      );

      testWidgets(
        'screen reader: the disabled ${layout.name} layout reads disabled',
        (tester) async {
          final handle = tester.ensureSemantics();
          _view(tester, layout.window);
          await tester.pumpWidget(
            themedHost(_widget(previousTitle: layout.title, disabled: true)),
          );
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
        },
      );

      testWidgets(
        'contrast in every theme: the arrow meets 3:1 on its fill at rest, '
        'hovered, and pressed in the ${layout.name} layout',
        (tester) async {
          final handle = tester.ensureSemantics();
          _view(tester, layout.window);
          final themes = [
            defaultThemeSet.light,
            defaultThemeSet.dark,
            defaultThemeSet.highContrastLight,
            defaultThemeSet.highContrastDark,
          ].nonNulls;
          for (final theme in themes) {
            final page = theme.color.background.defaults.normal;
            for (final style in _styles) {
              for (final state in _states) {
                await tester.pumpWidget(
                  _pageHost(
                    _widget(
                      style: style,
                      state: state,
                      previousTitle: layout.title,
                    ),
                    theme: theme,
                  ),
                );
                await tester.pumpAndSettle();
                final fills = _fills(tester);
                final fill = fills.isEmpty
                    ? page
                    : Color.alphaBlend(fills.single, page);
                final reason =
                    '${style.name} ${state.name} in '
                    '${theme.runtimeType}';
                expect(
                  _luminanceRatio(
                    Color.alphaBlend(_arrowColor(tester), fill),
                    fill,
                  ),
                  greaterThanOrEqualTo(3),
                  reason: reason,
                );
                if (layout.title != null) {
                  expect(
                    _luminanceRatio(
                      Color.alphaBlend(_titleColor(tester), fill),
                      fill,
                    ),
                    greaterThanOrEqualTo(4.5),
                    reason: 'title: $reason',
                  );
                }
              }
            }
          }
          handle.dispose();
        },
      );

      testWidgets(
        'contrast in every theme: a custom foreground replaces the rest '
        'arrow color in the ${layout.name} layout',
        (tester) async {
          _view(tester, layout.window);
          const color = Color(0xFF654321);
          for (final state in [
            FullWidgetState.normal,
            FullWidgetState.hovered,
          ]) {
            await tester.pumpWidget(
              themedHost(
                _widget(
                  state: state,
                  previousTitle: layout.title,
                  customStyle: const StratumIconButtonCustomStyle(
                    foreground: color,
                  ),
                  titleCustomStyle: const StratumButtonCustomStyle(
                    foreground: color,
                  ),
                ),
              ),
            );
            await tester.pumpAndSettle();
            expect(_arrowColor(tester), isSameColorAs(color));
          }
        },
      );

      testWidgets(
        'color-only meaning: the ${layout.name} layout shows the arrow and '
        'the name under high contrast',
        (tester) async {
          final handle = tester.ensureSemantics();
          _view(tester, layout.window);
          await tester.pumpWidget(
            _highContrastHost(
              _widget(
                style: StratumButtonStyle.outline,
                previousTitle: layout.title,
              ),
            ),
          );
          expect(_arrow, findsOneWidget);
          expect(find.bySemanticsLabel(_label), findsOneWidget);
          handle.dispose();
        },
      );

      testWidgets(
        'pointer and drag: a tap and Enter run the same action in the '
        '${layout.name} layout',
        (tester) async {
          _view(tester, layout.window);
          var presses = 0;
          await tester.pumpWidget(
            _keyboardHost(
              _widget(previousTitle: layout.title, onPressed: () => presses++),
            ),
          );
          await tester.tap(_surface(tester));
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.sendKeyEvent(LogicalKeyboardKey.enter);
          await tester.pump();
          expect(presses, 2);
        },
      );

      testWidgets(
        'theme look: the ${layout.name} fill differs between the light and '
        'dark themes',
        (tester) async {
          _view(tester, layout.window);
          Future<Color> fill(StratumThemeData theme) async {
            await tester.pumpWidget(
              _pageHost(
                _widget(
                  style: StratumButtonStyle.shaded,
                  previousTitle: layout.title,
                ),
                theme: theme,
              ),
            );
            await tester.pumpAndSettle();
            return _fills(tester).single;
          }

          final light = await fill(defaultThemeSet.light);
          expect(
            await fill(defaultThemeSet.dark!),
            isNot(isSameColorAs(light)),
          );
        },
      );
    }

    testWidgets(
      'text scale: a long title at twice the text size wraps, grows the '
      'height, and shows no ellipsis',
      (tester) async {
        _view(tester, WindowSize.desktop);
        await _withTargetPlatform(TargetPlatform.macOS, () async {
          await tester.pumpWidget(
            themedHost(
              SizedBox(width: 300, child: _widget(previousTitle: _longTitle)),
            ),
          );
          final normal = tester.getSize(_wideButton).height;
          await tester.pumpWidget(
            MediaQuery(
              data: MediaQueryData(
                size: _windowOf[WindowSize.desktop]!,
                textScaler: const TextScaler.linear(2),
              ),
              child: themedHost(
                SizedBox(width: 300, child: _widget(previousTitle: _longTitle)),
              ),
            ),
          );
          expect(tester.takeException(), isNull);
          expect(tester.getSize(_wideButton).height, greaterThan(normal));
          expect(
            find.byWidgetPredicate(
              (widget) =>
                  widget is Text && widget.overflow == TextOverflow.ellipsis,
            ),
            findsNothing,
          );
          expect(tester.getSize(_arrow), const Size.square(20));
        });
      },
    );

    testWidgets('text scale: the arrow-alone layout keeps its sides at twice '
        'the text size', (tester) async {
      _view(tester, WindowSize.mobile);
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(
              size: _windowOf[WindowSize.mobile]!,
              textScaler: const TextScaler.linear(2),
            ),
            child: themedHost(_widget()),
          ),
        );
        expect(tester.getSize(_arrow), const Size.square(20));
        expect(tester.getSize(_frame), const Size.square(40));
      });
    });

    testWidgets('text scale: twice the text size at a custom size between two '
        'steps keeps the arrow-alone box square with no clipping or '
        'overflow', (tester) async {
      _view(tester, WindowSize.mobile);
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(
              size: _windowOf[WindowSize.mobile]!,
              textScaler: const TextScaler.linear(2),
            ),
            child: themedHost(_widget(customSize: 44)),
          ),
        );
        expect(tester.takeException(), isNull);
        expect(tester.getSize(_frame), const Size.square(44));
        expect(tester.getSize(_arrow), const Size.square(20));
        expect(
          tester.getRect(_frame).contains(tester.getRect(_arrow).topLeft),
          isTrue,
        );
        expect(
          tester.getRect(_frame).contains(tester.getRect(_arrow).bottomRight),
          isTrue,
        );
      });
    });

    testWidgets('text scale: twice the text size at a custom height and at a '
        'bounded width grows the wide layout taller than that height with no '
        'ellipsis or overflow', (tester) async {
      _view(tester, WindowSize.desktop);
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        for (final width in [140.0, 300.0]) {
          await tester.pumpWidget(
            MediaQuery(
              data: MediaQueryData(
                size: _windowOf[WindowSize.desktop]!,
                textScaler: const TextScaler.linear(2),
              ),
              child: themedHost(
                Align(
                  child: SizedBox(
                    width: width,
                    child: _widget(previousTitle: _title, customSize: 64),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: 'width $width');
          expect(tester.getSize(_wideButton).height, greaterThanOrEqualTo(64));
          expect(tester.getSize(_wideButton).width, lessThanOrEqualTo(width));
          expect(
            find.byWidgetPredicate(
              (widget) =>
                  widget is Text && widget.overflow == TextOverflow.ellipsis,
            ),
            findsNothing,
          );
          expect(tester.getSize(_arrow), const Size.square(24));
        }
      });
    });

    testWidgets(
      'custom style: one set field shows and the others keep the theme '
      'default',
      (tester) async {
        _view(tester, WindowSize.mobile);
        await _withTargetPlatform(TargetPlatform.macOS, () async {
          await tester.pumpWidget(
            themedHost(
              _widget(
                customStyle: const StratumIconButtonCustomStyle(side: 64),
              ),
            ),
          );
          expect(tester.getSize(_frame), const Size.square(64));
          expect(tester.getSize(_arrow), const Size.square(20));
        });
        _view(tester, WindowSize.desktop);
        await _withTargetPlatform(TargetPlatform.macOS, () async {
          await tester.pumpWidget(
            themedHost(
              _widget(
                previousTitle: _title,
                titleCustomStyle: const StratumButtonCustomStyle(height: 60),
              ),
            ),
          );
          expect(tester.getSize(_wideButton).height, 60);
          expect(tester.getSize(_arrow), const Size.square(20));
        });
      },
    );
  });
}
