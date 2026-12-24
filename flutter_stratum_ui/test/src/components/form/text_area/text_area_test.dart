import 'package:cupertino_ui/cupertino_ui.dart'
    show DefaultCupertinoLocalizations;
import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart'
    show StratumDisabled, StratumDisabledScope;
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_look.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_visibility.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/scrollbar.dart';
import 'package:flutter_stratum_ui/src/components/form/text_area/text_area.dart';
import 'package:flutter_stratum_ui/src/components/form/text_area/text_area_editor.dart';
import 'package:flutter_stratum_ui/src/themes/component_defaults.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/windows_arrow_finder.dart';

const _label = 'Message';
const _placeholder = 'Your message';
const _helper = 'Helper words';
const _error = 'Error words';
const _warning = 'Warning words';
const _success = 'Success words';

/// How long an on-scroll bar stays shown after the scroll stops.
const _hideWait = Duration(milliseconds: 1200);

final String _manyLines = List.generate(40, (i) => 'line $i').join('\n');

Widget _area({
  TextEditingController? controller,
  FocusNode? focusNode,
  ValueChanged<String>? onChanged,
  String? placeholder = _placeholder,
  String? label = _label,
  String? helper,
  String? error,
  String? warning,
  String? success,
  StratumFieldStyle style = StratumFieldStyle.outline,
  bool isResizable = true,
  bool disabled = false,
  double? customWidth,
  double? customHeight,
  int? minLines,
  int? maxLines,
  String? semanticLabel,
  bool readOnly = false,
}) => StratumTextArea(
  controller: controller,
  focusNode: focusNode,
  onChanged: onChanged,
  placeholder: placeholder,
  label: label,
  helperText: helper,
  errorText: error,
  warningText: warning,
  successText: success,
  style: style,
  isResizable: isResizable,
  disabled: disabled,
  customWidth: customWidth,
  customHeight: customHeight,
  minLines: minLines,
  maxLines: maxLines,
  semanticLabel: semanticLabel,
  readOnly: readOnly,
);

/// [child] centered under a theme, a text direction, and the overlay an
/// editable text asks for.
Widget _host(
  Widget child, {
  StratumThemeData? theme,
  TextDirection textDirection = TextDirection.ltr,
}) => themedHost(
  Overlay.wrap(child: Center(child: child)),
  theme: theme,
  textDirection: textDirection,
);

/// The product of every opacity above [target].
double _opacityAbove(WidgetTester tester, Finder target) {
  var product = 1.0;
  final layers = find.ancestor(
    of: target,
    matching: find.byWidgetPredicate(
      (widget) => widget is Opacity || widget is FadeTransition,
    ),
  );
  for (final element in layers.evaluate()) {
    final widget = element.widget;
    product *= widget is Opacity
        ? widget.opacity
        : (widget as FadeTransition).opacity.value;
  }
  return product;
}

Finder get _glyph => find.descendant(
  of: _corner,
  matching: find.byWidgetPredicate(
    (widget) =>
        widget is CustomPaint &&
        widget.painter.runtimeType.toString() == '_CornerGlyphPainter',
  ),
);

Finder get _subject => find.byType(StratumTextArea);
Finder get _box =>
    find.descendant(of: _subject, matching: find.byType(ContainerLayout));
Finder get _editable =>
    find.descendant(of: _subject, matching: find.byType(EditableText));
Finder get _corner => find.descendant(
  of: _subject,
  matching: find.byWidgetPredicate(
    (widget) =>
        widget is GestureDetector && widget.onVerticalDragUpdate != null,
  ),
);

double _boxHeight(WidgetTester tester) => tester.getSize(_box).height;

double _scrollOffset(WidgetTester tester) => tester
    .state<ScrollableState>(
      find.descendant(of: _editable, matching: find.byType(Scrollable)),
    )
    .position
    .pixels;

/// [child] under the app's default Tab key and text editing keys, in a
/// focused scope so the first Tab press reaches the keys.
Widget _keyboardHost(Widget child) => _host(
  Shortcuts(
    shortcuts: WidgetsApp.defaultShortcuts,
    child: Actions(
      actions: WidgetsApp.defaultActions,
      child: DefaultTextEditingShortcuts(
        child: FocusScope(autofocus: true, child: child),
      ),
    ),
  ),
);

/// [child] under the package default's high-contrast light theme, or its dark
/// one when [dark].
Widget _highContrastHost(Widget child, {bool dark = false}) =>
    StratumThemeApplication(
      themes: defaultThemeSet,
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      highContrast: StratumHighContrastMode.on,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Overlay.wrap(child: Center(child: child)),
      ),
    );

/// [child] on the page background of [theme], else [fakeTheme].
Widget _pageHost(Widget child, {StratumThemeData? theme}) {
  final data = theme ?? fakeTheme;
  return _host(
    ColoredBox(color: data.color.background.defaults.normal, child: child),
    theme: data,
  );
}

/// The WCAG contrast ratio of [ink], laid over the opaque [page].
double _contrast(Color ink, Color page) {
  final shown = Color.alphaBlend(ink, page).computeLuminance();
  final back = page.computeLuminance();
  final lighter = shown > back ? shown : back;
  final darker = shown > back ? back : shown;
  return (lighter + 0.05) / (darker + 0.05);
}

/// The fill the box paints, as its decorated box shows it.
Color _fill(WidgetTester tester) {
  for (final box in tester.widgetList<DecoratedBox>(
    find.descendant(of: _box, matching: find.byType(DecoratedBox)),
  )) {
    final decoration = box.decoration;
    if (decoration is StyleDecoration && decoration.color != null) {
      return decoration.color!;
    }
  }
  throw StateError('The box paints no fill.');
}

/// The color of the focus ring painted around the box, the last
/// `drawDRRect` under it.
Color _ringColor(WidgetTester tester) {
  late Color color;
  expect(
    tester.renderObject(
      find.descendant(of: _subject, matching: find.byType(DecoratedBox)).first,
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

/// The thumb the text area's scrollbar paints with some opacity, or null when
/// it paints none or paints it fully transparent.
RRect? _shownThumb(WidgetTester tester) {
  RRect? rrect;
  var visible = false;
  final pattern = paints
    ..something((method, arguments) {
      if (method != #drawRRect) return false;
      rrect = arguments[0] as RRect;
      visible = (arguments[1] as Paint).color.a > 0;
      return true;
    });
  final bar = find
      .descendant(
        of: _subject,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is CustomPaint &&
              widget.foregroundPainter is ScrollbarPainter,
        ),
      )
      .first;
  if (!(pattern as Matcher).matches(tester.renderObject(bar), {})) return null;
  return visible ? rrect : null;
}

/// The colors with some opacity that the text area's scrollbar painter draws:
/// thumb, track, and track edge.
List<Color> _barInk(WidgetTester tester) {
  final ink = <Color>[];
  final pattern = paints
    ..something((method, arguments) {
      for (final paint in arguments.whereType<Paint>()) {
        if (paint.color.a > 0) ink.add(paint.color);
      }
      return false;
    });
  final bar = find
      .descendant(
        of: _subject,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is CustomPaint &&
              widget.foregroundPainter is ScrollbarPainter,
        ),
      )
      .first;
  (pattern as Matcher).matches(tester.renderObject(bar), {});
  return ink;
}

Color _inkOf(WidgetTester tester, String text) =>
    tester.widget<Text>(find.text(text)).style!.color!;

void main() {
  group('StratumTextArea', () {
    testWidgets('caret: it draws 1 point wide', (tester) async {
      await tester.pumpWidget(_host(_area()));
      expect(
        tester.state<EditableTextState>(_editable).renderEditable.cursorWidth,
        1,
      );
      expect(
        tester.state<EditableTextState>(_editable).renderEditable.cursorHeight,
        18,
      );
    });

    testWidgets(
      'scrolling: overflowing text moves the inner scroll offset while the box '
      'height stays put',
      (tester) async {
        await tester.pumpWidget(_host(_area()));
        final height = _boxHeight(tester);
        await tester.showKeyboard(_editable);
        tester.testTextInput.enterText(_manyLines);
        await tester.pumpAndSettle();

        expect(_scrollOffset(tester), greaterThan(0));
        expect(_boxHeight(tester), height);
        expect(
          find.descendant(
            of: _subject,
            matching: find.byType(StratumScrollbar),
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets('scrolling: overflowing text paints exactly one scrollbar '
        'under a Material scroll behavior on a desktop platform', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          ScrollConfiguration(
            behavior: const MaterialScrollBehavior(),
            child: Theme(
              data: ThemeData(platform: TargetPlatform.macOS),
              child: _area(),
            ),
          ),
        ),
      );
      await tester.showKeyboard(_editable);
      tester.testTextInput.enterText(_manyLines);
      await tester.pumpAndSettle();

      final painted = find.descendant(
        of: _subject,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is CustomPaint &&
              widget.foregroundPainter is ScrollbarPainter,
        ),
      );
      expect(painted, findsOneWidget);
    });

    testWidgets(
      'scrolling: the text area bar hides at rest and shows while its text '
      'scrolls',
      (tester) async {
        await tester.pumpWidget(_host(_area()));
        await tester.showKeyboard(_editable);
        tester.testTextInput.enterText(_manyLines);
        await tester.pumpAndSettle();
        await tester.pump(_hideWait);
        await tester.pumpAndSettle();
        expect(_shownThumb(tester), isNull);

        await tester.drag(_editable, const Offset(0, 100));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(_shownThumb(tester), isNotNull);

        await tester.pump(_hideWait);
        await tester.pumpAndSettle();
        expect(_shownThumb(tester), isNull);
      },
    );

    testWidgets('scrolling: a mouse below the painted track does not reveal '
        'the hidden bar', (tester) async {
      await tester.pumpWidget(_host(_area(isResizable: false)));
      await tester.showKeyboard(_editable);
      tester.testTextInput.enterText(_manyLines);
      await tester.pumpAndSettle();
      await tester.pump(_hideWait);
      await tester.pumpAndSettle();
      expect(_shownThumb(tester), isNull);

      final box = tester.getRect(_box);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(Offset(box.right - 4, box.bottom - 4));
      await tester.pumpAndSettle();
      expect(_shownThumb(tester), isNull);

      await mouse.moveTo(Offset(box.right - 4, box.top + 40));
      await tester.pumpAndSettle();
      expect(_shownThumb(tester), isNotNull);
    });

    testWidgets('scrolling: text that fits shows no scroll offset', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_area()));
      await tester.showKeyboard(_editable);
      tester.testTextInput.enterText('one\ntwo');
      await tester.pump();
      expect(_scrollOffset(tester), 0);
    });

    testWidgets('resize: the box starts at the Figma height', (tester) async {
      await tester.pumpWidget(_host(_area()));
      expect(_boxHeight(tester), 96);
    });

    testWidgets('resize: a drag down on the corner makes the box taller by the '
        'drag', (tester) async {
      await tester.pumpWidget(_host(_area()));
      await tester.drag(_corner, const Offset(0, 60));
      await tester.pump();
      expect(_boxHeight(tester), closeTo(156, 0.5));
    });

    testWidgets('resize: a drag up past the floor stops at the floor', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_area()));
      await tester.drag(_corner, const Offset(0, -60));
      await tester.pump();
      expect(_boxHeight(tester), 96);
    });

    testWidgets('resize: a drag up from a taller box follows the pointer down '
        'to the floor', (tester) async {
      await tester.pumpWidget(_host(_area(customHeight: 200)));
      await tester.drag(_corner, const Offset(0, -50));
      await tester.pump();
      expect(_boxHeight(tester), closeTo(150, 0.5));
    });

    testWidgets('resize: the pointer dragged past the floor and back moves the '
        'box from where the pointer is', (tester) async {
      await tester.pumpWidget(_host(_area(customHeight: 120)));
      final gesture = await tester.startGesture(tester.getCenter(_corner));
      await gesture.moveBy(const Offset(0, -80));
      await tester.pump();
      expect(_boxHeight(tester), 96);
      await gesture.moveBy(const Offset(0, 100));
      await tester.pump();
      expect(_boxHeight(tester), closeTo(140, 0.5));
      await gesture.up();
    });

    testWidgets('resize: a drag stops where the bounded parent ends, so the '
        'corner can be grabbed again', (tester) async {
      await tester.pumpWidget(_host(SizedBox(height: 200, child: _area())));
      await tester.drag(_corner, const Offset(0, 150));
      await tester.pump();
      expect(tester.getSize(_subject).height, lessThanOrEqualTo(200));
      final grown = _boxHeight(tester);
      await tester.drag(_corner, const Offset(0, -30));
      await tester.pump();
      expect(_boxHeight(tester), closeTo(grown - 30, 0.5));
    });

    testWidgets('controller: switching from an app controller to none keeps '
        'the text', (tester) async {
      final controller = TextEditingController(text: 'kept');
      addTearDown(controller.dispose);
      await tester.pumpWidget(_host(_area(controller: controller)));
      await tester.pumpWidget(_host(_area()));
      expect(tester.widget<EditableText>(_editable).controller.text, 'kept');
    });

    testWidgets('resize: a custom height seeds the box and a height below the '
        'floor takes the floor', (tester) async {
      await tester.pumpWidget(_host(_area(customHeight: 180)));
      expect(_boxHeight(tester), 180);
      await tester.pumpWidget(_host(_area(customHeight: 40)));
      expect(_boxHeight(tester), 96);
    });

    testWidgets('resize: a changed custom height replaces a dragged height', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_area(customHeight: 150)));
      await tester.drag(_corner, const Offset(0, 40));
      await tester.pump();
      expect(_boxHeight(tester), closeTo(190, 0.5));
      await tester.pumpWidget(_host(_area(customHeight: 220)));
      expect(_boxHeight(tester), 220);
    });

    testWidgets('resize: turning resizing off leaves no corner', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_area(isResizable: false)));
      expect(_corner, findsNothing);
      expect(_boxHeight(tester), 96);
    });

    testWidgets('resize: the corner hit box is at least 24 by 24 around an 8 '
        'pixel glyph', (tester) async {
      await tester.pumpWidget(_host(_area()));
      final hit = tester.getSize(_corner);
      expect(hit.width, greaterThanOrEqualTo(24));
      expect(hit.height, greaterThanOrEqualTo(24));
      final glyph = tester.getSize(
        find.descendant(of: _corner, matching: find.byType(CustomPaint)),
      );
      expect(glyph, const Size(8, 8));
      final box = tester.getRect(_box);
      expect(tester.getRect(_corner).bottomRight, box.bottomRight);
    });

    testWidgets(
      'resize: in right to left the corner sits at the bottom start',
      (tester) async {
        await tester.pumpWidget(
          _host(_area(), textDirection: TextDirection.rtl),
        );
        final box = tester.getRect(_box);
        expect(tester.getRect(_corner).bottomLeft, box.bottomLeft);
      },
    );

    for (final look in StratumScrollbarLook.values) {
      final thickness = StratumScrollbarMetrics.of(look).barThickness;

      /// [area] under an app-wide always-shown bar of [look].
      Widget underLook(
        Widget area, {
        TextDirection textDirection = TextDirection.ltr,
      }) => _host(
        textDirection: textDirection,
        StratumComponentDefaults(
          styles: const {},
          parts: {
            StratumScrollbar: StratumScrollbarStyle(
              look: look,
              visibility: StratumScrollbarVisibility.always,
            ),
          },
          child: area,
        ),
      );

      for (final direction in TextDirection.values) {
        testWidgets('scrolling: the ${look.name} bar leaves the text and the '
            'placeholder clear in $direction', (tester) async {
          await tester.pumpWidget(
            underLook(
              textDirection: direction,
              _area(
                controller: TextEditingController(text: _manyLines),
                placeholder: 'Your message',
              ),
            ),
          );
          final bar = tester.getRect(find.byType(StratumScrollbar));
          final text = tester.getRect(_editable);
          final (start, end) = direction == TextDirection.ltr
              ? (text.left - bar.left, bar.right - text.right)
              : (bar.right - text.right, text.left - bar.left);

          expect(start, 12);
          expect(end, look == StratumScrollbarLook.custom ? 12 : thickness);
        });
      }

      testWidgets('scrolling: the ${look.name} bar of a one-line box leaves '
          'its line clear', (tester) async {
        await tester.pumpWidget(
          underLook(
            _area(
              controller: TextEditingController(text: 'long words ' * 40),
              maxLines: 1,
            ),
          ),
        );
        final bar = tester.getRect(find.byType(StratumScrollbar));
        final text = tester.getRect(_editable);

        expect(text.top - bar.top, 8);
        expect(
          bar.bottom - text.bottom,
          look == StratumScrollbarLook.custom ? 8 : thickness,
        );
        expect(bar.right - text.right, 12);
      });

      testWidgets('disabled: turning it off under the ${look.name} look moves '
          'no text', (tester) async {
        Future<Rect> textRect({required bool disabled}) async {
          await tester.pumpWidget(
            underLook(
              _area(
                controller: TextEditingController(text: _manyLines),
                disabled: disabled,
              ),
            ),
          );
          return tester.getRect(_editable);
        }

        final enabled = await textRect(disabled: false);
        expect(await textRect(disabled: true), enabled);
      });
    }

    for (final (look, end) in const [
      (StratumScrollbarLook.custom, 54.0),
      (StratumScrollbarLook.macOs, 69.0),
      (StratumScrollbarLook.windows, 54.0),
    ]) {
      testWidgets('resize: the ${look.name} thumb of the smallest box travels '
          'from its start to $end px', (tester) async {
        final controller = TextEditingController(text: _manyLines);
        await tester.pumpWidget(
          _host(
            StratumComponentDefaults(
              styles: const {},
              parts: {
                StratumScrollbar: StratumScrollbarStyle(
                  look: look,
                  visibility: StratumScrollbarVisibility.always,
                ),
              },
              child: _area(controller: controller),
            ),
          ),
        );
        await tester.pump();
        final metrics = StratumScrollbarMetrics.of(look);
        expect(
          _shownThumb(tester)!.top,
          metrics.mainPadding + metrics.buttonLength,
        );

        final position = tester
            .state<ScrollableState>(
              find.descendant(of: _editable, matching: find.byType(Scrollable)),
            )
            .position;
        position.jumpTo(position.maxScrollExtent);
        await tester.pump();
        expect(_shownThumb(tester)!.bottom, end);
      });
    }

    testWidgets('resize: the Windows down arrow ends where the resize corner '
        'starts', (tester) async {
      await tester.pumpWidget(
        _host(
          StratumComponentDefaults(
            styles: const {},
            parts: const {
              StratumScrollbar: StratumScrollbarStyle(
                look: StratumScrollbarLook.windows,
                visibility: StratumScrollbarVisibility.always,
              ),
            },
            child: _area(controller: TextEditingController(text: _manyLines)),
          ),
        ),
      );
      await tester.pump();

      expect(
        tester.getRect(windowsArrowPainters.last).bottom,
        tester.getRect(_corner).top,
      );
    });

    testWidgets('resize: the scrollbar thumb at the end of the text stays '
        'above the corner', (tester) async {
      await tester.pumpWidget(_host(_area()));
      await tester.showKeyboard(_editable);
      tester.testTextInput.enterText(_manyLines);
      await tester.pump();
      for (var i = 0; i < 3; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      final bar = find
          .descendant(
            of: _subject,
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is CustomPaint &&
                  widget.foregroundPainter is ScrollbarPainter,
            ),
          )
          .first;
      late RRect thumb;
      late Color thumbColor;
      expect(
        tester.renderObject(bar),
        paints..something((method, arguments) {
          if (method != #drawRRect) return false;
          thumb = arguments[0] as RRect;
          thumbColor = (arguments[1] as Paint).color;
          return true;
        }),
      );
      expect(thumbColor.a, greaterThan(0));
      final thumbBottom = tester.getTopLeft(bar).dy + thumb.bottom;
      expect(thumbBottom, lessThanOrEqualTo(tester.getRect(_corner).top));
    });

    testWidgets('keyboard: with focus no key changes the box height', (
      tester,
    ) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(_keyboardHost(_area(focusNode: focusNode)));
      await tester.showKeyboard(_editable);
      tester.testTextInput.enterText(_manyLines);
      await tester.pumpAndSettle();
      final height = _boxHeight(tester);
      for (final key in [
        LogicalKeyboardKey.arrowDown,
        LogicalKeyboardKey.arrowUp,
        LogicalKeyboardKey.pageDown,
        LogicalKeyboardKey.pageUp,
        LogicalKeyboardKey.end,
        LogicalKeyboardKey.home,
      ]) {
        await tester.sendKeyEvent(key);
        await tester.pump();
      }
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pump();
      expect(focusNode.hasFocus, isTrue);
      expect(_boxHeight(tester), height);
    });

    testWidgets('keyboard: Enter inserts a line break and keeps focus', (
      tester,
    ) async {
      final controller = TextEditingController();
      final focusNode = FocusNode();
      addTearDown(controller.dispose);
      addTearDown(focusNode.dispose);
      final changes = <String>[];
      await tester.pumpWidget(
        _keyboardHost(
          _area(
            controller: controller,
            focusNode: focusNode,
            onChanged: changes.add,
          ),
        ),
      );
      await tester.showKeyboard(_editable);
      final editable = tester.widget<EditableText>(_editable);
      expect(editable.keyboardType, TextInputType.multiline);
      expect(editable.textInputAction, TextInputAction.newline);
      expect(editable.maxLines, isNull);

      tester.testTextInput.enterText('one\ntwo');
      await tester.testTextInput.receiveAction(TextInputAction.newline);
      await tester.pump();
      expect(controller.text, 'one\ntwo');
      expect(changes, ['one\ntwo']);
      expect(focusNode.hasFocus, isTrue);
    });

    testWidgets('keyboard: a real Enter key press keeps focus, changes no '
        'height, and the line break the platform adds lands in the text', (
      tester,
    ) async {
      final controller = TextEditingController(text: 'one');
      final focusNode = FocusNode();
      addTearDown(controller.dispose);
      addTearDown(focusNode.dispose);
      final changes = <String>[];
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      await tester.pumpWidget(
        _keyboardHost(
          _area(
            controller: controller,
            focusNode: focusNode,
            onChanged: changes.add,
          ),
        ),
      );
      await tester.showKeyboard(_editable);
      controller.selection = const TextSelection.collapsed(offset: 3);
      final height = _boxHeight(tester);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(focusNode.hasFocus, isTrue);
      expect(controller.text, 'one');
      expect(_boxHeight(tester), height);

      // The platform's text input turns the key into the line break.
      tester.testTextInput.updateEditingValue(
        const TextEditingValue(
          text: 'one\n',
          selection: TextSelection.collapsed(offset: 4),
        ),
      );
      await tester.pump();
      expect(controller.text, 'one\n');
      expect(changes, ['one\n']);
      expect(focusNode.hasFocus, isTrue);
    });

    testWidgets('placeholder: with no label it is the hint the field reads '
        'while it shows', (tester) async {
      final handle = tester.ensureSemantics();
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _host(_area(controller: controller, label: null)),
      );
      expect(
        tester.getSemantics(_editable),
        isSemantics(hint: _placeholder, isTextField: true, isMultiline: true),
      );
      controller.text = 'Typed';
      await tester.pump();
      expect(
        tester.getSemantics(_editable),
        isSemantics(value: 'Typed', isTextField: true, isMultiline: true),
      );
      handle.dispose();
    });

    testWidgets('placeholder: the label stays the name beside the placeholder '
        'hint', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_area()));
      expect(
        tester.getSemantics(_editable),
        isSemantics(
          label: _label,
          hint: _placeholder,
          isTextField: true,
          isMultiline: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('resize: under a half scale ancestor the corner stays under '
        'the pointer', (tester) async {
      await tester.pumpWidget(
        _host(
          Align(
            alignment: Alignment.topLeft,
            child: Transform.scale(
              scale: 0.5,
              alignment: Alignment.topLeft,
              child: _area(),
            ),
          ),
        ),
      );
      final start = tester.getCenter(_corner);
      final gesture = await tester.startGesture(start);
      await gesture.moveBy(const Offset(0, 30));
      await tester.pump();
      expect(_boxHeight(tester), closeTo(156, 0.5));
      expect(
        tester.getRect(_corner).contains(start + const Offset(0, 30)),
        isTrue,
      );
      await gesture.up();
    });

    testWidgets('placeholder: it shows while the text is empty and goes once '
        'the user types', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(_host(_area(controller: controller)));
      expect(find.text(_placeholder), findsOneWidget);
      await tester.showKeyboard(_editable);
      tester.testTextInput.enterText('Hi');
      await tester.pump();
      expect(find.text(_placeholder), findsNothing);
      controller.clear();
      await tester.pump();
      expect(find.text(_placeholder), findsOneWidget);
    });

    testWidgets('controller: text set through a controller shows in the field, '
        'a swapped controller takes over, and none keeps its text', (
      tester,
    ) async {
      final first = TextEditingController(text: 'first');
      final second = TextEditingController(text: 'second');
      addTearDown(first.dispose);
      addTearDown(second.dispose);
      await tester.pumpWidget(_host(_area(controller: first)));
      expect(find.text('first'), findsOneWidget);
      await tester.pumpWidget(_host(_area(controller: second)));
      expect(find.text('first'), findsNothing);
      expect(find.text('second'), findsOneWidget);
      await tester.pumpWidget(_host(_area()));
      expect(find.text('second'), findsOneWidget);
    });

    testWidgets('focus node: a focus node from the app drives the field', (
      tester,
    ) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(_host(_area(focusNode: focusNode)));
      focusNode.requestFocus();
      await tester.pump();
      expect(tester.widget<EditableText>(_editable).focusNode, focusNode);
      expect(focusNode.hasFocus, isTrue);
    });

    testWidgets('frame: label, helper, and the most severe status text pass '
        'through', (tester) async {
      await tester.pumpWidget(_host(_area(helper: _helper)));
      expect(find.text(_label), findsOneWidget);
      expect(find.text(_helper), findsOneWidget);
      await tester.pumpWidget(
        _host(_area(helper: _helper, warning: _warning, error: _error)),
      );
      expect(find.text(_helper), findsNothing);
      expect(find.text(_warning), findsNothing);
      expect(find.text(_error), findsOneWidget);
    });

    testWidgets('frame: the style changes the fill', (tester) async {
      await tester.pumpWidget(_host(_area()));
      final outline = _fill(tester);
      await tester.pumpWidget(_host(_area(style: StratumFieldStyle.shaded)));
      await tester.pumpAndSettle();
      expect(_fill(tester), isNot(isSameColorAs(outline)));
    });

    for (final (where, offset) in [
      ('the text', const Offset(100, 40)),
      ('the padding', const Offset(4, 4)),
    ]) {
      testWidgets('focus: a tap on $where focuses the field, paints the ring '
          'and opens a multiline input', (tester) async {
        final focusNode = FocusNode();
        addTearDown(focusNode.dispose);
        await tester.pumpWidget(_host(_area(focusNode: focusNode)));
        await tester.pumpAndSettle();
        final idle = _ringColor(tester);
        await tester.tapAt(tester.getTopLeft(_box) + offset);
        await tester.pumpAndSettle();
        expect(focusNode.hasFocus, isTrue);
        expect(_ringColor(tester), isNot(isSameColorAs(idle)));
        final inputType =
            tester.testTextInput.setClientArgs!['inputType']!
                as Map<String, Object?>;
        expect(inputType['name'], 'TextInputType.multiline');
        expect(
          tester.testTextInput.setClientArgs!['inputAction'],
          'TextInputAction.newline',
        );
      });
    }

    testWidgets('disabled: the whole field fades once at the theme disabled '
        'opacity', (tester) async {
      Widget field(TextEditingController controller, StratumFieldStyle style) =>
          _host(
            _area(
              controller: controller,
              helper: _helper,
              style: style,
              disabled: true,
            ),
          );
      final controller = TextEditingController(text: 'typed');
      addTearDown(controller.dispose);
      final empty = TextEditingController();
      addTearDown(empty.dispose);
      final colors = fakeTheme.color;
      final off = fakeTheme.opacity.disabled;

      for (final (style, fill) in [
        (StratumFieldStyle.outline, colors.background.control.inputOutlined),
        (StratumFieldStyle.shaded, colors.background.control.inputShaded),
      ]) {
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpWidget(field(controller, style));
        final fadedLayers = find.ancestor(
          of: _box.first,
          matching: find.byWidgetPredicate(
            (widget) =>
                (widget is Opacity && widget.opacity < 1) ||
                (widget is AnimatedOpacity && widget.opacity < 1),
          ),
        );
        expect(fadedLayers, findsOneWidget);
        expect(
          find.descendant(
            of: find.descendant(
              of: _subject,
              matching: find.byType(StratumDisabled),
            ),
            matching: fadedLayers,
          ),
          findsOneWidget,
        );
        expect(tester.widget<AnimatedOpacity>(fadedLayers).opacity, off);
        for (final part in [
          _box.first,
          find.text(_label),
          find.text(_helper),
          _glyph,
        ]) {
          expect(_opacityAbove(tester, part), moreOrLessEquals(off));
        }
        expect(_fill(tester), isSameColorAs(fill));
        final editable = tester.widget<EditableText>(_editable);
        expect(editable.style.color, colors.text.defaults.primary);
        expect(editable.cursorColor, colors.text.defaults.primary);

        await tester.pumpWidget(field(empty, style));
        expect(
          tester.widget<Text>(find.text(_placeholder)).style!.color,
          colors.text.defaults.secondary,
        );
      }
    });

    for (final (platform, scale) in [
      (TargetPlatform.android, 1.0),
      (TargetPlatform.iOS, 1.0),
      (TargetPlatform.macOS, 1.0),
      (TargetPlatform.android, 2.0),
    ]) {
      testWidgets('caret: on ${platform.name} at scale $scale its top sits a '
          'twelfth of the line above centered, 9 points below the box top at '
          'scale 1', (tester) async {
        debugDefaultTargetPlatformOverride = platform;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        await tester.pumpWidget(
          _host(
            MediaQuery(
              data: MediaQueryData(textScaler: TextScaler.linear(scale)),
              child: _area(label: null),
            ),
          ),
        );
        final editable = tester
            .state<EditableTextState>(_editable)
            .renderEditable;
        final caret = editable.getLocalRectForCaret(
          const TextPosition(offset: 0),
        );
        final top =
            editable.localToGlobal(caret.topLeft).dy -
            tester.getTopLeft(_box.first).dy;
        final line = editable.preferredLineHeight;

        expect(caret.height, closeTo(18 * scale, 0.01));
        expect(top, closeTo(8 + (line - caret.height) / 2 - line / 12, 0.6));
        if (scale == 1) expect(top, closeTo(9, 0.6));
      });
    }

    // Points inside each bar of the design's 8 point glyph, and points just
    // past each bar's end, where a round stroke cap would reach.
    const longBar = Offset(4, 4);
    const shortBar = Offset(6.04, 6.04);
    const pastEnds = [
      Offset(7.95, 0.3),
      Offset(0.3, 7.95),
      Offset(7.8, 4.6),
      Offset(4.6, 7.8),
    ];

    testWidgets('resize glyph: it fills two bars of the design and paints '
        'nothing past their ends', (tester) async {
      await tester.pumpWidget(_host(_area()));

      expect(
        tester.renderObject(_glyph),
        paints
          ..path(includes: [longBar], excludes: [shortBar, ...pastEnds])
          ..path(includes: [shortBar], excludes: [longBar, ...pastEnds]),
      );
    });

    testWidgets('resize glyph: it scales with the size it is given', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_area()));
      final painter = tester.widget<CustomPaint>(_glyph).painter!;

      void paintAt16(PaintingContext context, Offset offset) =>
          painter.paint(context.canvas, const Size.square(16));

      expect(
        paintAt16,
        paints
          ..path(
            includes: [longBar * 2],
            excludes: [shortBar * 2, for (final p in pastEnds) p * 2],
          )
          ..path(
            includes: [shortBar * 2],
            excludes: [longBar * 2, for (final p in pastEnds) p * 2],
          ),
      );
    });

    testWidgets('disabled under a fading ancestor: the text takes the one '
        'fade and no tertiary ink', (tester) async {
      await tester.pumpWidget(
        _host(
          StratumDisabled(
            disabled: true,
            child: _area(controller: TextEditingController(text: 'typed')),
          ),
        ),
      );

      expect(
        tester.widget<EditableText>(_editable).style.color,
        isNot(fakeTheme.color.text.defaults.tertiary),
      );
      expect(_opacityAbove(tester, _editable), fakeTheme.opacity.disabled);
    });

    testWidgets('disabled: a scroll of the text shows no scrollbar thumb, '
        'which an enabled area shows', (tester) async {
      Future<RRect?> thumbAfterScroll({required bool disabled}) async {
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpWidget(
          _host(
            ScrollConfiguration(
              behavior: const MaterialScrollBehavior(),
              child: Theme(
                data: ThemeData(platform: TargetPlatform.macOS),
                child: _area(
                  controller: TextEditingController(text: _manyLines),
                  disabled: disabled,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        tester
            .widget<EditableText>(_editable)
            .scrollController!
            .animateTo(
              40,
              duration: const Duration(milliseconds: 200),
              curve: Curves.linear,
            );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        return _shownThumb(tester);
      }

      expect(await thumbAfterScroll(disabled: false), isNotNull);
      expect(await thumbAfterScroll(disabled: true), isNull);
    });

    for (final (name, appWide, arrows) in const [
      (
        'the Windows look',
        StratumScrollbarStyle(look: StratumScrollbarLook.windows),
        2,
      ),
      (
        'the macOS look',
        StratumScrollbarStyle(look: StratumScrollbarLook.macOs),
        0,
      ),
      (
        'a track color',
        StratumScrollbarStyle(trackColor: Color(0xFF654321)),
        0,
      ),
    ]) {
      testWidgets('disabled: an app-wide $name paints no scrollbar part, '
          'which an enabled area paints', (tester) async {
        Future<void> pumpArea({required bool disabled}) async {
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pumpWidget(
            _host(
              StratumComponentDefaults(
                styles: const {},
                parts: {
                  StratumScrollbar: appWide.merge(
                    const StratumScrollbarStyle(
                      visibility: StratumScrollbarVisibility.always,
                    ),
                  ),
                },
                child: _area(
                  controller: TextEditingController(text: _manyLines),
                  disabled: disabled,
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
        }

        await pumpArea(disabled: false);
        expect(_barInk(tester), isNotEmpty);
        expect(windowsArrowPainters, findsNWidgets(arrows));

        await pumpArea(disabled: true);
        expect(_barInk(tester), isEmpty);
        expect(windowsArrowPainters, findsNothing);
      });
    }

    testWidgets('disabled: a tap on the box does not focus the field', (
      tester,
    ) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(
        _host(_area(focusNode: focusNode, disabled: true)),
      );
      await tester.tapAt(tester.getCenter(_box));
      await tester.pump();
      expect(focusNode.hasFocus, isFalse);
    });

    testWidgets('disabled: Tab skips the field and the corner takes no drag', (
      tester,
    ) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(
        _keyboardHost(_area(focusNode: focusNode, disabled: true)),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(focusNode.hasFocus, isFalse);
      await tester.drag(_corner, const Offset(0, 60), warnIfMissed: false);
      await tester.pump();
      expect(_boxHeight(tester), 96);
    });

    testWidgets('layout: a parent with less height than the floor keeps the '
        'floor and raises no error', (tester) async {
      await tester.pumpWidget(
        _host(SizedBox(width: 300, height: 60, child: _area(helper: _helper))),
      );
      expect(_boxHeight(tester), 96);
      expect(tester.takeException(), isNull);
    });

    testWidgets('layout: the field is 280 wide unless a width is set', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_area()));
      expect(tester.getSize(_box).width, 280);
      await tester.pumpWidget(_host(_area(customWidth: 200)));
      expect(tester.getSize(_box).width, 200);
    });
  });

  group('StratumTextArea accessibility gate', () {
    testWidgets('contrast and labels: the filled text and the field label '
        'pass', (tester) async {
      final handle = tester.ensureSemantics();
      final controller = TextEditingController(text: 'Some words');
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _pageHost(_area(controller: controller, helper: _helper)),
      );
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('keyboard and focus: Tab reaches the field with a ring and Tab '
        'again leaves it', (tester) async {
      final focusNode = FocusNode();
      final other = FocusNode();
      addTearDown(focusNode.dispose);
      addTearDown(other.dispose);
      await tester.pumpWidget(
        _keyboardHost(
          ColumnLayout(
            mainAxisSize: MainAxisSize.min,
            children: [
              _area(focusNode: focusNode),
              Focus(
                focusNode: other,
                child: const SizedBox(width: 20, height: 20),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      final idle = _ringColor(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(focusNode.hasFocus, isTrue);
      expect(_ringColor(tester), isNot(isSameColorAs(idle)));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(focusNode.hasFocus, isFalse);
      expect(other.hasFocus, isTrue);
    });

    for (final (source, app, platform) in [
      ('no', false, false),
      ('app', true, false),
      ('platform', false, true),
    ]) {
      testWidgets('reduced motion: with $source reduced motion one frame after '
          'a corner drag the box already has the dragged height', (
        tester,
      ) async {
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
            child: _host(_area()),
          ),
        );
        await tester.drag(_corner, const Offset(0, 50));
        await tester.pump();
        expect(_boxHeight(tester), closeTo(146, 0.5));
      });
    }

    testWidgets('text scale: twice the text size shows no overflow', (
      tester,
    ) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: _host(
            _area(
              customWidth: 220,
              label: 'A label that is long enough to wrap onto lines',
              error: 'An error message long enough to wrap onto lines',
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(_boxHeight(tester), greaterThanOrEqualTo(96));
    });

    testWidgets('target size: the field and its resize corner meet the '
        'platform sizes', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_area()));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      const minimum = Size(24, 24);
      final corner = tester.getSize(_corner);
      expect(corner.width, greaterThanOrEqualTo(minimum.width));
      expect(corner.height, greaterThanOrEqualTo(minimum.height));
      handle.dispose();
    });

    testWidgets('screen reader: a multiline text field with its label, text, '
        'and hint', (tester) async {
      final handle = tester.ensureSemantics();
      final controller = TextEditingController(text: 'Some words');
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _host(_area(controller: controller, helper: _helper)),
      );
      expect(
        tester.getSemantics(_editable),
        isSemantics(
          label: _label,
          value: 'Some words',
          hint: _helper,
          isTextField: true,
          isMultiline: true,
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel(_label)).id,
        tester.getSemantics(_editable).id,
      );
      handle.dispose();
    });

    testWidgets('screen reader: the resize corner adds no node and no action '
        'to the field', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_area()));
      final data = tester.getSemantics(_editable).getSemanticsData();
      expect(data.hasAction(SemanticsAction.scrollUp), isFalse);
      expect(data.hasAction(SemanticsAction.scrollDown), isFalse);
      expect(find.semantics.byAction(SemanticsAction.scrollDown), findsNothing);
      handle.dispose();
    });

    testWidgets('screen reader: a disabled field reads disabled', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_area(disabled: true)));
      expect(
        tester.getSemantics(_editable),
        isSemantics(
          label: _label,
          isTextField: true,
          isMultiline: true,
          hasEnabledState: true,
          isEnabled: false,
        ),
      );
      handle.dispose();
    });

    testWidgets('screen reader: a status message is the hint the field reads', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_area(helper: _helper, error: _error)));
      expect(
        tester.getSemantics(_editable),
        isSemantics(
          label: _label,
          hint: '$_error\n$_placeholder',
          isTextField: true,
          isMultiline: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('contrast in every theme: the typed text reaches 4.5:1 and the '
        'placeholder does in every theme but the light one, which keeps its '
        'pinned shortfall', (tester) async {
      final themes = [
        ('light', defaultThemeSet.light),
        ('dark', defaultThemeSet.dark!),
        ('highContrastLight', defaultThemeSet.highContrastLight!),
        ('highContrastDark', defaultThemeSet.highContrastDark!),
      ];
      final low = <String>[];
      for (final (name, theme) in themes) {
        final page = theme.color.background.defaults.normal;
        Widget host(Widget child) => name.startsWith('highContrast')
            ? _highContrastHost(
                ColoredBox(color: page, child: child),
                dark: name.endsWith('Dark'),
              )
            : _pageHost(child, theme: theme);
        await tester.pumpWidget(
          host(KeyedSubtree(key: ValueKey(name), child: _area())),
        );
        await tester.pumpAndSettle();
        final placeholder = _contrast(_inkOf(tester, _placeholder), page);
        if (placeholder < 4.5) {
          low.add('$name: placeholder ${placeholder.toStringAsFixed(2)}:1');
        }
        final controller = TextEditingController(text: 'Typed words');
        addTearDown(controller.dispose);
        await tester.pumpWidget(host(_area(controller: controller)));
        await tester.pumpAndSettle();
        final typed = tester.widget<EditableText>(_editable).style.color!;
        final ratio = _contrast(typed, page);
        if (ratio < 4.5) {
          low.add('$name: typed ${ratio.toStringAsFixed(2)}:1');
        }
      }
      // The light placeholder takes Figma's `text.default.secondary`, which
      // the theme keeps as drawn: 3.98:1 on the light page. Nothing else may
      // fall short, high contrast included.
      expect(low, ['light: placeholder 3.98:1']);
    });

    testWidgets('color-only meaning: each status shows a glyph and its text '
        'under high contrast', (tester) async {
      for (final (text, glyph, error, warning, success) in [
        (_error, '⚠', _error, null, null),
        (_warning, '⚠', null, _warning, null),
        (_success, '✓', null, null, _success),
      ]) {
        await tester.pumpWidget(
          _highContrastHost(
            _area(error: error, warning: warning, success: success),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text(glyph), findsOneWidget);
        expect(find.text(text), findsOneWidget);
      }
    });

    testWidgets('pointer and drag: text taller than the box stays reachable '
        'without the corner drag', (tester) async {
      final controller = TextEditingController(text: _manyLines);
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _host(_area(controller: controller, isResizable: false)),
      );
      await tester.showKeyboard(_editable);
      tester.testTextInput.enterText(_manyLines);
      await tester.pumpAndSettle();
      expect(_corner, findsNothing);
      expect(_scrollOffset(tester), greaterThan(0));
    });

    testWidgets('theme look: the fill follows the theme with no custom style', (
      tester,
    ) async {
      await tester.pumpWidget(_pageHost(_area(), theme: defaultThemeSet.light));
      await tester.pumpAndSettle();
      final light = _fill(tester);
      await tester.pumpWidget(_pageHost(_area(), theme: defaultThemeSet.dark));
      await tester.pumpAndSettle();
      expect(_fill(tester), isNot(isSameColorAs(light)));
    });
  });

  group('StratumTextArea pointer', () {
    testWidgets('text cursor: the whole box shows it, the corner its resize '
        'cursor', (tester) async {
      await tester.pumpWidget(_host(_area(label: null)));
      final box = tester.getRect(_box.first);
      for (final at in [
        box.topLeft + const Offset(3, 3),
        Offset(box.left + 3, box.center.dy),
        Offset(box.center.dx, box.top + 3),
      ]) {
        expect(await cursorAt(tester, at), SystemMouseCursors.text);
      }
      expect(
        await cursorAt(tester, tester.getCenter(_corner)),
        SystemMouseCursors.resizeUpDown,
      );
    });

    testWidgets('mouse cursor: the bar strip shows the arrow while the text '
        'shows the text cursor', (tester) async {
      await tester.pumpWidget(
        _host(withCursorSentinel(_area(isResizable: false))),
      );
      await tester.showKeyboard(_editable);
      tester.testTextInput.enterText(_manyLines);
      await tester.pumpAndSettle();
      final box = tester.getRect(_box);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      MouseCursor cursorNow() =>
          RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1)!;

      await mouse.moveTo(Offset(box.right - 4, box.top + 40));
      await tester.pumpAndSettle();
      expect(_shownThumb(tester), isNotNull);
      expect(cursorNow(), SystemMouseCursors.basic);

      await mouse.moveTo(Offset(box.left + 20, box.top + 40));
      await tester.pumpAndSettle();
      expect(cursorNow(), SystemMouseCursors.text);
    });

    for (final look in StratumScrollbarLook.values) {
      testWidgets(
        'mouse cursor: where the ${look.name} bar was, a disabled '
        'box shows the forbidden cursor and a press or a drag moves nothing',
        (tester) async {
          final controller = TextEditingController(text: _manyLines);
          addTearDown(controller.dispose);
          Widget host({required bool disabled}) => withCursorSentinel(
            _host(
              StratumComponentDefaults(
                styles: const {},
                parts: {
                  StratumScrollbar: StratumScrollbarStyle(
                    look: look,
                    visibility: StratumScrollbarVisibility.always,
                  ),
                },
                child: _area(
                  controller: controller,
                  isResizable: false,
                  disabled: disabled,
                ),
              ),
            ),
          );
          ScrollPosition position() =>
              tester.widget<EditableText>(_editable).scrollController!.position;
          Future<void> press(Offset at, {Offset by = Offset.zero}) async {
            final mouse = await tester.startGesture(
              at,
              kind: PointerDeviceKind.mouse,
            );
            await tester.pump(const Duration(milliseconds: 200));
            // The first move passes the drag slop; the second one drags.
            await mouse.moveBy(by);
            await mouse.moveBy(by);
            await mouse.up();
            await mouse.removePointer();
            await tester.pumpAndSettle();
          }

          await tester.pumpWidget(host(disabled: false));
          await tester.pumpAndSettle();
          final bar = tester.getRect(find.byType(StratumScrollbar));
          final metrics = StratumScrollbarMetrics.of(look);
          final x = bar.right - metrics.barThickness / 2;
          final end = metrics.mainPadding + metrics.buttonLength;
          final thumb = Offset(x, bar.top + end + 4);
          // The track is as long as the viewport, which the box outruns.
          final bottom = bar.top + position().viewportDimension;
          final strip = [
            thumb,
            Offset(x, bottom - end - 2),
            if (metrics.buttonLength > 0) ...[
              Offset(x, bar.top + metrics.buttonLength / 2),
              Offset(x, bottom - metrics.buttonLength / 2),
            ],
          ];
          for (final at in strip) {
            expect(await cursorAt(tester, at), SystemMouseCursors.basic);
          }
          await press(thumb, by: const Offset(0, 20));
          expect(position().pixels, greaterThan(0));
          position().jumpTo(0);

          await tester.pumpWidget(host(disabled: true));
          await tester.pumpAndSettle();
          final selection = controller.selection;
          for (final at in strip) {
            expect(await cursorAt(tester, at), SystemMouseCursors.forbidden);
            await press(at);
          }
          await press(thumb, by: const Offset(0, 20));

          expect(position().pixels, 0);
          expect(controller.selection, selection);
        },
      );
    }

    for (final (look, platform) in const [
      (StratumScrollbarLook.macOs, TargetPlatform.macOS),
      (StratumScrollbarLook.windows, TargetPlatform.windows),
    ]) {
      testWidgets(
        'pointer and drag: a mouse on the ${look.name} bar of a focused box '
        'scrolls and keeps focus, selection, and value',
        (tester) async {
          final controller = TextEditingController(text: _manyLines);
          final focusNode = FocusNode();
          addTearDown(controller.dispose);
          addTearDown(focusNode.dispose);
          await tester.pumpWidget(
            TapRegionSurface(
              child: ColoredBox(
                color: const Color(0x00000000),
                child: _host(
                  StratumComponentDefaults(
                    styles: const {},
                    parts: {
                      StratumScrollbar: StratumScrollbarStyle(
                        look: look,
                        visibility: StratumScrollbarVisibility.always,
                      ),
                    },
                    child: _area(
                      controller: controller,
                      focusNode: focusNode,
                      isResizable: false,
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.showKeyboard(_editable);
          const selection = TextSelection(baseOffset: 0, extentOffset: 4);
          controller.selection = selection;
          await tester.pumpAndSettle();
          ScrollPosition position() =>
              tester.widget<EditableText>(_editable).scrollController!.position;
          Future<void> press(Offset at, {Offset by = Offset.zero}) async {
            position().jumpTo(0);
            await tester.pumpAndSettle();
            final mouse = await tester.startGesture(
              at,
              kind: PointerDeviceKind.mouse,
            );
            await tester.pump(const Duration(milliseconds: 200));
            // The first move passes the drag slop; the second one drags.
            await mouse.moveBy(by);
            await mouse.moveBy(by);
            await mouse.up();
            await mouse.removePointer();
            await tester.pumpAndSettle();

            expect(focusNode.hasFocus, isTrue);
            expect(controller.selection, selection);
            expect(controller.text, _manyLines);
            expect(position().pixels, greaterThan(0));
          }

          final bar = tester.getRect(find.byType(StratumScrollbar));
          final metrics = StratumScrollbarMetrics.of(look);
          final x = bar.right - metrics.barThickness / 2;
          final end = metrics.mainPadding + metrics.buttonLength;
          // The track is as long as the viewport, which the box outruns.
          final bottom = bar.top + position().viewportDimension;

          await press(Offset(x, bottom - end - 2));
          await press(Offset(x, bar.top + end + 4), by: const Offset(0, 20));
          if (metrics.buttonLength > 0) {
            await press(Offset(x, bottom - metrics.buttonLength / 2));
          }

          await tester.tapAt(const Offset(1, 1), kind: PointerDeviceKind.mouse);
          await tester.pumpAndSettle();
          expect(focusNode.hasFocus, isFalse);
        },
        variant: TargetPlatformVariant.only(platform),
      );
    }

    testWidgets('pointer and drag: a mouse on the resize corner of a focused '
        'box keeps focus and selection, a press outside drops focus', (
      tester,
    ) async {
      final controller = TextEditingController(text: _manyLines);
      final focusNode = FocusNode();
      addTearDown(controller.dispose);
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(
        TapRegionSurface(
          child: ColoredBox(
            color: const Color(0x00000000),
            child: _host(_area(controller: controller, focusNode: focusNode)),
          ),
        ),
      );
      await tester.showKeyboard(_editable);
      const selection = TextSelection(baseOffset: 0, extentOffset: 4);
      controller.selection = selection;
      await tester.pumpAndSettle();
      final height = _boxHeight(tester);

      await tester.tap(_corner, kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();
      expect(focusNode.hasFocus, isTrue);
      expect(controller.selection, selection);

      await tester.drag(
        _corner,
        const Offset(0, 40),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();
      expect(_boxHeight(tester), greaterThan(height));
      expect(focusNode.hasFocus, isTrue);
      expect(controller.selection, selection);

      await tester.tapAt(const Offset(1, 1), kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();
      expect(focusNode.hasFocus, isFalse);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    for (final wasClicked in [false, true]) {
      testWidgets('a right click at the caret of a box focused by code '
          '${wasClicked ? 'after a click and a blur ' : ''}opens the selection '
          'menu', (tester) async {
        final controller = TextEditingController(text: 'alpha beta')
          ..selection = const TextSelection.collapsed(offset: 0);
        final focusNode = FocusNode();
        addTearDown(controller.dispose);
        addTearDown(focusNode.dispose);
        await tester.pumpWidget(
          Localizations(
            locale: const Locale('en'),
            delegates: const [
              DefaultWidgetsLocalizations.delegate,
              DefaultMaterialLocalizations.delegate,
              DefaultCupertinoLocalizations.delegate,
            ],
            child: _host(
              _area(label: null, controller: controller, focusNode: focusNode),
            ),
          ),
        );
        if (wasClicked) {
          // In the text, then at its start.
          for (final x in [40.0, 1.0]) {
            await tester.tapAt(
              tester.getRect(_editable).topLeft + Offset(x, 12),
              kind: PointerDeviceKind.mouse,
            );
            await tester.pump(kDoubleTapTimeout);
          }
          await tester.pumpAndSettle();
          focusNode.unfocus();
          await tester.pumpAndSettle();
        }
        focusNode.requestFocus();
        await tester.pumpAndSettle();

        await tester.tapAt(
          Offset(
            tester.getRect(_box.first).left + 3,
            tester.getRect(_editable).top + 12,
          ),
          kind: PointerDeviceKind.mouse,
          buttons: kSecondaryButton,
        );
        await tester.pumpAndSettle();

        final overlay = tester
            .state<EditableTextState>(_editable)
            .selectionOverlay;
        expect(overlay?.toolbarIsVisible, isTrue);
        expect(controller.selection, const TextSelection.collapsed(offset: 0));
      }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
    }

    testWidgets('pointer and drag: a mouse on the resize corner of an '
        'unfocused box resizes it and takes no focus', (tester) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(_host(_area(focusNode: focusNode)));
      final height = _boxHeight(tester);

      await tester.tap(_corner, kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();
      expect(focusNode.hasFocus, isFalse);

      await tester.drag(
        _corner,
        const Offset(0, 40),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();
      expect(_boxHeight(tester), greaterThan(height));
      expect(focusNode.hasFocus, isFalse);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets('click in the box padding focuses the field', (tester) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(_host(_area(label: null, focusNode: focusNode)));
      final box = tester.getRect(_box.first);
      await tester.tapAt(box.topLeft + const Offset(3, 3));
      await tester.pump();
      expect(focusNode.hasFocus, isTrue);
    });

    testWidgets('mouse cursor: a disabled box shows the forbidden cursor, its '
        'resize corner included', (tester) async {
      await tester.pumpWidget(
        _host(withCursorSentinel(_area(label: null, disabled: true))),
      );
      final box = tester.getRect(_box.first);
      for (final at in [
        box.topLeft + const Offset(3, 3),
        box.center,
        tester.getCenter(_corner),
      ]) {
        expect(await cursorAt(tester, at), SystemMouseCursors.forbidden);
      }
    });

    testWidgets(
      'selection: a long press on a filled field draws the selection handles',
      (tester) async {
        final controller = TextEditingController(text: 'hello world');
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          Localizations(
            locale: const Locale('en'),
            delegates: const [
              DefaultWidgetsLocalizations.delegate,
              DefaultMaterialLocalizations.delegate,
              DefaultCupertinoLocalizations.delegate,
            ],
            child: _host(_area(controller: controller)),
          ),
        );
        await tester.longPress(_editable);
        await tester.pumpAndSettle();
        final overlay = tester
            .state<EditableTextState>(_editable)
            .selectionOverlay;
        expect(overlay?.handlesAreVisible, isTrue);
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.android,
        TargetPlatform.iOS,
      }),
    );

    group('selection:', () {
      const touch = TargetPlatformVariant({
        TargetPlatform.android,
        TargetPlatform.iOS,
      });

      Widget localized(Widget child) => Localizations(
        locale: const Locale('en'),
        delegates: const [
          DefaultWidgetsLocalizations.delegate,
          DefaultMaterialLocalizations.delegate,
          DefaultCupertinoLocalizations.delegate,
        ],
        child: _keyboardHost(child),
      );

      Future<void> pumpArea(WidgetTester tester) async {
        final controller = TextEditingController(text: 'hello world');
        addTearDown(controller.dispose);
        await tester.pumpWidget(localized(_area(controller: controller)));
      }

      bool handlesShown(WidgetTester tester) =>
          tester
              .state<EditableTextState>(_editable)
              .selectionOverlay
              ?.handlesAreVisible ??
          false;

      testWidgets('selection: a tap on filled text draws the handles', (
        tester,
      ) async {
        await pumpArea(tester);
        await tester.tap(_editable);
        await tester.pumpAndSettle();
        expect(handlesShown(tester), isTrue);
      }, variant: touch);

      testWidgets('selection: a focus gain by Tab on filled text draws no '
          'handles', (tester) async {
        await pumpArea(tester);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        expect(
          tester.widget<EditableText>(_editable).focusNode.hasFocus,
          isTrue,
        );
        expect(
          tester.widget<EditableText>(_editable).showSelectionHandles,
          isFalse,
        );
      }, variant: touch);

      testWidgets('selection: a keyboard selection after a long press hides '
          'the handles', (tester) async {
        await pumpArea(tester);
        await tester.longPress(_editable);
        await tester.pumpAndSettle();
        expect(handlesShown(tester), isTrue);
        await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
        await tester.pumpAndSettle();
        expect(handlesShown(tester), isFalse);
      }, variant: touch);

      testWidgets('selection: a mouse drag selection draws no handles', (
        tester,
      ) async {
        await pumpArea(tester);
        final start = tester.getTopLeft(_editable) + const Offset(2, 8);
        final gesture = await tester.startGesture(
          start,
          kind: PointerDeviceKind.mouse,
        );
        await tester.pump();
        await gesture.moveBy(const Offset(40, 0));
        await tester.pump();
        await gesture.up();
        await tester.pumpAndSettle();
        expect(
          tester.state<EditableTextState>(_editable).selectionOverlay,
          isNotNull,
        );
        expect(
          tester
              .widget<EditableText>(_editable)
              .controller
              .selection
              .isCollapsed,
          isFalse,
        );
        expect(handlesShown(tester), isFalse);
      }, variant: touch);

      testWidgets('selection: an area that turns disabled after a long press '
          'draws no handles', (tester) async {
        final controller = TextEditingController(text: 'hello world');
        addTearDown(controller.dispose);
        Widget area({required bool disabled}) =>
            localized(_area(controller: controller, disabled: disabled));
        await tester.pumpWidget(area(disabled: false));
        await tester.longPress(_editable);
        await tester.pumpAndSettle();
        expect(handlesShown(tester), isTrue);
        expect(
          tester.widget<EditableText>(_editable).showSelectionHandles,
          isTrue,
        );
        await tester.pumpWidget(area(disabled: true));
        await tester.pumpAndSettle();
        expect(
          tester.widget<EditableText>(_editable).showSelectionHandles,
          isFalse,
        );
      }, variant: touch);

      testWidgets('selection: an area under an ancestor that turns disabled '
          'after a long press draws no handles', (tester) async {
        final controller = TextEditingController(text: 'hello world');
        addTearDown(controller.dispose);
        Widget area({required bool disabled}) => localized(
          StratumDisabledScope(
            disabled: disabled,
            child: _area(controller: controller),
          ),
        );
        await tester.pumpWidget(area(disabled: false));
        await tester.longPress(_editable);
        await tester.pumpAndSettle();
        expect(
          tester.widget<EditableText>(_editable).showSelectionHandles,
          isTrue,
        );
        await tester.pumpWidget(area(disabled: true));
        await tester.pumpAndSettle();
        expect(
          tester.widget<EditableText>(_editable).showSelectionHandles,
          isFalse,
        );
      }, variant: touch);
    });
  });

  group('StratumTextArea growth', () {
    /// The box height of an empty growing area that starts at [lines] lines.
    Future<double> startHeight(WidgetTester tester, int lines) async {
      await tester.pumpWidget(_host(_area(minLines: lines, maxLines: lines)));
      return _boxHeight(tester);
    }

    testWidgets('growth: a custom height is the least height of the box', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(_area(customHeight: 96, minLines: 1, maxLines: 8)),
      );
      expect(_boxHeight(tester), 96);
    });

    testWidgets('growth: the box grows past its custom height once the text '
        'needs more room', (tester) async {
      await tester.pumpWidget(
        _host(
          _area(
            controller: TextEditingController(text: _manyLines),
            customHeight: 96,
            minLines: 1,
            maxLines: 8,
          ),
        ),
      );
      expect(_boxHeight(tester), greaterThan(96));
    });

    testWidgets('growth: a tap below the first line of a tall box focuses '
        'the field', (tester) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(
        _host(
          _area(
            label: null,
            focusNode: focusNode,
            customHeight: 140,
            minLines: 1,
            maxLines: 8,
          ),
        ),
      );
      final box = tester.getRect(_box.first);
      await tester.tapAt(box.bottomLeft + const Offset(20, -20));
      await tester.pump();
      expect(focusNode.hasFocus, isTrue);
    });

    testWidgets('growth: the box grows by one line height for each added '
        'line', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      final two = await startHeight(tester, 2);
      final three = await startHeight(tester, 3);
      await tester.pumpWidget(
        _host(_area(controller: controller, minLines: 2, maxLines: 6)),
      );
      expect(_boxHeight(tester), two);
      controller.text = 'a\nb\nc';
      await tester.pump();
      expect(_boxHeight(tester), three);
    });

    testWidgets('growth: the box stops at maxLines and the text scrolls '
        'inside', (tester) async {
      final five = await startHeight(tester, 5);
      await tester.pumpWidget(
        _host(
          _area(
            controller: TextEditingController(text: _manyLines),
            minLines: 2,
            maxLines: 5,
          ),
        ),
      );
      expect(_boxHeight(tester), five);
      await tester.drag(_editable, const Offset(0, -80));
      await tester.pump();
      expect(_scrollOffset(tester), greaterThan(0));
    });

    testWidgets('growth: the box shrinks back when the text shrinks', (
      tester,
    ) async {
      final controller = TextEditingController(text: 'a\nb\nc\nd\ne\nf');
      addTearDown(controller.dispose);
      final two = await startHeight(tester, 2);
      await tester.pumpWidget(
        _host(_area(controller: controller, minLines: 2, maxLines: 6)),
      );
      controller.clear();
      await tester.pump();
      expect(_boxHeight(tester), two);
    });

    testWidgets('growth: a minLines alone has no upper limit', (tester) async {
      final controller = TextEditingController(text: _manyLines);
      addTearDown(controller.dispose);
      final two = await startHeight(tester, 2);
      await tester.pumpWidget(
        _host(
          SingleChildScrollView(
            child: _area(controller: controller, minLines: 2),
          ),
        ),
      );
      expect(_boxHeight(tester), greaterThan(two * 10));
    });

    testWidgets('growth: it draws no resize corner', (tester) async {
      await tester.pumpWidget(_host(_area(minLines: 2, maxLines: 4)));
      expect(_corner, findsNothing);
    });

    testWidgets('growth: the placeholder stays on the first line of a growing '
        'box', (tester) async {
      await tester.pumpWidget(_host(_area(minLines: 3, maxLines: 5)));
      expect(find.text(_placeholder), findsOneWidget);
      final box = tester.getRect(_box.first);
      final hint = tester.getRect(find.text(_placeholder));
      expect(hint.top - box.top, lessThan(24));
    });

    testWidgets('growth: a line count below 1 or a maxLines below minLines '
        'asserts', (tester) async {
      expect(() => StratumTextArea(minLines: 0), throwsAssertionError);
      expect(() => StratumTextArea(maxLines: 0), throwsAssertionError);
      expect(
        () => StratumTextArea(minLines: 4, maxLines: 2),
        throwsAssertionError,
      );
    });

    for (final (source, app, platform) in [
      ('no', false, false),
      ('app', true, false),
      ('platform', false, true),
    ]) {
      testWidgets('reduced motion: with $source reduced motion one frame '
          'after a typed line the box already has the grown height', (
        tester,
      ) async {
        if (platform) {
          tester.platformDispatcher.accessibilityFeaturesTestValue =
              const FakeAccessibilityFeatures(reduceMotion: true);
          addTearDown(
            tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
          );
        }
        final controller = TextEditingController();
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(disableAnimations: app),
            child: _host(_area(controller: controller, minLines: 1)),
          ),
        );
        final before = _boxHeight(tester);
        controller.text = 'a\nb\nc';
        await tester.pump();
        final settled = _boxHeight(tester);
        expect(settled, greaterThan(before));
        await tester.pumpAndSettle();
        expect(_boxHeight(tester), settled);
      });
    }

    testWidgets('screen reader: a semantic label names the field with no '
        'visible label', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(_area(label: null, semanticLabel: 'Reply to Jane Cooper')),
      );
      expect(
        tester.getSemantics(_editable),
        isSemantics(
          label: 'Reply to Jane Cooper',
          hint: _placeholder,
          isTextField: true,
          isMultiline: true,
        ),
      );
      expect(find.text('Reply to Jane Cooper'), findsNothing);
      handle.dispose();
    });

    testWidgets('screen reader: the visible label stays the name when a '
        'semantic label is set too', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(_area(semanticLabel: 'Reply to Jane Cooper')),
      );
      expect(
        tester.getSemantics(_editable),
        isSemantics(
          label: _label,
          hint: _placeholder,
          isTextField: true,
          isMultiline: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('screen reader: an empty semantic label asserts', (
      tester,
    ) async {
      expect(() => StratumTextArea(semanticLabel: ''), throwsAssertionError);
    });
  });

  group('StratumTextAreaEditor text padding', () {
    Future<Offset> textOrigin(
      WidgetTester tester, {
      EdgeInsetsDirectional? textPadding,
    }) async {
      final controller = TextEditingController();
      final focusNode = FocusNode();
      addTearDown(controller.dispose);
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(
        _host(
          SizedBox(
            width: 300,
            child: StratumTextAreaEditor(
              key: const Key('editor'),
              controller: controller,
              focusNode: focusNode,
              textStyle: StratumTextStyle.paragraph.s16,
              placeholder: 'Hint',
              textPadding: textPadding,
            ),
          ),
        ),
      );
      final editor = tester.getTopLeft(find.byKey(const Key('editor')));
      final text = tester.getTopLeft(find.text('Hint'));
      final field = tester.getTopLeft(find.byType(EditableText));
      expect(field, text);
      return text - editor;
    }

    testWidgets('a text padding input sets the inset of the text and the '
        'placeholder', (tester) async {
      final origin = await textOrigin(
        tester,
        textPadding: const EdgeInsetsDirectional.fromSTEB(16, 6, 0, 16),
      );
      expect(origin, const Offset(16, 6));
    });

    testWidgets('with no text padding the text keeps the form text area inset '
        'of 12 across and 8 down', (tester) async {
      expect(await textOrigin(tester), const Offset(12, 8));
    });
  });

  group('StratumTextArea read only', () {
    testWidgets('read only: the field keeps its text, opens no text input, and '
        'stays focusable', (tester) async {
      final controller = TextEditingController(text: 'Kept text');
      final focusNode = FocusNode();
      addTearDown(controller.dispose);
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(
        _host(
          _area(controller: controller, focusNode: focusNode, readOnly: true),
        ),
      );
      await tester.tap(_editable);
      await tester.pump();
      expect(focusNode.hasFocus, isTrue);
      expect(tester.testTextInput.hasAnyClients, isFalse);
      expect(controller.text, 'Kept text');
    });

    testWidgets('read only: a screen reader reads a read-only text field', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final controller = TextEditingController(text: 'Kept text');
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _host(_area(controller: controller, readOnly: true)),
      );
      expect(
        tester.getSemantics(_editable),
        isSemantics(
          label: _label,
          value: 'Kept text',
          isTextField: true,
          isMultiline: true,
          isReadOnly: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('read only: turning it off makes the field editable again', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_area(readOnly: true)));
      await tester.tap(_editable);
      await tester.pump();
      expect(tester.testTextInput.hasAnyClients, isFalse);
      await tester.pumpWidget(_host(_area()));
      await tester.tap(_editable);
      await tester.pump();
      expect(tester.testTextInput.hasAnyClients, isTrue);
    });
  });
}
