import 'dart:async';

import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_content.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/select_tooltip/stratum_select_tooltip_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/form/combobox/combobox.dart';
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
import 'combobox_knobs.dart';
import 'select_tooltip_editor_knobs.dart';

part 'combobox.stories.g.dart';
part 'combobox.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumCombobox<String>(
  useRootNavigator: false,
  label: 'City',
  placeholder: 'Search cities',
  optionsBuilder: (query) =>
      const ['Bangkok', 'Berlin', 'Bern'].where((city) => city.contains(query)),
  onSelected: (city) {},
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=924-17802',
  ),
  usage: _$usage,
  dos: [
    'Write the placeholder as the expected input, such as "Search cities", '
        'never the label.',
    'Write the error text so it names what went wrong, such as "Choose a '
        'city from the list".',
    'Check text the list lacks yourself and report the result through the '
        'status message; the field keeps it and picks nothing.',
  ],
  donts: [
    'Use it when the list is short and the user only picks one value; use a '
        'dropdown.',
    'Use it when picked values must stay visible as removable tags.',
    'Use it when no predefined options exist; use a text field.',
  ],
  accessibility: [
    'A screen reader reads a text field with its label and text, and whether '
        'the list is open; the helper text or status message is its hint.',
    'A screen reader hears the number of matching options when the list '
        'changes, "no results" when none match, and that options are loading.',
    'Tab reaches the field and the arrow button takes none; Down Arrow opens '
        'the list, Up and Down Arrow move the highlighted row while focus '
        'stays in the field, Enter picks it, and Esc closes it and keeps the '
        'text.',
    'The picked row shows a check mark and reads as selected; the '
        'highlighted row draws a ring beside its fill.',
    'The small clear button has a hit box of at least 24 x 24 px around its '
        'drawn size.',
  ],
);

const meta = Meta(StratumCombobox.new, argsType: ComboboxKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Combobox',
  path: CatalogSection.form.label,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

const _labelText = SampleText(th: 'เมือง', en: 'City');
const _placeholderText = SampleText(th: 'ค้นหาเมือง', en: 'Search cities');
const _helperText = SampleText(
  th: 'พิมพ์ชื่อเมืองหรือเปิดรายการ',
  en: 'Type a city or open the list',
);
const _errorText = SampleText(
  th: 'เลือกเมืองจากรายการ',
  en: 'Choose a city from the list',
);
const _warningText = SampleText(
  th: 'เมืองนี้ยังไม่มีเที่ยวบินทุกวัน',
  en: 'This city has no daily flights',
);
const _successText = SampleText(
  th: 'มีเที่ยวบินไปเมืองนี้',
  en: 'Flights go to this city',
);

const _countries = [
  SampleText(th: 'เยอรมนี', en: 'Germany'),
  SampleText(th: 'สวิตเซอร์แลนด์', en: 'Switzerland'),
  SampleText(th: 'ฝรั่งเศส', en: 'France'),
  SampleText(th: 'ญี่ปุ่น', en: 'Japan'),
  SampleText(th: 'ไทย', en: 'Thailand'),
];

const _cities = [
  SampleText(th: 'กรุงเทพมหานคร', en: 'Bangkok'),
  SampleText(th: 'เบอร์ลิน', en: 'Berlin'),
  SampleText(th: 'เบิร์น', en: 'Bern'),
  SampleText(th: 'โบโกตา', en: 'Bogota'),
  SampleText(th: 'บอสตัน', en: 'Boston'),
  SampleText(th: 'เชียงใหม่', en: 'Chiang Mai'),
  SampleText(th: 'ชิคาโก', en: 'Chicago'),
];

Preset<String> _sample(SampleText text) =>
    Preset(text.en, (context) => text.of(context));

final _placeholders = <Preset<String>>[
  _sample(_placeholderText),
  const Preset.none(),
];
final _labels = <Preset<String>>[_sample(_labelText), const Preset.none()];
final _helpers = <Preset<String>>[const Preset.none(), _sample(_helperText)];
final _errors = <Preset<String>>[const Preset.none(), _sample(_errorText)];
final _warnings = <Preset<String>>[const Preset.none(), _sample(_warningText)];
final _successes = <Preset<String>>[const Preset.none(), _sample(_successText)];
final _values = <Preset<String>>[
  const Preset.none(),
  for (final city in _cities) _sample(city),
];

/// The cities whose name holds the typed text, in the language of [context].
ComboboxOptions _fromList(BuildContext context) =>
    (query) => [
      for (final city in _cities)
        if (city.of(context).toLowerCase().contains(query.toLowerCase()))
          city.of(context),
    ];

/// The countries whose name holds the typed text, in the language of
/// [context].
ComboboxOptions _fromCountries(BuildContext context) =>
    (query) => [
      for (final country in _countries)
        if (country.of(context).toLowerCase().contains(query.toLowerCase()))
          country.of(context),
    ];

/// Every city, whatever the typed text, so the arrow always has a list.
ComboboxOptions _everyCity(BuildContext context) =>
    (query) => [for (final city in _cities) city.of(context)];

/// The cities whose name holds the typed text, a second after the user types.
ComboboxOptions _slowly(BuildContext context) {
  final matching = _fromList(context);
  return (query) => Future.delayed(
    const Duration(seconds: 1),
    () => matching(query) as Iterable<String>,
  );
}

/// No city at all, so every typed text shows the no-results row.
Iterable<String> _noOptions(String query) => const [];

final _optionsPresets = <RequiredPreset<ComboboxOptions>>[
  RequiredPreset('Cities', _fromList),
  RequiredPreset('Every city', _everyCity),
  RequiredPreset('Cities after 1 s', _slowly),
  RequiredPreset('No options', (context) => _noOptions),
];

/// Keeps the city a combobox shows, as an app does, and hands it to
/// [builder]; a changed [initial] replaces the city.
class _Picker extends StatefulWidget {
  const _Picker({required this.initial, required this.builder});

  final String? initial;
  final Widget Function(
    BuildContext context,
    String? value,
    ValueChanged<String> onSelected,
    VoidCallback onCleared,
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
  Widget build(BuildContext context) => widget.builder(
    context,
    _value,
    (next) => setState(() => _value = next),
    () => setState(() => _value = null),
  );
}

/// The two-letter code of each country in [_countries], in the same order.
const _countryCodes = ['DE', 'CH', 'FR', 'JP', 'TH'];

/// The avatar lead of the country named [pick], or null when none is picked.
StratumIconContent? _countryLead(BuildContext context, String? pick) {
  final index = [for (final c in _countries) c.of(context)].indexOf(pick ?? '');
  if (index < 0) return null;
  return StratumIconContent.squareAvatar(initials: _countryCodes[index]);
}

const _glyphLead = StratumIconContent.icon(PhosphorIconsRegular.mapPin);

/// A combobox that shows [value], or starts at [initial] and keeps the pick,
/// with its own label.
Widget _field({
  SampleText? value,
  SampleText? initial,
  ComboboxOptions Function(BuildContext context)? options,
  bool clear = false,
  StratumIconContent? lead,
  StratumIconContent? Function(BuildContext context, String? pick)? leadOf,
  StratumIconStyle leadStyle = StratumIconStyle.ghost,
  WidgetSize? size,
  StratumFieldStyle style = StratumFieldStyle.outline,
  bool disabled = false,
  bool helper = false,
  SampleText? error,
  SampleText? warning,
  SampleText? success,
  SampleText? label = _labelText,
  double? customWidth,
  double? customHeight,
}) => Builder(
  builder: (context) => _Picker(
    initial: initial?.of(context),
    builder: (context, current, onSelected, onCleared) =>
        StratumCombobox<String>(
          useRootNavigator: false,
          optionsBuilder: (options ?? _everyCity)(context),
          value: value?.of(context) ?? current,
          onSelected: onSelected,
          onCleared: clear ? onCleared : null,
          lead: leadOf?.call(context, current) ?? lead,
          leadStyle: leadStyle,
          size: size,
          placeholder: _placeholderText.of(context),
          label: label?.of(context),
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

/// A fresh set of knobs: one per constructor param but the display function
/// and the three callbacks, then the `clearable` helper.
ComboboxKnobsArgs<String> _knobs() => ComboboxKnobsArgs<String>(
  optionsBuilder: requiredPresetKnob('optionsBuilder', _optionsPresets),
  value: presetKnob('value', _values),
  lead: presetKnob('lead', comboboxLeadPresets),
  placeholder: presetKnob('placeholder', _placeholders),
  label: presetKnob('label', _labels),
  helperText: presetKnob('helperText', _helpers),
  errorText: presetKnob('errorText', _errors),
  warningText: presetKnob('warningText', _warnings),
  successText: presetKnob('successText', _successes),
  selectionActionsBuilder: presetKnob(
    'selectionActionsBuilder',
    selectionActionsBuilderPresets,
  ),
  contextMenuBuilder: presetKnob(
    'contextMenuBuilder',
    contextMenuBuilderPresets,
  ),
  customWidth: presetKnob('customWidth', comboboxCustomWidthPresets),
  customHeight: presetKnob('customHeight', comboboxCustomHeightPresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
ComboboxKnobsArgs<String> _fixedKnobs() => ComboboxKnobsArgs<String>.fixed(
  optionsBuilder: _optionsPresets.first,
  value: _values.first,
  lead: comboboxLeadPresets.first,
  placeholder: _placeholders.first,
  label: _labels.first,
  helperText: _helpers.first,
  errorText: _errors.first,
  warningText: _warnings.first,
  successText: _successes.first,
  selectionActionsBuilder: selectionActionsBuilderPresets.first,
  contextMenuBuilder: contextMenuBuilderPresets.first,
  customWidth: comboboxCustomWidthPresets.first,
  customHeight: comboboxCustomHeightPresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumCombobox<String> _frameChild(
  BuildContext context,
  ComboboxKnobsArgs<String> args,
) => StratumCombobox<String>(
  useRootNavigator: false,
  optionsBuilder: _noOptions,
);

/// The combobox at its defaults, the Accessibility scenarios' component.
Widget _area(BuildContext context) => _field(helper: true, clear: true);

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
            caption: 'hover and focus follow the pointer and Tab',
            child: _field(style: style),
          ),
          VariantCell(
            caption: 'filled with a glyph lead and a clear button',
            child: _field(
              style: style,
              value: const SampleText(th: 'เบอร์ลิน', en: 'Berlin'),
              lead: _glyphLead,
              clear: true,
            ),
          ),
          VariantCell(
            caption: 'emoji lead',
            child: _field(
              style: style,
              lead: const StratumIconContent.emoji('🌍'),
            ),
          ),
          VariantCell(
            caption: 'country code lead',
            child: _field(
              style: style,
              lead: const StratumIconContent.squareAvatar(initials: 'DE'),
            ),
          ),
          VariantCell(
            caption: 'circle avatar lead',
            child: _field(
              style: style,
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
                lead: _glyphLead,
                leadStyle: leadStyle,
              ),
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
            caption: 'disabled',
            child: _field(style: style, disabled: true),
          ),
          VariantCell(
            caption: 'disabled with a lead',
            child: _field(style: style, lead: _glyphLead, disabled: true),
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
            child: _field(size: size, clear: true),
          ),
        VariantCell(caption: 'width 200', child: _field(customWidth: 200)),
      ],
    ),
  ],
);

const _flightScenario = 'Travel: where are you flying to';
const _checkoutScenario = 'Checkout: shipping city';
const _countryScenario = 'Sign-up: pick your country';
const _filterScenario = 'Toolbar: filter by city';

const _flightTitle = SampleText(th: 'จองเที่ยวบิน', en: 'Book a flight');
const _flightLine = SampleText(
  th: 'เลือกเมืองปลายทางของคุณ',
  en: 'Pick your destination',
);
const _flightLabel = SampleText(th: 'ปลายทาง', en: 'Destination');
const _checkoutTitle = SampleText(th: 'ที่อยู่จัดส่ง', en: 'Shipping address');
const _checkoutLine = SampleText(
  th: 'เราจัดส่งทุกเมืองที่อยู่ในรายการ',
  en: 'We ship to every city in the list',
);
const _checkoutLabel = SampleText(th: 'เมืองจัดส่ง', en: 'Shipping city');
const _countryTitle = SampleText(th: 'สร้างบัญชี', en: 'Create your account');
const _countryLine = SampleText(
  th: 'เลือกประเทศที่คุณอาศัยอยู่',
  en: 'Choose where you live',
);
const _countryLabel = SampleText(th: 'กรอกประเทศ', en: 'Enter country');
const _filterTitle = SampleText(th: 'รายการสั่งซื้อ', en: 'Orders');
const _filterLine = SampleText(th: '128 รายการ', en: '128 orders');

/// A scene: [title], a line of [context], then [field] under it.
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
StratumCombobox<String> _playgroundField(
  BuildContext context,
  ComboboxKnobsArgs<String> args, {
  required String? value,
  required ValueChanged<String> onSelected,
  required VoidCallback onCleared,
}) => StratumCombobox<String>(
  useRootNavigator: false,
  optionsBuilder: args.optionsBuilder.valueOf(context),
  value: value,
  onSelected: onSelected,
  onChanged: reportValue<String>(context, 'onChanged'),
  onCleared: args.clearable ? onCleared : null,
  lead: args.lead.build(context),
  leadStyle: args.leadStyle,
  placeholder: args.placeholder.build(context),
  label: args.label.build(context),
  helperText: args.helperText.build(context),
  errorText: args.errorText.build(context),
  warningText: args.warningText.build(context),
  successText: args.successText.build(context),
  selectionActionsBuilder: args.selectionActionsBuilder.build(context),
  contextMenuBuilder: args.contextMenuBuilder.build(context),
  menuStyle: args.menuStyle,
  style: args.style,
  size: args.size,
  customWidth: args.customWidth.build(context),
  customHeight: args.customHeight.build(context),
  disabled: args.disabled,
);

/// The Playground's stage: a host that keeps the city the user picks until a
/// knob changes `value`, so the field works as an app's would, with the
/// callback report line under it.
Widget _playgroundSetup(
  BuildContext context,
  Widget child,
  ComboboxKnobsArgs<String> args,
) => playgroundSetup(
  context,
  _Picker(
    initial: args.value.build(context),
    builder: (context, value, onSelected, onCleared) {
      final reportSelected = reportValue<String>(context, 'onSelected');
      final reportCleared = reportCallback(context, 'onCleared');
      return _playgroundField(
        context,
        args,
        value: value,
        onSelected: (next) {
          onSelected(next);
          reportSelected(next);
        },
        onCleared: () {
          onCleared();
          reportCleared();
        },
      );
    },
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
    onSelected: (_) {},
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
      name: _flightScenario,
      scene: (context) => _scene(
        context,
        title: _flightTitle,
        line: _flightLine,
        field: _field(
          label: _flightLabel,
          options: _everyCity,
          lead: _glyphLead,
          clear: true,
          size: WidgetSize.large,
        ),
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
          options: _fromList,
          style: StratumFieldStyle.shaded,
          size: WidgetSize.medium,
          error: _errorText,
        ),
      ),
    ),
    ExampleScenario(
      name: _countryScenario,
      scene: (context) => _scene(
        context,
        title: _countryTitle,
        line: _countryLine,
        field: _field(
          label: _countryLabel,
          options: _fromCountries,
          initial: _countries.first,
          leadOf: _countryLead,
          clear: true,
          size: WidgetSize.large,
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
          options: _everyCity,
          size: WidgetSize.small,
          clear: true,
        ),
      ),
    ),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
