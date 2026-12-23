import 'package:flutter/semantics.dart';
import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/control/radio/left_radio.dart';
import 'package:flutter_stratum_ui/src/components/control/radio/radio.dart';
import 'package:flutter_stratum_ui/src/components/control/radio/radio_card.dart';
import 'package:flutter_stratum_ui/src/components/control/radio/radio_group.dart';
import 'package:flutter_stratum_ui/src/components/control/radio/radio_tile.dart';
import 'package:flutter_stratum_ui/src/components/control/radio/right_radio.dart';
import 'package:flutter_stratum_ui/src/themes/config/by_window_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../common/fakes/assertion_matchers.dart';
import '../../common/fakes/fake_stratum_theme.dart';

const _groupLabel = 'How should we ship it';
const _groupHelper = 'Pick one way';
const _groupError = 'Pick a way to continue';
const _warningGlyph = '⚠';

const _labels = [
  'Standard shipping',
  'Express shipping',
  'Overnight shipping',
  'Store pickup',
];
const _values = ['standard', 'express', 'overnight', 'pickup'];

void _noop(String? value) {}

/// The four row kinds of a radio group, in the order of [_labels].
enum _Kind { left, right, card, tile }

Key _key(int index) => ValueKey(_labels[index]);

/// The row of [kind] that holds value [index] and reads label [index].
Widget _row(
  _Kind kind,
  int index, {
  WidgetSize? size,
  StratumFieldStyle? style,
  bool disabled = false,
  String? helperText,
}) => switch (kind) {
  _Kind.left => StratumLeftRadio<String>(
    key: _key(index),
    value: _values[index],
    label: _labels[index],
    helperText: helperText,
    size: size,
    style: style,
    disabled: disabled,
  ),
  _Kind.right => StratumRightRadio<String>(
    key: _key(index),
    value: _values[index],
    label: _labels[index],
    helperText: helperText,
    size: size,
    style: style,
    disabled: disabled,
  ),
  _Kind.card => StratumRadioCard<String>(
    key: _key(index),
    value: _values[index],
    label: _labels[index],
    helperText: helperText,
    size: size,
    style: style,
    disabled: disabled,
  ),
  _Kind.tile => StratumRadioTile<String>(
    key: _key(index),
    value: _values[index],
    label: _labels[index],
    size: size,
    style: style,
    disabled: disabled,
  ),
};

/// Three left rows, or [kinds] in order.
List<Widget> _rows({
  List<_Kind> kinds = const [_Kind.left, _Kind.left, _Kind.left],
  Set<int> disabled = const {},
  WidgetSize? size,
  StratumFieldStyle? style,
}) => [
  for (final (index, kind) in kinds.indexed)
    _row(
      kind,
      index,
      size: size,
      style: style,
      disabled: disabled.contains(index),
    ),
];

Widget _group({
  String? value,
  ValueChanged<String?>? onChanged = _noop,
  String groupLabel = _groupLabel,
  String? helper,
  String? error,
  StratumFieldStyle? style,
  WidgetSize? size,
  bool disabled = false,
  List<Widget>? children,
}) => StratumRadioGroup<String>(
  groupValue: value,
  onChanged: onChanged,
  groupLabel: groupLabel,
  groupHelperText: helper,
  groupErrorText: error,
  style: style,
  size: size,
  disabled: disabled,
  children: children ?? _rows(),
);

/// The group of [_Question] with a state of its own: it keeps the value and
/// records each change, as an app does.
class _Question extends StatefulWidget {
  const new({
    this.changes,
    this.initial,
    this.kinds = const [_Kind.left, _Kind.left, _Kind.left],
    this.disabledRows = const {},
    this.groupDisabled = false,
    this.readOnly = false,
    this.trailing,
  });

  final List<String?>? changes;
  final String? initial;
  final List<_Kind> kinds;
  final Set<int> disabledRows;
  final bool groupDisabled;

  /// Whether the group gets a null `onChanged`.
  final bool readOnly;

  /// A widget after the group in Tab order.
  final Widget? trailing;

  @override
  State<_Question> createState() => _QuestionState();
}

class _QuestionState extends State<_Question> {
  late String? _value = widget.initial;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: SizedBox(
      width: 320,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          StratumRadioGroup<String>(
            groupValue: _value,
            onChanged: widget.readOnly
                ? null
                : (value) {
                    widget.changes?.add(value);
                    setState(() => _value = value);
                  },
            groupLabel: _groupLabel,
            disabled: widget.groupDisabled,
            children: _rows(kinds: widget.kinds, disabled: widget.disabledRows),
          ),
          ?widget.trailing,
        ],
      ),
    ),
  );
}

/// [child] on the page background of [theme], else [fakeTheme]: contrast
/// reads against the surface an app paints behind the widget.
Widget _pageHost(Widget child, {StratumThemeData? theme}) {
  final data = theme ?? fakeTheme;
  return themedHost(
    ColoredBox(color: data.color.background.defaults.normal, child: child),
    theme: data,
  );
}

/// [child] under the app's default Tab and activation keys, in a focused
/// scope so the first Tab press reaches the keys.
Widget _keyboardHost(Widget child) => themedHost(
  Shortcuts(
    shortcuts: WidgetsApp.defaultShortcuts,
    child: Actions(
      actions: WidgetsApp.defaultActions,
      child: FocusScope(autofocus: true, child: child),
    ),
  ),
);

/// [child] under the package default's themes, in [mode], with high contrast
/// when [highContrast] is true.
Widget _modeHost(Widget child, ThemeMode mode, {bool highContrast = false}) =>
    StratumThemeApplication(
      themes: defaultThemeSet,
      themeMode: mode,
      highContrast: highContrast
          ? StratumHighContrastMode.on
          : StratumHighContrastMode.off,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Center(child: child),
      ),
    );

/// What a lookup run saw: which of three radios read selected, and what the
/// group heard from taps on each.
class _Outcome {
  const new(this.checked, this.changes);

  final List<bool> checked;
  final List<String?> changes;
}

/// The label of the row that holds the primary focus, null with none.
String? get _focusedLabel {
  final keys = {
    for (var index = 0; index < _labels.length; index++) _key(index),
  };
  String? found;
  FocusManager.instance.primaryFocus?.context?.visitAncestorElements((element) {
    final key = element.widget.key;
    if (key != null && keys.contains(key)) {
      found = (key as ValueKey<String>).value;
      return false;
    }
    return true;
  });
  return found;
}

Future<void> _press(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pump();
}

/// The color of the ring the row [index] paints, the last `drawDRRect`.
Color _ringColor(WidgetTester tester, int index) {
  late Color color;
  expect(
    tester.renderObject(
      find.descendant(
        of: find.byKey(_key(index)),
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

/// The style [data] is drawn in.
TextStyle _styleOf(WidgetTester tester, String data) =>
    tester.widget<Text>(find.text(data)).style!;

/// [recipe] built for the theme above the group label.
TextStyle _built(WidgetTester tester, StratumTextStyle recipe) =>
    recipe.build(tester.element(find.text(_groupLabel)));

SemanticsNode _node(WidgetTester tester, String label) =>
    tester.getSemantics(find.bySemanticsLabel(label));

/// Whether the row [label] reads selected; semantics must be on.
bool _readsSelected(WidgetTester tester, String label) =>
    _node(tester, label).getSemanticsData().flagsCollection.isChecked ==
    CheckedState.isTrue;

/// Whether [node] has an ancestor that reads [label].
bool _readsUnder(SemanticsNode node, String label) {
  for (var up = node.parent; up != null; up = up.parent) {
    if (up.label == label) return true;
  }
  return false;
}

Rect _rect(WidgetTester tester, Finder finder) => tester.getRect(finder);

/// The bare circle row [index] nests.
StratumRadio<String> _circle(WidgetTester tester, int index) =>
    tester.widget<StratumRadio<String>>(
      find.descendant(
        of: find.byKey(_key(index)),
        matching: find.byType(StratumRadio<String>),
      ),
    );

void main() {
  group('StratumRadioGroup keyboard', () {
    testWidgets('Tab enters the group on the selected radio and leaves it in '
        'one stop', (tester) async {
      final after = FocusNode();
      addTearDown(after.dispose);
      await tester.pumpWidget(
        _keyboardHost(
          _Question(
            initial: _values[1],
            trailing: Focus(
              focusNode: after,
              child: const SizedBox(width: 10, height: 10),
            ),
          ),
        ),
      );

      await _press(tester, LogicalKeyboardKey.tab);
      expect(_focusedLabel, _labels[1]);

      await _press(tester, LogicalKeyboardKey.tab);
      expect(after.hasPrimaryFocus, isTrue);
    });

    testWidgets('Tab enters the group on the first enabled radio when none is '
        'selected', (tester) async {
      await tester.pumpWidget(
        _keyboardHost(const _Question(disabledRows: {0})),
      );

      await _press(tester, LogicalKeyboardKey.tab);

      expect(_focusedLabel, _labels[1]);
    });

    testWidgets('Tab enters the group on the first enabled radio when the '
        'selected one is disabled', (tester) async {
      await tester.pumpWidget(
        _keyboardHost(_Question(initial: _values[0], disabledRows: const {0})),
      );

      await _press(tester, LogicalKeyboardKey.tab);

      expect(_focusedLabel, _labels[1]);
    });

    for (final (keyName, key, expected) in [
      ('ArrowRight', LogicalKeyboardKey.arrowRight, [1, 2, 0]),
      ('ArrowDown', LogicalKeyboardKey.arrowDown, [1, 2, 0]),
      ('ArrowLeft', LogicalKeyboardKey.arrowLeft, [2, 1, 0]),
      ('ArrowUp', LogicalKeyboardKey.arrowUp, [2, 1, 0]),
    ]) {
      testWidgets('$keyName moves the selection and the focus through the '
          'radios, wraps at the ends, and reports each value once', (
        tester,
      ) async {
        final changes = <String?>[];
        await tester.pumpWidget(
          _keyboardHost(_Question(changes: changes, initial: _values[0])),
        );
        await _press(tester, LogicalKeyboardKey.tab);

        for (final index in expected) {
          await _press(tester, key);
          expect(_focusedLabel, _labels[index]);
        }

        expect(changes, [for (final index in expected) _values[index]]);
      });
    }

    testWidgets('an arrow key skips a disabled radio', (tester) async {
      final changes = <String?>[];
      await tester.pumpWidget(
        _keyboardHost(
          _Question(
            changes: changes,
            initial: _values[0],
            disabledRows: const {1},
          ),
        ),
      );
      await _press(tester, LogicalKeyboardKey.tab);

      await _press(tester, LogicalKeyboardKey.arrowDown);

      expect(_focusedLabel, _labels[2]);
      expect(changes, [_values[2]]);
    });

    testWidgets('Space on the focused unselected radio selects it exactly '
        'once, and on the selected radio reports nothing', (tester) async {
      final changes = <String?>[];
      await tester.pumpWidget(_keyboardHost(_Question(changes: changes)));
      await _press(tester, LogicalKeyboardKey.tab);

      await _press(tester, LogicalKeyboardKey.space);
      expect(changes, [_values[0]]);

      await _press(tester, LogicalKeyboardKey.space);
      expect(changes, [_values[0]]);
    });

    testWidgets('Enter on the focused unselected radio selects it exactly '
        'once', (tester) async {
      final changes = <String?>[];
      await tester.pumpWidget(_keyboardHost(_Question(changes: changes)));
      await _press(tester, LogicalKeyboardKey.tab);

      await _press(tester, LogicalKeyboardKey.enter);

      expect(changes, [_values[0]]);
    });

    testWidgets('rows of every kind stand in one group: Tab enters on the '
        'first, the arrow keys visit each in order and wrap', (tester) async {
      final changes = <String?>[];
      await tester.pumpWidget(
        _keyboardHost(
          _Question(
            changes: changes,
            kinds: const [_Kind.left, _Kind.right, _Kind.card, _Kind.tile],
          ),
        ),
      );

      await _press(tester, LogicalKeyboardKey.tab);
      expect(_focusedLabel, _labels[0]);

      for (final index in [1, 2, 3, 0]) {
        await _press(tester, LogicalKeyboardKey.arrowDown);
        expect(_focusedLabel, _labels[index]);
      }
      expect(changes, [_values[1], _values[2], _values[3], _values[0]]);
    });
  });

  group('StratumRadioGroup selection', () {
    testWidgets('a tap on an unselected row of any kind calls onChanged with '
        'its value, once, and a tap on the selected row calls nothing', (
      tester,
    ) async {
      final changes = <String?>[];
      await tester.pumpWidget(
        themedHost(
          _Question(
            changes: changes,
            initial: _values[0],
            kinds: const [_Kind.left, _Kind.right, _Kind.card, _Kind.tile],
          ),
        ),
      );

      await tester.tap(find.text(_labels[0]));
      await tester.pump();
      expect(changes, isEmpty);

      for (final index in [1, 2, 3]) {
        await tester.tap(find.text(_labels[index]));
        await tester.pump();
      }

      expect(changes, [_values[1], _values[2], _values[3]]);
    });

    testWidgets('the selected radio changes nothing and the selection moves '
        'only when the caller rebuilds with the new value', (tester) async {
      final handle = tester.ensureSemantics();
      final changes = <String?>[];
      await tester.pumpWidget(
        themedHost(_group(value: _values[0], onChanged: changes.add)),
      );

      await tester.tap(find.text(_labels[1]));
      await tester.pump();

      expect(changes, [_values[1]]);
      expect(_readsSelected(tester, _labels[0]), isTrue);
      expect(_readsSelected(tester, _labels[1]), isFalse);

      await tester.pumpWidget(
        themedHost(_group(value: _values[1], onChanged: changes.add)),
      );

      expect(_readsSelected(tester, _labels[0]), isFalse);
      expect(_readsSelected(tester, _labels[1]), isTrue);
      handle.dispose();
    });

    testWidgets('a group with no value selects no row', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_group()));

      for (final label in _labels.take(3)) {
        expect(_readsSelected(tester, label), isFalse);
      }
      handle.dispose();
    });
  });

  group('StratumRadioGroup lookup', () {
    /// What [wrap] makes of two bare radios and a row, tapped in turn.
    Future<_Outcome> run(
      WidgetTester tester,
      Widget Function(
        String value,
        ValueChanged<String?> onChanged,
        Widget rows,
      )
      wrap,
    ) async {
      final handle = tester.ensureSemantics();
      final changes = <String?>[];
      const rows = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          StratumRadio<String>(value: 'standard', semanticLabel: 'Bare one'),
          StratumRadio<String>(value: 'express', semanticLabel: 'Bare two'),
          StratumLeftRadio<String>(value: 'overnight', label: 'A row'),
        ],
      );
      await tester.pumpWidget(themedHost(wrap('express', changes.add, rows)));
      final checked = [
        for (final label in ['Bare one', 'Bare two', 'A row'])
          _readsSelected(tester, label),
      ];
      await tester.tap(find.bySemanticsLabel('Bare one'));
      await tester.tap(find.bySemanticsLabel('Bare two'));
      await tester.tap(find.text('A row'));
      await tester.pump();
      handle.dispose();
      return _Outcome(checked, changes);
    }

    testWidgets('a bare radio and a row read and report through a '
        'StratumRadioGroup as through a Flutter RadioGroup of the same value '
        'type', (tester) async {
      final stratum = await run(
        tester,
        (value, onChanged, rows) => StratumRadioGroup<String>(
          groupValue: value,
          onChanged: onChanged,
          groupLabel: _groupLabel,
          children: [rows],
        ),
      );
      final flutter = await run(
        tester,
        (value, onChanged, rows) => RadioGroup<String>(
          groupValue: value,
          onChanged: onChanged,
          child: rows,
        ),
      );

      expect(stratum.checked, [false, true, false]);
      expect(stratum.changes, ['standard', 'overnight']);
      expect(flutter.checked, stratum.checked);
      expect(flutter.changes, stratum.changes);
    });

    testWidgets('a radio of another value type under the group fails an '
        'assertion naming the group it needs', (tester) async {
      final builder = ErrorWidget.builder;
      ErrorWidget.builder = (_) => const SizedBox.shrink();
      try {
        await tester.pumpWidget(
          themedHost(
            _group(
              children: const [
                StratumRadio<int>(value: 1, semanticLabel: 'Number'),
              ],
            ),
          ),
        );

        expect(tester.takeException(), isAssertionNaming('RadioGroup<int>'));
      } finally {
        ErrorWidget.builder = builder;
      }
    });
  });

  group('StratumRadioGroup name and semantics', () {
    testWidgets('screen reader: the group label is the one name of the radio '
        'group, the helper then the error its hint, and each row reads under '
        'it as selected or not', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          _group(value: _values[1], helper: _groupHelper, error: _groupError),
        ),
      );

      expect(find.bySemanticsLabel(_groupLabel), findsOneWidget);
      final named = _node(tester, _groupLabel);
      expect(named.role, SemanticsRole.radioGroup);
      expect(named.hint, '$_groupHelper\n$_groupError');
      for (final (index, label) in _labels.take(3).indexed) {
        expect(find.bySemanticsLabel(label), findsOneWidget);
        final row = _node(tester, label);
        expect(_readsUnder(row, _groupLabel), isTrue);
        expect(
          row,
          matchesSemantics(
            label: label,
            hasCheckedState: true,
            isChecked: index == 1,
            isInMutuallyExclusiveGroup: true,
            hasEnabledState: true,
            isEnabled: true,
            isFocusable: true,
            hasTapAction: true,
            hasFocusAction: true,
          ),
        );
      }
      handle.dispose();
    });

    testWidgets('screen reader: a group with no helper or error reads no '
        'hint, and a group with one of them reads that one', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_group()));
      expect(_node(tester, _groupLabel).hint, isEmpty);

      await tester.pumpWidget(themedHost(_group(helper: _groupHelper)));
      expect(_node(tester, _groupLabel).hint, _groupHelper);

      await tester.pumpWidget(themedHost(_group(error: _groupError)));
      expect(_node(tester, _groupLabel).hint, _groupError);
      handle.dispose();
    });

    testWidgets('screen reader: a row keeps its own node and hint under a '
        'group that shows an error', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          _group(
            error: _groupError,
            children: [_row(_Kind.left, 0, helperText: 'Own hint')],
          ),
        ),
      );

      expect(_node(tester, _labels[0]).hint, 'Own hint');
      expect(find.bySemanticsLabel(_labels[0]), findsOneWidget);
      handle.dispose();
    });

    for (final (reason, group) in <(String, Widget)>[
      ('its disabled flag', _group(disabled: true, helper: _groupHelper)),
      ('a null onChanged', _group(onChanged: null, helper: _groupHelper)),
    ]) {
      testWidgets('screen reader: a group off by $reason reads every row as '
          'not enabled and its name on the one node, with no nameless node '
          'around it', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(themedHost(group));

        for (final label in _labels.take(3)) {
          expect(
            _node(tester, label).getSemanticsData().flagsCollection.isEnabled,
            Tristate.isFalse,
          );
        }
        final named = _node(tester, _groupLabel);
        expect(named.role, SemanticsRole.radioGroup);
        for (var up = named.parent; up != null; up = up.parent) {
          expect(
            up.label.isEmpty &&
                up.getSemanticsData().flagsCollection.isEnabled ==
                    Tristate.isFalse,
            isFalse,
            reason: 'a nameless node reading not enabled wraps the group',
          );
        }
        handle.dispose();
      });
    }
  });

  group('StratumRadioGroup group error and layout', () {
    for (final (size, gap) in [
      (WidgetSize.large, 2.0),
      (WidgetSize.medium, 0.0),
      (WidgetSize.small, 0.0),
    ]) {
      testWidgets('the ${size.name} group helper sits $gap px under the '
          'label', (tester) async {
        await tester.pumpWidget(
          themedHost(_group(size: size, helper: _groupHelper)),
        );

        expect(
          _rect(tester, find.text(_groupHelper)).top -
              _rect(tester, find.text(_groupLabel)).bottom,
          moreOrLessEquals(gap, epsilon: 0.01),
        );
      });
    }

    testWidgets('the group error line shows with its warning glyph between '
        'the helper and the rows, and a null line shows nothing', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(_group(helper: _groupHelper, error: _groupError)),
      );

      expect(find.text(_warningGlyph), findsOneWidget);
      final helper = _rect(tester, find.text(_groupHelper));
      final error = _rect(tester, find.text(_groupError));
      final firstRow = _rect(tester, find.byKey(_key(0)));
      expect(error.top, greaterThanOrEqualTo(helper.bottom));
      expect(firstRow.top, greaterThanOrEqualTo(error.bottom));

      await tester.pumpWidget(themedHost(_group(helper: _groupHelper)));
      expect(find.text(_warningGlyph), findsNothing);
      expect(find.text(_groupError), findsNothing);

      await tester.pumpWidget(themedHost(_group()));
      expect(find.text(_groupHelper), findsNothing);
    });

    testWidgets('the rows keep their own look under a group error: no radio '
        'draws the negative look the group error does not give', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(_group(error: _groupError)));

      for (var index = 0; index < 3; index++) {
        expect(_circle(tester, index).feedbackState, isNull);
      }
    });

    testWidgets('the group fills the width its parent gives, texts and rows '
        'alike', (tester) async {
      await tester.pumpWidget(
        themedHost(
          SizedBox(
            width: 280,
            child: _group(helper: _groupHelper, error: _groupError),
          ),
        ),
      );

      expect(_rect(tester, find.byKey(_key(0))).width, 280);
      expect(_rect(tester, find.text(_groupLabel)).width, 280);
      expect(_rect(tester, find.text(_groupHelper)).width, 280);
    });

    testWidgets('the group takes the height of its content, not the height '
        'its parent gives', (tester) async {
      await tester.pumpWidget(themedHost(_group(helper: _groupHelper)));

      final group = tester.getRect(find.byType(StratumRadioGroup<String>));
      expect(group.top, _rect(tester, find.text(_groupLabel)).top);
      expect(group.bottom, _rect(tester, find.byKey(_key(2))).bottom);
    });

    testWidgets('a group of a label alone and no rows builds', (tester) async {
      await tester.pumpWidget(themedHost(_group(children: const [])));

      expect(find.text(_groupLabel), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('an empty group label, helper, or error fails an assertion '
        'naming the prop', (tester) async {
      expect(() => _group(groupLabel: ''), throwsAssertionNaming('groupLabel'));
      expect(
        () => _group(helper: ''),
        throwsAssertionNaming('groupHelperText'),
      );
      expect(() => _group(error: ''), throwsAssertionNaming('groupErrorText'));
    });
  });

  group('StratumRadioGroup texts', () {
    for (final (size, step) in [
      (WidgetSize.large, StratumTextStyle.body.s14),
      (WidgetSize.medium, StratumTextStyle.body.s14),
      (WidgetSize.small, StratumTextStyle.body.s12),
    ]) {
      testWidgets('the ${size.name} group draws its label semi-bold at the '
          'step Figma gives it, the helper and error at 12 px', (tester) async {
        await tester.pumpWidget(
          themedHost(
            _group(size: size, helper: _groupHelper, error: _groupError),
          ),
        );

        final label = _styleOf(tester, _groupLabel);
        final expected = _built(tester, step.weight(FontWeight.w600));
        expect(label.fontSize, expected.fontSize);
        expect(label.fontWeight, expected.fontWeight);
        final small = _built(tester, StratumTextStyle.body.s12);
        expect(_styleOf(tester, _groupHelper).fontSize, small.fontSize);
        expect(_styleOf(tester, _groupError).fontSize, small.fontSize);
      });
    }

    testWidgets('the group label, helper, and error paint the text tokens of '
        'the theme', (tester) async {
      await tester.pumpWidget(
        themedHost(_group(helper: _groupHelper, error: _groupError)),
      );

      expect(
        _styleOf(tester, _groupLabel).color,
        isSameColorAs(fakeTheme.color.text.defaults.primary),
      );
      expect(
        _styleOf(tester, _groupHelper).color,
        isSameColorAs(fakeTheme.color.text.defaults.secondary),
      );
      expect(
        _styleOf(tester, _groupError).color,
        isSameColorAs(fakeTheme.color.text.color.negative),
      );
    });
  });

  group('StratumRadioGroup style and size', () {
    testWidgets("a row that leaves style and size unset takes the group's, "
        'and a row that sets its own keeps it', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _group(
            style: StratumFieldStyle.shaded,
            size: WidgetSize.small,
            children: [
              _row(_Kind.left, 0),
              _row(_Kind.right, 1),
              _row(
                _Kind.left,
                2,
                size: WidgetSize.large,
                style: StratumFieldStyle.outline,
              ),
            ],
          ),
        ),
      );

      for (final index in [0, 1]) {
        expect(_circle(tester, index).size, WidgetSize.small);
        expect(_circle(tester, index).style, StratumFieldStyle.shaded);
      }
      expect(_circle(tester, 2).size, WidgetSize.large);
      expect(_circle(tester, 2).style, StratumFieldStyle.outline);
    });

    testWidgets('every row kind takes the size of the group for its label '
        'text, and a row that sets its own keeps it', (tester) async {
      await tester.pumpWidget(
        themedHost(
          SingleChildScrollView(
            child: SizedBox(
              width: 320,
              child: _group(
                size: WidgetSize.small,
                children: [
                  for (final (index, kind) in _Kind.values.indexed)
                    _row(kind, index),
                  const StratumLeftRadio<String>(
                    value: 'own',
                    label: 'Own size',
                    size: WidgetSize.large,
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      final small = _built(tester, StratumTextStyle.body.s12).fontSize;
      final large = _built(tester, StratumTextStyle.body.s14).fontSize;
      for (final label in _labels) {
        expect(_styleOf(tester, label).fontSize, small);
      }
      expect(_styleOf(tester, 'Own size').fontSize, large);
    });

    testWidgets("a group that sets no size takes the theme's default size "
        'for its texts and its rows, and one that sets no style leaves its '
        'rows at the outline look', (tester) async {
      final small = fakeTheme.copyWith(
        defaultWidgetSize: const StratumByWindowSize.all(WidgetSize.small),
      );
      await tester.pumpWidget(
        themedHost(_group(children: [_row(_Kind.left, 0)]), theme: small),
      );

      expect(_circle(tester, 0).size, WidgetSize.small);
      expect(_circle(tester, 0).style, StratumFieldStyle.outline);
      expect(
        _styleOf(tester, _groupLabel).fontSize,
        _built(tester, StratumTextStyle.body.s12).fontSize,
      );
    });

    testWidgets('the style and size of one group do not reach a row outside '
        'it', (tester) async {
      await tester.pumpWidget(
        themedHost(
          RadioGroup<String>(
            groupValue: null,
            onChanged: _noop,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _group(
                  style: StratumFieldStyle.shaded,
                  size: WidgetSize.small,
                  children: [_row(_Kind.left, 0)],
                ),
                _row(_Kind.left, 1),
              ],
            ),
          ),
        ),
      );

      expect(
        _circle(tester, 1).size,
        StratumTheme.of(tester.element(find.byKey(_key(1)))).defaultWidgetSize,
      );
      expect(_circle(tester, 1).style, StratumFieldStyle.outline);
    });
  });

  group('StratumRadioGroup disabled', () {
    for (final (reason, groupDisabled, readOnly) in <(String, bool, bool)>[
      ('its disabled flag', true, false),
      ('a null onChanged', false, true),
    ]) {
      testWidgets('a group off by $reason disables every row of every kind: '
          'no input, no Tab stop, no arrow move', (tester) async {
        final changes = <String?>[];
        await tester.pumpWidget(
          _keyboardHost(
            _Question(
              changes: changes,
              groupDisabled: groupDisabled,
              readOnly: readOnly,
              initial: _values[0],
              kinds: const [_Kind.left, _Kind.right, _Kind.card, _Kind.tile],
            ),
          ),
        );

        for (final label in _labels) {
          await tester.tap(find.text(label), warnIfMissed: false);
        }
        for (var step = 0; step < _labels.length; step++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
          await tester.sendKeyEvent(LogicalKeyboardKey.space);
        }
        await tester.pump();

        expect(changes, isEmpty);
        expect(_focusedLabel, isNull);
      });
    }

    testWidgets('a group enabled again takes Tab and the arrow keys', (
      tester,
    ) async {
      await tester.pumpWidget(
        _keyboardHost(_Question(groupDisabled: true, initial: _values[1])),
      );
      await tester.pumpWidget(_keyboardHost(_Question(initial: _values[1])));

      await _press(tester, LogicalKeyboardKey.tab);
      expect(_focusedLabel, _labels[1]);

      await _press(tester, LogicalKeyboardKey.arrowDown);
      expect(_focusedLabel, _labels[2]);
    });

    testWidgets('a disabled group makes each row draw its own disabled look '
        'and adds no fade of its own', (tester) async {
      bool? fades;
      await tester.pumpWidget(
        themedHost(
          _group(
            disabled: true,
            children: [
              _row(_Kind.left, 0, helperText: 'Hint'),
              Builder(
                builder: (context) {
                  fades = StratumDisabled.fadesOf(context);
                  return const SizedBox.shrink();
                },
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(fades, isFalse);
      for (final fade in tester.widgetList<AnimatedOpacity>(
        find.ancestor(
          of: find.text(_labels[0]),
          matching: find.byType(AnimatedOpacity),
        ),
      )) {
        expect(fade.opacity, 1);
      }
    });

    testWidgets("a disabled group's own texts keep their look", (tester) async {
      await tester.pumpWidget(
        themedHost(_group(disabled: true, helper: _groupHelper)),
      );
      await tester.pumpAndSettle();

      for (final text in [_groupLabel, _groupHelper]) {
        var product = 1.0;
        for (final opacity in tester.widgetList<Opacity>(
          find.ancestor(of: find.text(text), matching: find.byType(Opacity)),
        )) {
          product *= opacity.opacity;
        }
        expect(product, 1);
      }
    });
  });

  group('StratumRadioGroup accessibility gate', () {
    testWidgets(
      'contrast and labels: text contrast and labeled tap targets pass',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _pageHost(
            _group(value: _values[0], helper: _groupHelper, error: _groupError),
          ),
        );
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
      },
    );

    testWidgets('keyboard and focus: Tab reaches the selected row and shows '
        'the ring on it only', (tester) async {
      await tester.pumpWidget(_keyboardHost(_Question(initial: _values[1])));
      await tester.pumpAndSettle();
      final idle = _ringColor(tester, 1);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();

      expect(_ringColor(tester, 1), isNot(isSameColorAs(idle)));
      expect(
        _ringColor(tester, 1),
        isSameColorAs(fakeTheme.focus.outsideColor),
      );
      expect(_ringColor(tester, 0), isSameColorAs(idle));
      expect(_ringColor(tester, 2), isSameColorAs(idle));
    });

    testWidgets('text scale: twice the text size shows no overflow and the '
        'label, helper, error, and a row label wrap', (tester) async {
      const filler =
          ' runs well past the narrow width the group is given at twice '
          'the text size';
      const short = ['L', 'H', 'E', 'R'];
      const long = [
        'Group label$filler',
        'Group helper$filler',
        'Group error$filler',
        'Row label$filler',
      ];
      Widget host(List<String> texts) => MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(2)),
        child: themedHost(
          SingleChildScrollView(
            child: SizedBox(
              width: 200,
              child: _group(
                groupLabel: texts[0],
                helper: texts[1],
                error: texts[2],
                children: [
                  StratumLeftRadio<String>(value: 'one', label: texts[3]),
                ],
              ),
            ),
          ),
        ),
      );

      await tester.pumpWidget(host(short));
      final oneLine = [
        for (final text in short) tester.getSize(find.text(text)).height,
      ];
      await tester.pumpWidget(host(long));

      expect(tester.takeException(), isNull);
      for (final (index, text) in long.indexed) {
        expect(
          tester.getSize(find.text(text)).height,
          greaterThan(oneLine[index]),
          reason: '$text wraps taller than one line',
        );
      }
    });

    for (final size in [
      WidgetSize.small,
      WidgetSize.medium,
      WidgetSize.large,
    ]) {
      testWidgets('target size: every row of the ${size.name} group meets the '
          'platform size', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          themedHost(
            _group(size: size, helper: _groupHelper, error: _groupError),
          ),
        );
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(
          tester,
          meetsGuideline(
            const MinimumTapTargetGuideline(size: Size(24, 24), link: ''),
          ),
        );
        handle.dispose();
      });
    }

    testWidgets('contrast in every theme: text contrast passes in every '
        'bundled theme and the group texts paint its text tokens', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final themes = [
        defaultThemeSet.light,
        defaultThemeSet.dark,
        defaultThemeSet.highContrastLight,
        defaultThemeSet.highContrastDark,
      ].nonNulls;
      for (final theme in themes) {
        await tester.pumpWidget(
          _pageHost(
            _group(value: _values[0], helper: _groupHelper, error: _groupError),
            theme: theme,
          ),
        );
        await tester.pumpAndSettle();

        await expectLater(tester, meetsGuideline(textContrastGuideline));
        expect(
          _styleOf(tester, _groupLabel).color,
          isSameColorAs(theme.color.text.defaults.primary),
        );
        expect(
          _styleOf(tester, _groupHelper).color,
          isSameColorAs(theme.color.text.defaults.secondary),
        );
        expect(
          _styleOf(tester, _groupError).color,
          isSameColorAs(theme.color.text.color.negative),
        );
      }
      handle.dispose();
    });

    testWidgets('color-only meaning: the group error shows its warning glyph '
        'and text, not color alone, under high contrast', (tester) async {
      await tester.pumpWidget(
        _modeHost(
          _group(error: _groupError),
          ThemeMode.light,
          highContrast: true,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(_warningGlyph), findsOneWidget);
      expect(find.text(_groupError), findsOneWidget);
    });

    testWidgets('pointer and drag: a tap and Space on a row run the same '
        'action', (tester) async {
      final changes = <String?>[];
      await tester.pumpWidget(
        _keyboardHost(
          _group(
            onChanged: changes.add,
            children: [_row(_Kind.left, 0), _row(_Kind.left, 1)],
          ),
        ),
      );

      await tester.tap(find.text(_labels[0]));
      await tester.pump();
      expect(changes, [_values[0]]);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();

      expect(changes, [_values[0], _values[0]]);
    });

    testWidgets('theme look: the group label color differs between the '
        'light and dark themes', (tester) async {
      Future<Color?> color(ThemeMode mode) async {
        await tester.pumpWidget(_modeHost(_group(), mode));
        await tester.pumpAndSettle();
        return _styleOf(tester, _groupLabel).color;
      }

      final light = (await color(ThemeMode.light))!;

      expect(await color(ThemeMode.dark), isNot(isSameColorAs(light)));
    });
  });

  group('StratumRadioGroup tiles', () {
    /// The rows of [kinds]; a tile reads a one-letter label so that its text
    /// fits and it stays square.
    List<Widget> shortTiles(List<_Kind> kinds) => [
      for (final (index, kind) in kinds.indexed)
        if (kind == _Kind.tile)
          StratumRadioTile<String>(
            key: _key(index),
            value: _values[index],
            label: 'T',
          )
        else
          _row(kind, index),
    ];

    Widget host(
      List<_Kind> kinds, {
      double width = 400,
      TextDirection direction = TextDirection.ltr,
    }) => themedHost(
      SizedBox(
        key: const ValueKey('host'),
        width: width,
        child: _group(size: WidgetSize.medium, children: shortTiles(kinds)),
      ),
      textDirection: direction,
    );

    Rect at(WidgetTester tester, int index) =>
        tester.getRect(find.byKey(_key(index)));

    Rect edge(WidgetTester tester) =>
        tester.getRect(find.byKey(const ValueKey('host')));

    for (final direction in TextDirection.values) {
      testWidgets('under ${direction.name} the tiles lie side by side from '
          'the leading edge, each 96 square and 8 apart', (tester) async {
        await tester.pumpWidget(
          host([_Kind.tile, _Kind.tile, _Kind.tile], direction: direction),
        );

        final first = at(tester, 0);
        final second = at(tester, 1);
        final third = at(tester, 2);
        expect(first.size, const Size.square(96));
        expect(second.top, first.top);
        expect(third.top, first.top);
        if (direction == TextDirection.ltr) {
          expect(first.left, edge(tester).left);
          expect(second.left - first.right, 8);
          expect(third.left - second.right, 8);
        } else {
          expect(first.right, edge(tester).right);
          expect(first.left - second.right, 8);
          expect(second.left - third.right, 8);
        }
      });
    }

    testWidgets('tiles wrap to the next line when a line is full, a group '
        'gap below', (tester) async {
      await tester.pumpWidget(
        host([_Kind.tile, _Kind.tile, _Kind.tile], width: 220),
      );

      final first = at(tester, 0);
      final second = at(tester, 1);
      final third = at(tester, 2);
      expect(second.top, first.top);
      expect(third.top - first.bottom, 8);
      expect(third.left, first.left);
      expect(third.size, const Size.square(96));
    });

    testWidgets('a mixed group keeps its child order: rows and cards keep '
        'the column at the full width, a run of tiles lies on a line of its '
        'own', (tester) async {
      await tester.pumpWidget(
        host([_Kind.left, _Kind.tile, _Kind.tile, _Kind.card]),
      );

      final row = at(tester, 0);
      final first = at(tester, 1);
      final second = at(tester, 2);
      final card = at(tester, 3);
      expect(row.width, 400);
      expect(card.width, 400);
      expect(first.top - row.bottom, 8);
      expect(second.top, first.top);
      expect(card.top - first.bottom, 8);
    });

    testWidgets('a tile never stretches to the width of its group', (
      tester,
    ) async {
      await tester.pumpWidget(host([_Kind.tile], width: 600));

      expect(at(tester, 0).size, const Size.square(96));
    });
  });

  group('StratumRadioGroup split rows', () {
    Widget threeRows({ValueChanged<String?>? onChanged}) => _keyboardHost(
      _group(
        value: _values[1],
        onChanged: onChanged ?? _noop,
        children: [
          for (final index in [0, 1, 2])
            StratumLeftRadio<String>(
              key: _key(index),
              value: _values[index],
              label: _labels[index],
              showSplit: true,
              onContentPressed: () {},
            ),
        ],
      ),
    );

    /// The row that holds the focus and whether its radio side does.
    (int?, bool) focusedSide(WidgetTester tester) {
      final surface = FocusManager.instance.primaryFocus?.context
          ?.findAncestorWidgetOfExactType<StratumInkWell>();
      if (surface == null) return (null, false);
      final row = [0, 1, 2].where(
        (index) => tester.any(
          find.descendant(
            of: find.byKey(_key(index)),
            matching: find.byWidget(surface),
          ),
        ),
      );
      final control = tester.any(
        find.descendant(
          of: find.byWidget(surface),
          matching: find.byType(StratumRadio<String>),
        ),
      );
      return (row.single, control);
    }

    testWidgets('Tab visits every content side, and a radio side only on the '
        'selected row', (tester) async {
      await tester.pumpWidget(threeRows());

      final visited = <(int?, bool)>[];
      for (var stop = 0; stop < 4; stop++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        visited.add(focusedSide(tester));
      }

      expect(visited, [(0, false), (1, true), (1, false), (2, false)]);
    });

    testWidgets('an arrow key on the selected radio side moves the pick', (
      tester,
    ) async {
      final picks = <String?>[];
      await tester.pumpWidget(threeRows(onChanged: picks.add));

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(focusedSide(tester), (1, true));
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();

      expect(picks, [_values[2]]);
    });

    testWidgets('an arrow key on a content side picks nothing', (tester) async {
      final picks = <String?>[];
      await tester.pumpWidget(threeRows(onChanged: picks.add));

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(focusedSide(tester), (0, false));
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();

      expect(picks, isEmpty);
    });
  });

  group('StratumRadioGroup read-only split rows', () {
    for (final (name, split) in <(String, Widget Function(VoidCallback))>[
      (
        'row',
        (onContentPressed) => StratumLeftRadio<String>(
          key: _key(0),
          value: _values[0],
          label: _labels[0],
          showSplit: true,
          onContentPressed: onContentPressed,
        ),
      ),
      (
        'card',
        (onContentPressed) => StratumRadioCard<String>(
          key: _key(0),
          value: _values[0],
          label: _labels[0],
          showSplit: true,
          onContentPressed: onContentPressed,
        ),
      ),
    ]) {
      testWidgets('a null onChanged blocks the radio side of a split $name '
          'only: the content side still calls onContentPressed and is the one '
          'Tab stop', (tester) async {
        var presses = 0;
        await tester.pumpWidget(
          _keyboardHost(
            _group(onChanged: null, children: [split(() => presses++)]),
          ),
        );

        await tester.tap(find.byType(StratumRadio<String>));
        expect(presses, 0);
        await tester.tap(find.text(_labels[0]));
        expect(presses, 1);

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.space);
        await tester.pump();
        expect(presses, 2);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(LogicalKeyboardKey.space);
        await tester.pump();
        expect(presses, 3);
      });
    }

    testWidgets('a null onChanged leaves a bare radio unable to pick and not '
        'enabled', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _keyboardHost(
          _group(
            onChanged: null,
            children: [
              StratumRadio<String>(
                key: _key(0),
                value: _values[0],
                semanticLabel: _labels[0],
              ),
            ],
          ),
        ),
      );

      await tester.tap(find.byType(StratumRadio<String>), warnIfMissed: false);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();

      expect(_focusedLabel, isNull);
      expect(
        _node(tester, _labels[0]).getSemanticsData().flagsCollection.isEnabled,
        Tristate.isFalse,
      );
      handle.dispose();
    });
  });
}
