import 'dart:async' show unawaited;
import 'dart:ui' show BoxHeightStyle;

import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:flutter/gestures.dart'
    show PointerDeviceKind, kPrimaryButton, kSecondaryButton;
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/select_tooltip/stratum_select_tooltip_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/select_tooltip/stratum_select_tooltip_defaults.dart';
import 'package:flutter_stratum_ui/src/components/common/model/select_tooltip/stratum_select_tooltip_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/select_tooltip/stratum_select_tooltip_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_placement.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/select_tooltip_input.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/overlay/overlay_bubble_border.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/select_tooltip.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/select_tooltip_builders.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart' show defaultThemeSet;

const _text = 'hello world';

/// How many times the app wrote to the clipboard.
int _clipboardWrites = 0;

void _stubClipboard(WidgetTester tester, {String? text}) {
  _clipboardWrites = 0;
  var clipboard = text;
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (call) async {
      switch (call.method) {
        case 'Clipboard.setData':
          _clipboardWrites++;
          clipboard = (call.arguments as Map)['text'] as String?;
        case 'Clipboard.getData':
          return clipboard == null ? null : {'text': clipboard};
        case 'Clipboard.hasStrings':
          return {'value': clipboard?.isNotEmpty ?? false};
      }
      return null;
    },
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      null,
    ),
  );
}

void _usePlatform(TargetPlatform platform) {
  debugDefaultTargetPlatformOverride = platform;
  addTearDown(() => debugDefaultTargetPlatformOverride = null);
}

Widget _app(Widget child, {bool disableAnimations = false}) => MaterialApp(
  builder: (context, home) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: disableAnimations),
    child: StratumThemeApplication(
      themes: defaultThemeSet,
      themeMode: ThemeMode.light,
      child: home!,
    ),
  ),
  home: Scaffold(body: child),
);

/// A text field whose toolbar is the select tooltip, inside the input scope;
/// the menu key opens the toolbar of the focused field.
Widget _field(
  TextEditingController controller,
  FocusNode focusNode, {
  double width = 300,
  SelectTooltipActionsBuilder? actionsBuilder,
}) => SelectTooltipInputScope(
  onMenuKey: () => FocusManager.instance.primaryFocus?.context
      ?.findAncestorStateOfType<EditableTextState>()
      ?.showToolbar(),
  child: SizedBox(
    width: width,
    child: TextField(
      controller: controller,
      focusNode: focusNode,
      contextMenuBuilder: (context, state) => selectTooltipForEditableText(
        context,
        state,
        actionsBuilder: actionsBuilder,
      ),
    ),
  ),
);

/// Pumps [_field] placed by [place] and returns its controller and node.
Future<(TextEditingController, FocusNode)> _pumpField(
  WidgetTester tester, {
  Widget Function(Widget field) place = _centered,
  bool disableAnimations = false,
  double width = 300,
  SelectTooltipActionsBuilder? actionsBuilder,
  String? clipboard,
}) async {
  _stubClipboard(tester, text: clipboard);
  final controller = TextEditingController(text: _text);
  final focusNode = FocusNode();
  addTearDown(controller.dispose);
  addTearDown(focusNode.dispose);
  await tester.pumpWidget(
    _app(
      place(
        _field(
          controller,
          focusNode,
          width: width,
          actionsBuilder: actionsBuilder,
        ),
      ),
      disableAnimations: disableAnimations,
    ),
  );
  return (controller, focusNode);
}

Widget _centered(Widget field) => Center(child: field);

Finder get _tooltip => find.byType(StratumSelectTooltip);

StratumSelectTooltip _shown(WidgetTester tester) =>
    tester.widget<StratumSelectTooltip>(_tooltip);

EditableTextState _editable(WidgetTester tester) =>
    tester.state<EditableTextState>(find.byType(EditableText));

/// The global center of the caret before [offset] in the field.
Offset _textPoint(WidgetTester tester, int offset) {
  final box = _editable(tester).renderEditable;
  return box.localToGlobal(
    box.getLocalRectForCaret(TextPosition(offset: offset)).center,
  );
}

/// The global rect of the field's selection, from its first to last glyph.
Rect _selectionRect(WidgetTester tester) {
  final box = _editable(tester).renderEditable;
  final boxes = box.getBoxesForSelection(
    _editable(tester).textEditingValue.selection,
  );
  final local = boxes
      .map((b) => b.toRect())
      .reduce((a, b) => a.expandToInclude(b));
  return MatrixUtils.transformRect(box.getTransformTo(null), local);
}

/// The distance the list keeps from the text line it opens beside: the
/// theme's 3xs space, which clears the row's tail height too.
double _listGap(WidgetTester tester) =>
    StratumTheme.of(tester.element(find.byType(Scaffold))).space.xs3;

/// The global rect of the field's one text line: the editable text itself.
Rect _fieldLine(WidgetTester tester) =>
    tester.getRect(find.byType(EditableText));

/// The global caret rect of the field's selection extent.
Rect _caretRect(WidgetTester tester) {
  final box = _editable(tester).renderEditable;
  final selection = _editable(tester).textEditingValue.selection;
  return MatrixUtils.transformRect(
    box.getTransformTo(null),
    box.getLocalRectForCaret(selection.extent),
  );
}

Future<void> _rightClick(WidgetTester tester, Offset at) async {
  final gesture = await tester.startGesture(
    at,
    kind: PointerDeviceKind.mouse,
    buttons: kSecondaryButton,
  );
  await gesture.up();
  await tester.pump();
}

Future<void> _pressMenuKey(WidgetTester tester) async {
  await tester.sendKeyEvent(LogicalKeyboardKey.contextMenu);
  await tester.pump();
}

Future<void> _pressShiftF10(WidgetTester tester) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
  await tester.sendKeyEvent(LogicalKeyboardKey.f10);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
  await tester.pump();
}

/// Whether the primary focus sits inside the tooltip.
bool _focusInTooltip() {
  final focused = FocusManager.instance.primaryFocus?.context;
  if (focused == null) return false;
  return find
      .ancestor(
        of: find.byElementPredicate((element) => element == focused),
        matching: _tooltip,
      )
      .evaluate()
      .isNotEmpty;
}

/// Where the painted tail tip sits along the bar, in global x: the point of
/// the bar's outline that reaches furthest out on the tail's side.
double _tailX(WidgetTester tester) {
  final bar = find.descendant(
    of: _tooltip,
    matching: find.byWidgetPredicate(
      (widget) =>
          widget is DecoratedBox &&
          widget.decoration is ShapeDecoration &&
          (widget.decoration as ShapeDecoration).shape is OverlayBubbleBorder,
    ),
  );
  final rect = tester.getRect(bar);
  final border =
      (tester.widget<DecoratedBox>(bar).decoration as ShapeDecoration).shape
          as OverlayBubbleBorder;
  final isBelow = border.tailSide == StratumOverlaySide.bottom;
  final outline = border.getOuterPath(
    Offset.zero & rect.size,
    textDirection: TextDirection.ltr,
  );
  Offset? tip;
  for (final metric in outline.computeMetrics()) {
    for (var d = 0.0; d <= metric.length; d += 0.25) {
      final point = metric.getTangentForOffset(d)!.position;
      final isFurther =
          tip == null || (isBelow ? point.dy > tip.dy : point.dy < tip.dy);
      if (isFurther) tip = point;
    }
  }
  return rect.left + tip!.dx;
}

Future<void> _openRowByLongPress(WidgetTester tester) async {
  await tester.longPressAt(_textPoint(tester, 2));
  await tester.pumpAndSettle();
}

void main() {
  group('shape by input', () {
    for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
      testWidgets('a long-press on a field opens the row on $platform', (
        tester,
      ) async {
        _usePlatform(platform);
        await _pumpField(tester);
        await _openRowByLongPress(tester);
        expect(_shown(tester).layout, StratumSelectTooltipLayout.horizontal);
      });
    }

    testWidgets('a double-tap on a field opens the row', (tester) async {
      _usePlatform(TargetPlatform.android);
      await _pumpField(tester);
      await tester.tapAt(_textPoint(tester, 2));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tapAt(_textPoint(tester, 2));
      await tester.pumpAndSettle();
      expect(_shown(tester).layout, StratumSelectTooltipLayout.horizontal);
    });

    testWidgets('the first long-press on a selection area opens the row', (
      tester,
    ) async {
      _usePlatform(TargetPlatform.android);
      _stubClipboard(tester);
      await tester.pumpWidget(
        _app(
          const Center(
            child: SelectionArea(
              contextMenuBuilder: selectTooltipForSelectableRegion,
              child: Text(_text),
            ),
          ),
        ),
      );
      await tester.longPress(find.text(_text));
      await tester.pumpAndSettle();
      expect(_shown(tester).layout, StratumSelectTooltipLayout.horizontal);
    });

    testWidgets('the row takes no Tab stop', (tester) async {
      _usePlatform(TargetPlatform.android);
      await _pumpField(tester);
      await _openRowByLongPress(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(_focusInTooltip(), isFalse);
    });

    // A Ctrl-click and a two-finger click reach the app as a secondary
    // button press, as a right-click does.
    for (final platform in [TargetPlatform.windows, TargetPlatform.macOS]) {
      testWidgets('a secondary click on a field opens the list below the '
          'text line at the pointer on $platform', (tester) async {
        _usePlatform(platform);
        await _pumpField(tester);
        final at = _textPoint(tester, 2);
        await _rightClick(tester, at);
        await tester.pumpAndSettle();
        expect(_shown(tester).layout, StratumSelectTooltipLayout.vertical);
        expect(
          tester.getTopLeft(_tooltip),
          Offset(at.dx, _fieldLine(tester).bottom + _listGap(tester)),
        );
        expect(tester.getRect(_tooltip).overlaps(_fieldLine(tester)), isFalse);
      });
    }

    testWidgets(
      'the first right-click on a selection area opens the list below the '
      'text line at the pointer',
      (tester) async {
        _usePlatform(TargetPlatform.windows);
        _stubClipboard(tester);
        await tester.pumpWidget(
          _app(
            const Center(
              child: SelectionArea(
                contextMenuBuilder: selectTooltipForSelectableRegion,
                child: Text(_text),
              ),
            ),
          ),
        );
        final at = tester.getCenter(find.text(_text));
        await _rightClick(tester, at);
        await tester.pumpAndSettle();
        expect(_shown(tester).layout, StratumSelectTooltipLayout.vertical);
        final line = tester.getRect(find.text(_text));
        expect(
          tester.getTopLeft(_tooltip),
          Offset(at.dx, line.bottom + _listGap(tester)),
        );
        expect(tester.getRect(_tooltip).overlaps(line), isFalse);
      },
    );

    for (final (name, press) in [
      ('the menu key', _pressMenuKey),
      ('Shift+F10', _pressShiftF10),
    ]) {
      testWidgets('$name opens the list below the caret line with focus in '
          'it', (tester) async {
        _usePlatform(TargetPlatform.windows);
        final (controller, focusNode) = await _pumpField(tester);
        focusNode.requestFocus();
        await tester.pump();
        controller.selection = const TextSelection(
          baseOffset: 0,
          extentOffset: 5,
        );
        await tester.pump();
        await press(tester);
        await tester.pumpAndSettle();
        expect(_shown(tester).layout, StratumSelectTooltipLayout.vertical);
        expect(
          tester.getTopLeft(_tooltip),
          Offset(
            _caretRect(tester).left,
            _fieldLine(tester).bottom + _listGap(tester),
          ),
        );
        expect(_focusInTooltip(), isTrue);
      });
    }

    testWidgets('a mouse drag over the text opens nothing', (tester) async {
      _usePlatform(TargetPlatform.windows);
      await _pumpField(tester);
      final gesture = await tester.startGesture(
        _textPoint(tester, 0),
        kind: PointerDeviceKind.mouse,
        buttons: kPrimaryButton,
      );
      await tester.pump();
      await gesture.moveTo(_textPoint(tester, 5));
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();
      expect(_editable(tester).textEditingValue.selection.isCollapsed, isFalse);
      // A toolbar opened by a primary mouse press draws nothing.
      _editable(tester).showToolbar();
      await tester.pumpAndSettle();
      expect(_tooltip, findsNothing);
    });

    testWidgets(
      'a long-press after a right-click opens the row at the selection, '
      'not at the old click point',
      (tester) async {
        _usePlatform(TargetPlatform.android);
        await _pumpField(tester);
        await _rightClick(tester, _textPoint(tester, 8));
        await tester.pumpAndSettle();
        expect(_shown(tester).layout, StratumSelectTooltipLayout.vertical);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        await _openRowByLongPress(tester);
        expect(_shown(tester).layout, StratumSelectTooltipLayout.horizontal);
        expect(_tailX(tester), closeTo(_selectionRect(tester).center.dx, 1));
      },
    );
  });

  group('placement', () {
    testWidgets('the list opens above the text line at the bottom screen '
        'edge', (tester) async {
      _usePlatform(TargetPlatform.windows);
      await _pumpField(
        tester,
        place: (field) => Align(alignment: Alignment.bottomRight, child: field),
      );
      final at = _textPoint(tester, 9);
      await _rightClick(tester, at);
      await tester.pumpAndSettle();
      final list = tester.getRect(_tooltip);
      final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
      expect(list.bottom, _fieldLine(tester).top - _listGap(tester));
      expect(list.overlaps(_fieldLine(tester)), isFalse);
      expect(list.right, lessThanOrEqualTo(screen.width - overlayScreenMargin));
    });

    testWidgets(
      'in right-to-left text the list opens below the text line and to the '
      'end side, its top-right corner at the pointer x',
      (tester) async {
        _usePlatform(TargetPlatform.windows);
        await _pumpField(
          tester,
          place: (field) => Directionality(
            textDirection: TextDirection.rtl,
            child: Center(child: field),
          ),
        );
        final at = _textPoint(tester, 2);
        await _rightClick(tester, at);
        await tester.pumpAndSettle();
        expect(_shown(tester).layout, StratumSelectTooltipLayout.vertical);
        expect(
          tester.getTopRight(_tooltip),
          Offset(at.dx, _fieldLine(tester).bottom + _listGap(tester)),
        );
      },
    );

    testWidgets('the row opens above the selection, its tail at the center', (
      tester,
    ) async {
      _usePlatform(TargetPlatform.android);
      await _pumpField(tester);
      await _openRowByLongPress(tester);
      final selection = _selectionRect(tester);
      expect(_shown(tester).tailSide, StratumOverlaySide.bottom);
      expect(
        tester.getRect(_tooltip).bottom,
        selection.top - simpleTooltipTailHeight,
      );
      expect(_tailX(tester), closeTo(selection.center.dx, 1));
    });

    testWidgets('the row opens below a selection at the top of the screen', (
      tester,
    ) async {
      _usePlatform(TargetPlatform.android);
      await _pumpField(
        tester,
        place: (field) => Align(alignment: Alignment.topCenter, child: field),
      );
      await _openRowByLongPress(tester);
      final selection = _selectionRect(tester);
      expect(_shown(tester).tailSide, StratumOverlaySide.top);
      expect(
        tester.getRect(_tooltip).top,
        greaterThanOrEqualTo(selection.bottom),
      );
    });

    testWidgets(
      'at a screen edge the row stays inside it and its tail still aims at '
      'the selection',
      (tester) async {
        _usePlatform(TargetPlatform.android);
        await _pumpField(
          tester,
          place: (field) =>
              Align(alignment: Alignment.centerLeft, child: field),
        );
        await _openRowByLongPress(tester);
        expect(tester.getRect(_tooltip).left, overlayScreenMargin);
        expect(_shown(tester).tailOffset, lessThan(0.5));
        expect(_tailX(tester), closeTo(_selectionRect(tester).center.dx, 1));
      },
    );

    testWidgets(
      'the row aims at the selection inside a scrolled and translated '
      'ancestor',
      (tester) async {
        _usePlatform(TargetPlatform.android);
        final scroll = ScrollController(initialScrollOffset: 120);
        addTearDown(scroll.dispose);
        await _pumpField(
          tester,
          place: (field) => Transform.translate(
            offset: const Offset(30, 40),
            child: SingleChildScrollView(
              controller: scroll,
              child: Column(children: [const SizedBox(height: 400), field]),
            ),
          ),
        );
        await _openRowByLongPress(tester);
        expect(_tailX(tester), closeTo(_selectionRect(tester).center.dx, 1));
        expect(
          tester.getRect(_tooltip).bottom,
          _selectionRect(tester).top - simpleTooltipTailHeight,
        );
      },
    );

    testWidgets(
      'a menu key after a right-click opens the list at the caret, not the '
      'click point',
      (tester) async {
        _usePlatform(TargetPlatform.windows);
        await _pumpField(tester);
        final click = _textPoint(tester, 8);
        await _rightClick(tester, click);
        await tester.pumpAndSettle();
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(_tooltip, findsNothing);
        await _pressMenuKey(tester);
        await tester.pumpAndSettle();
        expect(
          tester.getTopLeft(_tooltip),
          Offset(
            _caretRect(tester).left,
            _fieldLine(tester).bottom + _listGap(tester),
          ),
        );
      },
    );

    testWidgets('an open list on a selection area stays a list below the '
        'text line after a rebuild', (tester) async {
      _usePlatform(TargetPlatform.windows);
      _stubClipboard(tester);
      BuildContext? menuContext;
      await tester.pumpWidget(
        _app(
          Center(
            child: SelectionArea(
              contextMenuBuilder: (context, state) {
                menuContext = context;
                return selectTooltipForSelectableRegion(context, state);
              },
              child: const Text(_text),
            ),
          ),
        ),
      );
      final at = tester.getCenter(find.text(_text));
      await _rightClick(tester, at);
      await tester.pumpAndSettle();
      (menuContext! as Element).markNeedsBuild();
      await tester.pumpAndSettle();
      expect(_shown(tester).layout, StratumSelectTooltipLayout.vertical);
      expect(
        tester.getTopLeft(_tooltip),
        Offset(
          at.dx,
          tester.getRect(find.text(_text)).bottom + _listGap(tester),
        ),
      );
    });

    testWidgets('a right-click on a selection area whose text must lay out '
        'again in that frame opens the list at the pointer', (tester) async {
      _usePlatform(TargetPlatform.windows);
      _stubClipboard(tester);
      // A system font change marks every paragraph for layout outside a
      // build, so the text is not laid out when the list opens.
      void changeFonts(PointerDownEvent _) => unawaited(
        PaintingBinding.instance.handleSystemMessage({'type': 'fontsChange'}),
      );
      await tester.pumpWidget(
        _app(
          Center(
            child: Listener(
              onPointerDown: changeFonts,
              child: const SelectionArea(
                contextMenuBuilder: selectTooltipForSelectableRegion,
                child: Text(_text),
              ),
            ),
          ),
        ),
      );
      final at = tester.getCenter(find.text(_text));
      await _rightClick(tester, at);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(_shown(tester).layout, StratumSelectTooltipLayout.vertical);
      expect(tester.getTopLeft(_tooltip), at + Offset(0, _listGap(tester)));
    });

    testWidgets('a right-click on a wrapped selection area opens the list '
        'below the line under the pointer', (tester) async {
      _usePlatform(TargetPlatform.windows);
      _stubClipboard(tester);
      const wrapped = 'one two three four five six';
      await tester.pumpWidget(
        _app(
          const Center(
            child: SizedBox(
              width: 60,
              child: SelectionArea(
                contextMenuBuilder: selectTooltipForSelectableRegion,
                child: Text(wrapped),
              ),
            ),
          ),
        ),
      );
      final paragraph = tester.renderObject<RenderParagraph>(
        find.descendant(of: find.byType(Text), matching: find.byType(RichText)),
      );
      final lines = [
        for (final box in paragraph.getBoxesForSelection(
          const TextSelection(baseOffset: 0, extentOffset: wrapped.length),
          boxHeightStyle: BoxHeightStyle.max,
        ))
          MatrixUtils.transformRect(
            paragraph.getTransformTo(null),
            box.toRect(),
          ),
      ];
      expect(lines.length, greaterThanOrEqualTo(3), reason: 'too few lines');
      final second = lines[1];
      final at = Offset(second.left + 10, second.center.dy);
      await _rightClick(tester, at);
      await tester.pumpAndSettle();

      expect(
        tester.getTopLeft(_tooltip),
        Offset(at.dx, second.bottom + _listGap(tester)),
      );
    });

    testWidgets('a right-click below every line of a field opens the list at '
        'the pointer', (tester) async {
      _usePlatform(TargetPlatform.windows);
      _stubClipboard(tester);
      final controller = TextEditingController(text: _text);
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _app(
          SelectTooltipInputScope(
            onMenuKey: () {},
            child: Center(
              child: SizedBox(
                width: 300,
                child: TextField(
                  controller: controller,
                  minLines: 4,
                  maxLines: 4,
                  contextMenuBuilder: selectTooltipForEditableText,
                ),
              ),
            ),
          ),
        ),
      );
      final field = tester.getRect(find.byType(EditableText));
      final at = Offset(field.left + 20, field.bottom - 4);
      expect(at.dy, greaterThan(_textPoint(tester, 2).dy + 20));
      await _rightClick(tester, at);
      await tester.pumpAndSettle();

      expect(tester.getTopLeft(_tooltip), at + Offset(0, _listGap(tester)));
    });
  });

  group('lifetime', () {
    testWidgets('the row stays open while time passes and the pointer hovers '
        'over and leaves it', (tester) async {
      _usePlatform(TargetPlatform.android);
      await _pumpField(tester);
      await _openRowByLongPress(tester);
      await tester.pump(const Duration(seconds: 30));
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: tester.getCenter(_tooltip));
      await tester.pump();
      await mouse.moveTo(const Offset(1, 1));
      await tester.pump(const Duration(seconds: 5));
      expect(_tooltip, findsOneWidget);
    });

    final closers = <String, Future<void> Function(WidgetTester tester)>{
      'a tap outside': (tester) => tester.tapAt(const Offset(4, 4)),
      'typing': (tester) => tester.enterText(find.byType(TextField), 'x'),
      'Escape': (tester) => tester.sendKeyEvent(LogicalKeyboardKey.escape),
      'a tap that collapses the selection': (tester) =>
          tester.tapAt(_textPoint(tester, 9)),
      'focus loss': (tester) async =>
          FocusManager.instance.primaryFocus?.unfocus(),
    };
    for (final MapEntry(key: name, value: close) in closers.entries) {
      testWidgets('$name closes the row', (tester) async {
        _usePlatform(TargetPlatform.android);
        await _pumpField(tester);
        await _openRowByLongPress(tester);
        expect(_tooltip, findsOneWidget);
        await close(tester);
        await tester.pumpAndSettle();
        expect(_tooltip, findsNothing);
      });
    }

    testWidgets('the row hides while a selection handle drags and shows again '
        'when it ends', (tester) async {
      _usePlatform(TargetPlatform.android);
      await _pumpField(tester);
      await _openRowByLongPress(tester);
      final end = _editable(tester).renderEditable.localToGlobal(
        _editable(tester).renderEditable
            .getEndpointsForSelection(
              _editable(tester).textEditingValue.selection,
            )
            .last
            .point,
      );
      final gesture = await tester.startGesture(end + const Offset(1, 8));
      await tester.pump(const Duration(milliseconds: 50));
      await gesture.moveTo(_textPoint(tester, 9) + const Offset(0, 8));
      await tester.pump();
      expect(_tooltip, findsNothing);
      await gesture.up();
      await tester.pumpAndSettle();
      expect(_tooltip, findsOneWidget);
    });

    testWidgets('the row hides while the page scrolls and shows again when '
        'it ends', (tester) async {
      _usePlatform(TargetPlatform.android);
      await _pumpField(
        tester,
        place: (field) => ListView(
          children: [
            const SizedBox(height: 300),
            field,
            const SizedBox(height: 900),
          ],
        ),
      );
      await _openRowByLongPress(tester);
      final gesture = await tester.startGesture(const Offset(5, 500));
      await gesture.moveBy(const Offset(0, -20));
      await tester.pump();
      await gesture.moveBy(const Offset(0, -20));
      await tester.pump();
      expect(_tooltip, findsNothing);
      await gesture.up();
      await tester.pumpAndSettle();
      expect(_tooltip, findsOneWidget);
      expect(_tailX(tester), closeTo(_selectionRect(tester).center.dx, 1));
    });

    testWidgets('a list from a secondary click stays closed after the page '
        'scrolls, and the next secondary click opens it at the new point', (
      tester,
    ) async {
      _usePlatform(TargetPlatform.android);
      await _pumpField(
        tester,
        place: (field) => ListView(
          children: [
            const SizedBox(height: 300),
            field,
            const SizedBox(height: 900),
          ],
        ),
      );
      final click = _textPoint(tester, 2);
      await _rightClick(tester, click);
      await tester.pumpAndSettle();
      expect(_shown(tester).layout, StratumSelectTooltipLayout.vertical);
      final wheel = TestPointer(1, PointerDeviceKind.mouse);
      await tester.sendEventToBinding(wheel.hover(const Offset(5, 500)));
      await tester.sendEventToBinding(wheel.scroll(const Offset(0, 60)));
      await tester.pumpAndSettle();
      expect(_textPoint(tester, 2), isNot(click));
      expect(_tooltip, findsNothing);
      final next = _textPoint(tester, 2);
      await _rightClick(tester, next);
      await tester.pumpAndSettle();
      expect(_shown(tester).layout, StratumSelectTooltipLayout.vertical);
      expect(
        tester.getTopLeft(_tooltip),
        Offset(next.dx, _fieldLine(tester).bottom + _listGap(tester)),
      );
    });

    testWidgets('a touch after the menu key opens the row, though the touch '
        'lands outside the field', (tester) async {
      _usePlatform(TargetPlatform.android);
      final (controller, focusNode) = await _pumpField(tester);
      focusNode.requestFocus();
      await tester.pump();
      controller.selection = const TextSelection(
        baseOffset: 0,
        extentOffset: 5,
      );
      await tester.pump();
      await _pressMenuKey(tester);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(_tooltip, findsNothing);
      // A selection handle sits in the overlay, outside the field.
      final touch = await tester.startGesture(const Offset(4, 4));
      await touch.up();
      await tester.pump();
      focusNode.requestFocus();
      await tester.pump();
      _editable(tester).showToolbar();
      await tester.pumpAndSettle();
      expect(_shown(tester).layout, StratumSelectTooltipLayout.horizontal);
    });

    testWidgets('a drag of the caret handle ends with the row closed', (
      tester,
    ) async {
      _usePlatform(TargetPlatform.android);
      final (controller, _) = await _pumpField(tester);
      await tester.tapAt(_textPoint(tester, 3));
      await tester.pumpAndSettle();
      expect(controller.selection.isCollapsed, isTrue);
      _editable(tester).showToolbar();
      await tester.pumpAndSettle();
      final caret = _caretRect(tester).bottomCenter;
      final gesture = await tester.startGesture(caret + const Offset(0, 8));
      await tester.pump(const Duration(milliseconds: 50));
      await gesture.moveTo(_textPoint(tester, 8) + const Offset(0, 8));
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();
      expect(controller.selection.isCollapsed, isTrue);
      expect(_tooltip, findsNothing);
    });

    testWidgets('the row fades in, and jumps in under reduced motion', (
      tester,
    ) async {
      _usePlatform(TargetPlatform.android);
      double opacity() => tester
          .widget<FadeTransition>(
            find
                .ancestor(of: _tooltip, matching: find.byType(FadeTransition))
                .first,
          )
          .opacity
          .value;
      await _pumpField(tester);
      await tester.longPressAt(_textPoint(tester, 2));
      await tester.pump();
      expect(opacity(), lessThan(1));
      await tester.pumpAndSettle();
      expect(opacity(), 1);

      await _pumpField(tester, disableAnimations: true);
      await tester.longPressAt(_textPoint(tester, 2));
      await tester.pump();
      expect(opacity(), 1);
    });

    testWidgets('removing the field while open throws nothing and leaves no '
        'overlay', (tester) async {
      _usePlatform(TargetPlatform.android);
      await _pumpField(tester);
      await _openRowByLongPress(tester);
      await tester.pumpWidget(_app(const SizedBox()));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(_tooltip, findsNothing);
    });
  });

  group('list focus', () {
    testWidgets(
      'after the menu key the list holds focus and stays open, and Escape '
      'closes it and returns focus to the field with the selection kept',
      (tester) async {
        _usePlatform(TargetPlatform.windows);
        final (controller, focusNode) = await _pumpField(tester);
        focusNode.requestFocus();
        await tester.pump();
        const selection = TextSelection(baseOffset: 0, extentOffset: 5);
        controller.selection = selection;
        await tester.pump();
        await _pressMenuKey(tester);
        await tester.pumpAndSettle();
        expect(_focusInTooltip(), isTrue);
        await tester.pump(const Duration(seconds: 1));
        expect(_tooltip, findsOneWidget);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(_tooltip, findsNothing);
        expect(focusNode.hasPrimaryFocus, isTrue);
        expect(controller.selection, selection);
      },
    );

    for (final platform in [TargetPlatform.windows, TargetPlatform.macOS]) {
      testWidgets(
        'the copy shortcut in the open list copies once and closes it, on '
        '$platform',
        (tester) async {
          _usePlatform(platform);
          final (controller, focusNode) = await _pumpField(tester);
          focusNode.requestFocus();
          await tester.pump();
          const selection = TextSelection(baseOffset: 0, extentOffset: 5);
          controller.selection = selection;
          await tester.pump();
          await _pressMenuKey(tester);
          await tester.pumpAndSettle();
          final primary = platform == TargetPlatform.macOS
              ? LogicalKeyboardKey.metaLeft
              : LogicalKeyboardKey.controlLeft;
          await tester.sendKeyDownEvent(primary);
          await tester.sendKeyEvent(LogicalKeyboardKey.keyC);
          await tester.sendKeyUpEvent(primary);
          await tester.pumpAndSettle();
          expect(_clipboardWrites, 1);
          expect(_tooltip, findsNothing);
          expect(controller.selection, selection);
        },
      );
    }

    testWidgets('the list rows show their key caps', (tester) async {
      _usePlatform(TargetPlatform.windows);
      await _pumpField(tester);
      await _rightClick(tester, _textPoint(tester, 2));
      await tester.pumpAndSettle();
      expect(
        _shown(tester).items!.map((item) => item.shortcut?.id),
        everyElement(isNotNull),
      );
    });
  });

  group('closing and room', () {
    double opacity(WidgetTester tester) => tester
        .widget<FadeTransition>(
          find
              .ancestor(of: _tooltip, matching: find.byType(FadeTransition))
              .first,
        )
        .opacity
        .value;

    Future<(TextEditingController, FocusNode)> openListByKey(
      WidgetTester tester, {
      bool disableAnimations = false,
    }) async {
      _usePlatform(TargetPlatform.windows);
      final (controller, focusNode) = await _pumpField(
        tester,
        disableAnimations: disableAnimations,
      );
      focusNode.requestFocus();
      await tester.pump();
      controller.selection = const TextSelection(
        baseOffset: 0,
        extentOffset: 5,
      );
      await tester.pump();
      await _pressMenuKey(tester);
      await tester.pumpAndSettle();
      return (controller, focusNode);
    }

    testWidgets('a list taller than the room on its side stays on screen and '
        'scrolls its rows', (tester) async {
      _usePlatform(TargetPlatform.windows);
      tester.view
        ..physicalSize = const Size(800, 300)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await _pumpField(
        tester,
        actionsBuilder: (context, actions) => [
          ...actions,
          for (var i = 0; i < 12; i++)
            StratumSelectTooltipItem(
              action: StratumSelectTooltipAction.custom,
              label: 'Action $i',
              onPressed: () {},
            ),
        ],
      );
      await _rightClick(tester, _textPoint(tester, 2));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final list = tester.getRect(_tooltip);
      expect(list.top, greaterThanOrEqualTo(overlayScreenMargin));
      expect(list.bottom, lessThanOrEqualTo(300 - overlayScreenMargin));
      final scrollable = tester.state<ScrollableState>(
        find.descendant(of: _tooltip, matching: find.byType(Scrollable)).first,
      );
      expect(scrollable.position.maxScrollExtent, greaterThan(0));
    });

    testWidgets('an action fades the row out, then closes it', (tester) async {
      _usePlatform(TargetPlatform.android);
      await _pumpField(tester);
      await _openRowByLongPress(tester);
      await tester.tap(find.text('Copy'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 40));
      expect(_tooltip, findsOneWidget);
      expect(opacity(tester), lessThan(1));
      await tester.pumpAndSettle();
      expect(_tooltip, findsNothing);
    });

    testWidgets('under reduced motion an action closes the row at once', (
      tester,
    ) async {
      _usePlatform(TargetPlatform.android);
      await _pumpField(tester, disableAnimations: true);
      await _openRowByLongPress(tester);
      await tester.tap(find.text('Copy'));
      await tester.pump();
      await tester.pump();
      expect(_tooltip, findsNothing);
    });

    final instantClosers = <String, Future<void> Function(WidgetTester tester)>{
      'typing': (tester) => tester.enterText(find.byType(TextField), 'x'),
      'focus loss': (tester) async =>
          FocusManager.instance.primaryFocus?.unfocus(),
      'a tap outside': (tester) => tester.tapAt(const Offset(4, 4)),
    };
    for (final MapEntry(key: name, value: close) in instantClosers.entries) {
      testWidgets('$name leaves no fade frames on a touch row', (tester) async {
        _usePlatform(TargetPlatform.android);
        await _pumpField(tester);
        await _openRowByLongPress(tester);
        expect(_tooltip, findsOneWidget);
        await close(tester);
        await tester.pump();
        expect(_tooltip, findsNothing);
      });
    }

    testWidgets('Escape fades the list out, then returns focus to the field', (
      tester,
    ) async {
      final (_, focusNode) = await openListByKey(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 40));
      expect(_tooltip, findsOneWidget);
      expect(opacity(tester), lessThan(1));
      await tester.pumpAndSettle();
      expect(_tooltip, findsNothing);
      expect(focusNode.hasPrimaryFocus, isTrue);
    });

    for (final platform in [TargetPlatform.windows, TargetPlatform.macOS]) {
      testWidgets('Select all from the list fades it out, then returns focus '
          'to the field with all the text selected, on $platform', (
        tester,
      ) async {
        final (controller, focusNode) = await openListByKey(tester);
        _usePlatform(platform);
        await tester.tap(find.text('Select all'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 40));
        expect(_tooltip, findsOneWidget);
        expect(opacity(tester), lessThan(1));
        await tester.pumpAndSettle();
        expect(_tooltip, findsNothing);
        expect(focusNode.hasPrimaryFocus, isTrue);
        expect(
          controller.selection,
          const TextSelection(baseOffset: 0, extentOffset: _text.length),
        );
      });
    }

    testWidgets('a letter while the list holds focus moves to the row it '
        'starts and leaves the text alone, as a desktop menu does', (
      tester,
    ) async {
      final (controller, _) = await openListByKey(tester);
      expect(await tester.sendKeyEvent(LogicalKeyboardKey.keyS), isTrue);
      await tester.pumpAndSettle();
      expect(_tooltip, findsOneWidget);
      expect(_focusInTooltip(), isTrue);
      expect(controller.text, _text);
    });

    testWidgets('each letter moves focus to the next row whose label starts '
        'with it and the list stays open', (tester) async {
      await openListByKey(tester);
      bool focusIsOn(String label) {
        final focused = FocusManager.instance.primaryFocus?.context;
        if (focused == null) return false;
        return find
            .descendant(
              of: find.byElementPredicate((element) => element == focused),
              matching: find.text(label),
            )
            .evaluate()
            .isNotEmpty;
      }

      Future<void> typeLetter(LogicalKeyboardKey key) async {
        await tester.sendKeyEvent(key);
        await tester.pumpAndSettle();
        await tester.pump(const Duration(seconds: 2));
      }

      await typeLetter(LogicalKeyboardKey.keyS);
      expect(focusIsOn('Select all'), isTrue);
      await typeLetter(LogicalKeyboardKey.keyC);
      expect(focusIsOn('Cut'), isTrue);
      await typeLetter(LogicalKeyboardKey.keyC);
      expect(focusIsOn('Copy'), isTrue);
      expect(_tooltip, findsOneWidget);
    });

    testWidgets('text that reaches the field while the list is open, such as '
        'dictation, closes the list and returns focus to the field', (
      tester,
    ) async {
      final (controller, focusNode) = await openListByKey(tester);
      tester.testTextInput.updateEditingValue(
        const TextEditingValue(
          text: 'x world',
          selection: TextSelection.collapsed(offset: 1),
        ),
      );
      await tester.pumpAndSettle();
      expect(_tooltip, findsNothing);
      expect(controller.text, 'x world');
      expect(focusNode.hasPrimaryFocus, isTrue);
    });

    testWidgets('a key shortcut in the list runs once while the list fades '
        'out', (tester) async {
      await openListByKey(tester);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyC);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyC);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
      expect(_clipboardWrites, 1);
      expect(_tooltip, findsNothing);
    });

    testWidgets('removing the field while the list holds focus throws '
        'nothing and leaves no toolbar', (tester) async {
      await openListByKey(tester);
      expect(_focusInTooltip(), isTrue);
      await tester.pumpWidget(_app(const SizedBox()));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(_tooltip, findsNothing);
    });
  });

  group('selection area list', () {
    /// Pumps a selection area, selects all its text by a mouse drag, and
    /// opens the list by a secondary click on it; returns the selection
    /// each change reports, last one last.
    Future<List<String>> openAreaList(
      WidgetTester tester,
      TargetPlatform platform,
    ) async {
      _usePlatform(platform);
      _stubClipboard(tester);
      final selections = <String>[];
      await tester.pumpWidget(
        _app(
          Center(
            child: SelectionArea(
              onSelectionChanged: (content) =>
                  selections.add(content?.plainText ?? ''),
              contextMenuBuilder: selectTooltipForSelectableRegion,
              child: const Text(_text),
            ),
          ),
        ),
      );
      final text = tester.getRect(find.text(_text));
      final drag = await tester.startGesture(
        text.centerLeft + const Offset(1, 0),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump();
      await drag.moveTo(text.centerRight - const Offset(1, 0));
      await tester.pump();
      await drag.up();
      await tester.pumpAndSettle();
      expect(selections.last, _text);
      await _rightClick(tester, text.center);
      await tester.pumpAndSettle();
      expect(_shown(tester).layout, StratumSelectTooltipLayout.vertical);
      return selections;
    }

    /// Whether the primary focus sits in the selection area, outside the
    /// tooltip.
    bool focusInArea() {
      final focused = FocusManager.instance.primaryFocus?.context;
      if (focused == null || _focusInTooltip()) return false;
      return find
          .ancestor(
            of: find.byElementPredicate((element) => element == focused),
            matching: find.byType(SelectionArea),
          )
          .evaluate()
          .isNotEmpty;
    }

    Future<void> click(WidgetTester tester, String label) async {
      final gesture = await tester.startGesture(
        tester.getCenter(find.text(label)),
        kind: PointerDeviceKind.mouse,
      );
      await gesture.up();
      await tester.pumpAndSettle();
    }

    for (final platform in [TargetPlatform.windows, TargetPlatform.macOS]) {
      testWidgets('Copy copies the selection, keeps it, and leaves focus in '
          'the area, on $platform', (tester) async {
        final selections = await openAreaList(tester, platform);
        await click(tester, 'Copy');
        expect(_tooltip, findsNothing);
        expect(_clipboardWrites, 1);
        expect(selections.last, _text);
        expect(focusInArea(), isTrue);
      });

      testWidgets('Escape closes the list and keeps the selection, on '
          '$platform', (tester) async {
        final selections = await openAreaList(tester, platform);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(_tooltip, findsNothing);
        expect(selections.last, _text);
      });
    }

    testWidgets('Select all selects the whole area and closes the list', (
      tester,
    ) async {
      _usePlatform(TargetPlatform.windows);
      _stubClipboard(tester);
      final selections = <String>[];
      await tester.pumpWidget(
        _app(
          Center(
            child: SelectionArea(
              onSelectionChanged: (content) =>
                  selections.add(content?.plainText ?? ''),
              contextMenuBuilder: selectTooltipForSelectableRegion,
              child: const Text(_text),
            ),
          ),
        ),
      );
      await _rightClick(tester, tester.getCenter(find.text(_text)));
      await tester.pumpAndSettle();
      await click(tester, 'Select all');
      expect(_tooltip, findsNothing);
      expect(selections.last, _text);
    });
  });

  group('touch reach past the bar', () {
    /// A point 1 px inside the touch target of the button [label] past the
    /// bar's top or bottom edge.
    Offset pastBar(WidgetTester tester, String label, {required bool above}) {
      final button = tester.getRect(
        find.ancestor(
          of: find.text(label),
          matching: find.byType(StratumButton),
        ),
      );
      final reach = (48 - button.height) / 2 - 1;
      return above
          ? Offset(button.center.dx, button.top - reach)
          : Offset(button.center.dx, button.bottom + reach);
    }

    for (final (name, alignment, above) in [
      ('above a row over the selection', Alignment.center, true),
      ('below a row under the selection', Alignment.topCenter, false),
    ]) {
      testWidgets('a touch $name, over a button, runs it', (tester) async {
        _usePlatform(TargetPlatform.android);
        final (controller, _) = await _pumpField(
          tester,
          place: (field) => Align(alignment: alignment, child: field),
        );
        await _openRowByLongPress(tester);
        final selection = controller.selection;
        final bar = tester.getRect(_tooltip);
        final at = pastBar(tester, 'Copy', above: above);
        expect(bar.contains(at), isFalse);
        await tester.tapAt(at);
        await tester.pump();
        expect(_clipboardWrites, 1);
        expect(_tooltip, findsOneWidget);
        expect(controller.selection, selection);
      });
    }
  });

  group('closing by Cut and Paste', () {
    double opacity(WidgetTester tester) => tester
        .widget<FadeTransition>(
          find
              .ancestor(of: _tooltip, matching: find.byType(FadeTransition))
              .first,
        )
        .opacity
        .value;

    for (final label in ['Cut', 'Paste']) {
      testWidgets('$label fades the row out, then closes it', (tester) async {
        _usePlatform(TargetPlatform.android);
        await _pumpField(tester, clipboard: 'x');
        await _openRowByLongPress(tester);
        await tester.runAsync(_editable(tester).clipboardStatus.update);
        await tester.pumpAndSettle();
        await tester.tap(find.text(label));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 40));
        expect(_tooltip, findsOneWidget);
        expect(opacity(tester), lessThan(1));
        await tester.pumpAndSettle();
        expect(_tooltip, findsNothing);
      });
    }

    testWidgets('Cut from the list leaves the rest of the text unselected and '
        'the field focused', (tester) async {
      _usePlatform(TargetPlatform.windows);
      final (controller, focusNode) = await _pumpField(tester);
      focusNode.requestFocus();
      await tester.pump();
      controller.selection = const TextSelection(
        baseOffset: 0,
        extentOffset: 5,
      );
      await tester.pump();
      await _pressMenuKey(tester);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cut'));
      await tester.pumpAndSettle();
      expect(_tooltip, findsNothing);
      expect(controller.text, ' world');
      expect(controller.selection, const TextSelection.collapsed(offset: 0));
      expect(focusNode.hasPrimaryFocus, isTrue);
    });
  });
}
