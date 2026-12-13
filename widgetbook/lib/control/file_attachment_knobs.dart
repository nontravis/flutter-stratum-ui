import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_attachment.dart';
import 'package:flutter_stratum_ui/src/components/common/model/file_attachment/stratum_file_attachment_custom_style.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/preset.dart';
import '../kit/sample_text.dart';

/// One field per `StratumFileAttachment` constructor param but the two
/// callbacks, the `argsType` of its stories, then the helper knobs `pressable`
/// and `expandable`.
///
/// The callbacks have no field: the story passes callbacks that report
/// `onFilePressed called` and `onOverflowPressed called`. `pressable` decides
/// whether `onFilePressed` is set, which turns each name into a link, and
/// `expandable` whether `onOverflowPressed` is set, which does the same for
/// the count.
class FileAttachmentKnobs {
  const FileAttachmentKnobs({
    required this.files,
    this.visible = 2,
    required this.fileLabel,
    required this.moreFilesLabel,
    required this.customStyle,
    this.pressable = true,
    this.expandable = true,
  });

  final RequiredPreset<List<StratumChatAttachmentFile>> files;
  final int visible;
  final Preset<String Function(StratumChatAttachmentFile file)> fileLabel;
  final Preset<String Function(int hidden)> moreFilesLabel;
  final Preset<StratumFileAttachmentCustomStyle> customStyle;
  final bool pressable;
  final bool expandable;
}

const _report = SampleText(th: 'รายงาน.pdf', en: 'Report.pdf');
const _budget = SampleText(th: 'งบประมาณ.xlsx', en: 'Budget.xlsx');
const _notes = SampleText(th: 'บันทึก.txt', en: 'Notes.txt');
const _photos = SampleText(th: 'รูปภาพ.zip', en: 'Photos.zip');
const _deck = SampleText(th: 'งานนำเสนอ.pptx', en: 'Deck.pptx');

/// The files a sample message attaches, five of them.
List<StratumChatAttachmentFile> sampleAttachmentFiles(BuildContext context) => [
  for (final (id, name) in [
    ('report', _report),
    ('budget', _budget),
    ('notes', _notes),
    ('photos', _photos),
    ('deck', _deck),
  ])
    StratumChatAttachmentFile(id: id, name: name.of(context)),
];

/// The first [count] files of [sampleAttachmentFiles].
List<StratumChatAttachmentFile> sampleFiles(BuildContext context, int count) =>
    sampleAttachmentFiles(context).take(count).toList();

/// One file, two files, which fill both rows, and five files, which add the
/// "+ 3" count.
final fileAttachmentFilesPresets =
    <RequiredPreset<List<StratumChatAttachmentFile>>>[
      RequiredPreset('One file', (context) => sampleFiles(context, 1)),
      RequiredPreset('Two files', (context) => sampleFiles(context, 2)),
      RequiredPreset('Five files', (context) => sampleFiles(context, 5)),
    ];

const _openLabel = SampleText(th: 'เปิด', en: 'Open');

/// `None`, which reads the name and the kind word, then one that reads "Open"
/// and the name.
final fileAttachmentLabelPresets =
    <Preset<String Function(StratumChatAttachmentFile file)>>[
      const Preset.none(),
      Preset(
        'Open the file',
        (context) =>
            (file) => '${_openLabel.of(context)} ${file.name}',
      ),
    ];

const _showLabel = SampleText(th: 'ดูไฟล์ที่ซ่อน:', en: 'Show hidden files:');

/// `None`, which reads "N more files", then one that reads "Show hidden files:" and
/// the number.
final fileAttachmentMoreFilesLabelPresets =
    <Preset<String Function(int hidden)>>[
      const Preset.none(),
      Preset(
        'Show hidden files',
        (context) =>
            (hidden) => '${_showLabel.of(context)} $hidden',
      ),
    ];

/// `None`, which draws the theme's colors, then two own looks: brand names and
/// a brand paperclip.
final fileAttachmentCustomStylePresets =
    <Preset<StratumFileAttachmentCustomStyle>>[
      const Preset.none(),
      Preset(
        'Brand names',
        (context) => StratumFileAttachmentCustomStyle(
          linkColor: context.theme.color.text.color.brand,
        ),
      ),
      Preset(
        'Brand paperclip',
        (context) => StratumFileAttachmentCustomStyle(
          iconColor: context.theme.color.icon.color.brand,
        ),
      ),
    ];
