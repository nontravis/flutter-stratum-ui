import 'package:cupertino_ui/cupertino_ui.dart'
    show DefaultCupertinoLocalizations;
import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:flutter/gestures.dart'
    show PointerDeviceKind, PointerScrollEvent;
import 'package:flutter/rendering.dart'
    show PaintingContext, RenderObject, RenderParagraph, RenderProxyBox;
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart'
    show StratumDisabled, StratumDisabledScope;
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_setup.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shown_shortcuts.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_shortcut_hint_visibility.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_shortcut_override.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_look.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_visibility.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_shortcut_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_input/stratum_text_input_left_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_input/stratum_text_input_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_input/stratum_text_input_right_item.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/pressed_key_source.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/scrollbar.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut_group.dart';
import 'package:flutter_stratum_ui/src/components/form/common/clear_button.dart';
import 'package:flutter_stratum_ui/src/components/form/common/field_target.dart'
    show FieldTarget, FieldTargetHost, RenderFieldTarget, fieldTargetExtent;
import 'package:flutter_stratum_ui/src/components/form/text_input/text_input.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/text_input_item.dart';
import 'package:flutter_stratum_ui/src/themes/component_defaults.dart';
import 'package:flutter_stratum_ui/src/themes/config/animation_config.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/cursor_probe.dart'
    show cursorAt, enabledTapCursor, withCursorSentinel;
import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/focus_ring_probe.dart';
import '../../common/fakes/shortcut_keys.dart';
import '../../common/fakes/windows_arrow_finder.dart';

const _parentWidth = 360.0;

/// The space above and below the medium step's line: its 40 px box less its
/// 24 px line, halved.
const _mediumVerticalPadding = 8.0;
const _shortHeight = 40.0;
const _tallHeight = 56.0;
const _placeholder = 'name@example.com';
const _label = 'Email address';
const _helper = 'Helper words';
const _requiredMark = '\u2731';
const _lineHeight = 24.0;
const _twoLineValue = 'wrap this value twice';
const _longValue =
    'a value that is a good deal longer than the two hundred pixel box';

/// [child] in a parent [_parentWidth] px wide, under a theme and the overlay
/// an editable text asks for.
Widget _host(Widget child, {double scale = 1, StratumThemeData? theme}) =>
    themedHost(
      theme: theme,
      Overlay.wrap(
        child: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(scale)),
            child: Center(
              child: SizedBox(width: _parentWidth, child: child),
            ),
          ),
        ),
      ),
    );

/// [_host] under the default English localizations the text selection menu
/// reads its labels from.
Widget _localizedHost(Widget child) => Localizations(
  locale: const Locale('en'),
  delegates: const [
    DefaultWidgetsLocalizations.delegate,
    DefaultMaterialLocalizations.delegate,
    DefaultCupertinoLocalizations.delegate,
  ],
  child: _host(child),
);

/// How far the value can scroll sideways in the editor.
double _scrollExtent(WidgetTester tester) => tester
    .state<ScrollableState>(
      find.descendant(of: _editable, matching: find.byType(Scrollable)),
    )
    .position
    .maxScrollExtent;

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

const _primaryK = [StratumKey.primary(), StratumKey.character('K')];

final _macOS = TargetPlatformVariant.only(TargetPlatform.macOS);
final _windows = TargetPlatformVariant.only(TargetPlatform.windows);

/// A "find" shortcut of [_primaryK] that runs [onInvoked] when it is pressed.
StratumKeyboardShortcut _findShortcut({
  bool disabled = false,
  VoidCallback? onInvoked,
}) => StratumKeyboardShortcut(
  id: 'find',
  keys: _primaryK,
  disabled: disabled,
  onInvoked: onInvoked ?? () {},
);

/// [child] under a scope declaring [declared], with the caps shown as
/// [visibility] says and [overrides] set at app setup.
Widget _declared({
  required Widget child,
  StratumKeyboardShortcut? declared,
  StratumShortcutHintVisibility visibility = .always,
  Map<String, StratumShortcutOverride> overrides = const {},
}) => ShortcutSetup(
  overrides: overrides,
  hintVisibility: visibility,
  child: StratumShortcutScope(
    shortcuts: [declared ?? _findShortcut()],
    child: child,
  ),
);

Finder get _subject => find.byType(StratumTextInput);
Finder get _editable =>
    find.descendant(of: _subject, matching: find.byType(EditableText));
Finder get _box =>
    find.descendant(of: _subject, matching: find.byType(ContainerLayout)).first;

/// The semantics node the field forms, found by its label.
SemanticsNode _fieldNode(WidgetTester tester) =>
    tester.getSemantics(find.bySemanticsLabel(_label));

/// The fill the box paints this frame, the first unblurred rectangle its
/// fill layer draws.
Color _fill(WidgetTester tester) {
  late Color color;
  expect(
    tester.renderObject(
      find
          .descendant(
            of: _box,
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is DecoratedBox &&
                  widget.decoration is StyleDecoration,
            ),
          )
          .first,
    ),
    paints..something((method, arguments) {
      if (method != #drawRRect && method != #drawRect) return false;
      final paint = arguments.whereType<Paint>().single;
      if (paint.maskFilter != null) return false;
      color = paint.color;
      return true;
    }),
  );
  return color;
}

/// The border the box draws.
BoxBorder? _border(WidgetTester tester) =>
    tester.widget<ContainerLayout>(_box).style?.border;

/// [child] under the app's default Tab keys, in a focused scope so the first
/// Tab press reaches them.
Widget _keyboardHost(Widget child) => Shortcuts(
  shortcuts: WidgetsApp.defaultShortcuts,
  child: Actions(
    actions: WidgetsApp.defaultActions,
    child: FocusScope(autofocus: true, child: _host(child)),
  ),
);

/// The color of the border the box paints this frame.
Color _paintedBorder(WidgetTester tester) {
  for (final box in tester.widgetList<DecoratedBox>(
    find.descendant(of: _box, matching: find.byType(DecoratedBox)),
  )) {
    final decoration = box.decoration;
    if (decoration is BoxDecoration && decoration.border is Border) {
      return (decoration.border! as Border).top.color;
    }
  }
  throw StateError('The box paints no border.');
}

/// The alpha of the focus ring the box paints, the last `drawDRRect` under
/// the field.
double _ringAlpha(WidgetTester tester) {
  late double alpha;
  expect(
    tester.renderObject(
      find.descendant(of: _subject, matching: find.byType(DecoratedBox)).first,
    ),
    paints..everything((method, arguments) {
      if (method == #drawDRRect) {
        alpha = arguments.whereType<Paint>().single.color.a;
      }
      return true;
    }),
  );
  return alpha;
}

/// A mouse pointer placed over the box.
Future<TestGesture> _hover(WidgetTester tester) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: Offset.zero);
  addTearDown(mouse.removePointer);
  await mouse.moveTo(tester.getCenter(_editable));
  return mouse;
}

/// The color the editor paints the value in, read off the text its render
/// object lays out: a paragraph's paint calls carry no color to probe.
Color _valueColor(WidgetTester tester) => tester
    .state<EditableTextState>(_editable)
    .renderEditable
    .text!
    .style!
    .color!;

/// The color the paragraph showing [text] paints in.
Color _paintedTextColor(WidgetTester tester, String text) =>
    tester.renderObject<RenderParagraph>(find.text(text)).text.style!.color!;

Color _placeholderColor(WidgetTester tester) =>
    _paintedTextColor(tester, _placeholder);

Color _markColor(WidgetTester tester) =>
    _paintedTextColor(tester, _requiredMark);

/// The global rect the value's paint is clipped to: the clip each ancestor
/// sets on the path down to the editor, intersected; [Rect.largest] with none.
Rect _valueClip(WidgetTester tester) {
  RenderObject child = tester
      .state<EditableTextState>(_editable)
      .renderEditable;
  var clip = Rect.largest;
  for (var parent = child.parent; parent != null; parent = parent.parent) {
    final rect = parent.describeApproximatePaintClip(child);
    if (rect != null) {
      clip = clip.intersect(
        MatrixUtils.transformRect(parent.getTransformTo(null), rect),
      );
    }
    child = parent;
  }
  return clip;
}

/// The row slot the editor sits in, between the parts beside the value.
Rect _valueSlot(WidgetTester tester) => tester.getRect(
  find.ancestor(of: _editable, matching: find.byType(Padding)).first,
);

/// The box less the part of its border drawn inside it: where the value may
/// paint up to.
Rect _innerBox(WidgetTester tester) {
  final border = _border(tester)! as Border;
  return (border.dimensions as EdgeInsets).deflateRect(tester.getRect(_box));
}

/// The global right edge of the caret placed after the last character.
double _endCaretRight(WidgetTester tester) {
  final editable = tester.state<EditableTextState>(_editable).renderEditable;
  final caret = editable.getLocalRectForCaret(
    TextPosition(offset: editable.text!.toPlainText().length),
  );
  return editable.localToGlobal(caret.topRight).dx;
}

/// A field with a part beside its value, and where that part sits.
class _PartCase {
  const new(this.name, this.build, this.part, {required this.isAtEnd});

  final String name;

  /// The field around a controller it fills with the case's value.
  final StratumTextInput Function(TextEditingController controller) build;

  /// The part beside the value.
  final Finder Function() part;

  /// Whether [part] follows the value in reading order.
  final bool isAtEnd;
}

final List<_PartCase> _partCases = [
  _PartCase(
    'clear button',
    (controller) => StratumTextInput(
      customWidth: 200,
      controller: controller..text = _longValue,
      isClearable: true,
    ),
    () => find.byType(ClearButton),
    isAtEnd: true,
  ),
  _PartCase(
    'required mark',
    (controller) => StratumTextInput(
      customWidth: 200,
      controller: controller,
      isRequired: true,
    ),
    () => find.text(_requiredMark),
    isAtEnd: true,
  ),
  _PartCase(
    'spinner',
    (controller) => StratumTextInput(
      customWidth: 200,
      controller: controller..text = _longValue,
      loading: true,
    ),
    () => find.byType(StratumSpinnerIndeterminate),
    isAtEnd: true,
  ),
  _PartCase(
    'shortcut keys',
    (controller) => StratumTextInput(
      customWidth: 200,
      controller: controller,
      shortcut: _findShortcut(),
    ),
    () => find.byType(StratumShortcutGroup),
    isAtEnd: true,
  ),
  _PartCase(
    'right icon item',
    (controller) => StratumTextInput(
      customWidth: 200,
      controller: controller..text = _longValue,
      rightItem: const StratumTextInputRightItem.icon(icon: IconData(0xe002)),
    ),
    () => find.byType(TextInputItem),
    isAtEnd: true,
  ),
  _PartCase(
    'right button item',
    (controller) => StratumTextInput(
      customWidth: 200,
      controller: controller..text = _longValue,
      rightItem: StratumTextInputRightItem.button(
        label: 'Copy',
        onPressed: () {},
      ),
    ),
    () => find.byType(TextInputItem),
    isAtEnd: true,
  ),
  _PartCase(
    'right suffix',
    (controller) => StratumTextInput(
      customWidth: 200,
      controller: controller..text = _longValue,
      rightItem: const StratumTextInputRightItem.suffix('kg'),
    ),
    () => find.byType(TextInputItem),
    isAtEnd: true,
  ),
  _PartCase(
    'left icon item',
    (controller) => StratumTextInput(
      customWidth: 200,
      controller: controller..text = _longValue,
      leftItem: const StratumTextInputLeftItem.icon(icon: IconData(0xe001)),
    ),
    () => find.byType(TextInputItem),
    isAtEnd: false,
  ),
  _PartCase(
    'left prefix',
    (controller) => StratumTextInput(
      customWidth: 200,
      controller: controller..text = _longValue,
      leftItem: const StratumTextInputLeftItem.prefix('https://'),
    ),
    () => find.byType(TextInputItem),
    isAtEnd: false,
  ),
];

/// A filled field in one state, and the part its end slot shows, if any.
class _EndSlotCase {
  const new(this.name, this.field, {this.part});

  final String name;

  /// The field, given a controller that holds a long value.
  final StratumTextInput Function(TextEditingController controller) field;

  /// The part the end slot shows; null when the slot is only space.
  final Finder Function()? part;
}

final List<_EndSlotCase> _endSlotCases = [
  _EndSlotCase(
    'read only',
    (controller) => StratumTextInput(
      customWidth: 200,
      controller: controller,
      isClearable: true,
      readOnly: true,
    ),
  ),
  _EndSlotCase(
    'disabled',
    (controller) => StratumTextInput(
      customWidth: 200,
      controller: controller,
      isClearable: true,
      disabled: true,
    ),
  ),
  _EndSlotCase(
    'loading',
    (controller) => StratumTextInput(
      customWidth: 200,
      controller: controller,
      isClearable: true,
      loading: true,
    ),
    part: () => find.byType(StratumSpinnerIndeterminate),
  ),
  _EndSlotCase(
    'required and filled',
    (controller) => StratumTextInput(
      customWidth: 200,
      controller: controller,
      isRequired: true,
    ),
  ),
  _EndSlotCase(
    'not clearable',
    (controller) => StratumTextInput(customWidth: 200, controller: controller),
  ),
];

final StratumColorTextDefaultsTokens _text = fakeTheme.color.text.defaults;
final StratumColorBorderDefaultsTokens _borders =
    fakeTheme.color.border.defaults;

/// A multi-line field whose value overflows its three lines, under an app-wide
/// always-shown bar of [look] on [platform], whose app draws scrollbars.
Widget _barHost({
  required StratumScrollbarLook look,
  required TextEditingController controller,
  TargetPlatform platform = TargetPlatform.macOS,
  TextDirection textDirection = TextDirection.ltr,
  int maxLines = 3,
  bool disabled = false,
  bool clearable = true,
  ScrollBehavior behavior = const MaterialScrollBehavior(),
  double scale = 1,
  ScrollController? page,
}) => _host(
  scale: scale,
  Directionality(
    textDirection: textDirection,
    child: Theme(
      data: ThemeData(platform: platform),
      child: ScrollConfiguration(
        behavior: behavior,
        child: StratumComponentDefaults(
          styles: const {},
          parts: {
            StratumScrollbar: StratumScrollbarStyle(
              look: look,
              visibility: StratumScrollbarVisibility.always,
            ),
          },
          child: StratumDisabled(
            disabled: disabled,
            child: _inPage(
              page,
              StratumTextInput(
                controller: controller,
                maxLines: maxLines,
                isClearable: clearable,
                rightItem: const StratumTextInputRightItem.suffix('kg'),
              ),
            ),
          ),
        ),
      ),
    ),
  ),
);

/// [field] as it is, or in a 250 point high page that [page] scrolls, with
/// room to scroll above and below it.
Widget _inPage(ScrollController? page, Widget field) => page == null
    ? field
    : SizedBox(
        height: 250,
        child: SingleChildScrollView(
          controller: page,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 100),
              field,
              const SizedBox(height: 400),
            ],
          ),
        ),
      );

Finder get _barPainters => find.descendant(
  of: _subject,
  matching: find.byWidgetPredicate(
    (widget) =>
        widget is CustomPaint && widget.foregroundPainter is ScrollbarPainter,
  ),
);

/// The colors with some opacity that the field's scrollbar painter draws,
/// thumb, track, and track edge, apart from what the value paints under it.
List<Color> _barInk(WidgetTester tester) {
  final painter = tester.widget<CustomPaint>(_barPainters).foregroundPainter!;
  final size = tester.getSize(_barPainters);
  final ink = <Color>[];
  final pattern = paints
    ..something((method, arguments) {
      for (final paint in arguments.whereType<Paint>()) {
        if (paint.color.a > 0) ink.add(paint.color);
      }
      return false;
    });
  (pattern as Matcher).matches(
    (PaintingContext context, Offset offset) =>
        painter.paint(context.canvas, size),
    {},
  );
  return ink;
}

/// A scroll behavior that builds no scrollbar, so the field mounts none.
class _NoBarBehavior extends MaterialScrollBehavior {
  const new();

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;
}

/// Points on the shown bar of an unscrolled field: its thumb, its track past
/// the thumb, and in the Windows look its two arrow buttons.
({Offset thumb, Offset track, List<Offset> arrows}) _barPoints(
  WidgetTester tester,
  StratumScrollbarLook look,
) {
  final bar = tester.getRect(_barPainters);
  final metrics = StratumScrollbarMetrics.of(look);
  final x = bar.right - metrics.barThickness / 2;
  final end = metrics.mainPadding + metrics.buttonLength;
  return (
    thumb: Offset(x, bar.top + end + 4),
    track: Offset(x, bar.bottom - end - 2),
    arrows: [
      if (metrics.buttonLength > 0) ...[
        Offset(x, bar.top + metrics.buttonLength / 2),
        Offset(x, bar.bottom - metrics.buttonLength / 2),
      ],
    ],
  );
}

ScrollPosition _valuePosition(WidgetTester tester) =>
    tester.widget<EditableText>(_editable).scrollController!.position;

/// A mouse press at [at] held past the text selection deadline.
Future<void> _holdMouse(WidgetTester tester, Offset at) async {
  final mouse = await tester.startGesture(at, kind: PointerDeviceKind.mouse);
  await tester.pump(const Duration(milliseconds: 200));
  await mouse.up();
  await tester.pumpAndSettle();
}

Future<void> _dragMouse(WidgetTester tester, Offset from, Offset by) async {
  final mouse = await tester.startGesture(from, kind: PointerDeviceKind.mouse);
  await tester.pump(const Duration(milliseconds: 200));
  // The first move passes the drag slop; the second one drags.
  await mouse.moveBy(by);
  await mouse.moveBy(by);
  await tester.pump();
  await mouse.up();
  await tester.pumpAndSettle();
}

/// What a screen reader reads under the field, one line per node.
List<String> _readNodes(WidgetTester tester) {
  final read = <String>[];
  bool visit(SemanticsNode node) {
    final data = node.getSemanticsData();
    read.add(
      '${data.label}|${data.value}|${data.hint}|${data.flagsCollection}'
      '|${data.actions}',
    );
    node.visitChildren(visit);
    return true;
  }

  visit(tester.getSemantics(_subject));
  return read;
}

/// The boxes of the value's glyphs, in global coordinates.
List<Rect> _glyphBoxes(WidgetTester tester, String value) {
  final editable = tester.state<EditableTextState>(_editable).renderEditable;
  final origin = editable.localToGlobal(Offset.zero);
  return [
    for (final box in editable.getBoxesForSelection(
      TextSelection(baseOffset: 0, extentOffset: value.length),
    ))
      box.toRect().shift(origin),
  ];
}

/// The rectangles of the field's parts beside the value.
List<Rect> _besideValue(WidgetTester tester) => [
  tester.getRect(_box),
  tester.getRect(find.byType(ClearButton)),
  tester.getRect(find.byType(TextInputItem)),
];

void main() {
  test('custom height: a height under 24 px does not build', () {
    expect(() => StratumTextInput(customHeight: 20), throwsAssertionError);
  });

  group('StratumTextInput', () {
    test('a field with maxLines below 1 does not build', () {
      expect(() => StratumTextInput(maxLines: 0), throwsAssertionError);
    });

    for (final style in StratumFieldStyle.values) {
      for (final (size, height) in [
        (WidgetSize.large, 48.0),
        (WidgetSize.medium, 40.0),
        (WidgetSize.small, 32.0),
      ]) {
        testWidgets('size: ${style.name} ${size.name} draws a $height px box', (
          tester,
        ) async {
          await tester.pumpWidget(
            _host(StratumTextInput(style: style, size: size)),
          );
          expect(tester.getSize(_box).height, height);
        });
      }
    }

    testWidgets('size: a custom height sets the box height and picks the '
        'largest step that fits it', (tester) async {
      await tester.pumpWidget(_host(const StratumTextInput(customHeight: 36)));
      expect(tester.getSize(_box).height, 36);
      final smallText = StratumTextInputMetrics.of(WidgetSize.small).textStyle
          .build(tester.element(_editable));
      expect(
        tester.widget<EditableText>(_editable).style.fontSize,
        smallText.fontSize,
      );
    });

    for (final (customWidth, width) in [
      (null, _parentWidth),
      (200.0, 200.0),
      (400.0, _parentWidth),
    ]) {
      testWidgets('width: a custom width of $customWidth in a $_parentWidth px '
          'parent draws a $width px box', (tester) async {
        await tester.pumpWidget(
          _host(StratumTextInput(customWidth: customWidth)),
        );
        expect(tester.getSize(_box).width, width);
      });
    }

    testWidgets('style: outline and shaded draw a different fill and border', (
      tester,
    ) async {
      await tester.pumpWidget(_host(const StratumTextInput()));
      final outlineFill = _fill(tester);
      final outlineBorder = _border(tester);
      await tester.pumpWidget(
        _host(const StratumTextInput(style: StratumFieldStyle.shaded)),
      );
      await tester.pumpAndSettle();
      expect(_fill(tester), isNot(outlineFill));
      expect(_border(tester), isNot(outlineBorder));
    });

    testWidgets('value: the app receives the whole value after each edit', (
      tester,
    ) async {
      final changes = <String>[];
      await tester.pumpWidget(_host(StratumTextInput(onChanged: changes.add)));
      await tester.enterText(_editable, 'ann');
      await tester.enterText(_editable, 'ann@example.com');
      expect(changes, ['ann', 'ann@example.com']);
      expect(find.text('ann@example.com'), findsOneWidget);
    });

    testWidgets('value: Enter sends the value and adds no line', (
      tester,
    ) async {
      final sent = <String>[];
      await tester.pumpWidget(_host(StratumTextInput(onSubmitted: sent.add)));
      await tester.enterText(_editable, 'ann@example.com');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(sent, ['ann@example.com']);
      final editable = tester.widget<EditableText>(_editable);
      expect(editable.controller.text, 'ann@example.com');
      expect(editable.maxLines, 1);
      expect(editable.textInputAction, TextInputAction.done);
    });

    testWidgets('layout: the editor sits vertically centered in the box', (
      tester,
    ) async {
      await tester.pumpWidget(_host(const StratumTextInput()));
      expect(
        tester.getCenter(_editable).dy,
        closeTo(tester.getCenter(_box).dy, 0.5),
      );
    });

    testWidgets('scroll: a value longer than a 200 px box keeps the box '
        'height and scrolls sideways on one line', (tester) async {
      await tester.pumpWidget(_host(const StratumTextInput(customWidth: 200)));
      final emptyHeight = tester.getSize(_box).height;
      await tester.enterText(_editable, _longValue);
      await tester.pump();
      expect(tester.getSize(_box).height, emptyHeight);
      expect(_scrollExtent(tester), greaterThan(0));
      expect(tester.widget<EditableText>(_editable).maxLines, 1);
    });

    testWidgets('maxLines: takes one line by default and a long value keeps '
        'the step height while it scrolls sideways', (tester) async {
      expect(const StratumTextInput().maxLines, 1);
      await tester.pumpWidget(_host(const StratumTextInput(customWidth: 200)));
      await tester.enterText(_editable, _longValue);
      await tester.pump();
      expect(tester.getSize(_box).height, _shortHeight);
      expect(tester.widget<EditableText>(_editable).maxLines, 1);
      expect(_scrollExtent(tester), greaterThan(0));
    });

    testWidgets('maxLines wrap: a value of two wrapped lines grows the box by '
        'one line, and a value past maxLines keeps three lines and scrolls '
        'vertically', (tester) async {
      await tester.pumpWidget(
        _host(const StratumTextInput(customWidth: 200, maxLines: 3)),
      );
      final oneLine = tester.getSize(_box).height;
      expect(oneLine, _shortHeight);
      await tester.enterText(_editable, _twoLineValue);
      await tester.pump();
      expect(tester.getSize(_box).height, oneLine + _lineHeight);
      expect(_scrollExtent(tester), 0);

      await tester.enterText(_editable, '$_longValue $_longValue');
      await tester.pump();
      expect(tester.getSize(_box).height, oneLine + 2 * _lineHeight);
      expect(_scrollExtent(tester), greaterThan(0));
    });

    testWidgets('wrap: a value wider than the box lays out on several lines '
        'and the box shows at most maxLines of them', (tester) async {
      await tester.pumpWidget(
        _host(const StratumTextInput(customWidth: 200, maxLines: 3)),
      );
      // The line the caret at the end of the text sits on.
      int laidOutLines() {
        final editable = tester.state<EditableTextState>(_editable);
        final text = editable.widget.controller.text;
        final caret = editable.renderEditable.getLocalRectForCaret(
          TextPosition(offset: text.length),
        );
        return (caret.bottom / _lineHeight).round();
      }

      await tester.enterText(_editable, 'short');
      await tester.pump();
      expect(laidOutLines(), 1);
      expect(tester.getSize(_box).height, _shortHeight);

      await tester.enterText(_editable, '$_longValue $_longValue $_longValue');
      await tester.pump();
      expect(laidOutLines(), greaterThan(3));
      expect(tester.getSize(_box).height, _shortHeight + 2 * _lineHeight);
    });

    testWidgets('wrap: a placeholder past maxLines ends with an ellipsis on '
        'the last line, and a shorter one gives the box the lines it fills', (
      tester,
    ) async {
      Widget field(String placeholder) => _host(
        StratumTextInput(
          customWidth: 200,
          maxLines: 3,
          placeholder: placeholder,
        ),
      );
      RenderParagraph paragraph(String placeholder) =>
          tester.renderObject<RenderParagraph>(
            find.descendant(of: _subject, matching: find.text(placeholder)),
          );

      const long = '$_longValue $_longValue $_longValue';
      await tester.pumpWidget(field(long));
      expect(paragraph(long).didExceedMaxLines, isTrue);
      expect(paragraph(long).size.height, 3 * _lineHeight);
      expect(tester.getSize(_box).height, _shortHeight + 2 * _lineHeight);

      await tester.pumpWidget(field(_twoLineValue));
      expect(paragraph(_twoLineValue).didExceedMaxLines, isFalse);
      expect(paragraph(_twoLineValue).size.height, 2 * _lineHeight);
      expect(tester.getSize(_box).height, _shortHeight + _lineHeight);
    });

    testWidgets('maxLines right to left: the box grows per wrapped line and an '
        'empty field ends a long placeholder with an ellipsis', (tester) async {
      await tester.pumpWidget(
        _host(
          const Directionality(
            textDirection: TextDirection.rtl,
            child: StratumTextInput(
              customWidth: 200,
              maxLines: 2,
              placeholder: '$_longValue $_longValue',
            ),
          ),
        ),
      );
      final placeholder = find.descendant(
        of: _subject,
        matching: find.text('$_longValue $_longValue'),
      );
      expect(
        tester.renderObject<RenderParagraph>(placeholder).didExceedMaxLines,
        isTrue,
      );
      expect(tester.getSize(_box).height, _shortHeight + _lineHeight);
      await tester.enterText(_editable, _twoLineValue);
      await tester.pump();
      expect(tester.getSize(_box).height, _shortHeight + _lineHeight);
      expect(
        tester.getRect(_editable).right,
        lessThanOrEqualTo(tester.getRect(_box).right),
      );
    });

    testWidgets('maxLines obscured: a hidden long value keeps one line at '
        'maxLines 3, also when obscureText toggles on', (tester) async {
      Widget field({required bool obscure}) => _host(
        StratumTextInput(customWidth: 200, maxLines: 3, obscureText: obscure),
      );
      await tester.pumpWidget(field(obscure: false));
      await tester.enterText(_editable, _longValue);
      await tester.pump();
      expect(tester.getSize(_box).height, greaterThan(_shortHeight));

      await tester.pumpWidget(field(obscure: true));
      expect(tester.takeException(), isNull);
      expect(tester.getSize(_box).height, _shortHeight);
      expect(tester.widget<EditableText>(_editable).maxLines, 1);
    });

    testWidgets('maxLines focus: an unfocused multi-line field leaves a '
        'vertical drag to the page, a focused one scrolls its own lines, and '
        'a blurred one hands the drag back', (tester) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      final controller = TextEditingController(text: '$_longValue $_longValue');
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _host(
          ListView(
            children: [
              const SizedBox(height: 300),
              StratumTextInput(
                controller: controller,
                focusNode: focusNode,
                customWidth: 200,
                maxLines: 3,
              ),
              const SizedBox(height: 1500),
            ],
          ),
        ),
      );
      double pageOffset() => tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position
          .pixels;
      double fieldOffset() => tester
          .state<ScrollableState>(
            find.descendant(of: _editable, matching: find.byType(Scrollable)),
          )
          .position
          .pixels;

      await tester.drag(_editable, const Offset(0, -40));
      await tester.pump();
      expect(pageOffset(), greaterThan(0));
      expect(fieldOffset(), 0);

      focusNode.requestFocus();
      await tester.pump();
      final focusedPage = pageOffset();
      await tester.drag(_editable, const Offset(0, -60));
      await tester.pump();
      expect(fieldOffset(), greaterThan(0));
      expect(pageOffset(), focusedPage);

      focusNode.unfocus();
      await tester.pump();
      final blurredField = fieldOffset();
      await tester.drag(_editable, const Offset(0, -40));
      await tester.pump();
      expect(pageOffset(), greaterThan(focusedPage));
      expect(fieldOffset(), blurredField);
    });

    testWidgets('maxLines placeholder: an empty field wraps a long '
        'placeholder up to maxLines and ends it with an ellipsis', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const StratumTextInput(
            customWidth: 200,
            maxLines: 2,
            placeholder: '$_longValue $_longValue',
          ),
        ),
      );
      final placeholder = find.descendant(
        of: _subject,
        matching: find.text('$_longValue $_longValue'),
      );
      final text = tester.widget<Text>(placeholder);
      expect(text.maxLines, 2);
      expect(text.overflow, TextOverflow.ellipsis);
      expect(
        tester.renderObject<RenderParagraph>(placeholder).didExceedMaxLines,
        isTrue,
      );
      expect(tester.getSize(_box).height, _shortHeight + _lineHeight);
    });

    testWidgets('maxLines text scale: at 200 % text a box holds three scaled '
        'lines, scrolls past them, and clips none', (tester) async {
      await tester.pumpWidget(
        _host(const StratumTextInput(customWidth: 200, maxLines: 3), scale: 2),
      );
      await tester.pump();
      final scaledLine = tester.getRect(_editable).height;
      expect(scaledLine, greaterThan(_lineHeight));
      await tester.enterText(_editable, '$_longValue $_longValue');
      await tester.pump();
      expect(tester.takeException(), isNull);
      final box = tester.getRect(_box);
      final editable = tester.getRect(_editable);
      expect(editable.height, closeTo(3 * scaledLine, 0.5));
      expect(
        box.height,
        closeTo(editable.height + 2 * _mediumVerticalPadding, 0.5),
      );
      expect(_scrollExtent(tester), greaterThan(0));
      expect(editable.top, greaterThanOrEqualTo(box.top));
      expect(editable.bottom, lessThanOrEqualTo(box.bottom));
    });

    testWidgets('maxLines line breaks: a hardware Enter key adds no break at '
        'maxLines 3', (tester) async {
      final controller = TextEditingController(text: 'ann');
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _host(
          StratumTextInput(
            controller: controller,
            maxLines: 3,
            autofocus: true,
          ),
        ),
      );
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      await tester.testTextInput.receiveAction(TextInputAction.newline);
      await tester.pump();
      expect(controller.text, 'ann');
    });

    testWidgets('maxLines line breaks: pasted carriage returns and Unicode '
        'line separators join into one line', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _host(StratumTextInput(controller: controller, maxLines: 3)),
      );
      await tester.enterText(_editable, 'a\rb');
      expect(controller.text, 'ab');
      await tester.enterText(_editable, 'a b c\u0085d');
      expect(controller.text, 'abcd');
    });

    testWidgets('keyboardType: autofill hints pick the keyboard of a one-line '
        'field', (tester) async {
      Future<TextInputType> keyboardWith(Iterable<String>? hints) async {
        await tester.pumpWidget(_host(StratumTextInput(autofillHints: hints)));
        return tester.widget<EditableText>(_editable).keyboardType;
      }

      expect(await keyboardWith(null), TextInputType.text);
      expect(
        await keyboardWith(const [AutofillHints.email]),
        TextInputType.emailAddress,
      );
      expect(
        await keyboardWith(const [AutofillHints.telephoneNumber]),
        TextInputType.phone,
      );
    });

    testWidgets('keyboardType: a multi-line field with a hint or none keeps a '
        'text keyboard that offers no break', (tester) async {
      for (final hints in <Iterable<String>?>[
        null,
        const [AutofillHints.email],
      ]) {
        await tester.pumpWidget(
          _host(StratumTextInput(maxLines: 3, autofillHints: hints)),
        );
        expect(
          tester.widget<EditableText>(_editable).keyboardType,
          TextInputType.text,
        );
      }
    });

    testWidgets('maxLines intrinsic height: asked at an infinite width it '
        'measures the value on one line', (tester) async {
      double intrinsic() {
        final finder = find.descendant(
          of: _box,
          matching: find.byType(IntrinsicHeight),
        );
        return tester
            .renderObject<RenderBox>(finder.first)
            .getMaxIntrinsicHeight(double.infinity);
      }

      await tester.pumpWidget(
        _host(const StratumTextInput(customWidth: 200, maxLines: 3)),
      );
      final empty = intrinsic();
      await tester.enterText(_editable, '$_longValue $_longValue');
      await tester.pump();
      expect(intrinsic(), empty);
    });

    for (final lines in [1, 3]) {
      testWidgets('maxLines line breaks: Enter sends the value and typed or '
          'pasted breaks never enter it at maxLines $lines', (tester) async {
        final submitted = <String>[];
        final controller = TextEditingController();
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          _host(
            StratumTextInput(
              controller: controller,
              maxLines: lines,
              onSubmitted: submitted.add,
            ),
          ),
        );
        await tester.enterText(_editable, 'ann');
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pump();
        expect(submitted, ['ann']);
        expect(controller.text, 'ann');

        await tester.enterText(_editable, 'a\nb');
        expect(controller.text, 'ab');
        await tester.enterText(_editable, 'a\r\nb');
        expect(controller.text, 'ab');
      });
    }

    testWidgets('overflow: a long value at rest paints past the end padding '
        'up to the inner border', (tester) async {
      final controller = TextEditingController(text: _longValue);
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _host(StratumTextInput(customWidth: 200, controller: controller)),
      );
      expect(tester.widget<EditableText>(_editable).clipBehavior, Clip.none);
      final clip = _valueClip(tester);
      final inner = _innerBox(tester);
      expect(clip.left, moreOrLessEquals(inner.left));
      expect(clip.right, moreOrLessEquals(inner.right));
    });

    for (final (platform, scale) in [
      (TargetPlatform.android, 1.0),
      (TargetPlatform.iOS, 1.0),
      (TargetPlatform.macOS, 1.0),
      (TargetPlatform.android, 2.0),
      (TargetPlatform.iOS, 2.0),
    ]) {
      testWidgets('caret: it paints 18 points times the text scale tall on '
          '${platform.name} at scale $scale', (tester) async {
        debugDefaultTargetPlatformOverride = platform;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        await tester.pumpWidget(
          _host(
            MediaQuery(
              data: MediaQueryData(textScaler: TextScaler.linear(scale)),
              child: const StratumTextInput(
                customWidth: 200,
                size: WidgetSize.medium,
              ),
            ),
          ),
        );
        final caret = tester
            .state<EditableTextState>(_editable)
            .renderEditable
            .getLocalRectForCaret(const TextPosition(offset: 0));

        expect(caret.height, closeTo(18 * scale, 0.01));
      });
    }

    for (final (size, height) in [
      (WidgetSize.large, 18.0),
      (WidgetSize.medium, 18.0),
      (WidgetSize.small, 16.0),
    ]) {
      testWidgets(
        'caret: it draws $height points tall at ${size.name}, centered on '
        'the text line',
        (tester) async {
          await tester.pumpWidget(
            _host(StratumTextInput(customWidth: 200, size: size)),
          );
          final editable = tester
              .state<EditableTextState>(_editable)
              .renderEditable;
          final caret = editable.getLocalRectForCaret(
            const TextPosition(offset: 0),
          );

          expect(caret.height, height);
          expect(caret.center.dy, closeTo(editable.size.height / 2, 0.6));
        },
      );
    }

    testWidgets('caret: it draws 1 point wide', (tester) async {
      await tester.pumpWidget(_host(const StratumTextInput(customWidth: 200)));
      expect(
        tester.state<EditableTextState>(_editable).renderEditable.cursorWidth,
        1,
      );
    });

    testWidgets('overflow: a value scrolled to its end paints past the start '
        'padding', (tester) async {
      await tester.pumpWidget(_host(const StratumTextInput(customWidth: 200)));
      await tester.enterText(_editable, _longValue);
      // The caret reveal is scheduled on one frame, starts its scroll on the
      // next, and ends within the third.
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(
        tester
            .state<ScrollableState>(
              find.descendant(of: _editable, matching: find.byType(Scrollable)),
            )
            .position
            .pixels,
        greaterThan(0),
      );
      expect(_valueClip(tester).left, moreOrLessEquals(_innerBox(tester).left));
      expect(
        _endCaretRight(tester),
        lessThanOrEqualTo(_valueSlot(tester).right),
      );
    });

    for (final partCase in _partCases) {
      testWidgets('overflow: the clip stops at a part beside the value '
          '(${partCase.name})', (tester) async {
        final controller = TextEditingController();
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          _host(_declared(child: partCase.build(controller))),
        );
        final clip = _valueClip(tester);
        final inner = _innerBox(tester);
        final part = tester.getRect(partCase.part());
        if (partCase.isAtEnd) {
          expect(clip.left, moreOrLessEquals(inner.left));
          expect(clip.right, moreOrLessEquals(part.left));
        } else {
          expect(clip.left, moreOrLessEquals(part.right));
          expect(clip.right, moreOrLessEquals(inner.right));
        }
      });
    }

    for (final endCase in _endSlotCases) {
      testWidgets('overflow: a filled field ends its clip by what its end slot '
          'shows (${endCase.name})', (tester) async {
        final controller = TextEditingController(text: _longValue);
        addTearDown(controller.dispose);
        await tester.pumpWidget(_host(endCase.field(controller)));
        final part = endCase.part;
        expect(
          _valueClip(tester).right,
          moreOrLessEquals(
            part == null
                ? _innerBox(tester).right
                : tester.getRect(part()).left,
          ),
        );
      });
    }

    testWidgets('overflow: the clip moves to the clear button when the value '
        'fills', (tester) async {
      await tester.pumpWidget(
        _host(const StratumTextInput(customWidth: 200, isClearable: true)),
      );
      expect(
        _valueClip(tester).right,
        moreOrLessEquals(_innerBox(tester).right),
      );
      await tester.enterText(_editable, _longValue);
      await tester.pump();
      expect(find.byType(ClearButton), findsOneWidget);
      expect(
        _valueClip(tester).right,
        moreOrLessEquals(_valueSlot(tester).right),
      );
    });

    testWidgets('overflow: the clip moves past the shortcut keys while the '
        'field has focus', (tester) async {
      await tester.pumpWidget(
        _host(
          _declared(
            child: StratumTextInput(
              customWidth: 200,
              shortcut: _findShortcut(),
            ),
          ),
        ),
      );
      expect(find.byType(StratumShortcutGroup), findsOneWidget);
      expect(
        _valueClip(tester).right,
        moreOrLessEquals(_valueSlot(tester).right),
      );
      await tester.showKeyboard(_editable);
      await tester.pump();
      expect(find.byType(StratumShortcutGroup), findsNothing);
      expect(
        _valueClip(tester).right,
        moreOrLessEquals(_innerBox(tester).right),
      );
    });

    testWidgets('rebuild: keystrokes and caret moves rebuild none of the row, '
        'and each end part flip rebuilds it once', (tester) async {
      await tester.pumpWidget(
        _host(
          _declared(
            child: StratumTextInput(
              customWidth: 200,
              shortcut: _findShortcut(),
              rightItem: const StratumTextInputRightItem.icon(
                icon: IconData(0xe002),
              ),
            ),
          ),
        ),
      );
      var rowBuilds = 0;
      debugOnRebuildDirtyWidget = (element, _) {
        if (element.widget is TextInputItem) rowBuilds++;
      };
      addTearDown(() => debugOnRebuildDirtyWidget = null);
      Future<int> buildsOf(Future<void> Function() action) async {
        rowBuilds = 0;
        await action();
        return rowBuilds;
      }

      Future<void> send(String text, int caret) async {
        tester.testTextInput.updateEditingValue(
          TextEditingValue(
            text: text,
            selection: TextSelection.collapsed(offset: caret),
          ),
        );
        await tester.pump();
      }

      expect(await buildsOf(() => tester.showKeyboard(_editable)), 1);
      expect(await buildsOf(() => send('a', 1)), 1);
      final typing = await buildsOf(() async {
        for (var length = 2; length <= 11; length++) {
          await send('a' * length, length);
        }
      });
      expect(typing, 0);
      final caretMoves = await buildsOf(() async {
        for (var caret = 0; caret < 10; caret++) {
          await send('a' * 11, caret);
        }
      });
      expect(caretMoves, 0);
      expect(await buildsOf(() => send('', 0)), 1);
      expect(find.byType(StratumShortcutGroup), findsNothing);
      final focusOut = await buildsOf(() async {
        FocusManager.instance.primaryFocus!.unfocus();
        await tester.pump();
      });
      expect(focusOut, 1);
      expect(find.byType(StratumShortcutGroup), findsOneWidget);
    });

    testWidgets('overflow: right to left mirrors the clip', (tester) async {
      final controller = TextEditingController(text: _longValue);
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _host(
          Directionality(
            textDirection: TextDirection.rtl,
            child: StratumTextInput(
              customWidth: 200,
              controller: controller,
              isClearable: true,
            ),
          ),
        ),
      );
      expect(
        tester.getRect(find.byType(ClearButton)).right,
        lessThanOrEqualTo(_valueSlot(tester).left),
      );
      final clip = _valueClip(tester);
      expect(clip.left, moreOrLessEquals(_valueSlot(tester).left));
      expect(clip.right, moreOrLessEquals(_innerBox(tester).right));
    });

    testWidgets('overflow: at 200 % text the clip still stops at the clear '
        'button', (tester) async {
      final controller = TextEditingController(text: _longValue);
      addTearDown(controller.dispose);
      final field = StratumTextInput(
        customWidth: 200,
        controller: controller,
        isClearable: true,
      );
      await tester.pumpWidget(_host(field));
      final plainHeight = tester.getSize(_box).height;
      await tester.pumpWidget(_host(field, scale: 2));
      expect(tester.getSize(_box).height, greaterThan(plainHeight));
      expect(
        _valueClip(tester).right,
        moreOrLessEquals(_valueSlot(tester).right),
      );
    });

    testWidgets('scale: at 200% text the box grows taller and no text clips', (
      tester,
    ) async {
      await tester.pumpWidget(_host(const StratumTextInput()));
      final plainHeight = tester.getSize(_box).height;
      await tester.pumpWidget(_host(const StratumTextInput(), scale: 2));
      await tester.enterText(_editable, 'ann@example.com');
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(tester.getSize(_box).height, greaterThan(plainHeight));
      expect(
        tester.getSize(_box).height,
        greaterThanOrEqualTo(
          tester.getRect(_editable).height + 2 * _mediumVerticalPadding,
        ),
      );
    });

    testWidgets('size: a custom height below the smallest step draws that '
        'height', (tester) async {
      await tester.pumpWidget(_host(const StratumTextInput(customHeight: 24)));
      expect(tester.getSize(_box).height, 24);
    });

    testWidgets('size: at a 24 px box on Android the clear button fits with a '
        'tap area no taller than the box', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      final controller = TextEditingController(text: 'ann');
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _host(
          StratumTextInput(
            customHeight: 24,
            controller: controller,
            isClearable: true,
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(_box).height, 24);
      final heights = tester
          .renderObjectList<RenderFieldTarget>(find.byType(FieldTarget))
          .map(
            (target) => target
                .hitRectIn(
                  tester.renderObject<RenderBox>(find.byType(FieldTargetHost)),
                )
                .height,
          );
      expect(heights, isNotEmpty);
      expect(heights, everyElement(lessThanOrEqualTo(24)));
    });

    testWidgets('size: at a 24 px box a left icon item and a right button '
        'item fit inside it, tap areas included', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      await tester.pumpWidget(
        _host(
          StratumTextInput(
            customHeight: 24,
            leftItem: StratumTextInputLeftItem.icon(
              icon: const IconData(0xe001),
              semanticLabel: 'Search',
              onPressed: () {},
            ),
            rightItem: StratumTextInputRightItem.button(
              label: 'Go',
              onPressed: () {},
            ),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      final box = tester.getRect(_box);
      expect(box.height, 24);
      final host = tester.renderObject<RenderBox>(find.byType(FieldTargetHost));
      final targets = tester
          .renderObjectList<RenderFieldTarget>(find.byType(FieldTarget))
          .toList();
      expect(targets, hasLength(2));
      for (final target in targets) {
        expect(target.hitRectIn(host).height, lessThanOrEqualTo(24));
        final drawn = target.localToGlobal(Offset.zero) & target.size;
        expect(drawn.top, greaterThanOrEqualTo(box.top));
        expect(drawn.bottom, lessThanOrEqualTo(box.bottom));
      }
    });

    testWidgets('scale: at 200% text a value longer than the box holds one '
        'line and scrolls', (tester) async {
      await tester.pumpWidget(
        _host(const StratumTextInput(customWidth: 200), scale: 2),
      );
      final emptyHeight = tester.getSize(_box).height;
      await tester.enterText(_editable, _longValue);
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(tester.getSize(_box).height, emptyHeight);
      expect(_scrollExtent(tester), greaterThan(0));
    });

    testWidgets('placeholder: shows only while the value is empty', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(const StratumTextInput(placeholder: _placeholder)),
      );
      expect(find.text(_placeholder), findsOneWidget);
      expect(
        tester.widget<Text>(find.text(_placeholder)).style?.color,
        StratumTheme.of(tester.element(_subject)).color.text.defaults.secondary,
      );
      await tester.enterText(_editable, 'ann');
      await tester.pump();
      expect(find.text(_placeholder), findsNothing);
      await tester.enterText(_editable, '');
      await tester.pump();
      expect(find.text(_placeholder), findsOneWidget);
    });

    testWidgets('placeholder: a placeholder longer than the box ends with an '
        'ellipsis on one line', (tester) async {
      await tester.pumpWidget(
        _host(
          const StratumTextInput(customWidth: 200, placeholder: _longValue),
        ),
      );
      final text = tester.widget<Text>(find.text(_longValue));
      expect(text.overflow, TextOverflow.ellipsis);
      expect(text.maxLines, 1);
      expect(tester.getSize(_box).height, 40);
    });

    testWidgets('placeholder: with no label the field takes no name from the '
        'placeholder', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(const StratumTextInput(placeholder: _placeholder)),
      );
      expect(find.text(_placeholder), findsOneWidget);
      expect(tester.getSemantics(_editable).label, isEmpty);
      expect(find.bySemanticsLabel(_placeholder), findsNothing);
      handle.dispose();
    });

    testWidgets('screen reader: one text field node holds the label, value, '
        'and helper text as its hint', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          const StratumTextInput(
            label: _label,
            helperText: 'We never share it',
          ),
        ),
      );
      await tester.enterText(_editable, 'ann@example.com');
      await tester.pump();
      expect(find.bySemanticsLabel(_label), findsOneWidget);
      expect(
        _fieldNode(tester),
        isSemantics(
          label: _label,
          value: 'ann@example.com',
          hint: 'We never share it',
          isTextField: true,
        ),
      );
      handle.dispose();
    });

    for (final lines in [1, 3]) {
      testWidgets('screen reader: at maxLines $lines the field node is one '
          'text field line, since Enter sends and no break enters the value', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _host(StratumTextInput(label: _label, maxLines: lines)),
        );
        expect(
          _fieldNode(tester),
          isSemantics(label: _label, isTextField: true, isMultiline: false),
        );
        handle.dispose();
      });
    }

    for (final disabled in [false, true]) {
      testWidgets('screen reader: the field node states its enabled state '
          'when disabled is $disabled', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _host(StratumTextInput(label: _label, disabled: disabled)),
        );
        expect(
          _fieldNode(tester),
          isSemantics(
            label: _label,
            isTextField: true,
            hasEnabledState: true,
            isEnabled: !disabled,
          ),
        );
        handle.dispose();
      });
    }

    testWidgets('screen reader: a status message is the hint in place of the '
        'helper text', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          const StratumTextInput(
            label: _label,
            helperText: 'We never share it',
            errorText: 'Enter a valid email',
          ),
        ),
      );
      final node = _fieldNode(tester);
      expect(node.hint, 'Enter a valid email');
      expect(node.hint, isNot(contains('We never share it')));
      handle.dispose();
    });

    testWidgets('screen reader: a field that hides its text is read as '
        'obscured', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(const StratumTextInput(label: _label, obscureText: true)),
      );
      await tester.enterText(_editable, 'secret');
      await tester.pump();
      final node = _fieldNode(tester);
      expect(node, isSemantics(isObscured: true));
      expect(node.value, isNot(contains('secret')));
      handle.dispose();
    });

    testWidgets('screen reader: a disabled field reports disabled', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(const StratumTextInput(label: _label, disabled: true)),
      );
      expect(
        _fieldNode(tester),
        isSemantics(hasEnabledState: true, isEnabled: false),
      );
      handle.dispose();
    });

    testWidgets('screen reader: a focused read only field is read as focused '
        'and read only', (tester) async {
      final handle = tester.ensureSemantics();
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(
        _host(
          StratumTextInput(label: _label, readOnly: true, focusNode: focusNode),
        ),
      );
      focusNode.requestFocus();
      await tester.pump();
      expect(
        _fieldNode(tester),
        isSemantics(isFocused: true, isReadOnly: true),
      );
      handle.dispose();
    });

    for (final text in ['', 'ann']) {
      testWidgets(
        'required: a required field with ${text.isEmpty ? 'no' : 'a'} '
        'value reads as required',
        (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(
            _host(const StratumTextInput(label: _label, isRequired: true)),
          );
          await tester.enterText(_editable, text);
          await tester.pump();
          expect(
            _fieldNode(tester),
            isSemantics(hasRequiredState: true, isRequired: true),
          );
          handle.dispose();
        },
      );
    }

    testWidgets('required: a field that is not required reports no required '
        'state and draws no mark', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(const StratumTextInput(label: _label)));
      expect(_fieldNode(tester), isNot(isSemantics(hasRequiredState: true)));
      expect(find.text(_requiredMark), findsNothing);
      handle.dispose();
    });

    testWidgets('required: the mark shows only while the value is empty and '
        'adds no screen-reader node', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(const StratumTextInput(label: _label, isRequired: true)),
      );
      expect(find.text(_requiredMark), findsOneWidget);
      expect(_fieldNode(tester).label, _label);
      await tester.enterText(_editable, 'ann');
      await tester.pump();
      expect(find.text(_requiredMark), findsNothing);
      await tester.enterText(_editable, '');
      await tester.pump();
      expect(find.text(_requiredMark), findsOneWidget);
      handle.dispose();
    });
    testWidgets('hover: the border takes the hover color under a mouse', (
      tester,
    ) async {
      await tester.pumpWidget(_host(const StratumTextInput()));
      expect(_paintedBorder(tester), isSameColorAs(_borders.normal));
      await _hover(tester);
      await tester.pumpAndSettle();
      expect(_paintedBorder(tester), isSameColorAs(_borders.hover));
    });

    testWidgets('hover: the border moves to the hover color over the fast '
        'duration on the sine ease-in-out curve', (tester) async {
      await tester.pumpWidget(
        _host(
          const StratumTextInput(),
          theme: motionTheme(standard: const StratumNamedCurve('linear')),
        ),
      );
      await _hover(tester);
      await tester.pump();
      await tester.pump(const Duration(microseconds: 19250));
      final t = Curves.easeInOutSine.transform(0.25);
      expect(
        _paintedBorder(tester),
        isSameColorAs(Color.lerp(_borders.normal, _borders.hover, t)!),
      );
      await tester.pump(const Duration(milliseconds: 58));
      expect(_paintedBorder(tester), isSameColorAs(_borders.hover));
    });

    testWidgets('hover: under reduced motion the hover border shows in the '
        'first frame', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: _host(const StratumTextInput()),
        ),
      );
      await _hover(tester);
      await tester.pump();
      expect(_paintedBorder(tester), isSameColorAs(_borders.hover));
    });

    for (final source in ['a tap', 'Tab']) {
      testWidgets('keyboard and focus: $source draws the focus ring and shows '
          'the caret, and a blur takes both away', (tester) async {
        final focusNode = FocusNode();
        addTearDown(focusNode.dispose);
        await tester.pumpWidget(
          _keyboardHost(StratumTextInput(focusNode: focusNode)),
        );
        await tester.pumpAndSettle();
        final idle = _ringAlpha(tester);
        if (source == 'a tap') {
          await tester.tap(_editable);
        } else {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        }
        await tester.pumpAndSettle();
        expect(focusNode.hasFocus, isTrue);
        expect(
          tester.state<EditableTextState>(_editable).renderEditable.hasFocus,
          isTrue,
        );
        expect(_paintedBorder(tester), isSameColorAs(_borders.active));
        expect(_ringAlpha(tester), greaterThan(idle));
        focusNode.unfocus();
        await tester.pumpAndSettle();
        expect(_ringAlpha(tester), idle);
        expect(_paintedBorder(tester), isSameColorAs(_borders.normal));
      });
    }

    testWidgets('mouse cursor: the text cursor shows over the editor and the '
        'required mark, the forbidden one over the whole box when disabled', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(withCursorSentinel(const StratumTextInput(isRequired: true))),
      );
      final mouse = await _hover(tester);
      await tester.pump();
      expect(
        tester.binding.mouseTracker.debugDeviceActiveCursor(1),
        SystemMouseCursors.text,
      );
      await mouse.moveTo(tester.getCenter(find.text(_requiredMark)));
      await tester.pump();
      expect(
        tester.binding.mouseTracker.debugDeviceActiveCursor(1),
        SystemMouseCursors.text,
      );
      await tester.pumpWidget(
        _host(
          withCursorSentinel(
            StratumTextInput(
              isRequired: true,
              disabled: true,
              leftItem: const StratumTextInputLeftItem.icon(
                icon: IconData(0xe001),
              ),
              rightItem: StratumTextInputRightItem.icon(
                icon: const IconData(0xe002),
                semanticLabel: 'Open',
                onPressed: () {},
              ),
            ),
          ),
        ),
      );
      final box = tester.getRect(_box);
      final items = find.byType(TextInputItem);
      final spots = <String, Offset>{
        'editor': tester.getCenter(_editable),
        'required mark': tester.getCenter(find.text(_requiredMark)),
        'top-left padding': box.topLeft + const Offset(3, 3),
        'bottom-right padding': box.bottomRight - const Offset(3, 3),
        'left item': tester.getCenter(items.first),
        'right item': tester.getCenter(items.last),
      };
      for (final MapEntry(:key, :value) in spots.entries) {
        await mouse.moveTo(value);
        await tester.pump();
        expect(
          tester.binding.mouseTracker.debugDeviceActiveCursor(1),
          SystemMouseCursors.forbidden,
          reason: key,
        );
      }
    });

    testWidgets('disabled: the field takes no focus and no Tab stop', (
      tester,
    ) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(
        _keyboardHost(StratumTextInput(focusNode: focusNode, disabled: true)),
      );
      focusNode.requestFocus();
      await tester.pump();
      expect(focusNode.hasFocus, isFalse);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(focusNode.hasFocus, isFalse);
    });

    testWidgets('disabled: a focused field that turns disabled drops focus '
        'and draws no ring', (tester) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      Widget field({required bool disabled}) => _keyboardHost(
        StratumTextInput(focusNode: focusNode, disabled: disabled),
      );
      await tester.pumpWidget(field(disabled: false));
      await tester.pumpAndSettle();
      final idle = _ringAlpha(tester);
      focusNode.requestFocus();
      await tester.pumpAndSettle();
      expect(focusNode.hasFocus, isTrue);
      await tester.pumpWidget(field(disabled: true));
      await tester.pumpAndSettle();
      expect(focusNode.hasFocus, isFalse);
      expect(_ringAlpha(tester), idle);
    });

    testWidgets('disabled: the whole field fades once at the theme disabled '
        'opacity', (tester) async {
      final controller = TextEditingController(text: 'ann');
      addTearDown(controller.dispose);
      Widget field(TextEditingController controller) => _host(
        StratumTextInput(
          controller: controller,
          label: _label,
          helperText: _helper,
          placeholder: _placeholder,
          isRequired: true,
          leftItem: const StratumTextInputLeftItem.icon(icon: IconData(0xe001)),
          disabled: true,
        ),
      );
      await tester.pumpWidget(field(controller));
      final disabledOpacity = StratumThemeApplication.of(
        tester.element(_subject),
      ).opacity.disabled;
      final fadedLayers = find.ancestor(
        of: _box,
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
      expect(
        tester.widget<AnimatedOpacity>(fadedLayers).opacity,
        disabledOpacity,
      );
      expect(_opacityAbove(tester, _box), moreOrLessEquals(disabledOpacity));
      expect(_opacityAbove(tester, find.text(_label)), disabledOpacity);
      expect(_opacityAbove(tester, find.text(_helper)), disabledOpacity);
      expect(
        _fill(tester),
        isSameColorAs(fakeTheme.color.background.control.inputOutlined),
      );
      expect(_valueColor(tester), isSameColorAs(_text.primary));
      expect(tester.widget<EditableText>(_editable).cursorColor, _text.primary);
      expect(
        tester.widget<Icon>(find.byType(Icon).first).color,
        fakeTheme.color.icon.defaults.secondary,
      );
      final empty = TextEditingController();
      addTearDown(empty.dispose);
      await tester.pumpWidget(field(empty));
      expect(_placeholderColor(tester), isSameColorAs(_text.secondary));
      expect(_markColor(tester), isSameColorAs(_text.secondary));
    });

    testWidgets('enabled: a filled value takes the primary text color', (
      tester,
    ) async {
      await tester.pumpWidget(_host(const StratumTextInput()));
      await tester.enterText(_editable, 'ann');
      await tester.pump();
      expect(_valueColor(tester), isSameColorAs(_text.primary));
    });

    testWidgets('required: the mark takes the secondary text color enabled '
        'and disabled', (tester) async {
      await tester.pumpWidget(_host(const StratumTextInput(isRequired: true)));
      expect(_markColor(tester), isSameColorAs(_text.secondary));
      await tester.pumpWidget(
        _host(const StratumTextInput(isRequired: true, disabled: true)),
      );
      expect(_markColor(tester), isSameColorAs(_text.secondary));
    });

    testWidgets('required: a tap on the mark focuses the field', (
      tester,
    ) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(
        _host(StratumTextInput(focusNode: focusNode, isRequired: true)),
      );
      await tester.tap(find.text(_requiredMark));
      await tester.pump();
      expect(focusNode.hasFocus, isTrue);
    });

    testWidgets(
      'selection: a long press on a filled field draws the selection handles',
      (tester) async {
        final controller = TextEditingController(text: 'hello world');
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          _localizedHost(StratumTextInput(controller: controller)),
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

      Future<void> pumpField(
        WidgetTester tester, {
        String text = 'hello world',
        bool readOnly = false,
      }) async {
        final controller = TextEditingController(text: text);
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          _localizedHost(
            DefaultTextEditingShortcuts(
              child: StratumTextInput(
                controller: controller,
                readOnly: readOnly,
              ),
            ),
          ),
        );
      }

      bool handlesShown(WidgetTester tester) =>
          tester
              .state<EditableTextState>(_editable)
              .selectionOverlay
              ?.handlesAreVisible ??
          false;

      EditableTextState editableState(WidgetTester tester) =>
          tester.state<EditableTextState>(_editable);

      testWidgets('selection: a tap on a filled field draws the handles', (
        tester,
      ) async {
        await pumpField(tester);
        await tester.tap(_editable);
        await tester.pumpAndSettle();
        expect(handlesShown(tester), isTrue);
      }, variant: touch);

      testWidgets('selection: a focus gain by Tab on a filled field draws no '
          'handles', (tester) async {
        final controller = TextEditingController(text: 'hello world');
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          _localizedHost(
            Shortcuts(
              shortcuts: WidgetsApp.defaultShortcuts,
              child: Actions(
                actions: WidgetsApp.defaultActions,
                child: FocusScope(
                  autofocus: true,
                  child: StratumTextInput(controller: controller),
                ),
              ),
            ),
          ),
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        expect(editableState(tester).widget.focusNode.hasFocus, isTrue);
        expect(
          tester.widget<EditableText>(_editable).showSelectionHandles,
          isFalse,
        );
      }, variant: touch);

      testWidgets('selection: a selection set by code after a tap hides the '
          'handles', (tester) async {
        final controller = TextEditingController(text: 'hello world');
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          _localizedHost(StratumTextInput(controller: controller)),
        );
        await tester.tap(_editable);
        await tester.pumpAndSettle();
        expect(
          tester.widget<EditableText>(_editable).showSelectionHandles,
          isTrue,
        );
        controller.selection = const TextSelection(
          baseOffset: 0,
          extentOffset: 5,
        );
        await tester.pumpAndSettle();
        expect(
          tester.widget<EditableText>(_editable).showSelectionHandles,
          isFalse,
        );
      }, variant: touch);

      testWidgets('selection: a new controller after a tap hides the '
          'handles', (tester) async {
        final first = TextEditingController(text: 'hello world');
        final second = TextEditingController(text: 'another text');
        addTearDown(first.dispose);
        addTearDown(second.dispose);
        await tester.pumpWidget(
          _localizedHost(StratumTextInput(controller: first)),
        );
        await tester.tap(_editable);
        await tester.pumpAndSettle();
        expect(
          tester.widget<EditableText>(_editable).showSelectionHandles,
          isTrue,
        );
        await tester.pumpWidget(
          _localizedHost(StratumTextInput(controller: second)),
        );
        await tester.pumpAndSettle();
        expect(
          tester.widget<EditableText>(_editable).showSelectionHandles,
          isFalse,
        );
      }, variant: touch);

      testWidgets('selection: a tap on an empty field draws no handles', (
        tester,
      ) async {
        await pumpField(tester, text: '');
        await tester.tap(_editable);
        await tester.pumpAndSettle();
        expect(editableState(tester).selectionOverlay, isNotNull);
        expect(handlesShown(tester), isFalse);
      }, variant: touch);

      testWidgets('selection: a toolbar paste after a long press keeps the '
          'handles', (tester) async {
        var clipboardText = 'pasted';
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          (call) async => switch (call.method) {
            'Clipboard.getData' => <String, Object?>{'text': clipboardText},
            'Clipboard.hasStrings' => <String, Object?>{'value': true},
            'Clipboard.setData' => () {
              final arguments = call.arguments as Map<Object?, Object?>;
              clipboardText = arguments['text']! as String;
              return null;
            }(),
            _ => null,
          },
        );
        addTearDown(
          () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            SystemChannels.platform,
            null,
          ),
        );
        final controller = TextEditingController(text: 'hello world');
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          _localizedHost(StratumTextInput(controller: controller)),
        );
        await tester.longPress(_editable);
        await tester.pumpAndSettle();
        expect(handlesShown(tester), isTrue);
        await tester.tap(find.text('Paste'));
        await tester.pumpAndSettle();
        expect(controller.text, contains('pasted'));
        expect(
          tester.widget<EditableText>(_editable).showSelectionHandles,
          isTrue,
        );
      }, variant: const TargetPlatformVariant({TargetPlatform.android}));

      testWidgets('selection: a long press on an empty field draws the '
          'handles', (tester) async {
        await pumpField(tester, text: '');
        await tester.longPress(_editable);
        await tester.pumpAndSettle();
        expect(handlesShown(tester), isTrue);
      }, variant: touch);

      testWidgets('selection: a tap with a stylus draws the handles', (
        tester,
      ) async {
        await pumpField(tester);
        await tester.tapAt(
          tester.getCenter(_editable),
          kind: PointerDeviceKind.stylus,
        );
        await tester.pumpAndSettle();
        expect(
          tester.widget<EditableText>(_editable).showSelectionHandles,
          isTrue,
        );
      }, variant: touch);

      testWidgets('selection: a keyboard selection after a long press hides '
          'the handles', (tester) async {
        await pumpField(tester);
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
        await pumpField(tester);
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
        expect(editableState(tester).selectionOverlay, isNotNull);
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

      testWidgets('selection: a tap on a read-only field draws no handles', (
        tester,
      ) async {
        await pumpField(tester, readOnly: true);
        await tester.tap(_editable);
        await tester.pumpAndSettle();
        expect(editableState(tester).selectionOverlay, isNotNull);
        expect(handlesShown(tester), isFalse);
      }, variant: touch);

      testWidgets('selection: a long press on the text of a read-only field '
          'still selects it', (tester) async {
        final controller = TextEditingController(text: 'hello world');
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          _localizedHost(
            StratumTextInput(controller: controller, readOnly: true),
          ),
        );
        await tester.longPressAt(
          tester.getTopLeft(_editable) + const Offset(10, 8),
        );
        await tester.pumpAndSettle();
        expect(controller.selection.textInside(controller.text), 'hello');
        expect(handlesShown(tester), isTrue);
      }, variant: touch);

      testWidgets('selection: the clear button hides the handles a tap drew', (
        tester,
      ) async {
        final controller = TextEditingController(text: 'hello world');
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          _localizedHost(
            StratumTextInput(controller: controller, isClearable: true),
          ),
        );
        await tester.tap(_editable);
        await tester.pumpAndSettle();
        expect(
          tester.widget<EditableText>(_editable).showSelectionHandles,
          isTrue,
        );
        await tester.tap(find.byType(ClearButton));
        await tester.pumpAndSettle();
        expect(controller.text, isEmpty);
        expect(
          tester.widget<EditableText>(_editable).showSelectionHandles,
          isFalse,
        );
      }, variant: touch);

      testWidgets('selection: a field that turns disabled after a long press '
          'draws no handles', (tester) async {
        final controller = TextEditingController(text: 'hello world');
        addTearDown(controller.dispose);
        Widget field({required bool disabled}) => _localizedHost(
          StratumTextInput(controller: controller, disabled: disabled),
        );
        await tester.pumpWidget(field(disabled: false));
        await tester.longPress(_editable);
        await tester.pumpAndSettle();
        expect(handlesShown(tester), isTrue);
        expect(
          tester.widget<EditableText>(_editable).showSelectionHandles,
          isTrue,
        );
        await tester.pumpWidget(field(disabled: true));
        await tester.pumpAndSettle();
        expect(
          tester.widget<EditableText>(_editable).showSelectionHandles,
          isFalse,
        );
      }, variant: touch);
    });

    testWidgets(
      'selection: a field under an ancestor that turns disabled '
      'after a long press draws no handles',
      (tester) async {
        final controller = TextEditingController(text: 'hello world');
        addTearDown(controller.dispose);
        Widget field({required bool disabled}) => _localizedHost(
          StratumDisabledScope(
            disabled: disabled,
            child: StratumTextInput(controller: controller),
          ),
        );
        await tester.pumpWidget(field(disabled: false));
        await tester.longPress(_editable);
        await tester.pumpAndSettle();
        expect(
          tester.widget<EditableText>(_editable).showSelectionHandles,
          isTrue,
        );
        await tester.pumpWidget(field(disabled: true));
        await tester.pumpAndSettle();
        expect(
          tester.widget<EditableText>(_editable).showSelectionHandles,
          isFalse,
        );
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.android,
        TargetPlatform.iOS,
      }),
    );

    testWidgets('disabled: under a fading ancestor the value, the '
        'placeholder, and the mark paint their enabled alpha under that one '
        'fade', (tester) async {
      Widget field(StratumTextInput input) =>
          _host(StratumDisabled(disabled: true, opacity: 0.5, child: input));
      double painted(Color color, Finder part) =>
          color.a * _opacityAbove(tester, part);
      await tester.pumpWidget(
        field(
          const StratumTextInput(placeholder: _placeholder, isRequired: true),
        ),
      );
      expect(
        painted(_placeholderColor(tester), find.text(_placeholder)),
        moreOrLessEquals(_text.secondary.a * 0.5),
      );
      expect(
        painted(_markColor(tester), find.text(_requiredMark)),
        moreOrLessEquals(_text.secondary.a * 0.5),
      );
      final controller = TextEditingController(text: 'ann');
      addTearDown(controller.dispose);
      await tester.pumpWidget(field(StratumTextInput(controller: controller)));
      expect(
        painted(_valueColor(tester), _editable),
        moreOrLessEquals(_text.primary.a * 0.5),
      );
    });

    testWidgets('controller: a field whose app controller is dropped keeps '
        'its text', (tester) async {
      final first = TextEditingController(text: 'ann');
      final second = TextEditingController(text: 'bob');
      addTearDown(first.dispose);
      addTearDown(second.dispose);
      String shown() => tester.widget<EditableText>(_editable).controller.text;
      await tester.pumpWidget(_host(StratumTextInput(controller: first)));
      await tester.pumpWidget(_host(const StratumTextInput()));
      expect(shown(), 'ann');
      await tester.pumpWidget(_host(StratumTextInput(controller: second)));
      await tester.pumpWidget(_host(const StratumTextInput()));
      expect(shown(), 'bob');
    });

    group('loading', () {
      Finder spinner() => find.byType(StratumSpinnerIndeterminate);

      double opacityAboveSpinner(WidgetTester tester) =>
          _opacityAbove(tester, spinner());

      int nodeCount(SemanticsNode node) {
        var count = 1;
        node.visitChildren((child) {
          count += nodeCount(child);
          return true;
        });
        return count;
      }

      testWidgets("loading: the spinner takes the clear button's place and "
          'the clear button hides', (tester) async {
        final controller = TextEditingController(text: 'ann@example.com');
        addTearDown(controller.dispose);
        Widget field({required bool loading}) => _host(
          StratumTextInput(
            controller: controller,
            isClearable: true,
            loading: loading,
          ),
        );
        await tester.pumpWidget(field(loading: false));
        expect(spinner(), findsNothing);
        expect(find.byType(ClearButton), findsOneWidget);
        await tester.pumpWidget(field(loading: true));
        expect(spinner(), findsOneWidget);
        expect(find.byType(ClearButton), findsNothing);
        final metrics = StratumTextInputMetrics.of(WidgetSize.medium);
        expect(tester.getSize(spinner()), Size.square(metrics.spinnerSize));
      });

      testWidgets('loading: loading ends and the clear button returns', (
        tester,
      ) async {
        final controller = TextEditingController(text: 'ann@example.com');
        addTearDown(controller.dispose);
        Widget field({required bool loading}) => _host(
          StratumTextInput(
            controller: controller,
            isClearable: true,
            loading: loading,
          ),
        );
        await tester.pumpWidget(field(loading: true));
        await tester.pumpWidget(field(loading: false));
        expect(spinner(), findsNothing);
        expect(find.byType(ClearButton), findsOneWidget);
      });

      for (final (size, end) in [
        (WidgetSize.small, 2.0),
        (WidgetSize.medium, 4.0),
        (WidgetSize.large, 8.0),
      ]) {
        testWidgets('loading: the ${size.name} spinner sits ${end}px from the '
            'box end', (tester) async {
          await tester.pumpWidget(
            _host(StratumTextInput(size: size, loading: true)),
          );
          expect(
            tester.getTopRight(_box).dx - tester.getTopRight(spinner()).dx,
            end,
          );
          final metrics = StratumTextInputMetrics.of(size);
          expect(tester.getSize(spinner()), Size.square(metrics.spinnerSize));
        });
      }

      testWidgets('loading: an empty field shows the spinner too', (
        tester,
      ) async {
        await tester.pumpWidget(
          _host(
            const StratumTextInput(
              isClearable: true,
              isRequired: true,
              loading: true,
            ),
          ),
        );
        expect(spinner(), findsOneWidget);
        expect(find.text(_requiredMark), findsNothing);
      });

      testWidgets('loading: typing reaches onChanged and the value', (
        tester,
      ) async {
        final controller = TextEditingController();
        addTearDown(controller.dispose);
        final changes = <String>[];
        await tester.pumpWidget(
          _host(
            StratumTextInput(
              controller: controller,
              loading: true,
              onChanged: changes.add,
            ),
          ),
        );
        await tester.enterText(_editable, 'ann');
        await tester.pump();
        expect(controller.text, 'ann');
        expect(changes, ['ann']);
      });

      for (final (label, loadingLabel, expected) in [
        (_label, null, '$_label\nLoading'),
        (_label, 'Checking', '$_label\nChecking'),
        (null, null, 'Loading'),
      ]) {
        testWidgets('semantics: a loading field with label $label and '
            'loading label $loadingLabel reads label then loading words', (
          tester,
        ) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(
            _host(
              StratumTextInput(
                label: label,
                loadingLabel: loadingLabel,
                loading: true,
              ),
            ),
          );
          expect(tester.getSemantics(_editable).label, expected);
          handle.dispose();
        });
      }

      testWidgets('semantics: a required field keeps its required flag while '
          'loading, and the busy words are no live region', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _host(
            const StratumTextInput(
              label: _label,
              isRequired: true,
              loading: true,
            ),
          ),
        );
        expect(
          tester.getSemantics(_editable),
          isSemantics(
            label: '$_label\nLoading',
            hasRequiredState: true,
            isRequired: true,
            isLiveRegion: false,
          ),
        );
        handle.dispose();
      });

      testWidgets('semantics: the spinner adds no node to the tree', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        int count() => nodeCount(
          tester
              .binding
              .renderViews
              .single
              .owner!
              .semanticsOwner!
              .rootSemanticsNode!,
        );
        await tester.pumpWidget(_host(const StratumTextInput(label: _label)));
        final idle = count();
        expect(_fieldNode(tester).label, _label);
        await tester.pumpWidget(
          _host(const StratumTextInput(label: _label, loading: true)),
        );
        expect(spinner(), findsOneWidget);
        expect(count(), idle);
        handle.dispose();
      });

      testWidgets('disabled: the spinner fades once with the whole field', (
        tester,
      ) async {
        await tester.pumpWidget(
          _host(const StratumTextInput(disabled: true, loading: true)),
        );
        expect(opacityAboveSpinner(tester), 0.5);
      });

      testWidgets('disabled: a fading ancestor is the only fade on the '
          'spinner', (tester) async {
        await tester.pumpWidget(
          _host(
            const StratumDisabled(
              disabled: true,
              opacity: 0.5,
              child: StratumTextInput(loading: true),
            ),
          ),
        );
        expect(opacityAboveSpinner(tester), 0.5);
      });

      testWidgets('disabled: an enabled field draws the spinner at full '
          'opacity', (tester) async {
        await tester.pumpWidget(_host(const StratumTextInput(loading: true)));
        expect(opacityAboveSpinner(tester), 1);
      });
    });

    group('item gap', () {
      for (final (name, size, gap) in [
        ('large', WidgetSize.large, 12.0),
        ('medium', WidgetSize.medium, 10.0),
        ('small', WidgetSize.small, 8.0),
      ]) {
        testWidgets('at $name the value ends $gap before the part after it', (
          tester,
        ) async {
          await tester.pumpWidget(_host(StratumTextInput(size: size)));
          expect(
            _valueSlot(tester).right - tester.getRect(_editable).right,
            moreOrLessEquals(gap),
          );
        });
      }
    });

    group('clear button', () {
      Finder clearButton() => find.byType(ClearButton);

      for (final (name, size) in [
        ('large', WidgetSize.large),
        ('medium', WidgetSize.medium),
        ('small', WidgetSize.small),
      ]) {
        testWidgets('inset: at $name the button sits 4 from the box end', (
          tester,
        ) async {
          final controller = TextEditingController(text: 'ann');
          addTearDown(controller.dispose);
          await tester.pumpWidget(
            _host(
              StratumTextInput(
                controller: controller,
                size: size,
                isClearable: true,
              ),
            ),
          );
          expect(
            tester.getRect(_box).right - tester.getRect(clearButton()).right,
            moreOrLessEquals(4),
          );
        });
      }

      for (final platform in [
        TargetPlatform.iOS,
        TargetPlatform.android,
        TargetPlatform.macOS,
      ]) {
        for (final (name, size, customHeight) in [
          ('large', WidgetSize.large, null),
          ('medium', WidgetSize.medium, null),
          ('small', WidgetSize.small, null),
          ('a short custom height', WidgetSize.small, 24.0),
        ]) {
          testWidgets('target size: at $name on ${platform.name} the clear '
              'button takes the field tap extent inside the box', (
            tester,
          ) async {
            debugDefaultTargetPlatformOverride = platform;
            addTearDown(() => debugDefaultTargetPlatformOverride = null);
            final handle = tester.ensureSemantics();
            var cleared = 0;
            final controller = TextEditingController();
            addTearDown(controller.dispose);
            await tester.pumpWidget(
              _host(
                StratumTextInput(
                  controller: controller,
                  size: size,
                  customHeight: customHeight,
                  isClearable: true,
                  onCleared: () => cleared++,
                ),
              ),
            );
            Future<void> tapAndRefill(Offset point) async {
              controller.text = 'ann';
              await tester.pump();
              await tester.tapAt(point);
              await tester.pump(const Duration(milliseconds: 500));
            }

            controller.text = 'ann';
            await tester.pump();
            final box = tester.getRect(_box);
            final drawn = tester.getRect(clearButton());
            final extent = fieldTargetExtent(
              step: size,
              platform: platform,
              boxHeight: box.height,
            );
            final host = tester.renderObject<RenderBox>(
              find.byType(FieldTargetHost),
            );
            final area = tester
                .renderObject<RenderFieldTarget>(find.byType(FieldTarget))
                .hitRectIn(host)
                .shift(box.topLeft);
            expect(
              area.size,
              Size.square(extent > drawn.width ? extent : drawn.width),
            );
            expect(area.center.dy, moreOrLessEquals(drawn.center.dy));
            expect(box.contains(area.topLeft), isTrue);
            expect(
              box.contains(area.bottomRight - const Offset(.1, .1)),
              isTrue,
            );
            for (final point in [
              area.topLeft + const Offset(1, 1),
              area.topRight + const Offset(-1, 1),
              area.bottomLeft + const Offset(1, -1),
              area.bottomRight + const Offset(-1, -1),
            ]) {
              cleared = 0;
              await tapAndRefill(point);
              expect(cleared, 1, reason: '$point');
            }
            final above = Offset(area.center.dx, area.top - 1);
            if (above.dy > box.top) {
              cleared = 0;
              await tapAndRefill(above);
              expect(cleared, 0);
            }
            await expectLater(
              tester,
              meetsGuideline(
                const MinimumTapTargetGuideline(size: Size(24, 24), link: ''),
              ),
            );
            handle.dispose();
          });
        }
      }

      for (final direction in TextDirection.values) {
        testWidgets('target size: under ${direction.name} text a tap inside '
            'the extended area clears a large field and a tap 1 px above the '
            'box misses', (tester) async {
          debugDefaultTargetPlatformOverride = TargetPlatform.android;
          addTearDown(() => debugDefaultTargetPlatformOverride = null);
          var cleared = 0;
          final controller = TextEditingController(text: 'ann');
          addTearDown(controller.dispose);
          await tester.pumpWidget(
            _host(
              Directionality(
                textDirection: direction,
                child: StratumTextInput(
                  controller: controller,
                  size: WidgetSize.large,
                  isClearable: true,
                  onCleared: () => cleared++,
                ),
              ),
            ),
          );
          final box = tester.getRect(_box);
          final drawn = tester.getRect(clearButton());
          final area = tester
              .renderObject<RenderFieldTarget>(find.byType(FieldTarget))
              .hitRectIn(
                tester.renderObject<RenderBox>(find.byType(FieldTargetHost)),
              )
              .shift(box.topLeft);
          await tester.tapAt(Offset(area.center.dx, box.top - 1));
          await tester.pump(const Duration(milliseconds: 500));
          expect(cleared, 0);
          final point = [
            area.centerLeft + const Offset(1, 0),
            area.centerRight - const Offset(1, 0),
          ].firstWhere((point) => !drawn.contains(point));
          await tester.tapAt(point);
          await tester.pump(const Duration(milliseconds: 500));
          expect(cleared, 1, reason: '$point');
        });
      }

      testWidgets('target size: once the value is cleared a tap where the '
          'clear button was no longer clears and reaches the text', (
        tester,
      ) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.android;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        var cleared = 0;
        final controller = TextEditingController(text: 'ann');
        final focusNode = FocusNode();
        addTearDown(controller.dispose);
        addTearDown(focusNode.dispose);
        await tester.pumpWidget(
          _host(
            StratumTextInput(
              controller: controller,
              focusNode: focusNode,
              size: WidgetSize.large,
              isClearable: true,
              onCleared: () => cleared++,
            ),
          ),
        );
        final box = tester.getRect(_box);
        final area = tester
            .renderObject<RenderFieldTarget>(find.byType(FieldTarget))
            .hitRectIn(
              tester.renderObject<RenderBox>(find.byType(FieldTargetHost)),
            )
            .shift(box.topLeft);
        await tester.tapAt(area.center);
        await tester.pump(const Duration(milliseconds: 500));
        expect(cleared, 1);
        expect(clearButton(), findsNothing);
        focusNode.unfocus();
        await tester.pump();
        await tester.tapAt(area.center);
        await tester.pump(const Duration(milliseconds: 500));
        expect(cleared, 1);
        expect(focusNode.hasFocus, isTrue);
      });

      testWidgets('clear: one press empties the value, keeps focus, and '
          'reports the empty value then the clear', (tester) async {
        final controller = TextEditingController(text: 'ann@example.com');
        final focusNode = FocusNode();
        addTearDown(controller.dispose);
        addTearDown(focusNode.dispose);
        final calls = <String>[];
        await tester.pumpWidget(
          _host(
            StratumTextInput(
              controller: controller,
              focusNode: focusNode,
              isClearable: true,
              onChanged: (value) => calls.add('changed:$value'),
              onCleared: () => calls.add('cleared'),
            ),
          ),
        );
        focusNode.requestFocus();
        await tester.pump();
        await tester.tap(clearButton());
        await tester.pump();
        expect(controller.text, isEmpty);
        expect(focusNode.hasFocus, isTrue);
        expect(calls, ['changed:', 'cleared']);
        expect(clearButton(), findsNothing);
      });

      testWidgets('clear: an app that moves focus in onCleared keeps that '
          'focus', (tester) async {
        final controller = TextEditingController(text: 'ann');
        final field = FocusNode();
        final next = FocusNode();
        addTearDown(controller.dispose);
        addTearDown(field.dispose);
        addTearDown(next.dispose);
        await tester.pumpWidget(
          _host(
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                StratumTextInput(
                  controller: controller,
                  focusNode: field,
                  isClearable: true,
                  onCleared: next.requestFocus,
                ),
                Focus(
                  focusNode: next,
                  child: const SizedBox.square(dimension: 1),
                ),
              ],
            ),
          ),
        );
        field.requestFocus();
        await tester.pump();
        await tester.tap(clearButton());
        await tester.pump();
        expect(next.hasFocus, isTrue);
        expect(field.hasFocus, isFalse);
      });

      testWidgets('size: a tiny field places the clear button as the small '
          'step does', (tester) async {
        final controller = TextEditingController(text: 'ann');
        addTearDown(controller.dispose);
        Future<double> endGap(WidgetSize size) async {
          await tester.pumpWidget(
            _host(
              StratumTextInput(
                controller: controller,
                size: size,
                isClearable: true,
              ),
            ),
          );
          return tester.getRect(_box).right -
              tester.getRect(clearButton()).right;
        }

        expect(await endGap(WidgetSize.tiny), await endGap(WidgetSize.small));
      });

      testWidgets('clear: it shows only while the field is clearable, '
          'enabled, and holds a value', (tester) async {
        final controller = TextEditingController();
        addTearDown(controller.dispose);
        Widget field({bool clearable = true, bool disabled = false}) => _host(
          StratumTextInput(
            controller: controller,
            isClearable: clearable,
            disabled: disabled,
          ),
        );
        await tester.pumpWidget(field());
        expect(clearButton(), findsNothing);
        controller.text = 'ann';
        await tester.pump();
        expect(clearButton(), findsOneWidget);
        await tester.pumpWidget(field(clearable: false));
        expect(clearButton(), findsNothing);
        await tester.pumpWidget(field(disabled: true));
        expect(clearButton(), findsNothing);
      });

      testWidgets('clear: a value an app sets on its controller shows the '
          'button with no focus and no hover', (tester) async {
        final controller = TextEditingController();
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          _host(StratumTextInput(controller: controller, isClearable: true)),
        );
        expect(clearButton(), findsNothing);
        controller.text = 'set in code';
        await tester.pump();
        expect(clearButton(), findsOneWidget);
        controller.clear();
        await tester.pump();
        expect(clearButton(), findsNothing);
      });

      testWidgets('clear: a read only field shows no button', (tester) async {
        final controller = TextEditingController(text: 'ann');
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          _host(
            StratumTextInput(
              controller: controller,
              isClearable: true,
              readOnly: true,
            ),
          ),
        );
        expect(clearButton(), findsNothing);
      });

      testWidgets('clear: a focused field that turns disabled hides the '
          'button in the same frame', (tester) async {
        final controller = TextEditingController(text: 'ann');
        final focusNode = FocusNode();
        addTearDown(controller.dispose);
        addTearDown(focusNode.dispose);
        Widget field({required bool disabled}) => _keyboardHost(
          StratumTextInput(
            controller: controller,
            focusNode: focusNode,
            isClearable: true,
            disabled: disabled,
          ),
        );
        await tester.pumpWidget(field(disabled: false));
        focusNode.requestFocus();
        await tester.pump();
        expect(clearButton(), findsOneWidget);
        await tester.pumpWidget(field(disabled: true));
        expect(clearButton(), findsNothing);
      });

      testWidgets('clear: a hidden text field still clears from the button', (
        tester,
      ) async {
        final controller = TextEditingController(text: 'secret');
        addTearDown(controller.dispose);
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _host(
            StratumTextInput(
              controller: controller,
              label: _label,
              isClearable: true,
              obscureText: true,
            ),
          ),
        );
        final node = _fieldNode(tester);
        expect(node, isSemantics(isObscured: true));
        expect(node.value, isNot(contains('secret')));
        await tester.tap(clearButton());
        await tester.pump();
        expect(controller.text, isEmpty);
        handle.dispose();
      });

      testWidgets('clear: a press leaves the caret alone and fires no tap '
          'on the field before it clears', (tester) async {
        final controller = TextEditingController(text: 'ann@example.com');
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          _host(StratumTextInput(controller: controller, isClearable: true)),
        );
        final seen = <String>[];
        controller.addListener(
          () => seen.add('${controller.text}|${controller.selection.start}'),
        );
        await tester.tapAt(tester.getTopLeft(_editable) + const Offset(30, 8));
        await tester.pump();
        expect(seen, isNotEmpty, reason: 'a tap on the text moves the caret');
        seen.clear();
        final press = await tester.startGesture(
          tester.getCenter(clearButton()),
        );
        await tester.pump(const Duration(milliseconds: 200));
        await press.up();
        await tester.pump();
        expect(seen, ['|0']);
      });

      for (final (name, spot) in <(String, Offset Function(Rect, Rect))>[
        (
          'end space',
          (button, box) =>
              Offset((button.right + box.right) / 2, button.center.dy),
        ),
        (
          'space above',
          (button, box) => Offset(button.center.dx, (box.top + button.top) / 2),
        ),
        (
          'space below',
          (button, box) =>
              Offset(button.center.dx, (button.bottom + box.bottom) / 2),
        ),
      ]) {
        testWidgets('clear: a tap in the $name around the clear button '
            'focuses the field', (tester) async {
          final controller = TextEditingController(text: 'ann');
          final focusNode = FocusNode();
          addTearDown(controller.dispose);
          addTearDown(focusNode.dispose);
          await tester.pumpWidget(
            _host(
              StratumTextInput(
                controller: controller,
                focusNode: focusNode,
                isClearable: true,
              ),
            ),
          );
          await tester.tapAt(
            spot(tester.getRect(clearButton()), tester.getRect(_box)),
          );
          await tester.pump();
          expect(focusNode.hasFocus, isTrue);
          expect(controller.text, 'ann');
        });
      }

      testWidgets('mouse cursor: the clear button shows its own cursor, not '
          'the text one', (tester) async {
        final controller = TextEditingController(text: 'ann');
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          _host(
            withCursorSentinel(
              StratumTextInput(controller: controller, isClearable: true),
            ),
          ),
        );
        final mouse = await _hover(tester);
        await mouse.moveTo(tester.getCenter(clearButton()));
        await tester.pump();
        expect(
          tester.binding.mouseTracker.debugDeviceActiveCursor(1),
          enabledTapCursor,
        );
      });

      testWidgets('semantics: the button reads "Clear" and the field label, '
          'and the app label replaces "Clear"', (tester) async {
        final handle = tester.ensureSemantics();
        final controller = TextEditingController(text: 'ann');
        addTearDown(controller.dispose);
        Widget field({String? clearLabel}) => _host(
          StratumTextInput(
            controller: controller,
            label: _label,
            isClearable: true,
            clearButtonLabel: clearLabel,
          ),
        );
        await tester.pumpWidget(field());
        expect(
          tester.getSemantics(find.bySemanticsLabel('Clear $_label')),
          isSemantics(label: 'Clear $_label', isButton: true),
        );
        expect(_fieldNode(tester).label, _label);
        await tester.pumpWidget(field(clearLabel: 'Remove'));
        expect(find.bySemanticsLabel('Remove $_label'), findsOneWidget);
        expect(find.bySemanticsLabel('Clear $_label'), findsNothing);
        handle.dispose();
      });

      testWidgets('semantics: with no label the button reads just "Clear"', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        final controller = TextEditingController(text: 'ann');
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          _host(StratumTextInput(controller: controller, isClearable: true)),
        );
        expect(find.bySemanticsLabel('Clear'), findsOneWidget);
        handle.dispose();
      });

      testWidgets('tab: Tab leaves the field for the next one and never '
          'stops on the button', (tester) async {
        final first = FocusNode();
        final second = FocusNode();
        final controller = TextEditingController(text: 'ann');
        addTearDown(first.dispose);
        addTearDown(second.dispose);
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          _keyboardHost(
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                StratumTextInput(
                  controller: controller,
                  focusNode: first,
                  isClearable: true,
                ),
                StratumTextInput(focusNode: second),
              ],
            ),
          ),
        );
        first.requestFocus();
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(second.hasFocus, isTrue);
        expect(first.hasFocus, isFalse);
      });

      testWidgets('tab: a keyboard user empties the field by selecting all '
          'and pressing Backspace', (tester) async {
        final controller = TextEditingController(text: 'ann@example.com');
        final focusNode = FocusNode();
        addTearDown(controller.dispose);
        addTearDown(focusNode.dispose);
        final changes = <String>[];
        await tester.pumpWidget(
          _keyboardHost(
            DefaultTextEditingShortcuts(
              child: StratumTextInput(
                controller: controller,
                focusNode: focusNode,
                isClearable: true,
                onChanged: changes.add,
              ),
            ),
          ),
        );
        focusNode.requestFocus();
        await tester.pump();
        await tester.sendKeyDownEvent(LogicalKeyboardKey.control);
        await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.control);
        await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
        await tester.pump();
        expect(controller.text, isEmpty);
        expect(changes, ['']);
      });
    });

    group('shortcut', () {
      Finder caps() => find.byType(StratumShortcutGroup);

      /// A field with a find shortcut declared above it.
      Widget field({
        String? label,
        String? helperText,
        String? errorText,
        FocusNode? focusNode,
        TextEditingController? controller,
        bool isRequired = false,
        bool loading = false,
        bool readOnly = false,
        bool disabled = false,
        bool shortcutDisabled = false,
        VoidCallback? onInvoked,
        bool focusInScope = false,
        StratumShortcutHintVisibility visibility = .always,
        Map<String, StratumShortcutOverride> overrides = const {},
        WidgetSize? size,
      }) {
        final shortcut = _findShortcut(
          disabled: shortcutDisabled,
          onInvoked: onInvoked,
        );
        return _host(
          _declared(
            declared: shortcut,
            visibility: visibility,
            overrides: overrides,
            child: FocusScope(
              autofocus: focusInScope,
              child: StratumTextInput(
                label: label,
                helperText: helperText,
                errorText: errorText,
                focusNode: focusNode,
                controller: controller,
                isRequired: isRequired,
                loading: loading,
                readOnly: readOnly,
                disabled: disabled,
                size: size ?? WidgetSize.medium,
                shortcut: shortcut,
              ),
            ),
          ),
        );
      }

      /// The gap between the box end edge and the caps' end edge.
      double endGap(WidgetTester tester) =>
          tester.getRect(_box).right - tester.getRect(caps()).right;

      for (final (size, step, gap) in [
        (WidgetSize.small, 32.0, 8.0),
        (WidgetSize.medium, 40.0, 8.0),
        (WidgetSize.large, 48.0, 12.0),
      ]) {
        testWidgets('place: an empty unfocused ${size.name} field draws the '
            'keys 16 px high, $gap px from the box end', (tester) async {
          await tester.pumpWidget(field(size: size));
          expect(caps(), findsOneWidget);
          expect(tester.getSize(caps()).height, 16);
          expect(endGap(tester), moreOrLessEquals(gap));
          expect(
            tester.getCenter(caps()).dy,
            moreOrLessEquals(tester.getCenter(_box).dy),
          );
          expect(tester.getSize(_box).height, step);
        });
      }

      testWidgets('place: the keys take the subtle look and no key handler', (
        tester,
      ) async {
        await tester.pumpWidget(field());
        final group = tester.widget<StratumShortcutGroup>(caps());
        expect(group.style, StratumShortcutStyle.subtle);
        expect(PressedKeySource.instance.hasHandler, isFalse);
      });

      testWidgets('place: the keys show command under macOS', (tester) async {
        await tester.pumpWidget(field());
        expect(tester.widget<StratumShortcutGroup>(caps()).keys, const [
          StratumKey.command(),
          StratumKey.character('K'),
        ]);
      }, variant: _macOS);

      testWidgets('place: the keys show control under Windows', (tester) async {
        await tester.pumpWidget(field());
        expect(tester.widget<StratumShortcutGroup>(caps()).keys, const [
          StratumKey.control(),
          StratumKey.character('K'),
        ]);
      }, variant: _windows);

      testWidgets('place: an override set at app setup changes the keys and '
          'the name', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          field(
            label: _label,
            overrides: {
              'find': StratumShortcutOverride.keys(const [
                StratumKey.control(),
                StratumKey.character('P'),
              ]),
            },
          ),
        );
        expect(tester.widget<StratumShortcutGroup>(caps()).keys, const [
          StratumKey.control(),
          StratumKey.character('P'),
        ]);
        expect(
          tester.getSemantics(_editable),
          isSemantics(label: '$_label, Control P', isTextField: true),
        );
        handle.dispose();
      }, variant: _macOS);

      testWidgets('place: the keys sit at the start side of a right-to-left '
          'field', (tester) async {
        final shortcut = _findShortcut();
        await tester.pumpWidget(
          _host(
            Directionality(
              textDirection: TextDirection.rtl,
              child: _declared(
                declared: shortcut,
                child: StratumTextInput(shortcut: shortcut),
              ),
            ),
          ),
        );
        expect(
          tester.getRect(caps()).left - tester.getRect(_box).left,
          moreOrLessEquals(8),
        );
      });

      testWidgets('place: the keys sit before the required mark, both '
          'showing on an empty field', (tester) async {
        await tester.pumpWidget(field(isRequired: true));
        expect(
          tester.getRect(caps()).right,
          lessThan(tester.getRect(find.text(_requiredMark)).left),
        );
        expect(caps(), findsOneWidget);
      });

      testWidgets('hide: a field with no shortcut draws no keys and raises no '
          'error', (tester) async {
        await tester.pumpWidget(_host(const StratumTextInput()));
        expect(caps(), findsNothing);
        expect(tester.takeException(), isNull);
      });

      testWidgets('hide: focus hides the keys and blur shows them again', (
        tester,
      ) async {
        final focusNode = FocusNode();
        addTearDown(focusNode.dispose);
        await tester.pumpWidget(field(focusNode: focusNode));
        expect(caps(), findsOneWidget);
        focusNode.requestFocus();
        await tester.pump();
        expect(caps(), findsNothing);
        focusNode.unfocus();
        await tester.pump();
        expect(caps(), findsOneWidget);
      });

      testWidgets('hide: a value on the controller at the start hides the '
          'keys', (tester) async {
        final controller = TextEditingController(text: 'ann');
        addTearDown(controller.dispose);
        await tester.pumpWidget(field(controller: controller));
        expect(caps(), findsNothing);
      });

      testWidgets('hide: a value set on an app controller while unfocused '
          'hides the keys, and emptying it shows them', (tester) async {
        final controller = TextEditingController();
        addTearDown(controller.dispose);
        await tester.pumpWidget(field(controller: controller));
        expect(caps(), findsOneWidget);
        controller.text = 'ann';
        await tester.pump();
        expect(caps(), findsNothing);
        controller.clear();
        await tester.pump();
        expect(caps(), findsOneWidget);
      });

      testWidgets('hide: typing hides the keys', (tester) async {
        final focusNode = FocusNode();
        addTearDown(focusNode.dispose);
        await tester.pumpWidget(field(focusNode: focusNode));
        await tester.enterText(_editable, 'a');
        focusNode.unfocus();
        await tester.pump();
        expect(caps(), findsNothing);
      });

      testWidgets('hide: under the hint visibility never the keys hide and '
          'the end slot takes no space', (tester) async {
        await tester.pumpWidget(field(visibility: .never));
        expect(caps(), findsNothing);
        expect(
          _valueClip(tester).right,
          moreOrLessEquals(_innerBox(tester).right),
        );
      });

      testWidgets('loading: an empty unfocused loading field draws the '
          'spinner then the keys', (tester) async {
        await tester.pumpWidget(field(loading: true));
        expect(find.byType(StratumSpinnerIndeterminate), findsOneWidget);
        expect(caps(), findsOneWidget);
        expect(
          tester.getRect(find.byType(StratumSpinnerIndeterminate)).right,
          lessThanOrEqualTo(tester.getRect(caps()).left),
        );
      });

      testWidgets('hide: focus hides the keys while the required mark stays', (
        tester,
      ) async {
        final focusNode = FocusNode();
        addTearDown(focusNode.dispose);
        await tester.pumpWidget(field(focusNode: focusNode, isRequired: true));
        expect(caps(), findsOneWidget);
        focusNode.requestFocus();
        await tester.pump();
        expect(caps(), findsNothing);
        expect(find.text(_requiredMark), findsOneWidget);
      });

      testWidgets('read only: an empty unfocused field still draws the '
          'keys', (tester) async {
        await tester.pumpWidget(field(readOnly: true));
        expect(caps(), findsOneWidget);
      });

      testWidgets('loading: the spinner keeps its state through the first '
          'keystroke', (tester) async {
        final controller = TextEditingController();
        addTearDown(controller.dispose);
        await tester.pumpWidget(field(controller: controller, loading: true));
        final before = tester.element(find.byType(StratumSpinnerIndeterminate));
        controller.text = 'a';
        await tester.pump();
        expect(caps(), findsNothing);
        expect(
          tester.element(find.byType(StratumSpinnerIndeterminate)),
          same(before),
        );
      });

      testWidgets('bind: a scope action that focuses the field runs on the '
          'keys once, and the keys handle no event', (tester) async {
        final focusNode = FocusNode();
        addTearDown(focusNode.dispose);
        var runs = 0;
        await tester.pumpWidget(
          field(
            focusNode: focusNode,
            focusInScope: true,
            onInvoked: () {
              runs++;
              focusNode.requestFocus();
            },
          ),
        );
        expect(PressedKeySource.instance.hasHandler, isFalse);
        await tester.sendKeyDownEvent(LogicalKeyboardKey.meta);
        await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.meta);
        await tester.pump();
        expect(runs, 1);
        expect(focusNode.hasFocus, isTrue);
        expect(caps(), findsNothing);
      }, variant: _macOS);

      testWidgets('bind: a tap on the keys focuses the field and runs no '
          'shortcut', (tester) async {
        final focusNode = FocusNode();
        addTearDown(focusNode.dispose);
        var runs = 0;
        await tester.pumpWidget(
          field(focusNode: focusNode, onInvoked: () => runs++),
        );
        await tester.tap(caps(), warnIfMissed: false);
        await tester.pump();
        expect(focusNode.hasFocus, isTrue);
        expect(runs, 0);
      }, variant: _macOS);

      testWidgets('bind: a tap on the keys of a disabled shortcut still '
          'focuses the field and runs no shortcut', (tester) async {
        final focusNode = FocusNode();
        addTearDown(focusNode.dispose);
        var runs = 0;
        await tester.pumpWidget(
          field(
            focusNode: focusNode,
            shortcutDisabled: true,
            onInvoked: () => runs++,
          ),
        );
        await tester.tap(caps(), warnIfMissed: false);
        await tester.pump();
        expect(focusNode.hasFocus, isTrue);
        expect(runs, 0);
      }, variant: _macOS);

      testWidgets('disabled: the keys draw at the disabled opacity', (
        tester,
      ) async {
        await tester.pumpWidget(field(disabled: true));
        expect(_opacityAbove(tester, caps()), 0.5);
      });

      testWidgets('disabled: a disabled shortcut draws the keys at the '
          'disabled opacity on an enabled field', (tester) async {
        await tester.pumpWidget(field(shortcutDisabled: true));
        expect(_opacityAbove(tester, caps()), 0.5);
      });

      for (final (name, disabled, shortcutDisabled) in [
        ('a disabled field', true, false),
        ('a disabled shortcut', false, true),
      ]) {
        testWidgets("disabled: $name draws the keys at the theme's disabled "
            'opacity', (tester) async {
          final shortcut = _findShortcut(disabled: shortcutDisabled);
          final theme = fakeTheme.copyWith(
            opacity: StratumOpacityTokens.fromMap({
              'disabled': 0.3,
              'scrim': fakeTheme.opacity.scrim,
              'media-plate': 0.6,
            }),
          );
          await tester.pumpWidget(
            _host(
              theme: theme,
              _declared(
                declared: shortcut,
                child: StratumTextInput(disabled: disabled, shortcut: shortcut),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(_opacityAbove(tester, caps()), closeTo(0.3, 1e-9));
        });
      }

      testWidgets('disabled: a fading ancestor is the only fade on the '
          'keys', (tester) async {
        final shortcut = _findShortcut();
        await tester.pumpWidget(
          _host(
            _declared(
              declared: shortcut,
              child: StratumDisabled(
                disabled: true,
                opacity: 0.5,
                child: StratumTextInput(shortcut: shortcut),
              ),
            ),
          ),
        );
        expect(_opacityAbove(tester, caps()), 0.5);
      });

      testWidgets('disabled: an enabled field draws the keys at full '
          'opacity', (tester) async {
        await tester.pumpWidget(field());
        expect(_opacityAbove(tester, caps()), 1);
      });

      testWidgets(
        'screen reader: the name is the label then the key phrase after '
        'a comma, also once focus hides the keys',
        (tester) async {
          final handle = tester.ensureSemantics();
          final focusNode = FocusNode();
          addTearDown(focusNode.dispose);
          await tester.pumpWidget(field(label: _label, focusNode: focusNode));
          expect(
            tester.getSemantics(_editable),
            isSemantics(label: '$_label, Command K', isTextField: true),
          );
          focusNode.requestFocus();
          await tester.pump();
          expect(caps(), findsNothing);
          expect(
            tester.getSemantics(_editable),
            isSemantics(label: '$_label, Command K', isTextField: true),
          );
          handle.dispose();
        },
        variant: _macOS,
      );

      testWidgets('screen reader: the name keeps the key phrase once a value '
          'hides the keys', (tester) async {
        final handle = tester.ensureSemantics();
        final controller = TextEditingController(text: 'ann');
        addTearDown(controller.dispose);
        await tester.pumpWidget(field(label: _label, controller: controller));
        expect(caps(), findsNothing);
        expect(
          tester.getSemantics(_editable),
          isSemantics(
            label: '$_label, Command K',
            value: 'ann',
            isTextField: true,
          ),
        );
        handle.dispose();
      }, variant: _macOS);

      testWidgets('screen reader: the name reads control under Windows', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(field(label: _label));
        expect(
          tester.getSemantics(_editable),
          isSemantics(label: '$_label, Control K', isTextField: true),
        );
        handle.dispose();
      }, variant: _windows);

      testWidgets(
        'screen reader: a field with no label reads the key phrase as '
        'its name',
        (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(field());
          expect(
            tester.getSemantics(_editable),
            isSemantics(label: 'Command K', isTextField: true),
          );
          handle.dispose();
        },
        variant: _macOS,
      );

      testWidgets(
        'screen reader: under the hint visibility never the name holds '
        'no key names',
        (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(field(label: _label, visibility: .never));
          expect(
            tester.getSemantics(_editable),
            isSemantics(label: _label, isTextField: true),
          );
          handle.dispose();
        },
        variant: _macOS,
      );

      testWidgets(
        'screen reader: the hint still reads the helper text, and the '
        'status message in its place',
        (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(
            field(label: _label, helperText: 'We never share it'),
          );
          expect(
            tester.getSemantics(_editable),
            isSemantics(
              label: '$_label, Command K',
              hint: 'We never share it',
              isTextField: true,
            ),
          );
          await tester.pumpWidget(
            field(
              label: _label,
              helperText: 'We never share it',
              errorText: 'Enter a valid email',
            ),
          );
          expect(
            tester.getSemantics(_editable),
            isSemantics(
              label: '$_label, Command K',
              hint: 'Enter a valid email',
              isTextField: true,
            ),
          );
          handle.dispose();
        },
        variant: _macOS,
      );

      testWidgets(
        'screen reader: a disabled field reads the key phrase after its '
        'name and reads as disabled',
        (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(field(label: _label, disabled: true));
          expect(
            tester.getSemantics(_editable),
            isSemantics(
              label: '$_label, Command K',
              isTextField: true,
              hasEnabledState: true,
              isEnabled: false,
            ),
          );
          handle.dispose();
        },
        variant: _macOS,
      );

      testWidgets('screen reader: the keys add no node of their own', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(field(label: _label));
        expect(
          find.ancestor(of: caps(), matching: find.byType(ExcludeSemantics)),
          findsWidgets,
        );
        expect(find.bySemanticsLabel('Command K'), findsNothing);
        handle.dispose();
      });

      testWidgets(
        'the tooltip trigger above hears the shown shortcut while the '
        'name carries the key phrase',
        (tester) async {
          final shown = ShownShortcuts();
          addTearDown(shown.dispose);
          final focusNode = FocusNode();
          addTearDown(focusNode.dispose);
          final controller = TextEditingController();
          addTearDown(controller.dispose);
          Widget under({StratumShortcutHintVisibility? visibility}) =>
              ShownShortcutsScope(
                shortcuts: shown,
                child: field(
                  focusNode: focusNode,
                  controller: controller,
                  visibility: visibility ?? .always,
                ),
              );

          await tester.pumpWidget(under());
          await tester.pump();
          expect(shown.shows('find'), isTrue);

          focusNode.requestFocus();
          await tester.pump();
          await tester.pump();
          expect(shown.shows('find'), isTrue);

          focusNode.unfocus();
          await tester.pump();
          await tester.pump();
          expect(shown.shows('find'), isTrue);

          controller.text = 'ann';
          await tester.pump();
          await tester.pump();
          expect(shown.shows('find'), isTrue);

          controller.clear();
          await tester.pump();
          await tester.pump();
          await tester.pumpWidget(under(visibility: .never));
          await tester.pump();
          expect(shown.shows('find'), isFalse);
        },
      );
    });

    group('in a row', () {
      testWidgets('a field with no custom width in a parent of unbounded '
          'width throws a clear error', (tester) async {
        await tester.pumpWidget(
          _host(const Row(children: [StratumTextInput()])),
        );
        expect(
          tester.takeException(),
          isA<FlutterError>().having(
            (error) => error.toString(),
            'message',
            contains('unbounded width'),
          ),
        );
      });

      testWidgets('an unlabelled field in a baseline-aligned row lines its '
          'value up with the text beside it', (tester) async {
        const beside = 'Name';
        await tester.pumpWidget(
          _host(
            const Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(beside, style: TextStyle(fontSize: 48)),
                Expanded(child: StratumTextInput(placeholder: _placeholder)),
              ],
            ),
          ),
        );
        final besideBaseline = _baseline(
          tester.renderObject(find.text(beside)),
        );
        final valueBaseline = _baseline(tester.renderObject(_editable));
        expect(valueBaseline, moreOrLessEquals(besideBaseline));
        expect(_baseline(_row(tester)), moreOrLessEquals(valueBaseline));
      });
    });
  });

  group('StratumTextInput scrollbar', () {
    final value = 'wwwwwwwwwwwwwwwwwwww wwwwwwwwww ' * 8;

    TextEditingController valued() {
      final controller = TextEditingController(text: value);
      addTearDown(controller.dispose);
      return controller;
    }

    for (final look in StratumScrollbarLook.values) {
      for (final direction in TextDirection.values) {
        testWidgets('the ${look.name} bar of a multi-line field leaves every '
            'line clear in $direction and moves no part beside the value', (
          tester,
        ) async {
          final controller = valued();
          await tester.pumpWidget(
            _barHost(
              look: StratumScrollbarLook.custom,
              controller: controller,
              textDirection: direction,
            ),
          );
          await tester.pumpAndSettle();
          final beside = _besideValue(tester);

          await tester.pumpWidget(
            _barHost(
              look: look,
              controller: controller,
              textDirection: direction,
            ),
          );
          await tester.pumpAndSettle();

          expect(_barPainters, findsOneWidget);
          final bar = tester.getRect(_barPainters);
          final thickness = StratumScrollbarMetrics.of(look).barThickness;
          final painter =
              tester.widget<CustomPaint>(_barPainters).foregroundPainter!
                  as ScrollbarPainter;
          final thumb = _barPoints(tester, look).thumb - bar.topLeft;
          expect(
            painter.hitTestOnlyThumbInteractive(
              direction == TextDirection.ltr
                  ? thumb
                  : Offset(bar.width - thumb.dx, thumb.dy),
              PointerDeviceKind.mouse,
            ),
            isTrue,
          );
          final editable = tester.getRect(_editable);
          expect((bar.top, bar.bottom), (editable.top, editable.bottom));
          if (direction == TextDirection.ltr) {
            expect(editable.right, lessThanOrEqualTo(bar.right - thickness));
          } else {
            expect(editable.left, greaterThanOrEqualTo(bar.left + thickness));
          }
          for (final glyphs in _glyphBoxes(tester, value)) {
            if (direction == TextDirection.ltr) {
              expect(glyphs.right, lessThanOrEqualTo(bar.right - thickness));
            } else {
              expect(glyphs.left, greaterThanOrEqualTo(bar.left + thickness));
            }
          }
          expect(_besideValue(tester), beside);
        });
      }
    }

    for (final look in const [
      StratumScrollbarLook.macOs,
      StratumScrollbarLook.windows,
    ]) {
      testWidgets('a touch platform gives the ${look.name} look no bar and no '
          'room', (tester) async {
        final controller = valued();
        Future<Rect> editableRect(StratumScrollbarLook look) async {
          await tester.pumpWidget(
            _barHost(
              look: look,
              controller: controller,
              platform: TargetPlatform.iOS,
            ),
          );
          await tester.pumpAndSettle();
          return tester.getRect(_editable);
        }

        final plain = await editableRect(StratumScrollbarLook.custom);
        expect(await editableRect(look), plain);
        expect(_barPainters, findsNothing);
      });

      testWidgets(
        'a one-line field takes no room under the ${look.name} look',
        (tester) async {
          final controller = valued();
          Future<Rect> editableRect(StratumScrollbarLook look) async {
            await tester.pumpWidget(
              _barHost(look: look, controller: controller, maxLines: 1),
            );
            await tester.pumpAndSettle();
            return tester.getRect(_editable);
          }

          final plain = await editableRect(StratumScrollbarLook.custom);
          expect(await editableRect(look), plain);
        },
      );
    }

    for (final look in StratumScrollbarLook.values) {
      testWidgets('turning a field off under the ${look.name} look moves no '
          'line and paints no bar', (tester) async {
        final controller = valued();
        await tester.pumpWidget(
          _barHost(look: look, controller: controller, clearable: false),
        );
        await tester.pumpAndSettle();
        final enabled = tester.getRect(_editable);
        expect(_barInk(tester), isNotEmpty);
        expect(
          windowsArrowPainters,
          findsNWidgets(look == StratumScrollbarLook.windows ? 2 : 0),
        );

        await tester.pumpWidget(
          _barHost(
            look: look,
            controller: controller,
            clearable: false,
            disabled: true,
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.getRect(_editable), enabled);
        expect(_barInk(tester), isEmpty);
        expect(windowsArrowPainters, findsNothing);
      });
    }

    for (final look in StratumScrollbarLook.values) {
      testWidgets('mouse cursor: over the ${look.name} bar of a multi-line '
          'field the arrow shows, over the text the text cursor, and disabled '
          'both show the forbidden cursor', (tester) async {
        final controller = valued();
        Widget host({required bool disabled}) => withCursorSentinel(
          _barHost(look: look, controller: controller, disabled: disabled),
        );
        await tester.pumpWidget(host(disabled: false));
        await tester.pumpAndSettle();
        final points = _barPoints(tester, look);
        final onBar = [points.thumb, points.track, ...points.arrows];
        final onText = tester.getRect(_editable).topLeft + const Offset(4, 4);

        for (final at in onBar) {
          expect(await cursorAt(tester, at), SystemMouseCursors.basic);
        }
        expect(await cursorAt(tester, onText), SystemMouseCursors.text);

        await tester.pumpWidget(host(disabled: true));
        await tester.pumpAndSettle();
        for (final at in [...onBar, onText]) {
          expect(await cursorAt(tester, at), SystemMouseCursors.forbidden);
        }
      });

      testWidgets('pointer and drag: a press on the ${look.name} track pages '
          'the value, focused or not, and leaves the selection', (
        tester,
      ) async {
        final controller = TextEditingController(text: value * 4);
        addTearDown(controller.dispose);
        await tester.pumpWidget(_barHost(look: look, controller: controller));
        await tester.pumpAndSettle();
        final position = _valuePosition(tester);
        expect(
          position.maxScrollExtent,
          greaterThan(position.viewportDimension),
        );
        final unfocused = controller.selection;

        await _holdMouse(tester, _barPoints(tester, look).track);

        expect(_valuePosition(tester).pixels, position.viewportDimension);
        expect(controller.selection, unfocused);

        await tester.showKeyboard(_editable);
        controller.selection = const TextSelection.collapsed(offset: 0);
        await tester.pumpAndSettle();
        _valuePosition(tester).jumpTo(0);
        await tester.pumpAndSettle();

        await _holdMouse(tester, _barPoints(tester, look).track);

        expect(_valuePosition(tester).pixels, position.viewportDimension);
        expect(controller.selection, const TextSelection.collapsed(offset: 0));
      });

      testWidgets('pointer and drag: a press or a drag where the ${look.name} '
          'bar was moves nothing in a disabled field', (tester) async {
        final controller = valued();
        Widget host({required bool disabled}) =>
            _barHost(look: look, controller: controller, disabled: disabled);
        await tester.pumpWidget(host(disabled: false));
        await tester.pumpAndSettle();
        final points = _barPoints(tester, look);
        final position = _valuePosition(tester);
        await _dragMouse(tester, points.thumb, const Offset(0, 20));
        expect(position.pixels, greaterThan(0));
        position.jumpTo(0);
        await tester.pumpWidget(host(disabled: true));
        await tester.pumpAndSettle();
        final selection = controller.selection;

        for (final at in [points.track, ...points.arrows]) {
          await _holdMouse(tester, at);
        }
        await _dragMouse(tester, points.thumb, const Offset(0, 20));

        expect(_valuePosition(tester).pixels, 0);
        expect(controller.selection, selection);
      });
    }

    for (final look in const [
      StratumScrollbarLook.custom,
      StratumScrollbarLook.windows,
    ]) {
      testWidgets('text scale: at twice the text size no line meets the '
          '${look.name} bar, which is as tall as the lines', (tester) async {
        // No space in the value, so no trailing one hangs past its line.
        final text = 'w' * 200;
        final controller = TextEditingController(text: text);
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          _barHost(look: look, controller: controller, scale: 2),
        );
        await tester.pumpAndSettle();

        final bar = tester.getRect(_barPainters);
        final editable = tester.getRect(_editable);
        final edge = bar.right - StratumScrollbarMetrics.of(look).barThickness;
        expect((bar.top, bar.bottom), (editable.top, editable.bottom));
        for (final glyphs in _glyphBoxes(tester, text)) {
          expect(glyphs.right, lessThanOrEqualTo(edge));
        }
        expect(tester.takeException(), isNull);
      });

      testWidgets('screen reader: the ${look.name} bar adds no node to the '
          'field', (tester) async {
        final handle = tester.ensureSemantics();
        final controller = valued();
        Future<List<String>> read(ScrollBehavior behavior) async {
          await tester.pumpWidget(
            _barHost(look: look, controller: controller, behavior: behavior),
          );
          await tester.pumpAndSettle();
          return _readNodes(tester);
        }

        final without = await read(const _NoBarBehavior());
        expect(_barPainters, findsNothing);
        final withBar = await read(const MaterialScrollBehavior());
        expect(_barPainters, findsOneWidget);

        expect(withBar, without);
        handle.dispose();
      });
    }

    for (final (look, platform) in const [
      (StratumScrollbarLook.macOs, TargetPlatform.macOS),
      (StratumScrollbarLook.windows, TargetPlatform.windows),
    ]) {
      testWidgets(
        'pointer and drag: a mouse on the ${look.name} bar of a focused field '
        'scrolls and keeps focus, selection, and value',
        (tester) async {
          final controller = TextEditingController(text: value * 4);
          addTearDown(controller.dispose);
          await tester.pumpWidget(
            TapRegionSurface(
              child: ColoredBox(
                color: const Color(0x00000000),
                child: _barHost(
                  look: look,
                  platform: platform,
                  controller: controller,
                ),
              ),
            ),
          );
          await tester.showKeyboard(_editable);
          const selection = TextSelection(baseOffset: 0, extentOffset: 4);
          controller.selection = selection;
          await tester.pumpAndSettle();
          final focusNode = tester.widget<EditableText>(_editable).focusNode;
          final points = _barPoints(tester, look);

          for (final press in [
            () => _holdMouse(tester, points.track),
            () => _dragMouse(tester, points.thumb, const Offset(0, 20)),
            if (points.arrows.isNotEmpty)
              () => _holdMouse(tester, points.arrows.last),
          ]) {
            _valuePosition(tester).jumpTo(0);
            await tester.pumpAndSettle();
            await press();

            expect(focusNode.hasFocus, isTrue);
            expect(controller.selection, selection);
            expect(controller.text, value * 4);
            expect(_valuePosition(tester).pixels, greaterThan(0));
          }

          await _holdMouse(tester, const Offset(1, 1));
          expect(focusNode.hasFocus, isFalse);
        },
        variant: TargetPlatformVariant.only(platform),
      );
    }

    testWidgets('a click in the room above or below the lines of a field with '
        'a bar focuses it', (tester) async {
      await tester.pumpWidget(
        _barHost(look: StratumScrollbarLook.macOs, controller: valued()),
      );
      await tester.pumpAndSettle();
      final lines = tester.getRect(_editable);
      final focusNode = tester.widget<EditableText>(_editable).focusNode;

      for (final y in [lines.top - 2, lines.bottom + 2]) {
        focusNode.unfocus();
        await tester.pumpAndSettle();
        await _holdMouse(tester, Offset(lines.left + 30, y));

        expect(focusNode.hasFocus, isTrue);
      }
    });

    testWidgets('a double click across the top edge of the lines selects the '
        'word', (tester) async {
      final controller = TextEditingController(text: 'alpha\nbeta\ngamma\nd');
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _barHost(look: StratumScrollbarLook.macOs, controller: controller),
      );
      await tester.pumpAndSettle();
      final edge = tester.getRect(_editable).topLeft + const Offset(20, 0);

      await tester.tapAt(
        edge - const Offset(0, 1),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump(const Duration(milliseconds: 60));
      await tester.tapAt(
        edge + const Offset(0, 1),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();

      expect(
        controller.selection,
        const TextSelection(baseOffset: 0, extentOffset: 5),
      );
    });

    testWidgets('an unfocused multi-line field scrolls its own lines by '
        'trackpad', (tester) async {
      await tester.pumpWidget(
        _barHost(look: StratumScrollbarLook.custom, controller: valued()),
      );
      await tester.pumpAndSettle();
      final center = tester.getCenter(_editable);
      final pointer = TestPointer(1, PointerDeviceKind.trackpad);

      await tester.sendEventToBinding(pointer.panZoomStart(center));
      for (var i = 1; i <= 6; i++) {
        await tester.sendEventToBinding(
          pointer.panZoomUpdate(center, pan: Offset(0, -10.0 * i)),
        );
        await tester.pump();
      }
      await tester.sendEventToBinding(pointer.panZoomEnd());
      await tester.pumpAndSettle();

      expect(
        tester.widget<EditableText>(_editable).focusNode.hasFocus,
        isFalse,
      );
      expect(_valuePosition(tester).pixels, greaterThan(0));
    });

    testWidgets('in a scrolling page the wheel scrolls the value and, at '
        'either end of it, the page', (tester) async {
      final page = ScrollController();
      addTearDown(page.dispose);
      await tester.pumpWidget(
        _barHost(
          look: StratumScrollbarLook.custom,
          controller: valued(),
          page: page,
        ),
      );
      await tester.pumpAndSettle();
      page.jumpTo(50);
      await tester.pumpAndSettle();
      Future<void> wheel(double by) async {
        await tester.sendEventToBinding(
          PointerScrollEvent(
            position: tester.getCenter(_editable),
            scrollDelta: Offset(0, by),
          ),
        );
        await tester.pumpAndSettle();
      }

      final end = _valuePosition(tester).maxScrollExtent;
      await wheel(10);
      expect((_valuePosition(tester).pixels, page.offset), (10, 50));

      _valuePosition(tester).jumpTo(end);
      await tester.pumpAndSettle();
      await wheel(10);
      expect((_valuePosition(tester).pixels, page.offset), (end, 60));

      _valuePosition(tester).jumpTo(0);
      await tester.pumpAndSettle();
      await wheel(-10);
      expect((_valuePosition(tester).pixels, page.offset), (0, 50));
    });

    testWidgets('an unfocused multi-line field scrolls its own lines by '
        'wheel', (tester) async {
      await tester.pumpWidget(
        _barHost(look: StratumScrollbarLook.custom, controller: valued()),
      );
      await tester.pumpAndSettle();

      await tester.sendEventToBinding(
        PointerScrollEvent(
          position: tester.getCenter(_editable),
          scrollDelta: const Offset(0, 40),
        ),
      );
      await tester.pumpAndSettle();

      expect(_valuePosition(tester).pixels, 40);
    });

    testWidgets('a page whose own bar turns the inner ones off leaves the '
        'field its bar', (tester) async {
      await tester.pumpWidget(
        _barHost(
          look: StratumScrollbarLook.custom,
          controller: valued(),
          behavior: const MaterialScrollBehavior().copyWith(scrollbars: false),
        ),
      );
      await tester.pumpAndSettle();

      expect(_barPainters, findsOneWidget);
    });

    testWidgets('the custom look draws the Stratum bar and keeps the value '
        'beside its own padding', (tester) async {
      await tester.pumpWidget(
        _barHost(look: StratumScrollbarLook.custom, controller: valued()),
      );
      await tester.pumpAndSettle();

      expect(_barPainters, findsOneWidget);
      expect(
        _barInk(tester).single,
        isSameColorAs(fakeTheme.color.misc.scrollbar),
      );
      expect(
        tester.getRect(find.byType(ClearButton)).left -
            tester.getRect(_editable).right,
        StratumTextInputMetrics.of(WidgetSize.medium).itemGap,
      );
    });
  });

  group('StratumTextInput accessibility gate', () {
    testWidgets('contrast and labels: text contrast and labeled tap targets '
        'pass', (tester) async {
      final handle = tester.ensureSemantics();
      final controller = TextEditingController(text: 'ann@example.com');
      addTearDown(controller.dispose);
      // With no label the field node reads the value, so the guideline
      // measures the typed text.
      await tester.pumpWidget(
        _pageHost(StratumTextInput(controller: controller, isClearable: true)),
      );
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    for (final (source, app, platform) in [
      ('no', false, false),
      ('app', true, false),
      ('platform', false, true),
    ]) {
      final reduced = app || platform;
      testWidgets('reduced motion: with $source reduced motion one frame '
          'after a height change the box ${reduced ? 'shows' : 'still moves '
                    'to'} the settled size and position', (tester) async {
        if (platform) {
          tester.platformDispatcher.accessibilityFeaturesTestValue =
              const FakeAccessibilityFeatures(reduceMotion: true);
          addTearDown(
            tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
          );
        }
        Widget host(double height) => MediaQuery(
          data: MediaQueryData(disableAnimations: app),
          child: _host(StratumTextInput(customHeight: height)),
        );
        // The target: the size and position once every animation has
        // settled. A shrink, since the row inside grows the box at once.
        await tester.pumpWidget(host(_shortHeight));
        await tester.pumpAndSettle();
        final target = tester.getRect(_box);
        await tester.pumpWidget(host(_tallHeight));
        await tester.pumpAndSettle();
        // The change, then one pump(): no time passes, so a running move
        // still shows its start.
        await tester.pumpWidget(host(_shortHeight));
        await tester.pump();
        final settled = rectMoreOrLessEquals(target);
        expect(tester.getRect(_box), reduced ? settled : isNot(settled));
      });
    }

    testWidgets('text scale: twice the text size at a custom height shows no '
        'overflow and the box holds the line', (tester) async {
      final controller = TextEditingController(text: 'ann@example.com');
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _host(
          StratumTextInput(
            controller: controller,
            customHeight: 36,
            label: _label,
            isRequired: true,
            isClearable: true,
          ),
          scale: 2,
        ),
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(_box).height,
        greaterThanOrEqualTo(tester.getSize(_editable).height),
      );
    });

    testWidgets('contrast in every theme: the typed value passes text '
        'contrast in every bundled theme, and the placeholder falls short '
        'only where its drawn color does', (tester) async {
      final handle = tester.ensureSemantics();
      final controller = TextEditingController(text: 'ann@example.com');
      addTearDown(controller.dispose);
      final themes = [
        ('light', defaultThemeSet.light),
        ('dark', defaultThemeSet.dark!),
        ('highContrastLight', defaultThemeSet.highContrastLight!),
        ('highContrastDark', defaultThemeSet.highContrastDark!),
      ];
      final low = <String>[];
      for (final (name, theme) in themes) {
        // The text contrast guideline measures no text field's typed value,
        // so its ratio is read off the color the editor paints it in.
        await tester.pumpWidget(
          _pageHost(StratumTextInput(controller: controller), theme: theme),
        );
        await tester.pumpAndSettle();
        final valueUnder = Color.alphaBlend(
          _fill(tester),
          theme.color.background.defaults.normal,
        );
        expect(
          _contrast(_valueColor(tester), valueUnder),
          greaterThanOrEqualTo(
            MinimumTextContrastGuideline.kMinimumRatioNormalText,
          ),
          reason: '$name typed value',
        );
        // The placeholder adds no node, so its ratio is read off its color. A
        // new field, since one that drops its controller keeps the value.
        await tester.pumpWidget(
          _pageHost(
            const StratumTextInput(
              key: ValueKey('empty'),
              placeholder: _placeholder,
            ),
            theme: theme,
          ),
        );
        await tester.pumpAndSettle();
        final under = Color.alphaBlend(
          _fill(tester),
          theme.color.background.defaults.normal,
        );
        final ratio = _contrast(_placeholderColor(tester), under);
        if (ratio < MinimumTextContrastGuideline.kMinimumRatioNormalText) {
          low.add('$name ${ratio.toStringAsFixed(2)}:1');
        }
      }
      // The placeholder takes Figma's `text.default.secondary` as drawn, which
      // the light theme keeps at half. Nothing else may fall short.
      expect(low, ['light 3.98:1']);
      handle.dispose();
    });

    testWidgets('color-only meaning: each status shows a glyph and the '
        'required state a mark under high contrast', (tester) async {
      for (final (field, cue) in [
        (const StratumTextInput(errorText: 'Wrong'), '⚠'),
        (const StratumTextInput(warningText: 'Check'), '⚠'),
        (const StratumTextInput(successText: 'Fine'), '✓'),
        (const StratumTextInput(isRequired: true), _requiredMark),
      ]) {
        await tester.pumpWidget(_highContrastHost(field));
        await tester.pumpAndSettle();
        expect(find.text(cue), findsOneWidget);
      }
    });

    testWidgets('theme look: the fill follows the theme with no custom '
        'style', (tester) async {
      await tester.pumpWidget(
        _pageHost(const StratumTextInput(), theme: defaultThemeSet.light),
      );
      await tester.pumpAndSettle();
      final light = _fill(tester);
      await tester.pumpWidget(
        _pageHost(const StratumTextInput(), theme: defaultThemeSet.dark),
      );
      await tester.pumpAndSettle();
      expect(_fill(tester), isNot(isSameColorAs(light)));
    });
  });

  group('StratumTextInput shortcut press', () {
    /// The field under a scope whose shortcut runs [onInvoked].
    Widget host({
      required FocusNode focusNode,
      VoidCallback? onInvoked,
      bool loading = false,
      bool reducesMotion = true,
    }) => MediaQuery(
      data: MediaQueryData(disableAnimations: reducesMotion),
      child: _host(
        _declared(
          declared: _findShortcut(onInvoked: onInvoked),
          child: FocusScope(
            autofocus: true,
            child: StratumTextInput(
              label: _label,
              focusNode: focusNode,
              loading: loading,
              shortcut: _findShortcut(),
            ),
          ),
        ),
      ),
    );

    /// The border the box draws, then the alpha of its focus ring.
    List<Object?> lookOf(WidgetTester tester) => [
      _border(tester),
      focusRingAlpha(tester, _subject),
    ];

    testWidgets('shortcut press: the keys show the focused border and let it '
        'go', (tester) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(host(focusNode: focusNode));
      final rest = lookOf(tester);
      focusNode.requestFocus();
      await tester.pump();
      final focused = lookOf(tester);
      expect(focused, isNot(rest));
      focusNode.unfocus();
      await tester.pumpAndSettle();
      expect(lookOf(tester), rest);

      await pressCommandK(tester);
      expect(focusNode.hasFocus, isFalse);
      expect(lookOf(tester), focused);

      await tester.pump(const Duration(milliseconds: 100));
      expect(lookOf(tester), rest);
    }, variant: _macOS);

    testWidgets('shortcut press: an action that focuses the field leaves the '
        'border as it is', (tester) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(
        host(
          focusNode: focusNode,
          onInvoked: focusNode.requestFocus,
          reducesMotion: false,
        ),
      );

      await pressCommandK(tester);
      expect(focusNode.hasFocus, isTrue);
      var [border, alpha as double] = lookOf(tester);
      for (var time = 10; time <= 250; time += 10) {
        await tester.pump(const Duration(milliseconds: 10));
        final [nextBorder, nextAlpha as double] = lookOf(tester);
        expect(nextBorder, border, reason: 'the border at $time ms');
        expect(
          nextAlpha,
          greaterThanOrEqualTo(alpha),
          reason: 'the ring at $time ms',
        );
        alpha = nextAlpha;
      }
      expect(alpha, greaterThan(0));
    }, variant: _macOS);

    testWidgets('shortcut press: a loading field shows none', (tester) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      var runs = 0;
      await tester.pumpWidget(
        host(focusNode: focusNode, loading: true, onInvoked: () => runs++),
      );
      final rest = lookOf(tester);

      await pressCommandK(tester);

      expect(runs, 1);
      expect(lookOf(tester), rest);
      await tester.pump(const Duration(milliseconds: 100));
    }, variant: _macOS);

    testWidgets('shortcut press: the look moves nothing', (tester) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(host(focusNode: focusNode));
      List<Rect> places() => [
        tester.getRect(_subject),
        tester.getRect(_box),
        tester.getRect(_editable),
        tester.getRect(find.byType(StratumShortcutGroup)),
      ];
      final before = places();

      await pressCommandK(tester);

      expect(focusRingAlpha(tester, _subject), greaterThan(0));
      expect(places(), before);
      expect(
        tester.state<EditableTextState>(_editable).cursorCurrentlyVisible,
        isFalse,
      );
      await tester.pump(const Duration(milliseconds: 100));
    }, variant: _macOS);
  });
}

/// The WCAG contrast ratio of [ink], laid over the opaque [under].
double _contrast(Color ink, Color under) {
  final shown = Color.alphaBlend(ink, under).computeLuminance();
  final back = under.computeLuminance();
  final lighter = shown > back ? shown : back;
  final darker = shown > back ? back : shown;
  return (lighter + 0.05) / (darker + 0.05);
}

/// [child] in [_host] on the page background of [theme], else [fakeTheme]:
/// text contrast reads against the surface an app paints behind the field.
Widget _pageHost(Widget child, {StratumThemeData? theme}) => _host(
  ColoredBox(
    color: (theme ?? fakeTheme).color.background.defaults.normal,
    child: child,
  ),
  theme: theme,
);

/// [child] under the package default's high-contrast light theme, in a
/// parent [_parentWidth] px wide.
Widget _highContrastHost(Widget child) => StratumThemeApplication(
  themes: defaultThemeSet,
  themeMode: ThemeMode.light,
  highContrast: StratumHighContrastMode.on,
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: Overlay.wrap(
      child: Center(
        child: SizedBox(width: _parentWidth, child: child),
      ),
    ),
  ),
);

/// The row that lays out the box parts, under the box's intrinsic height and
/// its minimum height.
RenderBox _row(WidgetTester tester) {
  final intrinsic = tester.renderObject<RenderProxyBox>(
    find.descendant(of: _subject, matching: find.byType(IntrinsicHeight)),
  );
  return (intrinsic.child! as RenderProxyBox).child!;
}

/// Where [box]'s alphabetic baseline sits on screen, by its dry layout under
/// its current constraints.
double _baseline(RenderBox box) => box
    .localToGlobal(
      Offset(0, box.getDryBaseline(box.constraints, TextBaseline.alphabetic)!),
    )
    .dy;
