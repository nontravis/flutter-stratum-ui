import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/dropdown/stratum_dropdown_option.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_content.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/form/dropdown/dropdown.dart';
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
import 'dropdown_knobs.dart';

part 'dropdown.stories.g.dart';
part 'dropdown.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumDropdown<String>(
  useRootNavigator: false,
  label: 'Country',
  placeholder: 'Select a country',
  options: const [
    StratumDropdownOption(value: 'de', label: 'Germany'),
    StratumDropdownOption(value: 'fr', label: 'France'),
  ],
  onChanged: (country) {},
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=55552-29934',
  ),
  usage: _$usage,
  dos: [
    'Write the label as a noun phrase naming the value, such as "Country", '
        'in sentence case.',
    'Write the placeholder as a prompt, such as "Select a country", never as '
        'a real option.',
    'Hold the value yourself and put the pick back in `value`; the field only '
        'shows it.',
    'Set `loading` while the options arrive and clear it when they do; the '
        'field holds no timer.',
  ],
  donts: [
    'Use it when the user types to filter the list; use a combobox.',
    'Use it when the items run actions rather than set a value; use a popup '
        'menu.',
    'Use it when the user picks several values; use a tag dropdown.',
  ],
  accessibility: [
    'A screen reader reads the field with its name and whether the list is '
        'open; a loading field reads its name, then "Loading". While its '
        'shortcut shows, the key names end the name.',
    'Tab reaches the field; Enter, Space, or Down Arrow opens the list on the '
        'picked row, Enter or Space picks and returns focus to the field, and '
        'Esc closes it with no change.',
    'The open list reads as a menu whose rows report checked; the picked row '
        'shows a radio dot as well as its color.',
    'An empty list shows one disabled "No options" row, and a loading list '
        'shows three loading rows read as one busy node.',
    'The clear button takes no Tab stop and has a hit box of at least 24 x 24 '
        'px around its drawn size.',
  ],
);

const meta = Meta(StratumDropdown.new, argsType: DropdownKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Dropdown',
  path: CatalogFolder.dropdown,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

const _labelText = SampleText(th: 'ประเทศ', en: 'Country');
const _placeholderText = SampleText(th: 'เลือกประเทศ', en: 'Select a country');
const _helperText = SampleText(
  th: 'ประเทศที่คุณอาศัยอยู่',
  en: 'Where you live',
);
const _errorText = SampleText(th: 'เลือกประเทศ', en: 'Choose a country');
const _warningText = SampleText(
  th: 'ประเทศนี้ส่งของช้ากว่าปกติ',
  en: 'Delivery is slower to this country',
);
const _successText = SampleText(
  th: 'จัดส่งไปประเทศนี้ได้',
  en: 'We deliver to this country',
);
const _semanticText = SampleText(th: 'ประเทศที่อยู่', en: 'Home country');
const _emptyText = SampleText(th: 'ยังไม่มีประเทศ', en: 'No countries yet');
const _loadingText = SampleText(th: 'กำลังโหลดประเทศ', en: 'Loading countries');
const _clearText = SampleText(th: 'ล้างค่า', en: 'Reset');

/// One country: its option value and its name in both toolbar languages.
class _Country {
  const _Country(this.code, this.name);

  final String code;
  final SampleText name;
}

const List<_Country> _countries = [
  _Country('de', SampleText(th: 'เยอรมนี', en: 'Germany')),
  _Country('fr', SampleText(th: 'ฝรั่งเศส', en: 'France')),
  _Country('it', SampleText(th: 'อิตาลี', en: 'Italy')),
  _Country('jp', SampleText(th: 'ญี่ปุ่น', en: 'Japan')),
  _Country('th', SampleText(th: 'ไทย', en: 'Thailand')),
  _Country('br', SampleText(th: 'บราซิล', en: 'Brazil')),
];

/// The countries as options, in the language of [context].
List<StratumDropdownOption<String>> _countryOptions(
  BuildContext context, {
  Set<String> disabled = const {},
  bool withIcon = false,
}) => [
  for (final country in _countries)
    StratumDropdownOption(
      value: country.code,
      label: country.name.of(context),
      icon: withIcon ? PhosphorIconsRegular.mapPin : null,
      disabled: disabled.contains(country.code),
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
final _clearLabels = <Preset<String>>[const Preset.none(), _sample(_clearText)];
final _values = <Preset<String>>[
  const Preset.none(),
  for (final country in _countries)
    Preset(country.name.en, (_) => country.code),
];
const _glyphLead = StratumIconContent.icon(PhosphorIconsRegular.mapPin);

final _optionsPresets = <RequiredPreset<List<StratumDropdownOption<String>>>>[
  RequiredPreset('Countries', _countryOptions),
  RequiredPreset(
    'With icons',
    (context) => _countryOptions(context, withIcon: true),
  ),
  RequiredPreset(
    'Some disabled',
    (context) => _countryOptions(context, disabled: const {'fr', 'jp'}),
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

/// Keeps the option a dropdown shows, as an app does, and hands it to
/// [builder]; a changed [initial] replaces the option.
class _Picker extends StatefulWidget {
  const _Picker({required this.initial, required this.builder});

  final String? initial;
  final Widget Function(
    BuildContext context,
    String? value,
    ValueChanged<String?> onChanged,
  )
  builder;

  @override
  State<_Picker> createState() => _PickerState();
}

class _PickerState extends State<_Picker> {
  late String? _value = widget.initial;

  @override
  void didUpdateWidget(_Picker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initial != oldWidget.initial) _value = widget.initial;
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, _value, (next) => setState(() => _value = next));
}

/// The shortcut the Variants show on a field.
final _findShortcut = StratumKeyboardShortcut(
  id: 'find',
  keys: const [StratumKey.primary(), StratumKey.character('K')],
  onInvoked: () {},
);

/// [child] under a scope that declares [_findShortcut] when [declared].
Widget _inFindScope(Widget child, {required bool declared}) => declared
    ? StratumShortcutScope(shortcuts: [_findShortcut], child: child)
    : child;

/// A dropdown that starts at [value], with its own label.
Widget _field({
  String? value,
  List<StratumDropdownOption<String>> Function(BuildContext context)? options,
  bool clear = false,
  StratumIconContent? lead,
  StratumIconStyle leadStyle = StratumIconStyle.ghost,
  bool keys = false,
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
  double? customWidth,
  double? customHeight,
}) => _inFindScope(
  declared: keys,
  _Picker(
    initial: value,
    builder: (context, current, onChanged) => StratumDropdown<String>(
      useRootNavigator: false,
      options: (options ?? _countryOptions)(context),
      value: current,
      onChanged: onChanged,
      isClearable: clear,
      lead: lead,
      leadStyle: leadStyle,
      shortcut: keys ? _findShortcut : null,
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
      style: style,
      disabled: disabled,
      customWidth: customWidth,
      customHeight: customHeight,
    ),
  ),
);

/// A fresh set of knobs: one per constructor param but the focus node and
/// the two callbacks.
DropdownKnobsArgs<String> _knobs() => DropdownKnobsArgs<String>(
  options: requiredPresetKnob('options', _optionsPresets),
  value: presetKnob('value', _values),
  placeholder: presetKnob('placeholder', _placeholders),
  label: presetKnob('label', _labels),
  semanticLabel: presetKnob('semanticLabel', _semanticLabels),
  helperText: presetKnob('helperText', _helpers),
  errorText: presetKnob('errorText', _errors),
  warningText: presetKnob('warningText', _warnings),
  successText: presetKnob('successText', _successes),
  lead: presetKnob('lead', dropdownLeadPresets),
  shortcut: presetKnob('shortcut', dropdownShortcutPresets),
  emptyLabel: presetKnob('emptyLabel', _emptyLabels),
  loadingLabel: presetKnob('loadingLabel', _loadingLabels),
  clearButtonLabel: presetKnob('clearButtonLabel', _clearLabels),
  customWidth: presetKnob('customWidth', dropdownCustomWidthPresets),
  customHeight: presetKnob('customHeight', dropdownCustomHeightPresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
DropdownKnobsArgs<String> _fixedKnobs() => DropdownKnobsArgs<String>.fixed(
  options: _optionsPresets.first,
  value: _values.first,
  placeholder: _placeholders.first,
  label: _labels.first,
  semanticLabel: _semanticLabels.first,
  helperText: _helpers.first,
  errorText: _errors.first,
  warningText: _warnings.first,
  successText: _successes.first,
  lead: dropdownLeadPresets.first,
  shortcut: dropdownShortcutPresets.first,
  emptyLabel: _emptyLabels.first,
  loadingLabel: _loadingLabels.first,
  clearButtonLabel: _clearLabels.first,
  customWidth: dropdownCustomWidthPresets.first,
  customHeight: dropdownCustomHeightPresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumDropdown<String> _frameChild(
  BuildContext context,
  DropdownKnobsArgs<String> args,
) => const StratumDropdown<String>(
  useRootNavigator: false,
  semanticLabel: 'Country',
  options: [],
);

/// The dropdown at its defaults, the Accessibility scenarios' component.
Widget _area(BuildContext context) =>
    _field(value: 'fr', helper: true, clear: true);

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
      th: 'ช่องจางลงและโฟกัสไม่เข้า',
      en: 'A dimmed box that takes no focus',
    ),
    build: (context) => _field(disabled: true),
  ),
];

/// Both styles in every state, with a lead, a clear button, and sizes.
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
            caption: 'hover and focus follow the pointer and Tab',
            child: _field(style: style),
          ),
          VariantCell(
            caption: 'filled with a glyph lead and a clear button',
            child: _field(
              style: style,
              value: 'de',
              lead: _glyphLead,
              clear: true,
            ),
          ),
          VariantCell(
            caption: 'emoji lead',
            child: _field(
              style: style,
              value: 'de',
              lead: const StratumIconContent.emoji('🌍'),
            ),
          ),
          VariantCell(
            caption: 'avatar lead',
            child: _field(
              style: style,
              value: 'de',
              lead: const StratumIconContent.circleAvatar(initials: 'JC'),
            ),
          ),
          for (final leadStyle in [
            StratumIconStyle.subtle,
            StratumIconStyle.filled,
          ])
            VariantCell(
              caption: '${leadStyle.name} glyph lead',
              child: _field(
                style: style,
                value: 'de',
                lead: _glyphLead,
                leadStyle: leadStyle,
              ),
            ),
          VariantCell(
            caption: 'shortcut hint',
            child: _field(style: style, keys: true),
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
            child: _field(style: style, loading: true),
          ),
          VariantCell(
            caption: 'disabled',
            child: _field(style: style, disabled: true),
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
            child: _field(size: size, value: 'it', clear: true),
          ),
        VariantCell(caption: 'width 200', child: _field(customWidth: 200)),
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

const _hintScenario = 'Form: country with a hint';
const _categoryScenario = 'Booking: picked category';
const _sortScenario = 'Listing: sort order the user may clear';
const _requiredScenario = 'Registration: required field left empty';
const _loadingScenario = 'Settings: options still loading';
const _disabledScenario = 'Account: field the user may not change';
const _signupScenario = 'Sign-up: home country';
const _checkoutScenario = 'Checkout: delivery country';
const _filterScenario = 'Toolbar: filter by country';

const _categoryLabel = SampleText(
  th: 'ประเภทการเดินทาง',
  en: 'Travel category',
);
const _sortLabel = SampleText(th: 'เรียงตาม', en: 'Sort order');
const _workLabel = SampleText(th: 'ประเภทงาน', en: 'Work type');
const _workError = SampleText(th: 'เลือกหนึ่งตัวเลือก', en: 'Choose an option');
const _formTitle = SampleText(th: 'รายละเอียด', en: 'Details');
const _formLine = SampleText(th: 'กรอกข้อมูลให้ครบ', en: 'Fill in the form');

/// Plain options named by [names], in the language of [context].
List<StratumDropdownOption<String>> Function(BuildContext context) _named(
  List<SampleText> names,
) =>
    (context) => [
      for (final (index, name) in names.indexed)
        StratumDropdownOption(value: 'n$index', label: name.of(context)),
    ];

const _categories = [
  SampleText(th: 'เที่ยวบิน', en: 'Flights'),
  SampleText(th: 'โรงแรม', en: 'Hotels'),
  SampleText(th: 'รถไฟ', en: 'Trains'),
];
const _sorts = [
  SampleText(th: 'ราคา: ต่ำไปสูง', en: 'Price: low to high'),
  SampleText(th: 'ราคา: สูงไปต่ำ', en: 'Price: high to low'),
  SampleText(th: 'ใหม่ที่สุด', en: 'Newest first'),
];
const _workTypes = [
  SampleText(th: 'งานประจำ', en: 'Full time'),
  SampleText(th: 'งานพาร์ทไทม์', en: 'Part time'),
];

const _signupTitle = SampleText(th: 'สร้างบัญชี', en: 'Create an account');
const _signupLine = SampleText(
  th: 'บอกเราว่าคุณอาศัยอยู่ที่ไหน',
  en: 'Tell us where you live',
);
const _checkoutTitle = SampleText(th: 'ที่อยู่จัดส่ง', en: 'Shipping address');
const _checkoutLine = SampleText(
  th: 'เราจัดส่งไปทุกประเทศในรายการ',
  en: 'We ship to every country in the list',
);
const _checkoutLabel = SampleText(th: 'ประเทศจัดส่ง', en: 'Shipping country');
const _bookingTitle = SampleText(th: 'จองการเดินทาง', en: 'Book a trip');
const _bookingLine = SampleText(
  th: 'เลือกประเภทการเดินทางที่ต้องการ',
  en: 'Pick the kind of trip you want',
);
const _listingTitle = SampleText(th: 'รายการสินค้า', en: 'Product listing');
const _listingLine = SampleText(
  th: 'เลือกลำดับการเรียง หรือล้างค่าเพื่อกลับไปลำดับเดิม',
  en: 'Pick a sort order, or clear it to restore the default',
);
const _registrationTitle = SampleText(th: 'สมัครสมาชิก', en: 'Register');
const _registrationLine = SampleText(
  th: 'ต้องเลือกประเภทงานก่อนส่งแบบฟอร์ม',
  en: 'Choose a work type before you submit',
);
const _settingsTitle = SampleText(th: 'การตั้งค่า', en: 'Settings');
const _settingsLine = SampleText(
  th: 'กำลังโหลดตัวเลือกของช่องนี้',
  en: 'The options for this field are still loading',
);
const _accountTitle = SampleText(th: 'บัญชีของฉัน', en: 'My account');
const _accountLine = SampleText(
  th: 'ช่องนี้แก้ไขไม่ได้',
  en: 'This field cannot be changed',
);
const _filterTitle = SampleText(th: 'แถบเครื่องมือ', en: 'Toolbar');
const _filterLine = SampleText(
  th: 'กรองรายการตามประเทศ',
  en: 'Filter the list by country',
);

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
StratumDropdown<String> _playgroundField(
  BuildContext context,
  DropdownKnobsArgs<String> args, {
  required String? value,
  required ValueChanged<String?> onChanged,
  required VoidCallback onCleared,
}) => StratumDropdown<String>(
  useRootNavigator: false,
  options: args.options.valueOf(context),
  value: value,
  onChanged: onChanged,
  onCleared: onCleared,
  placeholder: args.placeholder.build(context),
  label: args.label.build(context),
  semanticLabel: args.semanticLabel.build(context),
  helperText: args.helperText.build(context),
  errorText: args.errorText.build(context),
  warningText: args.warningText.build(context),
  successText: args.successText.build(context),
  isRequired: args.isRequired,
  lead: args.lead.build(context),
  leadStyle: args.leadStyle,
  shortcut: args.shortcut.build(context),
  autofocus: args.autofocus,
  emptyLabel: args.emptyLabel.build(context),
  menuStyle: args.menuStyle,
  loadingLabel: args.loadingLabel.build(context),
  clearButtonLabel: args.clearButtonLabel.build(context),
  isClearable: args.isClearable,
  style: args.style,
  size: args.size,
  customWidth: args.customWidth.build(context),
  customHeight: args.customHeight.build(context),
  disabled: args.disabled,
  loading: args.loading,
);

/// The Playground's stage: a host that keeps the option the user picks until
/// a knob changes `value`, so the field works as an app's would, with the
/// callback report line under it; the shortcut presets sit in a scope below
/// that report, so the one a knob picks can run and draw its caps.
Widget _playgroundSetup(
  BuildContext context,
  Widget child,
  DropdownKnobsArgs<String> args,
) => playgroundSetup(
  context,
  Builder(
    builder: (context) => StratumShortcutScope(
      shortcuts: [
        for (final preset in dropdownShortcutPresets) ?preset.build(context),
      ],
      child: _Picker(
        initial: args.value.build(context),
        builder: (context, value, onChanged) {
          final reportChanged = reportValue<String?>(context, 'onChanged');
          final reportCleared = reportCallback(context, 'onCleared');
          return _playgroundField(
            context,
            args,
            value: value,
            onChanged: (next) {
              onChanged(next);
              reportChanged(next);
            },
            onCleared: reportCleared,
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
    value: args.value.build(context),
    onChanged: (_) {},
    onCleared: () {},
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
      name: _hintScenario,
      scene: (context) => _scene(
        context,
        title: _formTitle,
        line: _formLine,
        field: _field(helper: true),
      ),
    ),
    ExampleScenario(
      name: _categoryScenario,
      scene: (context) => _scene(
        context,
        title: _bookingTitle,
        line: _bookingLine,
        field: _field(
          label: _categoryLabel,
          options: _named(_categories),
          value: 'n1',
          lead: _glyphLead,
          size: WidgetSize.large,
        ),
      ),
    ),
    ExampleScenario(
      name: _sortScenario,
      scene: (context) => _scene(
        context,
        title: _listingTitle,
        line: _listingLine,
        field: _field(
          label: _sortLabel,
          options: _named(_sorts),
          value: 'n0',
          clear: true,
          size: WidgetSize.medium,
        ),
      ),
    ),
    ExampleScenario(
      name: _requiredScenario,
      scene: (context) => _scene(
        context,
        title: _registrationTitle,
        line: _registrationLine,
        field: _field(
          label: _workLabel,
          options: _named(_workTypes),
          required: true,
          error: _workError,
        ),
      ),
    ),
    ExampleScenario(
      name: _loadingScenario,
      scene: (context) => _scene(
        context,
        title: _settingsTitle,
        line: _settingsLine,
        field: _field(loading: true),
      ),
    ),
    ExampleScenario(
      name: _disabledScenario,
      scene: (context) => _scene(
        context,
        title: _accountTitle,
        line: _accountLine,
        field: _field(disabled: true),
      ),
    ),
    ExampleScenario(
      name: _signupScenario,
      scene: (context) => _scene(
        context,
        title: _signupTitle,
        line: _signupLine,
        field: _field(lead: _glyphLead, required: true, size: WidgetSize.large),
      ),
    ),
    ExampleScenario(
      name: _checkoutScenario,
      scene: (context) => _scene(
        context,
        title: _checkoutTitle,
        line: _checkoutLine,
        field: _field(
          label: _checkoutLabel,
          style: StratumFieldStyle.shaded,
          size: WidgetSize.medium,
          error: _errorText,
        ),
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
          value: 'th',
          clear: true,
        ),
      ),
    ),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
