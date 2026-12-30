// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'marketing_modal.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumMarketingModal, StoryArgs<StratumMarketingModal>>;
typedef _Scenario = StratumMarketingModalScenario;
typedef _Defaults = StratumMarketingModalDefaults;
typedef _Story = StratumMarketingModalStory;
typedef _Args = MarketingModalKnobsArgs;
final StratumMarketingModalComponent =
    Component<StratumMarketingModal, StoryArgs<StratumMarketingModal>>(
      name: componentMeta.name ?? 'StratumMarketingModal',
      path: componentMeta.path ?? 'feedback',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Delivers one promotional message, over the page or as a card in it.

Also called: Promo modal, Announcement. It draws a graphic, the [title], the
[description], [content] below them, then its buttons, or [actions] in their
place. With a [textInput], the field and the primary button stand in the
buttons' place. The graphic is the one slot passed among [icon],
[illustration], and [media]; with none, a lightbulb in the brand circle.

[showMarketingModal] opens it over the page on a [ModalLayout]: a centered
modal on a wide window, else a floating or a bottom sheet. A sheet draws the
graphic on top whatever [position] says, with [media] at its top edge under
the handle, and shares the button row in equal parts. A centered one with
its graphic at the start or end and less room than that needs takes the
whole look of [StratumMarketingModalPosition.top].

Over the page, focus starts on the first button that can take it: primary,
secondary, tertiary, each one whose style is destructive only after all the
others. With no such button it starts on the first other control, else on
the modal itself, and never on the [textInput]. In a modal so long that this
would scroll the title away, it rests on the modal itself. A screen reader
reads a dialog named by the [title] and then the [description]; the show
call's own label replaces the title.

In a page, it is a card on the surface of the centered modal that fills its
parent up to the width of its look, moves no focus, and announces nothing.
Inside another modal layout, such as a pushed page, it draws its content
alone, and that layout's close button and size apply.

It reports no intrinsic size, so it cannot sit under [IntrinsicWidth] or
[IntrinsicHeight]. Over [media] the close button and the handle take the
media ground look of what lies under them, with no ground from the app: the
strong look while [media] is a `StratumImage` or `StratumVideo` that loads
or has failed, or has drawn nothing. What an [Image]'s own builders draw is
read as the media.

## Use when

- A new feature or an upgrade offer is announced at a natural pause

## Don't use when

- The message reports an error, a warning, or a system status; use an alert
  instead
- The user must decide before going on; use an alert modal instead''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumMarketingModalScenario =
    Scenario<StratumMarketingModal, MarketingModalKnobsArgs>;
typedef StratumMarketingModalDefaults =
    Defaults<StratumMarketingModal, MarketingModalKnobsArgs>;

class StratumMarketingModalStory
    extends Story<StratumMarketingModal, MarketingModalKnobsArgs> {
  StratumMarketingModalStory({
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

class MarketingModalKnobsArgs extends StoryArgs<StratumMarketingModal> {
  MarketingModalKnobsArgs({
    required Arg<RequiredPreset<String>> title,
    required Arg<RequiredPreset<String>> description,
    Arg<SlotPreset>? content,
    Arg<SlotPreset>? icon,
    Arg<SlotPreset>? illustration,
    required Arg<Preset<Widget>> media,
    Arg<StratumMarketingModalPosition>? position,
    required Arg<Preset<StratumButton>> primaryButton,
    required Arg<Preset<StratumButton>> secondaryButton,
    required Arg<Preset<StratumButton>> tertiaryButton,
    required Arg<Preset<StratumTextInput>> textInput,
    Arg<SlotPreset>? actions,
    Arg<StratumBottomActionsPosition?>? actionsPosition,
    Arg<bool>? showClose,
    required Arg<Preset<StratumModalCloseButtonCustomStyle>> closeButtonStyle,
    Arg<ModalLayoutSize?>? layoutSize,
    Arg<ThemeMode?>? themeMode,
    required Arg<Preset<ModalLayoutCustomStyle>> customStyle,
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
       this.mediaArg = $initArg('media', media, null)!,
       this.positionArg = $initArg(
         'position',
         position,
         EnumArg<StratumMarketingModalPosition>(
           StratumMarketingModalPosition.start,
           values: StratumMarketingModalPosition.values,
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
       this.textInputArg = $initArg('textInput', textInput, null)!,
       this.actionsArg = $initArg(
         'actions',
         actions,
         EnumArg<SlotPreset>(SlotPreset.none, values: SlotPreset.values),
       )!,
       this.actionsPositionArg = $initArg(
         'actionsPosition',
         actionsPosition,
         NullableEnumArg<StratumBottomActionsPosition>(
           null,
           values: StratumBottomActionsPosition.values,
         ),
       )!,
       this.showCloseArg = $initArg('showClose', showClose, BoolArg(true))!,
       this.closeButtonStyleArg = $initArg(
         'closeButtonStyle',
         closeButtonStyle,
         null,
       )!,
       this.layoutSizeArg = $initArg(
         'layoutSize',
         layoutSize,
         NullableEnumArg<ModalLayoutSize>(null, values: ModalLayoutSize.values),
       )!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode,
         NullableEnumArg<ThemeMode>(null, values: ThemeMode.values),
       )!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!;

  MarketingModalKnobsArgs.fixed({
    required RequiredPreset<String> title,
    required RequiredPreset<String> description,
    SlotPreset content = SlotPreset.none,
    SlotPreset icon = SlotPreset.none,
    SlotPreset illustration = SlotPreset.none,
    required Preset<Widget> media,
    StratumMarketingModalPosition position =
        StratumMarketingModalPosition.start,
    required Preset<StratumButton> primaryButton,
    required Preset<StratumButton> secondaryButton,
    required Preset<StratumButton> tertiaryButton,
    required Preset<StratumTextInput> textInput,
    SlotPreset actions = SlotPreset.none,
    StratumBottomActionsPosition? actionsPosition = null,
    bool showClose = true,
    required Preset<StratumModalCloseButtonCustomStyle> closeButtonStyle,
    ModalLayoutSize? layoutSize = null,
    ThemeMode? themeMode = null,
    required Preset<ModalLayoutCustomStyle> customStyle,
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
       this.mediaArg = $initArg('media', Arg.fixed(media), null)!,
       this.positionArg = $initArg('position', Arg.fixed(position), null)!,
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
       this.textInputArg = $initArg('textInput', Arg.fixed(textInput), null)!,
       this.actionsArg = $initArg('actions', Arg.fixed(actions), null)!,
       this.actionsPositionArg = $initArg(
         'actionsPosition',
         actionsPosition == null ? null : Arg.fixed(actionsPosition),
         null,
       ),
       this.showCloseArg = $initArg('showClose', Arg.fixed(showClose), null)!,
       this.closeButtonStyleArg = $initArg(
         'closeButtonStyle',
         Arg.fixed(closeButtonStyle),
         null,
       )!,
       this.layoutSizeArg = $initArg(
         'layoutSize',
         layoutSize == null ? null : Arg.fixed(layoutSize),
         null,
       ),
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode == null ? null : Arg.fixed(themeMode),
         null,
       ),
       this.customStyleArg = $initArg(
         'customStyle',
         Arg.fixed(customStyle),
         null,
       )!;

  final Arg<RequiredPreset<String>> titleArg;

  final Arg<RequiredPreset<String>> descriptionArg;

  final Arg<SlotPreset> contentArg;

  final Arg<SlotPreset> iconArg;

  final Arg<SlotPreset> illustrationArg;

  final Arg<Preset<Widget>> mediaArg;

  final Arg<StratumMarketingModalPosition> positionArg;

  final Arg<Preset<StratumButton>> primaryButtonArg;

  final Arg<Preset<StratumButton>> secondaryButtonArg;

  final Arg<Preset<StratumButton>> tertiaryButtonArg;

  final Arg<Preset<StratumTextInput>> textInputArg;

  final Arg<SlotPreset> actionsArg;

  final Arg<StratumBottomActionsPosition?>? actionsPositionArg;

  final Arg<bool> showCloseArg;

  final Arg<Preset<StratumModalCloseButtonCustomStyle>> closeButtonStyleArg;

  final Arg<ModalLayoutSize?>? layoutSizeArg;

  final Arg<ThemeMode?>? themeModeArg;

  final Arg<Preset<ModalLayoutCustomStyle>> customStyleArg;

  RequiredPreset<String> get title => titleArg.value;

  RequiredPreset<String> get description => descriptionArg.value;

  SlotPreset get content => contentArg.value;

  SlotPreset get icon => iconArg.value;

  SlotPreset get illustration => illustrationArg.value;

  Preset<Widget> get media => mediaArg.value;

  StratumMarketingModalPosition get position => positionArg.value;

  Preset<StratumButton> get primaryButton => primaryButtonArg.value;

  Preset<StratumButton> get secondaryButton => secondaryButtonArg.value;

  Preset<StratumButton> get tertiaryButton => tertiaryButtonArg.value;

  Preset<StratumTextInput> get textInput => textInputArg.value;

  SlotPreset get actions => actionsArg.value;

  StratumBottomActionsPosition? get actionsPosition =>
      actionsPositionArg?.value;

  bool get showClose => showCloseArg.value;

  Preset<StratumModalCloseButtonCustomStyle> get closeButtonStyle =>
      closeButtonStyleArg.value;

  ModalLayoutSize? get layoutSize => layoutSizeArg?.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  Preset<ModalLayoutCustomStyle> get customStyle => customStyleArg.value;

  @override
  List<Arg?> get list => [
    titleArg,
    descriptionArg,
    contentArg,
    iconArg,
    illustrationArg,
    mediaArg,
    positionArg,
    primaryButtonArg,
    secondaryButtonArg,
    tertiaryButtonArg,
    textInputArg,
    actionsArg,
    actionsPositionArg,
    showCloseArg,
    closeButtonStyleArg,
    layoutSizeArg,
    themeModeArg,
    customStyleArg,
  ];
}
