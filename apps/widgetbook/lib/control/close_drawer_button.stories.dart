import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/close_drawer_button/stratum_drawer_edge.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/close_drawer_button/close_drawer_button.dart';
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
import 'close_button_knobs.dart';
import 'close_drawer_button_knobs.dart';

part 'close_drawer_button.stories.g.dart';
part 'close_drawer_button.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumCloseDrawerButton(
  semanticLabel: 'Collapse filters',
  edge: StratumDrawerEdge.start,
  onPressed: () {},
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=40001286-12008',
  ),
  usage: _$usage,
  dos: [
    'Name the drawer, such as "Collapse filters": no text shows, so the '
        'name is all a screen reader hears.',
    'Set the edge the drawer collapses into: the double caret points '
        'toward it and mirrors under right-to-left text.',
  ],
  donts: [
    'Use it for a floating panel, sheet, or overlay; that takes the '
        'CloseButton.',
    'Use it on a modal dialog with a header; that takes the '
        'ModalCloseButton.',
  ],
  accessibility: [
    'A screen reader reads the semantic label as the name of one button '
        'node, with its enabled, disabled, and focused states.',
    'A pointer rest, keyboard focus, or a long press shows the name as a '
        'tooltip, even while disabled; a set tooltip text replaces it and '
        'reads after the name, and an empty one shows none.',
    'Tab reaches the button; Enter and Space run the action; the focus ring '
        'draws outside the button. The drawer owns Escape, and while the '
        'tooltip shows the first Escape closes only the tooltip.',
    'The target grows to the platform minimum around the drawn size, and '
        'the glyph keeps its side at any text scale.',
    'The hover and press change jumps when motion is reduced.',
  ],
);

const meta = Meta(
  StratumCloseDrawerButton.new,
  argsType: CloseDrawerButtonKnobs.new,
);

final componentMeta = ComponentMeta(
  name: 'Close drawer button',
  path: CatalogFolder.buttons,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The styles the Figma CloseDrawerButton set draws.
const _drawerStyles = [
  StratumButtonStyle.ghost,
  StratumButtonStyle.outline,
  StratumButtonStyle.shaded,
];

/// The states the set draws, each with the label beside it.
const _drawerStates = <(String, FullWidgetState)>[
  ('normal', FullWidgetState.normal),
  ('hovered', FullWidgetState.hovered),
  ('pressed', FullWidgetState.pressed),
];

const _collapseFilters = SampleText(th: 'ซ่อนตัวกรอง', en: 'Collapse filters');
const _collapseChats = SampleText(
  th: 'ซ่อนรายการแชต',
  en: 'Collapse chat list',
);
const _collapseAccount = SampleText(
  th: 'ซ่อนเมนูบัญชี',
  en: 'Collapse account menu',
);

const _tooltipDetail = SampleText(
  th: 'ซ่อนลิ้นชักตัวกรอง',
  en: 'Collapse the filter drawer',
);

/// `None`, which shows the name, then a longer text, then an empty text that
/// turns the tooltip off.
final _tooltips = <Preset<String>>[
  const Preset.none(),
  Preset('Longer text', (context) => _tooltipDetail.of(context)),
  Preset('Off', (context) => ''),
];

/// A fresh set of knobs: one per constructor param, in constructor order.
CloseDrawerButtonKnobsArgs _knobs() => CloseDrawerButtonKnobsArgs(
  tooltip: presetKnob('tooltip', _tooltips),
  style: EnumArg<StratumButtonStyle>(
    StratumButtonStyle.ghost,
    name: 'style',
    values: _drawerStyles,
  ),
  customSize: presetKnob('customSize', closeButtonCustomSizePresets),
  state: EnumArg<FullWidgetState>(
    FullWidgetState.normal,
    name: 'state',
    values: const [
      FullWidgetState.normal,
      FullWidgetState.hovered,
      FullWidgetState.pressed,
    ],
  ),
  customStyle: presetKnob('customStyle', closeButtonCustomStylePresets),
  metrics: presetKnob('metrics', closeButtonMetricsPresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
CloseDrawerButtonKnobsArgs _fixedKnobs() => CloseDrawerButtonKnobsArgs.fixed(
  tooltip: _tooltips.first,
  customSize: closeButtonCustomSizePresets.first,
  customStyle: closeButtonCustomStylePresets.first,
  metrics: closeButtonMetricsPresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumCloseDrawerButton _frameChild(
  BuildContext context,
  CloseDrawerButtonKnobsArgs args,
) => const StratumCloseDrawerButton(semanticLabel: 'Collapse filters');

/// The button at its defaults, the Accessibility scenarios' component.
Widget _button(BuildContext context) => StratumCloseDrawerButton(
  semanticLabel: _collapseFilters.of(context),
  onPressed: () {},
);

/// The look the High contrast scenario names, with the cue that carries it
/// beside the color.
final _contrastStates = [
  AccessibilityState(
    name: const SampleText(th: 'เส้นขอบ', en: 'Outline'),
    cue: const SampleText(
      th: 'ลูกศรคู่และชื่อของลิ้นชัก',
      en: 'The double caret and the drawer name',
    ),
    build: (context) => StratumCloseDrawerButton(
      semanticLabel: _collapseFilters.of(context),
      style: StratumButtonStyle.outline,
      onPressed: () {},
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'ปิดใช้งาน', en: 'Disabled'),
    cue: const SampleText(
      th: 'ความโปร่งใสครึ่งหนึ่ง และไม่มีวงโฟกัส',
      en: 'Half opacity and no focus ring',
    ),
    build: (context) => StratumCloseDrawerButton(
      semanticLabel: _collapseFilters.of(context),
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
  build: (context, triggered) => StratumCloseDrawerButton(
    semanticLabel: _collapseFilters.of(context),
    style: StratumButtonStyle.outline,
    state: triggered ? FullWidgetState.hovered : FullWidgetState.normal,
    onPressed: () {},
  ),
);

/// Every style on both edges in the states the Figma set draws, one section
/// per style and edge.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    for (final style in _drawerStyles)
      for (final edge in StratumDrawerEdge.values)
        VariantSection(
          title: '${style.name} ${edge.name}',
          cells: [
            for (final (name, state) in _drawerStates)
              VariantCell(
                caption: name,
                child: StratumCloseDrawerButton(
                  semanticLabel: _collapseFilters.of(context),
                  edge: edge,
                  style: style,
                  state: state,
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
  builder: (context, args) => StratumCloseDrawerButton(
    semanticLabel: args.semanticLabel,
    edge: args.edge,
    tooltip: args.tooltip.build(context),
    style: args.style,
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

const _chatScenario = 'Messaging - collapsing the chat list';
const _filterScenario = 'Shopping - collapsing the filter drawer';
const _accountScenario = 'Banking - collapsing the account menu';

const _chatTitle = SampleText(th: 'แชตทั้งหมด', en: 'All chats');
const _chatBody = SampleText(
  th: 'ทีมออกแบบ และอีก 4 ห้อง',
  en: 'Design team and 4 more',
);
const _filterTitle = SampleText(th: 'ตัวกรองสินค้า', en: 'Product filters');
const _filterBody = SampleText(
  th: 'ราคา หมวดหมู่ และแบรนด์',
  en: 'Price, category, and brand',
);
const _accountTitle = SampleText(th: 'บัญชีของฉัน', en: 'My accounts');
const _accountBody = SampleText(
  th: 'ออมทรัพย์ และบัตรเครดิต',
  en: 'Savings and credit card',
);

/// A drawer header: its [title] and [subtitle] beside the collapse button,
/// which sits on the [edge] the drawer collapses into.
Widget _drawerHeader(
  BuildContext context, {
  required SampleText title,
  required SampleText subtitle,
  required SampleText label,
  required StratumDrawerEdge edge,
  StratumButtonStyle style = StratumButtonStyle.ghost,
}) {
  final button = StratumCloseDrawerButton(
    semanticLabel: label.of(context),
    edge: edge,
    style: style,
    onPressed: () {},
  );
  final text = Expanded(
    child: ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      gap: context.theme.space.xs2,
      children: [Text(title.of(context)), Text(subtitle.of(context))],
    ),
  );
  return RowLayout(
    crossAxisAlignment: CrossAxisAlignment.start,
    gap: context.theme.space.sm,
    style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
    children: edge == StratumDrawerEdge.start ? [button, text] : [text, button],
  );
}

Widget _chatScene(BuildContext context) => _drawerHeader(
  context,
  title: _chatTitle,
  subtitle: _chatBody,
  label: _collapseChats,
  edge: StratumDrawerEdge.start,
);

Widget _filterScene(BuildContext context) => _drawerHeader(
  context,
  title: _filterTitle,
  subtitle: _filterBody,
  label: _collapseFilters,
  edge: StratumDrawerEdge.end,
  style: StratumButtonStyle.outline,
);

Widget _accountScene(BuildContext context) => _drawerHeader(
  context,
  title: _accountTitle,
  subtitle: _accountBody,
  label: _collapseAccount,
  edge: StratumDrawerEdge.end,
  style: StratumButtonStyle.shaded,
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _chatScenario, scene: _chatScene),
    ExampleScenario(name: _filterScenario, scene: _filterScene),
    ExampleScenario(name: _accountScenario, scene: _accountScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
