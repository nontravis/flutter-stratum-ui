// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'drop_zone.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<StratumDropZone, StoryArgs<StratumDropZone>>;
typedef _Scenario = StratumDropZoneScenario;
typedef _Defaults = StratumDropZoneDefaults;
typedef _Story = StratumDropZoneStory;
typedef _Args = DropZoneKnobsArgs;
final StratumDropZoneComponent =
    Component<StratumDropZone, StoryArgs<StratumDropZone>>(
      name: componentMeta.name ?? 'StratumDropZone',
      path: componentMeta.path ?? 'form',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''A wide area that tells the user where to drop files, with a label, an
icon, and a helper line.

The zone fills the width of its parent unless `customWidth` sets one, and
hugs its content in height; `customHeight` sets the least height, and
the content stays centered in a taller zone. The large step stacks the
icon above the text; the small step puts the icon before it, and a size
the zone lacks draws the nearest step, the smaller on a tie.

## Use when

- The drop target spans a wide area and the upload list shows elsewhere,
  such as a table of attachments

## Accessibility

- A disabled zone reads as disabled and keeps its label readable''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumDropZoneScenario = Scenario<StratumDropZone, DropZoneKnobsArgs>;
typedef StratumDropZoneDefaults = Defaults<StratumDropZone, DropZoneKnobsArgs>;

class StratumDropZoneStory extends Story<StratumDropZone, DropZoneKnobsArgs> {
  StratumDropZoneStory({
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

class DropZoneKnobsArgs extends StoryArgs<StratumDropZone> {
  DropZoneKnobsArgs({
    required Arg<Preset<String>> label,
    required Arg<Preset<String>> dragLabel,
    Arg<bool>? showIcon,
    required Arg<Preset<String>> helperText,
    required Arg<Preset<String>> errorText,
    Arg<bool>? primary,
    Arg<StratumDropZoneStyle>? style,
    Arg<WidgetSize>? size,
    required Arg<Preset<double>> customWidth,
    required Arg<Preset<double>> customHeight,
    Arg<FullWidgetState>? state,
    Arg<bool>? disabled,
    Arg<bool>? pressable,
  }) : this.labelArg = $initArg('label', label, null)!,
       this.dragLabelArg = $initArg('dragLabel', dragLabel, null)!,
       this.showIconArg = $initArg('showIcon', showIcon, BoolArg(true))!,
       this.helperTextArg = $initArg('helperText', helperText, null)!,
       this.errorTextArg = $initArg('errorText', errorText, null)!,
       this.primaryArg = $initArg('primary', primary, BoolArg(false))!,
       this.styleArg = $initArg(
         'style',
         style,
         EnumArg<StratumDropZoneStyle>(
           StratumDropZoneStyle.outline,
           values: StratumDropZoneStyle.values,
         ),
       )!,
       this.sizeArg = $initArg(
         'size',
         size,
         EnumArg<WidgetSize>(WidgetSize.large, values: WidgetSize.values),
       )!,
       this.customWidthArg = $initArg('customWidth', customWidth, null)!,
       this.customHeightArg = $initArg('customHeight', customHeight, null)!,
       this.stateArg = $initArg(
         'state',
         state,
         EnumArg<FullWidgetState>(
           FullWidgetState.normal,
           values: FullWidgetState.values,
         ),
       )!,
       this.disabledArg = $initArg('disabled', disabled, BoolArg(false))!,
       this.pressableArg = $initArg('pressable', pressable, BoolArg(true))!;

  DropZoneKnobsArgs.fixed({
    required Preset<String> label,
    required Preset<String> dragLabel,
    bool showIcon = true,
    required Preset<String> helperText,
    required Preset<String> errorText,
    bool primary = false,
    StratumDropZoneStyle style = StratumDropZoneStyle.outline,
    WidgetSize size = WidgetSize.large,
    required Preset<double> customWidth,
    required Preset<double> customHeight,
    FullWidgetState state = FullWidgetState.normal,
    bool disabled = false,
    bool pressable = true,
  }) : this.labelArg = $initArg('label', Arg.fixed(label), null)!,
       this.dragLabelArg = $initArg('dragLabel', Arg.fixed(dragLabel), null)!,
       this.showIconArg = $initArg('showIcon', Arg.fixed(showIcon), null)!,
       this.helperTextArg = $initArg(
         'helperText',
         Arg.fixed(helperText),
         null,
       )!,
       this.errorTextArg = $initArg('errorText', Arg.fixed(errorText), null)!,
       this.primaryArg = $initArg('primary', Arg.fixed(primary), null)!,
       this.styleArg = $initArg('style', Arg.fixed(style), null)!,
       this.sizeArg = $initArg('size', Arg.fixed(size), null)!,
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
       this.stateArg = $initArg('state', Arg.fixed(state), null)!,
       this.disabledArg = $initArg('disabled', Arg.fixed(disabled), null)!,
       this.pressableArg = $initArg('pressable', Arg.fixed(pressable), null)!;

  final Arg<Preset<String>> labelArg;

  final Arg<Preset<String>> dragLabelArg;

  final Arg<bool> showIconArg;

  final Arg<Preset<String>> helperTextArg;

  final Arg<Preset<String>> errorTextArg;

  final Arg<bool> primaryArg;

  final Arg<StratumDropZoneStyle> styleArg;

  final Arg<WidgetSize> sizeArg;

  final Arg<Preset<double>> customWidthArg;

  final Arg<Preset<double>> customHeightArg;

  final Arg<FullWidgetState> stateArg;

  final Arg<bool> disabledArg;

  final Arg<bool> pressableArg;

  Preset<String> get label => labelArg.value;

  Preset<String> get dragLabel => dragLabelArg.value;

  bool get showIcon => showIconArg.value;

  Preset<String> get helperText => helperTextArg.value;

  Preset<String> get errorText => errorTextArg.value;

  bool get primary => primaryArg.value;

  StratumDropZoneStyle get style => styleArg.value;

  WidgetSize get size => sizeArg.value;

  Preset<double> get customWidth => customWidthArg.value;

  Preset<double> get customHeight => customHeightArg.value;

  FullWidgetState get state => stateArg.value;

  bool get disabled => disabledArg.value;

  bool get pressable => pressableArg.value;

  @override
  List<Arg?> get list => [
    labelArg,
    dragLabelArg,
    showIconArg,
    helperTextArg,
    errorTextArg,
    primaryArg,
    styleArg,
    sizeArg,
    customWidthArg,
    customHeightArg,
    stateArg,
    disabledArg,
    pressableArg,
  ];
}
