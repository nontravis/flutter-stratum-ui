import 'package:flutter/gestures.dart' show PointerDeviceKind, kSecondaryButton;
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/select_tooltip/stratum_select_tooltip_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/select_tooltip/stratum_select_tooltip_defaults.dart';
import 'package:flutter_stratum_ui/src/components/common/model/select_tooltip/stratum_select_tooltip_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/select_tooltip/stratum_select_tooltip_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_input/stratum_text_input_left_item.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/caret.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/chat_message_input.dart';
import 'package:flutter_stratum_ui/src/components/form/combobox/combobox.dart';
import 'package:flutter_stratum_ui/src/components/form/editable_text/inline_editable_text.dart';
import 'package:flutter_stratum_ui/src/components/form/number_input/number_input.dart';
import 'package:flutter_stratum_ui/src/components/form/stepper/stepper.dart';
import 'package:flutter_stratum_ui/src/components/form/text_area/text_area.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/tag_input.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/text_input.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/select_tooltip.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart' show defaultThemeSet;

const _text = 'hello world';

/// How long a test waits for the tooltip to fade in.
const _settle = Duration(milliseconds: 400);

/// What a test wires into an editor.
class _Wiring {
  const new({
    required this.controller,
    this.actions,
    this.menu,
    this.disabled = false,
  });

  final TextEditingController controller;
  final SelectTooltipActionsBuilder? actions;
  final EditableTextContextMenuBuilder? menu;
  final bool disabled;
}

/// One public editor under test.
class _Host {
  const new(this.name, this.build, this.root, {this.prepare});

  final String name;
  final Widget Function(_Wiring wiring) build;
  final Finder Function() root;

  /// Brings the editor to the state a press on its text can select.
  final Future<void> Function(WidgetTester tester)? prepare;
}

final List<_Host> _hosts = [
  _Host(
    'text input',
    (w) => StratumTextInput(
      controller: w.controller,
      label: 'Name',
      disabled: w.disabled,
      selectionActionsBuilder: w.actions,
      contextMenuBuilder: w.menu,
    ),
    () => find.byType(StratumTextInput),
  ),
  _Host(
    'tag input',
    (w) => StratumTagInput(
      label: 'Tags',
      disabled: w.disabled,
      selectionActionsBuilder: w.actions,
      contextMenuBuilder: w.menu,
    ),
    () => find.byType(StratumTagInput),
    prepare: (tester) async {
      await tester.enterText(find.byType(EditableText), 'hello');
      await tester.pump();
    },
  ),
  _Host(
    'number input',
    (w) => StratumNumberInput(
      value: 12345,
      label: 'Count',
      disabled: w.disabled,
      onChanged: (_) {},
      selectionActionsBuilder: w.actions,
      contextMenuBuilder: w.menu,
    ),
    () => find.byType(StratumNumberInput),
  ),
  _Host(
    'stepper',
    (w) => StratumStepper(
      value: 12345,
      label: 'Count',
      disabled: w.disabled,
      onChanged: (_) {},
      selectionActionsBuilder: w.actions,
      contextMenuBuilder: w.menu,
    ),
    () => find.byType(StratumStepper),
  ),
  _Host(
    'text area',
    (w) => StratumTextArea(
      controller: w.controller,
      label: 'Notes',
      disabled: w.disabled,
      selectionActionsBuilder: w.actions,
      contextMenuBuilder: w.menu,
    ),
    () => find.byType(StratumTextArea),
  ),
  _Host(
    'inline editable text',
    (w) => StratumInlineEditableText(
      text: _text,
      semanticLabel: 'Board name',
      disabled: w.disabled,
      onSubmitted: (_) {},
      selectionActionsBuilder: w.actions,
      contextMenuBuilder: w.menu,
    ),
    () => find.byType(StratumInlineEditableText),
    prepare: (tester) async {
      await tester.tap(find.text(_text));
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.byType(StratumSelectTooltip), findsNothing);
    },
  ),
  _Host(
    'combobox',
    (w) => StratumCombobox<String>(
      optionsBuilder: (query) => const ['Algeria', 'Argentina'],
      value: 'Algeria',
      label: 'Country',
      disabled: w.disabled,
      selectionActionsBuilder: w.actions,
      contextMenuBuilder: w.menu,
    ),
    () => find.byType(StratumCombobox<String>),
  ),
];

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

StratumSelectTooltipLayout _layout(WidgetTester tester) =>
    tester.widget<StratumSelectTooltip>(_tooltip).layout;

StratumSelectTooltipItem _custom(String label) => StratumSelectTooltipItem(
  action: StratumSelectTooltipAction.custom,
  label: label,
  onPressed: () {},
);

/// The editor's text part when it draws one, else its root.
Finder _target(Finder root) {
  final inner = find.descendant(of: root, matching: find.byType(EditableText));
  return inner.evaluate().isEmpty ? root : inner;
}

Future<void> _pumpHost(
  WidgetTester tester,
  _Host host, {
  SelectTooltipActionsBuilder? appWide,
  SelectTooltipActionsBuilder? actions,
  EditableTextContextMenuBuilder? menu,
  bool disabled = false,
}) async {
  final controller = TextEditingController(text: _text);
  addTearDown(controller.dispose);
  await tester.pumpWidget(
    _app(
      host.build(
        _Wiring(
          controller: controller,
          actions: actions,
          menu: menu,
          disabled: disabled,
        ),
      ),
      appWide: appWide,
    ),
  );
  await host.prepare?.call(tester);
}

Future<void> _longPress(
  WidgetTester tester,
  Finder target, {
  bool warnIfMissed = true,
}) async {
  await tester.longPress(target, warnIfMissed: warnIfMissed);
  await tester.pump(_settle);
}

Future<void> _pressShiftF10(WidgetTester tester) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
  await tester.sendKeyEvent(LogicalKeyboardKey.f10);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
  await tester.pump(_settle);
}

void main() {
  for (final host in _hosts) {
    group(host.name, () {
      testWidgets('touch long-press opens the row of the select tooltip', (
        tester,
      ) async {
        await _pumpHost(tester, host);

        await _longPress(tester, _target(host.root()));

        expect(_tooltip, findsOneWidget);
        expect(_layout(tester), StratumSelectTooltipLayout.horizontal);
      });

      testWidgets('a secondary click opens the list', (tester) async {
        await _pumpHost(tester, host);

        await tester.tapAt(
          tester.getCenter(_target(host.root())),
          buttons: kSecondaryButton,
          kind: PointerDeviceKind.mouse,
        );
        await tester.pump(_settle);

        expect(_tooltip, findsOneWidget);
        expect(_layout(tester), StratumSelectTooltipLayout.vertical);
      });

      testWidgets('Shift+F10 in a focused editor opens the list', (
        tester,
      ) async {
        await _pumpHost(tester, host);
        await tester.tap(_target(host.root()));
        await tester.pump();

        await _pressShiftF10(tester);

        expect(_tooltip, findsOneWidget);
        expect(_layout(tester), StratumSelectTooltipLayout.vertical);
      });

      testWidgets("the field's actions callback runs after the app-wide one", (
        tester,
      ) async {
        var seenByField = <String>[];
        await _pumpHost(
          tester,
          host,
          appWide: (context, actions) => [...actions, _custom('App wide')],
          actions: (context, actions) {
            seenByField = [for (final item in actions) item.label ?? ''];
            return [...actions, _custom('Field')];
          },
        );

        await _longPress(tester, _target(host.root()));

        expect(seenByField, contains('App wide'));
        expect(_labels(tester).takeLast(2), ['App wide', 'Field']);
      });

      testWidgets("the field's own context menu builder replaces the toolbar", (
        tester,
      ) async {
        await _pumpHost(
          tester,
          host,
          menu: (context, state) => const SizedBox(key: Key('own-menu')),
        );

        await _longPress(tester, _target(host.root()));

        expect(find.byKey(const Key('own-menu')), findsOneWidget);
        expect(_tooltip, findsNothing);
      });

      testWidgets('a disabled editor opens no toolbar', (tester) async {
        await _pumpHost(tester, host, disabled: true);

        // A disabled editor refuses the pointer, so the press is meant to miss.
        await _longPress(tester, _target(host.root()), warnIfMissed: false);

        expect(_tooltip, findsNothing);
      });
    });
  }

  /// Opens the sheet of a combobox on a phone window with [actions] and
  /// [menu] wired, types into its field, and returns the field.
  Future<Finder> openSheetField(
    WidgetTester tester, {
    SelectTooltipActionsBuilder? actions,
    EditableTextContextMenuBuilder? menu,
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _app(
        StratumCombobox<String>(
          optionsBuilder: (query) => const ['Algeria', 'Argentina'],
          label: 'Country',
          selectionActionsBuilder: actions,
          contextMenuBuilder: menu,
        ),
      ),
    );
    await tester.tap(
      find.ancestor(
        of: find.byType(StratumCaret),
        matching: find.byType(StratumInkWell),
      ),
    );
    await tester.pumpAndSettle();
    final field = find.descendant(
      of: find.byType(ModalLayout),
      matching: find.byType(EditableText),
    );
    await tester.enterText(field, 'Alg');
    await tester.pump();
    return field;
  }

  testWidgets("the combobox sheet's field opens the row", (tester) async {
    final field = await openSheetField(tester);

    await _longPress(tester, field);

    expect(_tooltip, findsOneWidget);
    expect(_layout(tester), StratumSelectTooltipLayout.horizontal);
  });

  testWidgets("the combobox sheet's field shows the field's own action", (
    tester,
  ) async {
    final field = await openSheetField(
      tester,
      actions: (context, actions) => [...actions, _custom('Field')],
    );

    await _longPress(tester, field);

    expect(_labels(tester), contains('Field'));
  });

  testWidgets("the combobox sheet's field takes the field's own menu", (
    tester,
  ) async {
    final field = await openSheetField(
      tester,
      menu: (context, state) => const SizedBox(key: Key('own-menu')),
    );

    await _longPress(tester, field);

    expect(find.byKey(const Key('own-menu')), findsOneWidget);
    expect(_tooltip, findsNothing);
  });

  testWidgets('Shift+F10 on a button inside the field opens nothing', (
    tester,
  ) async {
    final controller = TextEditingController(text: _text);
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      _app(
        StratumTextInput(
          controller: controller,
          label: 'Name',
          leftItem: StratumTextInputLeftItem.icon(
            icon: PhosphorIconsRegular.magnifyingGlass,
            semanticLabel: 'Search',
            onPressed: () {},
          ),
        ),
      ),
    );
    await tester.tap(find.byType(EditableText));
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pump();
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus,
      isFalse,
    );

    await _pressShiftF10(tester);

    expect(_tooltip, findsNothing);
  });

  testWidgets('the chat composer opens the row', (tester) async {
    final controller = TextEditingController(text: _text);
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      _app(
        SizedBox(
          width: 560,
          child: StratumChatMessageInput(
            controller: controller,
            thread: 'Support team',
            onSend: (_) {},
          ),
        ),
      ),
    );

    await _longPress(tester, find.byType(EditableText));

    expect(_tooltip, findsOneWidget);
    expect(_layout(tester), StratumSelectTooltipLayout.horizontal);
  });
}

extension on List<String> {
  List<String> takeLast(int count) => sublist(length - count);
}
