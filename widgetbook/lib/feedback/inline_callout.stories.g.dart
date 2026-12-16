// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'inline_callout.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumInlineCallout, StoryArgs<StratumInlineCallout>>;
typedef _Scenario = StratumInlineCalloutScenario;
typedef _Defaults = StratumInlineCalloutDefaults;
typedef _Story = StratumInlineCalloutStory;
typedef _Args = InlineCalloutKnobsArgs;
final StratumInlineCalloutComponent =
    Component<StratumInlineCallout, StoryArgs<StratumInlineCallout>>(
      name: componentMeta.name ?? 'StratumInlineCallout',
      path: componentMeta.path ?? 'feedback',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Shows a one-line tip, hint, or prompt beside the content it is about.

A null [title] draws no headline, and [showIcon] false draws no icon.

## Use when

- A short nudge sits next to its content, such as finishing a profile

## Don't use when

- The message needs body text or more than two actions; use
  [StratumCallout] instead
- The message reports the status of one row, record, or field; use
  [StratumInlineAlert] instead''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumInlineCalloutScenario =
    Scenario<StratumInlineCallout, InlineCalloutKnobsArgs>;
typedef StratumInlineCalloutDefaults =
    Defaults<StratumInlineCallout, InlineCalloutKnobsArgs>;

class StratumInlineCalloutStory
    extends Story<StratumInlineCallout, InlineCalloutKnobsArgs> {
  StratumInlineCalloutStory({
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

class InlineCalloutKnobsArgs extends StoryArgs<StratumInlineCallout> {
  InlineCalloutKnobsArgs({
    required Arg<RequiredPreset<String>> description,
    required Arg<Preset<String>> title,
    required Arg<Preset<String>> closeLabel,
    Arg<bool>? showIcon,
    required Arg<Preset<Widget>> icon,
    required Arg<Preset<StratumButton>> primaryButton,
    required Arg<Preset<StratumButton>> secondaryButton,
    required Arg<Preset<StratumLinkText>> link,
    Arg<StratumFeedbackAccent>? accent,
    Arg<WidgetSize?>? size,
    required Arg<Preset<double>> customWidth,
    required Arg<Preset<double>> customHeight,
    Arg<ThemeMode?>? themeMode,
    required Arg<Preset<StratumInlineCalloutCustomStyle>> customStyle,
    Arg<bool>? closable,
  }) : this.descriptionArg = $initArg('description', description, null)!,
       this.titleArg = $initArg('title', title, null)!,
       this.closeLabelArg = $initArg('closeLabel', closeLabel, null)!,
       this.showIconArg = $initArg('showIcon', showIcon, BoolArg(true))!,
       this.iconArg = $initArg('icon', icon, null)!,
       this.primaryButtonArg = $initArg('primaryButton', primaryButton, null)!,
       this.secondaryButtonArg = $initArg(
         'secondaryButton',
         secondaryButton,
         null,
       )!,
       this.linkArg = $initArg('link', link, null)!,
       this.accentArg = $initArg(
         'accent',
         accent,
         EnumArg<StratumFeedbackAccent>(
           StratumFeedbackAccent.light,
           values: StratumFeedbackAccent.values,
         ),
       )!,
       this.sizeArg = $initArg(
         'size',
         size,
         NullableEnumArg<WidgetSize>(null, values: WidgetSize.values),
       )!,
       this.customWidthArg = $initArg('customWidth', customWidth, null)!,
       this.customHeightArg = $initArg('customHeight', customHeight, null)!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode,
         NullableEnumArg<ThemeMode>(null, values: ThemeMode.values),
       )!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!,
       this.closableArg = $initArg('closable', closable, BoolArg(false))!;

  InlineCalloutKnobsArgs.fixed({
    required RequiredPreset<String> description,
    required Preset<String> title,
    required Preset<String> closeLabel,
    bool showIcon = true,
    required Preset<Widget> icon,
    required Preset<StratumButton> primaryButton,
    required Preset<StratumButton> secondaryButton,
    required Preset<StratumLinkText> link,
    StratumFeedbackAccent accent = StratumFeedbackAccent.light,
    WidgetSize? size = null,
    required Preset<double> customWidth,
    required Preset<double> customHeight,
    ThemeMode? themeMode = null,
    required Preset<StratumInlineCalloutCustomStyle> customStyle,
    bool closable = false,
  }) : this.descriptionArg = $initArg(
         'description',
         Arg.fixed(description),
         null,
       )!,
       this.titleArg = $initArg('title', Arg.fixed(title), null)!,
       this.closeLabelArg = $initArg(
         'closeLabel',
         Arg.fixed(closeLabel),
         null,
       )!,
       this.showIconArg = $initArg('showIcon', Arg.fixed(showIcon), null)!,
       this.iconArg = $initArg('icon', Arg.fixed(icon), null)!,
       this.primaryButtonArg = $initArg(
         'primaryButton',
         Arg.fixed(primaryButton),
         null,
       )!,
       this.secondaryButtonArg = $initArg(
         'secondaryButton',
         Arg.fixed(secondaryButton),
         null,
       )!,
       this.linkArg = $initArg('link', Arg.fixed(link), null)!,
       this.accentArg = $initArg('accent', Arg.fixed(accent), null)!,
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
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode == null ? null : Arg.fixed(themeMode),
         null,
       ),
       this.customStyleArg = $initArg(
         'customStyle',
         Arg.fixed(customStyle),
         null,
       )!,
       this.closableArg = $initArg('closable', Arg.fixed(closable), null)!;

  final Arg<RequiredPreset<String>> descriptionArg;

  final Arg<Preset<String>> titleArg;

  final Arg<Preset<String>> closeLabelArg;

  final Arg<bool> showIconArg;

  final Arg<Preset<Widget>> iconArg;

  final Arg<Preset<StratumButton>> primaryButtonArg;

  final Arg<Preset<StratumButton>> secondaryButtonArg;

  final Arg<Preset<StratumLinkText>> linkArg;

  final Arg<StratumFeedbackAccent> accentArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<Preset<double>> customWidthArg;

  final Arg<Preset<double>> customHeightArg;

  final Arg<ThemeMode?>? themeModeArg;

  final Arg<Preset<StratumInlineCalloutCustomStyle>> customStyleArg;

  final Arg<bool> closableArg;

  RequiredPreset<String> get description => descriptionArg.value;

  Preset<String> get title => titleArg.value;

  Preset<String> get closeLabel => closeLabelArg.value;

  bool get showIcon => showIconArg.value;

  Preset<Widget> get icon => iconArg.value;

  Preset<StratumButton> get primaryButton => primaryButtonArg.value;

  Preset<StratumButton> get secondaryButton => secondaryButtonArg.value;

  Preset<StratumLinkText> get link => linkArg.value;

  StratumFeedbackAccent get accent => accentArg.value;

  WidgetSize? get size => sizeArg?.value;

  Preset<double> get customWidth => customWidthArg.value;

  Preset<double> get customHeight => customHeightArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  Preset<StratumInlineCalloutCustomStyle> get customStyle =>
      customStyleArg.value;

  bool get closable => closableArg.value;

  @override
  List<Arg?> get list => [
    descriptionArg,
    titleArg,
    closeLabelArg,
    showIconArg,
    iconArg,
    primaryButtonArg,
    secondaryButtonArg,
    linkArg,
    accentArg,
    sizeArg,
    customWidthArg,
    customHeightArg,
    themeModeArg,
    customStyleArg,
    closableArg,
  ];
}
