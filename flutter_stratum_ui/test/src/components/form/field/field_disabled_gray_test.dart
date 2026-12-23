import 'package:flutter/rendering.dart'
    show ColorFilterLayer, RenderEditable, RenderObject, RenderParagraph;
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart'
    show RenderGrayLook;
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_setup.dart';
import 'package:flutter_stratum_ui/src/components/common/model/dropdown/stratum_dropdown_option.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut_group.dart';
import 'package:flutter_stratum_ui/src/components/form/combobox/combobox.dart';
import 'package:flutter_stratum_ui/src/components/form/dropdown/dropdown.dart';
import 'package:flutter_stratum_ui/src/components/form/dropdown/icon_dropdown.dart';
import 'package:flutter_stratum_ui/src/components/form/dropdown/tag_dropdown.dart';
import 'package:flutter_stratum_ui/src/components/form/dropdown/text_dropdown.dart';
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

/// Draws keycaps, which carry a disabled wrapper of their own.
final _shortcut = StratumKeyboardShortcut(
  id: 'find',
  keys: const [StratumKey.primary(), StratumKey.character('K')],
  onInvoked: () {},
);

/// The fields that draw the keycaps of a shortcut; a field with a value draws
/// its clear control or tags there instead.
const _fieldsWithKeycaps = {
  'text input',
  'empty tag input',
  'empty dropdown',
  'empty tag dropdown',
  'text dropdown',
  'icon dropdown',
};

final _fields = <String, Widget Function()>{
  'text input': () => StratumTextInput(
    label: _label,
    helperText: _helper,
    placeholder: 'Type here',
    shortcut: _shortcut,
    disabled: true,
  ),
  'tag input': () => StratumTagInput(
    label: _label,
    helperText: _helper,
    value: const ['tag'],
    onChanged: (_) {},
    disabled: true,
  ),
  'text area': () => const StratumTextArea(
    label: _label,
    helperText: _helper,
    placeholder: 'Type here',
    disabled: true,
  ),
  'number input': () => StratumNumberInput(
    label: _label,
    helperText: _helper,
    value: 3,
    onChanged: (_) {},
    disabled: true,
  ),
  'stepper': () => StratumStepper(
    label: _label,
    value: 3,
    onChanged: (_) {},
    disabled: true,
  ),
  'dropdown': () => const StratumDropdown<String>(
    label: _label,
    helperText: _helper,
    options: _options,
    value: 'a',
    disabled: true,
  ),
  'tag dropdown': () => const StratumTagDropdown<String>(
    label: _label,
    helperText: _helper,
    options: _options,
    value: {'a'},
    disabled: true,
  ),
  'text dropdown': () => StratumTextDropdown<String>(
    semanticLabel: _label,
    options: _options,
    value: 'a',
    shortcut: _shortcut,
    disabled: true,
  ),
  'icon dropdown': () => StratumIconDropdown<String>(
    semanticLabel: _label,
    icon: const IconData(0xe001),
    options: _options,
    value: 'a',
    shortcut: _shortcut,
    disabled: true,
  ),
  'combobox': () => StratumCombobox<String>(
    label: _label,
    helperText: _helper,
    value: 'Bern',
    optionsBuilder: (_) => const ['Bern'],
    disabled: true,
  ),
  'empty tag input': () => StratumTagInput(
    label: _label,
    helperText: _helper,
    value: const [],
    onChanged: (_) {},
    shortcut: _shortcut,
    disabled: true,
  ),
  'empty dropdown': () => StratumDropdown<String>(
    label: _label,
    helperText: _helper,
    options: _options,
    shortcut: _shortcut,
    disabled: true,
  ),
  'empty tag dropdown': () => StratumTagDropdown<String>(
    label: _label,
    helperText: _helper,
    options: _options,
    value: const {},
    shortcut: _shortcut,
    disabled: true,
  ),
};

List<RenderGrayLook> _grayLooks(WidgetTester tester) => [
  ...tester.allRenderObjects.whereType<RenderGrayLook>().toSet().where(
    (look) => look.gray > 0,
  ),
];

bool _isInside(RenderObject part, RenderObject ancestor) {
  for (RenderObject? node = part; node != null; node = node.parent) {
    if (node == ancestor) return true;
  }
  return false;
}

/// Every text, glyph, and editable text on screen.
List<RenderObject> _inkedParts(WidgetTester tester) => [
  ...tester.allRenderObjects.where(
    (part) => part is RenderParagraph || part is RenderEditable,
  ),
];

Widget _host(Widget field, {required bool grayscale}) => themedHost(
  ShortcutSetup(
    overrides: const {},
    hintVisibility: .always,
    child: StratumShortcutScope(
      shortcuts: [_shortcut],
      child: SizedBox(width: 360, child: field),
    ),
  ),
  theme: fakeTheme.copyWith(disabledGrayscale: grayscale),
);

void main() {
  for (final MapEntry(key: name, value: field) in _fields.entries) {
    testWidgets("disabled field: the theme's disabled gray draws over the "
        'whole field: $name', (tester) async {
      final built = field();
      await tester.pumpWidget(_host(built, grayscale: false));
      await tester.pumpAndSettle();

      expect(_grayLooks(tester), isEmpty);
      expect(tester.layers.whereType<ColorFilterLayer>(), isEmpty);

      await tester.pumpWidget(_host(built, grayscale: true));
      await tester.pumpAndSettle();

      final look = _grayLooks(tester).single;
      final parts = _inkedParts(tester);
      expect(parts, isNotEmpty);
      expect(
        find.byType(StratumShortcutGroup),
        _fieldsWithKeycaps.contains(name) ? findsOneWidget : findsNothing,
      );
      expect(parts.where((part) => !_isInside(part, look)), isEmpty);
      // The frame's fill and border: the gray box is as large as the field.
      expect(look.size, tester.getSize(find.byWidget(built)));
      expect(tester.layers.whereType<ColorFilterLayer>(), hasLength(1));
    });
  }
}
