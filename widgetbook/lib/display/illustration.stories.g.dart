// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'illustration.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumIllustration, StoryArgs<StratumIllustration>>;
typedef _Scenario = StratumIllustrationScenario;
typedef _Defaults = StratumIllustrationDefaults;
typedef _Story = StratumIllustrationStory;
typedef _Args = IllustrationKnobsArgs;
final StratumIllustrationComponent =
    Component<StratumIllustration, StoryArgs<StratumIllustration>>(
      name: componentMeta.name ?? 'StratumIllustration',
      path: componentMeta.path ?? 'display',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Draws the file the active theme sets for [name] under `illustrations.files`.

With no size the art draws at its own size, shrunk to fit; one of [width]
and [height] sets that side and the other follows the art's ratio; both fit
the art inside that box. Missing art draws an empty box that screen readers
skip, and a debug build reports the key.''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Responsive..$generatedName = 'Responsive',
        $Accessibility..$generatedName = 'Accessibility',
        $ExampleEmptyState..$generatedName = 'ExampleEmptyState',
      ],
    );
typedef StratumIllustrationScenario =
    Scenario<StratumIllustration, IllustrationKnobsArgs>;
typedef StratumIllustrationDefaults =
    Defaults<StratumIllustration, IllustrationKnobsArgs>;

class StratumIllustrationStory
    extends Story<StratumIllustration, IllustrationKnobsArgs> {
  StratumIllustrationStory({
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

class IllustrationKnobsArgs extends StoryArgs<StratumIllustration> {
  IllustrationKnobsArgs({
    required Arg<RequiredPreset<StratumIllustrationName>> name,
    required Arg<Preset<double>> width,
    required Arg<Preset<String>> semanticLabel,
  }) : this.nameArg = $initArg('name', name, null)!,
       this.widthArg = $initArg('width', width, null)!,
       this.semanticLabelArg = $initArg('semanticLabel', semanticLabel, null)!;

  IllustrationKnobsArgs.fixed({
    required RequiredPreset<StratumIllustrationName> name,
    required Preset<double> width,
    required Preset<String> semanticLabel,
  }) : this.nameArg = $initArg('name', Arg.fixed(name), null)!,
       this.widthArg = $initArg('width', Arg.fixed(width), null)!,
       this.semanticLabelArg = $initArg(
         'semanticLabel',
         Arg.fixed(semanticLabel),
         null,
       )!;

  final Arg<RequiredPreset<StratumIllustrationName>> nameArg;

  final Arg<Preset<double>> widthArg;

  final Arg<Preset<String>> semanticLabelArg;

  RequiredPreset<StratumIllustrationName> get name => nameArg.value;

  Preset<double> get width => widthArg.value;

  Preset<String> get semanticLabel => semanticLabelArg.value;

  @override
  List<Arg?> get list => [nameArg, widthArg, semanticLabelArg];
}
