import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/select_tooltip/stratum_select_tooltip_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/select_tooltip/stratum_select_tooltip_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/select_tooltip/stratum_select_tooltip_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/select_tooltip_input.dart';
import 'package:flutter_stratum_ui/src/components/common/touch_selection_handles.dart';
import 'package:flutter_stratum_ui/src/components/form/common/text_selection_handles.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/select_tooltip.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/select_tooltip_builders.dart';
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
import 'select_tooltip_knobs.dart';

part 'select_tooltip.stories.g.dart';
part 'select_tooltip.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumSelectTooltip(
  onCutPressed: () {},
  onCopyPressed: () {},
  onPastePressed: () {},
  onSelectAllPressed: () {},
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ?node-id=40002456-360154',
  ),
  usage: _$usage,
  dos: [
    'Let a Stratum text field or selectable text open it by itself.',
    'Place it directly only inside your own `contextMenuBuilder`.',
    'Add an app action, such as Translate, through the items constructor.',
  ],
  donts: [
    'Use it for actions that work on anything but text; that takes a popup '
        'menu.',
    'Use it to name or explain an element; that takes a simple or rich '
        'tooltip.',
    'Expect it to open or place itself: it draws only.',
  ],
  accessibility: [
    'The row reads as a group named by the text actions label, holding one '
        'button per action, and takes no Tab stop.',
    'Each button keeps a touch target at least 48 px tall and wide, while the '
        'bar draws 32 px buttons on a 36 px bar.',
    'A row wider than its space moves the extra actions behind a More '
        'button; the list never pages.',
    'The list reads as a menu whose rows end with their keys, and opens from '
        'the Menu key or Shift+F10 as well as a secondary click.',
    'At a larger text scale the bar grows taller and the row moves the '
        'actions that no longer fit behind More; a label wider than the bar '
        'wraps, and the list wraps its rows.',
    'It draws no color-only meaning: its presence alone shows open and '
        'closed.',
  ],
);

const meta = Meta(StratumSelectTooltip.new, argsType: SelectTooltipKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Select tooltip',
  path: CatalogFolder.tooltip,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// A fresh set of knobs: one per constructor param, in constructor order.
SelectTooltipKnobsArgs _knobs() => SelectTooltipKnobsArgs(
  label: presetKnob('label', selectTooltipLabelPresets),
  cutLabel: presetKnob('cutLabel', selectTooltipCutLabelPresets),
  copyLabel: presetKnob('copyLabel', selectTooltipCopyLabelPresets),
  pasteLabel: presetKnob('pasteLabel', selectTooltipPasteLabelPresets),
  selectAllLabel: presetKnob(
    'selectAllLabel',
    selectTooltipSelectAllLabelPresets,
  ),
  moreLabel: presetKnob('moreLabel', selectTooltipMoreLabelPresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
SelectTooltipKnobsArgs _fixedKnobs() => SelectTooltipKnobsArgs.fixed(
  label: selectTooltipLabelPresets.first,
  cutLabel: selectTooltipCutLabelPresets.first,
  copyLabel: selectTooltipCopyLabelPresets.first,
  pasteLabel: selectTooltipPasteLabelPresets.first,
  selectAllLabel: selectTooltipSelectAllLabelPresets.first,
  moreLabel: selectTooltipMoreLabelPresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumSelectTooltip _frameChild(
  BuildContext context,
  SelectTooltipKnobsArgs args,
) => StratumSelectTooltip(onCopyPressed: () {});

void _noop() {}

/// The tooltip with the four actions the arguments name; [onPress] runs each,
/// and the Variants and Accessibility stories pass none, since they have no
/// callback report.
Widget _tooltip({
  StratumOverlaySide? tailSide = StratumOverlaySide.bottom,
  double tailOffset = 0.5,
  StratumSelectTooltipLayout layout = StratumSelectTooltipLayout.horizontal,
  bool cut = true,
  bool copy = true,
  bool paste = true,
  bool selectAll = true,
  VoidCallback onPress = _noop,
}) => StratumSelectTooltip(
  tailSide: tailSide,
  tailOffset: tailOffset,
  layout: layout,
  onCutPressed: cut ? onPress : null,
  onCopyPressed: copy ? onPress : null,
  onPastePressed: paste ? onPress : null,
  onSelectAllPressed: selectAll ? onPress : null,
);

/// One Figma variant: [width] is the frame's width, [caption] its name and
/// node id.
VariantCell _variant(String caption, double width, Widget child) => VariantCell(
  caption: caption,
  child: ContainerLayout(
    style: WidgetStyle(width: width),
    child: child,
  ),
);

const _rowFrameWidth = 255.0;
const _listFrameWidth = 148.0;

Widget _variantsGrid() => VariantsGrid(
  sections: [
    VariantSection(
      title: 'arrow and layout',
      cells: [
        _variant(
          '➡️ arrow=↓ BOTTOM, ⬒ layout=HORIZONTAL · 40002456:359742',
          _rowFrameWidth,
          _tooltip(),
        ),
        _variant(
          '➡️ arrow=↑ TOP, ⬒ layout=HORIZONTAL · 40002456:359948',
          _rowFrameWidth,
          _tooltip(tailSide: StratumOverlaySide.top),
        ),
        _variant(
          '➡️ arrow=NONE, ⬒ layout=VERTICAL · 40002456:360576',
          _listFrameWidth,
          _tooltip(tailSide: null, layout: StratumSelectTooltipLayout.vertical),
        ),
      ],
    ),
  ],
);

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: (context, args) => StratumSelectTooltip(
    tailSide: args.tailSide,
    tailOffset: args.tailOffset,
    layout: args.layout,
    label: args.label.build(context),
    cutLabel: args.cutLabel.build(context),
    copyLabel: args.copyLabel.build(context),
    pasteLabel: args.pasteLabel.build(context),
    selectAllLabel: args.selectAllLabel.build(context),
    moreLabel: args.moreLabel.build(context),
    themeMode: args.themeMode,
    onCutPressed: args.showCut ? reportCallback(context, 'onCutPressed') : null,
    onCopyPressed: args.showCopy
        ? reportCallback(context, 'onCopyPressed')
        : null,
    onPastePressed: args.showPaste
        ? reportCallback(context, 'onPastePressed')
        : null,
    onSelectAllPressed: args.showSelectAll
        ? reportCallback(context, 'onSelectAllPressed')
        : null,
    onDismiss: reportCallback(context, 'onDismiss'),
  ),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (_, _, _) => _variantsGrid(),
);

const _gestureAlternatives = [
  GestureAlternative(
    gesture: SampleText(
      th: 'กดค้างเพื่อเปิดแถวปุ่ม',
      en: 'Long-press to open the row',
    ),
    alternative: SampleText(
      th: 'กดปุ่มเมนูหรือ Shift+F10 เพื่อเปิดรายการใต้บรรทัดของเคอร์เซอร์',
      en: 'Press the Menu key or Shift+F10 to open the list below the caret line',
    ),
  ),
  GestureAlternative(
    gesture: SampleText(
      th: 'คลิกขวาเพื่อเปิดรายการ',
      en: 'Right-click to open the list',
    ),
    alternative: SampleText(
      th: 'กดปุ่มเมนูหรือ Shift+F10',
      en: 'Press the Menu key or Shift+F10',
    ),
  ),
];

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: (context) => _tooltip(),
    gestureAlternatives: _gestureAlternatives,
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _fieldScenario = 'Notes - long-press a word in a field';
const _topScenario = 'Reader - a selection near the top of the screen';
const _clipboardScenario =
    'Chat - long-press in an empty field with text to paste';
const _readOnlyScenario = 'Article - a selection in read-only text';
const _rightClickScenario = 'Docs - right-click on a selection';
const _translateScenario = 'Translator - an app action on a narrow screen';

const _fieldCaption = SampleText(th: 'บันทึกของฉัน', en: 'My note');
const _topTrigger = SampleText(th: 'ย่อหน้าแรก', en: 'First paragraph');
const _clipboardTrigger = SampleText(th: 'ช่องข้อความ', en: 'Message field');
const _readOnlyTrigger = SampleText(th: 'เนื้อหาบทความ', en: 'Article body');

/// [text] with the [bubble] above or below it, as an anchored overlay places
/// it.
Widget _stage(
  BuildContext context, {
  required Widget text,
  required Widget bubble,
  bool bubbleFirst = true,
  double? width,
}) => ContainerLayout(
  style: WidgetStyle(
    width: width,
    padding: EdgeInsets.all(context.theme.space.md),
  ),
  child: ColumnLayout(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    gap: context.theme.space.xs2,
    children: [if (bubbleFirst) bubble, text, if (!bubbleFirst) bubble],
  ),
);

/// [text] as read-only text a mouse drag or a long-press selects, with the
/// select tooltip as its menu.
Widget _selectable(Widget text) => SelectionArea(
  contextMenuBuilder: selectTooltipForSelectableRegion,
  child: text,
);

Widget _fieldScene(BuildContext context) => _stage(
  context,
  text: ColumnLayout(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    gap: context.theme.space.xs2,
    children: [
      Text(_fieldCaption.of(context)),
      _SelectableField(text: SelectTooltipTexts.fieldText.of(context)),
    ],
  ),
  bubble: const SizedBox.shrink(),
);

Widget _topScene(BuildContext context) => _stage(
  context,
  text: _selectable(Text(_topTrigger.of(context))),
  bubble: _tooltip(
    tailSide: StratumOverlaySide.top,
    onPress: reportCallback(context, 'onPressed'),
  ),
  bubbleFirst: false,
);

Widget _clipboardScene(BuildContext context) => _stage(
  context,
  text: _selectable(Text(_clipboardTrigger.of(context))),
  bubble: _tooltip(
    cut: false,
    copy: false,
    selectAll: false,
    onPress: reportCallback(context, 'onPastePressed'),
  ),
);

Widget _readOnlyScene(BuildContext context) => _stage(
  context,
  text: _selectable(Text(_readOnlyTrigger.of(context))),
  bubble: _tooltip(
    cut: false,
    paste: false,
    onPress: reportCallback(context, 'onPressed'),
  ),
);

Widget _rightClickScene(BuildContext context) => _stage(
  context,
  text: _selectable(Text(SelectTooltipTexts.areaText.of(context))),
  bubble: const SizedBox.shrink(),
);

Widget _translateScene(BuildContext context) {
  final onPress = reportCallback(context, 'onPressed');
  // Aligned, so the stage's own width does not stretch the narrow page.
  return Align(
    alignment: AlignmentDirectional.topStart,
    heightFactor: 1,
    child: _stage(
      context,
      width: 220,
      text: _selectable(Text(_topTrigger.of(context))),
      bubble: StratumSelectTooltip.items(
        items: [
          for (final action in [
            StratumSelectTooltipAction.cut,
            StratumSelectTooltipAction.copy,
            StratumSelectTooltipAction.paste,
            StratumSelectTooltipAction.selectAll,
          ])
            StratumSelectTooltipItem(action: action, onPressed: onPress),
          StratumSelectTooltipItem(
            action: StratumSelectTooltipAction.custom,
            label: SelectTooltipTexts.translate.of(context),
            onPressed: onPress,
          ),
        ],
      ),
    ),
  );
}

/// A plain field in the input scope with the selection gestures, handles,
/// and colors a Stratum text field builds its editor with: a long-press on a
/// word opens the row, and a secondary click opens the list.
class _SelectableField extends StatefulWidget {
  const _SelectableField({required this.text});

  final String text;

  @override
  State<_SelectableField> createState() => _SelectableFieldState();
}

class _SelectableFieldState extends State<_SelectableField>
    with TouchSelectionHandles<_SelectableField> {
  late final _controller = TextEditingController(text: widget.text);
  final _focusNode = FocusNode();

  @override
  TextEditingController get selectionController => _controller;

  @override
  bool get isSelectionReadOnly => false;

  @override
  bool get isSelectionDisabled => false;

  @override
  void didUpdateWidget(_SelectableField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.text != oldWidget.text) _controller.text = widget.text;
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.color;
    return SelectTooltipInputScope(
      onMenuKey: () => editableTextKey.currentState?.showToolbar(),
      child: selectionGestures.buildGestureDetector(
        behavior: HitTestBehavior.translucent,
        child: EditableText(
          key: editableTextKey,
          controller: _controller,
          focusNode: _focusNode,
          rendererIgnoresPointer: true,
          style: DefaultTextStyle.of(context).style,
          cursorColor: colors.text.defaults.primary,
          backgroundCursorColor: colors.text.defaults.tertiary,
          selectionColor: selectionColorWhenFocused(
            _focusNode,
            colors.border.color.brand.withValues(alpha: 0.3),
          ),
          selectionControls: textSelectionHandlesOf(Theme.of(context).platform),
          showSelectionHandles: showsSelectionHandles,
          onSelectionChanged: handleSelectionChanged,
          contextMenuBuilder: selectTooltipForEditableText,
        ),
      ),
    );
  }
}

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _fieldScenario, scene: _fieldScene),
    ExampleScenario(name: _topScenario, scene: _topScene),
    ExampleScenario(name: _clipboardScenario, scene: _clipboardScene),
    ExampleScenario(name: _readOnlyScenario, scene: _readOnlyScene),
    ExampleScenario(name: _rightClickScenario, scene: _rightClickScene),
    ExampleScenario(name: _translateScenario, scene: _translateScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
