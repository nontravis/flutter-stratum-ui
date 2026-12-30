import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/select_tooltip/stratum_select_tooltip_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/form/text_area/text_area.dart';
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
import 'select_tooltip_editor_knobs.dart';
import 'text_area_knobs.dart';

part 'text_area.stories.g.dart';
part 'text_area.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => const StratumTextArea(
  label: 'Message',
  placeholder: 'Your message',
  helperText: 'Share what you have tried',
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=914-2613',
  ),
  usage: _$usage,
  dos: [
    'Write the label as a sentence-case noun phrase and keep it visible; a '
        'placeholder disappears once the user types.',
    'Write the error text so it names the broken rule, not "Invalid input".',
    'Turn resizing off where the height must stay put, such as a row in a '
        'list.',
  ],
  donts: [
    'Use it when one short line is enough; use a single-line text field.',
    'Use it when the text needs formatting; use a rich text editor.',
    'Rely on the corner drag to read long text; the text scrolls inside the '
        'box.',
  ],
  accessibility: [
    'A screen reader reads a multiline text field with its label and text; '
        'the helper text or status message is its hint.',
    'Tab reaches the field and shows the focus ring; Tab again leaves it, and '
        'Enter inserts a line break, never submits.',
    'No key resizes the box; the text stays reachable by scrolling, and a '
        'Developer can turn resizing off.',
    'The resize corner has a hit box of at least 24 x 24 px around its 8 px '
        'glyph, hidden from a screen reader.',
    'A status message is announced when it appears and carries a glyph, so '
        'color is never the only cue.',
  ],
);

const meta = Meta(StratumTextArea.new, argsType: TextAreaKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Text area',
  path: CatalogSection.form.label,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

const _labelText = SampleText(th: 'ข้อความ', en: 'Message');
const _placeholderText = SampleText(
  th: 'พิมพ์ข้อความของคุณ',
  en: 'Your message',
);
const _helperText = SampleText(
  th: 'บอกสิ่งที่คุณลองทำไปแล้ว',
  en: 'Share what you have tried',
);
const _errorText = SampleText(
  th: 'เขียนอย่างน้อย 20 ตัวอักษร',
  en: 'Write at least 20 characters',
);
const _warningText = SampleText(
  th: 'ข้อความนี้เป็นสาธารณะ',
  en: 'This message is public',
);
const _successText = SampleText(
  th: 'ได้รับข้อความแล้ว',
  en: 'We got your message',
);
const _longText = SampleText(
  th:
      'บรรทัดที่ 1\nบรรทัดที่ 2\nบรรทัดที่ 3\nบรรทัดที่ 4\nบรรทัดที่ 5\n'
      'บรรทัดที่ 6\nบรรทัดที่ 7\nบรรทัดที่ 8',
  en: 'Line 1\nLine 2\nLine 3\nLine 4\nLine 5\nLine 6\nLine 7\nLine 8',
);

Preset<String> _sample(SampleText text) =>
    Preset(text.en, (context) => text.of(context));

final _placeholders = <Preset<String>>[
  _sample(_placeholderText),
  const Preset.none(),
];
final _labels = <Preset<String>>[_sample(_labelText), const Preset.none()];
final _helpers = <Preset<String>>[const Preset.none(), _sample(_helperText)];
final _errors = <Preset<String>>[const Preset.none(), _sample(_errorText)];
final _warnings = <Preset<String>>[const Preset.none(), _sample(_warningText)];
final _successes = <Preset<String>>[const Preset.none(), _sample(_successText)];

/// A text area holding [text] from the start, its controller kept in its
/// state.
class _AreaDemo extends StatefulWidget {
  const _AreaDemo({
    this.text = '',
    this.style = StratumFieldStyle.outline,
    this.isResizable = true,
    this.disabled = false,
    this.helper = false,
    this.error,
    this.warning,
    this.success,
    this.customWidth,
    this.customHeight,
    this.minLines,
    this.maxLines,
  });

  final int? minLines;
  final int? maxLines;
  final String text;
  final StratumFieldStyle style;
  final bool isResizable;
  final bool disabled;
  final bool helper;
  final SampleText? error;
  final SampleText? warning;
  final SampleText? success;
  final double? customWidth;
  final double? customHeight;

  @override
  State<_AreaDemo> createState() => _AreaDemoState();
}

class _AreaDemoState extends State<_AreaDemo> {
  late final _controller = TextEditingController(text: widget.text);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => StratumTextArea(
    controller: _controller,
    label: _labelText.of(context),
    placeholder: _placeholderText.of(context),
    helperText: widget.helper ? _helperText.of(context) : null,
    errorText: widget.error?.of(context),
    warningText: widget.warning?.of(context),
    successText: widget.success?.of(context),
    style: widget.style,
    isResizable: widget.isResizable,
    disabled: widget.disabled,
    customWidth: widget.customWidth,
    customHeight: widget.customHeight,
    minLines: widget.minLines,
    maxLines: widget.maxLines,
  );
}

/// A fresh set of knobs: one per constructor param but the controller, the
/// focus node, and the change callback.
TextAreaKnobsArgs _knobs() => TextAreaKnobsArgs(
  placeholder: presetKnob('placeholder', _placeholders),
  label: presetKnob('label', _labels),
  helperText: presetKnob('helperText', _helpers),
  errorText: presetKnob('errorText', _errors),
  warningText: presetKnob('warningText', _warnings),
  successText: presetKnob('successText', _successes),
  selectionActionsBuilder: presetKnob(
    'selectionActionsBuilder',
    selectionActionsBuilderPresets,
  ),
  contextMenuBuilder: presetKnob(
    'contextMenuBuilder',
    contextMenuBuilderPresets,
  ),
  customWidth: presetKnob('customWidth', textAreaCustomWidthPresets),
  customHeight: presetKnob('customHeight', textAreaCustomHeightPresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
TextAreaKnobsArgs _fixedKnobs() => TextAreaKnobsArgs.fixed(
  placeholder: _placeholders.first,
  label: _labels.first,
  helperText: _helpers.first,
  errorText: _errors.first,
  warningText: _warnings.first,
  successText: _successes.first,
  selectionActionsBuilder: selectionActionsBuilderPresets.first,
  contextMenuBuilder: contextMenuBuilderPresets.first,
  customWidth: textAreaCustomWidthPresets.first,
  customHeight: textAreaCustomHeightPresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumTextArea _frameChild(BuildContext context, TextAreaKnobsArgs args) =>
    const StratumTextArea();

/// The text area at its defaults, the Accessibility scenarios' component.
Widget _area(BuildContext context) => const _AreaDemo(helper: true);

final _contrastStates = [
  AccessibilityState(
    name: const SampleText(th: 'ข้อผิดพลาด', en: 'Error'),
    cue: const SampleText(
      th: 'สัญลักษณ์ ⚠ และข้อความใต้ช่อง',
      en: 'The ⚠ glyph and a message under the box',
    ),
    build: (context) => const _AreaDemo(error: _errorText),
  ),
  AccessibilityState(
    name: const SampleText(th: 'คำเตือน', en: 'Warning'),
    cue: const SampleText(
      th: 'สัญลักษณ์ ⚠ และข้อความใต้ช่อง',
      en: 'The ⚠ glyph and a message under the box',
    ),
    build: (context) => const _AreaDemo(warning: _warningText),
  ),
  AccessibilityState(
    name: const SampleText(th: 'สำเร็จ', en: 'Success'),
    cue: const SampleText(
      th: 'สัญลักษณ์ ✓ และข้อความใต้ช่อง',
      en: 'The ✓ glyph and a message under the box',
    ),
    build: (context) => const _AreaDemo(success: _successText),
  ),
  AccessibilityState(
    name: const SampleText(th: 'ปิดใช้งาน', en: 'Disabled'),
    cue: const SampleText(
      th: 'ช่องจางลงและโฟกัสไม่เข้า',
      en: 'A dimmed box that takes no focus',
    ),
    build: (context) => const _AreaDemo(disabled: true),
  ),
];

/// The corner's only gesture is the drag.
const _dragAlternative = GestureAlternative(
  gesture: SampleText(th: 'ลากมุมเพื่อขยายกล่อง', en: 'Drag the corner'),
  alternative: SampleText(
    th: 'ไม่มีปุ่มลัดปรับขนาด: ข้อความเลื่อนอ่านได้ในกล่อง',
    en: 'no key resizes; the text scrolls in the box',
  ),
);

/// Both styles in every state, an overflowing text, and a fixed box.
Widget _variantsGrid() => VariantsGrid(
  sections: [
    for (final style in StratumFieldStyle.values)
      VariantSection(
        title: style.name,
        cells: [
          VariantCell(
            caption: 'empty',
            child: _AreaDemo(style: style, helper: true),
          ),
          VariantCell(
            caption: 'hover and focus follow the pointer and Tab',
            child: _AreaDemo(style: style, text: _longText.en),
          ),
          VariantCell(
            caption: 'error',
            child: _AreaDemo(style: style, error: _errorText),
          ),
          VariantCell(
            caption: 'warning',
            child: _AreaDemo(style: style, warning: _warningText),
          ),
          VariantCell(
            caption: 'success',
            child: _AreaDemo(style: style, success: _successText),
          ),
          VariantCell(
            caption: 'disabled',
            child: _AreaDemo(style: style, disabled: true),
          ),
        ],
      ),
    VariantSection(
      title: 'size',
      cells: [
        const VariantCell(
          caption: 'resizing off',
          child: _AreaDemo(isResizable: false),
        ),
        const VariantCell(
          caption: 'height 200',
          child: _AreaDemo(customHeight: 200),
        ),
        const VariantCell(
          caption: 'width 200',
          child: _AreaDemo(customWidth: 200),
        ),
        VariantCell(
          caption: 'grows with its text, 2 to 6 lines',
          child: _AreaDemo(text: _longText.en, minLines: 2, maxLines: 6),
        ),
      ],
    ),
  ],
);

const _chatScenario = 'Chat: writing a reply';
const _deliveryScenario = 'Food delivery: a note for the rider';
const _bankScenario = 'Banking: disputing a charge';

const _chatTitle = SampleText(th: 'คุณมะลิ', en: 'Mali Chaiyo');
const _chatLine = SampleText(
  th: 'พรุ่งนี้ส่งของที่ออฟฟิศได้ไหมคะ',
  en: 'Can you deliver to the office tomorrow?',
);
const _chatReply = SampleText(th: 'ตอบกลับ', en: 'Reply');
const _chatReplyHint = SampleText(
  th: 'พิมพ์ข้อความตอบกลับ',
  en: 'Write your reply',
);
const _deliveryTitle = SampleText(
  th: 'ร้านข้าวมันไก่ป้าแดง',
  en: 'Pa Daeng Chicken Rice',
);
const _deliveryItem = SampleText(
  th: 'ข้าวมันไก่ต้ม 2 ชุด ฿120',
  en: '2 boiled chicken rice sets ฿120',
);
const _deliveryNote = SampleText(
  th: 'โน้ตถึงไรเดอร์',
  en: 'Note for the rider',
);
const _deliveryNoteHint = SampleText(
  th: 'รหัสประตู ชั้น หรือจุดสังเกต',
  en: 'Gate code, floor, or a landmark',
);
const _bankTitle = SampleText(
  th: 'โต้แย้งรายการ ฿1,480.50',
  en: 'Dispute a ฿1,480.50 charge',
);
const _bankLine = SampleText(
  th: 'ร้านค้าออนไลน์ 12 ธ.ค.',
  en: 'Online shop, 12 Dec',
);
const _bankReason = SampleText(th: 'เหตุผล', en: 'Reason');
const _bankReasonHint = SampleText(
  th: 'เกิดอะไรขึ้นกับรายการนี้',
  en: 'What went wrong with this charge',
);
const _bankError = SampleText(
  th: 'อธิบายรายการให้ยาวอย่างน้อย 20 ตัวอักษร',
  en: 'Describe the charge in at least 20 characters',
);

/// A scene: [title], a line of [context], then [area] under it.
Widget _scene(
  BuildContext context, {
  required SampleText title,
  required SampleText line,
  required Widget area,
}) => ColumnLayout(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: context.theme.space.sm,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [Text(title.of(context)), Text(line.of(context)), area],
);

/// The text area a scenario draws: its own label and placeholder, in [style].
class _SceneArea extends StatelessWidget {
  const _SceneArea({
    required this.label,
    required this.placeholder,
    this.style = StratumFieldStyle.outline,
    this.error,
    this.isResizable = true,
  });

  final SampleText label;
  final SampleText placeholder;
  final StratumFieldStyle style;
  final SampleText? error;
  final bool isResizable;

  @override
  Widget build(BuildContext context) => StratumTextArea(
    label: label.of(context),
    placeholder: placeholder.of(context),
    errorText: error?.of(context),
    style: style,
    isResizable: isResizable,
  );
}

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: (context, args) => StratumTextArea(
    placeholder: args.placeholder.build(context),
    label: args.label.build(context),
    helperText: args.helperText.build(context),
    errorText: args.errorText.build(context),
    warningText: args.warningText.build(context),
    successText: args.successText.build(context),
    selectionActionsBuilder: args.selectionActionsBuilder.build(context),
    contextMenuBuilder: args.contextMenuBuilder.build(context),
    semanticLabel: args.semanticLabel,
    minLines: args.minLines,
    maxLines: args.maxLines,
    readOnly: args.readOnly,
    style: args.style,
    isResizable: args.isResizable,
    disabled: args.disabled,
    customWidth: args.customWidth.build(context),
    customHeight: args.customHeight.build(context),
    onChanged: reportValue(context, 'onChanged'),
  ),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (_, _, _) => _variantsGrid(),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _area,
    states: _contrastStates,
    gestureAlternatives: const [_dragAlternative],
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(
      name: _chatScenario,
      scene: (context) => _scene(
        context,
        title: _chatTitle,
        line: _chatLine,
        area: const _SceneArea(
          label: _chatReply,
          placeholder: _chatReplyHint,
          isResizable: false,
        ),
      ),
    ),
    ExampleScenario(
      name: _deliveryScenario,
      scene: (context) => _scene(
        context,
        title: _deliveryTitle,
        line: _deliveryItem,
        area: const _SceneArea(
          label: _deliveryNote,
          placeholder: _deliveryNoteHint,
          style: StratumFieldStyle.shaded,
        ),
      ),
    ),
    ExampleScenario(
      name: _bankScenario,
      scene: (context) => _scene(
        context,
        title: _bankTitle,
        line: _bankLine,
        area: const _SceneArea(
          label: _bankReason,
          placeholder: _bankReasonHint,
          error: _bankError,
        ),
      ),
    ),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
