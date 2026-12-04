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
[darkKeys] draws it black with white text, and with [pressesOnKey] it sinks
while its hardware key is down and comes back on release, so a screen that
teaches a key answers the user's fingers.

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
    required Arg<Preset<double>> customHeight,
    required Arg<Preset<double>> customWidth,
    Arg<FullWidgetState>? state,
    Arg<bool>? disabled,
    Arg<bool>? pressesOnKey,
    Arg<bool>? onPressed,
    required Arg<Preset<String>> semanticLabel,
    required Arg<Preset<WidgetStyle>> customStyle,
    required Arg<Preset<StratumLargeShortcutMetrics>> metrics,
  }) : this.keyboardKeyArg = $initArg('keyboardKey', keyboardKey, null)!,
       this.darkKeysArg = $initArg('darkKeys', darkKeys, BoolArg(false))!,
       this.customHeightArg = $initArg('customHeight', customHeight, null)!,
       this.customWidthArg = $initArg('customWidth', customWidth, null)!,
       this.stateArg = $initArg(
         'state',
         state,
         EnumArg<FullWidgetState>(
           FullWidgetState.normal,
           values: FullWidgetState.values,
         ),
       )!,
       this.disabledArg = $initArg('disabled', disabled, BoolArg(false))!,
       this.pressesOnKeyArg = $initArg(
         'pressesOnKey',
         pressesOnKey,
         BoolArg(false),
       )!,
       this.onPressedArg = $initArg('onPressed', onPressed, BoolArg(false))!,
       this.semanticLabelArg = $initArg('semanticLabel', semanticLabel, null)!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!,
       this.metricsArg = $initArg('metrics', metrics, null)!;

  LargeShortcutKnobsArgs.fixed({
    required RequiredPreset<StratumKey> keyboardKey,
    bool darkKeys = false,
    required Preset<double> customHeight,
    required Preset<double> customWidth,
    FullWidgetState state = FullWidgetState.normal,
    bool disabled = false,
    bool pressesOnKey = false,
    bool onPressed = false,
    required Preset<String> semanticLabel,
    required Preset<WidgetStyle> customStyle,
    required Preset<StratumLargeShortcutMetrics> metrics,
  }) : this.keyboardKeyArg = $initArg(
         'keyboardKey',
         Arg.fixed(keyboardKey),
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
       this.stateArg = $initArg('state', Arg.fixed(state), null)!,
       this.disabledArg = $initArg('disabled', Arg.fixed(disabled), null)!,
       this.pressesOnKeyArg = $initArg(
         'pressesOnKey',
         Arg.fixed(pressesOnKey),
         null,
       )!,
       this.onPressedArg = $initArg('onPressed', Arg.fixed(onPressed), null)!,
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
       this.metricsArg = $initArg('metrics', Arg.fixed(metrics), null)!;

  final Arg<RequiredPreset<StratumKey>> keyboardKeyArg;

  final Arg<bool> darkKeysArg;

  final Arg<Preset<double>> customHeightArg;

  final Arg<Preset<double>> customWidthArg;

  final Arg<FullWidgetState> stateArg;

  final Arg<bool> disabledArg;

  final Arg<bool> pressesOnKeyArg;

  final Arg<bool> onPressedArg;

  final Arg<Preset<String>> semanticLabelArg;

  final Arg<Preset<WidgetStyle>> customStyleArg;

  final Arg<Preset<StratumLargeShortcutMetrics>> metricsArg;

  RequiredPreset<StratumKey> get keyboardKey => keyboardKeyArg.value;

  bool get darkKeys => darkKeysArg.value;

  Preset<double> get customHeight => customHeightArg.value;

  Preset<double> get customWidth => customWidthArg.value;

  FullWidgetState get state => stateArg.value;

  bool get disabled => disabledArg.value;

  bool get pressesOnKey => pressesOnKeyArg.value;

  bool get onPressed => onPressedArg.value;

  Preset<String> get semanticLabel => semanticLabelArg.value;

  Preset<WidgetStyle> get customStyle => customStyleArg.value;

  Preset<StratumLargeShortcutMetrics> get metrics => metricsArg.value;

  @override
  List<Arg?> get list => [
    keyboardKeyArg,
    darkKeysArg,
    customHeightArg,
    customWidthArg,
    stateArg,
    disabledArg,
    pressesOnKeyArg,
    onPressedArg,
    semanticLabelArg,
    customStyleArg,
    metricsArg,
  ];
}
