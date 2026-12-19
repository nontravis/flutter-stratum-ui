import 'package:flutter/gestures.dart'
    show PointerDeviceKind, kLongPressTimeout;
import 'package:flutter/rendering.dart' show RenderParagraph, SemanticsNode;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/reorderable_list_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/interaction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/anchored_overlay.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_registry.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/tooltip_host_focus.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/tooltip_trigger.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/overflow_tooltip.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/simple_tooltip.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/stratum_text.dart';
import 'package:flutter_stratum_ui/src/themes/constant/focus_type.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';

const _data = 'A label that is far too long to fit on one line of this host';
const _style = TextStyle(fontSize: 18, fontWeight: FontWeight.w600);
const _semanticsLabel = 'Spoken label';
const _hostWidth = 120.0;
const _short = 'Short';
const _minContrast = 4.5;
const _medium = 'Medium label';
const _narrow = 100.0;
const _wide = 300.0;
const _bubbleWidthCap = 240.0;
final String _long = List.filled(15, 'abcdefg').join(' ');

Widget _host(Widget child) => Directionality(
  textDirection: TextDirection.ltr,
  child: Align(
    alignment: Alignment.topLeft,
    child: SizedBox(width: _hostWidth, child: child),
  ),
);

Widget _stratumText() => const StratumText(
  _data,
  style: _style,
  maxLines: 1,
  overflow: TextOverflow.ellipsis,
  textAlign: TextAlign.center,
  softWrap: false,
  semanticsLabel: _semanticsLabel,
);

Widget _flutterText() => const Text(
  _data,
  style: _style,
  maxLines: 1,
  overflow: TextOverflow.ellipsis,
  textAlign: TextAlign.center,
  softWrap: false,
  semanticsLabel: _semanticsLabel,
);

RenderParagraph _paragraphOf(WidgetTester tester, Finder subject) =>
    tester.renderObject<RenderParagraph>(
      find.descendant(of: subject, matching: find.byType(RichText)),
    );

Finder get _bubble => find.byType(StratumSimpleTooltip);

Finder get _bubbleText =>
    find.descendant(of: _bubble, matching: find.text(_data));

Finder _bubbleOf(String data) =>
    find.descendant(of: _bubble, matching: find.text(data));

/// A one-line label of [data] in a [width] host, with the tooltip flag on; a
/// [height] makes the host tight on both axes.
Widget _tooltipText(double width, {String data = _data, double? height}) =>
    SizedBox(
      width: width,
      height: height,
      child: StratumText(data, maxLines: 1, tooltipOnOverflow: true),
    );

/// [child] centered under the package default themes in an app that owns the
/// overlay the bubble opens in.
Widget _app(
  Widget child, {
  ThemeMode mode = ThemeMode.light,
  TextDirection textDirection = TextDirection.ltr,
  bool boldText = false,
  bool disableAnimations = false,
  TextScaler textScaler = TextScaler.noScaling,
}) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
    settings: settings,
    pageBuilder: (context, _, _) => builder(context),
  ),
  home: Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        boldText: boldText,
        disableAnimations: disableAnimations,
        textScaler: textScaler,
      ),
      child: StratumThemeApplication(
        themes: defaultThemeSet,
        themeMode: mode,
        child: Directionality(
          textDirection: textDirection,
          child: Center(child: child),
        ),
      ),
    ),
  ),
);

/// Pumps [app], then once more so the cut state the first layout found reaches
/// the tooltip.
Future<void> _pumpApp(WidgetTester tester, Widget app) async {
  await tester.pumpWidget(app);
  await tester.pump();
}

Future<TestGesture> _newMouse(WidgetTester tester) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: Offset.zero);
  addTearDown(mouse.removePointer);
  return mouse;
}

/// Rests [resting], or a new one removed when the test ends, on the first
/// [StratumText] for the hover delay.
Future<TestGesture> _restMouse(
  WidgetTester tester, {
  TestGesture? resting,
}) async {
  final mouse = resting ?? await _newMouse(tester);
  await mouse.moveTo(tester.getCenter(find.byType(StratumText)));
  await tester.pump(tooltipHoverDelay);
  return mouse;
}

/// A control that owns [node] and publishes to the tooltip below whether it
/// holds keyboard focus, never after a pointer press.
class _FocusHost extends StatefulWidget {
  const new({required this.node, required this.child});

  final FocusNode node;
  final Widget child;

  @override
  State<_FocusHost> createState() => _FocusHostState();
}

class _FocusHostState extends State<_FocusHost> {
  bool _hasKeyboardFocus = false;
  bool _isPointerPressed = false;

  void _onFocusChange(bool hasFocus) {
    setState(() {
      _hasKeyboardFocus =
          hasFocus &&
          !_isPointerPressed &&
          FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _isPointerPressed = true,
      onPointerUp: (_) => _isPointerPressed = false,
      onPointerCancel: (_) => _isPointerPressed = false,
      child: Focus(
        focusNode: widget.node,
        onFocusChange: _onFocusChange,
        child: TooltipHostFocus(
          hasKeyboardFocus: _hasKeyboardFocus,
          child: widget.child,
        ),
      ),
    );
  }
}

/// Moves keyboard focus onto the host and lets the post-frame open land.
Future<void> _tabOntoHost(WidgetTester tester) async {
  await tester.sendKeyEvent(LogicalKeyboardKey.tab);
  await tester.pump();
  await tester.pump();
}

/// The contrast ratio of the text the open bubble draws against the fill behind
/// it, read from the painted widgets: the bubble is hidden from semantics, so
/// no guideline reads it.
double _bubbleContrast(WidgetTester tester) {
  final page = StratumTheme.of(tester.element(_bubble))
      .color
      .background
      .defaults
      .normal;
  final shape = find.descendant(
    of: _bubble,
    matching: find.byWidgetPredicate(
      (widget) =>
          widget is DecoratedBox && widget.decoration is ShapeDecoration,
    ),
  );
  final fill = Color.alphaBlend(
    (tester.widget<DecoratedBox>(shape).decoration as ShapeDecoration).color!,
    page,
  );
  final text = Color.alphaBlend(
    tester.widget<Text>(_bubbleText).style!.color!,
    fill,
  );
  final lighter = text.computeLuminance() > fill.computeLuminance()
      ? text
      : fill;
  final darker = identical(lighter, text) ? fill : text;
  return (lighter.computeLuminance() + 0.05) /
      (darker.computeLuminance() + 0.05);
}

/// The semantics nodes below the root whose label or tooltip holds [text].
List<SemanticsNode> _nodesReading(WidgetTester tester, String text) {
  final found = <SemanticsNode>[];
  void visit(SemanticsNode node) {
    final data = node.getSemanticsData();
    if (data.label.contains(text) || data.tooltip.contains(text)) {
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

/// Each semantics node's label, tooltip, and child count, in tree order; a node
/// that reads nothing counts only when [readingOnly] is false.
List<String> _semanticsShape(WidgetTester tester, {bool readingOnly = false}) {
  final shape = <String>[];
  void visit(SemanticsNode node) {
    final data = node.getSemanticsData();
    final reads = data.label.isNotEmpty || data.tooltip.isNotEmpty;
    if (reads || !readingOnly) {
      shape.add('${data.label}|${data.tooltip}|${node.childrenCount}');
    }
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  visit(
    tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!,
  );
  return shape;
}

void main() {
  testWidgets('draws, sizes, and reads as Text with the same arguments', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();

    await tester.pumpWidget(_host(_stratumText()));
    final stratumSize = tester.getSize(find.byType(StratumText));
    final stratum = _paragraphOf(tester, find.byType(StratumText));
    final stratumSpan = stratum.text;
    final stratumMaxLines = stratum.maxLines;
    final stratumOverflow = stratum.overflow;
    final stratumTextAlign = stratum.textAlign;
    final stratumSoftWrap = stratum.softWrap;
    final stratumLabel = tester.getSemantics(find.byType(StratumText)).label;

    await tester.pumpWidget(_host(_flutterText()));
    final textSize = tester.getSize(find.byType(Text));
    final plain = _paragraphOf(tester, find.byType(Text));
    final textLabel = tester.getSemantics(find.byType(Text)).label;

    expect(stratumSize, textSize);
    expect(stratumSpan, plain.text);
    expect(stratumMaxLines, plain.maxLines);
    expect(stratumOverflow, plain.overflow);
    expect(stratumTextAlign, plain.textAlign);
    expect(stratumSoftWrap, plain.softWrap);
    expect(stratumSoftWrap, isFalse);
    expect(stratumLabel, textLabel);
    expect(stratumLabel, _semanticsLabel);
    handle.dispose();
  });

  testWidgets('answers intrinsic widths as Text does', (tester) async {
    await tester.pumpWidget(_host(_stratumText()));
    final stratumBox = tester.renderObject<RenderBox>(find.byType(StratumText));
    final stratumMin = stratumBox.getMinIntrinsicWidth(double.infinity);
    final stratumMax = stratumBox.getMaxIntrinsicWidth(double.infinity);

    await tester.pumpWidget(_host(_flutterText()));
    final textBox = tester.renderObject<RenderBox>(find.byType(Text));

    expect(stratumMin, textBox.getMinIntrinsicWidth(double.infinity));
    expect(stratumMax, textBox.getMaxIntrinsicWidth(double.infinity));
  });

  group('tooltipOnOverflow', () {
    testWidgets('a cut label shows its full text after a pointer rest', (
      tester,
    ) async {
      await _pumpApp(tester, _app(_tooltipText(_hostWidth)));
      expect(_bubble, findsNothing);

      await _restMouse(tester);
      await tester.pumpAndSettle();

      expect(_bubbleText, findsOneWidget);
    });

    testWidgets('a label that fits opens nothing', (tester) async {
      await _pumpApp(tester, _app(_tooltipText(_hostWidth, data: _short)));

      await _restMouse(tester);
      await tester.pumpAndSettle();

      expect(_bubble, findsNothing);
    });

    testWidgets('a long press opens the full text on touch', (tester) async {
      await _pumpApp(tester, _app(_tooltipText(_hostWidth)));

      await tester.longPress(find.byType(StratumText));
      await tester.pump();

      expect(_bubbleText, findsOneWidget);
      await tester.pump(tooltipTouchHold);
      await tester.pumpAndSettle();
    });

    testWidgets("pointer and drag: a tap on a cut label runs the host's tap "
        'and opens nothing', (tester) async {
      var taps = 0;
      await _pumpApp(
        tester,
        _app(
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => taps++,
            child: _tooltipText(_hostWidth),
          ),
        ),
      );

      await tester.tap(find.byType(StratumText));
      await tester.pump(tooltipHoverDelay);
      await tester.pump(tooltipTouchHold);

      expect(taps, 1);
      expect(_bubble, findsNothing);
    });

    testWidgets('pointer and drag: a long press on a cut label inside a '
        'surface with a long press of its own runs that long press and opens '
        'nothing', (tester) async {
      var taps = 0;
      var longPresses = 0;
      await _pumpApp(
        tester,
        _app(
          ContainerLayout(
            interaction: Interaction(
              onTap: () => taps++,
              onLongPress: () => longPresses++,
            ),
            child: _tooltipText(_hostWidth),
          ),
        ),
      );

      await tester.longPress(find.byType(StratumText));
      await tester.pump();

      expect(longPresses, 1);
      expect(taps, 0);
      expect(_bubble, findsNothing);
      await tester.pump(tooltipTouchHold);
      await tester.pumpAndSettle();
    });

    testWidgets('pointer and drag: a long press on a cut label inside a plain '
        'gesture detector with a long press runs that long press and opens '
        'nothing', (tester) async {
      var longPresses = 0;
      await _pumpApp(
        tester,
        _app(
          GestureDetector(
            onLongPress: () => longPresses++,
            child: _tooltipText(_hostWidth),
          ),
        ),
      );

      await tester.longPress(find.byType(StratumText));
      await tester.pump();

      expect(longPresses, 1);
      expect(_bubble, findsNothing);
      await tester.pump(tooltipTouchHold);
      await tester.pumpAndSettle();
    });

    testWidgets('pointer and drag: a long press on a cut label in a '
        'reorderable item starts the drag and opens nothing', (tester) async {
      final starts = <int>[];
      await _pumpApp(
        tester,
        _app(
          SizedBox(
            width: _hostWidth,
            height: 200,
            child: ReorderableListViewLayout.builder(
              itemCount: 2,
              onReorderStart: starts.add,
              onReorderItem: (_, _) {},
              itemBuilder: (context, index) => SizedBox(
                key: ValueKey(index),
                height: 40,
                child: _tooltipText(_hostWidth, data: '$_data $index'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final finger = await tester.startGesture(
        tester.getCenter(find.byType(StratumText).first),
      );
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));

      expect(starts, [0]);
      expect(_bubble, findsNothing);
      await finger.up();
      await tester.pumpAndSettle();
    });

    group('popover content', () {
      late StratumOverlayController popover;

      setUp(() => popover = StratumOverlayController()..open());
      tearDown(() => popover.dispose());

      /// An anchor surface of [anchor] holding an open popover whose content
      /// is [content].
      Widget anchoredPopover(Interaction anchor, Widget content) => _app(
        ContainerLayout(
          interaction: anchor,
          child: AnchoredOverlay(
            controller: popover,
            kind: OverlayKind.popover,
            side: StratumOverlaySide.bottom,
            overlayBuilder: (context, side, arrowOffset) => content,
            child: const SizedBox(width: 40, height: 40),
          ),
        ),
      );

      testWidgets('pointer and drag: a long press on a cut label in a '
          'tap-only item of a popover from a long-press surface opens it and '
          "runs neither the item's tap nor the surface's long press", (
        tester,
      ) async {
        var itemTaps = 0;
        var anchorLongPresses = 0;
        await _pumpApp(
          tester,
          anchoredPopover(
            Interaction(onTap: () {}, onLongPress: () => anchorLongPresses++),
            ContainerLayout(
              interaction: Interaction(onTap: () => itemTaps++),
              child: _tooltipText(_hostWidth),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.longPress(find.byType(StratumText));
        await tester.pump();

        expect(_bubbleText, findsOneWidget);
        expect(itemTaps, 0);
        expect(anchorLongPresses, 0);
        await tester.pump(tooltipTouchHold);
        await tester.pumpAndSettle();
      });

      testWidgets("keyboard and focus: the anchor's keyboard focus opens no "
          'cut label in its popover content', (tester) async {
        await _pumpApp(
          tester,
          anchoredPopover(Interaction(onTap: () {}), _tooltipText(_hostWidth)),
        );
        await tester.pumpAndSettle();
        expect(find.byType(StratumText), findsOneWidget);

        await _tabOntoHost(tester);
        await tester.pumpAndSettle();

        expect(_bubble, findsNothing);
      });
    });

    testWidgets('disabled: a long press on a cut label inside a disabled '
        'surface with a long press opens it and runs no long press', (
      tester,
    ) async {
      var longPresses = 0;
      await _pumpApp(
        tester,
        _app(
          ContainerLayout(
            interaction: Interaction(
              onTap: () {},
              onLongPress: () => longPresses++,
              disabled: true,
            ),
            child: _tooltipText(_hostWidth),
          ),
        ),
      );

      await tester.longPress(find.byType(StratumText));
      await tester.pump();

      expect(_bubbleText, findsOneWidget);
      expect(longPresses, 0);
      await tester.pump(tooltipTouchHold);
      await tester.pumpAndSettle();
    });

    testWidgets('a long press on a cut label follows the touch hold', (
      tester,
    ) async {
      await _pumpApp(tester, _app(_tooltipText(_hostWidth)));

      await tester.longPress(find.byType(StratumText));
      await tester.pump();
      expect(_bubbleText, findsOneWidget);

      await tester.pump(tooltipTouchHold - const Duration(milliseconds: 100));
      expect(_bubbleText, findsOneWidget);

      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();
      expect(_bubble, findsNothing);
    });

    for (final scale in [1.0, 2.0]) {
      testWidgets('text scale: a long cut label shows all its text, wrapped '
          "to the bubble's cap, at scale $scale", (tester) async {
        await _pumpApp(
          tester,
          _app(
            _tooltipText(_hostWidth, data: _long),
            textScaler: TextScaler.linear(scale),
          ),
        );

        await _restMouse(tester);
        await tester.pumpAndSettle();

        final text = _bubbleOf(_long);
        expect(text, findsOneWidget);
        expect(tester.getSize(text).width, lessThanOrEqualTo(_bubbleWidthCap));
        final lines = _paragraphOf(tester, text)
            .getBoxesForSelection(
              TextSelection(baseOffset: 0, extentOffset: _long.length),
            )
            .length;
        expect(lines, greaterThan(1));
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('a cut check runs once per layout', (tester) async {
      Widget app(Color color) =>
          _app(ColoredBox(color: color, child: _tooltipText(_hostWidth)));
      await _pumpApp(tester, app(const Color(0xFFFF0000)));
      final before = RenderCutReporter.debugCutChecks;

      await _pumpApp(tester, app(const Color(0xFF00FF00)));

      expect(RenderCutReporter.debugCutChecks, before);
    });

    testWidgets('a text swap in a tight box opens once the text is cut', (
      tester,
    ) async {
      Widget tight(String data) =>
          _app(_tooltipText(_hostWidth, data: data, height: 24));
      await _pumpApp(tester, tight(_short));

      await _pumpApp(tester, tight(_data));
      await _restMouse(tester);
      await tester.pumpAndSettle();

      expect(_bubbleText, findsOneWidget);
    });

    testWidgets('a text swap in a tight box opens nothing once the text '
        'fits', (tester) async {
      Widget tight(String data) =>
          _app(_tooltipText(_hostWidth, data: data, height: 24));
      await _pumpApp(tester, tight(_data));

      await _pumpApp(tester, tight(_short));
      await _restMouse(tester);
      await tester.pumpAndSettle();

      expect(_bubble, findsNothing);
    });

    testWidgets('a label that stops being cut closes its open tooltip', (
      tester,
    ) async {
      await _pumpApp(tester, _app(_tooltipText(_narrow, data: _medium)));
      await _restMouse(tester);
      await tester.pumpAndSettle();
      expect(_bubbleOf(_medium), findsOneWidget);

      await _pumpApp(tester, _app(_tooltipText(_wide, data: _medium)));
      await tester.pump();
      await tester.pumpAndSettle();

      expect(_bubble, findsNothing);
    });

    testWidgets('a label that becomes cut opens on the next rest', (
      tester,
    ) async {
      await _pumpApp(tester, _app(_tooltipText(_wide, data: _medium)));
      final mouse = await _restMouse(tester);
      await tester.pumpAndSettle();
      expect(_bubble, findsNothing);

      await _pumpApp(tester, _app(_tooltipText(_narrow, data: _medium)));
      await mouse.moveTo(Offset.zero);
      await _restMouse(tester, resting: mouse);
      await tester.pumpAndSettle();

      expect(_bubbleOf(_medium), findsOneWidget);
    });

    testWidgets('a label that fits after a resize opens nothing on rest', (
      tester,
    ) async {
      await _pumpApp(tester, _app(_tooltipText(_narrow, data: _medium)));

      await _pumpApp(tester, _app(_tooltipText(_wide, data: _medium)));
      await _restMouse(tester);
      await tester.pumpAndSettle();

      expect(_bubble, findsNothing);
    });

    testWidgets('right-to-left and bold text still open when cut', (
      tester,
    ) async {
      await _pumpApp(
        tester,
        _app(
          _tooltipText(_hostWidth),
          textDirection: TextDirection.rtl,
          boldText: true,
        ),
      );

      await _restMouse(tester);
      await tester.pumpAndSettle();

      expect(_bubbleText, findsOneWidget);
    });

    for (final (name, data) in [
      (
        'a Thai label with no spaces',
        'ภาษาไทยไม่มีช่องว่างระหว่างคำเลยจนล้นบรรทัดนี้',
      ),
      ('an emoji sequence label', List.filled(12, '👨‍👩‍👧‍👦').join()),
      ('a label with a line break', 'First line\nSecond line'),
    ]) {
      testWidgets('$name opens its whole text when cut', (tester) async {
        await _pumpApp(tester, _app(_tooltipText(_hostWidth, data: data)));

        await _restMouse(tester);
        await tester.pumpAndSettle();

        expect(_bubbleOf(data), findsOneWidget);
      });
    }

    for (final (overflow, opens) in [
      (TextOverflow.ellipsis, true),
      (TextOverflow.clip, false),
      (TextOverflow.fade, false),
    ]) {
      testWidgets('a one-line label with no wrap and ${overflow.name} '
          '${opens ? 'opens' : 'opens nothing'} when cut', (tester) async {
        await _pumpApp(
          tester,
          _app(
            SizedBox(
              width: _hostWidth,
              child: StratumText(
                _data,
                softWrap: false,
                overflow: overflow,
                tooltipOnOverflow: true,
              ),
            ),
          ),
        );

        await _restMouse(tester);
        await tester.pumpAndSettle();

        expect(_bubbleText, opens ? findsOneWidget : findsNothing);
      });
    }

    testWidgets('with the flag on it answers intrinsic widths and dry layout '
        'as Text does', (tester) async {
      Future<List<Object>> answers(Widget label, Finder subject) async {
        const width = _hostWidth;
        await _pumpApp(tester, _app(SizedBox(width: width, child: label)));
        final box = tester.renderObject<RenderBox>(subject);
        return [
          box.getMinIntrinsicWidth(double.infinity),
          box.getMaxIntrinsicWidth(double.infinity),
          box.getMinIntrinsicHeight(width),
          box.getDryLayout(const BoxConstraints(maxWidth: width)),
        ];
      }

      for (final data in [_data, _short]) {
        final stratum = await answers(
          StratumText(data, maxLines: 1, tooltipOnOverflow: true),
          find.byType(StratumText),
        );
        final plain = await answers(Text(data, maxLines: 1), find.byType(Text));

        expect(stratum, plain, reason: data);
      }
    });
  });

  group('tooltipOnOverflow keyboard', () {
    Widget app(
      FocusNode host, {
      double width = _hostWidth,
      String data = _data,
    }) => _app(
      _FocusHost(
        node: host,
        child: _tooltipText(width, data: data),
      ),
    );

    FocusNode newHost() {
      final host = FocusNode(debugLabel: 'test host');
      addTearDown(host.dispose);
      return host;
    }

    testWidgets("keyboard and focus: the host's keyboard focus opens a cut "
        "label's tooltip at once", (tester) async {
      final host = newHost();
      await _pumpApp(tester, app(host));

      await _tabOntoHost(tester);

      expect(host.hasFocus, isTrue);
      expect(_bubbleText, findsOneWidget);
    });

    testWidgets('keyboard and focus: Escape closes it and the host keeps '
        'focus', (tester) async {
      final host = newHost();
      await _pumpApp(tester, app(host));
      await _tabOntoHost(tester);
      expect(_bubbleText, findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      expect(_bubble, findsNothing);
      expect(host.hasFocus, isTrue);
    });

    testWidgets('keyboard and focus: losing focus closes it', (tester) async {
      final host = newHost();
      await _pumpApp(tester, app(host));
      await _tabOntoHost(tester);
      expect(_bubbleText, findsOneWidget);

      host.unfocus();
      await tester.pumpAndSettle();

      expect(_bubble, findsNothing);
    });

    testWidgets('keyboard and focus: a pointer passing over and leaving keeps '
        'a focus-opened tooltip', (tester) async {
      final host = newHost();
      await _pumpApp(tester, app(host));
      await _tabOntoHost(tester);

      final mouse = await _newMouse(tester);
      await mouse.moveTo(tester.getCenter(find.byType(StratumText)));
      await tester.pump(tooltipHoverDelay);
      await mouse.moveTo(const Offset(700, 500));
      await tester.pump(tooltipLeaveDelay * 3);
      await tester.pumpAndSettle();

      expect(_bubbleText, findsOneWidget);
    });

    testWidgets('keyboard and focus: a pointer press that focuses the host '
        'opens nothing', (tester) async {
      final host = newHost();
      await _pumpApp(tester, app(host));

      final mouse = await _newMouse(tester);
      final center = tester.getCenter(find.byType(StratumText));
      await mouse.moveTo(center);
      await tester.pump();
      await mouse.down(center);
      host.requestFocus();
      await tester.pump();
      await mouse.up();
      await tester.pump();
      await tester.pump();
      await tester.pumpAndSettle();

      expect(host.hasFocus, isTrue);
      expect(_bubble, findsNothing);
    });

    const second = 'A second label that is far too long to fit this host';
    for (final (order, top) in [
      (VerticalDirection.down, _data),
      (VerticalDirection.up, second),
    ]) {
      testWidgets('keyboard and focus: a host with two cut labels opens only '
          'the one that reads first, built ${order.name}', (tester) async {
        final host = newHost();
        await _pumpApp(
          tester,
          _app(
            _FocusHost(
              node: host,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                verticalDirection: order,
                children: [
                  _tooltipText(_hostWidth),
                  _tooltipText(_hostWidth, data: second),
                ],
              ),
            ),
          ),
        );
        await tester.pump();

        await _tabOntoHost(tester);
        await tester.pumpAndSettle();

        expect(_bubble, findsOneWidget);
        expect(_bubbleOf(top), findsOneWidget);
      });
    }

    testWidgets('a label that becomes cut under a host with no focus '
        'rebuilds its tooltip once', (tester) async {
      final host = newHost();
      var rebuilds = 0;
      debugOnRebuildDirtyWidget = (element, builtOnce) {
        if (element.widget is OverflowTooltip) rebuilds++;
      };
      addTearDown(() => debugOnRebuildDirtyWidget = null);

      await tester.pumpWidget(app(host));
      rebuilds = 0;
      await tester.pumpAndSettle();

      expect(rebuilds, 1);
    });

    group("a Developer's tap surface as host", () {
      var presses = 0;
      const surfaceKey = Key('surface');

      /// A surface taller than its cut label, so a press can land beside it.
      Widget surface({FocusType focusType = FocusType.focusedVisible}) => _app(
        ContainerLayout(
          key: surfaceKey,
          interaction: Interaction(
            onTap: () => presses++,
            focusType: focusType,
          ),
          child: SizedBox(
            height: 80,
            child: Align(
              alignment: Alignment.topLeft,
              child: _tooltipText(_hostWidth),
            ),
          ),
        ),
      );

      setUp(() => presses = 0);

      testWidgets('keyboard and focus: tabbing onto it opens a cut label '
          'inside at once', (tester) async {
        await _pumpApp(tester, surface());

        await _tabOntoHost(tester);

        expect(_bubbleText, findsOneWidget);
      });

      final innerSurfaces = {
        'hover-only': Interaction(onHover: (_) {}),
        'disabled': Interaction(onTap: () {}, disabled: true),
      };
      for (final MapEntry(key: name, value: inner) in innerSurfaces.entries) {
        testWidgets('keyboard and focus: tabbing onto it opens a cut label '
            'inside a $name surface it holds', (tester) async {
          await _pumpApp(
            tester,
            _app(
              ContainerLayout(
                interaction: Interaction(onTap: () {}),
                child: ContainerLayout(
                  interaction: inner,
                  child: _tooltipText(_hostWidth),
                ),
              ),
            ),
          );

          await _tabOntoHost(tester);

          expect(_bubbleText, findsOneWidget);
        });
      }

      for (final focusType in [FocusType.focusedVisible, FocusType.focused]) {
        testWidgets('keyboard and focus: a mouse press beside the label that '
            'focuses a ${focusType.name} surface opens nothing', (
          tester,
        ) async {
          await _pumpApp(tester, surface(focusType: focusType));
          final mouse = await _newMouse(tester);
          final beside =
              tester.getBottomLeft(find.byKey(surfaceKey)) +
              const Offset(10, -10);
          await mouse.moveTo(beside);
          await tester.pump();

          await mouse.down(beside);
          await tester.pump();
          await mouse.up();
          await tester.pump();
          await tester.pump();
          await tester.pumpAndSettle();

          expect(presses, 1);
          expect(_bubble, findsNothing);
        });
      }
    });

    testWidgets('keyboard and focus: a label that fits opens nothing on '
        'focus', (tester) async {
      final host = newHost();
      await _pumpApp(tester, app(host, width: _wide, data: _medium));

      await _tabOntoHost(tester);
      await tester.pumpAndSettle();

      expect(host.hasFocus, isTrue);
      expect(_bubble, findsNothing);
    });
  });

  group('CutReporter', () {
    Widget reporter(Key key, String data, ValueChanged<bool> onChanged) =>
        _host(
          ColoredBox(
            color: const Color(0x00000000),
            child: CutReporter(
              key: key,
              onChanged: onChanged,
              child: Text(data, maxLines: 1),
            ),
          ),
        );

    testWidgets('a reporter that mounts in place of another reports its '
        'state, even a text that fits', (tester) async {
      final reports = <bool>[];
      await tester.pumpWidget(reporter(const ValueKey(1), _data, reports.add));
      await tester.pump();
      expect(reports, [true]);

      await tester.pumpWidget(reporter(const ValueKey(2), _short, reports.add));
      await tester.pump();

      expect(reports, [true, false]);
    });

    testWidgets('a reporter finds its paragraph once across repaints', (
      tester,
    ) async {
      Widget painted(Color color) => _host(
        ColoredBox(
          color: color,
          child: CutReporter(onChanged: (_) {}, child: const Text(_data)),
        ),
      );
      await tester.pumpWidget(painted(const Color(0xFFFF0000)));
      final before = RenderCutReporter.debugParagraphSearches;

      await tester.pumpWidget(painted(const Color(0xFF00FF00)));
      await tester.pumpWidget(painted(const Color(0xFF0000FF)));

      expect(RenderCutReporter.debugParagraphSearches, before);
    });
  });

  group('StratumText screen reader', () {
    Widget cutLabel() =>
        _app(Semantics(container: true, child: _tooltipText(_hostWidth)));

    testWidgets('screen reader: a cut label reads its full text once, as '
        'plain text does, before and while the bubble is open', (tester) async {
      final handle = tester.ensureSemantics();
      await _pumpApp(
        tester,
        _app(
          Semantics(
            container: true,
            child: const SizedBox(
              width: _hostWidth,
              child: Text(_data, maxLines: 1),
            ),
          ),
        ),
      );
      final plain = _semanticsShape(tester);
      final plainReading = _semanticsShape(tester, readingOnly: true);
      await _pumpApp(tester, cutLabel());

      expect(_semanticsShape(tester), plain);
      expect(_nodesReading(tester, _data), hasLength(1));

      await _restMouse(tester);
      await tester.pumpAndSettle();

      expect(_bubbleText, findsOneWidget);
      expect(_semanticsShape(tester, readingOnly: true), plainReading);
      handle.dispose();
    });

    testWidgets('screen reader: a cut label keeps the label its own text '
        'gives', (tester) async {
      final handle = tester.ensureSemantics();
      await _pumpApp(
        tester,
        _app(
          const SizedBox(
            width: _hostWidth,
            child: StratumText(
              _data,
              maxLines: 1,
              tooltipOnOverflow: true,
              semanticsLabel: _semanticsLabel,
            ),
          ),
        ),
      );

      expect(_nodesReading(tester, _semanticsLabel), hasLength(1));
      handle.dispose();
    });

    testWidgets('screen reader: the bubble adds no node', (tester) async {
      final handle = tester.ensureSemantics();
      await _pumpApp(tester, cutLabel());
      final before = _semanticsShape(tester, readingOnly: true);

      await _restMouse(tester);
      await tester.pumpAndSettle();

      expect(_bubbleText, findsOneWidget);
      expect(_semanticsShape(tester, readingOnly: true), before);
      handle.dispose();
    });
  });

  group('StratumText accessibility gate', () {
    testWidgets(
      'contrast and labels: text contrast and labeled tap targets pass',
      (tester) async {
        final handle = tester.ensureSemantics();
        await _pumpApp(tester, _app(_tooltipText(_hostWidth)));
        await _restMouse(tester);
        await tester.pumpAndSettle();

        expect(_bubbleContrast(tester), greaterThanOrEqualTo(_minContrast));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
      },
    );

    testWidgets('contrast in every theme: the open bubble passes the text '
        'contrast guideline in light and dark', (tester) async {
      final handle = tester.ensureSemantics();
      TestGesture? mouse;
      for (final mode in [ThemeMode.light, ThemeMode.dark]) {
        await _pumpApp(tester, _app(_tooltipText(_hostWidth), mode: mode));
        mouse = await _restMouse(tester, resting: mouse);
        await tester.pumpAndSettle();

        expect(_bubbleText, findsOneWidget, reason: '$mode');
        expect(
          _bubbleContrast(tester),
          greaterThanOrEqualTo(_minContrast),
          reason: '$mode',
        );
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await mouse.moveTo(Offset.zero);
      }
      handle.dispose();
    });

    testWidgets(
      'reduced motion: the bubble is at its settled rect one pump after it '
      'opens',
      (tester) async {
        tester.binding.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures(reduceMotion: true);
        addTearDown(
          tester.binding.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
        await _pumpApp(
          tester,
          _app(_tooltipText(_hostWidth), disableAnimations: true),
        );

        await _restMouse(tester);
        await tester.pump();
        final opened = tester.getRect(_bubble);
        await tester.pumpAndSettle();

        expect(tester.getRect(_bubble), opened);
      },
    );

    testWidgets('mouse cursor: a mouse on a cut label reads no cursor of its '
        'own, as the text adds none', (tester) async {
      await _pumpApp(
        tester,
        _app(withCursorSentinel(_tooltipText(_hostWidth))),
      );

      final cursor = await cursorAt(
        tester,
        tester.getCenter(find.byType(StratumText)),
      );

      expect(cursor, sentinelCursor);
    });
  });
}
