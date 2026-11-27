// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'flags.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<FlagsPage, StoryArgs<FlagsPage>>;
typedef _Scenario = FlagsPageScenario;
typedef _Defaults = FlagsPageDefaults;
typedef _Story = FlagsPageStory;
typedef _Args = FlagsKnobsArgs;
final FlagsPageComponent = Component<FlagsPage, StoryArgs<FlagsPage>>(
  name: componentMeta.name ?? 'FlagsPage',
  path: componentMeta.path ?? 'display',
  docsBuilder: componentMeta.docsBuilder,
  docComment: r'''Lists every flag of the Figma file, each placed with `StratumArtworkImage`
and named on its tile, above a field that keeps only the tiles whose Thai
name, English name, or code holds the typed text.

Draws each flag in [shape]. A null [size] leaves the artwork's default size
in charge.''',
  stories: [$Grid..$generatedName = 'Grid'],
);
typedef FlagsPageScenario = Scenario<FlagsPage, FlagsKnobsArgs>;
typedef FlagsPageDefaults = Defaults<FlagsPage, FlagsKnobsArgs>;

class FlagsPageStory extends Story<FlagsPage, FlagsKnobsArgs> {
  FlagsPageStory({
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

class FlagsKnobsArgs extends StoryArgs<FlagsPage> {
  FlagsKnobsArgs({Arg<FlagShape>? shape, required Arg<Preset<double>> size})
    : this.shapeArg = $initArg(
        'shape',
        shape,
        EnumArg<FlagShape>(FlagShape.circle, values: FlagShape.values),
      )!,
      this.sizeArg = $initArg('size', size, null)!;

  FlagsKnobsArgs.fixed({
    FlagShape shape = FlagShape.circle,
    required Preset<double> size,
  }) : this.shapeArg = $initArg('shape', Arg.fixed(shape), null)!,
       this.sizeArg = $initArg('size', Arg.fixed(size), null)!;

  final Arg<FlagShape> shapeArg;

  final Arg<Preset<double>> sizeArg;

  FlagShape get shape => shapeArg.value;

  Preset<double> get size => sizeArg.value;

  @override
  List<Arg?> get list => [shapeArg, sizeArg];
}
