import 'dart:math' as math;

import 'package:flutter/rendering.dart'
    show ColorFilterLayer, RenderRepaintBoundary, RendererBinding;
import 'package:flutter/semantics.dart';
import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart';
import 'package:flutter_stratum_ui/src/components/common/model/link_text/stratum_link_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/control/link/link_surface.dart';
import 'package:flutter_stratum_ui/src/components/control/link/link_text.dart';
import 'package:flutter_stratum_ui/src/components/control/link/link_underline.dart';
import 'package:flutter_stratum_ui/src/components/control/link/linkified_text.dart';
import 'package:flutter_stratum_ui/src/themes/component_defaults.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../common/fakes/assertion_matchers.dart';
import '../../common/fakes/cursor_probe.dart'
    show sentinelCursor, withCursorSentinel;
import '../../common/fakes/fake_stratum_theme.dart';

const _terms = 'terms';
const _mail = 'help@example.com';
const _source =
    'Read the [$_terms](https://example.com/terms) and write to $_mail now.';
const _privacy = 'privacy';
const _threeLinks =
    'Read the [$_terms](https://example.com/terms) and the '
    '[$_privacy](https://example.com/privacy) or write to $_mail now.';

/// The channel value Figma paints for the blue text token at the disabled
/// opacity in luminosity blend over white, sampled by hand.
const _figmaSample = 172;

const _boundaryKey = ValueKey<String>('boundary');
const _termsUri = 'https://example.com/terms';
const _mailUri = 'mailto:help@example.com';
const _builtIn = 'opens in a new tab';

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

  visit(
    tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!,
  );
  return count;
}

Finder get _links => find.byType(LinkSurface);
Finder _link(int index) => _links.at(index);
Finder get _icon => find.byIcon(PhosphorIconsRegular.arrowSquareOut);
Finder _iconIn(int index) => find.descendant(of: _link(index), matching: _icon);

void _noop(Uri _) {}

Widget _widget({
  String text = _source,
  ValueChanged<Uri> onLinkPressed = _noop,
  bool Function(Uri uri)? isExternal,
  String? externalLabel,
  TextStyle? style,
  bool disabled = false,
}) => LinkifiedText(
  text: text,
  onLinkPressed: onLinkPressed,
  isExternal: isExternal,
  externalLabel: externalLabel,
  style: style,
  disabled: disabled,
);

/// [child] under the app's default Tab and activation keys, in a focused
/// scope so the first Tab press reaches the keys.
Widget _keyboardHost(
  Widget child, {
  TextDirection textDirection = TextDirection.ltr,
}) => themedHost(
  textDirection: textDirection,
  Shortcuts(
    shortcuts: WidgetsApp.defaultShortcuts,
    child: Actions(
      actions: WidgetsApp.defaultActions,
      child: FocusScope(autofocus: true, child: child),
    ),
  ),
);

/// [child] on the page background of [theme], else [fakeTheme].
Widget _pageHost(Widget child, {StratumThemeData? theme}) {
  final data = theme ?? fakeTheme;
  return themedHost(
    ColoredBox(color: data.color.background.defaults.normal, child: child),
    theme: data,
  );
}

/// [child] at [width], at the host's start edge.
Widget _narrow(Widget child, double width, {Key? key}) =>
    SizedBox(key: key, width: width, child: child);

/// The words of the link that holds the primary focus, or null.
String? _focusedLink() => FocusManager.instance.primaryFocus?.context
    ?.findAncestorWidgetOfExactType<LinkSurface>()
    ?.text;

/// The label of the focused sentinel, or null.
String? _focusedSentinel() => FocusManager.instance.primaryFocus?.debugLabel;

Widget _sentinel(String label, {bool autofocus = false}) => Focus(
  debugLabel: label,
  autofocus: autofocus,
  child: const SizedBox(width: 10, height: 10),
);

/// The color of the ring the link at [index] paints, the last `drawDRRect`
/// under its focus border.
Color _ringColor(WidgetTester tester, int index) {
  late Color color;
  expect(
    tester.renderObject(
      find.descendant(
        of: _link(index),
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

/// The rect of the text of the link at [index] that reads [word]: an
/// external link holds its last word in a text of its own.
Rect _wordRect(WidgetTester tester, int index, String word) => tester.getRect(
  find.descendant(of: _link(index), matching: find.text(word)).first,
);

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

/// The state of every focus ring inside the link at [index].
List<FullWidgetState> _ringStates(WidgetTester tester, int index) => [
  for (final ring in tester.widgetList<StratumFocusBorder>(
    find.descendant(
      of: _link(index),
      matching: find.byType(StratumFocusBorder),
    ),
  ))
    ring.state,
];

SemanticsNode _node(WidgetTester tester, String words) =>
    tester.getSemantics(find.bySemanticsLabel(RegExp('^$words')));

TextStyle _linkStyle(WidgetTester tester, int index) => tester
    .widget<Text>(
      find.descendant(of: _link(index), matching: find.byType(Text)).first,
    )
    .style!;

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

/// The color the underline of the link at [index] is painted in.
Color? _linkColor(WidgetTester tester, int index) =>
    _underlines(tester, _link(index)).firstOrNull?.$2;

/// The size [finder] paints at, with every ancestor's scale applied.
Size _painted(WidgetTester tester, Finder finder) {
  final span = tester.getBottomRight(finder) - tester.getTopLeft(finder);
  return Size(span.dx, span.dy);
}

/// Every semantics node of the tree that has a tap action.
List<SemanticsNode> _tappableNodes(WidgetTester tester) {
  final found = <SemanticsNode>[];
  void visit(SemanticsNode node) {
    if (node.getSemanticsData().hasAction(SemanticsAction.tap)) {
      found.add(node);
    }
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

/// The cursor the mouse shows now.
MouseCursor? get _cursor =>
    RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1);

void main() {
  group('LinkifiedText mouse cursor', () {
    testWidgets('mouse cursor: a link in body text shows the hand and the '
        'words beside it none of their own', (tester) async {
      await tester.pumpWidget(themedHost(withCursorSentinel(_widget())));
      final body = tester.getTopLeft(find.byType(LinkifiedText));
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: body + const Offset(4, 4));
      await tester.pump();
      expect(_cursor, sentinelCursor);
      await mouse.moveTo(tester.getCenter(_link(0)));
      await tester.pump();
      expect(_cursor, SystemMouseCursors.click);
    });

    testWidgets('mouse cursor: a link in disabled body text shows the '
        'forbidden cursor', (tester) async {
      await tester.pumpWidget(
        themedHost(withCursorSentinel(_widget(disabled: true))),
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: tester.getCenter(_link(0)));
      await tester.pump();
      expect(_cursor, SystemMouseCursors.forbidden);
    });
  });

  group('LinkifiedText press', () {
    for (final (how, press) in <(String, Future<void> Function(WidgetTester))>[
      ('a tap', (tester) => tester.tap(find.text(_mail))),
      (
        'Enter on the focused link',
        (tester) async {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        },
      ),
    ]) {
      testWidgets('$how on the second link calls onLinkPressed once with its '
          'address', (tester) async {
        final calls = <Uri>[];
        await tester.pumpWidget(
          _keyboardHost(_widget(onLinkPressed: calls.add)),
        );
        await press(tester);
        await tester.pumpAndSettle();
        expect(calls, [Uri.parse(_mailUri)]);
      });
    }

    testWidgets('a tap on the first link passes the address written in the '
        'brackets', (tester) async {
      final calls = <Uri>[];
      await tester.pumpWidget(themedHost(_widget(onLinkPressed: calls.add)));
      await tester.tap(find.textContaining(_terms));
      await tester.pumpAndSettle();
      expect(calls, [Uri.parse(_termsUri)]);
    });
  });

  group('LinkifiedText external', () {
    testWidgets('an https link paints the icon and reads its words then the '
        'built-in label, and a mailto link paints none', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_widget()));
      expect(_iconIn(0), findsOneWidget);
      expect(_iconIn(1), findsNothing);
      expect(_node(tester, _terms).label, '$_terms\n$_builtIn');
      expect(_node(tester, _mail).label, _mail);
      handle.dispose();
    });

    testWidgets('an isExternal predicate that says no removes the icon from '
        'the https link', (tester) async {
      await tester.pumpWidget(themedHost(_widget(isExternal: (uri) => false)));
      expect(_icon, findsNothing);
    });

    testWidgets('an isExternal predicate decides for the address it is given', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(_widget(isExternal: (uri) => uri.scheme == 'mailto')),
      );
      expect(_iconIn(0), findsNothing);
      expect(_iconIn(1), findsOneWidget);
    });

    testWidgets('externalLabel replaces the built-in label on every external '
        'link', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          _widget(
            text: '[a](https://a.com) [b](https://b.com)',
            externalLabel: 'x',
          ),
        ),
      );
      expect(_node(tester, 'a').label, 'a\nx');
      expect(_node(tester, 'b').label, 'b\nx');
      handle.dispose();
    });
  });

  group('LinkifiedText text style', () {
    for (final mode in [null, ThemeMode.dark]) {
      testWidgets('off a plate the running text draws the primary color of '
          '${mode?.name ?? 'the app'} theme', (tester) async {
        // Both themes, so the dark mode differs from the app's light one.
        await tester.pumpWidget(
          StratumThemeApplication(
            themes: defaultThemeSet,
            themeMode: ThemeMode.light,
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Center(
                child: LinkifiedText(
                  text: 'Read [guide](https://example.com)',
                  themeMode: mode,
                  onLinkPressed: (_) {},
                ),
              ),
            ),
          ),
        );
        final colors = StratumTheme.of(
          tester.element(_link(0)),
          themeMode: mode,
        ).color;
        expect(
          tester
              .widget<RichText>(
                find.textContaining('Read', findRichText: true).first,
              )
              .text
              .style!
              .color,
          isSameColorAs(colors.text.defaults.primary),
        );
      });
    }

    testWidgets('a link takes the given font size and weight and differs '
        'only in color and decoration', (tester) async {
      const style = TextStyle(fontSize: 22, fontWeight: FontWeight.w700);
      await tester.pumpWidget(themedHost(_widget(style: style)));
      final link = _linkStyle(tester, 0);
      final plain = tester
          .widget<RichText>(find.textContaining('Read the', findRichText: true))
          .text
          .style!;
      expect(link.fontSize, 22);
      expect(link.fontWeight, FontWeight.w700);
      expect(_underlines(tester, _link(0)), hasLength(1));
      expect(link.color, isNotNull);
      TextStyle plainLook(TextStyle style) => style.copyWith(
        color: const Color(0xFF000000),
        decoration: TextDecoration.none,
        decorationColor: const Color(0xFF000000),
      );
      expect(plainLook(link), plainLook(plain));
    });

    testWidgets('a link at twice the text scale has the glyph height of plain '
        'text with the same style and scale', (tester) async {
      const style = TextStyle(fontSize: 18, fontWeight: FontWeight.w600);
      Widget scaled(Widget child) => MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(2)),
        child: themedHost(child),
      );
      await tester.pumpWidget(
        scaled(
          Builder(
            builder: (context) => Text(
              _terms,
              style: StratumTextStyle.body.build(context).merge(style),
            ),
          ),
        ),
      );
      final plain = _painted(tester, find.textContaining(_terms));
      await tester.pumpWidget(
        scaled(
          _widget(
            text: '[$_terms](https://example.com)',
            style: style,
            isExternal: (_) => false,
          ),
        ),
      );
      final link = _painted(tester, find.textContaining(_terms));
      expect(link.height, closeTo(plain.height, plain.height * 0.03));
      expect(link.width, closeTo(plain.width, plain.width * 0.03));
    });
  });

  group('LinkifiedText wrapping', () {
    const box = ValueKey('box');
    const wrapped = 'ab [linkwords here](https://example.com) after';

    testWidgets('a link that does not fit the rest of a line moves whole to '
        'the next line and keeps its one-line height', (tester) async {
      await tester.pumpWidget(themedHost(_widget(text: wrapped)));
      final single = tester.getSize(_link(0)).height;
      final wide = tester.getRect(_link(0));
      final lineWidth = wide.right - wide.left + 40;
      await tester.pumpWidget(
        themedHost(_narrow(_widget(text: wrapped), lineWidth, key: box)),
      );
      final start = tester.getTopLeft(find.byKey(box));
      final moved = tester.getRect(_link(0));
      expect(moved.left, closeTo(start.dx, 1));
      expect(moved.top, greaterThanOrEqualTo(start.dy + single));
      expect(moved.height, single);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a wrapped external link keeps its icon right after the last '
        'word, on the last line', (tester) async {
      const long = '[one two three four five six seven](https://example.com)';
      await tester.pumpWidget(themedHost(_narrow(_widget(text: long), 100)));
      final top = tester.getTopLeft(_link(0)).dy;
      final word = _wordRect(tester, 0, 'seven');
      final icon = tester.getRect(_iconIn(0));
      final gap = StratumTheme.of(tester.element(_link(0))).space.xs5;
      expect(word.top, greaterThan(top));
      expect(icon.left - word.right, closeTo(gap, 1));
      expect(icon.center.dy, inInclusiveRange(word.top, word.bottom));
      expect(tester.takeException(), isNull);
    });

    for (final width in [84.0, 88.0, 92.0, 96.0]) {
      testWidgets('an external link $width px wide never starts a line with '
          'its icon: the icon sits on the line of the last word', (
        tester,
      ) async {
        const long = '[one two three four five six seven](https://example.com)';
        await tester.pumpWidget(
          themedHost(_narrow(_widget(text: long), width)),
        );
        final word = _wordRect(tester, 0, 'seven');
        final icon = tester.getRect(_iconIn(0));
        expect(icon.center.dy, inInclusiveRange(word.top, word.bottom));
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('a multi-word external link at twice the text size draws its '
        'last word at the size of the words before it', (tester) async {
      Widget host(String text) => MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(2)),
        child: themedHost(
          _widget(text: text, isExternal: (uri) => text.contains('http')),
        ),
      );
      await tester.pumpWidget(host('[one two](mailto:a@b.c)'));
      final plain = _painted(tester, find.text('one two')).height;
      await tester.pumpWidget(host('[one two](http://a.b)'));
      expect(_painted(tester, find.text('two')).height, closeTo(plain, 1));
    });

    testWidgets('a single long word in a narrow box keeps the icon and its '
        'underline on the last line', (tester) async {
      const address = 'https://example.com/a/very/long/path/that/never/breaks';
      const text = '[$address]($address)';
      await tester.pumpWidget(themedHost(_widget(text: text)));
      final line = tester.getRect(find.text(address)).height;
      await tester.pumpWidget(themedHost(_narrow(_widget(text: text), 100)));
      final word = tester.getRect(find.text(address));
      final icon = tester.getRect(_iconIn(0));
      final lines = _underlines(tester, _link(0));
      expect(word.height, greaterThan(line));
      expect(icon.center.dy, inInclusiveRange(word.bottom - line, word.bottom));
      // One underline per text line.
      final style = _linkStyle(tester, 0);
      final lineHeight = style.fontSize! * style.height!;
      expect(lines, hasLength((word.height / lineHeight).round()));
      expect(lines.last.$1.bottom, closeTo(word.bottom, 1));
      expect(lines.last.$1.right, closeTo(icon.right, 1));
    });

    testWidgets('an external link draws one underline under its words, gap, '
        'and icon, and a link with no icon one under its words', (
      tester,
    ) async {
      const text = '[one two](https://example.com)';
      await tester.pumpWidget(themedHost(_widget(text: text)));
      final words = tester.getRect(
        find.descendant(of: _link(0), matching: find.byType(Text)).first,
      );
      final external = _underlines(tester, _link(0)).single.$1;
      expect(external.left, closeTo(words.left, 1));
      expect(external.right, closeTo(tester.getRect(_iconIn(0)).right, 1));
      await tester.pumpWidget(
        themedHost(_widget(text: text, isExternal: (_) => false)),
      );
      final plain = tester.getRect(find.text('one two'));
      final internal = _underlines(tester, _link(0)).single.$1;
      expect(internal.width, closeTo(plain.width, 1));
    });

    testWidgets('a link wider than the line takes the whole width, wraps its '
        'words inside its own box, and stays one focus node', (tester) async {
      const long =
          'x [one two three four five six seven](https://example.com) y';
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_widget(text: long)));
      final single = tester.getSize(_link(0)).height;
      await tester.pumpWidget(
        _keyboardHost(
          _narrow(
            Column(
              children: [
                _sentinel('before', autofocus: true),
                _widget(text: long),
                _sentinel('after'),
              ],
            ),
            100,
            key: box,
          ),
        ),
      );
      final rect = tester.getRect(_link(0));
      expect(rect.width, 100);
      expect(rect.height, greaterThan(single));
      expect(tester.takeException(), isNull);
      expect(
        _node(tester, 'one').label,
        startsWith('one two three four five six seven'),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      expect(_focusedLink(), 'one two three four five six seven');
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      expect(_focusedSentinel(), 'after');
      handle.dispose();
    });
  });

  group('LinkifiedText keyboard order', () {
    testWidgets('Tab reaches each link in reading order and no other stop', (
      tester,
    ) async {
      await tester.pumpWidget(
        _keyboardHost(
          Column(
            children: [
              _sentinel('before', autofocus: true),
              _widget(text: '[a](https://a.com) mid [b](https://b.com) end'),
              _sentinel('after'),
            ],
          ),
        ),
      );
      await tester.pump();
      expect(_focusedSentinel(), 'before');
      final reached = <String?>[];
      for (var press = 0; press < 3; press++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        reached.add(_focusedLink() ?? _focusedSentinel());
      }
      expect(reached, ['a', 'b', 'after']);
    });
  });

  group('LinkifiedText target size', () {
    for (final (name, style) in <(String, TextStyle?)>[
      ('the default font', null),
      ('a 12 px font', const TextStyle(fontSize: 12)),
    ]) {
      testWidgets('target size: at $name every tappable node is an inline '
          'link, the only target the inline exception covers', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(themedHost(_widget(style: style)));
        final tappable = _tappableNodes(tester);
        expect(tappable, hasLength(2));
        for (final node in tappable) {
          expect(
            node.getSemanticsData().flagsCollection.isLink,
            isTrue,
            reason: 'node ${node.id} (${node.label})',
          );
        }
        if (style != null) {
          expect(
            tappable.map((node) => node.rect.height),
            everyElement(lessThan(24)),
          );
        }
        handle.dispose();
      });
    }
  });

  group('LinkifiedText right to left', () {
    for (final (direction, iconAtEnd) in [
      (TextDirection.ltr, true),
      (TextDirection.rtl, false),
    ]) {
      testWidgets('under ${direction.name} the external icon sits at the '
          '${iconAtEnd ? 'right' : 'left'} of the link', (tester) async {
        await tester.pumpWidget(
          themedHost(
            _widget(text: '[$_terms](https://example.com)'),
            textDirection: direction,
          ),
        );
        final link = tester.getRect(_link(0));
        final icon = tester.getRect(_icon);
        final words = _wordRect(tester, 0, _terms);
        if (iconAtEnd) {
          expect(icon.right, closeTo(link.right, 0.5));
          expect(icon.left, greaterThanOrEqualTo(words.right));
        } else {
          expect(icon.left, closeTo(link.left, 0.5));
          expect(icon.right, lessThanOrEqualTo(words.left));
        }
      });
    }
  });

  group('LinkifiedText disabled', () {
    testWidgets('disabled: true grays each link and leaves the running text '
        'at full color and opacity', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _keyboardHost(_widget(text: _threeLinks, disabled: true)),
      );
      final colors = StratumTheme.of(tester.element(_link(0))).color;
      final dim = StratumThemeApplication.of(tester.element(_link(0)))
          .opacity
          .disabled;
      expect(_links, findsNWidgets(3));
      expect(_grays(tester), [1.0, 1.0, 1.0]);
      expect(_filterLayers(tester), 3);
      for (var index = 0; index < 3; index++) {
        expect(
          _linkStyle(tester, index).color,
          isSameColorAs(colors.text.color.blue),
        );
        expect(_effectiveOpacity(tester, _link(index)), closeTo(dim, 0.001));
      }
      final running = find.textContaining('Read the', findRichText: true);
      expect(
        tester.widget<RichText>(running).text.style!.color,
        isSameColorAs(colors.text.defaults.primary),
      );
      expect(_effectiveOpacity(tester, running), 1);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      expect(_focusedLink(), isNull);
      for (var index = 0; index < 3; index++) {
        expect(
          _ringStates(tester, index),
          everyElement(isNot(FullWidgetState.focused)),
        );
      }
      for (final (words, label) in [
        (_terms, '$_terms\n$_builtIn'),
        (_privacy, '$_privacy\n$_builtIn'),
        (_mail, _mail),
      ]) {
        expect(
          _node(tester, words),
          matchesSemantics(
            label: label,
            isLink: true,
            hasEnabledState: true,
            isEnabled: false,
          ),
        );
      }
      // The paragraph's own node plus one per link: no link reads twice.
      expect(_disabledLabelledNodes(tester), 4);
      handle.dispose();
    });

    for (final flag in [false, true]) {
      testWidgets('disabled: true grays each link once under a theme whose '
          'flag is $flag', (tester) async {
        await tester.pumpWidget(
          themedHost(
            _widget(text: _threeLinks, disabled: true),
            theme: fakeTheme.copyWith(disabledGrayscale: flag),
          ),
        );

        expect(_grays(tester), [1.0, 1.0, 1.0]);
        expect(_filterLayers(tester), 3);
      });
    }

    testWidgets('disabled: true refuses a tap on every link', (tester) async {
      final calls = <Uri>[];
      await tester.pumpWidget(
        themedHost(
          _widget(text: _threeLinks, onLinkPressed: calls.add, disabled: true),
        ),
      );
      await tester.tap(find.textContaining(_terms), warnIfMissed: false);
      await tester.tap(find.text(_privacy), warnIfMissed: false);
      await tester.tap(find.text(_mail), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(calls, isEmpty);
    });

    testWidgets('a disabled link paints the luminance gray of the link color '
        'at the disabled opacity', (tester) async {
      await tester.pumpWidget(
        themedHost(
          RepaintBoundary(
            key: _boundaryKey,
            child: ColoredBox(
              color: const Color(0xFFFFFFFF),
              child: SizedBox(
                width: 200,
                height: 60,
                child: Center(
                  child: _widget(
                    text: '[MMMMMM](mailto:a@b.c)',
                    disabled: true,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      // The darkest pixel of the box is a glyph core, never a gap.
      var darkest = 255;
      await tester.runAsync(() async {
        final boundary = tester.renderObject<RenderRepaintBoundary>(
          find.byKey(_boundaryKey),
        );
        final image = await boundary.toImage();
        final data = (await image.toByteData())!;
        for (var index = 0; index < data.lengthInBytes; index += 4) {
          darkest = math.min(darkest, data.getUint8(index));
        }
      });
      expect((darkest - _figmaSample).abs(), lessThanOrEqualTo(2));
    });

    testWidgets('a paragraph enabled again after being disabled holds no color '
        'filter layer', (tester) async {
      await tester.pumpWidget(
        themedHost(_widget(text: _threeLinks, disabled: true)),
      );
      expect(_filterLayers(tester), 3);
      await tester.pumpWidget(themedHost(_widget(text: _threeLinks)));
      await tester.pumpAndSettle();
      expect(_filterLayers(tester), 0);
      expect(_grays(tester), isEmpty);
    });

    testWidgets('a disabled paragraph under a fading ancestor shows one fade, '
        'grays each link, and leaves the running text unchanged', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          StratumDisabled(
            disabled: true,
            child: _widget(text: _threeLinks, disabled: true),
          ),
        ),
      );
      final colors = StratumTheme.of(tester.element(_link(0))).color;
      final dim = StratumThemeApplication.of(tester.element(_link(0)))
          .opacity
          .disabled;
      expect(_grays(tester), [1.0, 1.0, 1.0]);
      expect(_filterLayers(tester), 3);
      for (var index = 0; index < 3; index++) {
        expect(_effectiveOpacity(tester, _link(index)), closeTo(dim, 0.001));
      }
      final running = find.textContaining('Read the', findRichText: true);
      expect(
        tester.widget<RichText>(running).text.style!.color,
        isSameColorAs(colors.text.defaults.primary),
      );
      expect(_effectiveOpacity(tester, running), closeTo(dim, 0.001));
    });

    testWidgets('an enabled paragraph pushes no color filter layer and no '
        'gray look', (tester) async {
      await tester.pumpWidget(themedHost(_widget(text: _threeLinks)));
      expect(_filterLayers(tester), 0);
      expect(_grays(tester), isEmpty);
    });

    testWidgets('a StratumDisabled ancestor fades the paragraph once, adds no '
        'gray, and refuses every link', (tester) async {
      final handle = tester.ensureSemantics();
      final calls = <Uri>[];
      await tester.pumpWidget(
        _keyboardHost(
          StratumDisabled(
            disabled: true,
            child: _widget(onLinkPressed: calls.add),
          ),
        ),
      );
      final colors = StratumTheme.of(tester.element(_link(0))).color;
      final dim = StratumThemeApplication.of(tester.element(_link(0)))
          .opacity
          .disabled;
      for (var index = 0; index < 2; index++) {
        expect(
          _linkStyle(tester, index).color,
          isSameColorAs(colors.text.color.blue),
        );
        expect(_effectiveOpacity(tester, _link(index)), closeTo(dim, 0.001));
      }
      expect(_grays(tester), isEmpty);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      expect(_focusedLink(), isNull);
      await tester.tap(find.textContaining(_terms), warnIfMissed: false);
      await tester.tap(find.text(_mail), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(calls, isEmpty);
      expect(
        _node(tester, _terms),
        matchesSemantics(
          label: '$_terms\n$_builtIn',
          isLink: true,
          hasEnabledState: true,
          isEnabled: false,
        ),
      );
      handle.dispose();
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
      testWidgets('an enabled paragraph under a StratumDisabled ancestor with '
          '$name draws its links in the normal look and still refuses a '
          'press', (tester) async {
        final calls = <Uri>[];
        await tester.pumpWidget(
          themedHost(ancestor(_widget(onLinkPressed: calls.add))),
        );
        final blue = StratumTheme.of(tester.element(_link(0)))
            .color
            .text
            .color
            .blue;
        for (var index = 0; index < 2; index++) {
          expect(_linkStyle(tester, index).color, isSameColorAs(blue));
          expect(_effectiveOpacity(tester, _link(index)), 1);
        }
        expect(_grays(tester), isEmpty);
        expect(_filterLayers(tester), 0);
        await tester.tap(find.textContaining(_terms), warnIfMissed: false);
        await tester.tap(find.text(_mail), warnIfMissed: false);
        await tester.pumpAndSettle();
        expect(calls, isEmpty);
      });
    }
  });

  group('LinkifiedText text', () {
    for (final (name, build) in <(String, Widget Function())>[
      ('text', () => _widget(text: '')),
      ('externalLabel', () => _widget(externalLabel: '')),
    ]) {
      test('an empty $name asserts in debug builds', () {
        expect(build, throwsAssertionNaming('LinkifiedText.$name'));
      });
    }

    testWidgets('a source with no link draws as plain text with no link node', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(_widget(text: 'Nothing to follow.')));
      expect(_links, findsNothing);
      expect(
        find.textContaining('Nothing to follow.', findRichText: true),
        findsOneWidget,
      );
    });
  });

  group('LinkifiedText accessibility gate', () {
    testWidgets('contrast and labels: text contrast and labeled tap targets '
        'pass', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_pageHost(_widget()));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('keyboard and focus: Tab reaches a link and paints a ring '
        'unlike the idle one', (tester) async {
      await tester.pumpWidget(_keyboardHost(_widget()));
      final idle = _ringColor(tester, 0);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(_ringColor(tester, 0), isNot(isSameColorAs(idle)));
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
        final target = StratumTheme.of(tester.element(_link(0)))
            .color
            .text
            .color
            .blue
            .withValues(alpha: 0.6);
        final gesture = await tester.createGesture(
          kind: PointerDeviceKind.mouse,
        );
        await gesture.addPointer(location: const Offset(1, 1));
        addTearDown(gesture.removePointer);
        await gesture.moveTo(tester.getCenter(find.textContaining(_terms)));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 1));
        final settled = isSameColorAs(target);
        expect(_linkColor(tester, 0), isNot(settled));
        await tester.pumpAndSettle();
        expect(_linkColor(tester, 0), settled);
      });
    }

    testWidgets('text scale: twice the text size shows no overflow', (
      tester,
    ) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: themedHost(_narrow(_widget(), 200)),
        ),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('screen reader: each node reads as a link labelled by its '
        'words with the external label on its own line', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_widget()));
      expect(
        _node(tester, _terms),
        matchesSemantics(
          label: '$_terms\n$_builtIn',
          isLink: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      expect(
        _node(tester, _mail),
        matchesSemantics(
          label: _mail,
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
      expect(_linkColor(tester, 0), isNotNull);
      expect(_iconIn(0), findsOneWidget);
    });

    testWidgets('theme look: the link color follows the theme', (tester) async {
      await tester.pumpWidget(
        themedHost(_widget(), theme: defaultThemeSet.light),
      );
      final light = _linkStyle(tester, 0).color;
      await tester.pumpWidget(
        themedHost(_widget(), theme: defaultThemeSet.dark),
      );
      await tester.pumpAndSettle();
      expect(_linkStyle(tester, 0).color, isNot(light));
    });

    testWidgets('custom style: the app-wide link style recolors every inline '
        'link, a disabled one included', (tester) async {
      const mine = Color(0xFF123456);
      Widget host(Widget child) => themedHost(
        StratumComponentDefaults(
          styles: const {},
          parts: const {StratumLinkText: StratumLinkTextStyle(color: mine)},
          child: child,
        ),
      );
      await tester.pumpWidget(host(_widget()));
      for (var index = 0; index < 2; index++) {
        expect(_linkStyle(tester, index).color, isSameColorAs(mine));
        expect(
          _linkColor(tester, index),
          isSameColorAs(mine.withValues(alpha: 0.2)),
        );
      }
      await tester.pumpWidget(host(_widget(disabled: true)));
      await tester.pumpAndSettle();
      expect(_linkStyle(tester, 0).color, isSameColorAs(mine));
      expect(_grays(tester), [1.0, 1.0]);
    });

    testWidgets('theme mode: a dark themeMode paints the plain text in the '
        'dark text color too', (tester) async {
      Color plain(WidgetTester tester) => tester
          .widget<RichText>(find.textContaining('Read the', findRichText: true))
          .text
          .style!
          .color!;
      await tester.pumpWidget(
        StratumThemeApplication(
          themes: defaultThemeSet,
          themeMode: ThemeMode.light,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: _widget(),
          ),
        ),
      );
      final light = plain(tester);
      await tester.pumpWidget(
        StratumThemeApplication(
          themes: defaultThemeSet,
          themeMode: ThemeMode.light,
          child: const Directionality(
            textDirection: TextDirection.ltr,
            child: LinkifiedText(
              text: _source,
              onLinkPressed: _noop,
              themeMode: ThemeMode.dark,
            ),
          ),
        ),
      );
      expect(plain(tester), isNot(isSameColorAs(light)));
    });

    testWidgets('pointer and drag: a tap alone runs a link', (tester) async {
      final calls = <Uri>[];
      await tester.pumpWidget(themedHost(_widget(onLinkPressed: calls.add)));
      await tester.tap(find.textContaining(_terms));
      expect(calls, hasLength(1));
    });
  });
}
