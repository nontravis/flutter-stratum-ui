// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'app_store_button.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumAppStoreButton, StoryArgs<StratumAppStoreButton>>;
typedef _Scenario = StratumAppStoreButtonScenario;
typedef _Defaults = StratumAppStoreButtonDefaults;
typedef _Story = StratumAppStoreButtonStory;
typedef _Args = AppStoreButtonKnobsArgs;
final StratumAppStoreButtonComponent =
    Component<StratumAppStoreButton, StoryArgs<StratumAppStoreButton>>(
      name: componentMeta.name ?? 'StratumAppStoreButton',
      path: componentMeta.path ?? 'control',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Opens an app's listing in a store, drawing the store's download badge.

Draws the Figma AppStoreButton: the badge of one [StratumAppStore] in the
brand look or the outline look, at the three heights (40, 48, and 56)
[StratumAppStoreButtonMetrics] holds. The width follows the artwork's
aspect at the drawn height, so a [customHeight] scales the badge and never
stretches it. The artwork never changes on hover or press; keyboard focus
draws the focus ring outside the badge and the pointer shows the hand
cursor. A tap, Enter, or Space runs [onPressed] through the tap surface of
[StratumInkWell], which grows the target to the platform minimum around
the drawn badge; the button opens no link itself. A tight parent width
centers the badge and never stretches it.

## Use when

- A page footer, onboarding screen, or marketing page sends people to the
  app's listing in a store

## Don't use when

- The action is not a store link; use [StratumButton] instead
- The badge must show a state such as busy; this button draws none

## Accessibility

- Reads as one link node named by [semanticLabel], else the badge's own
  words, in every app language
- Hides the artwork from the screen reader so the name is read once
- With a null [onPressed], reads as disabled and runs nothing
- Takes the keyboard focus ring and a Tab stop from the tap surface
- Draws nothing that moves, so reduced motion changes nothing''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumAppStoreButtonScenario =
    Scenario<StratumAppStoreButton, AppStoreButtonKnobsArgs>;
typedef StratumAppStoreButtonDefaults =
    Defaults<StratumAppStoreButton, AppStoreButtonKnobsArgs>;

class StratumAppStoreButtonStory
    extends Story<StratumAppStoreButton, AppStoreButtonKnobsArgs> {
  StratumAppStoreButtonStory({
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

class AppStoreButtonKnobsArgs extends StoryArgs<StratumAppStoreButton> {
  AppStoreButtonKnobsArgs({
    Arg<StratumAppStore>? store,
    Arg<String?>? semanticLabel,
    Arg<StratumAppStoreBadgeStyle>? style,
    Arg<WidgetSize?>? size,
    required Arg<Preset<double>> customHeight,
    Arg<bool>? disabled,
    Arg<ThemeMode?>? themeMode,
    required Arg<Preset<StratumAppStoreButtonMetrics>> metrics,
  }) : this.storeArg = $initArg(
         'store',
         store,
         EnumArg<StratumAppStore>(
           StratumAppStore.googlePlay,
           values: StratumAppStore.values,
         ),
       )!,
       this.semanticLabelArg = $initArg(
         'semanticLabel',
         semanticLabel,
         NullableStringArg(null),
       )!,
       this.styleArg = $initArg(
         'style',
         style,
         EnumArg<StratumAppStoreBadgeStyle>(
           StratumAppStoreBadgeStyle.brand,
           values: StratumAppStoreBadgeStyle.values,
         ),
       )!,
       this.sizeArg = $initArg(
         'size',
         size,
         NullableEnumArg<WidgetSize>(null, values: WidgetSize.values),
       )!,
       this.customHeightArg = $initArg('customHeight', customHeight, null)!,
       this.disabledArg = $initArg('disabled', disabled, BoolArg(false))!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode,
         NullableEnumArg<ThemeMode>(null, values: ThemeMode.values),
       )!,
       this.metricsArg = $initArg('metrics', metrics, null)!;

  AppStoreButtonKnobsArgs.fixed({
    StratumAppStore store = StratumAppStore.googlePlay,
    String? semanticLabel = null,
    StratumAppStoreBadgeStyle style = StratumAppStoreBadgeStyle.brand,
    WidgetSize? size = null,
    required Preset<double> customHeight,
    bool disabled = false,
    ThemeMode? themeMode = null,
    required Preset<StratumAppStoreButtonMetrics> metrics,
  }) : this.storeArg = $initArg('store', Arg.fixed(store), null)!,
       this.semanticLabelArg = $initArg(
         'semanticLabel',
         semanticLabel == null ? null : Arg.fixed(semanticLabel),
         null,
       ),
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
       this.disabledArg = $initArg('disabled', Arg.fixed(disabled), null)!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode == null ? null : Arg.fixed(themeMode),
         null,
       ),
       this.metricsArg = $initArg('metrics', Arg.fixed(metrics), null)!;

  final Arg<StratumAppStore> storeArg;

  final Arg<String?>? semanticLabelArg;

  final Arg<StratumAppStoreBadgeStyle> styleArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<Preset<double>> customHeightArg;

  final Arg<bool> disabledArg;

  final Arg<ThemeMode?>? themeModeArg;

  final Arg<Preset<StratumAppStoreButtonMetrics>> metricsArg;

  StratumAppStore get store => storeArg.value;

  String? get semanticLabel => semanticLabelArg?.value;

  StratumAppStoreBadgeStyle get style => styleArg.value;

  WidgetSize? get size => sizeArg?.value;

  Preset<double> get customHeight => customHeightArg.value;

  bool get disabled => disabledArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  Preset<StratumAppStoreButtonMetrics> get metrics => metricsArg.value;

  @override
  List<Arg?> get list => [
    storeArg,
    semanticLabelArg,
    styleArg,
    sizeArg,
    customHeightArg,
    disabledArg,
    themeModeArg,
    metricsArg,
  ];
}
