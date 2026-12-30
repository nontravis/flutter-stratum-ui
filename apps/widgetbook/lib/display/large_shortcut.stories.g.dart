// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'large_shortcut.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumLargeShortcut, StoryArgs<StratumLargeShortcut>>;
typedef _Scenario = StratumLargeShortcutScenario;
typedef _Defaults = StratumLargeShortcutDefaults;
typedef _Story = StratumLargeShortcutStory;
typedef _Args = LargeShortcutKnobsArgs;
final StratumLargeShortcutComponent =
    Component<StratumLargeShortcut, StoryArgs<StratumLargeShortcut>>(
      name: componentMeta.name ?? 'StratumLargeShortcut',
      path: componentMeta.path ?? 'display',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Shows one keyboard key as a large key cap.

A modifier cap shows its glyph above its word, such as "command"; a
character cap shows its character. The cap stands raised on its depth;
[darkKeys] draws it black with white text. It sinks while its hardware key
is down, so a screen that teaches a key answers the user's fingers;
[pressesOnKey] false keeps it still. It stays up while a person types in a
focused text field.

## Use when

- Building your own layout of large keys, such as a keyboard map in an
  onboarding step

## Don't use when

- Two or more keys must read as one combination; use
  [StratumLargeShortcutGroup] instead
- The key sits beside an action label, as in a menu item or tooltip; use
  [StratumShortcut] instead

## Content

- Write the key as printed on the keyboard, such as "Enter" or "K", with
  named keys in title case
- Do not show a key the platform lacks, such as Command on Windows

## Accessibility

- Reads the key's name in words, such as "Command" for the command glyph;
  [semanticLabel] or the key's own label replaces it; the pressed look is
  never announced
- With [onPressed], reads as a button that Tab reaches and Enter, Space,
  or a tap runs; its target grows to the platform minimum
- [disabled] dims the cap, reports it disabled, and with [onPressed]
  refuses taps, keys, and focus
- An empty [semanticLabel] asserts in debug builds; wrap the widget in
  [ExcludeSemantics] for no screen-reader node
- Never handles a key event: the app's shortcuts and a focused field get
  every key while the cap listens''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumLargeShortcutScenario =
    Scenario<StratumLargeShortcut, LargeShortcutKnobsArgs>;
typedef StratumLargeShortcutDefaults =
    Defaults<StratumLargeShortcut, LargeShortcutKnobsArgs>;

class StratumLargeShortcutStory
    extends Story<StratumLargeShortcut, LargeShortcutKnobsArgs> {
  StratumLargeShortcutStory({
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

class LargeShortcutKnobsArgs extends StoryArgs<StratumLargeShortcut> {
  LargeShortcutKnobsArgs({
    required Arg<RequiredPreset<StratumKey>> keyboardKey,
    Arg<bool>? darkKeys,
    Arg<bool>? pressesOnKey,
    required Arg<Preset<String>> semanticLabel,
    required Arg<Preset<double>> customWidth,
    required Arg<Preset<double>> customHeight,
    Arg<FullWidgetState>? state,
    Arg<bool>? disabled,
    required Arg<Preset<WidgetStyle>> customStyle,
    required Arg<Preset<StratumLargeShortcutMetrics>> metrics,
    Arg<bool>? pressable,
  }) : this.keyboardKeyArg = $initArg('keyboardKey', keyboardKey, null)!,
       this.darkKeysArg = $initArg('darkKeys', darkKeys, BoolArg(false))!,
       this.pressesOnKeyArg = $initArg(
         'pressesOnKey',
         pressesOnKey,
         BoolArg(true),
       )!,
       this.semanticLabelArg = $initArg('semanticLabel', semanticLabel, null)!,
       this.customWidthArg = $initArg('customWidth', customWidth, null)!,
       this.customHeightArg = $initArg('customHeight', customHeight, null)!,
       this.stateArg = $initArg(
         'state',
         state,
         EnumArg<FullWidgetState>(
           FullWidgetState.normal,
           values: FullWidgetState.values,
         ),
       )!,
       this.disabledArg = $initArg('disabled', disabled, BoolArg(false))!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!,
       this.metricsArg = $initArg('metrics', metrics, null)!,
       this.pressableArg = $initArg('pressable', pressable, BoolArg(false))!;

  LargeShortcutKnobsArgs.fixed({
    required RequiredPreset<StratumKey> keyboardKey,
    bool darkKeys = false,
    bool pressesOnKey = true,
    required Preset<String> semanticLabel,
    required Preset<double> customWidth,
    required Preset<double> customHeight,
    FullWidgetState state = FullWidgetState.normal,
    bool disabled = false,
    required Preset<WidgetStyle> customStyle,
    required Preset<StratumLargeShortcutMetrics> metrics,
    bool pressable = false,
  }) : this.keyboardKeyArg = $initArg(
         'keyboardKey',
         Arg.fixed(keyboardKey),
         null,
       )!,
       this.darkKeysArg = $initArg('darkKeys', Arg.fixed(darkKeys), null)!,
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
       this.customWidthArg = $initArg(
         'customWidth',
         Arg.fixed(customWidth),
         null,
       )!,
       this.customHeightArg = $initArg(
         'customHeight',
         Arg.fixed(customHeight),
         null,
       )!,
       this.stateArg = $initArg('state', Arg.fixed(state), null)!,
       this.disabledArg = $initArg('disabled', Arg.fixed(disabled), null)!,
       this.customStyleArg = $initArg(
         'customStyle',
         Arg.fixed(customStyle),
         null,
       )!,
       this.metricsArg = $initArg('metrics', Arg.fixed(metrics), null)!,
       this.pressableArg = $initArg('pressable', Arg.fixed(pressable), null)!;

  final Arg<RequiredPreset<StratumKey>> keyboardKeyArg;

  final Arg<bool> darkKeysArg;

  final Arg<bool> pressesOnKeyArg;

  final Arg<Preset<String>> semanticLabelArg;

  final Arg<Preset<double>> customWidthArg;

  final Arg<Preset<double>> customHeightArg;

  final Arg<FullWidgetState> stateArg;

  final Arg<bool> disabledArg;

  final Arg<Preset<WidgetStyle>> customStyleArg;

  final Arg<Preset<StratumLargeShortcutMetrics>> metricsArg;

  final Arg<bool> pressableArg;

  RequiredPreset<StratumKey> get keyboardKey => keyboardKeyArg.value;

  bool get darkKeys => darkKeysArg.value;

  bool get pressesOnKey => pressesOnKeyArg.value;

  Preset<String> get semanticLabel => semanticLabelArg.value;

  Preset<double> get customWidth => customWidthArg.value;

  Preset<double> get customHeight => customHeightArg.value;

  FullWidgetState get state => stateArg.value;

  bool get disabled => disabledArg.value;

  Preset<WidgetStyle> get customStyle => customStyleArg.value;

  Preset<StratumLargeShortcutMetrics> get metrics => metricsArg.value;

  bool get pressable => pressableArg.value;

  @override
  List<Arg?> get list => [
    keyboardKeyArg,
    darkKeysArg,
    pressesOnKeyArg,
    semanticLabelArg,
    customWidthArg,
    customHeightArg,
    stateArg,
    disabledArg,
    customStyleArg,
    metricsArg,
    pressableArg,
  ];
}
