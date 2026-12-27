// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'modal_close_button.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumModalCloseButton, StoryArgs<StratumModalCloseButton>>;
typedef _Scenario = StratumModalCloseButtonScenario;
typedef _Defaults = StratumModalCloseButtonDefaults;
typedef _Story = StratumModalCloseButtonStory;
typedef _Args = ModalCloseButtonKnobsArgs;
final StratumModalCloseButtonComponent =
    Component<StratumModalCloseButton, StoryArgs<StratumModalCloseButton>>(
      name: componentMeta.name ?? 'StratumModalCloseButton',
      path: componentMeta.path ?? 'control',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Closes the modal dialog it sits in from the dialog's header, so a user can
leave without finishing the task.

Draws the Figma ModalCloseButton: a bare box in the small (28 px) or the
medium (36 px) step, with one look and no style. The glyph keeps the
secondary icon color at rest and takes the primary one when hovered, on a
light fill, and pressed, on a darker one. The glyph is the X on iOS and
Android, and the "ESC" text on macOS, Windows, and Linux, by the host
platform, a browser included, unless [showEscHint] is false, which draws the
X everywhere. A tap, Enter, or Space runs [onPressed]; the
dialog owns Escape, so the "ESC" text is a hint with no key binding.

Inside a [MediaGround], the button takes the look of the picture under it;
a [customStyle] color wins, and an opaque background there takes none of the
look.

## Use when

- A modal dialog with a visible header needs an explicit close control in
  its corner

## Don't use when

- The surface is a bottom sheet or an overlay with no header; use
  [StratumCloseButton] instead
- The action returns to a previous step; use
  [StratumBackButton] instead
- The dialog must force a decision and cannot be dismissed; show no close
  control

## Accessibility

- Reads [semanticLabel] as the name of its one button node, with its
  enabled, disabled, and focused states; name the dialog when dialogs can
  stack, such as "Close settings"
- Hides the "ESC" text from a screen reader, which hears only the name
- Shows [semanticLabel] as its tooltip on a pointer rest, keyboard focus,
  or a long press, even while disabled; [tooltip] replaces the text, and an
  empty one shows none
- Keeps its drawn size and the "ESC" text at any text scale
- Binds no key: the dialog returns focus to the control that opened it
- Honors reduced motion by jumping the hover and press change''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumModalCloseButtonScenario =
    Scenario<StratumModalCloseButton, ModalCloseButtonKnobsArgs>;
typedef StratumModalCloseButtonDefaults =
    Defaults<StratumModalCloseButton, ModalCloseButtonKnobsArgs>;

class StratumModalCloseButtonStory
    extends Story<StratumModalCloseButton, ModalCloseButtonKnobsArgs> {
  StratumModalCloseButtonStory({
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

class ModalCloseButtonKnobsArgs extends StoryArgs<StratumModalCloseButton> {
  ModalCloseButtonKnobsArgs({
    Arg<String>? semanticLabel,
    required Arg<Preset<String>> escLabel,
    required Arg<Preset<String>> tooltip,
    Arg<bool>? showEscHint,
    Arg<WidgetSize?>? size,
    required Arg<Preset<double>> customSize,
    Arg<FullWidgetState>? state,
    Arg<bool>? disabled,
    Arg<ThemeMode?>? themeMode,
    required Arg<Preset<StratumModalCloseButtonCustomStyle>> customStyle,
    required Arg<Preset<StratumModalCloseButtonMetrics>> metrics,
  }) : this.semanticLabelArg = $initArg(
         'semanticLabel',
         semanticLabel,
         StringArg('Close settings'),
       )!,
       this.escLabelArg = $initArg('escLabel', escLabel, null)!,
       this.tooltipArg = $initArg('tooltip', tooltip, null)!,
       this.showEscHintArg = $initArg(
         'showEscHint',
         showEscHint,
         BoolArg(true),
       )!,
       this.sizeArg = $initArg(
         'size',
         size,
         NullableEnumArg<WidgetSize>(null, values: WidgetSize.values),
       )!,
       this.customSizeArg = $initArg('customSize', customSize, null)!,
       this.stateArg = $initArg(
         'state',
         state,
         EnumArg<FullWidgetState>(
           FullWidgetState.normal,
           values: FullWidgetState.values,
         ),
       )!,
       this.disabledArg = $initArg('disabled', disabled, BoolArg(false))!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode,
         NullableEnumArg<ThemeMode>(null, values: ThemeMode.values),
       )!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!,
       this.metricsArg = $initArg('metrics', metrics, null)!;

  ModalCloseButtonKnobsArgs.fixed({
    String semanticLabel = 'Close settings',
    required Preset<String> escLabel,
    required Preset<String> tooltip,
    bool showEscHint = true,
    WidgetSize? size = null,
    required Preset<double> customSize,
    FullWidgetState state = FullWidgetState.normal,
    bool disabled = false,
    ThemeMode? themeMode = null,
    required Preset<StratumModalCloseButtonCustomStyle> customStyle,
    required Preset<StratumModalCloseButtonMetrics> metrics,
  }) : this.semanticLabelArg = $initArg(
         'semanticLabel',
         Arg.fixed(semanticLabel),
         null,
       )!,
       this.escLabelArg = $initArg('escLabel', Arg.fixed(escLabel), null)!,
       this.tooltipArg = $initArg('tooltip', Arg.fixed(tooltip), null)!,
       this.showEscHintArg = $initArg(
         'showEscHint',
         Arg.fixed(showEscHint),
         null,
       )!,
       this.sizeArg = $initArg(
         'size',
         size == null ? null : Arg.fixed(size),
         null,
       ),
       this.customSizeArg = $initArg(
         'customSize',
         Arg.fixed(customSize),
         null,
       )!,
       this.stateArg = $initArg('state', Arg.fixed(state), null)!,
       this.disabledArg = $initArg('disabled', Arg.fixed(disabled), null)!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode == null ? null : Arg.fixed(themeMode),
         null,
       ),
       this.customStyleArg = $initArg(
         'customStyle',
         Arg.fixed(customStyle),
         null,
       )!,
       this.metricsArg = $initArg('metrics', Arg.fixed(metrics), null)!;

  final Arg<String> semanticLabelArg;

  final Arg<Preset<String>> escLabelArg;

  final Arg<Preset<String>> tooltipArg;

  final Arg<bool> showEscHintArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<Preset<double>> customSizeArg;

  final Arg<FullWidgetState> stateArg;

  final Arg<bool> disabledArg;

  final Arg<ThemeMode?>? themeModeArg;

  final Arg<Preset<StratumModalCloseButtonCustomStyle>> customStyleArg;

  final Arg<Preset<StratumModalCloseButtonMetrics>> metricsArg;

  String get semanticLabel => semanticLabelArg.value;

  Preset<String> get escLabel => escLabelArg.value;

  Preset<String> get tooltip => tooltipArg.value;

  bool get showEscHint => showEscHintArg.value;

  WidgetSize? get size => sizeArg?.value;

  Preset<double> get customSize => customSizeArg.value;

  FullWidgetState get state => stateArg.value;

  bool get disabled => disabledArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  Preset<StratumModalCloseButtonCustomStyle> get customStyle =>
      customStyleArg.value;

  Preset<StratumModalCloseButtonMetrics> get metrics => metricsArg.value;

  @override
  List<Arg?> get list => [
    semanticLabelArg,
    escLabelArg,
    tooltipArg,
    showEscHintArg,
    sizeArg,
    customSizeArg,
    stateArg,
    disabledArg,
    themeModeArg,
    customStyleArg,
    metricsArg,
  ];
}
