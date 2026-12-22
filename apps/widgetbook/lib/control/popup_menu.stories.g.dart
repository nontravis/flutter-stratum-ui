// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'popup_menu.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<StratumPopupMenu, StoryArgs<StratumPopupMenu>>;
typedef _Scenario = StratumPopupMenuScenario;
typedef _Defaults = StratumPopupMenuDefaults;
typedef _Story = StratumPopupMenuStory;
typedef _Args = PopupMenuKnobsArgs;
final StratumPopupMenuComponent =
    Component<StratumPopupMenu, StoryArgs<StratumPopupMenu>>(
      name: componentMeta.name ?? 'StratumPopupMenu',
      path: componentMeta.path ?? 'control',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Opens a floating list of [items] beside [child] on a tap, a click, Enter,
Space, or Down Arrow, and names [child] for a screen reader.

## Accessibility

- [triggerLabel] is the trigger's screen-reader name, and the trigger reads
  as expanded while the menu is open
- Opening moves focus to the first enabled row, passing over a disabled
  first row
- Esc, an outside tap, or a route pop closes the menu with no change and
  returns focus to the trigger; in the anchored menu Tab also closes it
  with no change and moves focus to the next stop after the trigger, and
  Shift+Tab returns it to the trigger
- While [disabled] is true a press leaves the menu closed

Below the tablet window size the rows open in a modal layout instead of
beside the trigger; [menuStyle] picks which. A menu with a submenu or
more-button row opens there too, its nested rows as pages of the same
sheet. In the sheet Tab and Shift+Tab never close the menu: the rows are one
Tab stop, so Tab moves focus on to the sheet's next stop and Shift+Tab to
the previous one, and a Tab back into the rows lands on the row that last
held focus.''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumPopupMenuScenario =
    Scenario<StratumPopupMenu, PopupMenuKnobsArgs>;
typedef StratumPopupMenuDefaults =
    Defaults<StratumPopupMenu, PopupMenuKnobsArgs>;

class StratumPopupMenuStory
    extends Story<StratumPopupMenu, PopupMenuKnobsArgs> {
  StratumPopupMenuStory({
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

class PopupMenuKnobsArgs extends StoryArgs<StratumPopupMenu> {
  PopupMenuKnobsArgs({
    Arg<String>? triggerLabel,
    required Arg<RequiredPreset<List<StratumMenuItem>>> items,
    Arg<StratumMenuStyle?>? menuStyle,
    Arg<String?>? sheetTitle,
    Arg<WidgetSize?>? size,
    required Arg<Preset<double>> customWidth,
    required Arg<Preset<double>> customHeight,
    Arg<bool>? disabled,
    Arg<ThemeMode?>? themeMode,
  }) : this.triggerLabelArg = $initArg(
         'triggerLabel',
         triggerLabel,
         StringArg('Edit'),
       )!,
       this.itemsArg = $initArg('items', items, null)!,
       this.menuStyleArg = $initArg(
         'menuStyle',
         menuStyle,
         NullableEnumArg<StratumMenuStyle>(
           null,
           values: StratumMenuStyle.values,
         ),
       )!,
       this.sheetTitleArg = $initArg(
         'sheetTitle',
         sheetTitle,
         NullableStringArg(null),
       )!,
       this.sizeArg = $initArg(
         'size',
         size,
         NullableEnumArg<WidgetSize>(null, values: WidgetSize.values),
       )!,
       this.customWidthArg = $initArg('customWidth', customWidth, null)!,
       this.customHeightArg = $initArg('customHeight', customHeight, null)!,
       this.disabledArg = $initArg('disabled', disabled, BoolArg(false))!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode,
         NullableEnumArg<ThemeMode>(null, values: ThemeMode.values),
       )!;

  PopupMenuKnobsArgs.fixed({
    String triggerLabel = 'Edit',
    required RequiredPreset<List<StratumMenuItem>> items,
    StratumMenuStyle? menuStyle = null,
    String? sheetTitle = null,
    WidgetSize? size = null,
    required Preset<double> customWidth,
    required Preset<double> customHeight,
    bool disabled = false,
    ThemeMode? themeMode = null,
  }) : this.triggerLabelArg = $initArg(
         'triggerLabel',
         Arg.fixed(triggerLabel),
         null,
       )!,
       this.itemsArg = $initArg('items', Arg.fixed(items), null)!,
       this.menuStyleArg = $initArg(
         'menuStyle',
         menuStyle == null ? null : Arg.fixed(menuStyle),
         null,
       ),
       this.sheetTitleArg = $initArg(
         'sheetTitle',
         sheetTitle == null ? null : Arg.fixed(sheetTitle),
         null,
       ),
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
       this.disabledArg = $initArg('disabled', Arg.fixed(disabled), null)!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode == null ? null : Arg.fixed(themeMode),
         null,
       );

  final Arg<String> triggerLabelArg;

  final Arg<RequiredPreset<List<StratumMenuItem>>> itemsArg;

  final Arg<StratumMenuStyle?>? menuStyleArg;

  final Arg<String?>? sheetTitleArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<Preset<double>> customWidthArg;

  final Arg<Preset<double>> customHeightArg;

  final Arg<bool> disabledArg;

  final Arg<ThemeMode?>? themeModeArg;

  String get triggerLabel => triggerLabelArg.value;

  RequiredPreset<List<StratumMenuItem>> get items => itemsArg.value;

  StratumMenuStyle? get menuStyle => menuStyleArg?.value;

  String? get sheetTitle => sheetTitleArg?.value;

  WidgetSize? get size => sizeArg?.value;

  Preset<double> get customWidth => customWidthArg.value;

  Preset<double> get customHeight => customHeightArg.value;

  bool get disabled => disabledArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  @override
  List<Arg?> get list => [
    triggerLabelArg,
    itemsArg,
    menuStyleArg,
    sheetTitleArg,
    sizeArg,
    customWidthArg,
    customHeightArg,
    disabledArg,
    themeModeArg,
  ];
}
