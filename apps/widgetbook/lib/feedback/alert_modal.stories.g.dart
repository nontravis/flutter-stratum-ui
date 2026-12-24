// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'alert_modal.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<StratumAlertModal, StoryArgs<StratumAlertModal>>;
typedef _Scenario = StratumAlertModalScenario;
typedef _Defaults = StratumAlertModalDefaults;
typedef _Story = StratumAlertModalStory;
typedef _Args = AlertModalKnobsArgs;
final StratumAlertModalComponent =
    Component<StratumAlertModal, StoryArgs<StratumAlertModal>>(
      name: componentMeta.name ?? 'StratumAlertModal',
      path: componentMeta.path ?? 'feedback',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Asks the user to confirm one decision, or to acknowledge one outcome, on a
[ModalLayout].

Also called: Alert dialog, Confirm dialog. It draws a graphic, the [title],
and the [description], or [content] in their place, then its buttons, or
[actions] in theirs. [feedbackState] picks the kind of the graphic's mark,
`positive` when null. A press runs the button's own handler and leaves the
alert open. Inside another modal layout, such as a pushed page, it draws its
content alone, and that layout's close button and size apply.

A modal route opens with the focus on the first button that can take it,
by rank: primary, secondary, tertiary, each one whose style is destructive
only after all the others. With no such button, on the first control of the
content and actions, else on the alert itself. The focused one is scrolled
into view. In an alert so long that this would scroll the title, or the
start of the [content] in its place, away, the focus rests on the alert
itself, nothing scrolls, and Tab goes on in reading order.

In a modal route a screen reader reads it as an alert dialog named by the
[title] and then the [description], also when [content] shows in their
place; the show call's own label replaces the title. It skips the graphic.

While [loading] holds in a modal route, a loading layer covers the
navigator the route is on, the whole window for the root one: no tap, drag,
key, back, or screen reader reaches the alert, and only the app's own
`Navigator.pop` closes it. Focus returns afterwards to the control that held
it, else to where it would go if the alert opened then. An alert drawn in a
page, with no route, draws no loading layer.

When loading ends with a [title] or [description] other than the one it
started with, a screen reader speaks both once.

## Use when

- A destructive or irreversible action needs a confirm before it runs
- The user must acknowledge an outcome that blocks the next step

## Don't use when

- The dialog needs inputs, a list, or more than one decision; use
  [ModalLayout] instead
- The status stays on the page until resolved; use an alert or a toast''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumAlertModalScenario =
    Scenario<StratumAlertModal, AlertModalKnobsArgs>;
typedef StratumAlertModalDefaults =
    Defaults<StratumAlertModal, AlertModalKnobsArgs>;

class StratumAlertModalStory
    extends Story<StratumAlertModal, AlertModalKnobsArgs> {
  StratumAlertModalStory({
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

class AlertModalKnobsArgs extends StoryArgs<StratumAlertModal> {
  AlertModalKnobsArgs({
    required Arg<RequiredPreset<String>> title,
    required Arg<RequiredPreset<String>> description,
    Arg<SlotPreset>? content,
    Arg<SlotPreset>? icon,
    Arg<SlotPreset>? illustration,
    Arg<bool>? showGraphic,
    Arg<StratumAlertModalAlign>? align,
    required Arg<Preset<StratumButton>> primaryButton,
    required Arg<Preset<StratumButton>> secondaryButton,
    required Arg<Preset<StratumButton>> tertiaryButton,
    Arg<SlotPreset>? actions,
    required Arg<Preset<String>> loadingLabel,
    Arg<bool>? showLoadingLabel,
    Arg<StratumAlertModalActionsPosition>? actionsPosition,
    Arg<bool>? showClose,
    Arg<bool>? dismissOnTapOutside,
    Arg<ModalLayoutSize>? layoutSize,
    Arg<FeedbackState?>? feedbackState,
    Arg<bool>? loading,
    Arg<ThemeMode?>? themeMode,
    required Arg<Preset<ModalLayoutStyle>> customStyle,
    Arg<bool>? changedText,
  }) : this.titleArg = $initArg('title', title, null)!,
       this.descriptionArg = $initArg('description', description, null)!,
       this.contentArg = $initArg(
         'content',
         content,
         EnumArg<SlotPreset>(SlotPreset.none, values: SlotPreset.values),
       )!,
       this.iconArg = $initArg(
         'icon',
         icon,
         EnumArg<SlotPreset>(SlotPreset.none, values: SlotPreset.values),
       )!,
       this.illustrationArg = $initArg(
         'illustration',
         illustration,
         EnumArg<SlotPreset>(SlotPreset.none, values: SlotPreset.values),
       )!,
       this.showGraphicArg = $initArg(
         'showGraphic',
         showGraphic,
         BoolArg(true),
       )!,
       this.alignArg = $initArg(
         'align',
         align,
         EnumArg<StratumAlertModalAlign>(
           StratumAlertModalAlign.center,
           values: StratumAlertModalAlign.values,
         ),
       )!,
       this.primaryButtonArg = $initArg('primaryButton', primaryButton, null)!,
       this.secondaryButtonArg = $initArg(
         'secondaryButton',
         secondaryButton,
         null,
       )!,
       this.tertiaryButtonArg = $initArg(
         'tertiaryButton',
         tertiaryButton,
         null,
       )!,
       this.actionsArg = $initArg(
         'actions',
         actions,
         EnumArg<SlotPreset>(SlotPreset.none, values: SlotPreset.values),
       )!,
       this.loadingLabelArg = $initArg('loadingLabel', loadingLabel, null)!,
       this.showLoadingLabelArg = $initArg(
         'showLoadingLabel',
         showLoadingLabel,
         BoolArg(true),
       )!,
       this.actionsPositionArg = $initArg(
         'actionsPosition',
         actionsPosition,
         EnumArg<StratumAlertModalActionsPosition>(
           StratumAlertModalActionsPosition.fullWidth,
           values: StratumAlertModalActionsPosition.values,
         ),
       )!,
       this.showCloseArg = $initArg('showClose', showClose, BoolArg(true))!,
       this.dismissOnTapOutsideArg = $initArg(
         'dismissOnTapOutside',
         dismissOnTapOutside,
         BoolArg(false),
       )!,
       this.layoutSizeArg = $initArg(
         'layoutSize',
         layoutSize,
         EnumArg<ModalLayoutSize>(
           ModalLayoutSize.medium,
           values: ModalLayoutSize.values,
         ),
       )!,
       this.feedbackStateArg = $initArg(
         'feedbackState',
         feedbackState,
         NullableEnumArg<FeedbackState>(null, values: FeedbackState.values),
       )!,
       this.loadingArg = $initArg('loading', loading, BoolArg(false))!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode,
         NullableEnumArg<ThemeMode>(null, values: ThemeMode.values),
       )!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!,
       this.changedTextArg = $initArg(
         'changedText',
         changedText,
         BoolArg(false),
       )!;

  AlertModalKnobsArgs.fixed({
    required RequiredPreset<String> title,
    required RequiredPreset<String> description,
    SlotPreset content = SlotPreset.none,
    SlotPreset icon = SlotPreset.none,
    SlotPreset illustration = SlotPreset.none,
    bool showGraphic = true,
    StratumAlertModalAlign align = StratumAlertModalAlign.center,
    required Preset<StratumButton> primaryButton,
    required Preset<StratumButton> secondaryButton,
    required Preset<StratumButton> tertiaryButton,
    SlotPreset actions = SlotPreset.none,
    required Preset<String> loadingLabel,
    bool showLoadingLabel = true,
    StratumAlertModalActionsPosition actionsPosition =
        StratumAlertModalActionsPosition.fullWidth,
    bool showClose = true,
    bool dismissOnTapOutside = false,
    ModalLayoutSize layoutSize = ModalLayoutSize.medium,
    FeedbackState? feedbackState = null,
    bool loading = false,
    ThemeMode? themeMode = null,
    required Preset<ModalLayoutStyle> customStyle,
    bool changedText = false,
  }) : this.titleArg = $initArg('title', Arg.fixed(title), null)!,
       this.descriptionArg = $initArg(
         'description',
         Arg.fixed(description),
         null,
       )!,
       this.contentArg = $initArg('content', Arg.fixed(content), null)!,
       this.iconArg = $initArg('icon', Arg.fixed(icon), null)!,
       this.illustrationArg = $initArg(
         'illustration',
         Arg.fixed(illustration),
         null,
       )!,
       this.showGraphicArg = $initArg(
         'showGraphic',
         Arg.fixed(showGraphic),
         null,
       )!,
       this.alignArg = $initArg('align', Arg.fixed(align), null)!,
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
       this.tertiaryButtonArg = $initArg(
         'tertiaryButton',
         Arg.fixed(tertiaryButton),
         null,
       )!,
       this.actionsArg = $initArg('actions', Arg.fixed(actions), null)!,
       this.loadingLabelArg = $initArg(
         'loadingLabel',
         Arg.fixed(loadingLabel),
         null,
       )!,
       this.showLoadingLabelArg = $initArg(
         'showLoadingLabel',
         Arg.fixed(showLoadingLabel),
         null,
       )!,
       this.actionsPositionArg = $initArg(
         'actionsPosition',
         Arg.fixed(actionsPosition),
         null,
       )!,
       this.showCloseArg = $initArg('showClose', Arg.fixed(showClose), null)!,
       this.dismissOnTapOutsideArg = $initArg(
         'dismissOnTapOutside',
         Arg.fixed(dismissOnTapOutside),
         null,
       )!,
       this.layoutSizeArg = $initArg(
         'layoutSize',
         Arg.fixed(layoutSize),
         null,
       )!,
       this.feedbackStateArg = $initArg(
         'feedbackState',
         feedbackState == null ? null : Arg.fixed(feedbackState),
         null,
       ),
       this.loadingArg = $initArg('loading', Arg.fixed(loading), null)!,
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
       this.changedTextArg = $initArg(
         'changedText',
         Arg.fixed(changedText),
         null,
       )!;

  final Arg<RequiredPreset<String>> titleArg;

  final Arg<RequiredPreset<String>> descriptionArg;

  final Arg<SlotPreset> contentArg;

  final Arg<SlotPreset> iconArg;

  final Arg<SlotPreset> illustrationArg;

  final Arg<bool> showGraphicArg;

  final Arg<StratumAlertModalAlign> alignArg;

  final Arg<Preset<StratumButton>> primaryButtonArg;

  final Arg<Preset<StratumButton>> secondaryButtonArg;

  final Arg<Preset<StratumButton>> tertiaryButtonArg;

  final Arg<SlotPreset> actionsArg;

  final Arg<Preset<String>> loadingLabelArg;

  final Arg<bool> showLoadingLabelArg;

  final Arg<StratumAlertModalActionsPosition> actionsPositionArg;

  final Arg<bool> showCloseArg;

  final Arg<bool> dismissOnTapOutsideArg;

  final Arg<ModalLayoutSize> layoutSizeArg;

  final Arg<FeedbackState?>? feedbackStateArg;

  final Arg<bool> loadingArg;

  final Arg<ThemeMode?>? themeModeArg;

  final Arg<Preset<ModalLayoutStyle>> customStyleArg;

  final Arg<bool> changedTextArg;

  RequiredPreset<String> get title => titleArg.value;

  RequiredPreset<String> get description => descriptionArg.value;

  SlotPreset get content => contentArg.value;

  SlotPreset get icon => iconArg.value;

  SlotPreset get illustration => illustrationArg.value;

  bool get showGraphic => showGraphicArg.value;

  StratumAlertModalAlign get align => alignArg.value;

  Preset<StratumButton> get primaryButton => primaryButtonArg.value;

  Preset<StratumButton> get secondaryButton => secondaryButtonArg.value;

  Preset<StratumButton> get tertiaryButton => tertiaryButtonArg.value;

  SlotPreset get actions => actionsArg.value;

  Preset<String> get loadingLabel => loadingLabelArg.value;

  bool get showLoadingLabel => showLoadingLabelArg.value;

  StratumAlertModalActionsPosition get actionsPosition =>
      actionsPositionArg.value;

  bool get showClose => showCloseArg.value;

  bool get dismissOnTapOutside => dismissOnTapOutsideArg.value;

  ModalLayoutSize get layoutSize => layoutSizeArg.value;

  FeedbackState? get feedbackState => feedbackStateArg?.value;

  bool get loading => loadingArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  Preset<ModalLayoutStyle> get customStyle => customStyleArg.value;

  bool get changedText => changedTextArg.value;

  @override
  List<Arg?> get list => [
    titleArg,
    descriptionArg,
    contentArg,
    iconArg,
    illustrationArg,
    showGraphicArg,
    alignArg,
    primaryButtonArg,
    secondaryButtonArg,
    tertiaryButtonArg,
    actionsArg,
    loadingLabelArg,
    showLoadingLabelArg,
    actionsPositionArg,
    showCloseArg,
    dismissOnTapOutsideArg,
    layoutSizeArg,
    feedbackStateArg,
    loadingArg,
    themeModeArg,
    customStyleArg,
    changedTextArg,
  ];
}
