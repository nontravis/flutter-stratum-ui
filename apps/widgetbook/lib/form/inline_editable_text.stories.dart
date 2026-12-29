import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/select_tooltip/stratum_select_tooltip_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/form/editable_text/inline_editable_text.dart';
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
import 'inline_editable_text_knobs.dart';
import 'select_tooltip_editor_knobs.dart';

part 'inline_editable_text.stories.g.dart';
part 'inline_editable_text.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumInlineEditableText(
  text: 'Roadmap',
  semanticLabel: 'Board name',
  onSubmitted: (text) {},
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=915-13155',
  ),
  usage: _$usage,
  dos: [
    'Pass semanticLabel, the name of what the text edits, such as "Board '
        'name": the field draws no label, so a screen reader reads this one.',
    'Hold the text in your state and pass back the text onSubmitted gives: '
        'the field shows the text you pass, never its own draft.',
    'Name the placeholder by the expected value, such as "Team name", not '
        '"Enter team name".',
  ],
  donts: [
    'Use it when the value is one field in a form filled with others; use a '
        'text input.',
    'Use it when the value needs several lines to edit; use the text area.',
    'Use it when the edit needs explicit save and cancel buttons.',
  ],
  accessibility: [
    'A screen reader reads the label, the text, and a hint that the text can '
        'be edited.',
    'Tab reaches the text and Enter starts editing; Enter or moving focus '
        'away commits, and Esc cancels and restores the text.',
    'Esc stops at the field, so an enclosing dialog or sheet stays open.',
    'The box grows with the text scale and the text wraps, so nothing '
        'clips.',
    'A status message is announced when it appears and carries a glyph, so '
        'color is never the only cue.',
  ],
);

const meta = Meta(
  StratumInlineEditableText.new,
  argsType: InlineEditableTextKnobs.new,
);

final componentMeta = ComponentMeta(
  name: 'Inline editable text',
  path: CatalogSection.form.label,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

const _nameText = SampleText(th: 'แผนงานปลายปี', en: 'Year-end roadmap');
const _longNameText = SampleText(
  th: 'แผนงานปลายปีของทีมผลิตภัณฑ์ที่ต้องส่งมอบให้ครบทุกโครงการ',
  en: 'Year-end roadmap of the product team, every project to ship',
);
const _labelText = SampleText(th: 'ชื่อบอร์ด', en: 'Board name');
const _placeholderText = SampleText(th: 'ชื่อทีม', en: 'Team name');
const _errorText = SampleText(
  th: 'ชื่อนี้ถูกใช้แล้ว',
  en: 'This name is taken',
);
const _warningText = SampleText(
  th: 'ชื่อยาวเกินไปสำหรับรายการ',
  en: 'This name is long for a list',
);
const _successText = SampleText(th: 'ชื่อนี้ใช้ได้', en: 'This name is free');

Preset<String> _sample(SampleText text) =>
    Preset(text.en, (context) => text.of(context));

RequiredPreset<String> _required(SampleText text) =>
    RequiredPreset(text.en, (context) => text.of(context));

final _texts = <RequiredPreset<String>>[
  _required(_nameText),
  _required(_longNameText),
  RequiredPreset('Empty', (context) => ''),
];
final _placeholders = <Preset<String>>[
  _sample(_placeholderText),
  const Preset.none(),
];
final _labels = <RequiredPreset<String>>[_required(_labelText)];
final _errors = <Preset<String>>[const Preset.none(), _sample(_errorText)];
final _warnings = <Preset<String>>[const Preset.none(), _sample(_warningText)];
final _successes = <Preset<String>>[const Preset.none(), _sample(_successText)];

/// Keeps the text a field shows, as an app does, and hands it to [builder];
/// a changed [initial] replaces the text.
class _Held extends StatefulWidget {
  const _Held({required this.initial, required this.builder});

  final String initial;
  final Widget Function(
    BuildContext context,
    String text,
    ValueChanged<String> onSubmitted,
  )
  builder;

  @override
  State<_Held> createState() => _HeldState();
}

class _HeldState extends State<_Held> {
  late String _text = widget.initial;

  @override
  void didUpdateWidget(_Held oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initial != oldWidget.initial) _text = widget.initial;
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, _text, (next) => setState(() => _text = next));
}

/// Moves the keyboard focus onto the first focusable in [child] once it is
/// built, as a Tab press does, so a field in it shows its focused look.
///
/// Only one widget holds the focus at a time: the field the user last
/// focused or tapped is the one that shows it.
class _Focused extends StatefulWidget {
  const _Focused({required this.child});

  final Widget child;

  @override
  State<_Focused> createState() => _FocusedState();
}

class _FocusedState extends State<_Focused> {
  final _anchor = FocusNode(
    debugLabel: 'Focused field',
    canRequestFocus: false,
    skipTraversal: true,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _anchor.traversalDescendants.firstOrNull?.requestFocus();
    });
  }

  @override
  void dispose() {
    _anchor.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      Focus(focusNode: _anchor, child: widget.child);
}

/// A field that starts with [text], named [label].
Widget _named({
  SampleText text = _nameText,
  SampleText label = _labelText,
  SampleText? placeholder,
  StratumFieldStyle style = StratumFieldStyle.outline,
  bool disabled = false,
  SampleText? error,
  SampleText? warning,
  SampleText? success,
  double? customWidth,
  double? customHeight,
}) => _Held(
  initial: text.en,
  builder: (context, current, onSubmitted) => StratumInlineEditableText(
    text: current == text.en ? text.of(context) : current,
    onSubmitted: onSubmitted,
    placeholder: placeholder?.of(context),
    semanticLabel: label.of(context),
    errorText: error?.of(context),
    warningText: warning?.of(context),
    successText: success?.of(context),
    style: style,
    disabled: disabled,
    customWidth: customWidth,
    customHeight: customHeight,
  ),
);

/// A fresh set of knobs: one per constructor param but the submit callback.
InlineEditableTextKnobsArgs _knobs() => InlineEditableTextKnobsArgs(
  text: requiredPresetKnob('text', _texts),
  placeholder: presetKnob('placeholder', _placeholders),
  semanticLabel: requiredPresetKnob('semanticLabel', _labels),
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
  customWidth: presetKnob('customWidth', inlineEditableTextCustomWidthPresets),
  customHeight: presetKnob(
    'customHeight',
    inlineEditableTextCustomHeightPresets,
  ),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
InlineEditableTextKnobsArgs _fixedKnobs() => InlineEditableTextKnobsArgs.fixed(
  text: _texts.first,
  placeholder: _placeholders.first,
  semanticLabel: _labels.first,
  errorText: _errors.first,
  warningText: _warnings.first,
  successText: _successes.first,
  selectionActionsBuilder: selectionActionsBuilderPresets.first,
  contextMenuBuilder: contextMenuBuilderPresets.first,
  customWidth: inlineEditableTextCustomWidthPresets.first,
  customHeight: inlineEditableTextCustomHeightPresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumInlineEditableText _frameChild(
  BuildContext context,
  InlineEditableTextKnobsArgs args,
) => const StratumInlineEditableText(text: '', semanticLabel: 'Board name');

/// The field at its defaults, the Accessibility scenarios' component.
Widget _field(BuildContext context) => SizedBox(width: 240, child: _named());

final _contrastStates = [
  AccessibilityState(
    name: const SampleText(th: 'ข้อผิดพลาด', en: 'Error'),
    cue: const SampleText(
      th: 'สัญลักษณ์ ⚠ และข้อความใต้ช่อง',
      en: 'The ⚠ glyph and a message under the text',
    ),
    build: (context) => SizedBox(width: 240, child: _named(error: _errorText)),
  ),
  AccessibilityState(
    name: const SampleText(th: 'คำเตือน', en: 'Warning'),
    cue: const SampleText(
      th: 'สัญลักษณ์ ⚠ และข้อความใต้ช่อง',
      en: 'The ⚠ glyph and a message under the text',
    ),
    build: (context) =>
        SizedBox(width: 240, child: _named(warning: _warningText)),
  ),
  AccessibilityState(
    name: const SampleText(th: 'สำเร็จ', en: 'Success'),
    cue: const SampleText(
      th: 'สัญลักษณ์ ✓ และข้อความใต้ช่อง',
      en: 'The ✓ glyph and a message under the text',
    ),
    build: (context) =>
        SizedBox(width: 240, child: _named(success: _successText)),
  ),
  AccessibilityState(
    name: const SampleText(th: 'ปิดใช้งาน', en: 'Disabled'),
    cue: const SampleText(
      th: 'ข้อความจางลงและโฟกัสไม่เข้า',
      en: 'Dimmed text that takes no focus',
    ),
    build: (context) => SizedBox(width: 240, child: _named(disabled: true)),
  ),
];

/// The text starts editing on a double click, a double tap, or a long press,
/// which trace no path; Tab and Enter reach the same edit.
const _tapAlternative = GestureAlternative(
  gesture: SampleText(
    th: 'ดับเบิลคลิก ดับเบิลแตะ หรือกดค้างที่ข้อความ',
    en: 'Double click, double tap, or long press the text',
  ),
  alternative: SampleText(
    th: 'กด Tab ไปที่ข้อความ แล้วกด Enter',
    en: 'Tab to the text, then press Enter',
  ),
);

/// Both styles in every state, an empty text, and a wrapped text.
Widget _variantsGrid() => VariantsGrid(
  sections: [
    for (final style in StratumFieldStyle.values)
      VariantSection(
        title: style.name,
        cells: [
          VariantCell(
            caption: 'view at rest; hover follows the pointer',
            child: SizedBox(
              key: ValueKey('rest-${style.name}'),
              width: 240,
              child: _named(style: style),
            ),
          ),
          VariantCell(
            caption:
                'view focused: the ring alone (Tab to it; one field at a time)',
            child: SizedBox(
              key: ValueKey('focused-${style.name}'),
              width: 240,
              child: style == StratumFieldStyle.outline
                  ? _Focused(child: _named(style: style))
                  : _named(style: style),
            ),
          ),
          VariantCell(
            caption: 'editing: border, fill, and caret (double click the text)',
            child: SizedBox(
              key: ValueKey('editing-${style.name}'),
              width: 240,
              child: _named(style: style),
            ),
          ),
          VariantCell(
            caption: 'empty, with a placeholder',
            child: SizedBox(
              width: 240,
              child: _Held(
                initial: '',
                builder: (context, text, onSubmitted) =>
                    StratumInlineEditableText(
                      text: text,
                      onSubmitted: onSubmitted,
                      placeholder: _placeholderText.of(context),
                      semanticLabel: _labelText.of(context),
                      style: style,
                    ),
              ),
            ),
          ),
          VariantCell(
            caption: 'error',
            child: SizedBox(
              width: 240,
              child: _named(style: style, error: _errorText),
            ),
          ),
          VariantCell(
            caption: 'warning',
            child: SizedBox(
              width: 240,
              child: _named(style: style, warning: _warningText),
            ),
          ),
          VariantCell(
            caption: 'success',
            child: SizedBox(
              width: 240,
              child: _named(style: style, success: _successText),
            ),
          ),
          VariantCell(
            caption: 'disabled',
            child: SizedBox(
              width: 240,
              child: _named(style: style, disabled: true),
            ),
          ),
        ],
      ),
    VariantSection(
      title: 'size',
      cells: [
        VariantCell(
          caption: 'a long text wraps in the view',
          child: _named(text: _longNameText, customWidth: 200),
        ),
        VariantCell(caption: 'width 160', child: _named(customWidth: 160)),
        VariantCell(
          caption: 'height 56',
          child: SizedBox(width: 240, child: _named(customHeight: 56)),
        ),
      ],
    ),
  ],
);

const _boardScenario = 'Project management: renaming a board';
const _chatScenario = 'Chat: naming a group';
const _shopScenario = 'E-commerce: renaming a wish list';

const _boardLine = SampleText(
  th: 'ดับเบิลคลิกชื่อบอร์ดเพื่อเปลี่ยนชื่อ แล้วกด Enter',
  en: 'Double click the board name to rename it, then press Enter',
);
const _boardName = SampleText(th: 'แผนงานไตรมาส 4', en: 'Q4 roadmap');
const _chatLine = SampleText(
  th: 'สมาชิก 6 คน · สร้างเมื่อ 12 ธ.ค.',
  en: '6 members · created 12 Dec',
);
const _chatLabel = SampleText(th: 'ชื่อกลุ่ม', en: 'Group name');
const _chatName = SampleText(th: 'ทริปเชียงใหม่', en: 'Chiang Mai trip');
const _shopLine = SampleText(
  th: 'สินค้า 8 ชิ้น · รวม ฿3,240',
  en: '8 items · ฿3,240 in total',
);
const _shopLabel = SampleText(th: 'ชื่อรายการโปรด', en: 'Wish list name');
const _shopName = SampleText(th: 'ของใช้ในห้องครัว', en: 'Kitchen things');

/// A scene: a line of [context], then [field] under it.
Widget _scene(
  BuildContext context, {
  required SampleText line,
  required Widget field,
}) => ColumnLayout(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: context.theme.space.sm,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    Text(line.of(context)),
    SizedBox(width: 280, child: field),
  ],
);

/// The Playground's field, drawn from [args] at [text].
StratumInlineEditableText _playgroundField(
  BuildContext context,
  InlineEditableTextKnobsArgs args, {
  required String text,
  required ValueChanged<String> onSubmitted,
}) => StratumInlineEditableText(
  text: text,
  onSubmitted: onSubmitted,
  placeholder: args.placeholder.build(context),
  semanticLabel: args.semanticLabel.valueOf(context),
  errorText: args.errorText.build(context),
  warningText: args.warningText.build(context),
  successText: args.successText.build(context),
  selectionActionsBuilder: args.selectionActionsBuilder.build(context),
  contextMenuBuilder: args.contextMenuBuilder.build(context),
  style: args.style,
  disabled: args.disabled,
  customWidth: args.customWidth.build(context),
  customHeight: args.customHeight.build(context),
);

/// The Playground's stage: a host that keeps the text the user commits until
/// a knob changes `text`, so the field works as an app's would, with the
/// callback report line under it.
Widget _playgroundSetup(
  BuildContext context,
  Widget child,
  InlineEditableTextKnobsArgs args,
) => playgroundSetup(
  context,
  _Held(
    initial: args.text.valueOf(context),
    builder: (context, text, onSubmitted) {
      final report = reportValue<String>(context, 'onSubmitted');
      return _playgroundField(
        context,
        args,
        text: text,
        onSubmitted: (next) {
          onSubmitted(next);
          report(next);
        },
      );
    },
  ),
  args,
);

final $Playground = _Story(
  args: _knobs(),
  setup: _playgroundSetup,
  builder: (context, args) => _playgroundField(
    context,
    args,
    text: args.text.valueOf(context),
    onSubmitted: (_) {},
  ),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (_, _, _) => _variantsGrid(),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _field,
    states: _contrastStates,
    gestureAlternatives: const [_tapAlternative],
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(
      name: _boardScenario,
      scene: (context) => _scene(
        context,
        line: _boardLine,
        field: _named(text: _boardName),
      ),
    ),
    ExampleScenario(
      name: _chatScenario,
      scene: (context) => _scene(
        context,
        line: _chatLine,
        field: _named(
          text: _chatName,
          label: _chatLabel,
          style: StratumFieldStyle.shaded,
        ),
      ),
    ),
    ExampleScenario(
      name: _shopScenario,
      scene: (context) => _scene(
        context,
        line: _shopLine,
        field: _named(
          text: _shopName,
          label: _shopLabel,
          warning: _warningText,
        ),
      ),
    ),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
