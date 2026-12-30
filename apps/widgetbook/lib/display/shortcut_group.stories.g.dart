// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'shortcut_group.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumShortcutGroup, StoryArgs<StratumShortcutGroup>>;
typedef _Scenario = StratumShortcutGroupScenario;
typedef _Defaults = StratumShortcutGroupDefaults;
typedef _Story = StratumShortcutGroupStory;
typedef _Args = ShortcutGroupKnobsArgs;
final StratumShortcutGroupComponent =
    Component<StratumShortcutGroup, StoryArgs<StratumShortcutGroup>>(
      name: componentMeta.name ?? 'StratumShortcutGroup',
      path: componentMeta.path ?? 'display',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Shows a full keyboard shortcut as a row of key caps read as one combined
action.

Also called: Keyboard Shortcut, Hotkey. Place it beside the action it
triggers. Each raised cap sinks while its hardware key is down, so holding
Command and S sinks both caps. In a group with a modifier, any other cap
sinks only while every modifier of the group is down too, so typing its
letter moves nothing; [pressesOnKey] false keeps every cap still.
While a person types in a focused text field, with no Command, Control, or
Alt down, no cap sinks.

## Use when

- A menu item, tooltip, or command palette entry shows its shortcut
- A hint sits on a dark or brand-colored surface, even for a single key;
  set [onColor]

## Don't use when

- One key stands alone on a regular surface, or it is Escape beside a
  close control; use [StratumShortcut] instead
- The shortcut is the main thing being taught; use
  [StratumLargeShortcutGroup] instead

## Content

- Order the keys by platform convention and end with the action key
- Show Command on macOS and Control on Windows and Linux
- Use the [StratumShortcutStyle.subtle] style in dense rows such as menu
  items, so the hint does not compete with the label
- List only the keys to show: a gap reads as a missing key

## Accessibility

- Reads one phrase of the key names joined by spaces, such as
  "Command Shift P"; [semanticLabel] replaces it, and a key's own label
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
typedef StratumShortcutGroupScenario =
    Scenario<StratumShortcutGroup, ShortcutGroupKnobsArgs>;
typedef StratumShortcutGroupDefaults =
    Defaults<StratumShortcutGroup, ShortcutGroupKnobsArgs>;

class StratumShortcutGroupStory
    extends Story<StratumShortcutGroup, ShortcutGroupKnobsArgs> {
  StratumShortcutGroupStory({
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

class ShortcutGroupKnobsArgs extends StoryArgs<StratumShortcutGroup> {
  ShortcutGroupKnobsArgs({
    required Arg<RequiredPreset<List<StratumKey>>> keys,
    Arg<bool>? onColor,
    Arg<bool>? pressesOnKey,
    required Arg<Preset<String>> semanticLabel,
    Arg<StratumShortcutStyle>? style,
    Arg<WidgetSize?>? size,
    required Arg<Preset<double>> customWidth,
    required Arg<Preset<double>> customHeight,
    required Arg<Preset<WidgetStyle>> customStyle,
    required Arg<Preset<StratumShortcutGroupMetrics>> metrics,
    required Arg<Preset<StratumShortcutMetrics>> shortcutMetrics,
  }) : this.keysArg = $initArg('keys', keys, null)!,
       this.onColorArg = $initArg('onColor', onColor, BoolArg(false))!,
       this.pressesOnKeyArg = $initArg(
         'pressesOnKey',
         pressesOnKey,
         BoolArg(true),
       )!,
       this.semanticLabelArg = $initArg('semanticLabel', semanticLabel, null)!,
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
       this.customWidthArg = $initArg('customWidth', customWidth, null)!,
       this.customHeightArg = $initArg('customHeight', customHeight, null)!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!,
       this.metricsArg = $initArg('metrics', metrics, null)!,
       this.shortcutMetricsArg = $initArg(
         'shortcutMetrics',
         shortcutMetrics,
         null,
       )!;

  ShortcutGroupKnobsArgs.fixed({
    required RequiredPreset<List<StratumKey>> keys,
    bool onColor = false,
    bool pressesOnKey = true,
    required Preset<String> semanticLabel,
    StratumShortcutStyle style = StratumShortcutStyle.button,
    WidgetSize? size = null,
    required Preset<double> customWidth,
    required Preset<double> customHeight,
    required Preset<WidgetStyle> customStyle,
    required Preset<StratumShortcutGroupMetrics> metrics,
    required Preset<StratumShortcutMetrics> shortcutMetrics,
  }) : this.keysArg = $initArg('keys', Arg.fixed(keys), null)!,
       this.onColorArg = $initArg('onColor', Arg.fixed(onColor), null)!,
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
       this.styleArg = $initArg('style', Arg.fixed(style), null)!,
       this.sizeArg = $initArg(
         'size',
         size == null ? null : Arg.fixed(size),
         null,
       ),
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
       this.customStyleArg = $initArg(
         'customStyle',
         Arg.fixed(customStyle),
         null,
       )!,
       this.metricsArg = $initArg('metrics', Arg.fixed(metrics), null)!,
       this.shortcutMetricsArg = $initArg(
         'shortcutMetrics',
         Arg.fixed(shortcutMetrics),
         null,
       )!;

  final Arg<RequiredPreset<List<StratumKey>>> keysArg;

  final Arg<bool> onColorArg;

  final Arg<bool> pressesOnKeyArg;

  final Arg<Preset<String>> semanticLabelArg;

  final Arg<StratumShortcutStyle> styleArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<Preset<double>> customWidthArg;

  final Arg<Preset<double>> customHeightArg;

  final Arg<Preset<WidgetStyle>> customStyleArg;

  final Arg<Preset<StratumShortcutGroupMetrics>> metricsArg;

  final Arg<Preset<StratumShortcutMetrics>> shortcutMetricsArg;

  RequiredPreset<List<StratumKey>> get keys => keysArg.value;

  bool get onColor => onColorArg.value;

  bool get pressesOnKey => pressesOnKeyArg.value;

  Preset<String> get semanticLabel => semanticLabelArg.value;

  StratumShortcutStyle get style => styleArg.value;

  WidgetSize? get size => sizeArg?.value;

  Preset<double> get customWidth => customWidthArg.value;

  Preset<double> get customHeight => customHeightArg.value;

  Preset<WidgetStyle> get customStyle => customStyleArg.value;

  Preset<StratumShortcutGroupMetrics> get metrics => metricsArg.value;

  Preset<StratumShortcutMetrics> get shortcutMetrics =>
      shortcutMetricsArg.value;

  @override
  List<Arg?> get list => [
    keysArg,
    onColorArg,
    pressesOnKeyArg,
    semanticLabelArg,
    styleArg,
    sizeArg,
    customWidthArg,
    customHeightArg,
    customStyleArg,
    metricsArg,
    shortcutMetricsArg,
  ];
}
