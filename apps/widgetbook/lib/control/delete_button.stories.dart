import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/delete_button/stratum_delete_button_type.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/delete_button/delete_button.dart';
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
import 'delete_button_knobs.dart';

part 'delete_button.stories.g.dart';
part 'delete_button.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) =>
    StratumDeleteButton(semanticLabel: 'Delete comment', onPressed: () {});

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=40001643-65561',
  ),
  usage: _$usage,
  dos: [
    'Name the item it deletes, such as "Delete comment": no text shows, so '
        'the name is all a screen reader hears.',
    'Follow the delete with an Undo or a confirmation when the item cannot '
        'be recreated easily.',
    'Move focus to the next item after the delete, or to the list after the '
        'last one, and announce the removal; the screen does both.',
  ],
  donts: [
    'Use it to exit or hide a surface; that takes the CloseButton.',
    'Use it to clear a filter or selection shown as a badge or tag; that '
        'takes the BadgeCloseButton.',
    'Use it when deleting is the main action of a screen or dialog; that '
        'takes the Button.',
  ],
  accessibility: [
    'A screen reader reads the semantic label as the name of one button '
        'node, with its enabled, disabled, and focused states.',
    'A pointer rest, keyboard focus, or a long press shows the name as a '
        'tooltip, even while disabled; a set tooltip text replaces it and '
        'reads after the name, and an empty one shows none.',
    'Tab reaches the button; Enter and Space run the action; the focus ring '
        'draws outside the button.',
    'The button moves no focus and announces nothing itself.',
    'The target grows to the platform minimum around the drawn size, and '
        'the glyph keeps its side at any text scale.',
    'The hover and press change jumps when motion is reduced.',
  ],
);

const meta = Meta(StratumDeleteButton.new, argsType: DeleteButtonKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Delete button',
  path: CatalogFolder.buttons,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The styles the Figma DeleteButton set draws.
const _deleteStyles = [
  StratumButtonStyle.ghost,
  StratumButtonStyle.outline,
  StratumButtonStyle.shaded,
  StratumButtonStyle.destructive,
];

/// The steps the delete button takes, the same as the icon button's.
const _deleteSizes = [
  WidgetSize.tiny,
  WidgetSize.small,
  WidgetSize.medium,
  WidgetSize.large,
  WidgetSize.huge,
];

/// The states the Figma set draws, each with the label beside it.
const _deleteStates = <(String, FullWidgetState)>[
  ('normal', FullWidgetState.normal),
  ('hovered', FullWidgetState.hovered),
  ('pressed', FullWidgetState.pressed),
];

const _deleteComment = SampleText(th: 'ลบความคิดเห็น', en: 'Delete comment');
const _deleteFile = SampleText(th: 'ลบไฟล์ใบเสนอราคา', en: 'Delete quote file');
const _deleteCard = SampleText(
  th: 'ลบบัตรที่บันทึกไว้',
  en: 'Delete saved card',
);

const _tooltipDetail = SampleText(
  th: 'ลบความคิดเห็นนี้ถาวร',
  en: 'Delete this comment for good',
);

/// `None`, which shows the name, then a longer text, then an empty text that
/// turns the tooltip off.
final _tooltips = <Preset<String>>[
  const Preset.none(),
  Preset('Longer text', (context) => _tooltipDetail.of(context)),
  Preset('Off', (context) => ''),
];

/// A fresh set of knobs: one per constructor param, in constructor order.
DeleteButtonKnobsArgs _knobs() => DeleteButtonKnobsArgs(
  tooltip: presetKnob('tooltip', _tooltips),
  type: EnumArg<StratumDeleteButtonType>(
    StratumDeleteButtonType.trash,
    name: 'type',
    values: StratumDeleteButtonType.values,
  ),
  size: NullableEnumArg<WidgetSize>(null, name: 'size', values: _deleteSizes),
  style: EnumArg<StratumButtonStyle>(
    StratumButtonStyle.ghost,
    name: 'style',
    values: _deleteStyles,
  ),
  customSize: presetKnob('customSize', deleteButtonCustomSizePresets),
  state: EnumArg<FullWidgetState>(
    FullWidgetState.normal,
    name: 'state',
    values: const [
      FullWidgetState.normal,
      FullWidgetState.hovered,
      FullWidgetState.pressed,
    ],
  ),
  customStyle: presetKnob('customStyle', deleteButtonCustomStylePresets),
  metrics: presetKnob('metrics', deleteButtonMetricsPresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
DeleteButtonKnobsArgs _fixedKnobs() => DeleteButtonKnobsArgs.fixed(
  tooltip: _tooltips.first,
  customSize: deleteButtonCustomSizePresets.first,
  customStyle: deleteButtonCustomStylePresets.first,
  metrics: deleteButtonMetricsPresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumDeleteButton _frameChild(
  BuildContext context,
  DeleteButtonKnobsArgs args,
) => const StratumDeleteButton(semanticLabel: 'Delete comment');

/// The button at its defaults, the Accessibility scenarios' component.
Widget _button(BuildContext context) => StratumDeleteButton(
  semanticLabel: _deleteComment.of(context),
  onPressed: () {},
);

/// The looks the High contrast scenario names, with the cue that carries each
/// beside the color.
final _contrastStates = [
  AccessibilityState(
    name: const SampleText(th: 'ปุ่มทำลาย', en: 'Destructive'),
    cue: const SampleText(
      th: 'ไอคอนถังขยะและชื่อของสิ่งที่ลบ',
      en: 'The trash glyph and the item name',
    ),
    build: (context) => StratumDeleteButton(
      semanticLabel: _deleteComment.of(context),
      style: StratumButtonStyle.destructive,
      onPressed: () {},
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'ปิดใช้งาน', en: 'Disabled'),
    cue: const SampleText(
      th: 'ความโปร่งใสครึ่งหนึ่ง และไม่มีวงโฟกัส',
      en: 'Half opacity and no focus ring',
    ),
    build: (context) => StratumDeleteButton(
      semanticLabel: _deleteComment.of(context),
      disabled: true,
      onPressed: () {},
    ),
  ),
];

final _hoverTrigger = MotionTrigger(
  label: const SampleText(
    th: 'วางตัวชี้บนปุ่ม',
    en: 'Rest the pointer on the button',
  ),
  build: (context, triggered) => StratumDeleteButton(
    semanticLabel: _deleteComment.of(context),
    style: StratumButtonStyle.outline,
    state: triggered ? FullWidgetState.hovered : FullWidgetState.normal,
    onPressed: () {},
  ),
);

/// Both types in every style in the states the Figma set draws, one section
/// per type and style.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    for (final type in StratumDeleteButtonType.values)
      for (final style in _deleteStyles)
        VariantSection(
          title: '${type.name} ${style.name}',
          cells: [
            for (final (name, state) in _deleteStates)
              VariantCell(
                caption: name,
                child: StratumDeleteButton(
                  semanticLabel: _deleteComment.of(context),
                  type: type,
                  style: style,
                  state: state,
                  onPressed: () {},
                ),
              ),
          ],
        ),
    VariantSection(
      title: 'sizes',
      cells: [
        for (final size in _deleteSizes)
          VariantCell(
            caption: size.name,
            child: StratumDeleteButton(
              semanticLabel: _deleteComment.of(context),
              size: size,
              onPressed: () {},
            ),
          ),
      ],
    ),
  ],
);

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: (context, args) => StratumDeleteButton(
    semanticLabel: args.semanticLabel,
    type: args.type,
    size: args.size,
    style: args.style,
    showLeadingSpace: args.showLeadingSpace,
    showTrailingSpace: args.showTrailingSpace,
    tooltip: args.tooltip.build(context),
    customSize: args.customSize.build(context),
    state: args.state,
    disabled: args.disabled,
    themeMode: args.themeMode,
    onPressed: reportCallback(context, 'onPressed'),
    customStyle: args.customStyle.build(context),
    metrics: args.metrics.build(context),
  ),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (context, _, _) => _variantsGrid(context),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _button,
    motionTrigger: _hoverTrigger,
    states: _contrastStates,
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _commentScenario = 'Social - deleting a comment';
const _fileScenario = 'Documents - removing an uploaded file';
const _cardScenario = 'Payments - removing a saved card';

const _commentAuthor = SampleText(th: 'สมหญิง ใจดี', en: 'Somying Jaidee');
const _commentText = SampleText(
  th: 'ภาพสวยมาก ขอบคุณที่แชร์ค่ะ',
  en: 'Lovely photo, thanks for sharing.',
);
const _fileName = SampleText(
  th: 'ใบเสนอราคา-ต.ค..pdf',
  en: 'quote-october.pdf',
);
const _fileSize = SampleText(th: '2.4 MB อัปโหลดแล้ว', en: '2.4 MB uploaded');
const _cardName = SampleText(
  th: 'บัตรเดบิต ลงท้าย 4821',
  en: 'Debit card ending 4821',
);
const _cardExpiry = SampleText(th: 'หมดอายุ 09/28', en: 'Expires 09/28');

/// One row of a list: its [title] and [subtitle] beside the delete button.
Widget _itemRow(
  BuildContext context, {
  required SampleText title,
  required SampleText subtitle,
  required SampleText label,
  StratumDeleteButtonType type = StratumDeleteButtonType.trash,
  StratumButtonStyle style = StratumButtonStyle.ghost,
}) => RowLayout(
  crossAxisAlignment: CrossAxisAlignment.center,
  gap: context.theme.space.sm,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    Expanded(
      child: ColumnLayout(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        gap: context.theme.space.xs2,
        children: [Text(title.of(context)), Text(subtitle.of(context))],
      ),
    ),
    StratumDeleteButton(
      semanticLabel: label.of(context),
      type: type,
      style: style,
      showLeadingSpace: false,
      onPressed: () {},
    ),
  ],
);

Widget _commentScene(BuildContext context) => _itemRow(
  context,
  title: _commentAuthor,
  subtitle: _commentText,
  label: _deleteComment,
);

Widget _fileScene(BuildContext context) => _itemRow(
  context,
  title: _fileName,
  subtitle: _fileSize,
  label: _deleteFile,
  type: StratumDeleteButtonType.cross,
  style: StratumButtonStyle.outline,
);

Widget _cardScene(BuildContext context) => _itemRow(
  context,
  title: _cardName,
  subtitle: _cardExpiry,
  label: _deleteCard,
  style: StratumButtonStyle.shaded,
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _commentScenario, scene: _commentScene),
    ExampleScenario(name: _fileScenario, scene: _fileScene),
    ExampleScenario(name: _cardScenario, scene: _cardScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
