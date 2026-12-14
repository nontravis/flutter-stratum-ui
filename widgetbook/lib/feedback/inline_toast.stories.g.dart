// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'inline_toast.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<StratumToastHost, StoryArgs<StratumToastHost>>;
typedef _Scenario = StratumToastHostScenario;
typedef _Defaults = StratumToastHostDefaults;
typedef _Story = StratumToastHostStory;
typedef _Args = InlineToastKnobsArgs;
final StratumToastHostComponent =
    Component<StratumToastHost, StoryArgs<StratumToastHost>>(
      name: componentMeta.name ?? 'StratumToastHost',
      path: componentMeta.path ?? 'feedback',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Places one notice host above the app's navigator, in
`MaterialApp.builder`, and shows every notice of every
`context.showToast` call under it.

One solid notice shows at a time, each further one queued in call
order; float notices stack up to 3 per corner, a fourth closing that
corner's oldest. A solid notice spans the full screen width, its fill
under the status bar or home indicator and its content padded by that
inset.

Mount ONE root host per process: `toastification` keeps one wrapper
`GlobalKey` and one manager per alignment for the whole process, so a
second root host, in another view or window, draws its notices into
the first one's navigator; a debug build throws on it. A host nested
under another reuses the outer one's wrapper. An app that already
wraps its root in a `ToastificationWrapper` keeps it, and the host adds
none.''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumToastHostScenario =
    Scenario<StratumToastHost, InlineToastKnobsArgs>;
typedef StratumToastHostDefaults =
    Defaults<StratumToastHost, InlineToastKnobsArgs>;

class StratumToastHostStory
    extends Story<StratumToastHost, InlineToastKnobsArgs> {
  StratumToastHostStory({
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

class InlineToastKnobsArgs extends StoryArgs<StratumToastHost> {
  InlineToastKnobsArgs({
    Arg<SlotPreset>? child,
    required Arg<Preset<Widget Function(BuildContext, StratumToastNotice)>>
    builder,
    required Arg<Preset<String>> closeButtonLabel,
    required Arg<Preset<Map<FeedbackState, String>>> kindLabels,
    required Arg<Preset<List<SingleActivator>>> focusShortcuts,
    required Arg<Preset<String>> focusShortcutHint,
    required Arg<RequiredPreset<String>> message,
    required Arg<Preset<String>> title,
    Arg<FeedbackState?>? kind,
    Arg<StratumFeedbackAccent>? accent,
    Arg<StratumToastLayout>? layout,
    Arg<WidgetSize?>? size,
    required Arg<Preset<StratumFeedbackAction>> primaryAction,
    required Arg<Preset<StratumFeedbackAction>> secondaryAction,
    required Arg<Preset<StratumFeedbackLink>> link,
    required Arg<Preset<StratumToastPlacement>> placement,
    required Arg<Preset<WidgetStyle>> customStyle,
  }) : this.childArg = $initArg(
         'child',
         child,
         EnumArg<SlotPreset>(SlotPreset.slot, values: SlotPreset.values),
       )!,
       this.builderArg = $initArg('builder', builder, null)!,
       this.closeButtonLabelArg = $initArg(
         'closeButtonLabel',
         closeButtonLabel,
         null,
       )!,
       this.kindLabelsArg = $initArg('kindLabels', kindLabels, null)!,
       this.focusShortcutsArg = $initArg(
         'focusShortcuts',
         focusShortcuts,
         null,
       )!,
       this.focusShortcutHintArg = $initArg(
         'focusShortcutHint',
         focusShortcutHint,
         null,
       )!,
       this.messageArg = $initArg('message', message, null)!,
       this.titleArg = $initArg('title', title, null)!,
       this.kindArg = $initArg(
         'kind',
         kind,
         NullableEnumArg<FeedbackState>(null, values: FeedbackState.values),
       )!,
       this.accentArg = $initArg(
         'accent',
         accent,
         EnumArg<StratumFeedbackAccent>(
           StratumFeedbackAccent.light,
           values: StratumFeedbackAccent.values,
         ),
       )!,
       this.layoutArg = $initArg(
         'layout',
         layout,
         EnumArg<StratumToastLayout>(
           StratumToastLayout.inline,
           values: StratumToastLayout.values,
         ),
       )!,
       this.sizeArg = $initArg(
         'size',
         size,
         NullableEnumArg<WidgetSize>(null, values: WidgetSize.values),
       )!,
       this.primaryActionArg = $initArg('primaryAction', primaryAction, null)!,
       this.secondaryActionArg = $initArg(
         'secondaryAction',
         secondaryAction,
         null,
       )!,
       this.linkArg = $initArg('link', link, null)!,
       this.placementArg = $initArg('placement', placement, null)!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!;

  InlineToastKnobsArgs.fixed({
    SlotPreset child = SlotPreset.slot,
    required Preset<Widget Function(BuildContext, StratumToastNotice)> builder,
    required Preset<String> closeButtonLabel,
    required Preset<Map<FeedbackState, String>> kindLabels,
    required Preset<List<SingleActivator>> focusShortcuts,
    required Preset<String> focusShortcutHint,
    required RequiredPreset<String> message,
    required Preset<String> title,
    FeedbackState? kind = null,
    StratumFeedbackAccent accent = StratumFeedbackAccent.light,
    StratumToastLayout layout = StratumToastLayout.inline,
    WidgetSize? size = null,
    required Preset<StratumFeedbackAction> primaryAction,
    required Preset<StratumFeedbackAction> secondaryAction,
    required Preset<StratumFeedbackLink> link,
    required Preset<StratumToastPlacement> placement,
    required Preset<WidgetStyle> customStyle,
  }) : this.childArg = $initArg('child', Arg.fixed(child), null)!,
       this.builderArg = $initArg('builder', Arg.fixed(builder), null)!,
       this.closeButtonLabelArg = $initArg(
         'closeButtonLabel',
         Arg.fixed(closeButtonLabel),
         null,
       )!,
       this.kindLabelsArg = $initArg(
         'kindLabels',
         Arg.fixed(kindLabels),
         null,
       )!,
       this.focusShortcutsArg = $initArg(
         'focusShortcuts',
         Arg.fixed(focusShortcuts),
         null,
       )!,
       this.focusShortcutHintArg = $initArg(
         'focusShortcutHint',
         Arg.fixed(focusShortcutHint),
         null,
       )!,
       this.messageArg = $initArg('message', Arg.fixed(message), null)!,
       this.titleArg = $initArg('title', Arg.fixed(title), null)!,
       this.kindArg = $initArg(
         'kind',
         kind == null ? null : Arg.fixed(kind),
         null,
       ),
       this.accentArg = $initArg('accent', Arg.fixed(accent), null)!,
       this.layoutArg = $initArg('layout', Arg.fixed(layout), null)!,
       this.sizeArg = $initArg(
         'size',
         size == null ? null : Arg.fixed(size),
         null,
       ),
       this.primaryActionArg = $initArg(
         'primaryAction',
         Arg.fixed(primaryAction),
         null,
       )!,
       this.secondaryActionArg = $initArg(
         'secondaryAction',
         Arg.fixed(secondaryAction),
         null,
       )!,
       this.linkArg = $initArg('link', Arg.fixed(link), null)!,
       this.placementArg = $initArg('placement', Arg.fixed(placement), null)!,
       this.customStyleArg = $initArg(
         'customStyle',
         Arg.fixed(customStyle),
         null,
       )!;

  final Arg<SlotPreset> childArg;

  final Arg<Preset<Widget Function(BuildContext, StratumToastNotice)>>
  builderArg;

  final Arg<Preset<String>> closeButtonLabelArg;

  final Arg<Preset<Map<FeedbackState, String>>> kindLabelsArg;

  final Arg<Preset<List<SingleActivator>>> focusShortcutsArg;

  final Arg<Preset<String>> focusShortcutHintArg;

  final Arg<RequiredPreset<String>> messageArg;

  final Arg<Preset<String>> titleArg;

  final Arg<FeedbackState?>? kindArg;

  final Arg<StratumFeedbackAccent> accentArg;

  final Arg<StratumToastLayout> layoutArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<Preset<StratumFeedbackAction>> primaryActionArg;

  final Arg<Preset<StratumFeedbackAction>> secondaryActionArg;

  final Arg<Preset<StratumFeedbackLink>> linkArg;

  final Arg<Preset<StratumToastPlacement>> placementArg;

  final Arg<Preset<WidgetStyle>> customStyleArg;

  SlotPreset get child => childArg.value;

  Preset<Widget Function(BuildContext, StratumToastNotice)> get builder =>
      builderArg.value;

  Preset<String> get closeButtonLabel => closeButtonLabelArg.value;

  Preset<Map<FeedbackState, String>> get kindLabels => kindLabelsArg.value;

  Preset<List<SingleActivator>> get focusShortcuts => focusShortcutsArg.value;

  Preset<String> get focusShortcutHint => focusShortcutHintArg.value;

  RequiredPreset<String> get message => messageArg.value;

  Preset<String> get title => titleArg.value;

  FeedbackState? get kind => kindArg?.value;

  StratumFeedbackAccent get accent => accentArg.value;

  StratumToastLayout get layout => layoutArg.value;

  WidgetSize? get size => sizeArg?.value;

  Preset<StratumFeedbackAction> get primaryAction => primaryActionArg.value;

  Preset<StratumFeedbackAction> get secondaryAction => secondaryActionArg.value;

  Preset<StratumFeedbackLink> get link => linkArg.value;

  Preset<StratumToastPlacement> get placement => placementArg.value;

  Preset<WidgetStyle> get customStyle => customStyleArg.value;

  @override
  List<Arg?> get list => [
    childArg,
    builderArg,
    closeButtonLabelArg,
    kindLabelsArg,
    focusShortcutsArg,
    focusShortcutHintArg,
    messageArg,
    titleArg,
    kindArg,
    accentArg,
    layoutArg,
    sizeArg,
    primaryActionArg,
    secondaryActionArg,
    linkArg,
    placementArg,
    customStyleArg,
  ];
}
