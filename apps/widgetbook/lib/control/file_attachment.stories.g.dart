// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_import, prefer_relative_imports, directives_ordering, unused_element, strict_raw_type

part of 'file_attachment.stories.dart';

// **************************************************************************
// StoryGenerator
// **************************************************************************

typedef _Component =
    Component<StratumFileAttachment, StoryArgs<StratumFileAttachment>>;
typedef _Scenario = StratumFileAttachmentScenario;
typedef _Defaults = StratumFileAttachmentDefaults;
typedef _Story = StratumFileAttachmentStory;
typedef _Args = FileAttachmentKnobsArgs;
final StratumFileAttachmentComponent =
    Component<StratumFileAttachment, StoryArgs<StratumFileAttachment>>(
      name: componentMeta.name ?? 'StratumFileAttachment',
      path: componentMeta.path ?? 'control',
      docsBuilder: componentMeta.docsBuilder,
      docComment: r'''Lists the files attached to one chat message by name, each row one link,
with a "+ N" count for the files it does not name.

Also called: Attached files, File list.

A name shows whole, with its extension, after a paperclip; a long name
wraps rather than losing the extension. The first [visible] files show; the
count of the rest follows as "+ 3", with a space before the number. The
design draws a row 32 px tall, padded 4 px on every side, in a list padded
6 px above and below and 8 px at each side, with 2 px between rows; a row
grows to the platform's smallest tap target (48 px on Android, 44 px on
iOS, 24 px on desktop and web) when the row is a link.

A file row, its paperclip and name together, is one link only when
[onFilePressed] is set, and the count only when [onOverflowPressed] is set;
with none, each reads as plain text, so no link is a dead control. The
package never opens a file: the app does.

## Use when

- One or more files, such as a .zip, .pdf, or .docx, are attached to a
  single chat message

## Don't use when

- The attachments are images; use the media attachment instead
- The user must rename or delete files; open a file detail panel instead

## Accessibility

- Each row reads as one link, "name, kind word", such as "Report.pdf,
  document", in English or Thai; [fileLabel] replaces that text
- Tab moves across the rows and then the count in reading order; Enter
  or a tap anywhere on a row runs [onFilePressed] with that file; hover
  and press shade the whole row
- Each link's target grows to the platform's smallest tap target around
  the drawn row
- A name keeps its faint underline and the paperclip, so it never reads by
  color alone; the count draws no underline; under high contrast the names
  and their underline draw at full strength
- The count shows "+ 3" and reads "3 more files", or [moreFilesLabel]''',
      stories: [
        $Playground..$generatedName = 'Playground',
        $Variants..$generatedName = 'Variants',
        $Accessibility..$generatedName = 'Accessibility',
        $Example..$generatedName = 'Example',
      ],
    );
typedef StratumFileAttachmentScenario =
    Scenario<StratumFileAttachment, FileAttachmentKnobsArgs>;
typedef StratumFileAttachmentDefaults =
    Defaults<StratumFileAttachment, FileAttachmentKnobsArgs>;

class StratumFileAttachmentStory
    extends Story<StratumFileAttachment, FileAttachmentKnobsArgs> {
  StratumFileAttachmentStory({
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

class FileAttachmentKnobsArgs extends StoryArgs<StratumFileAttachment> {
  FileAttachmentKnobsArgs({
    required Arg<RequiredPreset<List<StratumChatAttachmentFile>>> files,
    Arg<int>? visible,
    required Arg<Preset<String Function(StratumChatAttachmentFile)>> fileLabel,
    required Arg<Preset<String Function(int)>> moreFilesLabel,
    required Arg<Preset<StratumFileAttachmentCustomStyle>> customStyle,
    Arg<bool>? pressable,
    Arg<bool>? expandable,
  }) : this.filesArg = $initArg('files', files, null)!,
       this.visibleArg = $initArg('visible', visible, IntArg(2))!,
       this.fileLabelArg = $initArg('fileLabel', fileLabel, null)!,
       this.moreFilesLabelArg = $initArg(
         'moreFilesLabel',
         moreFilesLabel,
         null,
       )!,
       this.customStyleArg = $initArg('customStyle', customStyle, null)!,
       this.pressableArg = $initArg('pressable', pressable, BoolArg(true))!,
       this.expandableArg = $initArg('expandable', expandable, BoolArg(true))!;

  FileAttachmentKnobsArgs.fixed({
    required RequiredPreset<List<StratumChatAttachmentFile>> files,
    int visible = 2,
    required Preset<String Function(StratumChatAttachmentFile)> fileLabel,
    required Preset<String Function(int)> moreFilesLabel,
    required Preset<StratumFileAttachmentCustomStyle> customStyle,
    bool pressable = true,
    bool expandable = true,
  }) : this.filesArg = $initArg('files', Arg.fixed(files), null)!,
       this.visibleArg = $initArg('visible', Arg.fixed(visible), null)!,
       this.fileLabelArg = $initArg('fileLabel', Arg.fixed(fileLabel), null)!,
       this.moreFilesLabelArg = $initArg(
         'moreFilesLabel',
         Arg.fixed(moreFilesLabel),
         null,
       )!,
       this.customStyleArg = $initArg(
         'customStyle',
         Arg.fixed(customStyle),
         null,
       )!,
       this.pressableArg = $initArg('pressable', Arg.fixed(pressable), null)!,
       this.expandableArg = $initArg(
         'expandable',
         Arg.fixed(expandable),
         null,
       )!;

  final Arg<RequiredPreset<List<StratumChatAttachmentFile>>> filesArg;

  final Arg<int> visibleArg;

  final Arg<Preset<String Function(StratumChatAttachmentFile)>> fileLabelArg;

  final Arg<Preset<String Function(int)>> moreFilesLabelArg;

  final Arg<Preset<StratumFileAttachmentCustomStyle>> customStyleArg;

  final Arg<bool> pressableArg;

  final Arg<bool> expandableArg;

  RequiredPreset<List<StratumChatAttachmentFile>> get files => filesArg.value;

  int get visible => visibleArg.value;

  Preset<String Function(StratumChatAttachmentFile)> get fileLabel =>
      fileLabelArg.value;

  Preset<String Function(int)> get moreFilesLabel => moreFilesLabelArg.value;

  Preset<StratumFileAttachmentCustomStyle> get customStyle =>
      customStyleArg.value;

  bool get pressable => pressableArg.value;

  bool get expandable => expandableArg.value;

  @override
  List<Arg?> get list => [
    filesArg,
    visibleArg,
    fileLabelArg,
    moreFilesLabelArg,
    customStyleArg,
    pressableArg,
    expandableArg,
  ];
}
