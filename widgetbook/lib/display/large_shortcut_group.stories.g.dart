// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'large_shortcut_group.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumLargeShortcutGroup, StoryArgs<StratumLargeShortcutGroup>>;
typedef _Scenario = StratumLargeShortcutGroupScenario;
typedef _Defaults = StratumLargeShortcutGroupDefaults;
typedef _Story = StratumLargeShortcutGroupStory;
typedef _Args = LargeShortcutGroupKnobsArgs;
final StratumLargeShortcutGroupComponent =
    Component<StratumLargeShortcutGroup, StoryArgs<StratumLargeShortcutGroup>>(
      name: componentMeta.name ?? 'StratumLargeShortcutGroup',
      path: componentMeta.path ?? 'display',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Shows a keyboard shortcut as large key caps, for moments when learning
the shortcut is the main point.

Each modifier cap shows its glyph above its word, such as "command"; a
character cap shows its character. [showBackground] draws the plate
behind the caps, and [darkKeys] draws black caps with white text. With
[pressesOnKey] each cap sinks while its hardware key is down.

## Use when

- An onboarding step, empty state, or feature callout introduces a
  shortcut
- A shortcut reference panel lists combinations for users to memorize

## Don't use when

- The combination sits beside an action label, as in a menu item or
  table cell; use [StratumShortcutGroup] instead
- One key cap is needed to build your own layout; use
  [StratumLargeShortcut] instead

## Content

- Keep the combination to five keys or fewer, so it stays readable at a
  glance
- Pair it with text that names the action, such as "Search everything"

## Accessibility

- Reads one phrase of the key names joined by spaces, such as
  "Command K"; [semanticLabel] replaces it, and a key's own label
  replaces its name; the pressed look is never announced
- The caps are display-only: they take no focus and no tap
- An empty [semanticLabel] asserts in debug builds; wrap the widget in
  [ExcludeSemantics] for no screen-reader node
- Never handles a key event: the app's shortcuts and a focused field get
  every key while the caps listen''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumLargeShortcutGroupScenario =
    Scenario<StratumLargeShortcutGroup, LargeShortcutGroupKnobsArgs>;
typedef StratumLargeShortcutGroupDefaults =
    Defaults<StratumLargeShortcutGroup, LargeShortcutGroupKnobsArgs>;

class StratumLargeShortcutGroupStory
    extends Story<StratumLargeShortcutGroup, LargeShortcutGroupKnobsArgs> {
  StratumLargeShortcutGroupStory({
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

class LargeShortcutGroupKnobsArgs extends StoryArgs<StratumLargeShortcutGroup> {
  LargeShortcutGroupKnobsArgs({
    required Arg<RequiredPreset<List<StratumKey>>> keys,
    Arg<bool>? showBackground,
    Arg<bool>? darkKeys,
    required Arg<Preset<double>> customHeight,
    required Arg<Preset<double>> customWidth,
    Arg<bool>? pressesOnKey,
    required Arg<Preset<String>> semanticLabel,
    required Arg<Preset<WidgetStyle>> customStyle,
    required Arg<Preset<StratumLargeShortcutMetrics>> largeShortcutMetrics,
  }) : this.keysArg = $initArg('keys', keys, null)!,
       this.showBackgroundArg = $initArg(
         'showBackground',
         showBackground,
         BoolArg(true),
       )!,
       this.darkKeysArg = $initArg('darkKeys', darkKeys, BoolArg(false))!,
       this.customHeightArg = $initArg('customHeight', customHeight, null)!,
       this.customWidthArg = $initArg('customWidth', customWidth, null)!,
       this.pressesOnKeyArg = $initArg(
         'pressesOnKey',
         pressesOnKey,
         BoolArg(false),
       )!,
       this.semanticLabelArg = $initArg('semanticLabel', semanticLabel, null)!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!,
       this.largeShortcutMetricsArg = $initArg(
         'largeShortcutMetrics',
         largeShortcutMetrics,
         null,
       )!;

  LargeShortcutGroupKnobsArgs.fixed({
    required RequiredPreset<List<StratumKey>> keys,
    bool showBackground = true,
    bool darkKeys = false,
    required Preset<double> customHeight,
    required Preset<double> customWidth,
    bool pressesOnKey = false,
    required Preset<String> semanticLabel,
    required Preset<WidgetStyle> customStyle,
    required Preset<StratumLargeShortcutMetrics> largeShortcutMetrics,
  }) : this.keysArg = $initArg('keys', Arg.fixed(keys), null)!,
       this.showBackgroundArg = $initArg(
         'showBackground',
         Arg.fixed(showBackground),
         null,
       )!,
       this.darkKeysArg = $initArg('darkKeys', Arg.fixed(darkKeys), null)!,
       this.customHeightArg = $initArg(
         'customHeight',
         Arg.fixed(customHeight),
         null,
       )!,
       this.customWidthArg = $initArg(
         'customWidth',
         Arg.fixed(customWidth),
         null,
       )!,
       this.pressesOnKeyArg = $initArg(
         'pressesOnKey',
         Arg.fixed(pressesOnKey),
         null,
       )!,
       this.semanticLabelArg = $initArg(
         'semanticLabel',
         Arg.fixed(semanticLabel),
         null,
       )!,
       this.customStyleArg = $initArg(
         'customStyle',
         Arg.fixed(customStyle),
         null,
       )!,
       this.largeShortcutMetricsArg = $initArg(
         'largeShortcutMetrics',
         Arg.fixed(largeShortcutMetrics),
         null,
       )!;

  final Arg<RequiredPreset<List<StratumKey>>> keysArg;

  final Arg<bool> showBackgroundArg;

  final Arg<bool> darkKeysArg;

  final Arg<Preset<double>> customHeightArg;

  final Arg<Preset<double>> customWidthArg;

  final Arg<bool> pressesOnKeyArg;

  final Arg<Preset<String>> semanticLabelArg;

  final Arg<Preset<WidgetStyle>> customStyleArg;

  final Arg<Preset<StratumLargeShortcutMetrics>> largeShortcutMetricsArg;

  RequiredPreset<List<StratumKey>> get keys => keysArg.value;

  bool get showBackground => showBackgroundArg.value;

  bool get darkKeys => darkKeysArg.value;

  Preset<double> get customHeight => customHeightArg.value;

  Preset<double> get customWidth => customWidthArg.value;

  bool get pressesOnKey => pressesOnKeyArg.value;

  Preset<String> get semanticLabel => semanticLabelArg.value;

  Preset<WidgetStyle> get customStyle => customStyleArg.value;

  Preset<StratumLargeShortcutMetrics> get largeShortcutMetrics =>
      largeShortcutMetricsArg.value;

  @override
  List<Arg?> get list => [
    keysArg,
    showBackgroundArg,
    darkKeysArg,
    customHeightArg,
    customWidthArg,
    pressesOnKeyArg,
    semanticLabelArg,
    customStyleArg,
    largeShortcutMetricsArg,
  ];
}
