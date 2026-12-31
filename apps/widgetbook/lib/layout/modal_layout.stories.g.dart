// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'modal_layout.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<ModalLayout, StoryArgs<ModalLayout>>;
typedef _Scenario = ModalLayoutScenario;
typedef _Defaults = ModalLayoutDefaults;
typedef _Story = ModalLayoutStory;
typedef _Args = ModalLayoutKnobsArgs;
final ModalLayoutComponent = Component<ModalLayout, StoryArgs<ModalLayout>>(
  name: componentMeta.name ?? 'ModalLayout',
  path: componentMeta.path ?? 'layout',
  docsBuilder: componentMeta.docsBuilder,
  docComment: r'''The slot widget of a sheet or a modal: an optional
[top], an optional [tab], and a required [body], in that order, on a surface
drawn from theme tokens.

A bottom sheet and a floating sheet show a drag handle above the slots,
and the centered modal shows a close button at the surface's top end
corner unless [showClose] is false. The handle's tap target is the
platform's minimum tap size centered on the pill, above the slots, so it
takes a tap on the top center of the first slot. A route that turns drag
dismissal off leaves the handle as decoration with no tap, node, or Tab
stop. A route whose scrim tap dismisses it keeps the handle for dragging
while some scrim is left to tap: a pointer tap on the handle does nothing
there, while Enter or Space on the focused handle and the
screen reader's dismiss action still close it.
Place it inline in a page, where it draws no scrim and no route, or show
it through a show function, whose route state it reads where its own
fields are null. Inline with no [onClose], nothing closes: no close
button shows and the handle is decoration that screen readers and Tab
skip. Inside a page of another modal layout it is inline too, with pages of
its own. With a bounded height the [body] takes the height left under the
other slots and, unless [scrollBody] is false, scrolls inside it.

Each part's style layers the theme defaults, then the app-wide
[ModalLayoutCustomStyle] the application registers for [ModalLayout], then
[borderRadius], then [customStyle].

Tab visits [top], [tab], and [body], then the handle on a sheet and the
close button on the modal, whatever their place on screen.

[ModalPages.push] shows a [ModalPage] over these slots in the same
surface; the pages live in the layout's own state, so a parent rebuild
keeps them and a new [key] drops them.

The surface declares the solid color it paints wherever it covers a
system bar's point, and a sheet that a picture starts declares the color
of the picture where that lies under the status bar.''',
  stories: [
    $Playground..$generatedName = 'Playground',
    $Variants..$generatedName = 'Variants',
    $Accessibility..$generatedName = 'Accessibility',
    $Example..$generatedName = 'Example',
  ],
);
typedef ModalLayoutScenario = Scenario<ModalLayout, ModalLayoutKnobsArgs>;
typedef ModalLayoutDefaults = Defaults<ModalLayout, ModalLayoutKnobsArgs>;

class ModalLayoutStory extends Story<ModalLayout, ModalLayoutKnobsArgs> {
  ModalLayoutStory({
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

class ModalLayoutKnobsArgs extends StoryArgs<ModalLayout> {
  ModalLayoutKnobsArgs({
    Arg<SlotPreset>? top,
    Arg<SlotPreset>? tab,
    Arg<SlotPreset>? body,
    Arg<bool>? showClose,
    Arg<bool>? showIndicatorSpace,
    required Arg<Preset<BorderRadiusGeometry>> borderRadius,
    Arg<bool?>? safeArea,
    Arg<bool?>? reachesTop,
    Arg<bool>? scrollBody,
    Arg<ModalLayoutStyle?>? style,
    Arg<ModalLayoutSize>? size,
    required Arg<Preset<ModalLayoutCustomStyle>> customStyle,
    Arg<bool>? closable,
    Arg<bool>? inverseBackground,
    Arg<bool>? dismissOnDrag,
    Arg<bool>? dismissOnTapOutside,
  }) : this.topArg = $initArg(
         'top',
         top,
         EnumArg<SlotPreset>(SlotPreset.slot, values: SlotPreset.values),
       )!,
       this.tabArg = $initArg(
         'tab',
         tab,
         EnumArg<SlotPreset>(SlotPreset.slot, values: SlotPreset.values),
       )!,
       this.bodyArg = $initArg(
         'body',
         body,
         EnumArg<SlotPreset>(SlotPreset.slot, values: SlotPreset.values),
       )!,
       this.showCloseArg = $initArg('showClose', showClose, BoolArg(true))!,
       this.showIndicatorSpaceArg = $initArg(
         'showIndicatorSpace',
         showIndicatorSpace,
         BoolArg(true),
       )!,
       this.borderRadiusArg = $initArg('borderRadius', borderRadius, null)!,
       this.safeAreaArg = $initArg(
         'safeArea',
         safeArea,
         NullableBoolArg(null),
       )!,
       this.reachesTopArg = $initArg(
         'reachesTop',
         reachesTop,
         NullableBoolArg(null),
       )!,
       this.scrollBodyArg = $initArg('scrollBody', scrollBody, BoolArg(true))!,
       this.styleArg = $initArg(
         'style',
         style,
         NullableEnumArg<ModalLayoutStyle>(
           null,
           values: ModalLayoutStyle.values,
         ),
       )!,
       this.sizeArg = $initArg(
         'size',
         size,
         EnumArg<ModalLayoutSize>(
           ModalLayoutSize.medium,
           values: ModalLayoutSize.values,
         ),
       )!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!,
       this.closableArg = $initArg('closable', closable, BoolArg(true))!,
       this.inverseBackgroundArg = $initArg(
         'inverseBackground',
         inverseBackground,
         BoolArg(false),
       )!,
       this.dismissOnDragArg = $initArg(
         'dismissOnDrag',
         dismissOnDrag,
         BoolArg(true),
       )!,
       this.dismissOnTapOutsideArg = $initArg(
         'dismissOnTapOutside',
         dismissOnTapOutside,
         BoolArg(true),
       )!;

  ModalLayoutKnobsArgs.fixed({
    SlotPreset top = SlotPreset.slot,
    SlotPreset tab = SlotPreset.slot,
    SlotPreset body = SlotPreset.slot,
    bool showClose = true,
    bool showIndicatorSpace = true,
    required Preset<BorderRadiusGeometry> borderRadius,
    bool? safeArea = null,
    bool? reachesTop = null,
    bool scrollBody = true,
    ModalLayoutStyle? style = null,
    ModalLayoutSize size = ModalLayoutSize.medium,
    required Preset<ModalLayoutCustomStyle> customStyle,
    bool closable = true,
    bool inverseBackground = false,
    bool dismissOnDrag = true,
    bool dismissOnTapOutside = true,
  }) : this.topArg = $initArg('top', Arg.fixed(top), null)!,
       this.tabArg = $initArg('tab', Arg.fixed(tab), null)!,
       this.bodyArg = $initArg('body', Arg.fixed(body), null)!,
       this.showCloseArg = $initArg('showClose', Arg.fixed(showClose), null)!,
       this.showIndicatorSpaceArg = $initArg(
         'showIndicatorSpace',
         Arg.fixed(showIndicatorSpace),
         null,
       )!,
       this.borderRadiusArg = $initArg(
         'borderRadius',
         Arg.fixed(borderRadius),
         null,
       )!,
       this.safeAreaArg = $initArg(
         'safeArea',
         safeArea == null ? null : Arg.fixed(safeArea),
         null,
       ),
       this.reachesTopArg = $initArg(
         'reachesTop',
         reachesTop == null ? null : Arg.fixed(reachesTop),
         null,
       ),
       this.scrollBodyArg = $initArg(
         'scrollBody',
         Arg.fixed(scrollBody),
         null,
       )!,
       this.styleArg = $initArg(
         'style',
         style == null ? null : Arg.fixed(style),
         null,
       ),
       this.sizeArg = $initArg('size', Arg.fixed(size), null)!,
       this.customStyleArg = $initArg(
         'customStyle',
         Arg.fixed(customStyle),
         null,
       )!,
       this.closableArg = $initArg('closable', Arg.fixed(closable), null)!,
       this.inverseBackgroundArg = $initArg(
         'inverseBackground',
         Arg.fixed(inverseBackground),
         null,
       )!,
       this.dismissOnDragArg = $initArg(
         'dismissOnDrag',
         Arg.fixed(dismissOnDrag),
         null,
       )!,
       this.dismissOnTapOutsideArg = $initArg(
         'dismissOnTapOutside',
         Arg.fixed(dismissOnTapOutside),
         null,
       )!;

  final Arg<SlotPreset> topArg;

  final Arg<SlotPreset> tabArg;

  final Arg<SlotPreset> bodyArg;

  final Arg<bool> showCloseArg;

  final Arg<bool> showIndicatorSpaceArg;

  final Arg<Preset<BorderRadiusGeometry>> borderRadiusArg;

  final Arg<bool?>? safeAreaArg;

  final Arg<bool?>? reachesTopArg;

  final Arg<bool> scrollBodyArg;

  final Arg<ModalLayoutStyle?>? styleArg;

  final Arg<ModalLayoutSize> sizeArg;

  final Arg<Preset<ModalLayoutCustomStyle>> customStyleArg;

  final Arg<bool> closableArg;

  final Arg<bool> inverseBackgroundArg;

  final Arg<bool> dismissOnDragArg;

  final Arg<bool> dismissOnTapOutsideArg;

  SlotPreset get top => topArg.value;

  SlotPreset get tab => tabArg.value;

  SlotPreset get body => bodyArg.value;

  bool get showClose => showCloseArg.value;

  bool get showIndicatorSpace => showIndicatorSpaceArg.value;

  Preset<BorderRadiusGeometry> get borderRadius => borderRadiusArg.value;

  bool? get safeArea => safeAreaArg?.value;

  bool? get reachesTop => reachesTopArg?.value;

  bool get scrollBody => scrollBodyArg.value;

  ModalLayoutStyle? get style => styleArg?.value;

  ModalLayoutSize get size => sizeArg.value;

  Preset<ModalLayoutCustomStyle> get customStyle => customStyleArg.value;

  bool get closable => closableArg.value;

  bool get inverseBackground => inverseBackgroundArg.value;

  bool get dismissOnDrag => dismissOnDragArg.value;

  bool get dismissOnTapOutside => dismissOnTapOutsideArg.value;

  @override
  List<Arg?> get list => [
    topArg,
    tabArg,
    bodyArg,
    showCloseArg,
    showIndicatorSpaceArg,
    borderRadiusArg,
    safeAreaArg,
    reachesTopArg,
    scrollBodyArg,
    styleArg,
    sizeArg,
    customStyleArg,
    closableArg,
    inverseBackgroundArg,
    dismissOnDragArg,
    dismissOnTapOutsideArg,
  ];
}
