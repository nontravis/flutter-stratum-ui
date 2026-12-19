// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'callout.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<StratumCallout, StoryArgs<StratumCallout>>;
typedef _Scenario = StratumCalloutScenario;
typedef _Defaults = StratumCalloutDefaults;
typedef _Story = StratumCalloutStory;
typedef _Args = CalloutKnobsArgs;
final StratumCalloutComponent =
    Component<StratumCallout, StoryArgs<StratumCallout>>(
      name: componentMeta.name ?? 'StratumCallout',
      path: componentMeta.path ?? 'feedback',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Shows context the reader must take in before continuing, with a headline
and an explanation.

It explains or guides; it never reports a status or the result of an
event. A null [title] draws no headline, and [showIcon] false draws no
icon.

## Use when

- The reader must understand a condition, such as a policy change, before
  going on with the task

## Don't use when

- The message fits on one line with no body text; use
  [StratumInlineCallout] instead
- The message is a system status of a page or section; use [StratumAlert]
  instead''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumCalloutScenario = Scenario<StratumCallout, CalloutKnobsArgs>;
typedef StratumCalloutDefaults = Defaults<StratumCallout, CalloutKnobsArgs>;

class StratumCalloutStory extends Story<StratumCallout, CalloutKnobsArgs> {
  StratumCalloutStory({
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

class CalloutKnobsArgs extends StoryArgs<StratumCallout> {
  CalloutKnobsArgs({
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
    required Arg<Preset<StratumCalloutCustomStyle>> customStyle,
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

  CalloutKnobsArgs.fixed({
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
    required Preset<StratumCalloutCustomStyle> customStyle,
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

  final Arg<Preset<StratumCalloutCustomStyle>> customStyleArg;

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

  Preset<StratumCalloutCustomStyle> get customStyle => customStyleArg.value;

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
