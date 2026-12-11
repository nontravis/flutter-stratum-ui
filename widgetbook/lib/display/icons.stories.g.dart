// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'icons.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<IconsPage, StoryArgs<IconsPage>>;
typedef _Scenario = IconsPageScenario;
typedef _Defaults = IconsPageDefaults;
typedef _Story = IconsPageStory;
typedef _Args = IconsKnobsArgs;
final IconsPageComponent = Component<IconsPage, StoryArgs<IconsPage>>(
  name: componentMeta.name ?? 'IconsPage',
  path: componentMeta.path ?? 'display',
  docsBuilder: componentMeta.docsBuilder,
  docComment: r'''Lists every glyph of the Figma icon set, each placed with `Icon`, or with
`StratumDuotoneIcon` in duotone, and named on its tile, above a field that
keeps only the glyphs whose name or Figma keywords hold the typed text.

Draws each tile in [weight]; a null [size] or [color] leaves the theme's
icon look in charge.''',
  stories: [$Grid..$generatedName = 'Grid'],
);
typedef IconsPageScenario = Scenario<IconsPage, IconsKnobsArgs>;
typedef IconsPageDefaults = Defaults<IconsPage, IconsKnobsArgs>;

class IconsPageStory extends Story<IconsPage, IconsKnobsArgs> {
  IconsPageStory({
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

class IconsKnobsArgs extends StoryArgs<IconsPage> {
  IconsKnobsArgs({
    Arg<IconWeight>? weight,
    required Arg<Preset<double>> size,
    required Arg<Preset<Color>> color,
  }) : this.weightArg = $initArg(
         'weight',
         weight,
         EnumArg<IconWeight>(IconWeight.regular, values: IconWeight.values),
       )!,
       this.sizeArg = $initArg('size', size, null)!,
       this.colorArg = $initArg('color', color, null)!;

  IconsKnobsArgs.fixed({
    IconWeight weight = IconWeight.regular,
    required Preset<double> size,
    required Preset<Color> color,
  }) : this.weightArg = $initArg('weight', Arg.fixed(weight), null)!,
       this.sizeArg = $initArg('size', Arg.fixed(size), null)!,
       this.colorArg = $initArg('color', Arg.fixed(color), null)!;

  final Arg<IconWeight> weightArg;

  final Arg<Preset<double>> sizeArg;

  final Arg<Preset<Color>> colorArg;

  IconWeight get weight => weightArg.value;

  Preset<double> get size => sizeArg.value;

  Preset<Color> get color => colorArg.value;

  @override
  List<Arg?> get list => [weightArg, sizeArg, colorArg];
}
