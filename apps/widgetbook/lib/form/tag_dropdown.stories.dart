import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/dropdown/stratum_dropdown_option.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_input/stratum_text_input_left_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_input/stratum_text_input_right_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/form/dropdown/tag_dropdown.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../kit/accessibility_scenarios.dart';
import '../kit/callback_report.dart';
import '../kit/docs/catalog_docs.dart';
import '../kit/docs/catalog_usage.dart';
import '../kit/docs/stratum_docs.dart';
import '../kit/docs/usage_example.dart';
import '../kit/example_scenario.dart';
import '../kit/playground_frame.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'tag_dropdown_knobs.dart';
import 'text_input_knobs.dart';

part 'tag_dropdown.stories.g.dart';
part 'tag_dropdown.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumTagDropdown<String>(
  useRootNavigator: false,
  label: 'Skills',
  placeholder: 'Select skills',
  options: const [
    StratumDropdownOption(value: 'design', label: 'Design'),
    StratumDropdownOption(value: 'code', label: 'Code'),
  ],
  onChanged: (skills) {},
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ?'
    'node-id=40000558-5638',
  ),
  usage: _$usage,
  dos: [
    'Write the label as a noun phrase naming the category, such as "Skills".',
    'Keep tag text short and unique, with no sentences or unexplained '
        'abbreviations.',
    'Hold the set yourself and put the new set back in `value`; the field '
        'only shows it.',
    'Set `loading` while the options arrive and clear it when they do; the '
        'field holds no timer.',
  ],
  donts: [
    'Use it when only one value is ever picked; use a dropdown.',
    'Use it when the user types to filter the list or adds values not on it; '
        'use a combobox.',
    'Use it when the trigger sits in a toolbar, not a form; use a text '
        'dropdown or an icon dropdown.',
  ],
  accessibility: [
    'A screen reader reads the field with its label, each tag, and the picked '
        'count, and hears the count after each change. While its shortcut '
        'shows, the key names follow the label.',
    'Tab reaches the field; Enter, Space, or Down Arrow opens the list on the '
        'first ticked row, Enter or Space ticks a row and keeps the list '
        'open, and Esc closes it with no change.',
    'Backspace in the field removes the last tag. A tag\'s remove button '
        'takes no Tab stop, reads "Remove" and its tag, and takes a tap area '
        'of 24, 44, or 48 px by platform.',
    'Tags that do not fit collapse into a "+N" count read as "N more".',
    'An empty list shows one disabled "No options" row, and a loading list '
        'shows three loading rows read as one busy node.',
    'When the keys run its shortcut, the field shows its focused '
        'border for 100 ms and takes no focus by itself, with nothing '
        'announced; a disabled or loading field shows none.',
  ],
);

const meta = Meta(StratumTagDropdown.new, argsType: TagDropdownKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Tag dropdown',
  path: CatalogFolder.dropdown,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

const _labelText = SampleText(th: 'ทักษะ', en: 'Skills');
const _placeholderText = SampleText(th: 'เลือกทักษะ', en: 'Select skills');
const _helperText = SampleText(
  th: 'เลือกได้หลายทักษะ',
  en: 'Pick every skill you have',
);
const _errorText = SampleText(
  th: 'เลือกอย่างน้อยหนึ่งทักษะ',
  en: 'Pick a skill',
);
const _warningText = SampleText(
  th: 'ทักษะบางอย่างไม่ตรงกับตำแหน่ง',
  en: 'Some skills do not fit the role',
);
const _successText = SampleText(th: 'บันทึกทักษะแล้ว', en: 'Skills saved');
const _semanticText = SampleText(th: 'ทักษะของคุณ', en: 'Your skills');
const _emptyText = SampleText(th: 'ยังไม่มีทักษะ', en: 'No skills yet');
const _loadingText = SampleText(th: 'กำลังโหลดทักษะ', en: 'Loading skills');
const _countText = SampleText(th: 'เลือกทักษะแล้ว', en: 'Skills picked');
const _removeText = SampleText(th: 'เอาออก', en: 'Delete');

/// One skill: its option value and its name in both toolbar languages.
class _Skill {
  const _Skill(this.code, this.name);

  final String code;
  final SampleText name;
}

const List<_Skill> _skills = [
  _Skill('design', SampleText(th: 'ออกแบบ', en: 'Design')),
  _Skill('code', SampleText(th: 'เขียนโค้ด', en: 'Code')),
  _Skill('research', SampleText(th: 'วิจัย', en: 'Research')),
  _Skill('writing', SampleText(th: 'เขียน', en: 'Writing')),
  _Skill('testing', SampleText(th: 'ทดสอบ', en: 'Testing')),
  _Skill('support', SampleText(th: 'ดูแลลูกค้า', en: 'Support')),
];

/// The skills as options, in the language of [context].
List<StratumDropdownOption<String>> _skillOptions(
  BuildContext context, {
  Set<String> disabled = const {},
}) => [
  for (final skill in _skills)
    StratumDropdownOption(
      value: skill.code,
      label: skill.name.of(context),
      disabled: disabled.contains(skill.code),
    ),
];

Preset<String> _sample(SampleText text) =>
    Preset(text.en, (context) => text.of(context));

final _placeholders = <Preset<String>>[
  _sample(_placeholderText),
  const Preset.none(),
];
final _labels = <Preset<String>>[_sample(_labelText), const Preset.none()];
// No none preset: with the label knob off, the field still needs a name.
final _semanticLabels = <Preset<String>>[_sample(_semanticText)];
final _helpers = <Preset<String>>[const Preset.none(), _sample(_helperText)];
final _errors = <Preset<String>>[const Preset.none(), _sample(_errorText)];
final _warnings = <Preset<String>>[const Preset.none(), _sample(_warningText)];
final _successes = <Preset<String>>[const Preset.none(), _sample(_successText)];
final _emptyLabels = <Preset<String>>[const Preset.none(), _sample(_emptyText)];
final _loadingLabels = <Preset<String>>[
  const Preset.none(),
  _sample(_loadingText),
];
final _countLabels = <Preset<String>>[const Preset.none(), _sample(_countText)];
final _removeLabels = <Preset<String>>[
  const Preset.none(),
  _sample(_removeText),
];
final _values = <Preset<Set<String>>>[
  const Preset.none(),
  Preset('Two skills', (_) => const {'design', 'code'}),
  Preset('Every skill', (_) => {for (final skill in _skills) skill.code}),
];

final _optionsPresets = <RequiredPreset<List<StratumDropdownOption<String>>>>[
  RequiredPreset('Skills', _skillOptions),
  RequiredPreset(
    'Some disabled',
    (context) => _skillOptions(context, disabled: const {'code', 'testing'}),
  ),
  RequiredPreset(
    'Many options',
    (context) => [
      for (var i = 1; i <= 200; i++)
        StratumDropdownOption(
          value: 'o$i',
          label: SampleText(th: 'ตัวเลือก $i', en: 'Option $i').of(context),
        ),
    ],
  ),
  RequiredPreset('No options', (context) => const []),
];

/// Keeps the set a tag dropdown shows, as an app does, and hands it to
/// [builder]; a changed [initial] replaces the set.
class _Picker extends StatefulWidget {
  const _Picker({required this.initial, required this.builder});

  final Set<String> initial;
  final Widget Function(
    BuildContext context,
    Set<String> value,
    ValueChanged<Set<String>> onChanged,
  )
  builder;

  @override
  State<_Picker> createState() => _PickerState();
}

class _PickerState extends State<_Picker> {
  late Set<String> _value = widget.initial;

  @override
  void didUpdateWidget(_Picker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initial != oldWidget.initial) _value = widget.initial;
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, _value, (next) => setState(() => _value = next));
}

const Set<String> _two = {'design', 'code'};
const Set<String> _every = {
  'design',
  'code',
  'research',
  'writing',
  'testing',
  'support',
};

/// A tag dropdown that starts at [value], with its own label.
Widget _field({
  Set<String> value = const {},
  List<StratumDropdownOption<String>> Function(BuildContext context)? options,
  bool loading = false,
  bool required = false,
  WidgetSize? size,
  StratumFieldStyle style = StratumFieldStyle.outline,
  bool disabled = false,
  bool helper = false,
  SampleText? error,
  SampleText? warning,
  SampleText? success,
  SampleText? label = _labelText,
  SampleText? semanticLabel,
  bool items = false,
  bool leftIcon = false,
  double? customWidth,
}) => _Picker(
  initial: value,
  builder: (context, current, onChanged) => StratumTagDropdown<String>(
    useRootNavigator: false,
    options: (options ?? _skillOptions)(context),
    value: current,
    onChanged: onChanged,
    loading: loading,
    isRequired: required,
    size: size,
    placeholder: _placeholderText.of(context),
    label: label?.of(context),
    semanticLabel: semanticLabel?.of(context),
    helperText: helper ? _helperText.of(context) : null,
    errorText: error?.of(context),
    warningText: warning?.of(context),
    successText: success?.of(context),
    leftItem: items || leftIcon
        ? StratumTextInputLeftItem.icon(
            icon: PhosphorIconsRegular.magnifyingGlass,
            semanticLabel: textInputIconLabel.of(context),
            onPressed: () {},
          )
        : null,
    rightItem: items
        ? StratumTextInputRightItem.button(
            label: textInputButtonText.of(context),
            onPressed: () {},
          )
        : null,
    style: style,
    disabled: disabled,
    customWidth: customWidth,
  ),
);

/// A fresh set of knobs: one per constructor param but the focus node and
/// the callback.
TagDropdownKnobsArgs<String> _knobs() => TagDropdownKnobsArgs<String>(
  options: requiredPresetKnob('options', _optionsPresets),
  value: presetKnob('value', _values),
  placeholder: presetKnob('placeholder', _placeholders),
  label: presetKnob('label', _labels),
  semanticLabel: presetKnob('semanticLabel', _semanticLabels),
  helperText: presetKnob('helperText', _helpers),
  errorText: presetKnob('errorText', _errors),
  warningText: presetKnob('warningText', _warnings),
  successText: presetKnob('successText', _successes),
  leftItem: presetKnob('leftItem', textInputLeftItemPresets),
  rightItem: presetKnob('rightItem', textInputRightItemPresets),
  shortcut: presetKnob('shortcut', tagDropdownShortcutPresets),
  emptyLabel: presetKnob('emptyLabel', _emptyLabels),
  loadingLabel: presetKnob('loadingLabel', _loadingLabels),
  pickedCountLabel: presetKnob('pickedCountLabel', _countLabels),
  removeLabel: presetKnob('removeLabel', _removeLabels),
  maxLines: requiredPresetKnob('maxLines', tagDropdownMaxLinesPresets),
  customWidth: presetKnob('customWidth', tagDropdownCustomWidthPresets),
  customHeight: presetKnob('customHeight', tagDropdownCustomHeightPresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
TagDropdownKnobsArgs<String> _fixedKnobs() =>
    TagDropdownKnobsArgs<String>.fixed(
      options: _optionsPresets.first,
      value: _values.first,
      placeholder: _placeholders.first,
      label: _labels.first,
      semanticLabel: _semanticLabels.first,
      helperText: _helpers.first,
      errorText: _errors.first,
      warningText: _warnings.first,
      successText: _successes.first,
      leftItem: textInputLeftItemPresets.first,
      rightItem: textInputRightItemPresets.first,
      shortcut: tagDropdownShortcutPresets.first,
      emptyLabel: _emptyLabels.first,
      loadingLabel: _loadingLabels.first,
      pickedCountLabel: _countLabels.first,
      removeLabel: _removeLabels.first,
      maxLines: tagDropdownMaxLinesPresets.first,
      customWidth: tagDropdownCustomWidthPresets.first,
      customHeight: tagDropdownCustomHeightPresets.first,
    );

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumTagDropdown<String> _frameChild(
  BuildContext context,
  TagDropdownKnobsArgs<String> args,
) => const StratumTagDropdown<String>(
  useRootNavigator: false,
  semanticLabel: 'Skills',
  options: [],
);

/// The tag dropdown at its defaults, the Accessibility scenarios' component.
Widget _area(BuildContext context) => _field(value: _two, helper: true);

final _contrastStates = [
  AccessibilityState(
    name: const SampleText(th: 'ข้อผิดพลาด', en: 'Error'),
    cue: const SampleText(
      th: 'สัญลักษณ์ ⚠ และข้อความใต้ช่อง',
      en: 'The ⚠ glyph and a message under the box',
    ),
    build: (context) => _field(error: _errorText),
  ),
  AccessibilityState(
    name: const SampleText(th: 'คำเตือน', en: 'Warning'),
    cue: const SampleText(
      th: 'สัญลักษณ์ ⚠ และข้อความใต้ช่อง',
      en: 'The ⚠ glyph and a message under the box',
    ),
    build: (context) => _field(warning: _warningText),
  ),
  AccessibilityState(
    name: const SampleText(th: 'สำเร็จ', en: 'Success'),
    cue: const SampleText(
      th: 'สัญลักษณ์ ✓ และข้อความใต้ช่อง',
      en: 'The ✓ glyph and a message under the box',
    ),
    build: (context) => _field(success: _successText),
  ),
  AccessibilityState(
    name: const SampleText(th: 'กำลังโหลด', en: 'Loading'),
    cue: const SampleText(
      th: 'วงหมุนที่ท้ายช่อง',
      en: 'The spinner at the end of the box',
    ),
    build: (context) => _field(loading: true),
  ),
  AccessibilityState(
    name: const SampleText(th: 'ปิดใช้งาน', en: 'Disabled'),
    cue: const SampleText(
      th: 'ช่องและแท็กจางลงและโฟกัสไม่เข้า',
      en: 'A dimmed box and tags that take no focus',
    ),
    build: (context) => _field(value: _two, disabled: true),
  ),
];

/// Both styles in every state, with items and sizes.
Widget _variantsGrid() => VariantsGrid(
  sections: [
    for (final style in StratumFieldStyle.values)
      VariantSection(
        title: style.name,
        cells: [
          VariantCell(
            caption: 'hint',
            child: _field(style: style, helper: true),
          ),
          VariantCell(
            caption: 'required',
            child: _field(style: style, required: true),
          ),
          VariantCell(
            caption: 'two tags',
            child: _field(style: style, value: _two),
          ),
          VariantCell(
            caption: 'six tags: the ones that do not fit count as +N',
            child: _field(style: style, value: _every),
          ),
          VariantCell(
            caption: 'hover and focus follow the pointer and Tab',
            child: _field(style: style, value: _two),
          ),
          VariantCell(
            caption: 'left and right items',
            child: _field(style: style, value: _two, items: true),
          ),
          VariantCell(
            caption: 'error',
            child: _field(style: style, error: _errorText),
          ),
          VariantCell(
            caption: 'warning',
            child: _field(style: style, warning: _warningText),
          ),
          VariantCell(
            caption: 'success',
            child: _field(style: style, success: _successText),
          ),
          VariantCell(
            caption: 'loading',
            child: _field(style: style, value: _two, loading: true),
          ),
          VariantCell(
            caption: 'disabled',
            child: _field(style: style, value: _two, disabled: true),
          ),
        ],
      ),
    VariantSection(
      title: 'size',
      cells: [
        for (final size in [
          WidgetSize.large,
          WidgetSize.medium,
          WidgetSize.small,
        ])
          VariantCell(
            caption: size.name,
            child: _field(size: size, value: _two),
          ),
        VariantCell(
          caption: 'width 240',
          child: _field(customWidth: 240, value: _every),
        ),
      ],
    ),
    VariantSection(
      title: 'list',
      cells: [
        VariantCell(
          caption: 'empty list: open it to see the no options row',
          child: _field(options: (context) => const []),
        ),
        VariantCell(
          caption: 'loading list: open it to see three loading rows',
          child: _field(loading: true),
        ),
      ],
    ),
  ],
);

const _assigneesScenario = 'Task: three assignees picked';
const _labelsScenario = 'Issue: labels not picked yet';
const _requiredScenario = 'Form: required field left empty';
const _searchScenario = 'Search: shaded field with a search icon';
const _loadingScenario = 'Settings: options still loading';
const _disabledScenario = 'Account: field the user may not change';
const _profileScenario = 'Profile: pick your skills';
const _filterScenario = 'Toolbar: filter by skill';

const _assigneesLabel = SampleText(th: 'ผู้รับผิดชอบ', en: 'Assignees');
const _labelsLabel = SampleText(th: 'ป้ายกำกับ', en: 'Labels');
const _requiredError = SampleText(
  th: 'เลือกอย่างน้อยหนึ่งอย่าง',
  en: 'Pick at least one',
);
const _formTitle = SampleText(th: 'รายละเอียด', en: 'Details');
const _formLine = SampleText(th: 'กรอกข้อมูลให้ครบ', en: 'Fill in the form');
const _profileTitle = SampleText(th: 'โปรไฟล์ของคุณ', en: 'Your profile');
const _profileLine = SampleText(
  th: 'เลือกทักษะที่คุณมี',
  en: 'Pick the skills you have',
);
const _filterTitle = SampleText(th: 'ผู้สมัคร', en: 'Candidates');
const _filterLine = SampleText(th: '42 คน', en: '42 people');

/// A scene: [title], a line of context, then [field] under it.
Widget _scene(
  BuildContext context, {
  required SampleText title,
  required SampleText line,
  required Widget field,
}) => ColumnLayout(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: context.theme.space.sm,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [Text(title.of(context)), Text(line.of(context)), field],
);

/// The Playground's field, drawn from [args] at [value].
StratumTagDropdown<String> _playgroundField(
  BuildContext context,
  TagDropdownKnobsArgs<String> args, {
  required Set<String> value,
  required ValueChanged<Set<String>> onChanged,
}) => StratumTagDropdown<String>(
  useRootNavigator: false,
  options: args.options.valueOf(context),
  value: value,
  onChanged: onChanged,
  placeholder: args.placeholder.build(context),
  label: args.label.build(context),
  semanticLabel: args.semanticLabel.build(context),
  helperText: args.helperText.build(context),
  errorText: args.errorText.build(context),
  warningText: args.warningText.build(context),
  successText: args.successText.build(context),
  isRequired: args.isRequired,
  leftItem: args.leftItem.build(context),
  rightItem: args.rightItem.build(context),
  shortcut: args.shortcut.build(context),
  autofocus: args.autofocus,
  emptyLabel: args.emptyLabel.build(context),
  menuStyle: args.menuStyle,
  loadingLabel: args.loadingLabel.build(context),
  pickedCountLabel: args.pickedCountLabel.build(context),
  removeLabel: args.removeLabel.build(context),
  maxLines: args.maxLines.valueOf(context),
  style: args.style,
  size: args.size,
  customWidth: args.customWidth.build(context),
  customHeight: args.customHeight.build(context),
  disabled: args.disabled,
  loading: args.loading,
);

/// The Playground's stage: a host that keeps the set the user picks until a
/// knob changes `value`, so the field works as an app's would, with the
/// callback report line under it; the shortcut presets sit in a scope below
/// that report, so the one a knob picks can run and draw its caps.
Widget _playgroundSetup(
  BuildContext context,
  Widget child,
  TagDropdownKnobsArgs<String> args,
) => playgroundSetup(
  context,
  Builder(
    builder: (context) => StratumShortcutScope(
      shortcuts: [
        for (final preset in tagDropdownShortcutPresets) ?preset.build(context),
      ],
      child: _Picker(
        initial: args.value.build(context) ?? const {},
        builder: (context, value, onChanged) {
          final reportChanged = reportValue<Set<String>>(context, 'onChanged');
          return _playgroundField(
            context,
            args,
            value: value,
            onChanged: (next) {
              onChanged(next);
              reportChanged(next);
            },
          );
        },
      ),
    ),
  ),
  args,
);

final $Playground = _Story<String>(
  args: _knobs(),
  setup: _playgroundSetup,
  builder: (context, args) => _playgroundField(
    context,
    args,
    value: args.value.build(context) ?? const {},
    onChanged: (_) {},
  ),
);

final $Variants = _Story<String>(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (_, _, _) => _variantsGrid(),
);

final $Accessibility = _Story<String>(
  scenarios: accessibilityScenarios(build: _area, states: _contrastStates),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

final $Example = _Story<String>(
  scenarios: exampleScenarios([
    ExampleScenario(
      name: _assigneesScenario,
      scene: (context) => _scene(
        context,
        title: _formTitle,
        line: _formLine,
        field: _field(
          label: _assigneesLabel,
          value: const {'design', 'code', 'research'},
        ),
      ),
    ),
    ExampleScenario(
      name: _labelsScenario,
      scene: (context) => _scene(
        context,
        title: _formTitle,
        line: _formLine,
        field: _field(label: _labelsLabel),
      ),
    ),
    ExampleScenario(
      name: _requiredScenario,
      scene: (context) => _scene(
        context,
        title: _formTitle,
        line: _formLine,
        field: _field(required: true, error: _requiredError),
      ),
    ),
    ExampleScenario(
      name: _searchScenario,
      scene: (context) => _scene(
        context,
        title: _formTitle,
        line: _formLine,
        field: _field(
          style: StratumFieldStyle.shaded,
          leftIcon: true,
          value: _two,
        ),
      ),
    ),
    ExampleScenario(
      name: _loadingScenario,
      scene: (context) => _scene(
        context,
        title: _formTitle,
        line: _formLine,
        field: _field(loading: true),
      ),
    ),
    ExampleScenario(
      name: _disabledScenario,
      scene: (context) => _scene(
        context,
        title: _formTitle,
        line: _formLine,
        field: _field(disabled: true, value: _two),
      ),
    ),
    ExampleScenario(
      name: _profileScenario,
      scene: (context) => _scene(
        context,
        title: _profileTitle,
        line: _profileLine,
        field: _field(value: _two, required: true, size: WidgetSize.large),
      ),
    ),
    ExampleScenario(
      name: _filterScenario,
      scene: (context) => _scene(
        context,
        title: _filterTitle,
        line: _filterLine,
        field: _field(
          label: null,
          semanticLabel: _semanticText,
          size: WidgetSize.small,
          style: StratumFieldStyle.shaded,
          value: _two,
        ),
      ),
    ),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
