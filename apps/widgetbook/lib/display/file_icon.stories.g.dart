// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'file_icon.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<StratumFileIcon, StoryArgs<StratumFileIcon>>;
typedef _Scenario = StratumFileIconScenario;
typedef _Defaults = StratumFileIconDefaults;
typedef _Story = StratumFileIconStory;
typedef _Args = FileIconKnobsArgs;
final StratumFileIconComponent =
    Component<StratumFileIcon, StoryArgs<StratumFileIcon>>(
      name: componentMeta.name ?? 'StratumFileIcon',
      path: componentMeta.path ?? 'display',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Shows the mark of a file format on its own, without a name beside it.

Also called: File Type Icon, File Badge.

[file] takes a whole file name, such as `Q3 report.pdf`, or a bare
extension, such as `pdf`, in any case. A known extension shows that
format's label in the format's color; any other text shows a blank page.
Draws the page in [style], outlined by default. The outlined page keeps the
light theme's colors in a dark app; the shaded one follows the theme.

## Use when

- Marking the type of a file where its name sits elsewhere, such as in a
  table cell, a thumbnail corner, or a picker
- Showing a file type by extension alone, without a file name

## Don't use when

- The mark sits beside the file's name; use [StratumFile] instead

## Accessibility

- Decorative by default: a screen reader skips it, since the file's name
  usually sits beside it
- Reads [semanticsLabel] as an image when the mark stands alone
- Takes no focus and no tap
- Holds the shimmer still while reduced motion is on''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumFileIconScenario = Scenario<StratumFileIcon, FileIconKnobsArgs>;
typedef StratumFileIconDefaults = Defaults<StratumFileIcon, FileIconKnobsArgs>;

class StratumFileIconStory extends Story<StratumFileIcon, FileIconKnobsArgs> {
  StratumFileIconStory({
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

class FileIconKnobsArgs extends StoryArgs<StratumFileIcon> {
  FileIconKnobsArgs({
    required Arg<RequiredPreset<String>> file,
    required Arg<Preset<String>> semanticsLabel,
    Arg<StratumFileStyle>? style,
    Arg<bool>? loading,
    required Arg<Preset<WidgetStyle>> customStyle,
  }) : this.fileArg = $initArg('file', file, null)!,
       this.semanticsLabelArg = $initArg(
         'semanticsLabel',
         semanticsLabel,
         null,
       )!,
       this.styleArg = $initArg(
         'style',
         style,
         EnumArg<StratumFileStyle>(
           StratumFileStyle.outline,
           values: StratumFileStyle.values,
         ),
       )!,
       this.loadingArg = $initArg('loading', loading, BoolArg(false))!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!;

  FileIconKnobsArgs.fixed({
    required RequiredPreset<String> file,
    required Preset<String> semanticsLabel,
    StratumFileStyle style = StratumFileStyle.outline,
    bool loading = false,
    required Preset<WidgetStyle> customStyle,
  }) : this.fileArg = $initArg('file', Arg.fixed(file), null)!,
       this.semanticsLabelArg = $initArg(
         'semanticsLabel',
         Arg.fixed(semanticsLabel),
         null,
       )!,
       this.styleArg = $initArg('style', Arg.fixed(style), null)!,
       this.loadingArg = $initArg('loading', Arg.fixed(loading), null)!,
       this.customStyleArg = $initArg(
         'customStyle',
         Arg.fixed(customStyle),
         null,
       )!;

  final Arg<RequiredPreset<String>> fileArg;

  final Arg<Preset<String>> semanticsLabelArg;

  final Arg<StratumFileStyle> styleArg;

  final Arg<bool> loadingArg;

  final Arg<Preset<WidgetStyle>> customStyleArg;

  RequiredPreset<String> get file => fileArg.value;

  Preset<String> get semanticsLabel => semanticsLabelArg.value;

  StratumFileStyle get style => styleArg.value;

  bool get loading => loadingArg.value;

  Preset<WidgetStyle> get customStyle => customStyleArg.value;

  @override
  List<Arg?> get list => [
    fileArg,
    semanticsLabelArg,
    styleArg,
    loadingArg,
    customStyleArg,
  ];
}
