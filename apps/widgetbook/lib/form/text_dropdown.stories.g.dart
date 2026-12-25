// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'text_dropdown.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumTextDropdown, StoryArgs<StratumTextDropdown>>;
typedef _Scenario<T extends Object> = StratumTextDropdownScenario<T>;
typedef _Defaults = StratumTextDropdownDefaults;
typedef _Story<T extends Object> = StratumTextDropdownStory<T>;
typedef _Args<T extends Object> = TextDropdownKnobsArgs<T>;
final StratumTextDropdownComponent =
    Component<StratumTextDropdown, StoryArgs<StratumTextDropdown>>(
      name: componentMeta.name ?? 'StratumTextDropdown',
      path: componentMeta.path ?? 'form',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''A light text trigger that shows the picked option's label and opens a list
of options, for a quick filter, sort, or view switch.

The trigger hugs its text and caret and stands 48, 40, or 32 px high by
`size`. It carries no label, helper text, or status message; a form field
takes `StratumDropdown`. A tap, Enter, Space, or Down Arrow opens the
options as a list of radio rows at least 200, 180, or 160 px wide by
`size`, 200 px on iOS and Android, and the trigger takes its expanded fill
while the list is open, with the caret still. A small trigger takes a tap
area of 24, 44, or 48 px by platform around its drawn size.

## Use when

- A toolbar or list header lets the user narrow a list, change its sort
  order, or switch a view

## Don't use when

- The choice is a form field that validates: use `StratumDropdown`
- Only an icon fits: use `StratumIconDropdown`

## Accessibility

- Tab reaches the trigger and shows the focus ring on any focus
- A screen reader reads [semanticLabel] and, after a comma, the key names
  of [shortcut] while its caps show, with the expanded or collapsed state;
  the badge count is display only
- The trigger binds no key of [shortcut]; the scope that declares it runs
  it
- A disabled trigger takes no focus and no tap and does not open''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumTextDropdownScenario<T extends Object> =
    Scenario<StratumTextDropdown<T>, TextDropdownKnobsArgs<T>>;
typedef StratumTextDropdownDefaults =
    Defaults<StratumTextDropdown, TextDropdownKnobsArgs>;

class StratumTextDropdownStory<T extends Object>
    extends Story<StratumTextDropdown<T>, TextDropdownKnobsArgs<T>> {
  StratumTextDropdownStory({
    super.name,
    super.designLink,
    super.setup,
    super.modes,
    required super.args,
    required super.builder,
    super.scenarios,
    super.excludeFromTests,
  });
}

class TextDropdownKnobsArgs<T extends Object>
    extends StoryArgs<StratumTextDropdown<T>> {
  TextDropdownKnobsArgs({
    required Arg<RequiredPreset<List<StratumDropdownOption<String>>>> options,
    required Arg<Preset<String>> value,
    Arg<String>? semanticLabel,
    required Arg<Preset<String>> placeholder,
    required Arg<Preset<StratumIconContent>> lead,
    Arg<StratumIconStyle>? leadStyle,
    required Arg<Preset<int>> badgeCount,
    required Arg<Preset<StratumKeyboardShortcut>> shortcut,
    required Arg<Preset<String>> emptyLabel,
    Arg<StratumMenuStyle?>? menuStyle,
    Arg<StratumTextDropdownStyle>? style,
    Arg<WidgetSize?>? size,
    required Arg<Preset<double>> customWidth,
    required Arg<Preset<double>> customHeight,
    Arg<bool>? disabled,
  }) : this.optionsArg = $initArg('options', options, null)!,
       this.valueArg = $initArg('value', value, null)!,
       this.semanticLabelArg = $initArg(
         'semanticLabel',
         semanticLabel,
         StringArg('Sort by'),
       )!,
       this.placeholderArg = $initArg('placeholder', placeholder, null)!,
       this.leadArg = $initArg('lead', lead, null)!,
       this.leadStyleArg = $initArg(
         'leadStyle',
         leadStyle,
         EnumArg<StratumIconStyle>(
           StratumIconStyle.ghost,
           values: StratumIconStyle.values,
         ),
       )!,
       this.badgeCountArg = $initArg('badgeCount', badgeCount, null)!,
       this.shortcutArg = $initArg('shortcut', shortcut, null)!,
       this.emptyLabelArg = $initArg('emptyLabel', emptyLabel, null)!,
       this.menuStyleArg = $initArg(
         'menuStyle',
         menuStyle,
         NullableEnumArg<StratumMenuStyle>(
           null,
           values: StratumMenuStyle.values,
         ),
       )!,
       this.styleArg = $initArg(
         'style',
         style,
         EnumArg<StratumTextDropdownStyle>(
           StratumTextDropdownStyle.ghost,
           values: StratumTextDropdownStyle.values,
         ),
       )!,
       this.sizeArg = $initArg(
         'size',
         size,
         NullableEnumArg<WidgetSize>(null, values: WidgetSize.values),
       )!,
       this.customWidthArg = $initArg('customWidth', customWidth, null)!,
       this.customHeightArg = $initArg('customHeight', customHeight, null)!,
       this.disabledArg = $initArg('disabled', disabled, BoolArg(false))!;

  TextDropdownKnobsArgs.fixed({
    required RequiredPreset<List<StratumDropdownOption<String>>> options,
    required Preset<String> value,
    String semanticLabel = 'Sort by',
    required Preset<String> placeholder,
    required Preset<StratumIconContent> lead,
    StratumIconStyle leadStyle = StratumIconStyle.ghost,
    required Preset<int> badgeCount,
    required Preset<StratumKeyboardShortcut> shortcut,
    required Preset<String> emptyLabel,
    StratumMenuStyle? menuStyle = null,
    StratumTextDropdownStyle style = StratumTextDropdownStyle.ghost,
    WidgetSize? size = null,
    required Preset<double> customWidth,
    required Preset<double> customHeight,
    bool disabled = false,
  }) : this.optionsArg = $initArg('options', Arg.fixed(options), null)!,
       this.valueArg = $initArg('value', Arg.fixed(value), null)!,
       this.semanticLabelArg = $initArg(
         'semanticLabel',
         Arg.fixed(semanticLabel),
         null,
       )!,
       this.placeholderArg = $initArg(
         'placeholder',
         Arg.fixed(placeholder),
         null,
       )!,
       this.leadArg = $initArg('lead', Arg.fixed(lead), null)!,
       this.leadStyleArg = $initArg('leadStyle', Arg.fixed(leadStyle), null)!,
       this.badgeCountArg = $initArg(
         'badgeCount',
         Arg.fixed(badgeCount),
         null,
       )!,
       this.shortcutArg = $initArg('shortcut', Arg.fixed(shortcut), null)!,
       this.emptyLabelArg = $initArg(
         'emptyLabel',
         Arg.fixed(emptyLabel),
         null,
       )!,
       this.menuStyleArg = $initArg(
         'menuStyle',
         menuStyle == null ? null : Arg.fixed(menuStyle),
         null,
       ),
       this.styleArg = $initArg('style', Arg.fixed(style), null)!,
       this.sizeArg = $initArg(
         'size',
         size == null ? null : Arg.fixed(size),
         null,
       ),
       this.customWidthArg = $initArg(
         'customWidth',
         Arg.fixed(customWidth),
         null,
       )!,
       this.customHeightArg = $initArg(
         'customHeight',
         Arg.fixed(customHeight),
         null,
       )!,
       this.disabledArg = $initArg('disabled', Arg.fixed(disabled), null)!;

  final Arg<RequiredPreset<List<StratumDropdownOption<String>>>> optionsArg;

  final Arg<Preset<String>> valueArg;

  final Arg<String> semanticLabelArg;

  final Arg<Preset<String>> placeholderArg;

  final Arg<Preset<StratumIconContent>> leadArg;

  final Arg<StratumIconStyle> leadStyleArg;

  final Arg<Preset<int>> badgeCountArg;

  final Arg<Preset<StratumKeyboardShortcut>> shortcutArg;

  final Arg<Preset<String>> emptyLabelArg;

  final Arg<StratumMenuStyle?>? menuStyleArg;

  final Arg<StratumTextDropdownStyle> styleArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<Preset<double>> customWidthArg;

  final Arg<Preset<double>> customHeightArg;

  final Arg<bool> disabledArg;

  RequiredPreset<List<StratumDropdownOption<String>>> get options =>
      optionsArg.value;

  Preset<String> get value => valueArg.value;

  String get semanticLabel => semanticLabelArg.value;

  Preset<String> get placeholder => placeholderArg.value;

  Preset<StratumIconContent> get lead => leadArg.value;

  StratumIconStyle get leadStyle => leadStyleArg.value;

  Preset<int> get badgeCount => badgeCountArg.value;

  Preset<StratumKeyboardShortcut> get shortcut => shortcutArg.value;

  Preset<String> get emptyLabel => emptyLabelArg.value;

  StratumMenuStyle? get menuStyle => menuStyleArg?.value;

  StratumTextDropdownStyle get style => styleArg.value;

  WidgetSize? get size => sizeArg?.value;

  Preset<double> get customWidth => customWidthArg.value;

  Preset<double> get customHeight => customHeightArg.value;

  bool get disabled => disabledArg.value;

  @override
  List<Arg?> get list => [
    optionsArg,
    valueArg,
    semanticLabelArg,
    placeholderArg,
    leadArg,
    leadStyleArg,
    badgeCountArg,
    shortcutArg,
    emptyLabelArg,
    menuStyleArg,
    styleArg,
    sizeArg,
    customWidthArg,
    customHeightArg,
    disabledArg,
  ];
}
