import 'package:flutter_stratum_ui/src/components/control/link/link_surface.dart';
import 'package:flutter_stratum_ui/src/src.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../common/fakes/assertion_matchers.dart';
import '../../common/fakes/fake_stratum_theme.dart';

const _text = 'Terms and conditions';

Finder get _subject => find.byType(StratumLinkText);
Finder get _words =>
    find.descendant(of: _subject, matching: find.byType(Text)).first;
Finder get _icon => find.byIcon(StratumIcons.arrowSquareOut);

/// The tap callback that records every call into [calls].
VoidCallback _count(List<int> calls) =>
    () => calls.add(calls.length + 1);

void _noop() {}

Widget _widget({
  String text = _text,
  VoidCallback? onPressed = _noop,
  bool? isExternal,
  String? externalLabel,
  bool underlined = true,
  WidgetSize? size,
  double? customWidth,
  double? customHeight,
  bool disabled = false,
  FullWidgetState state = FullWidgetState.normal,
  StratumLinkTextStyle? customStyle,
}) => StratumLinkText(
  text: text,
  onPressed: onPressed,
  isExternal: isExternal ?? false,
  externalLabel: externalLabel,
  underlined: underlined,
  size: size,
  customWidth: customWidth,
  customHeight: customHeight,
  disabled: disabled,
  state: state,
  customStyle: customStyle,
);

/// [child] under the app's default Tab and activation keys, in a focused
/// scope so the first Tab press reaches the keys.
Widget _keyboardHost(Widget child, {Map<ShortcutActivator, Intent>? keys}) =>
    themedHost(
      Shortcuts(
        shortcuts: {...WidgetsApp.defaultShortcuts, ...?keys},
        child: Actions(
          actions: WidgetsApp.defaultActions,
          child: FocusScope(autofocus: true, child: child),
        ),
      ),
    );

/// [child] on the page background of [theme], else [fakeTheme]: text contrast
/// reads against the surface an app paints behind the widget.
Widget _pageHost(Widget child, {StratumThemeData? theme}) {
  final data = theme ?? fakeTheme;
  return themedHost(
    ColoredBox(color: data.color.background.defaults.normal, child: child),
    theme: data,
  );
}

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

/// [child] read in [locale]'s built-in labels.
Widget _inLocale(Locale locale, Widget child) => themedHost(
  Localizations(
    locale: locale,
    delegates: const [DefaultWidgetsLocalizations.delegate],
    child: child,
  ),
);

/// The style the link's words are painted in.
TextStyle _wordsStyle(WidgetTester tester) =>
    tester.widget<Text>(_words).style!;

/// The color the words are painted in.
Color _foreground(WidgetTester tester) => _wordsStyle(tester).color!;

/// The color of the underline the words are painted with, or null for none.
Color? _underline(WidgetTester tester) {
  final style = _wordsStyle(tester);
  if (style.decoration != TextDecoration.underline) return null;
  return style.decorationColor;
}

/// The color the outside-link icon is painted in.
Color _iconColor(WidgetTester tester) => tester.widget<Icon>(_icon).color!;

StratumColorTokens _colors(WidgetTester tester) =>
    StratumTheme.of(tester.element(_subject)).color;

/// The semantics node of the link, found by the words it starts with.
SemanticsNode _node(WidgetTester tester) =>
    tester.getSemantics(find.bySemanticsLabel(RegExp('^$_text')));

/// The color of the ring the link's focus border paints, the last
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

/// The opacity [of] paints at, every fade above it multiplied.
double _effectiveOpacity(WidgetTester tester, Finder of) {
  var product = 1.0;
  for (final element
      in find.ancestor(of: of, matching: find.byType(Opacity)).evaluate()) {
    product *= (element.widget as Opacity).opacity;
  }
  for (final element
      in find
          .ancestor(of: of, matching: find.byType(AnimatedOpacity))
          .evaluate()) {
    product *= (element.widget as AnimatedOpacity).opacity;
  }
  return product;
}

/// The state of every focus ring inside the link.
List<FullWidgetState> _ringStates(WidgetTester tester) => [
  for (final ring in tester.widgetList<StratumFocusBorder>(
    find.descendant(of: _subject, matching: find.byType(StratumFocusBorder)),
  ))
    ring.state,
];

Future<TestGesture> _mouse(WidgetTester tester) async {
  final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await gesture.addPointer(location: const Offset(1, 1));
  addTearDown(gesture.removePointer);
  return gesture;
}

/// A page-long list, a link in its first row, and a controller to read the
/// scroll offset from.
Widget _scrollingHost(
  Widget link,
  ScrollController controller, {
  required Map<ShortcutActivator, Intent> keys,
}) => _keyboardHost(
  SizedBox(
    height: 200,
    child: ListViewLayout.builder(
      controller: controller,
      focusable: false,
      itemCount: 20,
      itemBuilder: (context, index) =>
          index == 0 ? link : SizedBox(height: 80, child: Text('Row $index')),
    ),
  ),
  keys: keys,
);

/// The Space binding the web default of `WidgetsApp` holds.
const _webSpace = <ShortcutActivator, Intent>{
  SingleActivator(LogicalKeyboardKey.space): PrioritizedIntents(
    orderedIntents: [
      ActivateIntent(),
      ScrollIntent(
        direction: AxisDirection.down,
        type: ScrollIncrementType.page,
      ),
    ],
  ),
};

/// The Space binding of a platform whose default shortcuts only activate.
const _nativeSpace = <ShortcutActivator, Intent>{
  SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
};

void main() {
  group('StratumLinkText press', () {
    for (final (how, press) in <(String, Future<void> Function(WidgetTester))>[
      ('a tap', (tester) => tester.tap(_words)),
      (
        'a click',
        (tester) async {
          final gesture = await _mouse(tester);
          await gesture.down(tester.getCenter(_words));
          await gesture.up();
        },
      ),
      (
        'Enter on the focused link',
        (tester) async {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        },
      ),
    ]) {
      testWidgets('$how calls onPressed exactly once', (tester) async {
        final calls = <int>[];
        await tester.pumpWidget(
          _keyboardHost(_widget(onPressed: _count(calls))),
        );
        await press(tester);
        await tester.pumpAndSettle();
        expect(calls, [1]);
      });
    }

    testWidgets('Space scrolls the page by a page and does not press the link '
        'under the web default shortcuts', (tester) async {
      final calls = <int>[];
      final controller = ScrollController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _scrollingHost(
          _widget(onPressed: _count(calls)),
          controller,
          keys: _webSpace,
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect(controller.offset, greaterThan(0));
      expect(calls, isEmpty);
    });

    testWidgets('Space scrolls past a nearer Shortcuts that binds it only to '
        'activation', (tester) async {
      final calls = <int>[];
      final controller = ScrollController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _scrollingHost(
          Shortcuts(
            shortcuts: _nativeSpace,
            child: _widget(onPressed: _count(calls)),
          ),
          controller,
          keys: _webSpace,
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect(controller.offset, greaterThan(0));
      expect(calls, isEmpty);
    });

    testWidgets('Space changes nothing under shortcuts that bind it only to '
        'activation', (tester) async {
      final calls = <int>[];
      final controller = ScrollController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _scrollingHost(
          _widget(onPressed: _count(calls)),
          controller,
          keys: _nativeSpace,
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect(controller.offset, 0);
      expect(calls, isEmpty);
    });
  });

  group('StratumLinkText external', () {
    for (final (locale, builtIn) in <(Locale, String)>[
      (const Locale('en'), 'opens in a new tab'),
      (const Locale('th'), 'เปิดในแท็บใหม่'),
    ]) {
      testWidgets('an external link paints the icon and reads its text then '
          'the ${locale.languageCode} built-in label', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_inLocale(locale, _widget(isExternal: true)));
        expect(_icon, findsOneWidget);
        expect(_node(tester).label, '$_text\n$builtIn');
        handle.dispose();
      });

      testWidgets('a link with no isExternal paints no icon and reads its text '
          'alone in ${locale.languageCode}', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_inLocale(locale, _widget()));
        expect(_icon, findsNothing);
        expect(_node(tester).label, _text);
        handle.dispose();
      });
    }

    testWidgets('externalLabel replaces the built-in label on the node', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(_widget(isExternal: true, externalLabel: 'x')),
      );
      expect(_node(tester).label, '$_text\nx');
      handle.dispose();
    });

    testWidgets('isExternal false paints no icon', (tester) async {
      await tester.pumpWidget(themedHost(_widget(isExternal: false)));
      expect(_icon, findsNothing);
    });
  });

  group('StratumLinkText disabled', () {
    for (final (name, build, ownCause)
        in <(String, Widget Function(VoidCallback), bool)>[
          ('a null onPressed', (_) => _widget(onPressed: null), true),
          (
            'disabled: true',
            (onPressed) => _widget(onPressed: onPressed, disabled: true),
            true,
          ),
          (
            'a StratumDisabled ancestor',
            (onPressed) => StratumDisabled(
              disabled: true,
              child: _widget(onPressed: onPressed),
            ),
            false,
          ),
        ]) {
      testWidgets(
        '$name ${ownCause ? 'draws the disabled look' : 'fades once'}, '
        'takes no Tab stop, ignores a tap, and reads disabled',
        (tester) async {
          final handle = tester.ensureSemantics();
          final calls = <int>[];
          await tester.pumpWidget(_keyboardHost(build(_count(calls))));
          final colors = _colors(tester);
          final tertiary = colors.text.defaults.tertiary;
          final dim = StratumThemeApplication.of(tester.element(_subject))
              .opacity
              .disabled;
          if (ownCause) {
            expect(_foreground(tester), isSameColorAs(tertiary));
            expect(_effectiveOpacity(tester, _words), 1);
          } else {
            expect(_foreground(tester), isSameColorAs(colors.text.color.blue));
            expect(_effectiveOpacity(tester, _words), closeTo(dim, 0.001));
          }
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          expect(
            _ringStates(tester),
            everyElement(isNot(FullWidgetState.focused)),
          );
          expect(
            FocusManager.instance.primaryFocus?.context
                ?.findAncestorWidgetOfExactType<StratumLinkText>(),
            isNull,
          );
          await tester.tap(_words, warnIfMissed: false);
          await tester.pumpAndSettle();
          expect(calls, isEmpty);
          expect(
            tester.getSemantics(find.bySemanticsLabel(_text)),
            matchesSemantics(
              label: _text,
              isLink: true,
              hasEnabledState: true,
              isEnabled: false,
            ),
          );
          handle.dispose();
        },
      );
    }
  });

  group('StratumLinkText under a disabled ancestor with its own cause', () {
    for (final (name, link) in <(String, Widget)>[
      ('disabled: true', _widget(disabled: true)),
      ('a null onPressed', _widget(onPressed: null)),
    ]) {
      testWidgets('$name draws the enabled colour and underline under the '
          "ancestor's one fade", (tester) async {
        await tester.pumpWidget(
          themedHost(StratumDisabled(disabled: true, child: link)),
        );
        final blue = _colors(tester).text.color.blue;
        final dim = StratumThemeApplication.of(tester.element(_subject))
            .opacity
            .disabled;
        expect(_foreground(tester), isSameColorAs(blue));
        expect(_underline(tester), isSameColorAs(blue.withValues(alpha: 0.2)));
        expect(_effectiveOpacity(tester, _words), closeTo(dim, 0.001));
      });
    }

    testWidgets('an enabled StratumDisabled between the ancestor and the link '
        "keeps the enabled colour under the ancestor's one fade", (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          StratumDisabled(
            disabled: true,
            child: StratumDisabled(
              disabled: false,
              child: _widget(disabled: true),
            ),
          ),
        ),
      );
      final dim = StratumThemeApplication.of(tester.element(_subject))
          .opacity
          .disabled;
      expect(
        _foreground(tester),
        isSameColorAs(_colors(tester).text.color.blue),
      );
      expect(_effectiveOpacity(tester, _words), closeTo(dim, 0.001));
    });

    for (final (name, ancestor) in <(String, Widget Function(Widget))>[
      (
        'opacity: 1',
        (child) => StratumDisabled(disabled: true, opacity: 1, child: child),
      ),
      (
        'dims: false',
        (child) => StratumDisabled(disabled: true, dims: false, child: child),
      ),
    ]) {
      testWidgets('disabled: true under a StratumDisabled ancestor with $name '
          'draws its own disabled colour at full opacity', (tester) async {
        await tester.pumpWidget(themedHost(ancestor(_widget(disabled: true))));
        expect(
          _foreground(tester),
          isSameColorAs(_colors(tester).text.defaults.tertiary),
        );
        expect(_effectiveOpacity(tester, _words), 1);
      });
    }

    testWidgets('disabled: true with no ancestor still draws the disabled '
        'colour', (tester) async {
      await tester.pumpWidget(themedHost(_widget(disabled: true)));
      expect(
        _foreground(tester),
        isSameColorAs(_colors(tester).text.defaults.tertiary),
      );
    });
  });

  group('StratumLinkText states', () {
    testWidgets('hover then press move the color and underline to the hovered '
        'and pressed looks over the fast duration', (tester) async {
      await tester.pumpWidget(themedHost(_widget(), theme: motionTheme()));
      final blue = _colors(tester).text.color.blue;
      expect(_foreground(tester), isSameColorAs(blue));
      expect(_underline(tester), isSameColorAs(blue.withValues(alpha: 0.2)));

      final gesture = await _mouse(tester);
      await gesture.moveTo(tester.getCenter(_words));
      await tester.pump();
      expect(_underline(tester), isSameColorAs(blue.withValues(alpha: 0.2)));
      await tester.pump(const Duration(milliseconds: 38));
      expect(_underline(tester)!.a, allOf(greaterThan(0.2), lessThan(0.6)));
      await tester.pump(const Duration(milliseconds: 39));
      expect(_underline(tester), isSameColorAs(blue.withValues(alpha: 0.6)));

      await gesture.down(tester.getCenter(_words));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 77));
      expect(_foreground(tester), isSameColorAs(blue));
      expect(_underline(tester), isSameColorAs(blue));
    });

    testWidgets(
      'hover still fades over the fast duration under reduced motion',
      (tester) async {
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: themedHost(_widget()),
          ),
        );
        final blue = _colors(tester).text.color.blue;
        final gesture = await _mouse(tester);
        await gesture.moveTo(tester.getCenter(_words));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 1));
        expect(
          _underline(tester),
          isNot(isSameColorAs(blue.withValues(alpha: 0.6))),
        );
        await tester.pumpAndSettle();
        expect(_underline(tester), isSameColorAs(blue.withValues(alpha: 0.6)));
      },
    );

    testWidgets('a forced hovered state draws the hovered look', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(_widget(state: FullWidgetState.hovered)),
      );
      await tester.pumpAndSettle();
      final blue = _colors(tester).text.color.blue;
      expect(_underline(tester), isSameColorAs(blue.withValues(alpha: 0.6)));
    });
  });

  group('StratumLinkText underline', () {
    testWidgets('underlined false paints no underline in any state and the '
        'default paints one', (tester) async {
      await tester.pumpWidget(_keyboardHost(_widget(underlined: false)));
      expect(_underline(tester), isNull);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(_underline(tester), isNull);
      final gesture = await _mouse(tester);
      await gesture.moveTo(tester.getCenter(_words));
      await tester.pumpAndSettle();
      expect(_underline(tester), isNull);
      await gesture.down(tester.getCenter(_words));
      await tester.pumpAndSettle();
      expect(_underline(tester), isNull);
      await gesture.up();

      await tester.pumpWidget(_keyboardHost(_widget()));
      await tester.pumpAndSettle();
      expect(_underline(tester), isNotNull);
    });
  });

  group('StratumLinkText size', () {
    for (final size in [WidgetSize.medium, WidgetSize.small]) {
      testWidgets('the ${size.name} link draws its last word, the gap, and '
          'the icon in a row', (tester) async {
        await tester.pumpWidget(
          themedHost(_widget(size: size, isExternal: true)),
        );
        final theme = StratumTheme.of(tester.element(_subject));
        final metrics = StratumLinkTextMetrics.of(size);
        final lastWord = tester.getRect(find.text('conditions'));
        final icon = tester.getRect(_icon);
        expect(icon.left - lastWord.right, closeTo(theme.space.xs5, 0.5));
        expect(icon.width, metrics.iconSize);
        final named = StratumTextStyle.body.size(metrics.textSize.value);
        expect(
          _wordsStyle(tester).fontSize,
          named.build(tester.element(_subject)).fontSize,
        );
        expect(
          metrics.textSize,
          size == WidgetSize.medium ? FontSize.s14 : FontSize.s12,
        );
      });
    }

    test('a size the design does not draw asserts in debug builds', () {
      expect(
        () => _widget(size: WidgetSize.large),
        throwsAssertionNaming('StratumLinkText.size'),
      );
    });
  });

  group('StratumLinkText custom size', () {
    testWidgets('a customHeight picks the largest step whose line of words '
        'fits it, and the first step when none does', (tester) async {
      Future<double> lineOf(WidgetSize size) async {
        await tester.pumpWidget(themedHost(_widget(size: size)));
        return tester.getSize(_words).height;
      }

      Future<double> wordsAt(double? height) async {
        await tester.pumpWidget(themedHost(_widget(customHeight: height)));
        return _wordsStyle(tester).fontSize!;
      }

      final small = await lineOf(WidgetSize.small);
      final medium = await lineOf(WidgetSize.medium);
      await tester.pumpWidget(themedHost(_widget(size: WidgetSize.small)));
      final smallFont = _wordsStyle(tester).fontSize!;
      await tester.pumpWidget(themedHost(_widget(size: WidgetSize.medium)));
      final mediumFont = _wordsStyle(tester).fontSize!;
      expect(medium, greaterThan(small));

      expect(await wordsAt(1), smallFont);
      expect(await wordsAt(small), smallFont);
      expect(await wordsAt(medium - 0.5), smallFont);
      expect(await wordsAt(medium), mediumFont);
      expect(await wordsAt(medium * 3), mediumFont);
    });

    testWidgets('a customWidth narrower than the words sets the box width and '
        'wraps the words with no overflow', (tester) async {
      const words = 'Terms and conditions of the whole service';
      await tester.pumpWidget(themedHost(_widget(text: words)));
      final single = tester.getSize(find.text(words)).height;
      await tester.pumpWidget(
        themedHost(_widget(text: words, isExternal: true, customWidth: 80)),
      );
      expect(tester.getSize(_subject).width, 80);
      expect(tester.getSize(_subject).height, tester.getSize(_words).height);
      expect(tester.getSize(_words).height, greaterThan(single));
      expect(tester.takeException(), isNull);
    });

    for (final width in [4.0, 24.0]) {
      testWidgets('a customWidth of $width keeps the platform tap target', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        final calls = <int>[];
        await tester.pumpWidget(
          themedHost(
            _widget(
              isExternal: true,
              customWidth: width,
              onPressed: _count(calls),
            ),
          ),
        );
        await tester.tapAt(
          tester.getCenter(find.byType(StratumInkWell)) + const Offset(20, 0),
        );
        expect(calls, [1]);
        final minimum = TapTargetSize.currentMinimum;
        final target = tester.getSize(find.byType(StratumInkWell));
        expect(target.width, greaterThanOrEqualTo(minimum.width));
        expect(target.height, greaterThanOrEqualTo(minimum.height));
        handle.dispose();
      });
    }

    testWidgets('a neighbour in a row sits after the grown box of a narrow '
        'link without overlap', (tester) async {
      const neighbour = Key('neighbour');
      await tester.pumpWidget(
        themedHost(
          RowLayout(
            mainAxisSize: MainAxisSize.min,
            children: [
              _widget(customWidth: 4),
              const SizedBox(key: neighbour, width: 10, height: 10),
            ],
          ),
        ),
      );
      final link = tester.getRect(_subject);
      expect(
        link.width,
        greaterThanOrEqualTo(TapTargetSize.currentMinimum.width),
      );
      expect(
        tester.getRect(find.byKey(neighbour)).left,
        greaterThanOrEqualTo(link.right),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('a customWidth below the icon still draws the whole icon', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(_widget(isExternal: true, customWidth: 4)),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(_icon).width, 16);
    });
  });

  group('StratumLinkText text', () {
    for (final (name, build) in <(String, Widget Function())>[
      ('text', () => _widget(text: '')),
      ('externalLabel', () => _widget(externalLabel: '')),
    ]) {
      test('an empty $name asserts in debug builds', () {
        expect(build, throwsAssertionNaming('StratumLinkText.$name'));
      });
    }
  });

  group('StratumLinkText accessibility gate', () {
    testWidgets('contrast and labels: text contrast and labeled tap targets '
        'pass', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_pageHost(_widget()));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('keyboard and focus: Tab reaches the link and paints a ring '
        'unlike the idle one', (tester) async {
      await tester.pumpWidget(_keyboardHost(_widget()));
      final idle = _ringColor(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(_ringColor(tester), isNot(isSameColorAs(idle)));
    });

    for (final (source, app, platform) in [
      ('no', false, false),
      ('app', true, false),
      ('platform', false, true),
    ]) {
      testWidgets('reduced motion: with $source reduced motion the underline '
          'fades to its hovered color over the fast duration', (tester) async {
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
        final target = _colors(tester).text.color.blue.withValues(alpha: 0.6);
        final gesture = await _mouse(tester);
        await gesture.moveTo(tester.getCenter(_words));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 1));
        final settled = isSameColorAs(target);
        expect(_underline(tester), isNot(settled));
        await tester.pumpAndSettle();
        expect(_underline(tester), settled);
      });
    }

    testWidgets('text scale: twice the text size shows no overflow', (
      tester,
    ) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: themedHost(_widget(isExternal: true)),
        ),
      );
      expect(tester.takeException(), isNull);
    });

    for (final (axis, width, height) in <(String, double?, double?)>[
      ('customWidth', 90, null),
      ('customHeight', null, 20),
    ]) {
      testWidgets('text scale: twice the text size at a $axis shows no '
          'overflow', (tester) async {
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: themedHost(
              _widget(
                isExternal: true,
                customWidth: width,
                customHeight: height,
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
      });
    }

    for (final width in [60.0, 70.0, 80.0, 90.0, 100.0]) {
      testWidgets('an external link wrapped at a customWidth of $width keeps '
          'its icon on the line of the last word', (tester) async {
        await tester.pumpWidget(
          themedHost(
            _widget(
              text: 'one two three four five six seven',
              isExternal: true,
              customWidth: width,
            ),
          ),
        );
        final word = tester.getRect(find.text('seven'));
        final icon = tester.getRect(_icon);
        expect(icon.center.dy, inInclusiveRange(word.top, word.bottom));
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('a multi-word external link at twice the text size draws its '
        'last word at the size of the words before it', (tester) async {
      Widget host(Widget child) => MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(2)),
        child: themedHost(child),
      );
      await tester.pumpWidget(host(_widget(text: 'one two')));
      final plain = tester.getRect(_words).height;
      await tester.pumpWidget(host(_widget(text: 'one two', isExternal: true)));
      expect(tester.getRect(find.text('two')).height, closeTo(plain, 1));
    });

    testWidgets('a single long word in a narrow box keeps the icon and its '
        'underline on the last line', (tester) async {
      const address = 'https://example.com/a/very/long/path/that/never/breaks';
      await tester.pumpWidget(
        themedHost(_widget(text: address, isExternal: true)),
      );
      final line = tester.getRect(find.text(address)).height;
      await tester.pumpWidget(
        themedHost(_widget(text: address, isExternal: true, customWidth: 100)),
      );
      final word = tester.getRect(find.byType(Text).first);
      final icon = tester.getRect(_icon);
      final bar = tester.getRect(find.byKey(linkIconUnderlineKey));
      expect(word.height, greaterThan(line));
      expect(icon.center.dy, inInclusiveRange(word.bottom - line, word.bottom));
      expect(bar.bottom, closeTo(word.bottom, 1));
    });

    testWidgets('an external link underlines its icon and the gap before it', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(_widget(isExternal: true)));
      final gap = StratumTheme.of(tester.element(_subject)).space.xs5;
      final icon = tester.getRect(_icon);
      final bar = tester.getRect(find.byKey(linkIconUnderlineKey));
      expect(bar.left, closeTo(icon.left - gap, 1));
      expect(bar.right, closeTo(icon.right, 1));
      await tester.pumpWidget(
        themedHost(_widget(isExternal: true, underlined: false)),
      );
      expect(find.byKey(linkIconUnderlineKey), findsNothing);
      await tester.pumpWidget(themedHost(_widget()));
      expect(find.byKey(linkIconUnderlineKey), findsNothing);
    });

    for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
      for (final size in [WidgetSize.medium, WidgetSize.small]) {
        testWidgets(
          'target size: the ${size.name} link keeps the ${platform.name} '
          'target around its words and runs from a tap beside them',
          (tester) async {
            debugDefaultTargetPlatformOverride = platform;
            addTearDown(() => debugDefaultTargetPlatformOverride = null);
            final calls = <int>[];
            await tester.pumpWidget(
              themedHost(_widget(size: size, onPressed: _count(calls))),
            );
            final minimum = TapTargetSize.minimumFor(platform, web: false);
            final target = tester.getSize(find.byType(StratumInkWell));
            expect(target.width, greaterThanOrEqualTo(minimum.width));
            expect(target.height, greaterThanOrEqualTo(minimum.height));
            expect(tester.getSize(_words).height / 2, lessThan(20));
            await tester.tapAt(
              tester.getCenter(find.byType(StratumInkWell)) +
                  const Offset(0, 20),
            );
            expect(calls, [1]);
          },
        );
      }
    }

    testWidgets('screen reader: the node reads as a link labelled by its '
        'text', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_widget()));
      expect(
        tester.getSemantics(find.bySemanticsLabel(_text)),
        matchesSemantics(
          label: _text,
          isLink: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('contrast in every theme: text contrast passes in every '
        'bundled theme', (tester) async {
      final handle = tester.ensureSemantics();
      final themes = [
        defaultThemeSet.light,
        defaultThemeSet.dark,
        defaultThemeSet.highContrastLight,
        defaultThemeSet.highContrastDark,
      ].nonNulls;
      for (final theme in themes) {
        await tester.pumpWidget(_pageHost(_widget(), theme: theme));
        await tester.pumpAndSettle();
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      }
      handle.dispose();
    });

    testWidgets('color-only meaning: the underline and the outside icon show '
        'under high contrast', (tester) async {
      await tester.pumpWidget(_highContrastHost(_widget(isExternal: true)));
      expect(_underline(tester), isNotNull);
      expect(_icon, findsOneWidget);
    });

    testWidgets('theme look: the link color follows the theme', (tester) async {
      await tester.pumpWidget(
        themedHost(_widget(), theme: defaultThemeSet.light),
      );
      final light = _foreground(tester);
      await tester.pumpWidget(
        themedHost(_widget(), theme: defaultThemeSet.dark),
      );
      await tester.pumpAndSettle();
      expect(_foreground(tester), isNot(isSameColorAs(light)));
    });

    testWidgets('custom style: a set color shows and the unset disabled color '
        'keeps the theme default', (tester) async {
      const mine = Color(0xFF123456);
      await tester.pumpWidget(
        themedHost(
          _widget(
            isExternal: true,
            customStyle: const StratumLinkTextStyle(color: mine),
          ),
        ),
      );
      expect(_foreground(tester), isSameColorAs(mine));
      expect(_iconColor(tester), isSameColorAs(mine));
      expect(_underline(tester), isSameColorAs(mine.withValues(alpha: 0.2)));

      await tester.pumpWidget(
        themedHost(
          _widget(
            disabled: true,
            customStyle: const StratumLinkTextStyle(color: mine),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final tertiary = _colors(tester).text.defaults.tertiary;
      expect(_foreground(tester), isSameColorAs(tertiary));
    });
  });

  group('LinkSurface inline', () {
    testWidgets('an inline link takes the surrounding font, size, and weight, '
        'wraps inside its own box, and keeps the size of its words', (
      tester,
    ) async {
      const inline = TextStyle(fontSize: 20, fontWeight: FontWeight.w700);
      await tester.pumpWidget(
        themedHost(
          const SizedBox(
            width: 100,
            child: LinkSurface(
              text: 'one two three four five six',
              onPressed: _noop,
              isExternal: false,
              inlineStyle: inline,
            ),
          ),
        ),
      );
      final words = tester.widget<Text>(find.byType(Text)).style!;
      expect(words.fontSize, 20);
      expect(words.fontWeight, FontWeight.w700);
      final box = tester.getSize(find.byType(LinkSurface));
      expect(box.width, lessThanOrEqualTo(100));
      expect(box.height, tester.getSize(find.byType(Text)).height);
      expect(box.height, greaterThan(20 * 1.2));
    });
  });
}
