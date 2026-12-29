import 'package:desktop_drop/desktop_drop.dart' show XFile;
import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/file_drop/file_drop_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/drop_zone/stratum_drop_zone_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/close_button/close_button.dart';
import 'package:flutter_stratum_ui/src/components/display/file/file.dart';
import 'package:flutter_stratum_ui/src/components/form/file_uploader/drop_zone.dart';
import 'package:flutter_stratum_ui/src/components/form/text_area/text_area.dart';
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
import 'drop_zone_knobs.dart';

part 'drop_zone.stories.g.dart';
part 'drop_zone.stories.usage.g.dart';

/// Stands in for the app's own file picker.
void openFilePicker() {}

/// Stands in for the app's own upload.
void uploadFiles(List<XFile> files) {}

/// A zone that takes a drop over itself:
@UsageExample.show()
Widget _example(BuildContext context) => StratumDropZone(
  helperText: 'PNG or JPG, up to 5 MB',
  onPressed: openFilePicker,
  onFilesDropped: uploadFiles,
);

/// A zone that also takes a drop anywhere on the page:
@UsageExample.show()
Widget _pageExample(BuildContext context) => FileDropScope(
  child: StratumDropZone(
    primary: true,
    helperText: 'PNG or JPG, up to 5 MB',
    onPressed: openFilePicker,
    onFilesDropped: uploadFiles,
  ),
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=55769-81119',
  ),
  usage: _$usage,
  dos: [
    'Name the accepted file types and the size limit in the helper text, such '
        'as "PNG or JPG, up to 5 MB".',
    'Open your own file picker from `onPressed`, so a keyboard user never '
        'needs to drag.',
    'Write the error text so it names the rule the file broke.',
  ],
  donts: [
    'Use it when the drop target and the file list belong together in one '
        'box; use a file drop zone.',
    'Expect it to check a file: it hands every dropped file to '
        '`onFilesDropped` and checks no type, size, or count.',
    'Mark more than one zone `primary` in a page scope; a page takes one.',
  ],
  accessibility: [
    'A screen reader reads the zone as a button named by its label, with the '
        'helper text as its hint, and as disabled when it is disabled.',
    'Tab reaches the zone and shows the focus ring; Enter and Space run '
        '`onPressed`.',
    'A drop announces how many files were added, in English and Thai.',
    'The error text is a live region, and the zone shows a warning mark '
        'beside the red border.',
    'A drag swaps the label for the drag label as well as coloring the '
        'border.',
  ],
);

const meta = Meta(StratumDropZone.new, argsType: DropZoneKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Drop zone',
  path: CatalogFolder.fileUploader,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

const _customLabel = SampleText(
  th: 'วางรูปของคุณที่นี่',
  en: 'Drop your photo here',
);
const _customDragLabel = SampleText(
  th: 'ปล่อยเพื่อเริ่มอัปโหลดรูป',
  en: 'Release to upload the photo',
);
const _helperText = SampleText(
  th: 'PNG, JPG, SVG ไม่เกิน 5 MB',
  en: 'PNG, JPG, SVG, max 5 MB',
);
const _errorText = SampleText(
  th: 'ไฟล์ใหญ่เกิน 5 MB',
  en: 'File is larger than 5 MB',
);

Preset<String> _sample(SampleText text) =>
    Preset(text.en, (context) => text.of(context));

final _labels = <Preset<String>>[const Preset.none(), _sample(_customLabel)];
final _dragLabels = <Preset<String>>[
  const Preset.none(),
  _sample(_customDragLabel),
];
final _helpers = <Preset<String>>[_sample(_helperText), const Preset.none()];
final _errors = <Preset<String>>[const Preset.none(), _sample(_errorText)];

const _sizes = [WidgetSize.large, WidgetSize.small];

/// The states a Developer forces; DISABLED is the `disabled` knob and
/// NEGATIVE is the error text.
const _states = [
  FullWidgetState.normal,
  FullWidgetState.hovered,
  FullWidgetState.pressed,
  FullWidgetState.dragged,
  FullWidgetState.focused,
];

/// The width of every Figma variant.
const _figmaWidth = 280.0;

/// The node id of each Figma variant, by its style, size, and state.
const _variantIds = <String, String>{
  'OUTLINE LARGE NORMAL': '55769:81118',
  'SHADED LARGE NORMAL': '55769:81291',
  'OUTLINE SMALL NORMAL': '55769:81165',
  'SHADED SMALL NORMAL': '55769:81297',
  'OUTLINE LARGE HOVERED': '55769:81117',
  'SHADED LARGE HOVERED': '55769:81303',
  'OUTLINE SMALL HOVERED': '55769:81171',
  'SHADED SMALL HOVERED': '55769:81309',
  'OUTLINE LARGE PRESSED': '55769:81114',
  'SHADED LARGE PRESSED': '55769:81315',
  'OUTLINE SMALL PRESSED': '55769:81177',
  'SHADED SMALL PRESSED': '55769:81321',
  'OUTLINE LARGE DISABLED': '55769:81116',
  'SHADED LARGE DISABLED': '55769:81327',
  'OUTLINE SMALL DISABLED': '55769:81183',
  'SHADED SMALL DISABLED': '55769:81333',
  'OUTLINE LARGE DRAGGED': '55769:81115',
  'SHADED LARGE DRAGGED': '55769:81339',
  'OUTLINE SMALL DRAGGED': '55769:81189',
  'SHADED SMALL DRAGGED': '55769:81344',
  'OUTLINE LARGE 🔴 NEGATIVE': '55769:81113',
  'SHADED LARGE 🔴 NEGATIVE': '55769:81349',
  'OUTLINE SMALL 🔴 NEGATIVE': '55769:81194',
  'SHADED SMALL 🔴 NEGATIVE': '55769:81356',
  'OUTLINE LARGE FOCUSED': '40002456:359694',
  'SHADED LARGE FOCUSED': '40002456:359702',
  'OUTLINE SMALL FOCUSED': '40002456:359710',
  'SHADED SMALL FOCUSED': '40002456:359718',
};

/// A fresh set of knobs: one per constructor param but the two callbacks,
/// then the helper knob that sets the tap callback.
DropZoneKnobsArgs _knobs() => DropZoneKnobsArgs(
  label: presetKnob('label', _labels),
  dragLabel: presetKnob('dragLabel', _dragLabels),
  helperText: presetKnob('helperText', _helpers),
  errorText: presetKnob('errorText', _errors),
  size: EnumArg<WidgetSize>(WidgetSize.large, name: 'size', values: _sizes),
  customWidth: presetKnob('customWidth', dropZoneCustomWidthPresets),
  customHeight: presetKnob('customHeight', dropZoneCustomHeightPresets),
  state: EnumArg<FullWidgetState>(
    FullWidgetState.normal,
    name: 'state',
    values: _states,
  ),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
DropZoneKnobsArgs _fixedKnobs() => DropZoneKnobsArgs.fixed(
  label: _labels.first,
  dragLabel: _dragLabels.first,
  helperText: _helpers.first,
  errorText: _errors.first,
  customWidth: dropZoneCustomWidthPresets.first,
  customHeight: dropZoneCustomHeightPresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumDropZone _frameChild(BuildContext context, DropZoneKnobsArgs args) =>
    const StratumDropZone();

void _noop() {}

/// One Figma variant: the zone at [style] and [size] in [state], drawn at the
/// variant's own width and captioned with its name and node id.
VariantCell _cell(
  BuildContext context, {
  required StratumDropZoneStyle style,
  required WidgetSize size,
  required String figmaState,
  FullWidgetState state = FullWidgetState.normal,
  bool disabled = false,
  bool negative = false,
}) {
  final styleName = style.name.toUpperCase();
  final sizeName = size.name.toUpperCase();
  final id = _variantIds['$styleName $sizeName $figmaState'];
  return VariantCell(
    caption:
        '🕶️ style=$styleName, 📐 size=$sizeName, 🚦 state=$figmaState · $id',
    child: ContainerLayout(
      style: const WidgetStyle(width: _figmaWidth),
      child: StratumDropZone(
        helperText: _helperText.of(context),
        errorText: negative ? _errorText.of(context) : null,
        style: style,
        size: size,
        state: state,
        disabled: disabled,
        onPressed: _noop,
      ),
    ),
  );
}

/// The four style and size cells of one Figma state.
VariantSection _section(
  BuildContext context,
  String figmaState, {
  FullWidgetState state = FullWidgetState.normal,
  bool disabled = false,
  bool negative = false,
}) => VariantSection(
  title: figmaState,
  cells: [
    for (final size in _sizes)
      for (final style in StratumDropZoneStyle.values)
        _cell(
          context,
          style: style,
          size: size,
          figmaState: figmaState,
          state: state,
          disabled: disabled,
          negative: negative,
        ),
  ],
);

/// Every Figma variant: each state, in the style and size steps.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    _section(context, 'NORMAL'),
    _section(context, 'HOVERED', state: FullWidgetState.hovered),
    _section(context, 'PRESSED', state: FullWidgetState.pressed),
    _section(context, 'DISABLED', disabled: true),
    _section(context, 'DRAGGED', state: FullWidgetState.dragged),
    _section(context, '🔴 NEGATIVE', negative: true),
    _section(context, 'FOCUSED', state: FullWidgetState.focused),
  ],
);

/// The drop zone at its defaults, the Accessibility scenarios' component.
Widget _zone(BuildContext context) => StratumDropZone(
  helperText: _helperText.of(context),
  onPressed: _noop,
  onFilesDropped: uploadFiles,
);

final _contrastStates = [
  AccessibilityState(
    name: const SampleText(th: 'ข้อผิดพลาด', en: 'Error'),
    cue: const SampleText(
      th: 'สัญลักษณ์ ⚠ และข้อความผิดพลาดใต้ป้าย',
      en: 'The ⚠ glyph and an error line under the label',
    ),
    build: (context) => StratumDropZone(
      helperText: _helperText.of(context),
      errorText: _errorText.of(context),
      onPressed: _noop,
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'กำลังลาก', en: 'Dragged'),
    cue: const SampleText(
      th: 'ป้ายเปลี่ยนเป็นข้อความตอนปล่อยไฟล์',
      en: 'The label swaps for the drag label',
    ),
    build: (context) => StratumDropZone(
      helperText: _helperText.of(context),
      state: FullWidgetState.dragged,
      onPressed: _noop,
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'ปิดใช้งาน', en: 'Disabled'),
    cue: const SampleText(
      th: 'กล่องจางลงและโฟกัสไม่เข้า',
      en: 'A dimmed box that takes no focus',
    ),
    build: (context) => StratumDropZone(
      helperText: _helperText.of(context),
      disabled: true,
      onPressed: _noop,
    ),
  ),
];

/// A drop is the zone's only gesture.
const _dropAlternative = GestureAlternative(
  gesture: SampleText(th: 'ลากไฟล์มาวาง', en: 'Drag files onto the zone'),
  alternative: SampleText(
    th: 'แตะ หรือกด Enter หรือ Space เพื่อเปิดตัวเลือกไฟล์',
    en: 'tap, or press Enter or Space, to open the file picker',
  ),
);

const _documentsScenario = 'Documents: attach files by a page drop';

const _pageTitle = SampleText(th: 'ใบเสนอราคา', en: 'Quote 2026-014');
const _pageLabel = SampleText(
  th: 'วางไฟล์แนบที่ใดก็ได้ในหน้านี้',
  en: 'Drop attachments anywhere on this page',
);
const _pageDragLabel = SampleText(
  th: 'ปล่อยเพื่อแนบไฟล์',
  en: 'Drop to attach',
);
const _pageHelper = SampleText(
  th: 'PDF หรือ PNG ไม่เกิน 10 MB',
  en: 'PDF or PNG, up to 10 MB',
);
const _sideTitle = SampleText(th: 'รูปสินค้า', en: 'Product photos');
const _sideLabel = SampleText(th: 'วางรูปที่นี่', en: 'Drop photos here');

/// A page scope holding one primary zone, which takes a drop anywhere on the
/// page, and one secondary zone, which takes a drop only over itself.
Widget _pageScene(BuildContext context) => FileDropScope(
  child: ColumnLayout(
    crossAxisAlignment: CrossAxisAlignment.start,
    gap: context.theme.space.md,
    style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
    children: [
      Text(_pageTitle.of(context)),
      StratumDropZone(
        primary: true,
        label: _pageLabel.of(context),
        dragLabel: _pageDragLabel.of(context),
        helperText: _pageHelper.of(context),
        onPressed: reportCallback(context, 'onPressed'),
        onFilesDropped: reportValue<List<XFile>>(context, 'onFilesDropped'),
      ),
      Text(_sideTitle.of(context)),
      StratumDropZone(
        style: StratumDropZoneStyle.shaded,
        size: WidgetSize.small,
        label: _sideLabel.of(context),
        onPressed: reportCallback(context, 'secondary onPressed'),
        onFilesDropped: reportValue<List<XFile>>(
          context,
          'secondary onFilesDropped',
        ),
      ),
    ],
  ),
);

const _photoScenario = 'Profile: upload a photo';

const _photoTitle = SampleText(th: 'รูปโปรไฟล์', en: 'Profile photo');
const _photoLabel = SampleText(
  th: 'วางรูปของคุณที่นี่',
  en: 'Drop your photo here',
);
const _photoHelper = SampleText(
  th: 'PNG หรือ JPG ไม่เกิน 5 MB',
  en: 'PNG or JPG, up to 5 MB',
);
const _photoError = SampleText(
  th: 'ใช้ได้เฉพาะไฟล์ PNG หรือ JPG',
  en: 'Only PNG or JPG files work',
);

const _ticketScenario = 'Support: attach files to a ticket';

const _ticketTitle = SampleText(th: 'แจ้งปัญหา', en: 'Report a problem');
const _ticketMessageLabel = SampleText(th: 'รายละเอียด', en: 'What happened');
const _ticketMessagePlaceholder = SampleText(
  th: 'เล่าสิ่งที่เกิดขึ้นและขั้นตอนที่ทำ',
  en: 'Tell us what happened and what you tried',
);
const _ticketLabel = SampleText(
  th: 'วางภาพหน้าจอหรือไฟล์บันทึกที่นี่',
  en: 'Drop screenshots or logs here',
);
const _ticketHelper = SampleText(
  th: 'ไฟล์ละไม่เกิน 10 MB',
  en: 'Up to 10 MB each',
);
const _removeLabel = SampleText(th: 'ลบ', en: 'Remove');
const _ticketFiles = ['checkout-error.png', 'app.log'];

const _photoExtensions = ['png', 'jpg', 'jpeg'];

/// Whether [name] ends in an extension a profile photo may have.
bool _isPhoto(String? name) =>
    _photoExtensions.contains(name?.split('.').last.toLowerCase());

/// The name of each of [files]; a file with no name reads as an empty one.
Future<List<String>> _namesOf(List<XFile> files) async => [
  for (final file in files) await file.name() ?? '',
];

/// A profile photo zone as an app wires it: a drop of a file that is not a
/// picture shows the error, and a drop of pictures clears it. It starts on the
/// error, as the zone looks right after a wrong file.
class _PhotoUpload extends StatefulWidget {
  const _PhotoUpload();

  @override
  State<_PhotoUpload> createState() => _PhotoUploadState();
}

class _PhotoUploadState extends State<_PhotoUpload> {
  bool _failed = true;

  @override
  Widget build(BuildContext context) {
    final reportDrop = reportValue<List<XFile>>(context, 'onFilesDropped');
    return StratumDropZone(
      size: WidgetSize.small,
      label: _photoLabel.of(context),
      helperText: _photoHelper.of(context),
      errorText: _failed ? _photoError.of(context) : null,
      onPressed: reportCallback(context, 'onPressed'),
      onFilesDropped: (files) async {
        reportDrop(files);
        final names = await _namesOf(files);
        if (!mounted) return;
        setState(() => _failed = !names.every(_isPhoto));
      },
    );
  }
}

/// A ticket's attachments as an app wires them: a drop adds each file to the
/// list under the zone, and the close button beside a row removes it.
class _TicketAttachments extends StatefulWidget {
  const _TicketAttachments();

  @override
  State<_TicketAttachments> createState() => _TicketAttachmentsState();
}

class _TicketAttachmentsState extends State<_TicketAttachments> {
  final _names = [..._ticketFiles];

  @override
  Widget build(BuildContext context) {
    final reportDrop = reportValue<List<XFile>>(context, 'onFilesDropped');
    return ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      gap: context.theme.space.sm,
      children: [
        StratumDropZone(
          label: _ticketLabel.of(context),
          helperText: _ticketHelper.of(context),
          onPressed: reportCallback(context, 'onPressed'),
          onFilesDropped: (files) async {
            reportDrop(files);
            final dropped = await _namesOf(files);
            if (!mounted) return;
            setState(() => _names.addAll(dropped));
          },
        ),
        for (final name in _names)
          RowLayout(
            key: ValueKey(name),
            gap: context.theme.space.sm,
            children: [
              Expanded(child: StratumFile(name: name)),
              StratumCloseButton(
                semanticLabel: '${_removeLabel.of(context)} $name',
                onPressed: () => setState(() => _names.remove(name)),
              ),
            ],
          ),
      ],
    );
  }
}

/// A profile screen with one small zone that opens the picker on a tap.
Widget _photoScene(BuildContext context) => ColumnLayout(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: context.theme.space.sm,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [Text(_photoTitle.of(context)), const _PhotoUpload()],
);

/// A support form with a text area, then a large zone and its file rows.
Widget _ticketScene(BuildContext context) => ColumnLayout(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.stretch,
  gap: context.theme.space.md,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    Text(_ticketTitle.of(context)),
    StratumTextArea(
      label: _ticketMessageLabel.of(context),
      placeholder: _ticketMessagePlaceholder.of(context),
    ),
    const _TicketAttachments(),
  ],
);

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: (context, args) => StratumDropZone(
    label: args.label.build(context),
    dragLabel: args.dragLabel.build(context),
    showIcon: args.showIcon,
    helperText: args.helperText.build(context),
    errorText: args.errorText.build(context),
    primary: args.primary,
    style: args.style,
    size: args.size,
    customWidth: args.customWidth.build(context),
    customHeight: args.customHeight.build(context),
    state: args.state,
    disabled: args.disabled,
    onPressed: args.pressable ? reportCallback(context, 'onPressed') : null,
    onFilesDropped: args.pressable
        ? reportValue<List<XFile>>(context, 'onFilesDropped')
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
    build: _zone,
    states: _contrastStates,
    gestureAlternatives: const [_dropAlternative],
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(
      name: _documentsScenario,
      scene: _pageScene,
      needsWholeStage: true,
    ),
    ExampleScenario(name: _photoScenario, scene: _photoScene),
    ExampleScenario(name: _ticketScenario, scene: _ticketScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
