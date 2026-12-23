import 'package:flutter/semantics.dart';
import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/control/checkbox/checkbox.dart';
import 'package:flutter_stratum_ui/src/components/control/checkbox/checkbox_card.dart';
import 'package:flutter_stratum_ui/src/components/control/checkbox/checkbox_group.dart';
import 'package:flutter_stratum_ui/src/components/control/checkbox/checkbox_tile.dart';
import 'package:flutter_stratum_ui/src/components/control/checkbox/left_checkbox.dart';
import 'package:flutter_stratum_ui/src/components/control/checkbox/right_checkbox.dart';
import 'package:flutter_stratum_ui/src/components/control/toggle/card_toggle.dart';
import 'package:flutter_stratum_ui/src/components/control/toggle/left_toggle.dart';
import 'package:flutter_stratum_ui/src/components/control/toggle/right_toggle.dart';
import 'package:flutter_stratum_ui/src/components/control/toggle/tile_toggle.dart';
import 'package:flutter_stratum_ui/src/components/control/toggle/toggle.dart';
import 'package:flutter_stratum_ui/src/components/control/toggle/toggle_group.dart';
import 'package:flutter_stratum_ui/src/themes/config/by_window_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';

import '../common/fakes/assertion_matchers.dart';
import '../common/fakes/fake_stratum_theme.dart';

const _groupLabel = 'Select all that apply';
const _groupHelper = 'Pick at least one';
const _groupError = 'Pick an option to continue';
const _warningGlyph = '⚠';
const _firstLabel = 'First option';
const _secondLabel = 'Second option';
const _thirdLabel = 'Third option';
const _fourthLabel = 'Fourth option';

void _noop(bool? value) {}

typedef _Row = Widget Function({
  required String label,
  bool value,
  String? helperText,
  WidgetSize? size,
  StratumFieldStyle? style,
  ValueChanged<bool?>? onChanged,
});

typedef _Group = Widget Function({
  String groupLabel,
  String? groupHelperText,
  String? groupErrorText,
  StratumFieldStyle? style,
  WidgetSize? size,
  bool disabled,
  required List<Widget> children,
});

/// What one group class and its four row kinds are tested with.
class _Family {
  const new(this.name, this.group, this.kinds, this.control);

  final String name;
  final _Group group;

  /// Left, right, card, and tile rows, in that order.
  final List<_Row> kinds;

  /// The bare control each labeled row nests.
  final Type control;
}

Key _key(String label) => ValueKey(label);

Widget _leftCheckbox({
  required String label,
  bool value = false,
  String? helperText,
  WidgetSize? size,
  StratumFieldStyle? style,
  ValueChanged<bool?>? onChanged = _noop,
}) => StratumLeftCheckbox(
  key: _key(label),
  value: value,
  label: label,
  helperText: helperText,
  style: style,
  size: size,
  onChanged: onChanged,
);

Widget _rightCheckbox({
  required String label,
  bool value = false,
  String? helperText,
  WidgetSize? size,
  StratumFieldStyle? style,
  ValueChanged<bool?>? onChanged = _noop,
}) => StratumRightCheckbox(
  key: _key(label),
  value: value,
  label: label,
  helperText: helperText,
  style: style,
  size: size,
  onChanged: onChanged,
);

Widget _checkboxCard({
  required String label,
  bool value = false,
  String? helperText,
  WidgetSize? size,
  StratumFieldStyle? style,
  ValueChanged<bool?>? onChanged = _noop,
}) => StratumCheckboxCard(
  key: _key(label),
  value: value,
  label: label,
  helperText: helperText,
  style: style,
  size: size,
  onChanged: onChanged == null ? null : (value) => onChanged(value),
);

Widget _checkboxTile({
  required String label,
  bool value = false,
  String? helperText,
  WidgetSize? size,
  StratumFieldStyle? style,
  ValueChanged<bool?>? onChanged = _noop,
}) => StratumCheckboxTile(
  key: _key(label),
  value: value,
  label: label,
  style: style,
  size: size,
  onChanged: onChanged == null ? null : (value) => onChanged(value),
);

Widget _leftToggle({
  required String label,
  bool value = false,
  String? helperText,
  WidgetSize? size,
  StratumFieldStyle? style,
  ValueChanged<bool?>? onChanged = _noop,
}) => StratumLeftToggle(
  key: _key(label),
  value: value,
  label: label,
  helperText: helperText,
  style: style,
  size: size,
  onChanged: onChanged,
);

Widget _rightToggle({
  required String label,
  bool value = false,
  String? helperText,
  WidgetSize? size,
  StratumFieldStyle? style,
  ValueChanged<bool?>? onChanged = _noop,
}) => StratumRightToggle(
  key: _key(label),
  value: value,
  label: label,
  helperText: helperText,
  style: style,
  size: size,
  onChanged: onChanged,
);

Widget _cardToggle({
  required String label,
  bool value = false,
  String? helperText,
  WidgetSize? size,
  StratumFieldStyle? style,
  ValueChanged<bool?>? onChanged = _noop,
}) => StratumCardToggle(
  key: _key(label),
  value: value,
  label: label,
  helperText: helperText,
  style: style,
  size: size,
  onChanged: onChanged,
);

Widget _tileToggle({
  required String label,
  bool value = false,
  String? helperText,
  WidgetSize? size,
  StratumFieldStyle? style,
  ValueChanged<bool?>? onChanged = _noop,
}) => StratumTileToggle(
  key: _key(label),
  value: value,
  label: label,
  style: style,
  size: size,
  onChanged: onChanged,
);

Widget _checkboxGroup({
  String groupLabel = _groupLabel,
  String? groupHelperText,
  String? groupErrorText,
  StratumFieldStyle? style,
  WidgetSize? size,
  bool disabled = false,
  required List<Widget> children,
}) => StratumCheckboxGroup(
  groupLabel: groupLabel,
  groupHelperText: groupHelperText,
  groupErrorText: groupErrorText,
  style: style,
  size: size,
  disabled: disabled,
  children: children,
);

Widget _toggleGroup({
  String groupLabel = _groupLabel,
  String? groupHelperText,
  String? groupErrorText,
  StratumFieldStyle? style,
  WidgetSize? size,
  bool disabled = false,
  required List<Widget> children,
}) => StratumToggleGroup(
  groupLabel: groupLabel,
  groupHelperText: groupHelperText,
  groupErrorText: groupErrorText,
  style: style,
  size: size,
  disabled: disabled,
  children: children,
);

const _families = [
  _Family('StratumCheckboxGroup', _checkboxGroup, [
    _leftCheckbox,
    _rightCheckbox,
    _checkboxCard,
    _checkboxTile,
  ], StratumCheckbox),
  _Family('StratumToggleGroup', _toggleGroup, [
    _leftToggle,
    _rightToggle,
    _cardToggle,
    _tileToggle,
  ], StratumToggle),
];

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
Widget _modeHost(
  Widget child,
  ThemeMode mode, {
  bool highContrast = false,
  TextDirection textDirection = TextDirection.ltr,
}) => StratumThemeApplication(
  themes: defaultThemeSet,
  themeMode: mode,
  highContrast: highContrast
      ? StratumHighContrastMode.on
      : StratumHighContrastMode.off,
  child: Directionality(
    textDirection: textDirection,
    child: Center(child: child),
  ),
);

/// The props the nested bare control [widget] was built with.
({WidgetSize? size, StratumFieldStyle style, FeedbackState? feedbackState})
_propsOf(Widget widget) => switch (widget) {
  StratumCheckbox(:final size, :final style, :final feedbackState) => (
    size: size,
    style: style,
    feedbackState: feedbackState,
  ),
  StratumToggle(:final size, :final style, :final feedbackState) => (
    size: size,
    style: style,
    feedbackState: feedbackState,
  ),
  _ => throw ArgumentError.value(widget, 'widget', 'not a bare control'),
};

/// The key of the row that holds the primary focus, or null with none.
Key? _focusedRow(List<String> labels) {
  final keys = labels.map(_key).toSet();
  Key? found;
  FocusManager.instance.primaryFocus?.context?.visitAncestorElements((element) {
    final key = element.widget.key;
    if (key != null && keys.contains(key)) {
      found = key;
      return false;
    }
    return true;
  });
  return found;
}

/// The product of the opacities above [target], which must be in the tree.
double _opacityAbove(WidgetTester tester, Finder target) {
  expect(target, findsOneWidget);
  var product = 1.0;
  for (final opacity in tester.widgetList<Opacity>(
    find.ancestor(of: target, matching: find.byType(Opacity)),
  )) {
    product *= opacity.opacity;
  }
  return product;
}

/// The color of the ring the row [label] paints, the last `drawDRRect`.
Color _ringColor(WidgetTester tester, String label) {
  late Color color;
  expect(
    tester.renderObject(
      find.descendant(
        of: find.byKey(_key(label)),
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

/// Whether [node] has an ancestor that reads [label].
bool _readsUnder(SemanticsNode node, String label) {
  for (var up = node.parent; up != null; up = up.parent) {
    if (up.label == label) return true;
  }
  return false;
}

Rect _rect(WidgetTester tester, Finder finder) => tester.getRect(finder);

void main() {
  for (final family in _families) {
    final makeGroup = family.group;
    final left = family.kinds[0];
    final right = family.kinds[1];

    Widget rows({
      bool disabled = false,
      WidgetSize? size,
      StratumFieldStyle? style,
      String? helper,
      String? error,
      ValueChanged<bool?>? onChanged = _noop,
    }) => makeGroup(
      groupHelperText: helper,
      groupErrorText: error,
      size: size,
      style: style,
      disabled: disabled,
      children: [
        left(label: _firstLabel, onChanged: onChanged),
        left(label: _secondLabel, onChanged: onChanged),
        left(label: _thirdLabel, onChanged: onChanged),
      ],
    );

    group('${family.name} name and semantics', () {
      testWidgets(
        'screen reader: the group label is the one name of the group, the '
        'helper then the error its hint, and each row reads under it',
        (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(
            themedHost(rows(helper: _groupHelper, error: _groupError)),
          );

          expect(find.bySemanticsLabel(_groupLabel), findsOneWidget);
          expect(
            _node(tester, _groupLabel),
            matchesSemantics(
              label: _groupLabel,
              hint: '$_groupHelper\n$_groupError',
            ),
          );
          for (final label in [_firstLabel, _secondLabel, _thirdLabel]) {
            expect(find.bySemanticsLabel(label), findsOneWidget);
            expect(_readsUnder(_node(tester, label), _groupLabel), isTrue);
          }
          handle.dispose();
        },
      );

      testWidgets(
        'screen reader: a group with no helper or error reads no hint, and '
        'a group with one of them reads that one',
        (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(themedHost(rows()));
          expect(_node(tester, _groupLabel).hint, isEmpty);

          await tester.pumpWidget(themedHost(rows(helper: _groupHelper)));
          expect(_node(tester, _groupLabel).hint, _groupHelper);

          await tester.pumpWidget(themedHost(rows(error: _groupError)));
          expect(_node(tester, _groupLabel).hint, _groupError);
          handle.dispose();
        },
      );

      testWidgets(
        'screen reader: a row keeps its own node and hint under a group that '
        'shows an error',
        (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(
            themedHost(
              makeGroup(
                groupErrorText: _groupError,
                children: [left(label: _firstLabel, helperText: 'Own hint')],
              ),
            ),
          );

          expect(_node(tester, _firstLabel).hint, 'Own hint');
          expect(find.bySemanticsLabel(_firstLabel), findsOneWidget);
          handle.dispose();
        },
      );

      testWidgets('screen reader: a disabled group reads every row as not '
          'enabled', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(themedHost(rows(disabled: true)));

        for (final label in [_firstLabel, _secondLabel, _thirdLabel]) {
          expect(
            _node(tester, label).getSemanticsData().flagsCollection.isEnabled,
            Tristate.isFalse,
          );
        }
        handle.dispose();
      });

      testWidgets('screen reader: a disabled group reads its name on the one '
          'node that holds the rows, with no nameless node around it', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(themedHost(rows(disabled: true)));

        final named = _node(tester, _groupLabel);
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
    });

    group('${family.name} group error and layout', () {
      testWidgets('the group error line shows with its warning glyph between '
          'the helper and the rows, and a null line shows nothing', (
        tester,
      ) async {
        await tester.pumpWidget(
          themedHost(rows(helper: _groupHelper, error: _groupError)),
        );

        expect(find.text(_warningGlyph), findsOneWidget);
        final helper = _rect(tester, find.text(_groupHelper));
        final error = _rect(tester, find.text(_groupError));
        final firstRow = _rect(tester, find.byKey(_key(_firstLabel)));
        expect(error.top, greaterThanOrEqualTo(helper.bottom));
        expect(firstRow.top, greaterThanOrEqualTo(error.bottom));

        await tester.pumpWidget(themedHost(rows(helper: _groupHelper)));
        expect(find.text(_warningGlyph), findsNothing);
        expect(find.text(_groupError), findsNothing);

        await tester.pumpWidget(themedHost(rows()));
        expect(find.text(_groupHelper), findsNothing);
      });

      testWidgets('the rows keep their own look under a group error: no row '
          'draws the negative look the group error does not give', (
        tester,
      ) async {
        await tester.pumpWidget(themedHost(rows(error: _groupError)));

        for (final control in tester.widgetList(find.byType(family.control))) {
          expect(_propsOf(control).feedbackState, isNull);
        }
      });

      for (final (size, gap) in [
        (WidgetSize.large, 12.0),
        (WidgetSize.medium, 8.0),
        (WidgetSize.small, 8.0),
      ]) {
        testWidgets('the ${size.name} group puts $gap between its rows and '
            'between the header and the first row, and 2 between the helper '
            'and the error', (tester) async {
          await tester.pumpWidget(
            themedHost(
              SizedBox(
                width: 280,
                child: rows(
                  size: size,
                  helper: _groupHelper,
                  error: _groupError,
                ),
              ),
            ),
          );

          final helper = _rect(tester, find.text(_groupHelper));
          final error = _rect(tester, find.text(_groupError));
          final first = _rect(tester, find.byKey(_key(_firstLabel)));
          final second = _rect(tester, find.byKey(_key(_secondLabel)));
          final third = _rect(tester, find.byKey(_key(_thirdLabel)));
          expect(error.top - helper.bottom, 2);
          expect(first.top - error.bottom, gap);
          expect(second.top - first.bottom, gap);
          expect(third.top - second.bottom, gap);
        });
      }

      testWidgets('the header with no error puts the row gap under the '
          'helper', (tester) async {
        await tester.pumpWidget(
          themedHost(
            SizedBox(
              width: 280,
              child: rows(size: WidgetSize.large, helper: _groupHelper),
            ),
          ),
        );

        final helper = _rect(tester, find.text(_groupHelper));
        final first = _rect(tester, find.byKey(_key(_firstLabel)));
        expect(first.top - helper.bottom, 12);
      });

      testWidgets('the group fills the width its parent gives, texts and rows '
          'alike', (tester) async {
        await tester.pumpWidget(
          themedHost(
            SizedBox(
              width: 280,
              child: rows(helper: _groupHelper, error: _groupError),
            ),
          ),
        );

        expect(_rect(tester, find.byKey(_key(_firstLabel))).width, 280);
        expect(_rect(tester, find.text(_groupLabel)).width, 280);
        expect(_rect(tester, find.text(_groupHelper)).width, 280);
      });

      testWidgets('the group takes the height of its content, not the height '
          'its parent gives', (tester) async {
        await tester.pumpWidget(themedHost(rows(helper: _groupHelper)));

        final group = tester.getRect(
          find.byWidgetPredicate(
            (widget) =>
                widget is StratumCheckboxGroup || widget is StratumToggleGroup,
          ),
        );
        final top = _rect(tester, find.text(_groupLabel)).top;
        final bottom = _rect(tester, find.byKey(_key(_thirdLabel))).bottom;
        expect(group.top, top);
        expect(group.bottom, bottom);
      });

      testWidgets('the texts and rows start at the leading edge in either '
          'direction', (tester) async {
        for (final (direction, edge) in [
          (TextDirection.ltr, (Rect rect) => rect.left),
          (TextDirection.rtl, (Rect rect) => -rect.right),
        ]) {
          await tester.pumpWidget(
            themedHost(
              SizedBox(width: 280, child: rows(helper: _groupHelper)),
              textDirection: direction,
            ),
          );
          final box = _rect(tester, find.byType(family.control).first);
          final label = _rect(tester, find.text(_groupLabel));
          final helper = _rect(tester, find.text(_groupHelper));
          expect(edge(label), edge(helper));
          expect(edge(label), lessThanOrEqualTo(edge(box)));
        }
      });

      testWidgets('a group of a label alone and no rows builds', (
        tester,
      ) async {
        await tester.pumpWidget(themedHost(makeGroup(children: const [])));

        expect(find.text(_groupLabel), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('an empty group label, helper, or error fails an assertion '
          'naming the prop', (tester) async {
        expect(
          () => makeGroup(groupLabel: '', children: const []),
          throwsAssertionNaming('groupLabel'),
        );
        expect(
          () => makeGroup(groupHelperText: '', children: const []),
          throwsAssertionNaming('groupHelperText'),
        );
        expect(
          () => makeGroup(groupErrorText: '', children: const []),
          throwsAssertionNaming('groupErrorText'),
        );
      });
    });

    group('${family.name} texts', () {
      for (final (size, step) in [
        (WidgetSize.large, StratumTextStyle.body.s14),
        (WidgetSize.medium, StratumTextStyle.body.s14),
        (WidgetSize.small, StratumTextStyle.body.s12),
      ]) {
        testWidgets('the ${size.name} group draws its label semi-bold at '
            'the step Figma gives it, the helper and error at 12 px', (
          tester,
        ) async {
          await tester.pumpWidget(
            themedHost(
              rows(size: size, helper: _groupHelper, error: _groupError),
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

      testWidgets('the group label, helper, and error follow the size the '
          'group sets, not its rows', (tester) async {
        Widget host(WidgetSize size) => themedHost(
          makeGroup(
            size: size,
            children: [left(label: _firstLabel, size: WidgetSize.small)],
          ),
        );

        await tester.pumpWidget(host(WidgetSize.large));
        final large = _styleOf(tester, _groupLabel).fontSize;
        await tester.pumpWidget(host(WidgetSize.small));
        final small = _styleOf(tester, _groupLabel).fontSize;

        expect(large, greaterThan(small!));
      });

      testWidgets('the group label, helper, and error paint the text tokens '
          'of the theme', (tester) async {
        await tester.pumpWidget(
          themedHost(rows(helper: _groupHelper, error: _groupError)),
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

    group('${family.name} style and size', () {
      testWidgets('a row that leaves style and size unset takes the '
          "group's, and a row that sets its own keeps it", (tester) async {
        await tester.pumpWidget(
          themedHost(
            makeGroup(
              style: StratumFieldStyle.shaded,
              size: WidgetSize.small,
              children: [
                left(label: _firstLabel),
                right(label: _secondLabel),
                left(
                  label: _thirdLabel,
                  size: WidgetSize.large,
                  style: StratumFieldStyle.outline,
                ),
              ],
            ),
          ),
        );

        ({WidgetSize? size, StratumFieldStyle style}) control(String label) {
          final props = _propsOf(
            tester.widget(
              find.descendant(
                of: find.byKey(_key(label)),
                matching: find.byType(family.control),
              ),
            ),
          );
          return (size: props.size, style: props.style);
        }

        for (final label in [_firstLabel, _secondLabel]) {
          expect(control(label).size, WidgetSize.small);
          expect(control(label).style, StratumFieldStyle.shaded);
        }
        expect(control(_thirdLabel).size, WidgetSize.large);
        expect(control(_thirdLabel).style, StratumFieldStyle.outline);
      });

      testWidgets('every row kind takes the size of the group for its label '
          'text, and a row that sets its own keeps it', (tester) async {
        await tester.pumpWidget(
          themedHost(
            makeGroup(
              size: WidgetSize.small,
              children: [
                for (final (index, kind) in family.kinds.indexed)
                  kind(label: 'Row $index'),
                family.kinds.first(label: 'Own size', size: WidgetSize.large),
              ],
            ),
          ),
        );

        final small = _built(tester, StratumTextStyle.body.s12).fontSize;
        final large = _built(tester, StratumTextStyle.body.s14).fontSize;
        for (var index = 0; index < family.kinds.length; index++) {
          expect(_styleOf(tester, 'Row $index').fontSize, small);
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
          themedHost(
            makeGroup(children: [left(label: _firstLabel)]),
            theme: small,
          ),
        );

        final control = _propsOf(tester.widget(find.byType(family.control)));
        expect(control.size, WidgetSize.small);
        expect(control.style, StratumFieldStyle.outline);
        expect(
          _styleOf(tester, _groupLabel).fontSize,
          _built(tester, StratumTextStyle.body.s12).fontSize,
        );
      });

      testWidgets('the style and size of one group do not reach a row '
          'outside it', (tester) async {
        await tester.pumpWidget(
          themedHost(
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                makeGroup(
                  style: StratumFieldStyle.shaded,
                  size: WidgetSize.small,
                  children: [left(label: _firstLabel)],
                ),
                left(label: _secondLabel),
              ],
            ),
          ),
        );

        final outside = _propsOf(
          tester.widget(
            find.descendant(
              of: find.byKey(_key(_secondLabel)),
              matching: find.byType(family.control),
            ),
          ),
        );
        expect(
          outside.size,
          StratumTheme.of(tester.element(find.byKey(_key(_secondLabel))))
              .defaultWidgetSize,
        );
        expect(outside.style, StratumFieldStyle.outline);
      });
    });

    group('${family.name} mixed rows', () {
      testWidgets('rows of every kind stand in one group and each calls only '
          'its own onChanged, once, with the opposite of its value', (
        tester,
      ) async {
        final calls = <String, List<bool?>>{};
        ValueChanged<bool?> record(String label) =>
            (value) => (calls[label] ??= []).add(value);
        await tester.pumpWidget(
          themedHost(
            SingleChildScrollView(
              child: SizedBox(
                width: 320,
                child: makeGroup(
                  children: [
                    left(label: _firstLabel, onChanged: record(_firstLabel)),
                    right(label: _secondLabel, onChanged: record(_secondLabel)),
                    family.kinds[2](
                      label: _thirdLabel,
                      value: true,
                      onChanged: record(_thirdLabel),
                    ),
                    family.kinds[3](
                      label: _fourthLabel,
                      onChanged: record(_fourthLabel),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

        for (final label in [
          _firstLabel,
          _secondLabel,
          _thirdLabel,
          _fourthLabel,
        ]) {
          await tester.tap(find.text(label));
          await tester.pump();
        }

        expect(calls, {
          _firstLabel: [true],
          _secondLabel: [true],
          _thirdLabel: [false],
          _fourthLabel: [true],
        });
      });
    });

    group('${family.name} disabled', () {
      testWidgets('a disabled group disables every row of every kind: no '
          'input and no Tab stop', (tester) async {
        final calls = <bool?>[];
        const labels = [_firstLabel, _secondLabel, _thirdLabel, _fourthLabel];
        await tester.pumpWidget(
          _keyboardHost(
            SingleChildScrollView(
              child: SizedBox(
                width: 320,
                child: makeGroup(
                  disabled: true,
                  children: [
                    for (final (index, kind) in family.kinds.indexed)
                      kind(label: labels[index], onChanged: calls.add),
                  ],
                ),
              ),
            ),
          ),
        );

        for (final label in labels) {
          await tester.tap(find.text(label), warnIfMissed: false);
        }
        for (var step = 0; step < labels.length; step++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.sendKeyEvent(LogicalKeyboardKey.space);
        }
        await tester.pump();

        expect(calls, isEmpty);
        expect(_focusedRow(labels), isNull);
      });

      testWidgets('an enabled group leaves each row enabled, and a row with '
          'no onChanged inside it stays read-only', (tester) async {
        final calls = <bool?>[];
        await tester.pumpWidget(
          _keyboardHost(
            makeGroup(
              children: [
                left(label: _firstLabel, onChanged: calls.add),
                left(label: _secondLabel, onChanged: null),
                left(label: _thirdLabel, onChanged: calls.add),
              ],
            ),
          ),
        );

        await tester.tap(find.text(_firstLabel));
        await tester.tap(find.text(_secondLabel), warnIfMissed: false);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);

        expect(calls, [true]);
        expect(_focusedRow([_firstLabel, _thirdLabel]), _key(_thirdLabel));
      });

      testWidgets('a disabled group makes each row draw its own disabled '
          'look and adds no fade of its own', (tester) async {
        bool? fades;
        await tester.pumpWidget(
          themedHost(
            makeGroup(
              disabled: true,
              children: [
                left(label: _firstLabel, helperText: 'Hint'),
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
        expect(_opacityAbove(tester, find.text(_firstLabel)), 0.5);
        expect(_opacityAbove(tester, find.text('Hint')), 0.7);
        for (final fade in tester.widgetList<AnimatedOpacity>(
          find.ancestor(
            of: find.text(_firstLabel),
            matching: find.byType(AnimatedOpacity),
          ),
        )) {
          expect(fade.opacity, 1);
        }
      });

      testWidgets("a disabled group's own texts keep their look", (
        tester,
      ) async {
        await tester.pumpWidget(
          themedHost(rows(disabled: true, helper: _groupHelper)),
        );
        await tester.pumpAndSettle();

        expect(_opacityAbove(tester, find.text(_groupLabel)), 1);
        expect(_opacityAbove(tester, find.text(_groupHelper)), 1);
      });
    });

    group('${family.name} keyboard', () {
      testWidgets('Tab reaches each enabled row in turn and no more, Space '
          'toggles the focused one', (tester) async {
        final calls = <String>[];
        await tester.pumpWidget(
          _keyboardHost(
            SingleChildScrollView(
              child: SizedBox(
                width: 320,
                child: makeGroup(
                  children: [
                    left(
                      label: _firstLabel,
                      onChanged: (_) => calls.add(_firstLabel),
                    ),
                    family.kinds[2](
                      label: _secondLabel,
                      onChanged: (_) => calls.add(_secondLabel),
                    ),
                    family.kinds[3](
                      label: _thirdLabel,
                      onChanged: (_) => calls.add(_thirdLabel),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        const labels = [_firstLabel, _secondLabel, _thirdLabel];

        for (final label in labels) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
          expect(_focusedRow(labels), _key(label));
          await tester.sendKeyEvent(LogicalKeyboardKey.space);
          await tester.pump();
        }

        expect(calls, labels);
      });
    });

    group('${family.name} accessibility gate', () {
      testWidgets(
        'contrast and labels: text contrast and labeled tap targets pass',
        (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(
            _pageHost(rows(helper: _groupHelper, error: _groupError)),
          );
          await expectLater(tester, meetsGuideline(textContrastGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          handle.dispose();
        },
      );

      testWidgets('keyboard and focus: Tab reaches each row and shows the '
          'ring on the focused one only', (tester) async {
        await tester.pumpWidget(_keyboardHost(rows()));
        await tester.pumpAndSettle();
        final idle = _ringColor(tester, _firstLabel);

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        expect(_ringColor(tester, _firstLabel), isNot(isSameColorAs(idle)));
        expect(
          _ringColor(tester, _firstLabel),
          isSameColorAs(fakeTheme.focus.outsideColor),
        );
        expect(_ringColor(tester, _secondLabel), isSameColorAs(idle));

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        expect(_ringColor(tester, _firstLabel), isSameColorAs(idle));
        expect(
          _ringColor(tester, _secondLabel),
          isSameColorAs(fakeTheme.focus.outsideColor),
        );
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
                child: makeGroup(
                  groupLabel: texts[0],
                  groupHelperText: texts[1],
                  groupErrorText: texts[2],
                  children: [left(label: texts[3])],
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
        testWidgets('target size: every row of the ${size.name} group meets '
            'the platform size', (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(
            themedHost(
              rows(size: size, helper: _groupHelper, error: _groupError),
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
              rows(helper: _groupHelper, error: _groupError),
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

      testWidgets('color-only meaning: the group error shows its warning '
          'glyph and text, not color alone, under high contrast', (
        tester,
      ) async {
        await tester.pumpWidget(
          _modeHost(
            rows(error: _groupError),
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
        var calls = 0;
        await tester.pumpWidget(
          _keyboardHost(
            makeGroup(
              children: [left(label: _firstLabel, onChanged: (_) => calls++)],
            ),
          ),
        );

        await tester.tap(find.text(_firstLabel));
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(LogicalKeyboardKey.space);
        await tester.pump();

        expect(calls, 2);
      });

      testWidgets('theme look: the group label color differs between the '
          'light and dark themes', (tester) async {
        Future<Color?> color(ThemeMode mode) async {
          await tester.pumpWidget(_modeHost(rows(), mode));
          await tester.pumpAndSettle();
          return _styleOf(tester, _groupLabel).color;
        }

        final light = (await color(ThemeMode.light))!;

        expect(await color(ThemeMode.dark), isNot(isSameColorAs(light)));
      });
    });

    group('${family.name} tiles', () {
      final tile = family.kinds[3];
      final card = family.kinds[2];

      Widget host(
        List<Widget> children, {
        double width = 400,
        TextDirection? d,
      }) => themedHost(
        SizedBox(
          key: const ValueKey('host'),
          width: width,
          child: makeGroup(size: WidgetSize.medium, children: children),
        ),
        textDirection: d ?? TextDirection.ltr,
      );

      Rect at(WidgetTester tester, String label) =>
          tester.getRect(find.byKey(_key(label)));

      Rect edge(WidgetTester tester) =>
          tester.getRect(find.byKey(const ValueKey('host')));

      for (final direction in TextDirection.values) {
        testWidgets('under ${direction.name} the tiles lie side by side from '
            'the leading edge, each 96 square and 8 apart', (tester) async {
          await tester.pumpWidget(
            host([
              tile(label: 'A'),
              tile(label: 'B'),
              tile(label: 'C'),
            ], d: direction),
          );

          final first = at(tester, 'A');
          final second = at(tester, 'B');
          final third = at(tester, 'C');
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
          host([
            tile(label: 'A'),
            tile(label: 'B'),
            tile(label: 'C'),
          ], width: 220),
        );

        final first = at(tester, 'A');
        final second = at(tester, 'B');
        final third = at(tester, 'C');
        expect(second.top, first.top);
        expect(third.top - first.bottom, 8);
        expect(third.left, first.left);
        expect(third.size, const Size.square(96));
      });

      testWidgets('a mixed group keeps its child order: rows and cards keep '
          'the column at the full width, a run of tiles lies on a line of '
          'its own', (tester) async {
        await tester.pumpWidget(
          host([
            left(label: 'Row'),
            tile(label: 'A'),
            tile(label: 'B'),
            card(label: 'Card'),
            tile(label: 'C'),
          ]),
        );

        final row = at(tester, 'Row');
        final first = at(tester, 'A');
        final second = at(tester, 'B');
        final cardRect = at(tester, 'Card');
        final third = at(tester, 'C');
        expect(row.width, 400);
        expect(cardRect.width, 400);
        expect(first.top - row.bottom, 8);
        expect(second.top, first.top);
        expect(cardRect.top - first.bottom, 8);
        expect(third.top - cardRect.bottom, 8);
        expect(third.left, edge(tester).left);
      });

      testWidgets('a tile never stretches to the width of its group', (
        tester,
      ) async {
        await tester.pumpWidget(host([tile(label: 'A')], width: 600));

        expect(at(tester, 'A').size, const Size.square(96));
      });
    });
  }
}
