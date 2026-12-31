// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'file.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component = Component<StratumFile, StoryArgs<StratumFile>>;
typedef _Scenario = StratumFileScenario;
typedef _Defaults = StratumFileDefaults;
typedef _Story = StratumFileStory;
typedef _Args = FileKnobsArgs;
final StratumFileComponent = Component<StratumFile, StoryArgs<StratumFile>>(
  name: componentMeta.name ?? 'StratumFile',
  path: componentMeta.path ?? 'display',
  docsBuilder: componentMeta.docsBuilder,
  docComment: r'''Shows a file as a mark beside its name.

Also called: File Chip, Attachment.

A file name can hold characters nobody sees and marks that turn the text
around, which make a program look like a picture. The row shows, reads, and
marks [name] without them, with a line break or a run of spaces as one
space, and a very long name loses its middle. When nothing visible is left,
the row shows the kind word in the name's place.

The mark follows the extension of that cleaned name, read after its last dot
and compared without case: a known extension, such as `pdf`, shows that
format's label in the format's color. Any other name, including one with
no extension or a trailing dot, shows the glyph of [kind], or the plain
file glyph when [kind] is null.

At the small [size] steps the mark is the glyph of the file's kind, with
no tile, and the name takes the small text; a known format shows the
glyph of its kind.

A name too long for its row shortens in the middle on one line and keeps
its extension. [style] has no effect at the small steps, which draw the
glyph only.

[customHeight] is the height in logical px of the mark, the tile's tall
side; the width keeps the ratio of the step's mark. It picks the size step
that sets the text and the form, and it sets no width: an app-wide width
still applies. Null draws the step's mark.

While [loading], shows a skeleton of the mark and the name at the same
size on one shared shimmer, then fades to the file on the theme's normal
motion; reduced motion swaps them at once and stops the shimmer.

## Use when

- Listing an attachment or a download by its name

## Don't use when

- The file is an image the user should see; use the image instead

## Accessibility

- Reads as one node, "name, kind word, details", with the whole cleaned
  name even when a narrow row shortens it in the middle; with no name left,
  "kind word, details". The kind word is built in, in English and Thai, and
  the mark is hidden from the screen reader
- Reads [loadingLabel], else the built-in loading label, while [loading]
- With [onPressed], reads as one button, takes focus, and activates on tap,
  Enter, and Space; the platform's tap-target size sets the target, so the
  hit area grows past a small row that draws smaller. Without it, and
  while [loading], takes no focus and no tap''',
  stories: [
    $Playground..$generatedName = 'Playground',
    $Variants..$generatedName = 'Variants',
    $Accessibility..$generatedName = 'Accessibility',
    $Example..$generatedName = 'Example',
  ],
);
typedef StratumFileScenario = Scenario<StratumFile, FileKnobsArgs>;
typedef StratumFileDefaults = Defaults<StratumFile, FileKnobsArgs>;

class StratumFileStory extends Story<StratumFile, FileKnobsArgs> {
  StratumFileStory({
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

class FileKnobsArgs extends StoryArgs<StratumFile> {
  FileKnobsArgs({
    required Arg<RequiredPreset<String>> name,
    required Arg<Preset<String>> loadingLabel,
    required Arg<Preset<String>> details,
    Arg<StratumFileKind?>? kind,
    required Arg<Preset<String>> kindLabel,
    required Arg<Preset<String>> semanticsLabel,
    Arg<StratumFileStyle>? style,
    Arg<WidgetSize?>? size,
    required Arg<Preset<double>> customHeight,
    Arg<bool>? loading,
    required Arg<Preset<WidgetStyle>> customStyle,
    required Arg<Preset<StratumFileMetrics>> metrics,
  }) : this.nameArg = $initArg('name', name, null)!,
       this.loadingLabelArg = $initArg('loadingLabel', loadingLabel, null)!,
       this.detailsArg = $initArg('details', details, null)!,
       this.kindArg = $initArg(
         'kind',
         kind,
         NullableEnumArg<StratumFileKind>(null, values: StratumFileKind.values),
       )!,
       this.kindLabelArg = $initArg('kindLabel', kindLabel, null)!,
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
       this.sizeArg = $initArg(
         'size',
         size,
         NullableEnumArg<WidgetSize>(null, values: WidgetSize.values),
       )!,
       this.customHeightArg = $initArg('customHeight', customHeight, null)!,
       this.loadingArg = $initArg('loading', loading, BoolArg(false))!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!,
       this.metricsArg = $initArg('metrics', metrics, null)!;

  FileKnobsArgs.fixed({
    required RequiredPreset<String> name,
    required Preset<String> loadingLabel,
    required Preset<String> details,
    StratumFileKind? kind = null,
    required Preset<String> kindLabel,
    required Preset<String> semanticsLabel,
    StratumFileStyle style = StratumFileStyle.outline,
    WidgetSize? size = null,
    required Preset<double> customHeight,
    bool loading = false,
    required Preset<WidgetStyle> customStyle,
    required Preset<StratumFileMetrics> metrics,
  }) : this.nameArg = $initArg('name', Arg.fixed(name), null)!,
       this.loadingLabelArg = $initArg(
         'loadingLabel',
         Arg.fixed(loadingLabel),
         null,
       )!,
       this.detailsArg = $initArg('details', Arg.fixed(details), null)!,
       this.kindArg = $initArg(
         'kind',
         kind == null ? null : Arg.fixed(kind),
         null,
       ),
       this.kindLabelArg = $initArg('kindLabel', Arg.fixed(kindLabel), null)!,
       this.semanticsLabelArg = $initArg(
         'semanticsLabel',
         Arg.fixed(semanticsLabel),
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
       this.loadingArg = $initArg('loading', Arg.fixed(loading), null)!,
       this.customStyleArg = $initArg(
         'customStyle',
         Arg.fixed(customStyle),
         null,
       )!,
       this.metricsArg = $initArg('metrics', Arg.fixed(metrics), null)!;

  final Arg<RequiredPreset<String>> nameArg;

  final Arg<Preset<String>> loadingLabelArg;

  final Arg<Preset<String>> detailsArg;

  final Arg<StratumFileKind?>? kindArg;

  final Arg<Preset<String>> kindLabelArg;

  final Arg<Preset<String>> semanticsLabelArg;

  final Arg<StratumFileStyle> styleArg;

  final Arg<WidgetSize?>? sizeArg;

  final Arg<Preset<double>> customHeightArg;

  final Arg<bool> loadingArg;

  final Arg<Preset<WidgetStyle>> customStyleArg;

  final Arg<Preset<StratumFileMetrics>> metricsArg;

  RequiredPreset<String> get name => nameArg.value;

  Preset<String> get loadingLabel => loadingLabelArg.value;

  Preset<String> get details => detailsArg.value;

  StratumFileKind? get kind => kindArg?.value;

  Preset<String> get kindLabel => kindLabelArg.value;

  Preset<String> get semanticsLabel => semanticsLabelArg.value;

  StratumFileStyle get style => styleArg.value;

  WidgetSize? get size => sizeArg?.value;

  Preset<double> get customHeight => customHeightArg.value;

  bool get loading => loadingArg.value;

  Preset<WidgetStyle> get customStyle => customStyleArg.value;

  Preset<StratumFileMetrics> get metrics => metricsArg.value;

  @override
  List<Arg?> get list => [
    nameArg,
    loadingLabelArg,
    detailsArg,
    kindArg,
    kindLabelArg,
    semanticsLabelArg,
    styleArg,
    sizeArg,
    customHeightArg,
    loadingArg,
    customStyleArg,
    metricsArg,
  ];
}
