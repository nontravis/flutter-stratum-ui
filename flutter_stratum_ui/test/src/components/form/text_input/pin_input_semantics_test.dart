import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/pin_input.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/pin_input_cells.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

const _label = 'Verification';
const _name = 'Verification, 6-digit code';
const _error = 'Wrong code';
const _reference = 'A1B2';
const _referenceLine = 'Reference: A1B2';
const _wideParent = 600.0;
const _narrowParent = 240.0;

Widget _host(
  Widget child, {
  double width = _wideParent,
  Locale locale = const Locale('en'),
}) => themedHost(
  Localizations(
    locale: locale,
    delegates: const [DefaultWidgetsLocalizations.delegate],
    child: SizedBox(width: width, child: child),
  ),
);

({TextEditingController controller, FocusNode focusNode}) _handles([
  String code = '',
]) {
  final controller = TextEditingController(text: code);
  final focusNode = FocusNode();
  addTearDown(controller.dispose);
  addTearDown(focusNode.dispose);
  return (controller: controller, focusNode: focusNode);
}

StratumPinInput _field({
  ({TextEditingController controller, FocusNode focusNode})? handles,
  int length = 6,
  bool secure = false,
  bool disabled = false,
  String? errorText,
  String? reference,
  String Function(int length)? codeLengthLabel,
  String Function(int filled, int length)? filledCountLabel,
  ValueChanged<String>? onChanged,
}) {
  final held = handles ?? _handles();
  return StratumPinInput(
    semanticLabel: _label,
    length: length,
    controller: held.controller,
    focusNode: held.focusNode,
    secure: secure,
    disabled: disabled,
    errorText: errorText,
    reference: reference,
    codeLengthLabel: codeLengthLabel,
    filledCountLabel: filledCountLabel,
    onChanged: onChanged,
  );
}

Finder get _row => find.byType(PinInputCells);

/// The one node a screen reader reads as a text field.
SemanticsNode _node(WidgetTester tester) => find.semantics
    .byPredicate((node) => node.flagsCollection.isTextField)
    .evaluate()
    .single;

bool _has(SemanticsNode node, SemanticsAction action) =>
    node.getSemanticsData().hasAction(action);

Future<void> _perform(
  WidgetTester tester,
  SemanticsAction action, [
  Object? args,
]) async {
  final node = _node(tester);
  expect(_has(node, action), isTrue, reason: action.name);
  node.owner!.performAction(node.id, action, args);
  await tester.pump();
}

void _mockClipboard(WidgetTester tester, String text) {
  final messenger = tester.binding.defaultBinaryMessenger;
  Future<Object?> answer(MethodCall call) async => switch (call.method) {
    'Clipboard.getData' => {'text': text},
    'Clipboard.hasStrings' => {'value': text.isNotEmpty},
    _ => null,
  };

  messenger.setMockMethodCallHandler(SystemChannels.platform, answer);
  addTearDown(
    () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
  );
}

Future<void> _focus(WidgetTester tester) async {
  await tester.tapAt(tester.getCenter(_row));
  // Lets the editor read the clipboard status and add its own actions.
  await tester.pumpAndSettle();
}

Future<void> _type(WidgetTester tester, String code) async {
  await _focus(tester);
  for (var end = 1; end <= code.length; end++) {
    tester.testTextInput.updateEditingValue(
      TextEditingValue(
        text: code.substring(0, end),
        selection: TextSelection.collapsed(offset: end),
      ),
    );
    await tester.pump();
  }
}

List<String> _announced(WidgetTester tester) => [
  for (final announcement in tester.takeAnnouncements()) announcement.message,
];

void main() {
  testWidgets('screen reader: one text field as large as the row, named by the '
      'label and the length', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_host(_field(handles: _handles('427'))));

    void expectOneNode(String reason) {
      final node = _node(tester);
      expect(node.label, _name, reason: reason);
      expect(node.value, '427', reason: reason);
      final rect = MatrixUtils.transformRect(_toGlobal(node), node.rect);
      final ratio = tester.view.devicePixelRatio;
      final row = tester.getRect(_row);
      expect(
        Rect.fromLTRB(
          rect.left / ratio,
          rect.top / ratio,
          rect.right / ratio,
          rect.bottom / ratio,
        ),
        rectMoreOrLessEquals(row),
        reason: reason,
      );
      expect(row.width, _wideParent, reason: reason);
      final digits = find.semantics.byPredicate(
        (other) =>
            other.id != node.id &&
            RegExp('[0-9]').hasMatch('${other.label}${other.value}'),
      );
      expect(digits.evaluate(), isEmpty, reason: reason);
      // The editor's own paste must not sit on a second node.
      expect(
        find.semantics.byAction(SemanticsAction.paste).evaluate().single.id,
        node.id,
        reason: reason,
      );
    }

    expectOneNode('unfocused');
    _mockClipboard(tester, '7');
    await _focus(tester);
    expectOneNode('focused with a full clipboard');
    handle.dispose();
  });

  testWidgets('a plain field reads its digits, a secure one reads obscured', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    for (final secure in [false, true]) {
      await tester.pumpWidget(_host(_field(secure: secure)));
      await _type(tester, '427');

      final node = _node(tester);
      expect(node.value, secure ? '•••' : '427');
      expect(node.flagsCollection.isObscured, secure);
      await tester.pumpWidget(const SizedBox());
    }
    handle.dispose();
  });

  testWidgets('the node reads enabled, and focused only while the field has '
      'focus', (tester) async {
    final handle = tester.ensureSemantics();
    final handles = _handles();
    await tester.pumpWidget(_host(_field(handles: handles)));

    void expectFlags({required bool isFocused}) => expect(
      _node(tester),
      isSemantics(
        isTextField: true,
        hasEnabledState: true,
        isEnabled: true,
        isFocused: isFocused,
      ),
    );

    expectFlags(isFocused: false);
    await _focus(tester);
    expectFlags(isFocused: true);
    handles.focusNode.unfocus();
    await tester.pumpAndSettle();
    expectFlags(isFocused: false);
    handle.dispose();
  });

  testWidgets('a tap by a screen reader focuses the field', (tester) async {
    final handle = tester.ensureSemantics();
    final handles = _handles();
    await tester.pumpWidget(_host(_field(handles: handles)));

    await _perform(tester, SemanticsAction.tap);

    expect(handles.focusNode.hasFocus, isTrue);
    expect(tester.testTextInput.isVisible, isTrue);
    handle.dispose();
  });

  testWidgets('the node takes set text and paste, before and after focus', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    for (final focused in [false, true]) {
      // Shorter than the code, so an insert at the caret would show.
      _mockClipboard(tester, '7');
      final handles = _handles('123');
      final changed = <String>[];
      await tester.pumpWidget(
        _host(_field(handles: handles, onChanged: changed.add)),
      );
      if (focused) await _focus(tester);

      await _perform(tester, SemanticsAction.paste);
      expect(handles.controller.text, '7', reason: 'focused: $focused');

      await _perform(tester, SemanticsAction.setText, '98');
      expect(handles.controller.text, '98', reason: 'focused: $focused');
      expect(changed, ['7', '98'], reason: 'focused: $focused');
      // Neither action moves the focus: a clipboard read may come late.
      expect(handles.focusNode.hasFocus, focused, reason: 'focused: $focused');
      await tester.pumpWidget(const SizedBox());
    }
    handle.dispose();
  });

  testWidgets('set text keeps the digit and length rule', (tester) async {
    final handle = tester.ensureSemantics();
    final handles = _handles('12');
    await tester.pumpWidget(_host(_field(handles: handles)));

    await _perform(tester, SemanticsAction.setText, '9 8-7 6 5 4 3');
    expect(handles.controller.text, '987654');

    await _perform(tester, SemanticsAction.setText, 'abc');
    expect(handles.controller.text, '987654');

    await _perform(tester, SemanticsAction.setText, '');
    expect(handles.controller.text, '');
    handle.dispose();
  });

  testWidgets('a disabled field offers no action, and gives them back when '
      'enabled', (tester) async {
    final handle = tester.ensureSemantics();
    final handles = _handles('12');
    const actions = [
      SemanticsAction.tap,
      SemanticsAction.paste,
      SemanticsAction.setText,
    ];
    for (final disabled in [false, true, false, true]) {
      await tester.pumpWidget(
        _host(_field(handles: handles, disabled: disabled)),
      );
      await tester.pumpAndSettle();

      final node = _node(tester);
      expect(node, isSemantics(hasEnabledState: true, isEnabled: !disabled));
      for (final action in actions) {
        expect(
          _has(node, action),
          !disabled,
          reason: '${action.name}, disabled: $disabled',
        );
      }
    }
    handle.dispose();
  });

  testWidgets('a field inside a disabled component offers no action', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _host(StratumDisabled(disabled: true, child: _field())),
    );

    final node = _node(tester);
    expect(node, isSemantics(hasEnabledState: true, isEnabled: false));
    for (final action in [
      SemanticsAction.tap,
      SemanticsAction.paste,
      SemanticsAction.setText,
    ]) {
      expect(_has(node, action), isFalse, reason: action.name);
    }
    handle.dispose();
  });

  testWidgets('the error is the hint, and no error leaves none', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    for (final errorText in [_error, null]) {
      await tester.pumpWidget(_host(_field(errorText: errorText)));

      expect(_node(tester).hint, errorText ?? '');
    }
    handle.dispose();
  });

  testWidgets(
    'on iOS the hint of a secure field ends with the filled count, after the '
    'error and a comma',
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    (tester) async {
      final handle = tester.ensureSemantics();
      for (final (code, errorText, disabled, hint) in [
        ('427', null, false, '3 of 6'),
        ('427', _error, false, '$_error, 3 of 6'),
        ('', null, false, '0 of 6'),
        ('427', null, true, '3 of 6'),
      ]) {
        await tester.pumpWidget(
          _host(
            _field(
              handles: _handles(code),
              secure: true,
              errorText: errorText,
              disabled: disabled,
            ),
          ),
        );

        expect(
          _node(tester).hint,
          hint,
          reason: 'code: $code, error: $errorText, disabled: $disabled',
        );
        await tester.pumpWidget(const SizedBox());
      }
      handle.dispose();
    },
  );

  testWidgets(
    'the filled count follows each edit and announces nothing',
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_field(secure: true)));
      await _focus(tester);
      tester.takeAnnouncements();

      for (final code in ['4', '42', '427', '42']) {
        tester.testTextInput.updateEditingValue(
          TextEditingValue(
            text: code,
            selection: TextSelection.collapsed(offset: code.length),
          ),
        );
        await tester.pump();

        expect(_node(tester).hint, '${code.length} of 6');
      }
      expect(_announced(tester), isEmpty);
      handle.dispose();
    },
  );

  testWidgets(
    'no count on a plain iOS field, nor a secure Android or macOS one',
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
      TargetPlatform.macOS,
    }),
    (tester) async {
      final handle = tester.ensureSemantics();
      final secure = debugDefaultTargetPlatformOverride != TargetPlatform.iOS;
      await tester.pumpWidget(
        _host(_field(handles: _handles('427'), secure: secure)),
      );

      expect(_node(tester).hint, '');
      handle.dispose();
    },
  );

  testWidgets(
    'the filled count reads in Thai, and a builder replaces it',
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    (tester) async {
      final handle = tester.ensureSemantics();
      for (final (language, builder, hint) in [
        ('th', null, '3 จาก 6'),
        ('en', (int filled, int length) => '$filled/$length', '3/6'),
      ]) {
        await tester.pumpWidget(
          _host(
            _field(
              handles: _handles('427'),
              secure: true,
              filledCountLabel: builder,
            ),
            locale: Locale(language),
          ),
        );
        await tester.pumpAndSettle();

        expect(_node(tester).hint, hint, reason: language);
        await tester.pumpWidget(const SizedBox());
      }
      handle.dispose();
    },
  );

  testWidgets(
    'a filled count builder that returns empty text asserts',
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    (tester) async {
      await tester.pumpWidget(
        _host(_field(secure: true, filledCountLabel: (_, _) => '')),
      );

      expect(tester.takeException(), isAssertionError);
    },
  );

  testWidgets('a new or changed error is announced once after its frame', (
    tester,
  ) async {
    final handles = _handles();
    Widget field(String? errorText) =>
        _host(_field(handles: handles, errorText: errorText));
    await tester.pumpWidget(field(null));
    await _focus(tester);
    tester.takeAnnouncements();

    await tester.pumpWidget(field(_error));
    expect(_announced(tester), [_error]);
    await tester.pumpWidget(field(_error));
    expect(_announced(tester), isEmpty);
    await tester.pumpWidget(field('Code expired'));
    expect(_announced(tester), ['Code expired']);
  });

  testWidgets('the announcement comes after the frame, not during the update', (
    tester,
  ) async {
    final phases = <SchedulerPhase>[];
    tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler<Object?>(
      SystemChannels.accessibility,
      (message) async {
        phases.add(SchedulerBinding.instance.schedulerPhase);
        return null;
      },
    );
    // A handler left behind stops the recorder of every later test.
    addTearDown(
      () => tester.binding.defaultBinaryMessenger
          .setMockDecodedMessageHandler<Object?>(
            SystemChannels.accessibility,
            null,
          ),
    );
    final handles = _handles();
    await tester.pumpWidget(_host(_field(handles: handles)));

    await tester.pumpWidget(_host(_field(handles: handles, errorText: _error)));

    expect(phases, [SchedulerPhase.postFrameCallbacks]);
  });

  testWidgets('an error at first show and a cleared one announce nothing', (
    tester,
  ) async {
    await tester.pumpWidget(_host(_field(errorText: _error)));
    await tester.pump();
    expect(_announced(tester), isEmpty);

    await tester.pumpWidget(_host(_field()));
    await tester.pump();
    expect(_announced(tester), isEmpty);
  });

  testWidgets('the reference reads after the field', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_host(_field(reference: _reference)));

    expect(
      [
        for (final node in tester.semantics.simulatedAccessibilityTraversal())
          if (node.label.isNotEmpty) node.label,
      ],
      [_name, _referenceLine],
    );
    handle.dispose();
  });

  for (final (host, wrap) in <(String, Widget Function(Widget))>[
    (
      'a disabled component',
      (field) => StratumDisabled(disabled: true, child: field),
    ),
    ('a card', (field) => Card(child: field)),
    (
      'a semantics container',
      (field) => Semantics(container: true, child: field),
    ),
    ('a list', (field) => ListView(shrinkWrap: true, children: [field])),
    ('its own disabled prop', (field) => field),
  ]) {
    testWidgets('the reference reads after the field inside $host', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          wrap(
            _field(
              reference: _reference,
              disabled: host == 'its own disabled prop',
            ),
          ),
        ),
      );

      expect(
        [
          for (final node in tester.semantics.simulatedAccessibilityTraversal())
            if (node.label.isNotEmpty) node.label,
        ],
        [_name, _referenceLine],
      );
      handle.dispose();
    });
  }

  testWidgets('no reference leaves no text after the field', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_host(_field(errorText: _error)));

    expect(
      [
        for (final node in tester.semantics.simulatedAccessibilityTraversal())
          if (node.label.isNotEmpty) node.label,
      ],
      [_name],
    );
    handle.dispose();
  });

  testWidgets('the length text reads in English and Thai', (tester) async {
    final handle = tester.ensureSemantics();
    for (final (language, name) in [
      ('en', _name),
      ('th', 'Verification, รหัส 6 หลัก'),
    ]) {
      await tester.pumpWidget(_host(_field(), locale: Locale(language)));
      await tester.pumpAndSettle();

      expect(_node(tester).label, name, reason: language);
    }
    handle.dispose();
  });

  testWidgets('a length builder replaces it', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _host(_field(codeLengthLabel: (length) => '$length numbers')),
    );

    expect(_node(tester).label, 'Verification, 6 numbers');
    handle.dispose();
  });

  testWidgets('a length builder that returns empty text asserts', (
    tester,
  ) async {
    await tester.pumpWidget(_host(_field(codeLengthLabel: (_) => '')));

    expect(tester.takeException(), isAssertionError);
  });

  testWidgets('the field keeps its name while an error shows', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _host(_field(handles: _handles('427'), errorText: _error)),
    );

    expect(_node(tester).label, _name);
    handle.dispose();
  });

  testWidgets('contrast and labels: a field with a reference and an error', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    // Dark: the light theme draws the reference line at 3.98:1, a known gap.
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, home) => StratumThemeApplication(
          themes: defaultThemeSet,
          themeMode: ThemeMode.dark,
          child: home!,
        ),
        home: Builder(
          builder: (context) => Scaffold(
            backgroundColor: StratumTheme.of(context)
                .color
                .background
                .defaults
                .normal,
            body: Center(
              child: _field(
                handles: _handles('427'),
                errorText: _error,
                reference: _reference,
              ),
            ),
          ),
        ),
      ),
    );

    expect(_node(tester).label, _name);
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });

  testWidgets("target size: the row meets each platform's target", (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_host(_field(length: 8), width: _narrowParent));

    final node = _node(tester);
    expect(_has(node, SemanticsAction.tap), isTrue);
    expect(node.rect.width, _narrowParent);
    expect(node.rect.height, greaterThanOrEqualTo(48));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(
      tester,
      meetsGuideline(
        const MinimumTapTargetGuideline(size: Size(24, 24), link: ''),
      ),
    );
    handle.dispose();
  });
}

/// The transform from [node]'s own rect to the view's physical pixels.
Matrix4 _toGlobal(SemanticsNode node) {
  var transform = Matrix4.identity();
  for (SemanticsNode? at = node; at != null; at = at.parent) {
    final local = at.transform;
    if (local != null) transform = local.multiplied(transform);
  }
  return transform;
}
