import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/file/stratum_file_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/space_directional.dart';
import 'package:flutter_stratum_ui/src/components/display/file/file_icon.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../kit/accessibility_scenarios.dart';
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
import 'file_icon_knobs.dart';

part 'file_icon.stories.g.dart';
part 'file_icon.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) =>
    const StratumFileIcon(file: 'budget.xlsx');

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=3005-3199',
  ),
  usage: _$usage,
  dos: [
    'Pass a whole file name or a bare extension such as `pdf`; the mark '
        'follows the extension, whatever its case.',
    'Give `semanticsLabel` when the icon stands alone, so a screen reader '
        'names the file type.',
    'Set `loading` while the file list arrives, so the row keeps its place.',
  ],
  donts: [
    'Pass `semanticsLabel` when the file name sits beside the icon; the '
        'name is read twice.',
    'Rely on the mark color alone to tell formats apart; the label says '
        'which format it is.',
  ],
  accessibility: [
    'The icon is decorative by default and a screen reader skips it.',
    '`semanticsLabel` reads as an image name when the icon stands alone.',
    'The icon takes no focus and no tap.',
    'The loading shimmer stops while reduced motion is on.',
    'The tile keeps its 40 px height and widens at 200% text scale.',
  ],
);

const meta = Meta(StratumFileIcon.new, argsType: FileIconKnobs.new);

final componentMeta = ComponentMeta(
  name: 'File Icon',
  path: CatalogFolder.file,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The extension of every format that has a mark of its own.
const _extensions = [
  'jpg', 'png', 'webp', 'tiff', 'heic', 'svg', 'eps', //
  'avi', 'mp4', 'mov', 'mkv', //
  'mp3', 'wav', 'm4a', 'aiff', //
  'pdf', 'docx', 'pptx', 'txt', //
  'xlsx', 'csv', //
  'html', 'css', 'js', 'json', //
  'rar', 'zip',
];

const _pdfLabel = SampleText(th: 'ไฟล์ PDF', en: 'PDF file');

final _files = <RequiredPreset<String>>[
  const RequiredPreset('File name', _fileName),
  const RequiredPreset('Bare extension', _bareExtension),
  const RequiredPreset('Upper case extension', _upperName),
  const RequiredPreset('No extension', _plainName),
  const RequiredPreset('Unknown extension', _unknownName),
];

String _fileName(BuildContext context) => 'Q3 report.pdf';

String _bareExtension(BuildContext context) => 'pdf';

String _upperName(BuildContext context) => 'PHOTO.JPG';

String _plainName(BuildContext context) => 'notes';

String _unknownName(BuildContext context) => 'notes.xyz';

final _labels = <Preset<String>>[
  const Preset.none(),
  Preset('PDF file', (context) => _pdfLabel.of(context)),
];

final _styles = <Preset<WidgetStyle>>[
  const Preset.none(),
  const Preset('Padded', _padded),
];

WidgetStyle _padded(BuildContext context) =>
    WidgetStyle(padding: SpaceDirectional.insetAll(context.theme.space.sm));

/// A fresh set of knobs: one per constructor param, in constructor order.
FileIconKnobsArgs _knobs() => FileIconKnobsArgs(
  file: requiredPresetKnob('file', _files),
  style: EnumArg<StratumFileStyle>(
    StratumFileStyle.outline,
    name: 'style',
    values: _iconStyles,
  ),
  semanticsLabel: presetKnob('semanticsLabel', _labels),
  customStyle: presetKnob('customStyle', _styles),
);

/// The styles an icon draws; the accent style is the file row's alone.
const _iconStyles = [StratumFileStyle.outline, StratumFileStyle.shaded];

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
FileIconKnobsArgs _fixedKnobs() => FileIconKnobsArgs.fixed(
  file: _files.first,
  semanticsLabel: _labels.first,
  customStyle: _styles.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumFileIcon _frameChild(BuildContext context, FileIconKnobsArgs args) =>
    const StratumFileIcon(file: 'report.pdf');

/// The icon of an Accessibility scenario, named for a screen reader.
Widget _scenarioIcon(BuildContext context) =>
    StratumFileIcon(file: 'report.pdf', semanticsLabel: _pdfLabel.of(context));

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: (context, args) => StratumFileIcon(
    file: args.file.valueOf(context),
    style: args.style,
    loading: args.loading,
    semanticsLabel: args.semanticsLabel.build(context),
    customStyle: args.customStyle.build(context),
  ),
);

/// The Variants story: every format's mark in each style, the blank page,
/// and the loading form.
Widget _variantsGrid() => VariantsGrid(
  sections: [
    for (final style in _iconStyles)
      VariantSection(
        title: style.name,
        cells: [
          for (final extension in _extensions)
            VariantCell(
              caption: extension,
              child: StratumFileIcon(file: extension, style: style),
            ),
        ],
      ),
    const VariantSection(
      title: 'other',
      cells: [
        VariantCell(
          caption: 'unknown extension',
          child: StratumFileIcon(file: 'notes'),
        ),
        VariantCell(
          caption: 'loading',
          child: StratumFileIcon(file: 'pdf', loading: true),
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
  scenarios: accessibilityScenarios(build: _scenarioIcon),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _pickerScenario = 'File picker: choose a document';
const _tableScenario = 'Table: files in a folder';
const _uploadScenario = 'Uploads: files still arriving';

const _pickerTitle = SampleText(th: 'เลือกเอกสาร', en: 'Choose a document');
const _tableTitle = SampleText(th: 'ไฟล์ในโฟลเดอร์', en: 'Files in the folder');
const _uploadTitle = SampleText(th: 'กำลังอัปโหลด', en: 'Uploading');

const _contract = SampleText(th: 'สัญญาเช่า.docx', en: 'lease.docx');
const _slides = SampleText(th: 'สไลด์นำเสนอ.pptx', en: 'pitch_slides.pptx');
const _photo = SampleText(th: 'รูปหน้าร้าน.png', en: 'storefront.png');
const _sheet = SampleText(th: 'ยอดขาย.csv', en: 'sales.csv');
const _backup = SampleText(th: 'สำรองข้อมูล.zip', en: 'backup.zip');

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

/// A row with [icon] beside [name].
Widget _fileRow(BuildContext context, Widget icon, String name) => RowLayout(
  crossAxisAlignment: CrossAxisAlignment.center,
  gap: context.theme.space.sm,
  children: [
    icon,
    Flexible(child: Text(name)),
  ],
);

/// A card with a title over [rows].
Widget _fileList(
  BuildContext context, {
  required String title,
  required List<Widget> rows,
}) => _card(
  context,
  child: ColumnLayout(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    gap: context.theme.space.sm,
    children: [Text(title), ...rows],
  ),
);

Widget _pickerScene(BuildContext context) => _fileList(
  context,
  title: _pickerTitle.of(context),
  rows: [
    _fileRow(
      context,
      StratumFileIcon(file: _contract.of(context)),
      _contract.of(context),
    ),
    _fileRow(
      context,
      StratumFileIcon(file: _slides.of(context)),
      _slides.of(context),
    ),
  ],
);

Widget _tableScene(BuildContext context) => _fileList(
  context,
  title: _tableTitle.of(context),
  rows: [
    _fileRow(
      context,
      StratumFileIcon(file: _photo.of(context), style: StratumFileStyle.shaded),
      _photo.of(context),
    ),
    _fileRow(
      context,
      StratumFileIcon(file: _sheet.of(context), style: StratumFileStyle.shaded),
      _sheet.of(context),
    ),
    _fileRow(
      context,
      StratumFileIcon(
        file: _backup.of(context),
        style: StratumFileStyle.shaded,
      ),
      _backup.of(context),
    ),
  ],
);

Widget _uploadScene(BuildContext context) => _fileList(
  context,
  title: _uploadTitle.of(context),
  rows: [
    _fileRow(
      context,
      StratumFileIcon(file: _sheet.of(context)),
      _sheet.of(context),
    ),
    _fileRow(
      context,
      const StratumFileIcon(file: 'pdf', loading: true),
      _slides.of(context),
    ),
  ],
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _pickerScenario, scene: _pickerScene),
    ExampleScenario(name: _tableScenario, scene: _tableScene),
    ExampleScenario(name: _uploadScenario, scene: _uploadScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
