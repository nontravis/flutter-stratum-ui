// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'inline_alert.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumInlineAlert, StoryArgs<StratumInlineAlert>>;
typedef _Scenario = StratumInlineAlertScenario;
typedef _Defaults = StratumInlineAlertDefaults;
typedef _Story = StratumInlineAlertStory;
typedef _Args = InlineAlertKnobsArgs;
final StratumInlineAlertComponent =
    Component<StratumInlineAlert, StoryArgs<StratumInlineAlert>>(
      name: componentMeta.name ?? 'StratumInlineAlert',
      path: componentMeta.path ?? 'feedback',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Reports the status of one row, record, or field, such as a failed upload,
beside the thing it describes.

[feedbackState] picks the kind and its icon, `info` when null. A null
[title] draws no headline, and [showIcon] false draws no icon.

## Use when

- A status belongs to one row, record, or field

## Don't use when

- The status covers a whole page or section; use [StratumAlert] instead
- The message is guidance to read before continuing; use
  [StratumInlineCallout] instead''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumInlineAlertScenario =
    Scenario<StratumInlineAlert, InlineAlertKnobsArgs>;
typedef StratumInlineAlertDefaults =
    Defaults<StratumInlineAlert, InlineAlertKnobsArgs>;

class StratumInlineAlertStory
    extends Story<StratumInlineAlert, InlineAlertKnobsArgs> {
  StratumInlineAlertStory({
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

class InlineAlertKnobsArgs extends StoryArgs<StratumInlineAlert> {
  InlineAlertKnobsArgs({
    required Arg<RequiredPreset<String>> description,
    required Arg<Preset<String>> title,
    required Arg<Preset<String>> closeLabel,
    required Arg<Preset<String>> kindLabel,
    Arg<bool?>? announce,
    Arg<bool>? showIcon,
    required Arg<Preset<Widget>> icon,
    required Arg<Preset<StratumButton>> primaryButton,
    required Arg<Preset<StratumButton>> secondaryButton,
    required Arg<Preset<StratumLinkText>> link,
    Arg<StratumFeedbackAccent>? accent,
    Arg<FeedbackState?>? feedbackState,
    Arg<WidgetSize?>? size,
    required Arg<Preset<double>> customWidth,
    required Arg<Preset<double>> customHeight,
    Arg<ThemeMode?>? themeMode,
    required Arg<Preset<StratumInlineAlertCustomStyle>> customStyle,
    Arg<bool>? closable,
  }) : this.descriptionArg = $initArg('description', description, null)!,
       this.titleArg = $initArg('title', title, null)!,
       this.closeLabelArg = $initArg('closeLabel', closeLabel, null)!,
       this.kindLabelArg = $initArg('kindLabel', kindLabel, null)!,
       this.announceArg = $initArg(
         'announce',
         announce,
         NullableBoolArg(false),
       )!,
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
       this.feedbackStateArg = $initArg(
         'feedbackState',
         feedbackState,
         NullableEnumArg<FeedbackState>(null, values: FeedbackState.values),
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

  InlineAlertKnobsArgs.fixed({
    required RequiredPreset<String> description,
    required Preset<String> title,
    required Preset<String> closeLabel,
    required Preset<String> kindLabel,
    bool? announce = false,
    bool showIcon = true,
    required Preset<Widget> icon,
    required Preset<StratumButton> primaryButton,
    required Preset<StratumButton> secondaryButton,
    required Preset<StratumLinkText> link,
    StratumFeedbackAccent accent = StratumFeedbackAccent.light,
    FeedbackState? feedbackState = null,
    WidgetSize? size = null,
    required Preset<double> customWidth,
    required Preset<double> customHeight,
    ThemeMode? themeMode = null,
    required Preset<StratumInlineAlertCustomStyle> customStyle,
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
       this.kindLabelArg = $initArg('kindLabel', Arg.fixed(kindLabel), null)!,
       this.announceArg = $initArg(
         'announce',
         announce == null ? null : Arg.fixed(announce),
         null,
       ),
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
       this.feedbackStateArg = $initArg(
         'feedbackState',
         feedbackState == null ? null : Arg.fixed(feedbackState),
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

  final Arg<Preset<String>> kindLabelArg;

  final Arg<bool?>? announceArg;

  final Arg<bool> showIconArg;

  final Arg<Preset<Widget>> iconArg;

  final Arg<Preset<StratumButton>> primaryButtonArg;

  final Arg<Preset<StratumButton>> secondaryButtonArg;

  final Arg<Preset<StratumLinkText>> linkArg;

  final Arg<StratumFeedbackAccent> accentArg;

  final Arg<FeedbackState?>? feedbackStateArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<Preset<double>> customWidthArg;

  final Arg<Preset<double>> customHeightArg;

  final Arg<ThemeMode?>? themeModeArg;

  final Arg<Preset<StratumInlineAlertCustomStyle>> customStyleArg;

  final Arg<bool> closableArg;

  RequiredPreset<String> get description => descriptionArg.value;

  Preset<String> get title => titleArg.value;

  Preset<String> get closeLabel => closeLabelArg.value;

  Preset<String> get kindLabel => kindLabelArg.value;

  bool? get announce => announceArg?.value;

  bool get showIcon => showIconArg.value;

  Preset<Widget> get icon => iconArg.value;

  Preset<StratumButton> get primaryButton => primaryButtonArg.value;

  Preset<StratumButton> get secondaryButton => secondaryButtonArg.value;

  Preset<StratumLinkText> get link => linkArg.value;

  StratumFeedbackAccent get accent => accentArg.value;

  FeedbackState? get feedbackState => feedbackStateArg?.value;

  WidgetSize? get size => sizeArg?.value;

  Preset<double> get customWidth => customWidthArg.value;

  Preset<double> get customHeight => customHeightArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  Preset<StratumInlineAlertCustomStyle> get customStyle => customStyleArg.value;

  bool get closable => closableArg.value;

  @override
  List<Arg?> get list => [
    descriptionArg,
    titleArg,
    closeLabelArg,
    kindLabelArg,
    announceArg,
    showIconArg,
    iconArg,
    primaryButtonArg,
    secondaryButtonArg,
    linkArg,
    accentArg,
    feedbackStateArg,
    sizeArg,
    customWidthArg,
    customHeightArg,
    themeModeArg,
    customStyleArg,
    closableArg,
  ];
}
