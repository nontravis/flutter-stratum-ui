// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'full_loading.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<FullLoadingPage, StoryArgs<FullLoadingPage>>;
typedef _Scenario = FullLoadingPageScenario;
typedef _Defaults = FullLoadingPageDefaults;
typedef _Story = FullLoadingPageStory;
typedef _Args = FullLoadingPageArgs;
final FullLoadingPageComponent =
    Component<FullLoadingPage, StoryArgs<FullLoadingPage>>(
      name: componentMeta.name ?? 'FullLoadingPage',
      path: componentMeta.path ?? 'layout',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''The call that covers the app while one task runs: a button here starts a
task and covers the story until it ends.''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef FullLoadingPageScenario =
    Scenario<FullLoadingPage, FullLoadingPageArgs>;
typedef FullLoadingPageDefaults =
    Defaults<FullLoadingPage, FullLoadingPageArgs>;

class FullLoadingPageStory extends Story<FullLoadingPage, FullLoadingPageArgs> {
  FullLoadingPageStory({
    super.name,
    super.designLink,
    super.setup,
    super.modes,
    FullLoadingPageArgs? args,
    StoryWidgetBuilder<FullLoadingPage, FullLoadingPageArgs>? builder,
    super.scenarios,
    super.excludeFromTests,
  }) : super(
         args: args ?? FullLoadingPageArgs(),
         builder:
             builder ??
             (context, args) => FullLoadingPage(
               key: args.key,
               label: args.label,
               showLabel: args.showLabel,
               inverse: args.inverse,
               taskLength: args.taskLength,
             ),
       );
}

class FullLoadingPageArgs extends StoryArgs<FullLoadingPage> {
  FullLoadingPageArgs({
    Arg<Key?>? key,
    Arg<String?>? label,
    Arg<bool>? showLabel,
    Arg<bool>? inverse,
    Arg<TaskLength>? taskLength,
  }) : this.keyArg = $initArg('key', key, null),
       this.labelArg = $initArg('label', label, NullableStringArg(null))!,
       this.showLabelArg = $initArg('showLabel', showLabel, BoolArg(true))!,
       this.inverseArg = $initArg('inverse', inverse, BoolArg(false))!,
       this.taskLengthArg = $initArg(
         'taskLength',
         taskLength,
         EnumArg<TaskLength>(TaskLength.slow, values: TaskLength.values),
       )!;

  FullLoadingPageArgs.fixed({
    Key? key,
    String? label = null,
    bool showLabel = true,
    bool inverse = false,
    TaskLength taskLength = TaskLength.slow,
  }) : this.keyArg = $initArg('key', key == null ? null : Arg.fixed(key), null),
       this.labelArg = $initArg(
         'label',
         label == null ? null : Arg.fixed(label),
         null,
       ),
       this.showLabelArg = $initArg('showLabel', Arg.fixed(showLabel), null)!,
       this.inverseArg = $initArg('inverse', Arg.fixed(inverse), null)!,
       this.taskLengthArg = $initArg(
         'taskLength',
         Arg.fixed(taskLength),
         null,
       )!;

  final Arg<Key?>? keyArg;

  final Arg<String?>? labelArg;

  final Arg<bool> showLabelArg;

  final Arg<bool> inverseArg;

  final Arg<TaskLength> taskLengthArg;

  Key? get key => keyArg?.value;

  String? get label => labelArg?.value;

  bool get showLabel => showLabelArg.value;

  bool get inverse => inverseArg.value;

  TaskLength get taskLength => taskLengthArg.value;

  @override
  List<Arg?> get list => [
    keyArg,
    labelArg,
    showLabelArg,
    inverseArg,
    taskLengthArg,
  ];
}
