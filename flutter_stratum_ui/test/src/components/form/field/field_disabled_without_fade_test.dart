import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart'
    show StratumDisabled;
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/dropdown/stratum_dropdown_option.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/caret.dart';
import 'package:flutter_stratum_ui/src/components/form/combobox/combobox.dart';
import 'package:flutter_stratum_ui/src/components/form/dropdown/dropdown.dart';
import 'package:flutter_stratum_ui/src/components/form/dropdown/icon_dropdown.dart';
import 'package:flutter_stratum_ui/src/components/form/dropdown/tag_dropdown.dart';
import 'package:flutter_stratum_ui/src/components/form/dropdown/text_dropdown.dart';
import 'package:flutter_stratum_ui/src/components/form/field/field_frame.dart';
import 'package:flutter_stratum_ui/src/components/form/number_input/number_input.dart';
import 'package:flutter_stratum_ui/src/components/form/stepper/stepper.dart';
import 'package:flutter_stratum_ui/src/components/form/text_area/text_area.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/tag_input.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/text_input.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

const _label = 'Field label';
const _helper = 'Field helper';
const List<StratumDropdownOption<String>> _options = [
  StratumDropdownOption(value: 'a', label: 'Picked'),
];

final _fields = <String, Widget Function()>{
  'text input': () => const StratumTextInput(
    label: _label,
    helperText: _helper,
    placeholder: 'Type here',
  ),
  'tag input': () => StratumTagInput(
    label: _label,
    helperText: _helper,
    value: const ['tag'],
    onChanged: (_) {},
  ),
  'text area': () => const StratumTextArea(
    label: _label,
    helperText: _helper,
    placeholder: 'Type here',
  ),
  'number input': () => StratumNumberInput(
    label: _label,
    helperText: _helper,
    value: 3,
    onChanged: (_) {},
  ),
  'stepper': () => StratumStepper(label: _label, value: 3, onChanged: (_) {}),
  'shaded stepper': () => StratumStepper(
    label: _label,
    style: StratumFieldStyle.shaded,
    value: 3,
    onChanged: (_) {},
  ),
  'dropdown': () => const StratumDropdown<String>(
    label: _label,
    helperText: _helper,
    options: _options,
    value: 'a',
  ),
  'tag dropdown': () => const StratumTagDropdown<String>(
    label: _label,
    helperText: _helper,
    options: _options,
    value: {'a'},
  ),
  'text dropdown': () => const StratumTextDropdown<String>(
    semanticLabel: _label,
    options: _options,
    value: 'a',
  ),
  'icon dropdown': () => const StratumIconDropdown<String>(
    semanticLabel: _label,
    icon: IconData(0xe001),
    options: _options,
    value: 'a',
  ),
  'combobox': () => StratumCombobox<String>(
    label: _label,
    helperText: _helper,
    value: 'Bern',
    optionsBuilder: (_) => const ['Bern'],
  ),
};

/// The product of every opacity above [element].
double _opacityAbove(Element element) {
  var product = 1.0;
  element.visitAncestorElements((ancestor) {
    final widget = ancestor.widget;
    if (widget is Opacity) product *= widget.opacity;
    if (widget is FadeTransition) product *= widget.opacity.value;
    return true;
  });
  return product;
}

/// The ink and the opacity of every text, glyph, editable text, and caret
/// drawn.
List<(String, Color?, double)> _inks(WidgetTester tester) => [
  for (final element in find.byType(RichText).evaluate())
    (
      (element.widget as RichText).text.toPlainText(),
      (element.widget as RichText).text.style?.color,
      _opacityAbove(element),
    ),
  for (final element in find.byType(EditableText).evaluate())
    (
      (element.widget as EditableText).controller.text,
      (element.widget as EditableText).style.color,
      _opacityAbove(element),
    ),
  for (final element in find.byType(StratumCaret).evaluate())
    (
      'caret',
      (element.widget as StratumCaret).customColor,
      _opacityAbove(element),
    ),
];

/// The fill of every box the field draws.
List<Color?> _fills(WidgetTester tester) => [
  for (final box in tester.widgetList<ContainerLayout>(
    find.byType(ContainerLayout),
  ))
    box.style?.backgroundColor,
];

Widget _host(Widget field, {required bool disabled}) => themedHost(
  SizedBox(
    width: 360,
    child: StratumDisabled(disabled: disabled, dims: false, child: field),
  ),
);

void main() {
  for (final MapEntry(key: name, value: field) in _fields.entries) {
    testWidgets('disabled with no fade above: the $name draws its enabled '
        'look', (tester) async {
      await tester.pumpWidget(_host(field(), disabled: false));
      await tester.pumpAndSettle();
      final inks = _inks(tester);
      final fills = _fills(tester);

      await tester.pumpWidget(_host(field(), disabled: true));
      await tester.pumpAndSettle();

      expect(_inks(tester), inks);
      expect(_fills(tester), fills);
    });
  }

  testWidgets('disabled with no fade above: a frame with the field look off '
      'keeps its disabled fill and part fades', (tester) async {
    Color? drawn;
    await tester.pumpWidget(
      _host(
        StratumFieldFrame(
          label: _label,
          helperText: _helper,
          usesFieldLook: false,
          builder: (context, state) {
            drawn = state.fill;
            return const SizedBox(height: 40);
          },
        ),
        disabled: true,
      ),
    );
    await tester.pumpAndSettle();

    expect(drawn, defaultThemeSet.light.color.background.control.inputDisabled);
    expect(
      _opacityAbove(tester.element(find.text(_label))),
      closeTo(0.4, 1e-9),
    );
    expect(
      _opacityAbove(tester.element(find.text(_helper))),
      closeTo(0.7, 1e-9),
    );
  });
}
