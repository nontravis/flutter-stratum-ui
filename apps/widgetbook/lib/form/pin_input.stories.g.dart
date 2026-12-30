// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'pin_input.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<StratumPinInput, StoryArgs<StratumPinInput>>;
typedef _Scenario = StratumPinInputScenario;
typedef _Defaults = StratumPinInputDefaults;
typedef _Story = StratumPinInputStory;
typedef _Args = PinInputKnobsArgs;
final StratumPinInputComponent =
    Component<StratumPinInput, StoryArgs<StratumPinInput>>(
      name: componentMeta.name ?? 'StratumPinInput',
      path: componentMeta.path ?? 'form',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''A field for a code of a fixed [length], one digit per cell, such as a
one-time password or a PIN.

It takes typed, autofilled, and pasted digits into [controller], one tap
target over the whole row. A paste replaces the whole code; a long press or
a right click opens a menu that holds Paste. Undo and redo do nothing in it,
so a code the app cleared stays cleared. It never asks the platform to save
the code; inside an app's own [AutofillGroup] the platform may still offer
to, and `onDisposeAction: AutofillContextAction.cancel` on that group stops
it. An error text and a reference
line sit under the cells. The cells share the parent's width, so the parent
must bound it. A screen reader reads the field as one text field as large as
the row, its error as the hint, and hears a new error once. In an iOS or
iPadOS app, the hint of a [secure] field ends with its filled count.

While focused, one cell, the next to fill or the last of a full code, draws
the focus ring and a blinking caret; the caret stays steady and colors
change at once under reduced motion. A pointer over the row draws the hover
border and the text cursor. A disabled field, by [disabled] or a disabled
component above, fades, takes no focus or input, and shows the forbidden
cursor.''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumPinInputScenario = Scenario<StratumPinInput, PinInputKnobsArgs>;
typedef StratumPinInputDefaults = Defaults<StratumPinInput, PinInputKnobsArgs>;

class StratumPinInputStory extends Story<StratumPinInput, PinInputKnobsArgs> {
  StratumPinInputStory({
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

class PinInputKnobsArgs extends StoryArgs<StratumPinInput> {
  PinInputKnobsArgs({
    required Arg<RequiredPreset<String>> semanticLabel,
    required Arg<RequiredPreset<int>> length,
    Arg<bool>? autofocus,
    Arg<bool>? secure,
    required Arg<Preset<String>> errorText,
    required Arg<Preset<String>> reference,
    required Arg<Preset<String Function(String)>> referenceLabel,
    required Arg<Preset<String Function(int)>> codeLengthLabel,
    required Arg<Preset<String Function(int, int)>> filledCountLabel,
    Arg<StratumFieldStyle>? style,
    Arg<bool>? disabled,
    required Arg<Preset<StratumPinInputCustomStyle>> customStyle,
  }) : this.semanticLabelArg = $initArg('semanticLabel', semanticLabel, null)!,
       this.lengthArg = $initArg('length', length, null)!,
       this.autofocusArg = $initArg('autofocus', autofocus, BoolArg(false))!,
       this.secureArg = $initArg('secure', secure, BoolArg(true))!,
       this.errorTextArg = $initArg('errorText', errorText, null)!,
       this.referenceArg = $initArg('reference', reference, null)!,
       this.referenceLabelArg = $initArg(
         'referenceLabel',
         referenceLabel,
         null,
       )!,
       this.codeLengthLabelArg = $initArg(
         'codeLengthLabel',
         codeLengthLabel,
         null,
       )!,
       this.filledCountLabelArg = $initArg(
         'filledCountLabel',
         filledCountLabel,
         null,
       )!,
       this.styleArg = $initArg(
         'style',
         style,
         EnumArg<StratumFieldStyle>(
           StratumFieldStyle.outline,
           values: StratumFieldStyle.values,
         ),
       )!,
       this.disabledArg = $initArg('disabled', disabled, BoolArg(false))!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!;

  PinInputKnobsArgs.fixed({
    required RequiredPreset<String> semanticLabel,
    required RequiredPreset<int> length,
    bool autofocus = false,
    bool secure = true,
    required Preset<String> errorText,
    required Preset<String> reference,
    required Preset<String Function(String)> referenceLabel,
    required Preset<String Function(int)> codeLengthLabel,
    required Preset<String Function(int, int)> filledCountLabel,
    StratumFieldStyle style = StratumFieldStyle.outline,
    bool disabled = false,
    required Preset<StratumPinInputCustomStyle> customStyle,
  }) : this.semanticLabelArg = $initArg(
         'semanticLabel',
         Arg.fixed(semanticLabel),
         null,
       )!,
       this.lengthArg = $initArg('length', Arg.fixed(length), null)!,
       this.autofocusArg = $initArg('autofocus', Arg.fixed(autofocus), null)!,
       this.secureArg = $initArg('secure', Arg.fixed(secure), null)!,
       this.errorTextArg = $initArg('errorText', Arg.fixed(errorText), null)!,
       this.referenceArg = $initArg('reference', Arg.fixed(reference), null)!,
       this.referenceLabelArg = $initArg(
         'referenceLabel',
         Arg.fixed(referenceLabel),
         null,
       )!,
       this.codeLengthLabelArg = $initArg(
         'codeLengthLabel',
         Arg.fixed(codeLengthLabel),
         null,
       )!,
       this.filledCountLabelArg = $initArg(
         'filledCountLabel',
         Arg.fixed(filledCountLabel),
         null,
       )!,
       this.styleArg = $initArg('style', Arg.fixed(style), null)!,
       this.disabledArg = $initArg('disabled', Arg.fixed(disabled), null)!,
       this.customStyleArg = $initArg(
         'customStyle',
         Arg.fixed(customStyle),
         null,
       )!;

  final Arg<RequiredPreset<String>> semanticLabelArg;

  final Arg<RequiredPreset<int>> lengthArg;

  final Arg<bool> autofocusArg;

  final Arg<bool> secureArg;

  final Arg<Preset<String>> errorTextArg;

  final Arg<Preset<String>> referenceArg;

  final Arg<Preset<String Function(String)>> referenceLabelArg;

  final Arg<Preset<String Function(int)>> codeLengthLabelArg;

  final Arg<Preset<String Function(int, int)>> filledCountLabelArg;

  final Arg<StratumFieldStyle> styleArg;

  final Arg<bool> disabledArg;

  final Arg<Preset<StratumPinInputCustomStyle>> customStyleArg;

  RequiredPreset<String> get semanticLabel => semanticLabelArg.value;

  RequiredPreset<int> get length => lengthArg.value;

  bool get autofocus => autofocusArg.value;

  bool get secure => secureArg.value;

  Preset<String> get errorText => errorTextArg.value;

  Preset<String> get reference => referenceArg.value;

  Preset<String Function(String)> get referenceLabel => referenceLabelArg.value;

  Preset<String Function(int)> get codeLengthLabel => codeLengthLabelArg.value;

  Preset<String Function(int, int)> get filledCountLabel =>
      filledCountLabelArg.value;

  StratumFieldStyle get style => styleArg.value;

  bool get disabled => disabledArg.value;

  Preset<StratumPinInputCustomStyle> get customStyle => customStyleArg.value;

  @override
  List<Arg?> get list => [
    semanticLabelArg,
    lengthArg,
    autofocusArg,
    secureArg,
    errorTextArg,
    referenceArg,
    referenceLabelArg,
    codeLengthLabelArg,
    filledCountLabelArg,
    styleArg,
    disabledArg,
    customStyleArg,
  ];
}
