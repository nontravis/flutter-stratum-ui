// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'shortcut.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<StratumShortcut, StoryArgs<StratumShortcut>>;
typedef _Scenario = StratumShortcutScenario;
typedef _Defaults = StratumShortcutDefaults;
typedef _Story = StratumShortcutStory;
typedef _Args = ShortcutKnobsArgs;
final StratumShortcutComponent =
    Component<StratumShortcut, StoryArgs<StratumShortcut>>(
      name: componentMeta.name ?? 'StratumShortcut',
      path: componentMeta.path ?? 'display',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Shows one keyboard key as a key cap.

Also called: Keycap, Kbd. A [StratumShortcutStyle.button] cap stands
raised on its depth; with [pressesOnKey] it sinks while its hardware key
is down and comes back on release, so a screen that teaches a shortcut
answers the user's fingers. A [StratumShortcutStyle.subtle] cap is flat
and never sinks.

## Use when

- The whole shortcut is one key, such as Enter or Tab, beside a menu item
  or tooltip
- Building your own key layout, such as a shortcut reference grid

## Don't use when

- Two or more keys must read as one combination, or the key sits on a
  dark surface; use [StratumShortcutGroup] instead
- The shortcut is the main thing being taught; use [StratumLargeShortcut]
  instead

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
typedef StratumShortcutScenario = Scenario<StratumShortcut, ShortcutKnobsArgs>;
typedef StratumShortcutDefaults = Defaults<StratumShortcut, ShortcutKnobsArgs>;

class StratumShortcutStory extends Story<StratumShortcut, ShortcutKnobsArgs> {
  StratumShortcutStory({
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

class ShortcutKnobsArgs extends StoryArgs<StratumShortcut> {
  ShortcutKnobsArgs({
    required Arg<RequiredPreset<StratumKey>> keyboardKey,
    Arg<StratumShortcutStyle>? style,
    Arg<WidgetSize?>? size,
    required Arg<Preset<double>> customHeight,
    required Arg<Preset<double>> customWidth,
    Arg<FullWidgetState>? state,
    Arg<bool>? disabled,
    Arg<bool>? pressesOnKey,
    Arg<bool>? onPressed,
    required Arg<Preset<String>> semanticLabel,
    required Arg<Preset<WidgetStyle>> customStyle,
    required Arg<Preset<StratumShortcutMetrics>> metrics,
  }) : this.keyboardKeyArg = $initArg('keyboardKey', keyboardKey, null)!,
       this.styleArg = $initArg(
         'style',
         style,
         EnumArg<StratumShortcutStyle>(
           StratumShortcutStyle.button,
           values: StratumShortcutStyle.values,
         ),
       )!,
       this.sizeArg = $initArg(
         'size',
         size,
         NullableEnumArg<WidgetSize>(null, values: WidgetSize.values),
       )!,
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

  ShortcutKnobsArgs.fixed({
    required RequiredPreset<StratumKey> keyboardKey,
    StratumShortcutStyle style = StratumShortcutStyle.button,
    WidgetSize? size = null,
    required Preset<double> customHeight,
    required Preset<double> customWidth,
    FullWidgetState state = FullWidgetState.normal,
    bool disabled = false,
    bool pressesOnKey = false,
    bool onPressed = false,
    required Preset<String> semanticLabel,
    required Preset<WidgetStyle> customStyle,
    required Preset<StratumShortcutMetrics> metrics,
  }) : this.keyboardKeyArg = $initArg(
         'keyboardKey',
         Arg.fixed(keyboardKey),
         null,
       )!,
       this.styleArg = $initArg('style', Arg.fixed(style), null)!,
       this.sizeArg = $initArg(
         'size',
         size == null ? null : Arg.fixed(size),
         null,
       ),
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

  final Arg<StratumShortcutStyle> styleArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<Preset<double>> customHeightArg;

  final Arg<Preset<double>> customWidthArg;

  final Arg<FullWidgetState> stateArg;

  final Arg<bool> disabledArg;

  final Arg<bool> pressesOnKeyArg;

  final Arg<bool> onPressedArg;

  final Arg<Preset<String>> semanticLabelArg;

  final Arg<Preset<WidgetStyle>> customStyleArg;

  final Arg<Preset<StratumShortcutMetrics>> metricsArg;

  RequiredPreset<StratumKey> get keyboardKey => keyboardKeyArg.value;

  StratumShortcutStyle get style => styleArg.value;

  WidgetSize? get size => sizeArg?.value;

  Preset<double> get customHeight => customHeightArg.value;

  Preset<double> get customWidth => customWidthArg.value;

  FullWidgetState get state => stateArg.value;

  bool get disabled => disabledArg.value;

  bool get pressesOnKey => pressesOnKeyArg.value;

  bool get onPressed => onPressedArg.value;

  Preset<String> get semanticLabel => semanticLabelArg.value;

  Preset<WidgetStyle> get customStyle => customStyleArg.value;

  Preset<StratumShortcutMetrics> get metrics => metricsArg.value;

  @override
  List<Arg?> get list => [
    keyboardKeyArg,
    styleArg,
    sizeArg,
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
