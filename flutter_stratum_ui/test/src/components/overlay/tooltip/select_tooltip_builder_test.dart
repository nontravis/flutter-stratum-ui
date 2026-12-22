import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:flutter/gestures.dart'
    show PointerDeviceKind, kPrimaryButton, kSecondaryButton;
import 'package:flutter/rendering.dart' show SelectedContent;
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/model/select_tooltip/stratum_select_tooltip_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/select_tooltip/stratum_select_tooltip_defaults.dart';
import 'package:flutter_stratum_ui/src/components/common/model/select_tooltip/stratum_select_tooltip_item.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/select_tooltip_input.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/select_tooltip.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/select_tooltip_builders.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart' show defaultThemeSet;

const _text = 'hello world';

/// The clipboard text the stub holds, null while it is empty.
String? _clipboard;

/// Stubs the platform clipboard channel with [_clipboard].
void _stubClipboard(WidgetTester tester, {String? text}) {
  _clipboard = text;
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (call) async {
      switch (call.method) {
        case 'Clipboard.setData':
          _clipboard = (call.arguments as Map)['text'] as String?;
        case 'Clipboard.getData':
          return _clipboard == null ? null : {'text': _clipboard};
        case 'Clipboard.hasStrings':
          return {'value': _clipboard?.isNotEmpty ?? false};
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

/// [child] under the Stratum theme and the app-wide select tooltip callback.
Widget _app(Widget child, {SelectTooltipActionsBuilder? appWide}) =>
    MaterialApp(
      builder: (context, home) => StratumThemeApplication(
        themes: defaultThemeSet,
        themeMode: ThemeMode.light,
        componentPartDefaults: appWide == null
            ? null
            : (theme) => {
                StratumSelectTooltip: StratumSelectTooltipDefaults(
                  actionsBuilder: appWide,
                ),
              },
        child: home!,
      ),
      home: Scaffold(body: Center(child: child)),
    );

Finder get _tooltip => find.byType(StratumSelectTooltip);

/// The labels of the buttons the tooltip draws, in order.
List<String> _labels(WidgetTester tester) => [
  for (final button in tester.widgetList<StratumButton>(
    find.descendant(of: _tooltip, matching: find.byType(StratumButton)),
  ))
    button.label,
];

EditableTextState _editable(WidgetTester tester) =>
    tester.state<EditableTextState>(find.byType(EditableText));

/// The input that opens the toolbar in [_openField].
enum _Opener {
  /// A touch on the field, then the toolbar shown as Flutter shows it.
  touch,

  /// A secondary click on the field, then the toolbar shown.
  secondaryClick,

  /// The menu key on the focused field.
  menuKey,
}

/// Pumps an [EditableText] whose toolbar is the select tooltip, then opens
/// the toolbar by [opener] over [selection] of [_text] with [clipboard] on
/// the clipboard.
///
/// Without [hasScope] the field is an app's own, outside any Stratum input
/// scope; [onCause] hears the cause of every selection change.
Future<EditableTextState> _openField(
  WidgetTester tester, {
  required TextSelection selection,
  String text = _text,
  String? clipboard,
  bool readOnly = false,
  bool obscureText = false,
  bool enableInteractiveSelection = true,
  SelectTooltipActionsBuilder? appWide,
  SelectTooltipActionsBuilder? field,
  _Opener opener = _Opener.touch,
  bool hasScope = true,
  ValueChanged<SelectionChangedCause?>? onCause,
}) async {
  _stubClipboard(tester, text: clipboard);
  final controller = TextEditingController(text: text);
  final focusNode = FocusNode();
  addTearDown(controller.dispose);
  addTearDown(focusNode.dispose);
  final editable = EditableText(
    controller: controller,
    focusNode: focusNode,
    readOnly: readOnly,
    obscureText: obscureText,
    enableInteractiveSelection: enableInteractiveSelection,
    style: const TextStyle(fontSize: 14),
    cursorColor: const Color(0xFF000000),
    backgroundCursorColor: const Color(0xFF888888),
    selectionControls: materialTextSelectionHandleControls,
    onSelectionChanged: (_, cause) => onCause?.call(cause),
    contextMenuBuilder: (context, state) =>
        selectTooltipForEditableText(context, state, actionsBuilder: field),
  );
  await tester.pumpWidget(
    _app(
      hasScope
          ? SelectTooltipInputScope(
              onMenuKey: () => _editable(tester).showToolbar(),
              child: editable,
            )
          : editable,
      appWide: appWide,
    ),
  );
  if (opener != _Opener.menuKey) {
    final isTouch = opener == _Opener.touch;
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(EditableText)),
      kind: isTouch ? PointerDeviceKind.touch : PointerDeviceKind.mouse,
      buttons: isTouch ? kPrimaryButton : kSecondaryButton,
    );
    await gesture.up();
  }
  focusNode.requestFocus();
  await tester.pump();
  controller.selection = selection;
  await tester.pump();
  final state = _editable(tester);
  await tester.runAsync(state.clipboardStatus.update);
  await tester.pump();
  if (opener == _Opener.menuKey) {
    await tester.sendKeyEvent(LogicalKeyboardKey.contextMenu);
  } else {
    expect(state.showToolbar(), isTrue);
  }
  await tester.pump();
  return state;
}

const _partial = TextSelection(baseOffset: 0, extentOffset: 5);
const _collapsed = TextSelection.collapsed(offset: 5);
const _all = TextSelection(baseOffset: 0, extentOffset: _text.length);

const List<TargetPlatform> _platforms = [
  TargetPlatform.macOS,
  TargetPlatform.iOS,
  TargetPlatform.android,
  TargetPlatform.windows,
];

/// Runs [body] once under each platform in [_platforms].
void _onEveryPlatform(
  String name,
  Future<void> Function(WidgetTester tester) body,
) {
  for (final platform in _platforms) {
    testWidgets('$name on $platform', (tester) async {
      debugDefaultTargetPlatformOverride = platform;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      await body(tester);
    });
  }
}

/// Runs the rest of the test under Android, the platform whose own copy
/// collapses the selection.
void _useAndroid() {
  debugDefaultTargetPlatformOverride = TargetPlatform.android;
  addTearDown(() => debugDefaultTargetPlatformOverride = null);
}

/// [actions] reversed with a custom Translate action last.
List<StratumSelectTooltipItem> _reversedWithTranslate(
  List<StratumSelectTooltipItem> actions,
) => [...actions.reversed, _custom('Translate', () {})];

StratumSelectTooltipItem _custom(String label, VoidCallback onPressed) =>
    StratumSelectTooltipItem(
      action: StratumSelectTooltipAction.custom,
      label: label,
      onPressed: onPressed,
    );

void main() {
  group('working actions per input row', () {
    _onEveryPlatform('an empty selection lists Paste and Select all', (
      tester,
    ) async {
      await _openField(tester, selection: _collapsed, clipboard: 'x');
      expect(_labels(tester), ['Paste', 'Select all']);
    });

    _onEveryPlatform('an obscured field hides Cut and Copy', (tester) async {
      await _openField(
        tester,
        selection: _partial,
        clipboard: 'x',
        obscureText: true,
      );
      expect(_labels(tester), ['Paste', 'Select all']);
    });

    _onEveryPlatform('a read-only obscured field hides Select all', (
      tester,
    ) async {
      await _openField(
        tester,
        selection: _partial,
        clipboard: 'x',
        readOnly: true,
        obscureText: true,
      );
      expect(_tooltip, findsNothing);
    });

    _onEveryPlatform('a field with no interactive selection hides Select all', (
      tester,
    ) async {
      await _openField(
        tester,
        selection: _partial,
        enableInteractiveSelection: false,
      );
      expect(_labels(tester), ['Cut', 'Copy']);
    });

    _onEveryPlatform('a read-only field lists Copy and Select all', (
      tester,
    ) async {
      await _openField(
        tester,
        selection: _partial,
        clipboard: 'x',
        readOnly: true,
      );
      expect(_labels(tester), ['Copy', 'Select all']);
    });

    _onEveryPlatform('an empty clipboard hides Paste', (tester) async {
      await _openField(tester, selection: _partial);
      expect(_labels(tester), ['Cut', 'Copy', 'Select all']);
    });

    _onEveryPlatform('all text selected hides Select all', (tester) async {
      await _openField(tester, selection: _all, clipboard: 'x');
      expect(_labels(tester), ['Cut', 'Copy', 'Paste']);
    });

    _onEveryPlatform('a partial selection lists all four in order', (
      tester,
    ) async {
      await _openField(tester, selection: _partial, clipboard: 'x');
      expect(_labels(tester), ['Cut', 'Copy', 'Paste', 'Select all']);
    });
  });

  testWidgets('no working action opens nothing', (tester) async {
    await _openField(
      tester,
      text: '',
      selection: const TextSelection.collapsed(offset: 0),
      readOnly: true,
    );
    expect(_tooltip, findsNothing);
  });

  group('callbacks', () {
    testWidgets('the app-wide callback adds an action to every field', (
      tester,
    ) async {
      await _openField(
        tester,
        selection: _partial,
        appWide: (context, actions) => [
          ...actions,
          _custom('Translate', () {}),
        ],
      );
      expect(_labels(tester), ['Cut', 'Copy', 'Select all', 'Translate']);
    });

    testWidgets('the field callback runs after the app-wide one', (
      tester,
    ) async {
      final seen = <String>[];
      await _openField(
        tester,
        selection: _partial,
        appWide: (context, actions) {
          seen.add('app');
          return actions.where((a) => a.label == 'Translate').isEmpty
              ? [...actions, _custom('Translate', () {})]
              : actions;
        },
        field: (context, actions) {
          seen.add('field:${actions.length}');
          return actions.reversed.toList();
        },
      );
      expect(seen, ['app', 'field:4']);
      expect(_labels(tester), ['Translate', 'Select all', 'Copy', 'Cut']);
    });

    testWidgets('an empty returned list opens nothing', (tester) async {
      await _openField(
        tester,
        selection: _partial,
        appWide: (context, actions) => const [],
      );
      expect(_tooltip, findsNothing);
    });

    testWidgets('no callback opens the working actions as they are', (
      tester,
    ) async {
      await _openField(tester, selection: _partial);
      expect(_labels(tester), ['Cut', 'Copy', 'Select all']);
    });
  });

  group('selection after each action', () {
    testWidgets('Cut collapses the selection', (tester) async {
      _useAndroid();
      final state = await _openField(
        tester,
        selection: _partial,
        clipboard: 'x',
      );
      await tester.tap(find.text('Cut'));
      await tester.pump();
      expect(state.textEditingValue.selection.isCollapsed, isTrue);
      expect(_clipboard, 'hello');
    });

    testWidgets('Paste collapses the selection', (tester) async {
      _useAndroid();
      final state = await _openField(
        tester,
        selection: _partial,
        clipboard: 'x',
      );
      await tester.tap(find.text('Paste'));
      await tester.pump();
      expect(state.textEditingValue.selection.isCollapsed, isTrue);
      expect(state.textEditingValue.text, 'x world');
    });

    testWidgets('a clipboard read that fails reports the error and leaves '
        'the text as it was', (tester) async {
      _useAndroid();
      final state = await _openField(
        tester,
        selection: _partial,
        clipboard: 'x',
      );
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async => call.method == 'Clipboard.getData'
            ? throw PlatformException(code: 'denied')
            : null,
      );
      await tester.tap(find.text('Paste'));
      await tester.pumpAndSettle();
      final error = tester.takeException();
      expect(error, isA<PlatformException>());
      expect(state.textEditingValue.text, _text);
    });

    testWidgets('Copy keeps the selection in an editable field', (
      tester,
    ) async {
      _useAndroid();
      final state = await _openField(tester, selection: _partial);
      await tester.tap(find.text('Copy'));
      await tester.pump();
      expect(state.textEditingValue.selection, _partial);
      expect(_clipboard, 'hello');
    });

    testWidgets('Copy keeps the selection in a selectable region', (
      tester,
    ) async {
      _useAndroid();
      _stubClipboard(tester);
      SelectedContent? selected;
      await tester.pumpWidget(
        _app(
          SelectionArea(
            onSelectionChanged: (content) => selected = content,
            contextMenuBuilder: selectTooltipForSelectableRegion,
            child: const Text(_text),
          ),
        ),
      );
      await tester.longPress(find.text(_text));
      await tester.pump();
      expect(selected, isNotNull);
      await tester.tap(find.text('Copy'));
      await tester.pump();
      expect(_clipboard, isNotEmpty);
      expect(selected?.plainText, _clipboard);
    });
  });

  group('edit cause', () {
    // A touch-opened row edits as a touch, so the field keeps its touch
    // handles; a list edits as the keyboard, which draws none.
    for (final (opener, hasScope, cause) in [
      (_Opener.touch, false, SelectionChangedCause.tap),
      (_Opener.touch, true, SelectionChangedCause.tap),
      (_Opener.secondaryClick, true, SelectionChangedCause.keyboard),
      (_Opener.menuKey, true, SelectionChangedCause.keyboard),
    ]) {
      for (final label in ['Cut', 'Paste', 'Select all']) {
        final field = hasScope ? 'a Stratum field' : "an app's own field";
        testWidgets('$label opened by ${opener.name} in $field edits with '
            'the ${cause.name} cause', (tester) async {
          _useAndroid();
          final causes = <SelectionChangedCause?>[];
          await _openField(
            tester,
            selection: _partial,
            clipboard: 'x',
            opener: opener,
            hasScope: hasScope,
            onCause: causes.add,
          );
          causes.clear();
          await tester.tap(find.text(label));
          await tester.pumpAndSettle();
          expect(causes, isNotEmpty);
          expect(causes.first, cause);
        });
      }
    }
  });

  group('closing', () {
    testWidgets('Select all in a selectable region closes the toolbar', (
      tester,
    ) async {
      _useAndroid();
      _stubClipboard(tester);
      await tester.pumpWidget(
        _app(
          const SelectionArea(
            contextMenuBuilder: selectTooltipForSelectableRegion,
            child: Text(_text),
          ),
        ),
      );
      await tester.longPress(find.text(_text));
      await tester.pump();
      await tester.tap(find.text('Select all'));
      await tester.pumpAndSettle();
      expect(_tooltip, findsNothing);
    });

    testWidgets('an action closes the toolbar', (tester) async {
      await _openField(tester, selection: _partial);
      await tester.tap(find.text('Copy'));
      await tester.pumpAndSettle();
      expect(_tooltip, findsNothing);
    });

    testWidgets('an app action runs, then the toolbar closes', (tester) async {
      var ran = 0;
      var openWhileRunning = false;
      await _openField(
        tester,
        selection: _partial,
        appWide: (context, actions) => [
          _custom('Translate', () {
            ran++;
            openWhileRunning = _tooltip.evaluate().isNotEmpty;
          }),
        ],
      );
      await tester.tap(find.text('Translate'));
      await tester.pumpAndSettle();
      expect(ran, 1);
      expect(openWhileRunning, isTrue);
      expect(_tooltip, findsNothing);
    });
  });

  testWidgets('a region passes its actions through the app-wide callback', (
    tester,
  ) async {
    _stubClipboard(tester);
    await tester.pumpWidget(
      _app(
        const SelectionArea(
          contextMenuBuilder: selectTooltipForSelectableRegion,
          child: Text(_text),
        ),
        appWide: (context, actions) => [..._reversedWithTranslate(actions)],
      ),
    );
    await tester.longPress(find.text(_text));
    await tester.pump();
    expect(_labels(tester), ['Select all', 'Copy', 'Translate']);
  });

  testWidgets('a selectable region builds the same toolbar', (tester) async {
    _stubClipboard(tester);
    await tester.pumpWidget(
      _app(
        const SelectionArea(
          contextMenuBuilder: selectTooltipForSelectableRegion,
          child: Text(_text),
        ),
      ),
    );
    await tester.longPress(find.text(_text));
    await tester.pump();
    expect(_labels(tester), ['Copy', 'Select all']);
  });

  testWidgets('a region whose Stratum theme sits inside a route opens the '
      'toolbar in that theme', (tester) async {
    _stubClipboard(tester);
    await tester.pumpWidget(
      MaterialApp(
        home: StratumThemeApplication(
          themes: defaultThemeSet,
          themeMode: ThemeMode.light,
          child: const Center(
            child: SelectionArea(
              contextMenuBuilder: selectTooltipForSelectableRegion,
              child: Text(_text),
            ),
          ),
        ),
      ),
    );
    await tester.longPress(find.text(_text));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(_labels(tester), ['Copy', 'Select all']);
  });
}
