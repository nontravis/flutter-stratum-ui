import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter/rendering.dart'
    show
        ColorFilterLayer,
        RenderAnimatedOpacity,
        RenderParagraph,
        RenderRepaintBoundary,
        RendererBinding;
import 'package:flutter/semantics.dart';
import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart';
import 'package:flutter_stratum_ui/src/components/common/feedback_slot_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/list_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/link_text/stratum_link_text_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/link_text/stratum_link_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/control/link/link_surface.dart';
import 'package:flutter_stratum_ui/src/components/control/link/link_text.dart';
import 'package:flutter_stratum_ui/src/components/control/link/link_underline.dart';
import 'package:flutter_stratum_ui/src/themes/constant/font_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:flutter_stratum_ui/src/themes/typography/typography.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:yaml/yaml.dart';

import '../../common/fakes/assertion_matchers.dart';
import '../../common/fakes/cursor_probe.dart'
    show sentinelCursor, withCursorSentinel;
import '../../common/fakes/fake_stratum_theme.dart';

const _text = 'Terms and conditions';

Finder get _subject => find.byType(StratumLinkText);
Finder get _words =>
    find.descendant(of: _subject, matching: find.byType(Text)).first;
Finder get _icon => find.byIcon(PhosphorIconsRegular.arrowSquareOut);

/// The tap callback that records every call into [calls].
VoidCallback _count(List<int> calls) =>
    () => calls.add(calls.length + 1);

void _noop() {}

Widget _widget({
  String text = _text,
  VoidCallback? onPressed = _noop,
  bool? isExternal,
  String? externalLabel,
  String? semanticLabel,
  bool underlined = true,
  WidgetSize? size,
  double? customWidth,
  double? customHeight,
  bool disabled = false,
  FullWidgetState state = FullWidgetState.normal,
  StratumLinkTextStyle? customStyle,
  ThemeMode? themeMode,
}) => StratumLinkText(
  text: text,
  onPressed: onPressed,
  isExternal: isExternal,
  externalLabel: externalLabel,
  semanticLabel: semanticLabel,
  underlined: underlined,
  size: size,
  customWidth: customWidth,
  customHeight: customHeight,
  disabled: disabled,
  state: state,
  customStyle: customStyle,
  themeMode: themeMode,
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

/// The rectangles the underline boxes under [links] paint, in global
/// coordinates, each with its color.
List<(Rect, Color)> _underlines(WidgetTester tester, Finder links) {
  final found = <(Rect, Color)>[];
  final boxes = find.descendant(
    of: links,
    matching: find.byKey(linkUnderlineKey),
  );
  for (var index = 0; index < boxes.evaluate().length; index++) {
    final box = tester.renderObject<RenderBox>(boxes.at(index));
    final canvas = TestRecordingCanvas();
    box.paint(TestRecordingPaintingContext(canvas), Offset.zero);
    final origin = box.localToGlobal(Offset.zero);
    for (final call in canvas.invocations) {
      if (call.invocation.memberName != #drawRect) continue;
      final [rect as Rect, paint as Paint] =
          call.invocation.positionalArguments;
      found.add((rect.shift(origin), paint.color));
    }
  }
  return found;
}

/// The color the link's underline is painted in, or null for none.
Color? _underline(WidgetTester tester) =>
    _underlines(tester, _subject).firstOrNull?.$2;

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

/// The fade the subtree shows now: the product of every animated opacity.
double _fadeNow(WidgetTester tester) => tester.allRenderObjects
    .whereType<RenderAnimatedOpacity>()
    .toSet()
    .fold(1.0, (product, render) => product * render.opacity.value);

/// The gray amount of every grayscale look that draws one now.
List<double> _grays(WidgetTester tester) => [
  for (final look
      in tester.allRenderObjects.whereType<RenderGrayLook>().toSet())
    if (look.gray > 0) look.gray,
];

int _filterLayers(WidgetTester tester) =>
    tester.layers.whereType<ColorFilterLayer>().length;

/// How many labelled nodes of the tree read disabled; the base wrapper's
/// unlabelled container node is no node a screen reader stops on.
int _disabledLabelledNodes(WidgetTester tester) {
  var count = 0;
  void visit(SemanticsNode node) {
    final data = node.getSemanticsData();
    if (data.label.isNotEmpty &&
        data.flagsCollection.isEnabled == Tristate.isFalse) {
      count++;
    }
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  var root = tester.getSemantics(_subject);
  while (root.parent != null) {
    root = root.parent!;
  }
  visit(root);
  return count;
}

const _boundaryKey = ValueKey<String>('boundary');

/// [child] centred on a white page inside a boundary the pixel test reads.
Widget _pixelHost(
  Widget child, {
  StratumThemeData? theme,
  double height = 60,
}) => themedHost(
  theme: theme ?? fakeTheme,
  RepaintBoundary(
    key: _boundaryKey,
    child: ColoredBox(
      color: const Color(0xFFFFFFFF),
      child: SizedBox(
        width: 200,
        height: height,
        child: Center(child: child),
      ),
    ),
  ),
);

/// The channels of the pixel at the middle of the boundary.
Future<List<int>> _centerPixel(WidgetTester tester) async {
  late List<int> channels;
  await tester.runAsync(() async {
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(_boundaryKey),
    );
    final image = await boundary.toImage();
    final data = (await image.toByteData())!;
    final index = (image.height ~/ 2 * image.width + image.width ~/ 2) * 4;
    channels = [for (var i = 0; i < 3; i++) data.getUint8(index + i)];
  });
  return channels;
}

/// Inter under a family of its own, so no other test draws with it: the test
/// font's baseline sits too high for the underline to reach Figma's offset.
const _inter = 'LinkTextInter';

Future<void> _loadInter() {
  final bytes = File('test/fixtures/fonts/InterVariable.ttf').readAsBytesSync();
  return (FontLoader(
    _inter,
  )..addFont(Future.syncValue(ByteData.sublistView(bytes)))).load();
}

/// A font with no letters, so words under it draw in the fallback font, which
/// reaches further under the baseline than it does.
const _symbols = 'LinkTextSymbols';

Future<void> _loadSymbols() {
  final bytes = File('assets/fonts/icons/PhosphorRegular.otf')
      .readAsBytesSync();
  return (FontLoader(
    _symbols,
  )..addFont(Future.syncValue(ByteData.sublistView(bytes)))).load();
}

/// The fake theme with body text in [_inter], on the medium 24 px and the
/// small 16 px lines.
StratumThemeData _interTheme() {
  const type =
      '{ weight: 400, sizes: { s12: { spaceHeight: 4 }, '
      's14: { spaceHeight: 10 } } }';
  final document = loadYaml('''
typography:
  fonts:
    real: { family: $_inter }
  families:
    default:
      header: real
      paragraph: real
      body: real
      table: real
      number: real
      code: real
      mono: real
  types:
    header: $type
    paragraph: $type
    number: $type
    code: $type
    body: $type
''') as YamlMap;
  return fakeStratumTheme(
    typography: StratumTypography.fromYaml(document['typography'] as YamlMap),
  );
}

/// The horizontal extent of the characters [start] to [end] of the words, in
/// global coordinates.
(double, double) _extent(WidgetTester tester, int start, int end) {
  final paragraph = tester.renderObject<RenderParagraph>(
    find.descendant(of: _words, matching: find.byType(RichText)).first,
  );
  final box = paragraph
      .getBoxesForSelection(TextSelection(baseOffset: start, extentOffset: end))
      .single;
  final origin = paragraph.localToGlobal(Offset.zero).dx;
  return (origin + box.left, origin + box.right);
}

/// A page height that centres the words of an external link, one pixel taller
/// than their line, on a whole pixel.
const double _pixelAlignedHeight = 61;

/// The rows of pixels, from the top of the words, that are not the white page
/// in each column of [columns], read off a boundary.
Future<List<Map<int, Color>>> _inkedRows(
  WidgetTester tester,
  List<double> columns,
) async {
  final words = tester.getRect(_words);
  final origin = tester.getTopLeft(find.byKey(_boundaryKey));
  final rows = <Map<int, Color>>[];
  await tester.runAsync(() async {
    final image = await tester
        .renderObject<RenderRepaintBoundary>(find.byKey(_boundaryKey))
        .toImage();
    final data = (await image.toByteData())!;
    for (final column in columns) {
      final x = (column - origin.dx).floor();
      final inked = <int, Color>{};
      for (var row = 0; row < words.height.round() + 4; row++) {
        final y = (words.top - origin.dy).round() + row;
        final i = (y * image.width + x) * 4;
        final color = Color.fromARGB(
          255,
          data.getUint8(i),
          data.getUint8(i + 1),
          data.getUint8(i + 2),
        );
        if (color != const Color(0xFFFFFFFF)) inked[row] = color;
      }
      rows.add(inked);
    }
    image.dispose();
  });
  return rows;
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

/// The cursor the mouse shows when it rests on the center of [target].
Future<MouseCursor?> _cursorOver(WidgetTester tester, Finder target) async {
  final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
  addTearDown(gesture.removePointer);
  await gesture.addPointer(location: tester.getCenter(target));
  await tester.pump();
  return RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1);
}

void main() {
  setUpAll(() async {
    await _loadInter();
    await _loadSymbols();
  });

  group('StratumLinkText mouse cursor', () {
    testWidgets('mouse cursor: an enabled link shows the hand on desktop', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(withCursorSentinel(_widget())));
      expect(await _cursorOver(tester, _words), SystemMouseCursors.click);
    });

    testWidgets(
      'mouse cursor: a link with no onPressed shows no cursor of its own',
      (tester) async {
        await tester.pumpWidget(
          themedHost(withCursorSentinel(_widget(onPressed: null))),
        );
        expect(await _cursorOver(tester, _words), sentinelCursor);
      },
    );

    for (final (name, build) in <(String, Widget Function())>[
      (
        'a link under a disabled ancestor',
        () => StratumDisabled(disabled: true, child: _widget()),
      ),
      ('a disabled link with onPressed set', () => _widget(disabled: true)),
    ]) {
      testWidgets('mouse cursor: $name shows the forbidden cursor', (
        tester,
      ) async {
        await tester.pumpWidget(themedHost(withCursorSentinel(build())));
        expect(await _cursorOver(tester, _words), SystemMouseCursors.forbidden);
      });
    }

    testWidgets('mouse cursor: an external link shows the hand over its '
        'icon', (tester) async {
      await tester.pumpWidget(
        themedHost(withCursorSentinel(_widget(isExternal: true))),
      );
      expect(await _cursorOver(tester, _icon), SystemMouseCursors.click);
    });

    testWidgets('mouse cursor: a link inside a SelectionArea shows the hand, '
        'not the I-beam', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: SelectionArea(child: themedHost(withCursorSentinel(_widget()))),
        ),
      );
      expect(await _cursorOver(tester, _words), SystemMouseCursors.click);
    });

    testWidgets('mouse cursor: a link on the web shows the hand', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(withCursorSentinel(_widget())));
      expect(await _cursorOver(tester, _words), SystemMouseCursors.click);
    }, skip: !kIsWeb);
  });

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

      testWidgets('a link with no external mark outside a feedback surface '
          'shows no outside icon and reads its text alone in '
          '${locale.languageCode}', (tester) async {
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

  group('StratumLinkText in a feedback surface', () {
    Widget underScope(
      Widget link, {
      bool? linkIsExternal = true,
      List<Widget>? slots,
      VoidCallback? afterPress,
    }) => themedHost(
      FeedbackSlotScope(
        linkIsExternal: linkIsExternal,
        slots: slots,
        afterPress: afterPress,
        child: link,
      ),
    );

    testWidgets('a link with no external mark under a slot scope shows the '
        'outside icon and adds the external label', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(underScope(_widget()));

      expect(_icon, findsOneWidget);
      expect(_node(tester).label, '$_text\nopens in a new tab');
      handle.dispose();
    });

    testWidgets('a link marked not external under a slot scope shows no '
        'outside icon', (tester) async {
      await tester.pumpWidget(underScope(_widget(isExternal: false)));

      expect(_icon, findsNothing);
    });

    testWidgets('an unmarked link under a slot scope reserves the outside '
        "icon's width in its least width", (tester) async {
      await tester.pumpWidget(underScope(_widget(customWidth: 4)));

      expect(tester.takeException(), isNull);
      expect(tester.getSize(_icon).width, 16);
    });

    testWidgets("a pressed slot link runs its callback, then the scope's "
        'after-press hook', (tester) async {
      final calls = <String>[];
      final slot = _widget(onPressed: () => calls.add('press'));
      await tester.pumpWidget(
        underScope(slot, slots: [slot], afterPress: () => calls.add('after')),
      );

      await tester.tap(_subject);

      expect(calls, ['press', 'after']);
    });

    for (final (name, disabled, onPressed) in <(String, bool, bool)>[
      ('disabled', true, true),
      ('with no callback', false, false),
    ]) {
      testWidgets('a disabled slot link runs no after-press hook when '
          '$name', (tester) async {
        final calls = <String>[];
        final slot = _widget(
          disabled: disabled,
          onPressed: onPressed ? () => calls.add('press') : null,
        );
        await tester.pumpWidget(
          underScope(slot, slots: [slot], afterPress: () => calls.add('after')),
        );

        await tester.tap(_subject, warnIfMissed: false);

        expect(calls, isEmpty);
      });
    }

    testWidgets("an unsized link takes the scope's size, and a sized one "
        'keeps its own', (tester) async {
      Future<double?> fontSize(Widget link) async {
        await tester.pumpWidget(
          themedHost(
            FeedbackSlotScope(linkSize: WidgetSize.small, child: link),
          ),
        );
        return _wordsStyle(tester).fontSize;
      }

      Future<double?> plain(WidgetSize size) async {
        await tester.pumpWidget(themedHost(_widget(size: size)));
        return _wordsStyle(tester).fontSize;
      }

      expect(await fontSize(_widget()), await plain(WidgetSize.small));
      expect(
        await fontSize(_widget(size: WidgetSize.medium)),
        await plain(WidgetSize.medium),
      );
      expect(
        await plain(WidgetSize.small),
        isNot(await plain(WidgetSize.medium)),
      );
    });

    testWidgets("an unmoded link takes the scope's theme mode", (tester) async {
      Future<Color> color({ThemeMode? scopeMode, ThemeMode? ownMode}) async {
        await tester.pumpWidget(
          StratumThemeApplication(
            themes: defaultThemeSet,
            themeMode: ThemeMode.light,
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: FeedbackSlotScope(
                linkThemeMode: scopeMode,
                child: _widget(themeMode: ownMode),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        return _foreground(tester);
      }

      final inApp = await color();
      final inScope = await color(scopeMode: ThemeMode.dark);
      expect(inScope, isNot(isSameColorAs(inApp)));
      expect(
        inScope,
        isSameColorAs(defaultThemeSet.dark!.color.text.color.blue),
      );
      expect(
        await color(scopeMode: ThemeMode.dark, ownMode: ThemeMode.light),
        isSameColorAs(inApp),
      );
    });

    testWidgets("an unstyled link takes the scope's colors, each field its "
        'own customStyle leaves null', (tester) async {
      const surface = StratumLinkTextStyle(
        color: Color(0xFF112233),
        underlineColor: Color(0xFF445566),
      );
      await tester.pumpWidget(
        themedHost(FeedbackSlotScope(linkStyle: surface, child: _widget())),
      );
      await tester.pumpAndSettle();
      expect(_foreground(tester), isSameColorAs(surface.color!));
      expect(_underline(tester), isSameColorAs(surface.underlineColor!));

      const own = Color(0xFFAA0000);
      await tester.pumpWidget(
        themedHost(
          FeedbackSlotScope(
            linkStyle: surface,
            child: _widget(customStyle: const StratumLinkTextStyle(color: own)),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(_foreground(tester), isSameColorAs(own));
      expect(_underline(tester), isSameColorAs(surface.underlineColor!));
    });

    testWidgets("a link that is not one of the scope's slot widgets runs no "
        'hook', (tester) async {
      final calls = <String>[];
      final other = _widget(onPressed: () => calls.add('press'));
      await tester.pumpWidget(
        underScope(
          _widget(onPressed: () => calls.add('press')),
          slots: [other],
          afterPress: () => calls.add('after'),
        ),
      );

      await tester.tap(_subject);

      expect(calls, ['press']);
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
        '$name ${ownCause ? 'draws the normal look in gray' : 'fades once'}, '
        'takes no Tab stop, ignores a tap, and reads disabled',
        (tester) async {
          final handle = tester.ensureSemantics();
          final calls = <int>[];
          await tester.pumpWidget(_keyboardHost(build(_count(calls))));
          final dim = StratumThemeApplication.of(tester.element(_subject))
              .opacity
              .disabled;
          expect(
            _foreground(tester),
            isSameColorAs(_colors(tester).text.color.blue),
          );
          expect(_fadeNow(tester), closeTo(dim, 0.001));
          expect(_grays(tester), ownCause ? [1.0] : isEmpty);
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

    for (final (name, link) in <(String, Widget)>[
      ('disabled: true', _widget(isExternal: true, disabled: true)),
      ('a null onPressed', _widget(isExternal: true, onPressed: null)),
    ]) {
      testWidgets('$name paints the words, the icon, and the underline in the '
          'normal look, in one gray color filter layer at the disabled '
          'opacity', (tester) async {
        await tester.pumpWidget(themedHost(link));
        final blue = _colors(tester).text.color.blue;
        final dim = StratumThemeApplication.of(tester.element(_subject))
            .opacity
            .disabled;
        expect(_foreground(tester), isSameColorAs(blue));
        expect(_iconColor(tester), isSameColorAs(blue));
        expect(_underline(tester), isSameColorAs(blue.withValues(alpha: 0.2)));
        expect(_grays(tester), [1.0]);
        expect(_filterLayers(tester), 1);
        expect(_fadeNow(tester), closeTo(dim, 0.001));
      });
    }

    testWidgets('a disabled link paints the luminance gray of the link color '
        'at the disabled opacity', (tester) async {
      await tester.pumpWidget(
        _pixelHost(_widget(text: 'MMMMMM', disabled: true)),
      );
      final blue = _colors(tester).text.color.blue;
      final luminance =
          0.3 * (blue.r * 255) + 0.59 * (blue.g * 255) + 0.11 * (blue.b * 255);
      final dim = StratumThemeApplication.of(tester.element(_subject))
          .opacity
          .disabled;
      final expected = (luminance * dim + 255 * (1 - dim)).round();
      for (final channel in await _centerPixel(tester)) {
        expect((channel - expected).abs(), lessThanOrEqualTo(2));
      }
    });

    testWidgets('a link enabled again after being disabled holds no color '
        'filter layer', (tester) async {
      await tester.pumpWidget(themedHost(_widget(disabled: true)));
      expect(_filterLayers(tester), 1);
      await tester.pumpWidget(themedHost(_widget()));
      await tester.pumpAndSettle();
      expect(_filterLayers(tester), 0);
      expect(_grays(tester), isEmpty);
    });

    testWidgets('an enabled link pushes no color filter layer and no opacity '
        'layer', (tester) async {
      await tester.pumpWidget(themedHost(_widget()));
      expect(_filterLayers(tester), 0);
      expect(_grays(tester), isEmpty);
      expect(_fadeNow(tester), 1);
    });

    for (final flag in [false, true]) {
      testWidgets('a disabled link grays once under a theme whose flag is '
          '$flag', (tester) async {
        await tester.pumpWidget(
          themedHost(
            _widget(disabled: true),
            theme: fakeTheme.copyWith(disabledGrayscale: flag),
          ),
        );

        expect(_grays(tester), [1.0]);
        expect(_filterLayers(tester), 1);
      });
    }

    for (final (name, link) in <(String, Widget)>[
      ('disabled: true', _widget(disabled: true)),
      ('a null onPressed', _widget(onPressed: null)),
    ]) {
      testWidgets(
        '$name exposes exactly one labelled node that reads disabled',
        (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(themedHost(link));
          expect(_disabledLabelledNodes(tester), 1);
          handle.dispose();
        },
      );
    }

    testWidgets('reduced motion: a link that turns disabled still moves its '
        'gray with its fade', (tester) async {
      Widget host({required bool disabled}) => MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: themedHost(_widget(disabled: disabled)),
      );
      await tester.pumpWidget(host(disabled: false));
      await tester.pumpWidget(host(disabled: true));
      await tester.pump(const Duration(milliseconds: 1));
      final midway = _grays(tester);
      expect(midway, hasLength(1));
      expect(midway.single, inExclusiveRange(0, 1));
      await tester.pumpAndSettle();
      expect(_grays(tester), [1.0]);
    });
  });

  group('StratumLinkText under a disabled ancestor', () {
    testWidgets('an enabled link under a StratumDisabled with no gray draws '
        'its normal color faded once with no gray', (tester) async {
      await tester.pumpWidget(
        themedHost(
          StratumDisabled(disabled: true, grayscale: false, child: _widget()),
        ),
      );
      final dim = StratumThemeApplication.of(tester.element(_subject))
          .opacity
          .disabled;
      expect(
        _foreground(tester),
        isSameColorAs(_colors(tester).text.color.blue),
      );
      expect(_fadeNow(tester), closeTo(dim, 0.001));
      expect(_grays(tester), isEmpty);
      expect(_filterLayers(tester), 0);
    });

    for (final (name, link) in <(String, Widget)>[
      ('disabled: true', _widget(disabled: true)),
      ('a null onPressed', _widget(onPressed: null)),
    ]) {
      testWidgets('$name under a fading ancestor with no gray shows one fade '
          'and its own gray at full opacity', (tester) async {
        await tester.pumpWidget(
          themedHost(StratumDisabled(disabled: true, child: link)),
        );
        final blue = _colors(tester).text.color.blue;
        final dim = StratumThemeApplication.of(tester.element(_subject))
            .opacity
            .disabled;
        expect(_foreground(tester), isSameColorAs(blue));
        expect(_underline(tester), isSameColorAs(blue.withValues(alpha: 0.2)));
        expect(_fadeNow(tester), closeTo(dim, 0.001));
        expect(_grays(tester), [1.0]);
      });
    }

    testWidgets('a disabled link under a fading ancestor that grays too adds '
        'no second gray', (tester) async {
      await tester.pumpWidget(
        themedHost(
          StratumDisabled(
            disabled: true,
            grayscale: true,
            child: _widget(disabled: true),
          ),
        ),
      );
      expect(_grays(tester), [1.0]);
      expect(_filterLayers(tester), 1);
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
      testWidgets('an enabled link under a StratumDisabled ancestor with '
          '$name draws its normal look, still refuses a press, and reads '
          'disabled', (tester) async {
        final handle = tester.ensureSemantics();
        final calls = <int>[];
        await tester.pumpWidget(
          themedHost(ancestor(_widget(onPressed: _count(calls)))),
        );
        expect(
          _foreground(tester),
          isSameColorAs(_colors(tester).text.color.blue),
        );
        expect(_grays(tester), isEmpty);
        expect(_filterLayers(tester), 0);
        expect(_fadeNow(tester), 1);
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
      });
    }

    testWidgets('an enabled StratumDisabled between the ancestor and a '
        "disabled link keeps the ancestor's one fade", (tester) async {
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
      expect(_fadeNow(tester), closeTo(dim, 0.001));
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

  group('StratumLinkText disabled state', () {
    for (final state in [FullWidgetState.hovered, FullWidgetState.pressed]) {
      testWidgets('a forced ${state.name} state on a disabled link keeps the '
          'idle underline', (tester) async {
        await tester.pumpWidget(
          themedHost(_widget(disabled: true, state: state)),
        );
        await tester.pumpAndSettle();
        final blue = _colors(tester).text.color.blue;
        expect(_underline(tester), isSameColorAs(blue.withValues(alpha: 0.2)));
      });
    }
  });

  group('StratumLinkText underline', () {
    testWidgets('a link wrapped onto two lines draws one underline under '
        'each, the last running on through the icon', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _widget(text: 'one two three', isExternal: true, customWidth: 80),
          theme: _interTheme(),
        ),
      );
      final words = tester.getRect(_words);
      final lines = _underlines(tester, _subject);
      expect(lines, hasLength(2));
      expect(lines.first.$1.top, words.top + 23);
      expect(lines.first.$1.left, words.left);
      // "one two", without the space it wraps at.
      final (start, end) = _extent(tester, 0, 7);
      expect(lines.first.$1.width, closeTo(end - start, 0.5));
      expect(lines.last.$1.top, tester.getRect(find.text('three')).top + 23);
      expect(lines.last.$1.right, closeTo(tester.getRect(_icon).right, 0.5));
    });

    testWidgets('right to left draws one underline from the icon through the '
        'last word', (tester) async {
      await tester.pumpWidget(
        themedHost(
          Directionality(
            textDirection: TextDirection.rtl,
            child: _widget(text: 'ab cd', isExternal: true),
          ),
        ),
      );
      final words = tester.getRect(_words);
      final lines = _underlines(tester, _subject);
      expect(lines, hasLength(1));
      expect(lines.single.$1.left, closeTo(tester.getRect(_icon).left, 0.5));
      expect(lines.single.$1.right, closeTo(words.right, 0.5));
    });

    testWidgets('twice the text size draws the one underline twice as thick, '
        'on the bottom of the taller line', (tester) async {
      Widget host(Widget child) => MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(2)),
        child: themedHost(child, theme: _interTheme()),
      );
      await tester.pumpWidget(host(_widget(text: 'ab cd')));
      // The height of one line: an icon-free link holds nothing else.
      final line = tester.getSize(_words).height;
      await tester.pumpWidget(host(_widget(text: 'ab cd', isExternal: true)));
      final words = tester.getRect(_words);
      final lines = _underlines(tester, _subject);
      expect(lines, hasLength(1));
      expect(lines.single.$1.top, closeTo(words.top + line - 2, 0.5));
      expect(lines.single.$1.height, closeTo(2, 0.01));
      expect(lines.single.$1.left, closeTo(words.left, 0.5));
      expect(lines.single.$1.right, closeTo(words.right, 0.5));
    });

    for (final (name, isExternal) in [
      ('a one-word external link', true),
      ('a link with no icon', false),
    ]) {
      testWidgets('$name draws one underline across the whole link', (
        tester,
      ) async {
        await tester.pumpWidget(
          themedHost(
            _widget(text: 'terms', isExternal: isExternal),
            theme: _interTheme(),
          ),
        );
        final word = tester.getRect(find.text('terms'));
        final end = isExternal ? tester.getRect(_icon).right : word.right;
        final lines = _underlines(tester, _subject);
        expect(lines, hasLength(1));
        expect(lines.single.$1.top, word.top + 23);
        expect(lines.single.$1.left, closeTo(word.left, 0.5));
        expect(lines.single.$1.right, closeTo(end, 0.5));
      });
    }

    for (final (name, text, width, count) in [
      ('a line of Thai and Latin words', 'ข้อกำหนด & terms', null, 1),
      ('each wrapped line', 'terms terms', 400.0, 2),
    ]) {
      testWidgets('with words from a fallback font of other metrics, $name '
          'has one underline under its own baseline', (tester) async {
        // Large enough that the two fonts' depths differ by whole pixels.
        const style = TextStyle(
          fontFamily: _symbols,
          fontFamilyFallback: [_inter],
          fontSize: 120,
        );
        await tester.pumpWidget(
          themedHost(
            LinkSurface(
              text: text,
              onPressed: _noop,
              isExternal: false,
              width: width,
              inlineStyle: style,
            ),
          ),
        );
        final paragraph = tester.renderObject<RenderParagraph>(find.text(text));
        List<LineMetrics> measure(InlineSpan span) {
          final painter = TextPainter(
            text: span,
            textDirection: TextDirection.ltr,
          )..layout(maxWidth: paragraph.constraints.maxWidth);
          final metrics = painter.computeLineMetrics();
          painter.dispose();
          return metrics;
        }

        final descent = measure(
          TextSpan(text: ' ', style: paragraph.text.style),
        ).single.descent;
        final top = tester.getTopLeft(find.text(text)).dy;
        final lines = _underlines(tester, find.byType(LinkSurface));
        expect(lines, hasLength(count));
        for (final (index, metrics) in measure(paragraph.text).indexed) {
          expect(
            lines[index].$1.top,
            closeTo(
              top + metrics.baseline + math.min(0.42 * 120, descent - 1),
              1,
            ),
          );
        }
      });
    }

    testWidgets('a link in text with a tall line keeps its underline 0.42 em '
        'under the baseline', (tester) async {
      await tester.pumpWidget(
        themedHost(
          const LinkSurface(
            text: 'terms',
            onPressed: _noop,
            isExternal: false,
            inlineStyle: TextStyle(fontSize: 20, height: 3),
          ),
        ),
      );
      final words = tester.getRect(find.text('terms'));
      final paragraph = tester.renderObject<RenderParagraph>(
        find.text('terms'),
      );
      final baseline = paragraph.getDryBaseline(
        paragraph.constraints,
        TextBaseline.alphabetic,
      )!;
      final line = _underlines(tester, find.byType(LinkSurface)).single.$1;
      expect(line.top, closeTo(words.top + baseline + 8.4, 0.5));
      expect(line.bottom, lessThan(words.bottom));
    });

    testWidgets('a hovered external link draws one shade from its first word '
        'through its icon', (tester) async {
      await tester.pumpWidget(
        _pixelHost(
          _widget(
            text: 'ab cd',
            isExternal: true,
            state: FullWidgetState.hovered,
          ),
          theme: _interTheme(),
          height: _pixelAlignedHeight,
        ),
      );
      await tester.pumpAndSettle();
      // Inside the antialiased ends of the line.
      final left = tester.getRect(_words).left.ceil() + 1;
      final right = tester.getRect(_icon).right.floor() - 1;
      final rows = await _inkedRows(tester, [
        for (var x = left; x < right; x++) x.toDouble(),
      ]);
      final shades = {for (final column in rows) column[23]};
      expect(shades, hasLength(1));
      expect(shades.single, isNotNull);
    });

    for (final (size, top) in [
      (WidgetSize.medium, 23),
      (WidgetSize.small, 15),
    ]) {
      testWidgets('the ${size.name} underline is one pixel thick with its top '
          '$top pixels under the top of the line', (tester) async {
        await tester.pumpWidget(
          _pixelHost(
            _widget(text: 'ab cd', isExternal: true, size: size),
            theme: _interTheme(),
            height: _pixelAlignedHeight,
          ),
        );
        await tester.pumpAndSettle();
        // The middle of the space, where no glyph draws.
        final (left, right) = _extent(tester, 2, 3);
        final rows = await _inkedRows(tester, [(left + right) / 2]);
        expect(rows.single.keys, [top]);
      });
    }

    for (final (name, text, rows) in [
      ('a leading newline', '\nterms', [1]),
      ('a leading line separator', '\u2028terms', [1]),
      ('a line of only a zero-width space', 'ab\n\u200B\ncd', [0, 2]),
    ]) {
      testWidgets('a link with $name underlines only the lines that draw', (
        tester,
      ) async {
        await tester.pumpWidget(
          themedHost(_widget(text: text), theme: _interTheme()),
        );
        expect(tester.takeException(), isNull);
        final top = tester.getRect(_words).top;
        expect(
          [
            for (final (line, _) in _underlines(tester, _subject))
              if (line.width > 0) line.top - top,
          ],
          // One underline, 23 pixels down, per 24 pixel line.
          [for (final row in rows) row * 24 + 23],
        );
      });
    }

    testWidgets('a link in a box shorter than its text underlines only the '
        'lines that start inside the box', (tester) async {
      await tester.pumpWidget(
        themedHost(
          SizedBox(
            width: 100,
            height: 24,
            child: _widget(text: 'one two three four five six seven eight'),
          ),
          theme: _interTheme(),
        ),
      );
      final top = tester.getRect(_words).top;
      expect(_underlines(tester, _subject).map((line) => line.$1.top), [
        top + 23,
      ]);
    });

    // The external width wraps the last word and the icon under the rest.
    for (final (name, isExternal, width) in [
      ('a link', false, null),
      ('an external link', true, 90.0),
    ]) {
      testWidgets('an object replacement character in the words of $name does '
          'not end the underline', (tester) async {
        await tester.pumpWidget(
          themedHost(
            _widget(
              text: 'ab \uFFFC cdefgh ij',
              isExternal: isExternal,
              customWidth: width,
            ),
            theme: _interTheme(),
          ),
        );
        final (_, end) = _extent(tester, 5, 11);
        expect(
          _underlines(tester, _subject).first.$1.right,
          greaterThanOrEqualTo(end - 0.5),
        );
      });
    }

    for (final (size, scale) in [
      (WidgetSize.small, 1.5),
      (WidgetSize.medium, 1.3),
    ]) {
      testWidgets('the ${size.name} underline at a text scale of $scale stays '
          'inside the line box', (tester) async {
        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(scale)),
            child: themedHost(
              _widget(text: 'ab cd', size: size),
              theme: _interTheme(),
            ),
          ),
        );
        expect(
          _underlines(tester, _subject).single.$1.bottom,
          lessThanOrEqualTo(tester.getRect(_words).bottom + 0.01),
        );
      });
    }

    testWidgets('a line height under half the height of its glyphs keeps one '
        'underline per line', (tester) async {
      await tester.pumpWidget(
        themedHost(
          const LinkSurface(
            text: 'aaaa bbbb',
            onPressed: _noop,
            isExternal: false,
            width: 40,
            inlineStyle: TextStyle(
              fontFamily: _inter,
              fontSize: 14,
              height: 0.55,
            ),
          ),
        ),
      );
      expect(_underlines(tester, find.byType(LinkSurface)), hasLength(2));
    });

    testWidgets('the hovered look darkens the underline on screen once its '
        'fade ends', (tester) async {
      // A forced state, and no icon: a pointer's ink highlight, or the span
      // that holds an icon, would repaint the line for the painter.
      Widget host(FullWidgetState state) => _pixelHost(
        _widget(text: 'ab cd', state: state),
        theme: _interTheme(),
      );
      await tester.pumpWidget(host(FullWidgetState.normal));
      await tester.pumpAndSettle();
      // The middle of the space, where no glyph draws.
      final (left, right) = _extent(tester, 2, 3);
      Future<double> shade() async {
        final rows = await _inkedRows(tester, [(left + right) / 2]);
        return rows.single.values.single.computeLuminance();
      }

      final idle = await shade();
      await tester.pumpWidget(host(FullWidgetState.hovered));
      await tester.pumpAndSettle();
      expect(await shade(), lessThan(idle));
    });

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
      final lines = _underlines(tester, _subject);
      expect(word.height, greaterThan(line));
      expect(icon.center.dy, inInclusiveRange(word.bottom - line, word.bottom));
      // One underline per line of the medium size's 24 px.
      expect(lines, hasLength(word.height ~/ 24));
      expect(lines.last.$1.bottom, closeTo(word.bottom, 2));
      expect(lines.last.$1.right, closeTo(icon.right, 1));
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

    testWidgets('pointer and drag: a tap alone runs the link', (tester) async {
      final calls = <int>[];
      await tester.pumpWidget(themedHost(_widget(onPressed: _count(calls))));
      await tester.tap(_words);
      expect(calls, [1]);
    });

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

    testWidgets('custom style: a set color shows in every state, the disabled '
        'one gray', (tester) async {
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
      expect(_foreground(tester), isSameColorAs(mine));
      expect(_grays(tester), [1.0]);
    });
  });

  group('LinkSurface inline', () {
    testWidgets(
      "an underline of the surrounding style never reaches the link's "
      'words, which the one line under them draws',
      (tester) async {
        await tester.pumpWidget(
          themedHost(
            const LinkSurface(
              text: 'one two',
              onPressed: _noop,
              isExternal: true,
              inlineStyle: TextStyle(
                fontSize: 20,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        );
        for (final words in tester.widgetList<RichText>(
          find.descendant(
            of: find.byType(LinkSurface),
            matching: find.byType(RichText),
          ),
        )) {
          words.text.visitChildren((span) {
            expect(span.style?.decoration, isNot(TextDecoration.underline));
            return true;
          });
        }
        expect(_underlines(tester, find.byType(LinkSurface)), hasLength(1));
      },
    );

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

  group('StratumLinkText semanticLabel and underlineColor', () {
    testWidgets('semanticLabel replaces the read label and keeps the link '
        'node, its focus action, and its tap', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_widget(semanticLabel: 'Read me')));
      final node = tester.getSemantics(find.bySemanticsLabel('Read me'));
      expect(
        node,
        matchesSemantics(
          label: 'Read me',
          isLink: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
          hasEnabledState: true,
          isEnabled: true,
        ),
      );
      expect(find.bySemanticsLabel(_text), findsNothing);
      handle.dispose();
    });

    testWidgets('semanticLabel comes before the external label', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          _widget(isExternal: true, externalLabel: 'x', semanticLabel: 'Read'),
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel(RegExp('^Read'))).label,
        'Read\nx',
      );
      handle.dispose();
    });

    testWidgets('underlineColor draws the underline as given in every state, '
        'and the words keep the color', (tester) async {
      const own = Color(0xFF123456);
      const style = StratumLinkTextStyle(
        color: Color(0xFF654321),
        underlineColor: own,
      );
      for (final state in [FullWidgetState.normal, FullWidgetState.pressed]) {
        await tester.pumpWidget(
          themedHost(_widget(customStyle: style, state: state)),
        );
        await tester.pumpAndSettle();
        expect(_underline(tester), isSameColorAs(own), reason: '$state');
        expect(_foreground(tester), isSameColorAs(const Color(0xFF654321)));
      }
    });

    testWidgets('a null underlineColor keeps the underline at the idle '
        'strength of the text color', (tester) async {
      const text = Color(0xFF654321);
      await tester.pumpWidget(
        themedHost(
          _widget(customStyle: const StratumLinkTextStyle(color: text)),
        ),
      );
      expect(_underline(tester)!.a, closeTo(text.a * 0.2, 0.01));
    });
  });
}
