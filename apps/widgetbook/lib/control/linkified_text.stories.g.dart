// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'linkified_text.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<LinkifiedText, StoryArgs<LinkifiedText>>;
typedef _Scenario = LinkifiedTextScenario;
typedef _Defaults = LinkifiedTextDefaults;
typedef _Story = LinkifiedTextStory;
typedef _Args = LinkifiedTextKnobsArgs;
final LinkifiedTextComponent =
    Component<LinkifiedText, StoryArgs<LinkifiedText>>(
      name: componentMeta.name ?? 'LinkifiedText',
      path: componentMeta.path ?? 'control',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Shows running text whose links are real links: each `[text](address)`,
bare `http://`, `https://`, or `www.` address, and email address in
[text] becomes an inline link, and every other character shows as
written.

Each link is its own Tab stop and screen reader link, drawn in the
surrounding [style] with the link color and an underline. A link that
does not fit the rest of a line moves whole to the next one; a link
wider than a line wraps its words inside its own box. The package never
opens an address: [onLinkPressed] does.

On a `MediaPlate`, the running text and the links take the plate's color.

## Use when

- A sentence or paragraph comes from text you do not lay out yourself,
  such as a consent line, a message, or a description with addresses
  in it

## Don't use when

- The text holds a single link that stands on its own line; use
  [StratumLinkText] instead
- The text is markdown beyond links; no other syntax applies here

## Accessibility

- Each link reads as a link labelled by its words; an https or http link
  adds the built-in "opens in a new tab", or [externalLabel]
- Tab reaches each link in reading order; a disabled widget has no Tab
  stop and every link reads disabled
- An inline link is exempt from the 24 px target size, as the WCAG 2.5.8
  inline exception allows
- The underline and the outside icon keep a link recognizable without
  color''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef LinkifiedTextScenario = Scenario<LinkifiedText, LinkifiedTextKnobsArgs>;
typedef LinkifiedTextDefaults = Defaults<LinkifiedText, LinkifiedTextKnobsArgs>;

class LinkifiedTextStory extends Story<LinkifiedText, LinkifiedTextKnobsArgs> {
  LinkifiedTextStory({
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

class LinkifiedTextKnobsArgs extends StoryArgs<LinkifiedText> {
  LinkifiedTextKnobsArgs({
    required Arg<RequiredPreset<String>> text,
    required Arg<Preset<bool Function(Uri)>> isExternal,
    required Arg<Preset<String>> externalLabel,
    required Arg<Preset<TextStyle>> style,
    Arg<bool>? disabled,
    Arg<ThemeMode?>? themeMode,
  }) : this.textArg = $initArg('text', text, null)!,
       this.isExternalArg = $initArg('isExternal', isExternal, null)!,
       this.externalLabelArg = $initArg('externalLabel', externalLabel, null)!,
       this.styleArg = $initArg('style', style, null)!,
       this.disabledArg = $initArg('disabled', disabled, BoolArg(false))!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode,
         NullableEnumArg<ThemeMode>(null, values: ThemeMode.values),
       )!;

  LinkifiedTextKnobsArgs.fixed({
    required RequiredPreset<String> text,
    required Preset<bool Function(Uri)> isExternal,
    required Preset<String> externalLabel,
    required Preset<TextStyle> style,
    bool disabled = false,
    ThemeMode? themeMode = null,
  }) : this.textArg = $initArg('text', Arg.fixed(text), null)!,
       this.isExternalArg = $initArg(
         'isExternal',
         Arg.fixed(isExternal),
         null,
       )!,
       this.externalLabelArg = $initArg(
         'externalLabel',
         Arg.fixed(externalLabel),
         null,
       )!,
       this.styleArg = $initArg('style', Arg.fixed(style), null)!,
       this.disabledArg = $initArg('disabled', Arg.fixed(disabled), null)!,
       this.themeModeArg = $initArg(
         'themeMode',
         themeMode == null ? null : Arg.fixed(themeMode),
         null,
       );

  final Arg<RequiredPreset<String>> textArg;

  final Arg<Preset<bool Function(Uri)>> isExternalArg;

  final Arg<Preset<String>> externalLabelArg;

  final Arg<Preset<TextStyle>> styleArg;

  final Arg<bool> disabledArg;

  final Arg<ThemeMode?>? themeModeArg;

  RequiredPreset<String> get text => textArg.value;

  Preset<bool Function(Uri)> get isExternal => isExternalArg.value;

  Preset<String> get externalLabel => externalLabelArg.value;

  Preset<TextStyle> get style => styleArg.value;

  bool get disabled => disabledArg.value;

  ThemeMode? get themeMode => themeModeArg?.value;

  @override
  List<Arg?> get list => [
    textArg,
    isExternalArg,
    externalLabelArg,
    styleArg,
    disabledArg,
    themeModeArg,
  ];
}
