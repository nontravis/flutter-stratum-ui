// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'icon_dropdown.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumIconDropdown, StoryArgs<StratumIconDropdown>>;
typedef _Scenario<T extends Object> = StratumIconDropdownScenario<T>;
typedef _Defaults = StratumIconDropdownDefaults;
typedef _Story<T extends Object> = StratumIconDropdownStory<T>;
typedef _Args<T extends Object> = IconDropdownKnobsArgs<T>;
final StratumIconDropdownComponent =
    Component<StratumIconDropdown, StoryArgs<StratumIconDropdown>>(
      name: componentMeta.name ?? 'StratumIconDropdown',
      path: componentMeta.path ?? 'form',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''A light icon trigger that opens a list of options, for a quick view or
setting switch in a dense toolbar or table row.

The trigger hugs its icon and caret and stands 48, 40, or 32 px high by
`size`. The icon is decorative and never the name: [semanticLabel] names
what the list changes. A tap, Enter, Space, or Down Arrow opens the
options as a list of radio rows at least 200, 180, or 160 px wide by
`size`, 200 px on iOS and Android, and the trigger takes its expanded fill
while the list is open, with the caret still. A small trigger takes a tap
area of 24, 44, or 48 px by platform around its drawn size.

## Use when

- A dense toolbar or table row needs a list trigger and the icon is clear
  in context

## Don't use when

- The icon alone may not tell users what the list changes: use
  `StratumTextDropdown`
- The choice is a form field that validates: use `StratumDropdown`
- The items run actions rather than set a value: open a `StratumPopupMenu`
  from an icon button

## Accessibility

- Tab reaches the trigger and shows the focus ring on any focus
- A screen reader reads [semanticLabel] and, after a comma, the key names
  of [shortcut] while its caps show, with the expanded or collapsed state;
  the icon and badge count are display only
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
typedef StratumIconDropdownScenario<T extends Object> =
    Scenario<StratumIconDropdown<T>, IconDropdownKnobsArgs<T>>;
typedef StratumIconDropdownDefaults =
    Defaults<StratumIconDropdown, IconDropdownKnobsArgs>;

class StratumIconDropdownStory<T extends Object>
    extends Story<StratumIconDropdown<T>, IconDropdownKnobsArgs<T>> {
  StratumIconDropdownStory({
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

class IconDropdownKnobsArgs<T extends Object>
    extends StoryArgs<StratumIconDropdown<T>> {
  IconDropdownKnobsArgs({
    required Arg<RequiredPreset<List<StratumDropdownOption<String>>>> options,
    required Arg<Preset<String>> value,
    required Arg<RequiredPreset<IconData>> icon,
    Arg<String>? semanticLabel,
    required Arg<Preset<int>> badgeCount,
    required Arg<Preset<StratumKeyboardShortcut>> shortcut,
    required Arg<Preset<String>> emptyLabel,
    Arg<StratumMenuStyle?>? menuStyle,
    Arg<StratumIconDropdownStyle>? style,
    Arg<WidgetSize?>? size,
    required Arg<Preset<double>> customWidth,
    required Arg<Preset<double>> customHeight,
    Arg<bool>? disabled,
  }) : this.optionsArg = $initArg('options', options, null)!,
       this.valueArg = $initArg('value', value, null)!,
       this.iconArg = $initArg('icon', icon, null)!,
       this.semanticLabelArg = $initArg(
         'semanticLabel',
         semanticLabel,
         StringArg('Sort by'),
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
         EnumArg<StratumIconDropdownStyle>(
           StratumIconDropdownStyle.outline,
           values: StratumIconDropdownStyle.values,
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

  IconDropdownKnobsArgs.fixed({
    required RequiredPreset<List<StratumDropdownOption<String>>> options,
    required Preset<String> value,
    required RequiredPreset<IconData> icon,
    String semanticLabel = 'Sort by',
    required Preset<int> badgeCount,
    required Preset<StratumKeyboardShortcut> shortcut,
    required Preset<String> emptyLabel,
    StratumMenuStyle? menuStyle = null,
    StratumIconDropdownStyle style = StratumIconDropdownStyle.outline,
    WidgetSize? size = null,
    required Preset<double> customWidth,
    required Preset<double> customHeight,
    bool disabled = false,
  }) : this.optionsArg = $initArg('options', Arg.fixed(options), null)!,
       this.valueArg = $initArg('value', Arg.fixed(value), null)!,
       this.iconArg = $initArg('icon', Arg.fixed(icon), null)!,
       this.semanticLabelArg = $initArg(
         'semanticLabel',
         Arg.fixed(semanticLabel),
         null,
       )!,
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

  final Arg<RequiredPreset<IconData>> iconArg;

  final Arg<String> semanticLabelArg;

  final Arg<Preset<int>> badgeCountArg;

  final Arg<Preset<StratumKeyboardShortcut>> shortcutArg;

  final Arg<Preset<String>> emptyLabelArg;

  final Arg<StratumMenuStyle?>? menuStyleArg;

  final Arg<StratumIconDropdownStyle> styleArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<Preset<double>> customWidthArg;

  final Arg<Preset<double>> customHeightArg;

  final Arg<bool> disabledArg;

  RequiredPreset<List<StratumDropdownOption<String>>> get options =>
      optionsArg.value;

  Preset<String> get value => valueArg.value;

  RequiredPreset<IconData> get icon => iconArg.value;

  String get semanticLabel => semanticLabelArg.value;

  Preset<int> get badgeCount => badgeCountArg.value;

  Preset<StratumKeyboardShortcut> get shortcut => shortcutArg.value;

  Preset<String> get emptyLabel => emptyLabelArg.value;

  StratumMenuStyle? get menuStyle => menuStyleArg?.value;

  StratumIconDropdownStyle get style => styleArg.value;

  WidgetSize? get size => sizeArg?.value;

  Preset<double> get customWidth => customWidthArg.value;

  Preset<double> get customHeight => customHeightArg.value;

  bool get disabled => disabledArg.value;

  @override
  List<Arg?> get list => [
    optionsArg,
    valueArg,
    iconArg,
    semanticLabelArg,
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
