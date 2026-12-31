import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_attachment.dart';
import 'package:flutter_stratum_ui/src/components/common/model/file_attachment/stratum_file_attachment_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/file_attachment.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../kit/accessibility_scenarios.dart';
import '../kit/callback_report.dart';
import '../kit/docs/catalog_docs.dart';
import '../kit/docs/catalog_usage.dart';
import '../kit/docs/stratum_docs.dart';
import '../kit/docs/usage_example.dart';
import '../kit/example_scenario.dart';
import '../kit/playground_frame.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'file_attachment_knobs.dart';

part 'file_attachment.stories.g.dart';
part 'file_attachment.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumFileAttachment(
  files: sampleAttachmentFiles(context),
  onFilePressed: (file) {},
  onOverflowPressed: () {},
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ?node-id=40000053-3472',
  ),
  usage: _$usage,
  dos: [
    'Pass the files of one message, each with its full name and extension: '
        'the extension tells the reader which app opens the file.',
    'Pass onFilePressed so each name is a link, then open the file in the '
        'app; the package never opens one.',
    'Pass moreFilesLabel to name the "+ N" count in your own words for a '
        'screen reader.',
    'Pass onOverflowPressed to let the reader see every file; without it the '
        '"+ N" count is plain text.',
  ],
  donts: [
    'List images here; the media attachment draws them as thumbnails.',
    'Shorten a name to hide its extension.',
    'Use it to rename or delete files; open a file detail panel instead.',
  ],
  accessibility: [
    'Each name reads as a link, "name, kind word", in English or Thai; '
        'fileLabel replaces that text.',
    'Tab moves across the names and then the count; Enter or a tap runs '
        'the callback with that file.',
    'Each link keeps the platform\'s smallest tap target around the drawn '
        'row.',
    'A name keeps its underline and paperclip, so it never reads by color '
        'alone.',
  ],
);

const meta = Meta(StratumFileAttachment.new, argsType: FileAttachmentKnobs.new);

final componentMeta = ComponentMeta(
  name: 'File attachment',
  path: CatalogFolder.chat,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// A fresh set of knobs: one per constructor param but the callbacks, then the
/// two helper knobs.
FileAttachmentKnobsArgs _knobs() => FileAttachmentKnobsArgs(
  files: RequiredPresetArg(
    fileAttachmentFilesPresets.last,
    name: 'files',
    values: fileAttachmentFilesPresets,
  ),
  visible: IntArg(
    2,
    name: 'visible',
    style: const SliderIntArgStyle(min: 1, max: 5, divisions: 4),
  ),
  fileLabel: presetKnob('fileLabel', fileAttachmentLabelPresets),
  moreFilesLabel: presetKnob(
    'moreFilesLabel',
    fileAttachmentMoreFilesLabelPresets,
  ),
  customStyle: presetKnob('customStyle', fileAttachmentCustomStylePresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
FileAttachmentKnobsArgs _fixedKnobs() => FileAttachmentKnobsArgs.fixed(
  files: fileAttachmentFilesPresets.last,
  fileLabel: fileAttachmentLabelPresets.first,
  moreFilesLabel: fileAttachmentMoreFilesLabelPresets.first,
  customStyle: fileAttachmentCustomStylePresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumFileAttachment _frameChild(
  BuildContext context,
  FileAttachmentKnobsArgs args,
) => _attachment(context, 2);

/// An attachment of the first [count] sample files, its links doing nothing.
StratumFileAttachment _attachment(BuildContext context, int count) =>
    StratumFileAttachment(
      files: sampleFiles(context, count),
      onFilePressed: (file) {},
      onOverflowPressed: () {},
    );

/// The attachment the Accessibility scenarios draw.
Widget _accessible(BuildContext context) => _attachment(context, 5);

/// The cues the High contrast scenario names beside the link color.
final _contrastStates = [
  AccessibilityState(
    name: const SampleText(th: 'ชื่อไฟล์', en: 'File name'),
    cue: const SampleText(
      th: 'ขีดเส้นใต้และไอคอนคลิปหนีบกระดาษ',
      en: 'The underline and the paperclip',
    ),
    build: (context) => _attachment(context, 1),
  ),
];

/// The three lengths of a list, then the names and the count as links or as
/// plain text.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    VariantSection(
      title: 'files',
      cells: [
        VariantCell(caption: 'one', child: _attachment(context, 1)),
        VariantCell(caption: 'two', child: _attachment(context, 2)),
        VariantCell(caption: 'five, visible 2', child: _attachment(context, 5)),
      ],
    ),
    VariantSection(
      title: 'links',
      cells: [
        VariantCell(caption: 'names and count', child: _attachment(context, 5)),
        VariantCell(
          caption: 'names only',
          child: StratumFileAttachment(
            files: sampleFiles(context, 5),
            onFilePressed: (file) {},
          ),
        ),
        VariantCell(
          caption: 'plain text',
          child: StratumFileAttachment(files: sampleFiles(context, 5)),
        ),
      ],
    ),
    VariantSection(
      title: 'custom style',
      cells: [
        for (final preset in fileAttachmentCustomStylePresets.skip(1))
          VariantCell(
            caption: preset.name,
            child: StratumFileAttachment(
              files: sampleFiles(context, 2),
              onFilePressed: (file) {},
              customStyle: preset.build(context),
            ),
          ),
      ],
    ),
  ],
);

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: (context, args) => StratumFileAttachment(
    files: args.files.valueOf(context),
    visible: args.visible,
    fileLabel: args.fileLabel.build(context),
    moreFilesLabel: args.moreFilesLabel.build(context),
    customStyle: args.customStyle.build(context),
    onFilePressed: args.pressable
        ? reportValue(context, 'onFilePressed')
        : null,
    onOverflowPressed: args.expandable
        ? reportCallback(context, 'onOverflowPressed')
        : null,
  ),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (context, _, _) => _variantsGrid(context),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _accessible,
    states: _contrastStates,
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _contractScenario = 'Messaging - a contract sent as two files';
const _ticketScenario = 'Support - a ticket with a bundle of screenshots';
const _sheetScenario = 'Team - one spreadsheet shared in a thread';

const _contractText = SampleText(
  th: 'ส่งสัญญาฉบับแก้ไขให้แล้วนะคะ',
  en: 'Here is the revised contract.',
);
const _ticketText = SampleText(
  th: 'แนบภาพหน้าจอและบันทึกข้อผิดพลาดมาด้วย',
  en: 'Screenshots and the error log are attached.',
);
const _sheetText = SampleText(
  th: 'อัปเดตงบประมาณล่าสุดแล้ว',
  en: 'The latest budget is in.',
);

Widget _scene(BuildContext context, SampleText text, Widget attachment) =>
    ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      gap: context.theme.space.xs,
      style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
      children: [
        StratumSlot(name: text.of(context)),
        attachment,
      ],
    );

Widget _contractScene(BuildContext context) =>
    _scene(context, _contractText, _attachment(context, 2));

Widget _ticketScene(BuildContext context) =>
    _scene(context, _ticketText, _attachment(context, 5));

Widget _sheetScene(BuildContext context) =>
    _scene(context, _sheetText, _attachment(context, 1));

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _contractScenario, scene: _contractScene),
    ExampleScenario(name: _ticketScenario, scene: _ticketScene),
    ExampleScenario(name: _sheetScenario, scene: _sheetScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
