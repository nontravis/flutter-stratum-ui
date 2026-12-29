// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'address_text.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumAddressText, StoryArgs<StratumAddressText>>;
typedef _Scenario = StratumAddressTextScenario;
typedef _Defaults = StratumAddressTextDefaults;
typedef _Story = StratumAddressTextStory;
typedef _Args = AddressTextKnobsArgs;
final StratumAddressTextComponent =
    Component<StratumAddressText, StoryArgs<StratumAddressText>>(
      name: componentMeta.name ?? 'StratumAddressText',
      path: componentMeta.path ?? 'display',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Shows a long code on one line, its first and last characters strong so
people can check it by its ends, and copies the whole code on a press.

Also called: Wallet address, Account number, Hash.

A cut code shows whole in a tooltip on a pointer rest, a long press, and
keyboard focus, and joins no text selection. The same tooltip shows
"Copied" or "Copy failed" for 1.5 s after a press. It needs an `Overlay`
above, as an app's `MaterialApp` gives.

## Use when

- People compare a code, such as a wallet address before a transfer

## Don't use when

- The value is an amount
- The value is source code or a command

## Accessibility

- Reads [name], then the whole code character by character, however little
  of it shows, as a button with the action "Copy" and [name]; a code with
  [copiesOnPress] false reads as plain text
- Is one Tab stop with its button; Enter or Space copies
- Announces "Copied" or "Copy failed", and focus does not move
- Takes the platform's least target size in the layout, so codes in close
  rows share no target
- Shows and hides the copy button at once under reduced motion''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumAddressTextScenario =
    Scenario<StratumAddressText, AddressTextKnobsArgs>;
typedef StratumAddressTextDefaults =
    Defaults<StratumAddressText, AddressTextKnobsArgs>;

class StratumAddressTextStory
    extends Story<StratumAddressText, AddressTextKnobsArgs> {
  StratumAddressTextStory({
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

class AddressTextKnobsArgs extends StoryArgs<StratumAddressText> {
  AddressTextKnobsArgs({
    required Arg<RequiredPreset<String>> code,
    Arg<StratumAddressTextLayout>? layout,
    required Arg<RequiredPreset<FontSize>> fontSize,
    required Arg<Preset<String>> prefix,
    Arg<int>? startLength,
    Arg<int>? endLength,
    Arg<bool>? showCopyButton,
    Arg<bool>? copiesOnPress,
    required Arg<Preset<String>> name,
    required Arg<Preset<String>> copyLabel,
    required Arg<Preset<String>> copiedLabel,
    required Arg<Preset<String>> copyFailedLabel,
    Arg<ThemeMode?>? themeMode,
    required Arg<Preset<WidgetStyle>> customStyle,
  }) : this.codeArg = $initArg('code', code, null)!,
       this.layoutArg = $initArg(
         'layout',
         layout,
         EnumArg<StratumAddressTextLayout>(
           StratumAddressTextLayout.short,
           values: StratumAddressTextLayout.values,
         ),
       )!,
       this.fontSizeArg = $initArg('fontSize', fontSize, null)!,
       this.prefixArg = $initArg('prefix', prefix, null)!,
       this.startLengthArg = $initArg('startLength', startLength, IntArg(4))!,
       this.endLengthArg = $initArg('endLength', endLength, IntArg(4))!,
       this.showCopyButtonArg = $initArg(
         'showCopyButton',
         showCopyButton,
         BoolArg(false),
       )!,
       this.copiesOnPressArg = $initArg(
         'copiesOnPress',
         copiesOnPress,
         BoolArg(true),
       )!,
       this.nameArg = $initArg('name', name, null)!,
       this.copyLabelArg = $initArg('copyLabel', copyLabel, null)!,
       this.copiedLabelArg = $initArg('copiedLabel', copiedLabel, null)!,
       this.copyFailedLabelArg = $initArg(
         'copyFailedLabel',
         copyFailedLabel,
         null,
       )!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode,
         NullableEnumArg<ThemeMode>(null, values: ThemeMode.values),
       )!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!;

  AddressTextKnobsArgs.fixed({
    required RequiredPreset<String> code,
    StratumAddressTextLayout layout = StratumAddressTextLayout.short,
    required RequiredPreset<FontSize> fontSize,
    required Preset<String> prefix,
    int startLength = 4,
    int endLength = 4,
    bool showCopyButton = false,
    bool copiesOnPress = true,
    required Preset<String> name,
    required Preset<String> copyLabel,
    required Preset<String> copiedLabel,
    required Preset<String> copyFailedLabel,
    ThemeMode? themeMode = null,
    required Preset<WidgetStyle> customStyle,
  }) : this.codeArg = $initArg('code', Arg.fixed(code), null)!,
       this.layoutArg = $initArg('layout', Arg.fixed(layout), null)!,
       this.fontSizeArg = $initArg('fontSize', Arg.fixed(fontSize), null)!,
       this.prefixArg = $initArg('prefix', Arg.fixed(prefix), null)!,
       this.startLengthArg = $initArg(
         'startLength',
         Arg.fixed(startLength),
         null,
       )!,
       this.endLengthArg = $initArg('endLength', Arg.fixed(endLength), null)!,
       this.showCopyButtonArg = $initArg(
         'showCopyButton',
         Arg.fixed(showCopyButton),
         null,
       )!,
       this.copiesOnPressArg = $initArg(
         'copiesOnPress',
         Arg.fixed(copiesOnPress),
         null,
       )!,
       this.nameArg = $initArg('name', Arg.fixed(name), null)!,
       this.copyLabelArg = $initArg('copyLabel', Arg.fixed(copyLabel), null)!,
       this.copiedLabelArg = $initArg(
         'copiedLabel',
         Arg.fixed(copiedLabel),
         null,
       )!,
       this.copyFailedLabelArg = $initArg(
         'copyFailedLabel',
         Arg.fixed(copyFailedLabel),
         null,
       )!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode == null ? null : Arg.fixed(themeMode),
         null,
       ),
       this.customStyleArg = $initArg(
         'customStyle',
         Arg.fixed(customStyle),
         null,
       )!;

  final Arg<RequiredPreset<String>> codeArg;

  final Arg<StratumAddressTextLayout> layoutArg;

  final Arg<RequiredPreset<FontSize>> fontSizeArg;

  final Arg<Preset<String>> prefixArg;

  final Arg<int> startLengthArg;

  final Arg<int> endLengthArg;

  final Arg<bool> showCopyButtonArg;

  final Arg<bool> copiesOnPressArg;

  final Arg<Preset<String>> nameArg;

  final Arg<Preset<String>> copyLabelArg;

  final Arg<Preset<String>> copiedLabelArg;

  final Arg<Preset<String>> copyFailedLabelArg;

  final Arg<ThemeMode?>? themeModeArg;

  final Arg<Preset<WidgetStyle>> customStyleArg;

  RequiredPreset<String> get code => codeArg.value;

  StratumAddressTextLayout get layout => layoutArg.value;

  RequiredPreset<FontSize> get fontSize => fontSizeArg.value;

  Preset<String> get prefix => prefixArg.value;

  int get startLength => startLengthArg.value;

  int get endLength => endLengthArg.value;

  bool get showCopyButton => showCopyButtonArg.value;

  bool get copiesOnPress => copiesOnPressArg.value;

  Preset<String> get name => nameArg.value;

  Preset<String> get copyLabel => copyLabelArg.value;

  Preset<String> get copiedLabel => copiedLabelArg.value;

  Preset<String> get copyFailedLabel => copyFailedLabelArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  Preset<WidgetStyle> get customStyle => customStyleArg.value;

  @override
  List<Arg?> get list => [
    codeArg,
    layoutArg,
    fontSizeArg,
    prefixArg,
    startLengthArg,
    endLengthArg,
    showCopyButtonArg,
    copiesOnPressArg,
    nameArg,
    copyLabelArg,
    copiedLabelArg,
    copyFailedLabelArg,
    themeModeArg,
    customStyleArg,
  ];
}
