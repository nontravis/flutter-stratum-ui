import 'package:cupertino_ui/cupertino_ui.dart'
    show DefaultCupertinoLocalizations;
import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart' show RenderEditable;
import 'package:flutter/semantics.dart' show SemanticsFlag;
import 'package:flutter/services.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/stratum_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/show_modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/select_tooltip/stratum_select_tooltip_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/select_tooltip/stratum_select_tooltip_defaults.dart';
import 'package:flutter_stratum_ui/src/components/common/model/select_tooltip/stratum_select_tooltip_item.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/form/editable_text/inline_editable_text.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/select_tooltip.dart';
import 'package:flutter_stratum_ui/src/themes/constant/font_color.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';

const _label = 'Board name';
const _name = 'Roadmap';
const _placeholder = 'Team name';
const _error = 'Error words';
const _warning = 'Warning words';
const _success = 'Success words';

const _viewFocusLabel = 'StratumInlineEditableText view';

final StratumLabels _en = lookupStratumLabels(const Locale('en'));
final StratumLabels _th = lookupStratumLabels(const Locale('th'));

Widget _field({
  String text = _name,
  ValueChanged<String>? onSubmitted,
  String? placeholder,
  String semanticLabel = _label,
  String? error,
  String? warning,
  String? success,
  StratumFieldStyle style = StratumFieldStyle.outline,
  bool disabled = false,
  double? customWidth,
  double? customHeight,
  SelectTooltipActionsBuilder? selectionActionsBuilder,
  EditableTextContextMenuBuilder? contextMenuBuilder,
}) => StratumInlineEditableText(
  text: text,
  onSubmitted: onSubmitted,
  placeholder: placeholder,
  semanticLabel: semanticLabel,
  errorText: error,
  warningText: warning,
  successText: success,
  style: style,
  disabled: disabled,
  customWidth: customWidth,
  customHeight: customHeight,
  selectionActionsBuilder: selectionActionsBuilder,
  contextMenuBuilder: contextMenuBuilder,
);

/// A field that keeps the text it reports, as a parent does; a parent that
/// [accepts] nothing keeps showing the text it started with.
Widget _controlled({
  String initial = _name,
  List<String>? log,
  bool accepts = true,
  String? placeholder,
  String? error,
  bool disabled = false,
  StratumFieldStyle style = StratumFieldStyle.outline,
  FocusNode? other,
}) {
  var current = initial;
  return StatefulBuilder(
    builder: (context, setState) => ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      children: [
        _field(
          text: current,
          placeholder: placeholder,
          error: error,
          disabled: disabled,
          style: style,
          onSubmitted: (next) {
            log?.add(next);
            if (accepts) setState(() => current = next);
          },
        ),
        if (other != null)
          Focus(focusNode: other, child: const SizedBox(width: 20, height: 20)),
      ],
    ),
  );
}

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

/// [child] under the default keys, in [textDirection].
Widget _keyboardHostIn(Widget child, {required TextDirection textDirection}) =>
    _host(
      Shortcuts(
        shortcuts: WidgetsApp.defaultShortcuts,
        child: Actions(
          actions: WidgetsApp.defaultActions,
          child: DefaultTextEditingShortcuts(
            child: FocusScope(autofocus: true, child: child),
          ),
        ),
      ),
      textDirection: textDirection,
    );

/// [child] under the package default's high-contrast light theme.
Widget _highContrastHost(Widget child) => StratumThemeApplication(
  themes: defaultThemeSet,
  themeMode: ThemeMode.light,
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

Finder get _subject => find.byType(StratumInlineEditableText);
Finder get _editable =>
    find.descendant(of: _subject, matching: find.byType(EditableText));
Finder get _ring =>
    find.descendant(of: _subject, matching: find.byType(StratumFocusBorder));
FullWidgetState _ringState(WidgetTester tester) =>
    tester.widget<StratumFocusBorder>(_ring.first).state;

/// The fill the look layer paints behind the text, null for none.
Color? _fill(WidgetTester tester) {
  for (final box in tester.widgetList<DecoratedBox>(
    find.descendant(of: _ring, matching: find.byType(DecoratedBox)),
  )) {
    final decoration = box.decoration;
    final color = decoration is StyleDecoration ? decoration.color : null;
    if (color != null && color.a > 0) return color;
  }
  return null;
}

/// The border color the look layer paints behind the text, null for none.
Color? _borderColor(WidgetTester tester) {
  for (final box in tester.widgetList<DecoratedBox>(
    find.descendant(of: _ring, matching: find.byType(DecoratedBox)),
  )) {
    final decoration = box.decoration;
    final border = decoration is BoxDecoration ? decoration.border : null;
    if (border is Border && border.top.color.a > 0) return border.top.color;
  }
  return null;
}

/// The color of the focus ring, the last `drawDRRect` under it.
Color _ringColor(WidgetTester tester) {
  late Color color;
  expect(
    tester.renderObject(
      find
          .descendant(of: _ring.first, matching: find.byType(DecoratedBox))
          .first,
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

/// The colors of the tap surface overlays under [root] that paint one.
List<Color> _overlayColors(WidgetTester tester, Finder root) => [
  for (final box in tester.widgetList<DecoratedBox>(
    find.descendant(
      of: root,
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is DecoratedBox &&
            widget.position == DecorationPosition.foreground &&
            widget.decoration is BoxDecoration,
      ),
    ),
  ))
    if ((box.decoration as BoxDecoration).color case final color?)
      if (color.a > 0) color,
];

Future<void> _hover(WidgetTester tester) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  addTearDown(mouse.removePointer);
  await mouse.addPointer(location: Offset.zero);
  await mouse.moveTo(tester.getCenter(_subject));
  await tester.pump();
}

/// Starts editing from the keyboard: focuses the view without a Tab key, so a
/// host that binds none still works, then presses Enter.
Future<void> startEditingByKeyboard(WidgetTester tester) async {
  final view = find.descendant(
    of: _subject,
    matching: find.byWidgetPredicate(
      (widget) =>
          widget is Focus && widget.focusNode?.debugLabel == _viewFocusLabel,
    ),
  );
  tester.widget<Focus>(view).focusNode!.requestFocus();
  await tester.pump();
  await tester.sendKeyEvent(LogicalKeyboardKey.enter);
  await tester.pumpAndSettle();
}

/// Double clicks or double taps the middle of the value with [kind].
Future<void> _doubleTap(
  WidgetTester tester, {
  PointerDeviceKind kind = PointerDeviceKind.touch,
}) async {
  final at = tester.getCenter(_subject);
  await tester.tapAt(at, kind: kind);
  await tester.pump(kDoubleTapMinTime);
  await tester.tapAt(at, kind: kind);
  await tester.pumpAndSettle();
}

/// Presses the middle of the value with [kind] past the long press time.
Future<void> _longPress(
  WidgetTester tester, {
  PointerDeviceKind kind = PointerDeviceKind.touch,
}) async {
  final press = await tester.startGesture(
    tester.getCenter(_subject),
    kind: kind,
  );
  await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
  await press.up();
  await tester.pumpAndSettle();
}

/// Taps the middle of the value once with [kind] and waits out the double tap
/// window, so the tap is over.
Future<void> _singleTap(
  WidgetTester tester, {
  PointerDeviceKind kind = PointerDeviceKind.touch,
}) async {
  await tester.tapAt(tester.getCenter(_subject), kind: kind);
  await tester.pump(kDoubleTapTimeout);
}

/// Starts editing from the keyboard and types [text] in place of the shown one.
Future<void> _edit(WidgetTester tester, String text) async {
  await startEditingByKeyboard(tester);
  await tester.enterText(_editable, text);
  await tester.pump();
}

/// Opens a dialog that holds [field], in an app with the default keys.
class _DialogOpener extends StatelessWidget {
  const new({required this.field});

  final Widget field;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: () => showAutoModal<void>(
      context,
      builder: (context) => ModalLayout(body: field),
    ),
    child: const Text('Open'),
  );
}

Widget _app(Widget home) => MaterialApp(
  locale: const Locale('en'),
  supportedLocales: const [Locale('en'), Locale('th')],
  localizationsDelegates: GlobalMaterialLocalizations.delegates,
  builder: (context, child) => StratumThemeApplication(
    themes: StratumThemeSet(light: fakeTheme),
    themeMode: ThemeMode.light,
    child: child!,
  ),
  home: Scaffold(body: home),
);

/// [child] under the default English localizations the text selection menu
/// reads its labels from.
Widget _localized(Widget child) => Localizations(
  locale: const Locale('en'),
  delegates: const [
    DefaultWidgetsLocalizations.delegate,
    DefaultMaterialLocalizations.delegate,
    DefaultCupertinoLocalizations.delegate,
  ],
  child: child,
);

void main() {
  group('StratumInlineEditableText', () {
    testWidgets('public name: the widget places under its Stratum name', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_field()));
      expect(_subject, findsOneWidget);
      expect(
        tester.widget(_subject).runtimeType.toString(),
        'StratumInlineEditableText',
      );
    });

    testWidgets('view: the text shows as plain text with no editable text '
        'until editing starts', (tester) async {
      await tester.pumpWidget(_host(_field()));
      expect(
        find.descendant(of: _subject, matching: find.text(_name)),
        findsOneWidget,
      );
      expect(_editable, findsNothing);
    });

    testWidgets('edit: a mouse double click starts editing in one editable '
        'text that holds the text, has focus, and puts the caret after the '
        'last character', (tester) async {
      await tester.pumpWidget(_host(_field(onSubmitted: (_) {})));
      await _doubleTap(tester, kind: PointerDeviceKind.mouse);
      expect(_editable, findsOneWidget);
      final editable = tester.widget<EditableText>(_editable);
      expect(editable.controller.text, _name);
      expect(editable.focusNode.hasFocus, isTrue);
      expect(
        editable.controller.selection,
        const TextSelection.collapsed(offset: _name.length),
      );
    });

    for (final kind in [PointerDeviceKind.touch, PointerDeviceKind.stylus]) {
      testWidgets('edit: a $kind double tap starts editing with the caret '
          'after the last character', (tester) async {
        await tester.pumpWidget(_host(_field(onSubmitted: (_) {})));
        await _doubleTap(tester, kind: kind);
        expect(_editable, findsOneWidget);
        expect(
          tester.widget<EditableText>(_editable).controller.selection,
          const TextSelection.collapsed(offset: _name.length),
        );
      });
    }

    for (final kind in [
      PointerDeviceKind.touch,
      PointerDeviceKind.mouse,
      PointerDeviceKind.stylus,
    ]) {
      testWidgets('edit: a $kind long press starts editing with a collapsed '
          'caret after the last character', (tester) async {
        await tester.pumpWidget(_host(_field(onSubmitted: (_) {})));
        await _longPress(tester, kind: kind);
        expect(_editable, findsOneWidget);
        expect(
          tester.widget<EditableText>(_editable).controller.selection,
          const TextSelection.collapsed(offset: _name.length),
        );
      });
    }

    testWidgets('single click: a mouse press focuses the value with no ring '
        'in the frame of the press, and starts no edit', (tester) async {
      await tester.pumpWidget(_host(_field(onSubmitted: (_) {})));
      final press = await tester.startGesture(
        tester.getCenter(_subject),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump();
      expect(
        tester.binding.focusManager.primaryFocus?.debugLabel,
        _viewFocusLabel,
      );
      expect(_ringState(tester), FullWidgetState.normal);
      await press.up();
      await tester.pump(kDoubleTapTimeout);
      expect(_editable, findsNothing);
      expect(_ringState(tester), FullWidgetState.normal);
    });

    testWidgets('single tap: a touch focuses the value with no ring right '
        'after the release with no wait, and starts no edit', (tester) async {
      await tester.pumpWidget(_host(_field(onSubmitted: (_) {})));
      final press = await tester.startGesture(tester.getCenter(_subject));
      await tester.pump();
      await press.up();
      await tester.pump();
      expect(
        tester.binding.focusManager.primaryFocus?.debugLabel,
        _viewFocusLabel,
      );
      expect(_ringState(tester), FullWidgetState.normal);
      await tester.pump(kDoubleTapTimeout);
      expect(_editable, findsNothing);
    });

    testWidgets('single tap: a touch that drags past the slop takes no '
        'focus and starts no edit', (tester) async {
      await tester.pumpWidget(_host(_field(onSubmitted: (_) {})));
      final press = await tester.startGesture(tester.getCenter(_subject));
      await press.moveBy(const Offset(0, kTouchSlop * 3));
      await tester.pump();
      await press.up();
      await tester.pump(kDoubleTapTimeout);
      expect(
        tester.binding.focusManager.primaryFocus?.debugLabel,
        isNot(_viewFocusLabel),
      );
      expect(_ringState(tester), FullWidgetState.normal);
      expect(_editable, findsNothing);
    });

    testWidgets('single tap: a touch that is cancelled takes no focus', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_field(onSubmitted: (_) {})));
      final press = await tester.startGesture(tester.getCenter(_subject));
      await tester.pump();
      await press.cancel();
      await tester.pump(kDoubleTapTimeout);
      expect(
        tester.binding.focusManager.primaryFocus?.debugLabel,
        isNot(_viewFocusLabel),
      );
    });

    testWidgets('single tap: a second finger down elsewhere leaves the first '
        "finger's tap focusing", (tester) async {
      await tester.pumpWidget(_host(_field(onSubmitted: (_) {})));
      final first = await tester.startGesture(tester.getCenter(_subject));
      final second = await tester.startGesture(
        tester.getCenter(_subject) + const Offset(0, 300),
      );
      await first.up();
      await tester.pump();
      expect(
        tester.binding.focusManager.primaryFocus?.debugLabel,
        _viewFocusLabel,
      );
      await second.up();
      await tester.pump(kDoubleTapTimeout);
    });

    testWidgets('single tap: a press of the secondary mouse button takes no '
        'focus', (tester) async {
      await tester.pumpWidget(_host(_field(onSubmitted: (_) {})));
      final press = await tester.startGesture(
        tester.getCenter(_subject),
        kind: PointerDeviceKind.mouse,
        buttons: kSecondaryMouseButton,
      );
      await tester.pump();
      await press.up();
      await tester.pump(kDoubleTapTimeout);
      expect(
        tester.binding.focusManager.primaryFocus?.debugLabel,
        isNot(_viewFocusLabel),
      );
      expect(_editable, findsNothing);
    });

    testWidgets('single tap: a mouse click focuses the value and starts no '
        'edit', (tester) async {
      await tester.pumpWidget(_host(_field(onSubmitted: (_) {})));
      await _singleTap(tester, kind: PointerDeviceKind.mouse);
      expect(
        tester.binding.focusManager.primaryFocus?.debugLabel,
        _viewFocusLabel,
      );
      expect(_editable, findsNothing);
    });

    testWidgets('single tap: a touch long press that opens the editor leaves '
        'focus to the next field that takes it', (tester) async {
      final other = FocusNode();
      addTearDown(other.dispose);
      await tester.pumpWidget(
        _host(_controlled(other: other, log: <String>[])),
      );
      await _longPress(tester);
      expect(_editable, findsOneWidget);
      other.requestFocus();
      await tester.pumpAndSettle();
      expect(other.hasFocus, isTrue);
    });

    testWidgets('single tap: a stylus drag past the slop from the value takes '
        'no focus and leaves another value editing', (tester) async {
      await tester.pumpWidget(
        _host(
          ColumnLayout(
            mainAxisSize: MainAxisSize.min,
            children: [
              StratumInlineEditableText(
                text: 'First',
                semanticLabel: 'First name',
                onSubmitted: (_) {},
              ),
              StratumInlineEditableText(
                text: 'Second',
                semanticLabel: 'Second name',
                onSubmitted: (_) {},
              ),
            ],
          ),
        ),
      );
      final first = find.byType(StratumInlineEditableText).first;
      await tester.tapAt(tester.getCenter(first));
      await tester.pump(kDoubleTapMinTime);
      await tester.tapAt(tester.getCenter(first));
      await tester.pumpAndSettle();
      expect(_editable, findsOneWidget);
      final press = await tester.startGesture(
        tester.getCenter(find.byType(StratumInlineEditableText).last),
        kind: PointerDeviceKind.stylus,
      );
      await tester.pump();
      expect(_editable, findsOneWidget);
      await press.moveBy(const Offset(0, kTouchSlop * 3));
      await press.up();
      await tester.pump(kDoubleTapTimeout);
      expect(_editable, findsOneWidget);
    });

    for (final kind in [
      PointerDeviceKind.stylus,
      PointerDeviceKind.invertedStylus,
    ]) {
      testWidgets('single tap: a $kind tap focuses the value on release', (
        tester,
      ) async {
        await tester.pumpWidget(_host(_field(onSubmitted: (_) {})));
        final press = await tester.startGesture(
          tester.getCenter(_subject),
          kind: kind,
        );
        await tester.pump();
        expect(
          tester.binding.focusManager.primaryFocus?.debugLabel,
          isNot(_viewFocusLabel),
        );
        await press.up();
        await tester.pump();
        expect(
          tester.binding.focusManager.primaryFocus?.debugLabel,
          _viewFocusLabel,
        );
        await tester.pump(kDoubleTapTimeout);
      });
    }

    testWidgets('single tap: a value that turns read only while a touch is '
        'down forgets that touch', (tester) async {
      var onSubmitted = true;
      late StateSetter update;
      await tester.pumpWidget(
        _host(
          StatefulBuilder(
            builder: (context, setState) {
              update = setState;
              return _field(onSubmitted: onSubmitted ? (_) {} : null);
            },
          ),
        ),
      );
      final press = await tester.startGesture(tester.getCenter(_subject));
      await tester.pump();
      update(() => onSubmitted = false);
      await tester.pump();
      update(() => onSubmitted = true);
      await tester.pump();
      await press.up();
      await tester.pump(kDoubleTapTimeout);
      expect(
        tester.binding.focusManager.primaryFocus?.debugLabel,
        isNot(_viewFocusLabel),
      );
    });

    testWidgets('commit: Enter reports the edited text once and shows it in '
        'the view', (tester) async {
      final log = <String>[];
      await tester.pumpWidget(_host(_controlled(log: log)));
      await _edit(tester, 'Launch plan');
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(log, ['Launch plan']);
      expect(_editable, findsNothing);
      expect(find.text('Launch plan'), findsOneWidget);
    });

    testWidgets('composition: Enter and Esc go to the input method while text '
        'is being composed, and neither commits nor cancels', (tester) async {
      final log = <String>[];
      await tester.pumpWidget(_host(_controlled(log: log)));
      await _edit(tester, 'Launch plan');
      final controller = tester.widget<EditableText>(_editable).controller;
      controller.value = controller.value.copyWith(
        composing: const TextRange(start: 0, end: 6),
      );
      expect(controller.value.composing.isValid, isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(log, isEmpty);
      expect(_editable, findsOneWidget);
      expect(controller.text, 'Launch plan');
    });

    testWidgets('commit: the keyboard done action commits and keeps focus on '
        'the view', (tester) async {
      final log = <String>[];
      await tester.pumpWidget(_keyboardHost(_controlled(log: log)));
      await _edit(tester, 'Launch plan');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(log, ['Launch plan']);
      expect(_editable, findsNothing);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(_editable, findsOneWidget);
    });

    testWidgets('commit: moving focus away commits the edited text', (
      tester,
    ) async {
      final log = <String>[];
      final other = FocusNode();
      addTearDown(other.dispose);
      await tester.pumpWidget(_host(_controlled(log: log, other: other)));
      await _edit(tester, 'Launch plan');
      other.requestFocus();
      await tester.pumpAndSettle();
      expect(log, ['Launch plan']);
      expect(_editable, findsNothing);
      expect(other.hasFocus, isTrue);
    });

    testWidgets('commit: a focus loss while the app is inactive keeps the '
        'edit open, and resuming returns focus to the editor', (tester) async {
      final log = <String>[];
      addTearDown(
        () => tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        ),
      );
      await tester.pumpWidget(_host(_controlled(log: log)));
      await _edit(tester, 'Launch plan');
      final node = tester.widget<EditableText>(_editable).focusNode;
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      node.unfocus();
      await tester.pump();
      expect(log, isEmpty);
      expect(_editable, findsOneWidget);
      expect(
        tester.widget<EditableText>(_editable).controller.text,
        'Launch plan',
      );
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      node.requestFocus();
      await tester.pump();
      expect(node.hasFocus, isTrue);
      expect(_editable, findsOneWidget);
      node.unfocus();
      await tester.pump();
      expect(log, ['Launch plan']);
    });

    testWidgets('read only: removing onSubmitted while editing ends the edit '
        'and keeps the shown text', (tester) async {
      await tester.pumpWidget(_host(_field(onSubmitted: (_) {})));
      await _edit(tester, 'Launch plan');
      expect(_editable, findsOneWidget);
      await tester.pumpWidget(_host(_field()));
      await tester.pump();
      expect(_editable, findsNothing);
      expect(find.text(_name), findsOneWidget);
    });

    testWidgets('commit: a text left unchanged reports nothing', (
      tester,
    ) async {
      final log = <String>[];
      await tester.pumpWidget(_host(_controlled(log: log)));
      await startEditingByKeyboard(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(log, isEmpty);
      expect(_editable, findsNothing);
    });

    testWidgets('cancel: Esc restores the text held before the edit and '
        'reports nothing', (tester) async {
      final log = <String>[];
      await tester.pumpWidget(_host(_controlled(log: log)));
      await _edit(tester, 'Launch plan');
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(log, isEmpty);
      expect(_editable, findsNothing);
      expect(find.text(_name), findsOneWidget);
    });

    testWidgets('cancel: moving focus away after Esc commits nothing', (
      tester,
    ) async {
      final log = <String>[];
      final other = FocusNode();
      addTearDown(other.dispose);
      await tester.pumpWidget(_host(_controlled(log: log, other: other)));
      await _edit(tester, 'Launch plan');
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      other.requestFocus();
      await tester.pump();
      expect(log, isEmpty);
    });

    for (final draft in ['', '   ']) {
      testWidgets('empty commit: a draft of "$draft" restores the previous '
          'text and reports nothing', (tester) async {
        final log = <String>[];
        await tester.pumpWidget(_host(_controlled(log: log)));
        await _edit(tester, draft);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump();
        expect(log, isEmpty);
        expect(find.text(_name), findsOneWidget);
      });
    }

    testWidgets('controlled: a parent that refuses the text keeps showing '
        'its own', (tester) async {
      final log = <String>[];
      await tester.pumpWidget(_host(_controlled(log: log, accepts: false)));
      await _edit(tester, 'Launch plan');
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(log, ['Launch plan']);
      expect(find.text(_name), findsOneWidget);
      expect(find.text('Launch plan'), findsNothing);
    });

    testWidgets('controlled: a new text from the parent replaces the view', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_field(text: 'One')));
      await tester.pumpWidget(_host(_field(text: 'Two')));
      expect(find.text('Two'), findsOneWidget);
    });

    testWidgets('read only: without onSubmitted no click, double click, '
        'double tap, or long press starts an edit', (tester) async {
      await tester.pumpWidget(_host(_field()));
      await _singleTap(tester, kind: PointerDeviceKind.mouse);
      expect(_editable, findsNothing);
      await _doubleTap(tester, kind: PointerDeviceKind.mouse);
      expect(_editable, findsNothing);
      await _doubleTap(tester);
      expect(_editable, findsNothing);
      await _longPress(tester);
      expect(_editable, findsNothing);
    });

    testWidgets('one line: editing is a single line and Enter never adds a '
        'line break', (tester) async {
      final log = <String>[];
      await tester.pumpWidget(_host(_controlled(log: log)));
      await _edit(tester, 'One');
      expect(tester.widget<EditableText>(_editable).maxLines, 1);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(log, ['One']);
    });

    testWidgets('one line: a long text wraps in the view and the box grows', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          _field(
            text: 'A board name that is long enough to wrap onto lines',
            customWidth: 120,
          ),
        ),
      );
      expect(tester.getSize(_subject).height, greaterThan(2 * 28));
      expect(tester.getSize(_subject).width, 120);
    });

    testWidgets('empty text: the placeholder shows in the secondary look while '
        'the text is empty', (tester) async {
      await tester.pumpWidget(
        _host(_field(text: '', placeholder: _placeholder)),
      );
      expect(
        tester.widget<Text>(find.text(_placeholder)).style!.color,
        isSameColorAs(fakeTextColors[FontColor.secondary]!),
      );
      await tester.pumpWidget(
        _host(_field(text: _name, placeholder: _placeholder)),
      );
      expect(find.text(_placeholder), findsNothing);
      expect(
        tester.widget<Text>(find.text(_name)).style!.color,
        isSameColorAs(fakeTextColors[FontColor.primary]!),
      );
    });

    testWidgets('empty text: the placeholder shows in editing too until a '
        'letter is typed', (tester) async {
      await tester.pumpWidget(
        _host(
          StratumInlineEditableText(
            text: '',
            placeholder: _placeholder,
            semanticLabel: _label,
            onSubmitted: (_) {},
          ),
        ),
      );
      await startEditingByKeyboard(tester);
      expect(find.text(_placeholder), findsOneWidget);
      await tester.enterText(_editable, 'A');
      await tester.pump();
      expect(find.text(_placeholder), findsNothing);
    });

    testWidgets('empty text: an empty text with no placeholder keeps the '
        'least height and still takes a double tap', (tester) async {
      await tester.pumpWidget(_host(_controlled(initial: '')));
      expect(tester.getSize(_subject).height, greaterThanOrEqualTo(28));
      await _doubleTap(tester);
      expect(_editable, findsOneWidget);
    });

    testWidgets('keyboard: Tab reaches the value and Enter starts editing', (
      tester,
    ) async {
      await tester.pumpWidget(_keyboardHost(_controlled()));
      expect(_editable, findsNothing);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(_editable, findsOneWidget);
      expect(tester.widget<EditableText>(_editable).focusNode.hasFocus, isTrue);
    });

    testWidgets('keyboard: Tab reaches the value and Space starts editing', (
      tester,
    ) async {
      await tester.pumpWidget(_keyboardHost(_controlled()));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(_editable, findsOneWidget);
      expect(tester.widget<EditableText>(_editable).focusNode.hasFocus, isTrue);
    });

    for (final key in [
      LogicalKeyboardKey.enter,
      LogicalKeyboardKey.numpadEnter,
    ]) {
      testWidgets('keyboard: ${key.keyLabel} starts the edit on key up, not '
          'on key down', (tester) async {
        await tester.pumpWidget(_keyboardHost(_controlled()));
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        await tester.sendKeyDownEvent(key);
        await tester.pump();
        expect(_editable, findsNothing);
        await tester.sendKeyUpEvent(key);
        await tester.pump();
        expect(_editable, findsOneWidget);
      });
    }

    testWidgets('keyboard: a held Enter keeps the editor shut through its '
        'repeats, then opens it once on release and keeps it open', (
      tester,
    ) async {
      await tester.pumpWidget(_keyboardHost(_controlled()));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);
      for (var i = 0; i < 3; i++) {
        await tester.sendKeyRepeatEvent(LogicalKeyboardKey.enter);
        await tester.pump();
        expect(_editable, findsNothing);
      }
      await tester.sendKeyUpEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(_editable, findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      expect(_editable, findsOneWidget);
    });

    testWidgets('keyboard: a read only value takes no Tab stop, and Enter, '
        'Space, and a semantic tap leave no editor', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_keyboardHost(_field()));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(
        tester.binding.focusManager.primaryFocus?.debugLabel,
        isNot(_viewFocusLabel),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(_editable, findsNothing);
      await tester.tap(find.bySemanticsLabel(_label), warnIfMissed: false);
      await tester.pump();
      expect(_editable, findsNothing);
      handle.dispose();
    });

    testWidgets('keyboard: a disabled value takes no Tab stop and Space '
        'starts no edit', (tester) async {
      await tester.pumpWidget(_keyboardHost(_controlled(disabled: true)));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(
        tester.binding.focusManager.primaryFocus?.debugLabel,
        isNot(_viewFocusLabel),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(_editable, findsNothing);
    });

    testWidgets('keyboard: the screen reader activate action starts the '
        'edit', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_controlled()));
      tester.semantics.tap(find.semantics.byLabel(_label));
      await tester.pump();
      expect(_editable, findsOneWidget);
      handle.dispose();
    });

    testWidgets('keyboard: Space starts the edit on key up and leaves the '
        'draft equal to the text held before', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      await tester.pumpWidget(_keyboardHost(_controlled()));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(_editable, findsNothing);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(_editable, findsOneWidget);
      expect(tester.widget<EditableText>(_editable).controller.text, _name);
    });

    testWidgets('keyboard: Enter or Esc returns focus to the value so Tab '
        'order holds', (tester) async {
      await tester.pumpWidget(_keyboardHost(_controlled()));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(_editable, findsNothing);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(_editable, findsOneWidget);
    });

    testWidgets('overlay: Esc while editing inside a dialog cancels the edit '
        'and leaves the dialog open, and Esc again closes it', (tester) async {
      await tester.pumpWidget(_app(_DialogOpener(field: _controlled())));
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await _edit(tester, 'Launch plan');
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byType(ModalLayout), findsOneWidget);
      expect(_editable, findsNothing);
      expect(find.text(_name), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byType(ModalLayout), findsNothing);
    });

    testWidgets('overlay: Enter while editing inside a dialog commits and '
        'leaves the dialog open', (tester) async {
      final log = <String>[];
      await tester.pumpWidget(
        _app(_DialogOpener(field: _controlled(log: log))),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await _edit(tester, 'Launch plan');
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(log, ['Launch plan']);
      expect(find.byType(ModalLayout), findsOneWidget);
    });

    testWidgets('focus ring: a mouse click then Tab away then Shift+Tab back '
        'shows the ring', (tester) async {
      final other = FocusNode();
      addTearDown(other.dispose);
      await tester.pumpWidget(_keyboardHost(_controlled(other: other)));
      await _singleTap(tester, kind: PointerDeviceKind.mouse);
      expect(_ringState(tester), FullWidgetState.normal);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(other.hasFocus, isTrue);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pump();
      expect(_ringState(tester), FullWidgetState.focused);
    });

    testWidgets('focus ring: a modifier held across a click and released '
        'turns no ring on until a key is pressed', (tester) async {
      await tester.pumpWidget(_keyboardHost(_controlled()));
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await _singleTap(tester, kind: PointerDeviceKind.mouse);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pump();
      expect(_ringState(tester), FullWidgetState.normal);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(_ringState(tester), FullWidgetState.focused);
    });

    testWidgets('focus ring: a mouse click shows no ring until a key is '
        'pressed, and the ring then stays until focus leaves', (tester) async {
      final other = FocusNode();
      addTearDown(other.dispose);
      await tester.pumpWidget(_keyboardHost(_controlled(other: other)));
      await _singleTap(tester, kind: PointerDeviceKind.mouse);
      expect(_ringState(tester), FullWidgetState.normal);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(_ringState(tester), FullWidgetState.focused);
      other.requestFocus();
      await tester.pump();
      expect(_ringState(tester), isNot(FullWidgetState.focused));
    });

    testWidgets('focus ring: focus moved by the app code shows the ring', (
      tester,
    ) async {
      await tester.pumpWidget(_keyboardHost(_controlled()));
      final view = find.descendant(
        of: _subject,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Focus &&
              widget.focusNode?.debugLabel == _viewFocusLabel,
        ),
      );
      tester.widget<Focus>(view).focusNode!.requestFocus();
      await tester.pump();
      expect(_ringState(tester), FullWidgetState.focused);
    });

    testWidgets('focus ring: editing shows the ring and Enter commit returns '
        'focus to the value with the ring', (tester) async {
      await tester.pumpWidget(_keyboardHost(_controlled()));
      await _doubleTap(tester, kind: PointerDeviceKind.mouse);
      expect(_editable, findsOneWidget);
      expect(_ringState(tester), FullWidgetState.focused);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      await tester.pump();
      expect(_editable, findsNothing);
      expect(
        tester.binding.focusManager.primaryFocus?.debugLabel,
        _viewFocusLabel,
      );
      expect(_ringState(tester), FullWidgetState.focused);
    });

    for (final style in StratumFieldStyle.values) {
      testWidgets('a resting mouse draws the hover look and no focus ring with '
          'the $style style, and Tab draws the ring', (tester) async {
        await tester.pumpWidget(
          _pageHost(_keyboardHost(_controlled(style: style))),
        );
        await tester.pumpAndSettle();
        final idleRing = _ringColor(tester);
        expect(_borderColor(tester), isNull);
        expect(_fill(tester), isNull);

        await _hover(tester);
        await tester.pumpAndSettle();
        expect(_ringState(tester), FullWidgetState.normal);
        expect(_ringColor(tester), isSameColorAs(idleRing));
        if (style == StratumFieldStyle.shaded) {
          expect(
            _fill(tester),
            isSameColorAs(fakeTheme.color.background.control.inputShaded),
          );
        } else {
          expect(
            _borderColor(tester),
            isSameColorAs(fakeTheme.color.border.defaults.normal),
          );
        }

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        expect(_ringState(tester), FullWidgetState.focused);
        expect(_ringColor(tester), isNot(isSameColorAs(idleRing)));
      });
    }

    for (final style in StratumFieldStyle.values) {
      for (final direction in TextDirection.values) {
        testWidgets('bounds: in a parent that clips to the box the fill, '
            'border, and ring stay inside it in the view, focused, and '
            'editing looks with the $style style in $direction', (
          tester,
        ) async {
          await tester.pumpWidget(
            _keyboardHostIn(
              ClipRect(child: _controlled(style: style)),
              textDirection: direction,
            ),
          );
          await tester.pumpAndSettle();
          void expectInside() {
            final box = tester.getRect(_subject);
            for (final layer in [
              ..._ring.evaluate(),
              ...find
                  .descendant(of: _ring, matching: find.byType(DecoratedBox))
                  .evaluate(),
            ]) {
              final rect = tester.getRect(
                find.byElementPredicate((e) => e == layer),
              );
              expect(
                box.contains(rect.topLeft) &&
                    box.contains(rect.bottomRight - const Offset(0.01, 0.01)),
                isTrue,
                reason: '$rect lies outside $box',
              );
            }
          }

          expectInside();
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pumpAndSettle();
          expectInside();
          await tester.sendKeyEvent(LogicalKeyboardKey.enter);
          await tester.pumpAndSettle();
          expect(_editable, findsOneWidget);
          expectInside();
        });
      }
    }

    testWidgets('focus look: the focused view draws the ring alone and the '
        'open editor adds the active border and the shaded fill', (
      tester,
    ) async {
      await tester.pumpWidget(
        _pageHost(_keyboardHost(_controlled(style: StratumFieldStyle.shaded))),
      );
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(_editable, findsNothing);
      expect(_ringState(tester), FullWidgetState.focused);
      expect(_borderColor(tester), isNull);
      expect(_fill(tester), isNull);

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(_editable, findsOneWidget);
      expect(tester.widget<EditableText>(_editable).focusNode.hasFocus, isTrue);
      expect(_ringState(tester), FullWidgetState.focused);
      expect(
        _borderColor(tester),
        isSameColorAs(fakeTheme.color.border.defaults.active),
      );
      expect(
        _fill(tester),
        isSameColorAs(fakeTheme.color.background.control.inputShaded),
      );
    });

    testWidgets('edit: a double click on the text while another field holds '
        'focus moves the focus into the new editor', (tester) async {
      final other = FocusNode();
      addTearDown(other.dispose);
      await tester.pumpWidget(_keyboardHost(_controlled(other: other)));
      other.requestFocus();
      await tester.pump();
      expect(other.hasFocus, isTrue);
      await _doubleTap(tester, kind: PointerDeviceKind.mouse);
      expect(_editable, findsOneWidget);
      expect(tester.widget<EditableText>(_editable).focusNode.hasFocus, isTrue);
      expect(other.hasFocus, isFalse);
    });

    testWidgets('focus ring: a feedback state draws no ring on hover and '
        'draws it with focus', (tester) async {
      await tester.pumpWidget(_keyboardHost(_controlled(error: _error)));
      await _hover(tester);
      expect(_ringState(tester), FullWidgetState.normal);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(_ringState(tester), FullWidgetState.focused);
    });

    testWidgets('focus ring: a disabled value draws no ring on hover', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_controlled(disabled: true)));
      await _hover(tester);
      expect(_ringState(tester), FullWidgetState.normal);
    });

    testWidgets('desktop: a click on the box beside the editor keeps editing '
        'and a click outside the box commits', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      final log = <String>[];
      await tester.pumpWidget(
        _app(
          SizedBox(
            width: 300,
            height: 200,
            child: Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: const EdgeInsets.all(40),
                child: SizedBox(
                  width: 200,
                  child: StatefulBuilder(
                    builder: (context, setState) =>
                        _field(customHeight: 56, onSubmitted: log.add),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await startEditingByKeyboard(tester);
      final box = tester.getRect(_subject);
      await tester.tapAt(
        box.topLeft + const Offset(20, 3),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump();
      expect(_editable, findsOneWidget);
      await tester.enterText(_editable, 'Launch plan');
      await tester.tapAt(const Offset(2, 2), kind: PointerDeviceKind.mouse);
      await tester.pump();
      expect(_editable, findsNothing);
      expect(log, ['Launch plan']);
    });

    testWidgets('layout: an empty text with no placeholder in a row keeps a '
        'box a click can reach', (tester) async {
      await tester.pumpWidget(
        _host(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [_controlled(initial: '')],
          ),
        ),
      );
      expect(tester.getSize(_subject).width, greaterThanOrEqualTo(28));
      await _doubleTap(tester, kind: PointerDeviceKind.mouse);
      expect(_editable, findsOneWidget);
    });

    testWidgets('focus: the view reports focus only while it holds it', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final other = FocusNode();
      addTearDown(other.dispose);
      await tester.pumpWidget(_keyboardHost(_controlled(other: other)));
      expect(
        tester.getSemantics(find.bySemanticsLabel(_label)),
        isSemantics(label: _label, isFocused: false, isTextField: true),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(
        tester.getSemantics(find.bySemanticsLabel(_label)),
        isSemantics(label: _label, isFocused: true, isTextField: true),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      await tester.pump();
      other.requestFocus();
      await tester.pump();
      expect(_editable, findsNothing);
      expect(
        tester.getSemantics(find.bySemanticsLabel(_label)),
        isSemantics(label: _label, isFocused: false, isTextField: true),
      );
      handle.dispose();
    });

    testWidgets('look: the tap surface adds no second ring and no hover or '
        'press overlay', (tester) async {
      await tester.pumpWidget(
        _keyboardHost(
          ColumnLayout(
            mainAxisSize: MainAxisSize.min,
            children: [
              _controlled(),
              StratumInkWell(
                onTap: () {},
                child: const SizedBox(
                  width: 60,
                  height: 40,
                  child: Text('Ink'),
                ),
              ),
            ],
          ),
        ),
      );
      final control = find.byType(StratumInkWell).last;
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(control));
      await tester.pumpAndSettle();
      expect(_overlayColors(tester, control), [fakeHover]);

      expect(_ring, findsOneWidget);
      await mouse.moveTo(tester.getCenter(_subject));
      await tester.pumpAndSettle();
      expect(_ring, findsOneWidget);
      expect(_overlayColors(tester, _subject), isEmpty);
      await mouse.down(tester.getCenter(_subject));
      await tester.pumpAndSettle();
      expect(_ring, findsOneWidget);
      expect(_overlayColors(tester, _subject), isEmpty);
      await mouse.up();
    });

    testWidgets('layout: a long draft in a row of limited width scrolls inside '
        'the room the row gives and keeps the caret visible', (tester) async {
      await tester.pumpWidget(
        _host(
          SizedBox(
            width: 120,
            child: Row(children: [Flexible(child: _controlled())]),
          ),
        ),
      );
      await _edit(
        tester,
        'A board name that is far longer than the room the row gives it',
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final box = tester.getRect(_subject);
      expect(box.width, lessThanOrEqualTo(120));
      final editable = tester.allRenderObjects
          .whereType<RenderEditable>()
          .single;
      final caret = editable.getLocalRectForCaret(
        tester.widget<EditableText>(_editable).controller.selection.extent,
      );
      expect(
        caret.right - editable.offset.pixels,
        lessThanOrEqualTo(box.width + 1),
      );
      expect(editable.offset.pixels, greaterThan(0));
    });

    testWidgets('disabled: no click, double tap, or long press focuses the '
        'value, draws a ring, or starts an edit, and Tab skips it', (
      tester,
    ) async {
      await tester.pumpWidget(_keyboardHost(_controlled(disabled: true)));
      await _singleTap(tester, kind: PointerDeviceKind.mouse);
      await _singleTap(tester);
      expect(
        tester.binding.focusManager.primaryFocus?.debugLabel,
        isNot(_viewFocusLabel),
      );
      expect(_ringState(tester), FullWidgetState.normal);
      await _doubleTap(tester, kind: PointerDeviceKind.mouse);
      await _doubleTap(tester);
      await _longPress(tester);
      expect(_editable, findsNothing);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(_editable, findsNothing);
    });

    testWidgets('status: each status text shows in the status row with its '
        'glyph, and the most severe wins', (tester) async {
      for (final (text, glyph, error, warning, success) in [
        (_error, '⚠', _error, null, null),
        (_warning, '⚠', null, _warning, null),
        (_success, '✓', null, null, _success),
      ]) {
        await tester.pumpWidget(
          _host(_field(error: error, warning: warning, success: success)),
        );
        expect(find.text(text), findsOneWidget);
        expect(find.text(glyph), findsOneWidget);
      }
      await tester.pumpWidget(
        _host(_field(error: _error, warning: _warning, success: _success)),
      );
      expect(find.text(_error), findsOneWidget);
      expect(find.text(_warning), findsNothing);
      expect(find.text(_success), findsNothing);
    });

    testWidgets('status: no status text shows no status row', (tester) async {
      await tester.pumpWidget(_host(_field()));
      expect(find.text('⚠'), findsNothing);
      expect(find.text('✓'), findsNothing);
    });

    testWidgets('look: a status paints its fill and the shaded style paints '
        'the shaded fill on hover', (tester) async {
      await tester.pumpWidget(_pageHost(_field()));
      expect(_fill(tester), isNull);
      await tester.pumpWidget(_pageHost(_field(error: _error)));
      await tester.pumpAndSettle();
      expect(
        _fill(tester),
        isSameColorAs(fakeTheme.color.background.subtle.negative),
      );
      await tester.pumpWidget(
        _pageHost(_field(style: StratumFieldStyle.shaded)),
      );
      await _hover(tester);
      await tester.pumpAndSettle();
      expect(
        _fill(tester),
        isSameColorAs(fakeTheme.color.background.control.inputShaded),
      );
    });

    testWidgets('size: the custom width is the width and the custom height '
        'the least height of the box', (tester) async {
      await tester.pumpWidget(
        _host(_field(customWidth: 200, customHeight: 40)),
      );
      expect(tester.getSize(_subject).width, 200);
      expect(tester.getSize(_subject).height, 40);
    });

    testWidgets('size: with no custom size the box is 30 tall and fills its '
        'parent', (tester) async {
      await tester.pumpWidget(_host(SizedBox(width: 300, child: _field())));
      expect(tester.getSize(_subject), const Size(300, 30));
    });

    testWidgets('right to left: the text starts at the right edge', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          SizedBox(width: 300, child: _field()),
          textDirection: TextDirection.rtl,
        ),
      );
      expect(
        tester.getTopRight(find.text(_name)).dx,
        closeTo(tester.getTopRight(_subject).dx - 8, 0.5),
      );
    });

    testWidgets('right to left: editing follows the text direction', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          SizedBox(width: 300, child: _controlled()),
          textDirection: TextDirection.rtl,
        ),
      );
      await startEditingByKeyboard(tester);
      expect(
        tester.allRenderObjects
            .whereType<RenderEditable>()
            .single
            .textDirection,
        TextDirection.rtl,
      );
      expect(
        tester.getTopRight(_editable).dx,
        closeTo(tester.getTopRight(_subject).dx - 8, 0.5),
      );
    });
  });

  group('StratumInlineEditableText accessibility gate', () {
    testWidgets('contrast and labels: the shown text reaches 4.5:1 over the '
        'status fill and the node is labeled', (tester) async {
      final handle = tester.ensureSemantics();
      final theme = defaultThemeSet.light;
      await tester.pumpWidget(_pageHost(_field(error: _error), theme: theme));
      await tester.pumpAndSettle();
      final page = theme.color.background.defaults.normal;
      final ink = tester.widget<Text>(find.text(_name)).style!.color!;
      expect(
        _contrast(ink, Color.alphaBlend(_fill(tester)!, page)),
        greaterThanOrEqualTo(4.5),
      );
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('keyboard and focus: Tab reaches the value with a ring and '
        'Tab again leaves it', (tester) async {
      final other = FocusNode();
      addTearDown(other.dispose);
      await tester.pumpWidget(_keyboardHost(_controlled(other: other)));
      await tester.pumpAndSettle();
      final idle = _ringColor(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(_ringState(tester), FullWidgetState.focused);
      expect(_ringColor(tester), isNot(isSameColorAs(idle)));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(other.hasFocus, isTrue);
    });

    for (final (source, app, platform) in [
      ('no', false, false),
      ('app', true, false),
      ('platform', false, true),
    ]) {
      final reduced = app || platform;
      testWidgets('reduced motion: with $source reduced motion one frame '
          'after the change ${reduced ? 'shows' : 'still moves to'} the '
          'error fill', (tester) async {
        if (platform) {
          tester.platformDispatcher.accessibilityFeaturesTestValue =
              const FakeAccessibilityFeatures(reduceMotion: true);
          addTearDown(
            tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
          );
        }
        Widget host({String? error}) => MediaQuery(
          data: MediaQueryData(disableAnimations: app),
          child: _host(_field(error: error)),
        );
        await tester.pumpWidget(host(error: _error));
        await tester.pumpAndSettle();
        final target = _fill(tester)!;
        await tester.pumpWidget(host());
        await tester.pumpAndSettle();
        await tester.pumpWidget(host(error: _error));
        await tester.pump();
        expect(
          _fill(tester),
          reduced ? isSameColorAs(target) : isNot(isSameColorAs(target)),
        );
      });
    }

    testWidgets('text scale: twice the text size shows no overflow and the '
        'box grows', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: _host(
            _field(
              text: 'A board name long enough to wrap',
              customWidth: 240,
              error: 'An error message that wraps',
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(_subject).height, greaterThan(28));
    });

    testWidgets('text scale: editing at twice the text size shows no '
        'overflow', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: _host(_controlled()),
        ),
      );
      await startEditingByKeyboard(tester);
      expect(tester.takeException(), isNull);
      expect(tester.getSize(_subject).height, greaterThan(28));
    });

    testWidgets('target size: the value is 30 tall, meets 24 by 24, and Tab '
        'with Enter starts the same edit', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_keyboardHost(_controlled()));
      await expectLater(
        tester,
        meetsGuideline(
          const MinimumTapTargetGuideline(size: Size(24, 24), link: ''),
        ),
      );
      expect(tester.getSize(_subject).height, 30);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(_editable, findsOneWidget);
      handle.dispose();
    });

    testWidgets('screen reader: a text field with its label, its text, and '
        'the edit hint', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_controlled()));
      expect(
        tester.getSemantics(find.bySemanticsLabel(_label)),
        isSemantics(
          label: _label,
          value: _name,
          hint: _en.editHint,
          isTextField: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('keyboard and focus: the value is one focus target, the '
        'named text field', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_controlled()));
      final targets = find.semantics.byFlag(SemanticsFlag.isFocusable);
      expect(targets, findsOne);
      expect(
        targets.evaluate().single,
        isSemantics(
          label: _label,
          value: _name,
          hint: _en.editHint,
          isTextField: true,
          isFocusable: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('screen reader: the edit hint reads in the language of the '
        'app', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        Localizations(
          locale: const Locale('th'),
          delegates: const [DefaultWidgetsLocalizations.delegate],
          child: _host(_controlled()),
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel(_label)).hint,
        _th.editHint,
      );
      handle.dispose();
    });

    testWidgets('screen reader: while editing the field keeps its label and '
        'reads focused with the typed text', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_controlled()));
      await _edit(tester, 'Launch plan');
      expect(
        tester.getSemantics(_editable),
        isSemantics(
          label: _label,
          value: 'Launch plan',
          isTextField: true,
          isFocused: true,
          isFocusable: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('screen reader: a disabled value reads disabled with no '
        'tap or focus action', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_controlled(disabled: true)));
      expect(
        tester.getSemantics(find.bySemanticsLabel(_label)),
        isSemantics(
          label: _label,
          value: _name,
          isTextField: true,
          hasEnabledState: true,
          isEnabled: false,
          hasTapAction: false,
          hasFocusAction: false,
        ),
      );
      handle.dispose();
    });

    testWidgets('screen reader: a status message is the hint the field '
        'reads', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(_field(error: _error, onSubmitted: (_) {})),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel(_label)).hint,
        '$_error\n${_en.editHint}',
      );
      handle.dispose();
    });

    testWidgets('contrast in every theme: the shown text reaches 4.5:1 and the '
        'placeholder keeps its pinned shortfall', (tester) async {
      final themes = [
        ('light', defaultThemeSet.light),
        ('dark', defaultThemeSet.dark!),
        ('highContrastLight', defaultThemeSet.highContrastLight!),
        ('highContrastDark', defaultThemeSet.highContrastDark!),
      ];
      final low = <String>[];
      for (final (name, theme) in themes) {
        final page = theme.color.background.defaults.normal;
        await tester.pumpWidget(
          _pageHost(
            _field(text: '', placeholder: _placeholder),
            theme: theme,
          ),
        );
        await tester.pumpAndSettle();
        final placeholder = _contrast(
          tester.widget<Text>(find.text(_placeholder)).style!.color!,
          page,
        );
        if (placeholder < 4.5) {
          low.add('$name: placeholder ${placeholder.toStringAsFixed(2)}:1');
        }
        await tester.pumpWidget(_pageHost(_field(), theme: theme));
        await tester.pumpAndSettle();
        final shown = _contrast(
          tester.widget<Text>(find.text(_name)).style!.color!,
          page,
        );
        if (shown < 4.5) low.add('$name: text ${shown.toStringAsFixed(2)}:1');
      }
      // The placeholder takes `text.default.secondary` as Figma draws it,
      // 3.98:1 on the light page, the same as the text area's.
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
            _field(error: error, warning: warning, success: success),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text(glyph), findsOneWidget);
        expect(find.text(text), findsOneWidget);
      }
    });

    testWidgets('pointer and drag: a double tap or a long press starts '
        'editing, so no drag is needed', (tester) async {
      await tester.pumpWidget(_host(_controlled()));
      await _doubleTap(tester);
      expect(_editable, findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(_editable, findsNothing);
      await _longPress(tester);
      expect(_editable, findsOneWidget);
    });

    testWidgets('theme look: the status fill follows the theme with no custom '
        'style', (tester) async {
      await tester.pumpWidget(
        _pageHost(_field(error: _error), theme: defaultThemeSet.light),
      );
      await tester.pumpAndSettle();
      final light = _fill(tester)!;
      await tester.pumpWidget(
        _pageHost(_field(error: _error), theme: defaultThemeSet.dark),
      );
      await tester.pumpAndSettle();
      expect(_fill(tester), isNot(isSameColorAs(light)));
    });
  });

  group('StratumInlineEditableText pointer', () {
    /// The cell that holds the text: the surface in view mode, the layout
    /// under the editor's tap region in edit mode.
    Finder box() => find.byType(TextFieldTapRegion).evaluate().isEmpty
        ? find.descendant(of: _subject, matching: find.byType(StratumInkWell))
        : find
              .descendant(
                of: find.byType(TextFieldTapRegion),
                matching: find.byType(ContainerLayout),
              )
              .first;

    testWidgets('mouse cursor: an enabled value shows the text cursor at rest '
        'and while editing', (tester) async {
      await tester.pumpWidget(
        _host(_field(onSubmitted: (_) {}, customHeight: 48)),
      );
      final view = tester.getRect(box());
      for (final at in [view.topLeft + const Offset(3, 3), view.center]) {
        expect(await cursorAt(tester, at), SystemMouseCursors.text);
      }
      await startEditingByKeyboard(tester);
      final edit = tester.getRect(box());
      for (final at in [
        edit.topLeft + const Offset(3, 3),
        Offset(edit.left + 3, edit.center.dy),
        Offset(edit.right - 3, edit.bottom - 3),
      ]) {
        expect(await cursorAt(tester, at), SystemMouseCursors.text);
      }
    });

    testWidgets('mouse cursor: a read only value shows the basic cursor', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_field(customHeight: 48)));
      final view = tester.getRect(box());
      for (final at in [view.topLeft + const Offset(3, 3), view.center]) {
        expect(await cursorAt(tester, at), SystemMouseCursors.basic);
      }
    });

    testWidgets('double click in the box padding starts editing', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(_field(onSubmitted: (_) {}, customHeight: 48)),
      );
      final at = tester.getRect(box()).topLeft + const Offset(3, 3);
      await tester.tapAt(at, kind: PointerDeviceKind.mouse);
      await tester.pump(kDoubleTapMinTime);
      await tester.tapAt(at, kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();
      expect(_editable, findsOneWidget);
    });

    testWidgets('click in the box padding while editing keeps the field '
        'focused', (tester) async {
      await tester.pumpWidget(
        _host(_field(onSubmitted: (_) {}, customHeight: 48)),
      );
      await _doubleTap(tester, kind: PointerDeviceKind.mouse);
      final edit = tester.getRect(box());
      await tester.tapAt(edit.topLeft + const Offset(3, 3));
      await tester.pump();
      expect(
        tester.state<EditableTextState>(_editable).widget.focusNode.hasFocus,
        isTrue,
      );
    });

    testWidgets('mouse cursor: a disabled box shows the forbidden cursor', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          withCursorSentinel(
            _field(onSubmitted: (_) {}, disabled: true, customHeight: 48),
          ),
        ),
      );
      final view = tester.getRect(box());
      for (final at in [view.topLeft + const Offset(3, 3), view.center]) {
        expect(await cursorAt(tester, at), SystemMouseCursors.forbidden);
      }
    });
  });

  group('StratumInlineEditableText touch handles', () {
    const touch = TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
    });

    bool handlesShown(WidgetTester tester) =>
        tester
            .state<EditableTextState>(_editable)
            .selectionOverlay
            ?.handlesAreVisible ??
        false;

    bool showsHandles(WidgetTester tester) =>
        tester.widget<EditableText>(_editable).showSelectionHandles;

    Future<void> pumpEditing(WidgetTester tester) async {
      await tester.pumpWidget(
        _localized(
          _keyboardHost(_field(text: 'hello world', onSubmitted: (_) {})),
        ),
      );
      await _doubleTap(tester);
    }

    testWidgets('selection: a long press on the text draws the handles', (
      tester,
    ) async {
      await pumpEditing(tester);
      await tester.longPress(_editable);
      await tester.pumpAndSettle();
      expect(handlesShown(tester), isTrue);
    }, variant: touch);

    testWidgets('selection: a tap on the text draws the handles', (
      tester,
    ) async {
      await pumpEditing(tester);
      await tester.tap(_editable);
      await tester.pumpAndSettle();
      expect(handlesShown(tester), isTrue);
    }, variant: touch);

    testWidgets('selection: a long press on the value opens the editor with '
        'a collapsed caret and no handles', (tester) async {
      await tester.pumpWidget(
        _localized(
          _keyboardHost(_field(text: 'hello world', onSubmitted: (_) {})),
        ),
      );
      await _longPress(tester);
      expect(_editable, findsOneWidget);
      expect(
        tester.widget<EditableText>(_editable).controller.selection,
        const TextSelection.collapsed(offset: 11),
      );
      expect(showsHandles(tester), isFalse);
      expect(handlesShown(tester), isFalse);
    }, variant: touch);

    testWidgets('selection: a keyboard selection after a long press hides '
        'the handles', (tester) async {
      await pumpEditing(tester);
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
      await pumpEditing(tester);
      final start = tester.getTopLeft(_editable) + const Offset(2, 8);
      final gesture = await tester.startGesture(
        start,
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump();
      await gesture.moveBy(const Offset(20, 0));
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();
      expect(
        tester.state<EditableTextState>(_editable).selectionOverlay,
        isNotNull,
      );
      expect(
        tester.widget<EditableText>(_editable).controller.selection.isCollapsed,
        isFalse,
      );
      expect(handlesShown(tester), isFalse);
    }, variant: touch);

    testWidgets('selection: editing again after a commit starts with the '
        'handles hidden', (tester) async {
      await pumpEditing(tester);
      await tester.longPress(_editable);
      await tester.pumpAndSettle();
      expect(showsHandles(tester), isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(_editable, findsNothing);
      await _doubleTap(tester);
      expect(showsHandles(tester), isFalse);
    }, variant: touch);

    testWidgets('selection: a field disabled while editing leaves edit mode, '
        'so no handles remain', (tester) async {
      var disabled = false;
      late StateSetter update;
      await tester.pumpWidget(
        _localized(
          _keyboardHost(
            StatefulBuilder(
              builder: (context, setState) {
                update = setState;
                return _field(
                  text: 'hello world',
                  onSubmitted: (_) {},
                  disabled: disabled,
                );
              },
            ),
          ),
        ),
      );
      await _doubleTap(tester);
      await tester.longPress(_editable);
      await tester.pumpAndSettle();
      expect(showsHandles(tester), isTrue);
      update(() => disabled = true);
      await tester.pumpAndSettle();
      expect(_editable, findsNothing);
    }, variant: touch);
  });
  group('StratumInlineEditableText select tooltip', () {
    Future<void> selectWhileEditing(WidgetTester tester) async {
      await _doubleTap(tester);
      await tester.longPress(_editable);
      await tester.pump(const Duration(milliseconds: 400));
    }

    testWidgets('select tooltip: selecting text while editing shows it', (
      tester,
    ) async {
      await tester.pumpWidget(
        _localized(_keyboardHost(_field(onSubmitted: (_) {}))),
      );

      await selectWhileEditing(tester);

      expect(find.byType(StratumSelectTooltip), findsOneWidget);
    });

    testWidgets('select tooltip: a selection actions builder changes the '
        'actions it shows', (tester) async {
      await tester.pumpWidget(
        _localized(
          _keyboardHost(
            _field(
              onSubmitted: (_) {},
              selectionActionsBuilder: (context, actions) => [
                ...actions,
                StratumSelectTooltipItem(
                  action: StratumSelectTooltipAction.custom,
                  label: 'Own action',
                  onPressed: () {},
                ),
              ],
            ),
          ),
        ),
      );

      await selectWhileEditing(tester);

      expect(
        find.descendant(
          of: find.byType(StratumSelectTooltip),
          matching: find.byWidgetPredicate(
            (widget) => widget is StratumButton && widget.label == 'Own action',
          ),
        ),
        findsOneWidget,
      );
    });

    testWidgets('select tooltip: a context menu builder replaces the '
        'toolbar', (tester) async {
      await tester.pumpWidget(
        _localized(
          _keyboardHost(
            _field(
              onSubmitted: (_) {},
              contextMenuBuilder: (context, state) =>
                  const SizedBox(key: Key('own-menu')),
            ),
          ),
        ),
      );

      await selectWhileEditing(tester);

      expect(find.byKey(const Key('own-menu')), findsOneWidget);
      expect(find.byType(StratumSelectTooltip), findsNothing);
    });
  });
}
