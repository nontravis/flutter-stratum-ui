// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'circle_avatar.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumCircleAvatar, StoryArgs<StratumCircleAvatar>>;
typedef _Scenario = StratumCircleAvatarScenario;
typedef _Defaults = StratumCircleAvatarDefaults;
typedef _Story = StratumCircleAvatarStory;
typedef _Args = AvatarKnobsArgs;
final StratumCircleAvatarComponent =
    Component<StratumCircleAvatar, StoryArgs<StratumCircleAvatar>>(
      name: componentMeta.name ?? 'StratumCircleAvatar',
      path: componentMeta.path ?? 'display',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Shows one person as a photo or initials in a circle.

The circle means a person; organizations, teams, and bots take
[StratumSquaredAvatar]. The box keeps the side [customSize] or
[size] gives whatever its parent. While [image] loads, and when it fails,
the initials of [name] show on the tint of [color]; with no picture and no
name, a person icon.

A filled avatar of a hue draws its `primary-on-color` initials over the
theme's text shadow. That is a look, not a pass: on most hues the filled
initials fall under 4.5:1 against their fill, as do the gray initials of
the subtle look. Set [customStyle]'s `labelColor` to a color that passes.

## Use when

- Identifying a person in a comment, mention, message, account menu, or
  activity feed

## Don't use when

- The entity is an organization, workspace, team, or bot; use
  [StratumSquaredAvatar] instead
- Several people share one item, such as assignees; use the planned
  AvatarGroup instead
- The picture is content, such as a photo in a card or message; use
  [StratumImage] instead

## Accessibility

- Reads the name, status words, and count as one node; with no name it
  reads the built-in "Avatar"
- [StratumCircleAvatar.decorative] adds no node, for a name already
  beside the avatar
- The initials keep their size at any system text size; the box is fixed
- Never shows a spinner or an error icon: the initials stand in for the
  picture''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumCircleAvatarScenario =
    Scenario<StratumCircleAvatar, AvatarKnobsArgs>;
typedef StratumCircleAvatarDefaults =
    Defaults<StratumCircleAvatar, AvatarKnobsArgs>;

class StratumCircleAvatarStory
    extends Story<StratumCircleAvatar, AvatarKnobsArgs> {
  StratumCircleAvatarStory({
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

class AvatarKnobsArgs extends StoryArgs<StratumCircleAvatar> {
  AvatarKnobsArgs({
    required Arg<Preset<String>> name,
    required Arg<Preset<String>> initials,
    required Arg<Preset<ImageProvider<Object>>> image,
    Arg<StratumAvatarStyle>? style,
    Arg<StratumBadgeColor?>? color,
    Arg<WidgetSize?>? size,
    required Arg<Preset<double>> customSize,
    Arg<StratumBadgeColor?>? statusRingColor,
    Arg<ColorEnum?>? statusDotColor,
    required Arg<Preset<String>> statusLabel,
    Arg<int?>? badgeCount,
    required Arg<Preset<String>> badgeLabel,
    Arg<bool>? decorative,
    Arg<FullWidgetState>? state,
    Arg<bool>? disabled,
    required Arg<Preset<void Function()>> onPressed,
    required Arg<Preset<StratumChipStyle>> customStyle,
    required Arg<Preset<StratumAvatarMetrics>> metrics,
    required Arg<Preset<StratumCounterMetrics>> counterMetrics,
    required Arg<Preset<StratumMediaMetrics>> imageMetrics,
  }) : this.nameArg = $initArg('name', name, null)!,
       this.initialsArg = $initArg('initials', initials, null)!,
       this.imageArg = $initArg('image', image, null)!,
       this.styleArg = $initArg(
         'style',
         style,
         EnumArg<StratumAvatarStyle>(
           StratumAvatarStyle.image,
           values: StratumAvatarStyle.values,
         ),
       )!,
       this.colorArg = $initArg(
         'color',
         color,
         NullableEnumArg<StratumBadgeColor>(
           null,
           values: StratumBadgeColor.values,
         ),
       )!,
       this.sizeArg = $initArg(
         'size',
         size,
         NullableEnumArg<WidgetSize>(null, values: WidgetSize.values),
       )!,
       this.customSizeArg = $initArg('customSize', customSize, null)!,
       this.statusRingColorArg = $initArg(
         'statusRingColor',
         statusRingColor,
         NullableEnumArg<StratumBadgeColor>(
           null,
           values: StratumBadgeColor.values,
         ),
       )!,
       this.statusDotColorArg = $initArg(
         'statusDotColor',
         statusDotColor,
         NullableEnumArg<ColorEnum>(null, values: ColorEnum.values),
       )!,
       this.statusLabelArg = $initArg('statusLabel', statusLabel, null)!,
       this.badgeCountArg = $initArg(
         'badgeCount',
         badgeCount,
         NullableIntArg(null),
       )!,
       this.badgeLabelArg = $initArg('badgeLabel', badgeLabel, null)!,
       this.decorativeArg = $initArg('decorative', decorative, BoolArg(false))!,
       this.stateArg = $initArg(
         'state',
         state,
         EnumArg<FullWidgetState>(
           FullWidgetState.normal,
           values: FullWidgetState.values,
         ),
       )!,
       this.disabledArg = $initArg('disabled', disabled, BoolArg(false))!,
       this.onPressedArg = $initArg('onPressed', onPressed, null)!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!,
       this.metricsArg = $initArg('metrics', metrics, null)!,
       this.counterMetricsArg = $initArg(
         'counterMetrics',
         counterMetrics,
         null,
       )!,
       this.imageMetricsArg = $initArg('imageMetrics', imageMetrics, null)!;

  AvatarKnobsArgs.fixed({
    required Preset<String> name,
    required Preset<String> initials,
    required Preset<ImageProvider<Object>> image,
    StratumAvatarStyle style = StratumAvatarStyle.image,
    StratumBadgeColor? color = null,
    WidgetSize? size = null,
    required Preset<double> customSize,
    StratumBadgeColor? statusRingColor = null,
    ColorEnum? statusDotColor = null,
    required Preset<String> statusLabel,
    int? badgeCount = null,
    required Preset<String> badgeLabel,
    bool decorative = false,
    FullWidgetState state = FullWidgetState.normal,
    bool disabled = false,
    required Preset<void Function()> onPressed,
    required Preset<StratumChipStyle> customStyle,
    required Preset<StratumAvatarMetrics> metrics,
    required Preset<StratumCounterMetrics> counterMetrics,
    required Preset<StratumMediaMetrics> imageMetrics,
  }) : this.nameArg = $initArg('name', Arg.fixed(name), null)!,
       this.initialsArg = $initArg('initials', Arg.fixed(initials), null)!,
       this.imageArg = $initArg('image', Arg.fixed(image), null)!,
       this.styleArg = $initArg('style', Arg.fixed(style), null)!,
       this.colorArg = $initArg(
         'color',
         color == null ? null : Arg.fixed(color),
         null,
       ),
       this.sizeArg = $initArg(
         'size',
         size == null ? null : Arg.fixed(size),
         null,
       ),
       this.customSizeArg = $initArg(
         'customSize',
         Arg.fixed(customSize),
         null,
       )!,
       this.statusRingColorArg = $initArg(
         'statusRingColor',
         statusRingColor == null ? null : Arg.fixed(statusRingColor),
         null,
       ),
       this.statusDotColorArg = $initArg(
         'statusDotColor',
         statusDotColor == null ? null : Arg.fixed(statusDotColor),
         null,
       ),
       this.statusLabelArg = $initArg(
         'statusLabel',
         Arg.fixed(statusLabel),
         null,
       )!,
       this.badgeCountArg = $initArg(
         'badgeCount',
         badgeCount == null ? null : Arg.fixed(badgeCount),
         null,
       ),
       this.badgeLabelArg = $initArg(
         'badgeLabel',
         Arg.fixed(badgeLabel),
         null,
       )!,
       this.decorativeArg = $initArg(
         'decorative',
         Arg.fixed(decorative),
         null,
       )!,
       this.stateArg = $initArg('state', Arg.fixed(state), null)!,
       this.disabledArg = $initArg('disabled', Arg.fixed(disabled), null)!,
       this.onPressedArg = $initArg('onPressed', Arg.fixed(onPressed), null)!,
       this.customStyleArg = $initArg(
         'customStyle',
         Arg.fixed(customStyle),
         null,
       )!,
       this.metricsArg = $initArg('metrics', Arg.fixed(metrics), null)!,
       this.counterMetricsArg = $initArg(
         'counterMetrics',
         Arg.fixed(counterMetrics),
         null,
       )!,
       this.imageMetricsArg = $initArg(
         'imageMetrics',
         Arg.fixed(imageMetrics),
         null,
       )!;

  final Arg<Preset<String>> nameArg;

  final Arg<Preset<String>> initialsArg;

  final Arg<Preset<ImageProvider<Object>>> imageArg;

  final Arg<StratumAvatarStyle> styleArg;

  final Arg<StratumBadgeColor?>? colorArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<Preset<double>> customSizeArg;

  final Arg<StratumBadgeColor?>? statusRingColorArg;

  final Arg<ColorEnum?>? statusDotColorArg;

  final Arg<Preset<String>> statusLabelArg;

  final Arg<int?>? badgeCountArg;

  final Arg<Preset<String>> badgeLabelArg;

  final Arg<bool> decorativeArg;

  final Arg<FullWidgetState> stateArg;

  final Arg<bool> disabledArg;

  final Arg<Preset<void Function()>> onPressedArg;

  final Arg<Preset<StratumChipStyle>> customStyleArg;

  final Arg<Preset<StratumAvatarMetrics>> metricsArg;

  final Arg<Preset<StratumCounterMetrics>> counterMetricsArg;

  final Arg<Preset<StratumMediaMetrics>> imageMetricsArg;

  Preset<String> get name => nameArg.value;

  Preset<String> get initials => initialsArg.value;

  Preset<ImageProvider<Object>> get image => imageArg.value;

  StratumAvatarStyle get style => styleArg.value;

  StratumBadgeColor? get color => colorArg?.value;

  WidgetSize? get size => sizeArg?.value;

  Preset<double> get customSize => customSizeArg.value;

  StratumBadgeColor? get statusRingColor => statusRingColorArg?.value;

  ColorEnum? get statusDotColor => statusDotColorArg?.value;

  Preset<String> get statusLabel => statusLabelArg.value;

  int? get badgeCount => badgeCountArg?.value;

  Preset<String> get badgeLabel => badgeLabelArg.value;

  bool get decorative => decorativeArg.value;

  FullWidgetState get state => stateArg.value;

  bool get disabled => disabledArg.value;

  Preset<void Function()> get onPressed => onPressedArg.value;

  Preset<StratumChipStyle> get customStyle => customStyleArg.value;

  Preset<StratumAvatarMetrics> get metrics => metricsArg.value;

  Preset<StratumCounterMetrics> get counterMetrics => counterMetricsArg.value;

  Preset<StratumMediaMetrics> get imageMetrics => imageMetricsArg.value;

  @override
  List<Arg?> get list => [
    nameArg,
    initialsArg,
    imageArg,
    styleArg,
    colorArg,
    sizeArg,
    customSizeArg,
    statusRingColorArg,
    statusDotColorArg,
    statusLabelArg,
    badgeCountArg,
    badgeLabelArg,
    decorativeArg,
    stateArg,
    disabledArg,
    onPressedArg,
    customStyleArg,
    metricsArg,
    counterMetricsArg,
    imageMetricsArg,
  ];
}
