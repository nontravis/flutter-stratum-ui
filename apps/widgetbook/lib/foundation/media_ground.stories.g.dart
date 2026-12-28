// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'media_ground.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<MediaGround, StoryArgs<MediaGround>>;
typedef _Scenario = MediaGroundScenario;
typedef _Defaults = MediaGroundDefaults;
typedef _Story = MediaGroundStory;
typedef _Args = MediaGroundKnobsArgs;
final MediaGroundComponent = Component<MediaGround, StoryArgs<MediaGround>>(
  name: componentMeta.name ?? 'MediaGround',
  path: componentMeta.path ?? 'foundation',
  docsBuilder: componentMeta.docsBuilder,
  docComment: r'''Lays [child] over [media] and gives each component in it a readable look.

The look follows the part of the picture under the component's own box. A
component that appears stays unseen until [media] is read, 250 ms at most,
then fades in. The look is the strong one where [media] was not read by
then, moves, or cannot be read.''',
  stories: [
    $Playground..$generatedName = 'Playground',
    $Variants..$generatedName = 'Variants',
    $Accessibility..$generatedName = 'Accessibility',
    $Example..$generatedName = 'Example',
  ],
);
typedef MediaGroundScenario = Scenario<MediaGround, MediaGroundKnobsArgs>;
typedef MediaGroundDefaults = Defaults<MediaGround, MediaGroundKnobsArgs>;

class MediaGroundStory extends Story<MediaGround, MediaGroundKnobsArgs> {
  MediaGroundStory({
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

class MediaGroundKnobsArgs extends StoryArgs<MediaGround> {
  MediaGroundKnobsArgs({
    required Arg<RequiredPreset<Widget>> media,
    required Arg<RequiredPreset<Widget>> child,
  }) : this.mediaArg = $initArg('media', media, null)!,
       this.childArg = $initArg('child', child, null)!;

  MediaGroundKnobsArgs.fixed({
    required RequiredPreset<Widget> media,
    required RequiredPreset<Widget> child,
  }) : this.mediaArg = $initArg('media', Arg.fixed(media), null)!,
       this.childArg = $initArg('child', Arg.fixed(child), null)!;

  final Arg<RequiredPreset<Widget>> mediaArg;

  final Arg<RequiredPreset<Widget>> childArg;

  RequiredPreset<Widget> get media => mediaArg.value;

  RequiredPreset<Widget> get child => childArg.value;

  @override
  List<Arg?> get list => [mediaArg, childArg];
}
