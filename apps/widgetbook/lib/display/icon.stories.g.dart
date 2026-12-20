// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'icon.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<StratumIcon, StoryArgs<StratumIcon>>;
typedef _Scenario = StratumIconScenario;
typedef _Defaults = StratumIconDefaults;
typedef _Story = StratumIconStory;
typedef _Args = IconKnobsArgs;
final StratumIconComponent = Component<StratumIcon, StoryArgs<StratumIcon>>(
  name: componentMeta.name ?? 'StratumIcon',
  path: componentMeta.path ?? 'display',
  docsBuilder: componentMeta.docsBuilder,
  docComment:
      r'''Shows a glyph, an emoji, or a short code in a sized, styled tile.

It leads a list or menu row, or stands in for a country where a real flag
is not wanted. The box keeps the side of its step, or of [customSize],
whatever its parent or the text scale.

## Use when

- Leading a list or menu row with a small visual before its label
- A glyph needs a tinted or filled tile to stand out, such as a settings
  category

## Don't use when

- A bare glyph sits next to text; place the glyph alone

## Accessibility

- The glyph is never read on its own; [label] stands for the tile
- [StratumIcon.decorative] adds no node, for a row that already names it
- The tile takes no tap, focus, or hover; the row that holds it owns them''',
  stories: [
    $Playground..$generatedName = 'Playground',
    $Variants..$generatedName = 'Variants',
    $Accessibility..$generatedName = 'Accessibility',
    $Example..$generatedName = 'Example',
  ],
);
typedef StratumIconScenario = Scenario<StratumIcon, IconKnobsArgs>;
typedef StratumIconDefaults = Defaults<StratumIcon, IconKnobsArgs>;

class StratumIconStory extends Story<StratumIcon, IconKnobsArgs> {
  StratumIconStory({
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

class IconKnobsArgs extends StoryArgs<StratumIcon> {
  IconKnobsArgs({
    Arg<IconContentKind>? content,
    required Arg<RequiredPreset<String>> label,
    Arg<StratumIconStyle>? style,
    Arg<WidgetSize?>? size,
    required Arg<Preset<double>> customSize,
    required Arg<Preset<StratumIconCustomStyle>> customStyle,
    required Arg<Preset<StratumIconMetrics>> metrics,
    required Arg<RequiredPreset<IconData>> glyph,
    required Arg<Preset<IconData>> filledGlyph,
    required Arg<RequiredPreset<String>> emoji,
    required Arg<RequiredPreset<String>> initials,
    required Arg<Preset<ImageProvider<Object>>> image,
    Arg<StratumBadgeColor>? avatarColor,
    Arg<bool>? decorative,
  }) : this.contentArg = $initArg(
         'content',
         content,
         EnumArg<IconContentKind>(
           IconContentKind.glyph,
           values: IconContentKind.values,
         ),
       )!,
       this.labelArg = $initArg('label', label, null)!,
       this.styleArg = $initArg(
         'style',
         style,
         EnumArg<StratumIconStyle>(
           StratumIconStyle.ghost,
           values: StratumIconStyle.values,
         ),
       )!,
       this.sizeArg = $initArg(
         'size',
         size,
         NullableEnumArg<WidgetSize>(null, values: WidgetSize.values),
       )!,
       this.customSizeArg = $initArg('customSize', customSize, null)!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!,
       this.metricsArg = $initArg('metrics', metrics, null)!,
       this.glyphArg = $initArg('glyph', glyph, null)!,
       this.filledGlyphArg = $initArg('filledGlyph', filledGlyph, null)!,
       this.emojiArg = $initArg('emoji', emoji, null)!,
       this.initialsArg = $initArg('initials', initials, null)!,
       this.imageArg = $initArg('image', image, null)!,
       this.avatarColorArg = $initArg(
         'avatarColor',
         avatarColor,
         EnumArg<StratumBadgeColor>(
           StratumBadgeColor.blue,
           values: StratumBadgeColor.values,
         ),
       )!,
       this.decorativeArg = $initArg('decorative', decorative, BoolArg(false))!;

  IconKnobsArgs.fixed({
    IconContentKind content = IconContentKind.glyph,
    required RequiredPreset<String> label,
    StratumIconStyle style = StratumIconStyle.ghost,
    WidgetSize? size = null,
    required Preset<double> customSize,
    required Preset<StratumIconCustomStyle> customStyle,
    required Preset<StratumIconMetrics> metrics,
    required RequiredPreset<IconData> glyph,
    required Preset<IconData> filledGlyph,
    required RequiredPreset<String> emoji,
    required RequiredPreset<String> initials,
    required Preset<ImageProvider<Object>> image,
    StratumBadgeColor avatarColor = StratumBadgeColor.blue,
    bool decorative = false,
  }) : this.contentArg = $initArg('content', Arg.fixed(content), null)!,
       this.labelArg = $initArg('label', Arg.fixed(label), null)!,
       this.styleArg = $initArg('style', Arg.fixed(style), null)!,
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
       this.customStyleArg = $initArg(
         'customStyle',
         Arg.fixed(customStyle),
         null,
       )!,
       this.metricsArg = $initArg('metrics', Arg.fixed(metrics), null)!,
       this.glyphArg = $initArg('glyph', Arg.fixed(glyph), null)!,
       this.filledGlyphArg = $initArg(
         'filledGlyph',
         Arg.fixed(filledGlyph),
         null,
       )!,
       this.emojiArg = $initArg('emoji', Arg.fixed(emoji), null)!,
       this.initialsArg = $initArg('initials', Arg.fixed(initials), null)!,
       this.imageArg = $initArg('image', Arg.fixed(image), null)!,
       this.avatarColorArg = $initArg(
         'avatarColor',
         Arg.fixed(avatarColor),
         null,
       )!,
       this.decorativeArg = $initArg(
         'decorative',
         Arg.fixed(decorative),
         null,
       )!;

  final Arg<IconContentKind> contentArg;

  final Arg<RequiredPreset<String>> labelArg;

  final Arg<StratumIconStyle> styleArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<Preset<double>> customSizeArg;

  final Arg<Preset<StratumIconCustomStyle>> customStyleArg;

  final Arg<Preset<StratumIconMetrics>> metricsArg;

  final Arg<RequiredPreset<IconData>> glyphArg;

  final Arg<Preset<IconData>> filledGlyphArg;

  final Arg<RequiredPreset<String>> emojiArg;

  final Arg<RequiredPreset<String>> initialsArg;

  final Arg<Preset<ImageProvider<Object>>> imageArg;

  final Arg<StratumBadgeColor> avatarColorArg;

  final Arg<bool> decorativeArg;

  IconContentKind get content => contentArg.value;

  RequiredPreset<String> get label => labelArg.value;

  StratumIconStyle get style => styleArg.value;

  WidgetSize? get size => sizeArg?.value;

  Preset<double> get customSize => customSizeArg.value;

  Preset<StratumIconCustomStyle> get customStyle => customStyleArg.value;

  Preset<StratumIconMetrics> get metrics => metricsArg.value;

  RequiredPreset<IconData> get glyph => glyphArg.value;

  Preset<IconData> get filledGlyph => filledGlyphArg.value;

  RequiredPreset<String> get emoji => emojiArg.value;

  RequiredPreset<String> get initials => initialsArg.value;

  Preset<ImageProvider<Object>> get image => imageArg.value;

  StratumBadgeColor get avatarColor => avatarColorArg.value;

  bool get decorative => decorativeArg.value;

  @override
  List<Arg?> get list => [
    contentArg,
    labelArg,
    styleArg,
    sizeArg,
    customSizeArg,
    customStyleArg,
    metricsArg,
    glyphArg,
    filledGlyphArg,
    emojiArg,
    initialsArg,
    imageArg,
    avatarColorArg,
    decorativeArg,
  ];
}
