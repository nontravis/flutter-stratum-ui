// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'payment.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<PaymentPage, StoryArgs<PaymentPage>>;
typedef _Scenario = PaymentPageScenario;
typedef _Defaults = PaymentPageDefaults;
typedef _Story = PaymentPageStory;
typedef _Args = PaymentKnobsArgs;
final PaymentPageComponent = Component<PaymentPage, StoryArgs<PaymentPage>>(
  name: componentMeta.name ?? 'PaymentPage',
  path: componentMeta.path ?? 'display',
  docsBuilder: componentMeta.docsBuilder,
  docComment: r'''Lists every Thai bank logo of the Figma file, each placed with
`StratumArtworkImage` and named on its tile, above a field that keeps only
the tiles whose Thai name, English name, or code holds the typed text.

A null [size] leaves the artwork's default size in charge.''',
  stories: [$Grid..$generatedName = 'Grid'],
);
typedef PaymentPageScenario = Scenario<PaymentPage, PaymentKnobsArgs>;
typedef PaymentPageDefaults = Defaults<PaymentPage, PaymentKnobsArgs>;

class PaymentPageStory extends Story<PaymentPage, PaymentKnobsArgs> {
  PaymentPageStory({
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

class PaymentKnobsArgs extends StoryArgs<PaymentPage> {
  PaymentKnobsArgs({required Arg<Preset<double>> size})
    : this.sizeArg = $initArg('size', size, null)!;

  PaymentKnobsArgs.fixed({required Preset<double> size})
    : this.sizeArg = $initArg('size', Arg.fixed(size), null)!;

  final Arg<Preset<double>> sizeArg;

  Preset<double> get size => sizeArg.value;

  @override
  List<Arg?> get list => [sizeArg];
}
