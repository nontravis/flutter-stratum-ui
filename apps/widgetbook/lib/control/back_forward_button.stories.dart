import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/back_forward_button/back_forward_button.dart';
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
import 'back_forward_button_knobs.dart';
import 'close_button_knobs.dart';

part 'back_forward_button.stories.g.dart';
part 'back_forward_button.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumBackForwardButton(
  previousSemanticLabel: 'Previous month',
  nextSemanticLabel: 'Next month',
  onPreviousPressed: () {},
  onNextPressed: () {},
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=40001286-12009',
  ),
  usage: _$usage,
  dos: [
    'Label each part with where it goes, such as "Previous month" and '
        '"Next month", not only "Previous" and "Next".',
    'Pass a null callback at the first or last item: the part stays in its '
        'place at half opacity and a screen reader meets it as unavailable.',
    'Use it where the user steps both ways; the app runs the navigation.',
  ],
  donts: [
    'Hide the blocked part: the pair keeps its place.',
    'Use it where the user only returns to the previous step of a flow; that '
        'takes the BackButton.',
  ],
  accessibility: [
    'A screen reader reads two button nodes, each named by its own label '
        'with its enabled, disabled, and focused states.',
    'Each part shows its own name as a tooltip on a pointer rest, keyboard '
        'focus, or a long press, even while blocked; a set tooltip text '
        'replaces it and reads after the name, and an empty one turns only '
        'that part\'s tooltip off.',
    'Tab reaches previous then next as two stops and skips a blocked part; '
        'Enter and Space run the focused part; the focus ring draws outside '
        'the part. The view it steps through owns Escape, and while a tooltip '
        'shows the first Escape closes only the tooltip.',
    'Each part\'s target grows to the platform minimum away from the other '
        'part, so a tap in a drawn box always runs that part.',
    'Under right-to-left text the previous part sits on the right and both '
        'carets mirror.',
    'The hover and press change jumps when motion is reduced.',
  ],
);

const meta = Meta(
  StratumBackForwardButton.new,
  argsType: BackForwardButtonKnobs.new,
);

final componentMeta = ComponentMeta(
  name: 'Back forward button',
  path: CatalogFolder.buttons,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The styles the Figma BackForwardButton set draws.
const _pairStyles = [
  StratumButtonStyle.ghost,
  StratumButtonStyle.outline,
  StratumButtonStyle.shaded,
];

/// The looks of one style, each with the label beside it: the three states
/// the set draws, then each end blocked.
const _pairLooks = <(String, FullWidgetState, bool, bool)>[
  ('normal', FullWidgetState.normal, false, false),
  ('hovered', FullWidgetState.hovered, false, false),
  ('pressed', FullWidgetState.pressed, false, false),
  ('first item', FullWidgetState.normal, true, false),
  ('last item', FullWidgetState.normal, false, true),
];

const _previousMonth = SampleText(th: 'เดือนก่อนหน้า', en: 'Previous month');
const _nextMonth = SampleText(th: 'เดือนถัดไป', en: 'Next month');
const _previousSlide = SampleText(th: 'สไลด์ก่อนหน้า', en: 'Previous slide');
const _nextSlide = SampleText(th: 'สไลด์ถัดไป', en: 'Next slide');
const _previousPage = SampleText(th: 'หน้าก่อนหน้า', en: 'Previous page');
const _nextPage = SampleText(th: 'หน้าถัดไป', en: 'Next page');

const _tooltipDetail = SampleText(
  th: 'ไปเดือนก่อนหน้า',
  en: 'Go to the earlier month',
);

/// `None`, which shows the name, then a longer text, then an empty text that
/// turns the part's tooltip off.
final _tooltips = <Preset<String>>[
  const Preset.none(),
  Preset('Longer text', (context) => _tooltipDetail.of(context)),
  Preset('Off', (context) => ''),
];

/// A fresh set of knobs: one per constructor param, in constructor order.
BackForwardButtonKnobsArgs _knobs() => BackForwardButtonKnobsArgs(
  previousTooltip: presetKnob('previousTooltip', _tooltips),
  nextTooltip: presetKnob('nextTooltip', _tooltips),
  style: EnumArg<StratumButtonStyle>(
    StratumButtonStyle.ghost,
    name: 'style',
    values: _pairStyles,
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
BackForwardButtonKnobsArgs _fixedKnobs() => BackForwardButtonKnobsArgs.fixed(
  previousTooltip: _tooltips.first,
  nextTooltip: _tooltips.first,
  customSize: closeButtonCustomSizePresets.first,
  customStyle: closeButtonCustomStylePresets.first,
  metrics: closeButtonMetricsPresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumBackForwardButton _frameChild(
  BuildContext context,
  BackForwardButtonKnobsArgs args,
) => const StratumBackForwardButton(
  previousSemanticLabel: 'Previous month',
  nextSemanticLabel: 'Next month',
);

/// The pair at its defaults, the Accessibility scenarios' component.
Widget _pair(BuildContext context) => StratumBackForwardButton(
  previousSemanticLabel: _previousMonth.of(context),
  nextSemanticLabel: _nextMonth.of(context),
  onPreviousPressed: () {},
  onNextPressed: () {},
);

/// The look the High contrast scenario names, with the cue that carries it
/// beside the color.
final _contrastStates = [
  AccessibilityState(
    name: const SampleText(th: 'เส้นขอบ', en: 'Outline'),
    cue: const SampleText(
      th: 'ลูกศรซ้ายขวาและชื่อของแต่ละปุ่ม',
      en: 'The left and right carets and each part\'s name',
    ),
    build: (context) => StratumBackForwardButton(
      previousSemanticLabel: _previousMonth.of(context),
      nextSemanticLabel: _nextMonth.of(context),
      style: StratumButtonStyle.outline,
      onPreviousPressed: () {},
      onNextPressed: () {},
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'ปุ่มถัดไปถูกบล็อก', en: 'Next blocked'),
    cue: const SampleText(
      th: 'ความโปร่งใสครึ่งหนึ่ง และไม่มีวงโฟกัส',
      en: 'Half opacity and no focus ring',
    ),
    build: (context) => StratumBackForwardButton(
      previousSemanticLabel: _previousMonth.of(context),
      nextSemanticLabel: _nextMonth.of(context),
      onPreviousPressed: () {},
    ),
  ),
];

final _hoverTrigger = MotionTrigger(
  label: const SampleText(
    th: 'วางตัวชี้บนปุ่ม',
    en: 'Rest the pointer on the button',
  ),
  build: (context, triggered) => StratumBackForwardButton(
    previousSemanticLabel: _previousMonth.of(context),
    nextSemanticLabel: _nextMonth.of(context),
    style: StratumButtonStyle.outline,
    state: triggered ? FullWidgetState.hovered : FullWidgetState.normal,
    onPreviousPressed: () {},
    onNextPressed: () {},
  ),
);

/// Every style in the states the Figma set draws and with each end blocked,
/// one section per style.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    for (final style in _pairStyles)
      VariantSection(
        title: style.name,
        cells: [
          for (final (name, state, firstItem, lastItem) in _pairLooks)
            VariantCell(
              caption: name,
              child: StratumBackForwardButton(
                previousSemanticLabel: _previousMonth.of(context),
                nextSemanticLabel: _nextMonth.of(context),
                style: style,
                state: state,
                onPreviousPressed: firstItem ? null : () {},
                onNextPressed: lastItem ? null : () {},
              ),
            ),
        ],
      ),
  ],
);

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: (context, args) => StratumBackForwardButton(
    previousSemanticLabel: args.previousSemanticLabel,
    nextSemanticLabel: args.nextSemanticLabel,
    previousTooltip: args.previousTooltip.build(context),
    nextTooltip: args.nextTooltip.build(context),
    style: args.style,
    customSize: args.customSize.build(context),
    state: args.state,
    disabled: args.disabled,
    themeMode: args.themeMode,
    onPreviousPressed: reportCallback(context, 'onPreviousPressed'),
    onNextPressed: reportCallback(context, 'onNextPressed'),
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
    build: _pair,
    motionTrigger: _hoverTrigger,
    states: _contrastStates,
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _calendarScenario = 'Scheduling - paging a calendar by month';
const _carouselScenario = 'Retail - stepping through a product carousel';
const _reportScenario = 'Publishing - paging through a report';

const _monthTitle = SampleText(th: 'ธันวาคม 2569', en: 'December 2026');
const _monthBody = SampleText(
  th: 'ว่าง 3 วัน และนัดหมาย 5 รายการ',
  en: '3 free days and 5 appointments',
);
const _productTitle = SampleText(
  th: 'สินค้าแนะนำ 1 จาก 4',
  en: 'Featured 1 of 4',
);
const _productBody = SampleText(
  th: 'หูฟังไร้สาย ลดราคา 20%',
  en: 'Wireless headphones, 20% off',
);
const _reportTitle = SampleText(th: 'หน้า 12 จาก 12', en: 'Page 12 of 12');
const _reportBody = SampleText(th: 'สรุปผลประจำปี', en: 'Annual summary');

/// A pager: its [title] and [subtitle] beside the pair. [firstItem] and
/// [lastItem] block the previous or next part, as the pager's ends do.
Widget _pager(
  BuildContext context, {
  required SampleText title,
  required SampleText subtitle,
  required SampleText previous,
  required SampleText next,
  required StratumButtonStyle style,
  bool firstItem = false,
  bool lastItem = false,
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
    StratumBackForwardButton(
      previousSemanticLabel: previous.of(context),
      nextSemanticLabel: next.of(context),
      style: style,
      onPreviousPressed: firstItem ? null : () {},
      onNextPressed: lastItem ? null : () {},
    ),
  ],
);

Widget _calendarScene(BuildContext context) => _pager(
  context,
  title: _monthTitle,
  subtitle: _monthBody,
  previous: _previousMonth,
  next: _nextMonth,
  style: StratumButtonStyle.outline,
);

Widget _carouselScene(BuildContext context) => _pager(
  context,
  title: _productTitle,
  subtitle: _productBody,
  previous: _previousSlide,
  next: _nextSlide,
  style: StratumButtonStyle.shaded,
  firstItem: true,
);

Widget _reportScene(BuildContext context) => _pager(
  context,
  title: _reportTitle,
  subtitle: _reportBody,
  previous: _previousPage,
  next: _nextPage,
  style: StratumButtonStyle.ghost,
  lastItem: true,
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _calendarScenario, scene: _calendarScene),
    ExampleScenario(name: _carouselScenario, scene: _carouselScene),
    ExampleScenario(name: _reportScenario, scene: _reportScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
