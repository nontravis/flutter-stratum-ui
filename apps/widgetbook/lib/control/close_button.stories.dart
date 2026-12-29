import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/close_button/close_button.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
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

part 'close_button.stories.g.dart';
part 'close_button.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) =>
    StratumCloseButton(semanticLabel: 'Close filters', onPressed: () {});

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=3008-116787',
  ),
  usage: _$usage,
  dos: [
    'Name what it closes, such as "Close filters": no text shows, so the '
        'name is all a screen reader hears.',
    'Place it where the surface always shows it: a filter panel, a media '
        'viewer, or a video overlay.',
  ],
  donts: [
    'Use it on a modal dialog with a header; that takes the ModalCloseButton.',
    'Use it for a side drawer; that takes the CloseDrawerButton.',
    'Use it to delete an item and its data; that takes the DeleteButton.',
  ],
  accessibility: [
    'A screen reader reads the semantic label as the name of one button '
        'node, with its enabled, disabled, and focused states.',
    'A pointer rest, keyboard focus, or a long press shows the name as a '
        'tooltip, even while disabled; a set tooltip text replaces it and '
        'reads after the name, and an empty one shows none.',
    'Tab reaches the button; Enter and Space run the action; the focus ring '
        'draws outside the button. The surface it sits in owns Escape, and '
        'while the tooltip shows the first Escape closes only the tooltip.',
    'The target grows to the platform minimum around the drawn size, and '
        'the glyph keeps its side at any text scale.',
    'The hover and press change jumps when motion is reduced.',
  ],
);

const meta = Meta(StratumCloseButton.new, argsType: CloseButtonKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Close button',
  path: CatalogFolder.buttons,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The styles the Figma CloseButton set draws.
const _closeStyles = [
  StratumButtonStyle.ghost,
  StratumButtonStyle.outline,
  StratumButtonStyle.shaded,
  StratumButtonStyle.destructive,
];

/// The sizes the Figma CloseButton set draws.
const _closeSizes = [WidgetSize.tiny, WidgetSize.medium];

/// The states the Figma set draws, each with the label beside it.
const _closeStates = <(String, FullWidgetState)>[
  ('normal', FullWidgetState.normal),
  ('hovered', FullWidgetState.hovered),
  ('pressed', FullWidgetState.pressed),
];

const _closeFilters = SampleText(th: 'ปิดตัวกรอง', en: 'Close filters');
const _closeViewer = SampleText(th: 'ปิดตัวแสดงรูป', en: 'Close photo viewer');
const _closeReceipt = SampleText(th: 'ปิดใบเสร็จ', en: 'Close receipt');

const _tooltipDetail = SampleText(
  th: 'ปิดแผงตัวกรอง',
  en: 'Dismiss the filter panel',
);

/// `None`, which shows the name, then a longer text, then an empty text that
/// turns the tooltip off.
final _tooltips = <Preset<String>>[
  const Preset.none(),
  Preset('Longer text', (context) => _tooltipDetail.of(context)),
  Preset('Off', (context) => ''),
];

/// A fresh set of knobs: one per constructor param, in constructor order.
CloseButtonKnobsArgs _knobs() => CloseButtonKnobsArgs(
  tooltip: presetKnob('tooltip', _tooltips),
  style: EnumArg<StratumButtonStyle>(
    StratumButtonStyle.ghost,
    name: 'style',
    values: _closeStyles,
  ),
  size: EnumArg<WidgetSize>(
    WidgetSize.medium,
    name: 'size',
    values: _closeSizes,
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
CloseButtonKnobsArgs _fixedKnobs() => CloseButtonKnobsArgs.fixed(
  tooltip: _tooltips.first,
  customSize: closeButtonCustomSizePresets.first,
  customStyle: closeButtonCustomStylePresets.first,
  metrics: closeButtonMetricsPresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumCloseButton _frameChild(
  BuildContext context,
  CloseButtonKnobsArgs args,
) => const StratumCloseButton(semanticLabel: 'Close filters');

/// The button at its defaults, the Accessibility scenarios' component.
Widget _button(BuildContext context) => StratumCloseButton(
  semanticLabel: _closeFilters.of(context),
  onPressed: () {},
);

/// The look the High contrast scenario names, with the cue that carries it
/// beside the color.
final _contrastStates = [
  AccessibilityState(
    name: const SampleText(th: 'ปุ่มทำลาย', en: 'Destructive'),
    cue: const SampleText(
      th: 'ไอคอนกากบาทและชื่อของสิ่งที่ปิด',
      en: 'The cross glyph and the surface name',
    ),
    build: (context) => StratumCloseButton(
      semanticLabel: _closeFilters.of(context),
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
    build: (context) => StratumCloseButton(
      semanticLabel: _closeFilters.of(context),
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
  build: (context, triggered) => StratumCloseButton(
    semanticLabel: _closeFilters.of(context),
    style: StratumButtonStyle.outline,
    state: triggered ? FullWidgetState.hovered : FullWidgetState.normal,
    onPressed: () {},
  ),
);

/// Every style in the sizes and states the Figma set draws, one section per
/// style.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    for (final style in _closeStyles)
      VariantSection(
        title: style.name,
        cells: [
          for (final size in _closeSizes)
            for (final (name, state) in _closeStates)
              VariantCell(
                caption: '${size.name} $name',
                child: StratumCloseButton(
                  semanticLabel: _closeFilters.of(context),
                  style: style,
                  size: size,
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
  builder: (context, args) => StratumCloseButton(
    semanticLabel: args.semanticLabel,
    showLeadingSpace: args.showLeadingSpace,
    showTrailingSpace: args.showTrailingSpace,
    tooltip: args.tooltip.build(context),
    style: args.style,
    size: args.size,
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

const _viewerScenario = 'Media - closing a photo viewer';
const _filterScenario = 'Shopping - dismissing a filter panel';
const _receiptScenario = 'Banking - closing a transfer receipt';

const _photoTitle = SampleText(
  th: 'ทริปเชียงใหม่ 2025',
  en: 'Chiang Mai trip 2025',
);
const _photoCount = SampleText(th: 'รูปที่ 3 จาก 24', en: 'Photo 3 of 24');
const _filterTitle = SampleText(th: 'ตัวกรองสินค้า', en: 'Product filters');
const _filterBody = SampleText(
  th: 'ราคา หมวดหมู่ และแบรนด์',
  en: 'Price, category, and brand',
);
const _receiptTitle = SampleText(th: 'โอนเงินสำเร็จ', en: 'Transfer complete');
const _receiptBody = SampleText(
  th: 'ส่ง ฿1,200 ไปยังสมชาย ใจดี',
  en: 'Sent ฿1,200 to Somchai Jaidee',
);

/// A heading row of a floating surface: its [title] and [subtitle] beside
/// the close button.
Widget _surfaceHeader(
  BuildContext context, {
  required SampleText title,
  required SampleText subtitle,
  required SampleText label,
  StratumButtonStyle style = StratumButtonStyle.ghost,
}) => RowLayout(
  crossAxisAlignment: CrossAxisAlignment.start,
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
    StratumCloseButton(
      semanticLabel: label.of(context),
      style: style,
      showLeadingSpace: false,
      onPressed: () {},
    ),
  ],
);

Widget _viewerScene(BuildContext context) => _surfaceHeader(
  context,
  title: _photoTitle,
  subtitle: _photoCount,
  label: _closeViewer,
);

Widget _filterScene(BuildContext context) => _surfaceHeader(
  context,
  title: _filterTitle,
  subtitle: _filterBody,
  label: _closeFilters,
  style: StratumButtonStyle.outline,
);

Widget _receiptScene(BuildContext context) => _surfaceHeader(
  context,
  title: _receiptTitle,
  subtitle: _receiptBody,
  label: _closeReceipt,
  style: StratumButtonStyle.shaded,
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _viewerScenario, scene: _viewerScene),
    ExampleScenario(name: _filterScenario, scene: _filterScene),
    ExampleScenario(name: _receiptScenario, scene: _receiptScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
