import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/dropdown/stratum_dropdown_option.dart';
import 'package:flutter_stratum_ui/src/components/common/model/dropdown/stratum_text_dropdown_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_content.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/form/dropdown/text_dropdown.dart';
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
import 'text_dropdown_knobs.dart';

part 'text_dropdown.stories.g.dart';
part 'text_dropdown.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumTextDropdown<String>(
  useRootNavigator: false,
  semanticLabel: 'Sort by',
  placeholder: 'Sort by',
  options: const [
    StratumDropdownOption(value: 'new', label: 'Newest first'),
    StratumDropdownOption(value: 'old', label: 'Oldest first'),
  ],
  onChanged: (sort) {},
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ?node-id=55555-31068',
  ),
  usage: _$usage,
  dos: [
    'Name what the list sets in `semanticLabel`, such as "Sort by"; a screen '
        'reader reads it with the state of the list.',
    'Hold the value yourself and put the pick back in `value`; the trigger '
        'only shows it.',
    'Show the current choice as the trigger text, never a generic "Select" '
        'once a value is picked.',
    'Declare a shown shortcut in a scope above the trigger; the trigger '
        'binds no key and a tap opens the list.',
  ],
  donts: [
    'Use it for a form field that validates; use a dropdown.',
    'Use it when only an icon fits; use an icon dropdown.',
    'Use it when the items run actions rather than set a value; use a popup '
        'menu.',
  ],
  accessibility: [
    'A screen reader reads the trigger as a button with its name and '
        'whether the list is open; while its shortcut shows, the key names '
        'end the name after a comma.',
    'Tab reaches the trigger; Enter, Space, or Down Arrow opens the list on '
        'the picked row, Enter or Space picks and returns focus to the '
        'trigger, and Esc closes it with no change.',
    'The open list reads as a menu whose rows report checked; the picked '
        'row shows a radio dot as well as its color, and the trigger takes '
        'its expanded fill while the list is open.',
    'A 32 px trigger takes a tap area of 24, 44, or 48 px by platform '
        'around its drawn size.',
    'An empty list shows one disabled "No options" row.',
  ],
);

const meta = Meta(StratumTextDropdown.new, argsType: TextDropdownKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Text dropdown',
  path: CatalogFolder.dropdown,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

const _placeholderText = SampleText(th: 'เรียงตาม', en: 'Sort by');
const _filterPlaceholder = SampleText(th: 'กรองผลลัพธ์', en: 'Filter results');
const _emptyText = SampleText(
  th: 'ยังไม่มีตัวเลือก',
  en: 'Nothing to pick yet',
);
const _semanticText = SampleText(th: 'เรียงตาม', en: 'Sort by');

/// One sort order: its option value and its name in both toolbar languages.
class _Sort {
  const _Sort(this.code, this.name);

  final String code;
  final SampleText name;
}

const List<_Sort> _sorts = [
  _Sort('new', SampleText(th: 'ใหม่ที่สุดก่อน', en: 'Newest first')),
  _Sort('old', SampleText(th: 'เก่าที่สุดก่อน', en: 'Oldest first')),
  _Sort('az', SampleText(th: 'ชื่อ ก ถึง ฮ', en: 'Name A to Z')),
  _Sort('za', SampleText(th: 'ชื่อ ฮ ถึง ก', en: 'Name Z to A')),
];

/// The sort orders as options, in the language of [context].
List<StratumDropdownOption<String>> _sortOptions(
  BuildContext context, {
  Set<String> disabled = const {},
  bool withIcon = false,
}) => [
  for (final sort in _sorts)
    StratumDropdownOption(
      value: sort.code,
      label: sort.name.of(context),
      icon: withIcon ? PhosphorIconsRegular.sortAscending : null,
      disabled: disabled.contains(sort.code),
    ),
];

Preset<String> _sample(SampleText text) =>
    Preset(text.en, (context) => text.of(context));

final _placeholders = <Preset<String>>[
  _sample(_placeholderText),
  const Preset.none(),
];
final _emptyLabels = <Preset<String>>[const Preset.none(), _sample(_emptyText)];
final _values = <Preset<String>>[
  const Preset.none(),
  for (final sort in _sorts) Preset(sort.name.en, (_) => sort.code),
];
final _badgeCounts = <Preset<int>>[
  const Preset.none(),
  Preset('3', (context) => 3),
  Preset('24', (context) => 24),
];

final _optionsPresets = <RequiredPreset<List<StratumDropdownOption<String>>>>[
  RequiredPreset('Sort orders', _sortOptions),
  RequiredPreset(
    'With icons',
    (context) => _sortOptions(context, withIcon: true),
  ),
  RequiredPreset(
    'Some disabled',
    (context) => _sortOptions(context, disabled: const {'old', 'za'}),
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
    ValueChanged<String> onChanged,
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

/// The shortcut the scenes and the variants show on a trigger.
final _findShortcut = StratumKeyboardShortcut(
  id: 'find',
  keys: const [StratumKey.primary(), StratumKey.character('K')],
  onInvoked: () {},
);

/// [child] under a scope that declares [_findShortcut] when [declared].
Widget _inFindScope(Widget child, {required bool declared}) => declared
    ? StratumShortcutScope(shortcuts: [_findShortcut], child: child)
    : child;

const _glyphLead = StratumIconContent.icon(PhosphorIconsRegular.sortAscending);

/// A text dropdown that starts at [value].
Widget _trigger({
  String? value = 'new',
  List<StratumDropdownOption<String>> Function(BuildContext context)? options,
  StratumIconContent? lead,
  StratumIconStyle leadStyle = StratumIconStyle.ghost,
  int? badgeCount,
  bool keys = false,
  WidgetSize? size,
  StratumTextDropdownStyle style = StratumTextDropdownStyle.ghost,
  bool disabled = false,
  SampleText? placeholder,
}) => _inFindScope(
  declared: keys,
  _Picker(
    initial: value,
    builder: (context, current, onChanged) => StratumTextDropdown<String>(
      useRootNavigator: false,
      semanticLabel: _semanticText.of(context),
      options: (options ?? _sortOptions)(context),
      value: current,
      onChanged: onChanged,
      placeholder: (placeholder ?? _placeholderText).of(context),
      lead: lead,
      leadStyle: leadStyle,
      badgeCount: badgeCount,
      shortcut: keys ? _findShortcut : null,
      size: size,
      style: style,
      disabled: disabled,
    ),
  ),
);

/// A fresh set of knobs: one per constructor param but the focus node and
/// the callback.
TextDropdownKnobsArgs<String> _knobs() => TextDropdownKnobsArgs<String>(
  options: requiredPresetKnob('options', _optionsPresets),
  value: presetKnob('value', _values),
  placeholder: presetKnob('placeholder', _placeholders),
  lead: presetKnob('lead', textDropdownLeadPresets),
  badgeCount: presetKnob('badgeCount', _badgeCounts),
  shortcut: presetKnob('shortcut', textDropdownShortcutPresets),
  emptyLabel: presetKnob('emptyLabel', _emptyLabels),
  customWidth: presetKnob('customWidth', textDropdownCustomWidthPresets),
  customHeight: presetKnob('customHeight', textDropdownCustomHeightPresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
TextDropdownKnobsArgs<String> _fixedKnobs() =>
    TextDropdownKnobsArgs<String>.fixed(
      options: _optionsPresets.first,
      value: _values.first,
      placeholder: _placeholders.first,
      lead: textDropdownLeadPresets.first,
      badgeCount: _badgeCounts.first,
      shortcut: textDropdownShortcutPresets.first,
      emptyLabel: _emptyLabels.first,
      customWidth: textDropdownCustomWidthPresets.first,
      customHeight: textDropdownCustomHeightPresets.first,
    );

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumTextDropdown<String> _frameChild(
  BuildContext context,
  TextDropdownKnobsArgs<String> args,
) => const StratumTextDropdown<String>(
  useRootNavigator: false,
  semanticLabel: 'Sort by',
  options: [],
);

/// The trigger at its defaults, the Accessibility scenarios' component.
Widget _area(BuildContext context) => _trigger(badgeCount: 3);

final _contrastStates = [
  AccessibilityState(
    name: const SampleText(th: 'เปิดรายการ', en: 'Open list'),
    cue: const SampleText(
      th: 'รายการเปิดข้างปุ่มและแถวที่เลือกมีจุดวงกลม',
      en: 'The list opens beside the trigger and the picked row has a dot',
    ),
    build: (context) => _trigger(),
  ),
  AccessibilityState(
    name: const SampleText(th: 'ปิดใช้งาน', en: 'Disabled'),
    cue: const SampleText(
      th: 'ปุ่มจางลงและโฟกัสไม่เข้า',
      en: 'A dimmed trigger that takes no focus',
    ),
    build: (context) => _trigger(disabled: true),
  ),
];

/// Both styles in every part, with sizes and the empty list.
Widget _variantsGrid() => VariantsGrid(
  sections: [
    for (final style in StratumTextDropdownStyle.values)
      VariantSection(
        title: style.name,
        cells: [
          VariantCell(
            caption: 'text and caret',
            child: _trigger(style: style),
          ),
          VariantCell(
            caption: 'no value: the placeholder',
            child: _trigger(style: style, value: null),
          ),
          VariantCell(
            caption: 'glyph lead',
            child: _trigger(style: style, lead: _glyphLead),
          ),
          VariantCell(
            caption: 'emoji lead',
            child: _trigger(
              style: style,
              lead: const StratumIconContent.emoji('🔎'),
            ),
          ),
          VariantCell(
            caption: 'avatar lead',
            child: _trigger(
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
              child: _trigger(
                style: style,
                lead: _glyphLead,
                leadStyle: leadStyle,
              ),
            ),
          VariantCell(
            caption: 'badge',
            child: _trigger(style: style, badgeCount: 3),
          ),
          VariantCell(
            caption: 'shortcut keys',
            child: _trigger(style: style, keys: true),
          ),
          VariantCell(
            caption: 'every part',
            child: _trigger(
              style: style,
              lead: _glyphLead,
              badgeCount: 24,
              keys: true,
            ),
          ),
          for (final size in [
            WidgetSize.large,
            WidgetSize.medium,
            WidgetSize.small,
          ])
            VariantCell(
              caption: '${size.name} size',
              child: _trigger(style: style, size: size),
            ),
          VariantCell(
            caption: 'hover and focus follow the pointer and Tab',
            child: _trigger(style: style),
          ),
          VariantCell(
            caption: 'open it to see the expanded fill',
            child: _trigger(style: style),
          ),
          VariantCell(
            caption: 'disabled',
            child: _trigger(style: style, disabled: true),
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
            child: _trigger(size: size),
          ),
      ],
    ),
    VariantSection(
      title: 'list',
      cells: [
        VariantCell(
          caption: 'empty list: open it to see the no options row',
          child: _trigger(options: (context) => const []),
        ),
      ],
    ),
  ],
);

const _filterScenario = 'Catalog: filter trigger with a badge';
const _sortScenario = 'Inbox: sort order trigger in a list header';
const _openScenario = 'Reports: trigger while its list is open';

const _sortTitle = SampleText(th: 'กล่องจดหมาย', en: 'Inbox');
const _sortLine = SampleText(th: '128 ข้อความ', en: '128 messages');
const _openTitle = SampleText(th: 'รายงาน', en: 'Reports');
const _openLine = SampleText(
  th: 'แตะปุ่มเพื่อเปิดรายการ',
  en: 'Tap the trigger to open its list',
);
const _filterTitle = SampleText(th: 'แคตตาล็อกสินค้า', en: 'Product catalog');
const _filterLine = SampleText(th: 'กรองอยู่ 3 เงื่อนไข', en: '3 filters on');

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

/// The Playground's trigger, drawn from [args] at [value].
StratumTextDropdown<String> _playgroundField(
  BuildContext context,
  TextDropdownKnobsArgs<String> args, {
  required String? value,
  required ValueChanged<String> onChanged,
}) => StratumTextDropdown<String>(
  useRootNavigator: false,
  options: args.options.valueOf(context),
  value: value,
  onChanged: onChanged,
  semanticLabel: args.semanticLabel,
  placeholder: args.placeholder.build(context),
  lead: args.lead.build(context),
  leadStyle: args.leadStyle,
  badgeCount: args.badgeCount.build(context),
  shortcut: args.shortcut.build(context),
  emptyLabel: args.emptyLabel.build(context),
  menuStyle: args.menuStyle,
  style: args.style,
  size: args.size,
  customWidth: args.customWidth.build(context),
  customHeight: args.customHeight.build(context),
  disabled: args.disabled,
);

/// The Playground's stage: a host that keeps the option the user picks until
/// a knob changes `value`, so the trigger works as an app's would, with the
/// callback report line under it; the shortcut presets sit in a scope below
/// that report, so the one a knob picks can run and draw its caps.
Widget _playgroundSetup(
  BuildContext context,
  Widget child,
  TextDropdownKnobsArgs<String> args,
) => playgroundSetup(
  context,
  Builder(
    builder: (context) => StratumShortcutScope(
      shortcuts: [
        for (final preset in textDropdownShortcutPresets)
          ?preset.build(context),
      ],
      child: _Picker(
        initial: args.value.build(context),
        builder: (context, value, onChanged) {
          final reportChanged = reportValue<String>(context, 'onChanged');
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
    value: args.value.build(context),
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
      name: _filterScenario,
      scene: (context) => _scene(
        context,
        title: _filterTitle,
        line: _filterLine,
        field: _trigger(
          value: null,
          badgeCount: 3,
          placeholder: _filterPlaceholder,
        ),
      ),
    ),
    ExampleScenario(
      name: _sortScenario,
      scene: (context) => _scene(
        context,
        title: _sortTitle,
        line: _sortLine,
        field: _trigger(
          style: StratumTextDropdownStyle.shaded,
          size: WidgetSize.medium,
        ),
      ),
    ),
    ExampleScenario(
      name: _openScenario,
      scene: (context) => _scene(
        context,
        title: _openTitle,
        line: _openLine,
        field: _trigger(size: WidgetSize.medium),
      ),
    ),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
