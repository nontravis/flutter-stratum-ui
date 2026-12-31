import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/wrap_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/file/stratum_file_kind.dart';
import 'package:flutter_stratum_ui/src/components/common/model/file/stratum_file_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/file/stratum_file_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/space_directional.dart';
import 'package:flutter_stratum_ui/src/components/display/divider/divider.dart';
import 'package:flutter_stratum_ui/src/components/display/file/file.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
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
import 'file_knobs.dart';

part 'file.stories.g.dart';
part 'file.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => const StratumFile(name: 'budget.xlsx');

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=55722-50282',
  ),
  usage: _$usage,
  dos: [
    'Pass the whole file name with its extension: the mark follows the '
        'extension, whatever its case.',
    'Pass `kind` for names that may carry an extension with no mark, so the '
        'row still shows a glyph that fits.',
  ],
  donts: [
    'Show an image the user should see as a file row; use the image '
        'component instead.',
    'Rely on the mark alone to say what a file is; the name carries the '
        'meaning too.',
  ],
  accessibility: [
    'A screen reader reads the file name as one text node and skips the '
        'mark.',
    'With onPressed the row is one button that takes focus and activates on '
        'tap, Enter, and Space; without it the row takes no focus and no tap.',
    'A long name wraps beside the mark at 200% text scale.',
  ],
);

const meta = Meta(StratumFile.new, argsType: FileKnobs.new);

final componentMeta = ComponentMeta(
  name: 'File',
  path: CatalogFolder.file,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The extension of every format that has a mark of its own, grouped as the
/// design lays them out.
const _extensionGroups = <String, List<String>>{
  'image': ['jpg', 'png', 'webp', 'tiff', 'heic', 'svg', 'eps'],
  'video': ['avi', 'mp4', 'mov', 'mkv'],
  'audio': ['mp3', 'wav', 'm4a', 'aiff'],
  'document': ['pdf', 'docx', 'xlsx', 'txt', 'csv', 'pptx'],
  'code': ['html', 'css', 'js', 'json'],
  'archive': ['rar', 'zip'],
};

const _longName = SampleText(
  th: 'รายงานสรุปยอดขายประจำไตรมาสที่สี่ของปีงบประมาณนี้.pdf',
  en: 'Quarterly-sales-summary-for-the-fourth-quarter-of-this-fiscal-year.pdf',
);

final _names = <RequiredPreset<String>>[
  const RequiredPreset('PDF', _pdfName),
  const RequiredPreset('Upper case extension', _upperName),
  const RequiredPreset('No extension', _plainName),
  const RequiredPreset('Trailing dot', _dotName),
  const RequiredPreset('Unknown extension', _unknownName),
  RequiredPreset('Long name', (context) => _longName.of(context)),
  const RequiredPreset('Hidden U+202E, really an .exe', _turnedName),
  const RequiredPreset('Hidden characters only', _hiddenName),
];

String _pdfName(BuildContext context) => 'report.pdf';

String _upperName(BuildContext context) => 'PHOTO.JPG';

String _plainName(BuildContext context) => 'notes';

String _dotName(BuildContext context) => 'notes.';

String _unknownName(BuildContext context) => 'notes.xyz';

String _turnedName(BuildContext context) => 'invoice_\u202Efdp.exe';

String _hiddenName(BuildContext context) => '\u202E\u200B';

const _sizeAndDate = SampleText(th: '2.4 MB · 3 พ.ค.', en: '2.4 MB · 3 May');

const _longDetails = SampleText(
  th: '2.4 MB · 3 พฤษภาคม 2569 · แชร์โดยสมชายให้ทีมการเงินทั้งหมด',
  en: '2.4 MB · 3 May 2026 · shared by Somchai with the whole finance team',
);

final _details = <Preset<String>>[
  const Preset.none(),
  Preset('Size and date', (context) => _sizeAndDate.of(context)),
  Preset('Long text', (context) => _longDetails.of(context)),
];

const _fetchingLabel = SampleText(th: 'กำลังดึงไฟล์', en: 'Fetching file');

final _loadingLabels = <Preset<String>>[
  const Preset.none(),
  Preset('Fetching file', (context) => _fetchingLabel.of(context)),
];

const _contractLabel = SampleText(th: 'สัญญา', en: 'contract');

final _kindLabels = <Preset<String>>[
  const Preset.none(),
  Preset('Contract', (context) => _contractLabel.of(context)),
];

const _wholeRowLabel = SampleText(
  th: 'รายงานประจำไตรมาส ไฟล์ PDF ขนาด 2.4 MB',
  en: 'Quarterly report, PDF file, 2.4 MB',
);

final _semanticsLabels = <Preset<String>>[
  const Preset.none(),
  Preset('Whole row', (context) => _wholeRowLabel.of(context)),
];

final _styles = <Preset<WidgetStyle>>[
  const Preset.none(),
  const Preset('Padded', _padded),
];

WidgetStyle _padded(BuildContext context) =>
    WidgetStyle(padding: SpaceDirectional.insetAll(context.theme.space.sm));

/// A fresh set of knobs: one per constructor param, in constructor order.
FileKnobsArgs _knobs() => FileKnobsArgs(
  name: requiredPresetKnob('name', _names),
  loadingLabel: presetKnob('loadingLabel', _loadingLabels),
  details: presetKnob('details', _details),
  kind: NullableEnumArg<StratumFileKind>(null, values: StratumFileKind.values),
  kindLabel: presetKnob('kindLabel', _kindLabels),
  semanticsLabel: presetKnob('semanticsLabel', _semanticsLabels),
  style: EnumArg<StratumFileStyle>(
    StratumFileStyle.outline,
    name: 'style',
    values: StratumFileStyle.values,
  ),
  size: NullableEnumArg<WidgetSize>(
    null,
    values: const [WidgetSize.small, WidgetSize.medium, WidgetSize.large],
  ),
  customHeight: presetKnob('customHeight', fileCustomHeightPresets),
  metrics: presetKnob('metrics', fileMetricsPresets),
  customStyle: presetKnob('customStyle', _styles),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
FileKnobsArgs _fixedKnobs() => FileKnobsArgs.fixed(
  name: _names.first,
  loadingLabel: _loadingLabels.first,
  details: _details.first,
  kindLabel: _kindLabels.first,
  semanticsLabel: _semanticsLabels.first,
  customHeight: fileCustomHeightPresets.first,
  metrics: fileMetricsPresets.first,
  customStyle: _styles.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumFile _frameChild(BuildContext context, FileKnobsArgs args) =>
    const StratumFile(name: 'report.pdf');

/// The file of an Accessibility scenario.
Widget _scenarioFile(BuildContext context) =>
    const StratumFile(name: 'report.pdf');

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: (context, args) => StratumFile(
    name: args.name.valueOf(context),
    loading: args.loading,
    loadingLabel: args.loadingLabel.build(context),
    details: args.details.build(context),
    onPressed: reportCallback(context, 'onPressed'),
    kind: args.kind,
    kindLabel: args.kindLabel.build(context),
    semanticsLabel: args.semanticsLabel.build(context),
    style: args.style,
    size: args.size,
    customHeight: args.customHeight.build(context),
    metrics: args.metrics.build(context),
    customStyle: args.customStyle.build(context),
  ),
);

/// The line under the name in a Variants cell.
const _sampleDetails = '165.7 KB';

/// One file drawn in every style side by side, as the design's grid shows it
/// (48 between columns), wrapping on a narrow canvas.
Widget _inEveryStyle(String name, {StratumFileKind? kind}) => WrapLayout(
  gap: 48,
  runGap: 16,
  children: [
    for (final style in StratumFileStyle.values)
      StratumFile(
        name: name,
        details: _sampleDetails,
        kind: kind,
        style: style,
      ),
  ],
);

/// The Variants story: every format's mark in the three styles, a section
/// per format group; the glyph of every kind in the three styles; then each
/// kind's glyph at the small size, and the loading form at both sizes.
Widget _variantsGrid() => VariantsGrid(
  sections: [
    for (final MapEntry(key: group, value: extensions)
        in _extensionGroups.entries)
      VariantSection(
        title: group,
        cells: [
          for (final extension in extensions)
            VariantCell(
              caption: extension,
              child: _inEveryStyle('file_name_goes_here.$extension'),
            ),
        ],
      ),
    VariantSection(
      title: 'kind',
      cells: [
        for (final kind in StratumFileKind.values)
          VariantCell(
            caption: kind.name,
            child: _inEveryStyle('file_name_goes_here', kind: kind),
          ),
      ],
    ),
    VariantSection(
      title: 'small size',
      cells: [
        for (final kind in StratumFileKind.values)
          VariantCell(
            caption: kind.name,
            child: StratumFile(
              name: 'file_name_goes_here',
              details: _sampleDetails,
              kind: kind,
              size: WidgetSize.small,
            ),
          ),
      ],
    ),
    VariantSection(
      title: 'loading',
      cells: [
        for (final size in [WidgetSize.large, WidgetSize.small])
          VariantCell(
            caption: size.name,
            child: StratumFile(
              name: 'file_name_goes_here',
              size: size,
              loading: true,
            ),
          ),
      ],
    ),
  ],
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (_, _, _) => _variantsGrid(),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(build: _scenarioFile),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _emailScenario = 'Email: invoice attachments';
const _chatScenario = 'Chat: files shared in a group';
const _storageScenario = 'Cloud storage: project folder';

const _invoiceTitle = SampleText(
  th: 'ใบแจ้งหนี้เดือนธันวาคม',
  en: 'December invoice',
);
const _invoicePdf = SampleText(
  th: 'ใบแจ้งหนี้_ธ.ค..pdf',
  en: 'invoice_december.pdf',
);
const _invoiceSheet = SampleText(
  th: 'รายการสินค้า.xlsx',
  en: 'line_items.xlsx',
);

const _chatTitle = SampleText(
  th: 'กลุ่มทริปเชียงใหม่',
  en: 'Chiang Mai trip group',
);
const _chatPhoto = SampleText(th: 'วัดพระธาตุ.JPG', en: 'temple.JPG');
const _chatVoice = SampleText(th: 'เสียงจากร้านกาแฟ.m4a', en: 'cafe_voice.m4a');
const _chatPlan = SampleText(th: 'แผนเดินทาง', en: 'travel_plan');

const _storageTitle = SampleText(
  th: 'โฟลเดอร์โครงการร้านอาหาร',
  en: 'Restaurant project folder',
);
const _storageDoc = SampleText(th: 'สัญญาเช่า.docx', en: 'lease.docx');
const _storageBackup = SampleText(th: 'สำรองข้อมูล.zip', en: 'backup.zip');
const _storageScript = SampleText(th: 'เมนู.json', en: 'menu.json');

/// A surface the scene draws its content on.
Widget _card(BuildContext context, {required Widget child}) => ContainerLayout(
  style: WidgetStyle(
    width: 320,
    backgroundColor: context.theme.color.background.defaults.surface,
    borderRadius: BorderRadius.circular(context.theme.radius.lg),
    padding: SpaceDirectional.insetAll(context.theme.space.md),
  ),
  child: child,
);

/// A card with a title over [files], a divider between each.
Widget _fileList(
  BuildContext context, {
  required String title,
  required List<Widget> files,
}) => _card(
  context,
  child: ColumnLayout(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    gap: context.theme.space.sm,
    children: [
      Text(title),
      for (final file in files) ...[const StratumDivider(), file],
    ],
  ),
);

Widget _emailScene(BuildContext context) => _fileList(
  context,
  title: _invoiceTitle.of(context),
  files: [
    StratumFile(name: _invoicePdf.of(context)),
    StratumFile(name: _invoiceSheet.of(context)),
  ],
);

Widget _chatScene(BuildContext context) => _fileList(
  context,
  title: _chatTitle.of(context),
  files: [
    StratumFile(name: _chatPhoto.of(context)),
    StratumFile(name: _chatVoice.of(context)),
    StratumFile(name: _chatPlan.of(context), kind: StratumFileKind.docs),
  ],
);

Widget _storageScene(BuildContext context) => _fileList(
  context,
  title: _storageTitle.of(context),
  files: [
    StratumFile(name: _storageDoc.of(context)),
    StratumFile(name: _storageBackup.of(context)),
    StratumFile(name: _storageScript.of(context)),
  ],
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _emailScenario, scene: _emailScene),
    ExampleScenario(name: _chatScenario, scene: _chatScene),
    ExampleScenario(name: _storageScenario, scene: _storageScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
