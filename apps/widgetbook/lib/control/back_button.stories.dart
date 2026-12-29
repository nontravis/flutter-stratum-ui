import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/responsive/window_size_scope.dart';
import 'package:flutter_stratum_ui/src/components/control/back_button/back_button.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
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
import 'back_button_knobs.dart';

part 'back_button.stories.g.dart';
part 'back_button.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumBackButton(
  semanticLabel: 'Back to cart',
  previousTitle: 'Cart',
  onPressed: () {},
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=3008-116792',
  ),
  usage: _$usage,
  dos: [
    'Name the destination in the semantic label, such as "Back to cart": '
        'the arrow alone has no text, and the title is a visual hint.',
    'Pass the previous page\'s title so a tablet or a desktop shows it '
        'beside the arrow.',
    'Use it where the user goes back one step; the app runs the navigation.',
  ],
  donts: [
    'Use it where the user steps both ways, as in a paged view; that takes '
        'the BackForwardButton.',
    'Use it to close or dismiss an overlay; that takes the CloseButton or '
        'the ModalCloseButton.',
  ],
  accessibility: [
    'A screen reader reads the semantic label as the name of one button '
        'node in both layouts, with its enabled, disabled, and focused '
        'states.',
    'The arrow alone shows the name as a tooltip on a pointer rest, '
        'keyboard focus, or a long press, even while disabled; a set tooltip '
        'text replaces it and reads after the name, and an empty one shows '
        'none. The arrow and title show no tooltip.',
    'Tab reaches the button; Enter and Space run the action; the focus ring '
        'draws outside the button, and a window resized across the '
        'breakpoint keeps the focus. The surface it sits in owns Escape, and '
        'while the tooltip shows the first Escape closes only the tooltip.',
    'A long title wraps at a larger text size and grows the button taller; '
        'the arrow keeps its side.',
    'The target grows to the platform minimum around the drawn size.',
    'The hover and press change jumps when motion is reduced.',
  ],
);

const meta = Meta(StratumBackButton.new, argsType: BackButtonKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Back button',
  path: CatalogFolder.buttons,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The styles the Figma BackButton set draws.
const _backStyles = [
  StratumButtonStyle.ghost,
  StratumButtonStyle.outline,
  StratumButtonStyle.shaded,
];

const _backToCart = SampleText(th: 'กลับไปที่ตะกร้า', en: 'Back to cart');
const _cartTitle = SampleText(th: 'ตะกร้า', en: 'Cart');
const _backToOrders = SampleText(
  th: 'กลับไปที่รายการสั่งซื้อ',
  en: 'Back to orders',
);
const _ordersTitle = SampleText(th: 'รายการสั่งซื้อ', en: 'Orders');
const _backToInbox = SampleText(
  th: 'กลับไปที่กล่องจดหมาย',
  en: 'Back to inbox',
);
const _inboxTitle = SampleText(th: 'กล่องจดหมาย', en: 'Inbox');

/// [child] under a window of [window], so the catalog shows each layout
/// whatever its own viewport is.
Widget _atWindow(WindowSize window, Widget child) => Builder(
  builder: (context) => MediaQuery(
    data: MediaQuery.of(context).copyWith(
      size: switch (window) {
        WindowSize.watch => const Size(250, 250),
        WindowSize.mobile => const Size(400, 800),
        WindowSize.tablet => const Size(800, 1000),
        WindowSize.desktop => const Size(1300, 800),
        WindowSize.bigDesktop => const Size(1700, 900),
      },
    ),
    child: WindowSizeScope(child: child),
  ),
);

const _tooltipDetail = SampleText(
  th: 'กลับไปที่ตะกร้าสินค้า',
  en: 'Return to your cart',
);

/// `None`, which shows the name, then a longer text, then an empty text that
/// turns the tooltip off; only the arrow-alone layout shows it.
final _tooltips = <Preset<String>>[
  const Preset.none(),
  Preset('Longer text', (context) => _tooltipDetail.of(context)),
  Preset('Off', (context) => ''),
];

/// A fresh set of knobs: one per constructor param, in constructor order.
BackButtonKnobsArgs _knobs() => BackButtonKnobsArgs(
  previousTitle: presetKnob('previousTitle', backButtonTitlePresets),
  tooltip: presetKnob('tooltip', _tooltips),
  windowSize: NullableEnumArg<WindowSize>(
    null,
    name: 'windowSize',
    values: WindowSize.values,
  ),
  style: EnumArg<StratumButtonStyle>(
    StratumButtonStyle.ghost,
    name: 'style',
    values: _backStyles,
  ),
  customSize: presetKnob('customSize', backButtonCustomSizePresets),
  state: EnumArg<FullWidgetState>(
    FullWidgetState.normal,
    name: 'state',
    values: const [
      FullWidgetState.normal,
      FullWidgetState.hovered,
      FullWidgetState.pressed,
    ],
  ),
  customStyle: presetKnob('customStyle', backButtonCustomStylePresets),
  metrics: presetKnob('metrics', backButtonMetricsPresets),
  titleCustomStyle: presetKnob(
    'titleCustomStyle',
    backButtonTitleCustomStylePresets,
  ),
  titleMetrics: presetKnob('titleMetrics', backButtonTitleMetricsPresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
BackButtonKnobsArgs _fixedKnobs() => BackButtonKnobsArgs.fixed(
  previousTitle: backButtonTitlePresets.first,
  tooltip: _tooltips.first,
  customSize: backButtonCustomSizePresets.first,
  customStyle: backButtonCustomStylePresets.first,
  metrics: backButtonMetricsPresets.first,
  titleCustomStyle: backButtonTitleCustomStylePresets.first,
  titleMetrics: backButtonTitleMetricsPresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumBackButton _frameChild(BuildContext context, BackButtonKnobsArgs args) =>
    const StratumBackButton(semanticLabel: 'Back to cart');

/// The button with its title on a desktop window, the Accessibility
/// scenarios' component.
Widget _button(BuildContext context) => _atWindow(
  WindowSize.desktop,
  StratumBackButton(
    semanticLabel: _backToCart.of(context),
    previousTitle: _cartTitle.of(context),
    onPressed: () {},
  ),
);

/// The looks the High contrast scenario names, with the cue that carries each
/// beside the color.
final _contrastStates = [
  AccessibilityState(
    name: const SampleText(th: 'ปุ่มมีกรอบ', en: 'Outline'),
    cue: const SampleText(
      th: 'ลูกศรย้อนกลับและชื่อหน้าก่อนหน้า',
      en: 'The back arrow and the previous title',
    ),
    build: (context) => _atWindow(
      WindowSize.desktop,
      StratumBackButton(
        semanticLabel: _backToCart.of(context),
        previousTitle: _cartTitle.of(context),
        style: StratumButtonStyle.outline,
        onPressed: () {},
      ),
    ),
  ),
  AccessibilityState(
    name: const SampleText(th: 'ปิดใช้งาน', en: 'Disabled'),
    cue: const SampleText(
      th: 'ความโปร่งใสครึ่งหนึ่ง และไม่มีวงโฟกัส',
      en: 'Half opacity and no focus ring',
    ),
    build: (context) => _atWindow(
      WindowSize.desktop,
      StratumBackButton(
        semanticLabel: _backToCart.of(context),
        previousTitle: _cartTitle.of(context),
        disabled: true,
        onPressed: () {},
      ),
    ),
  ),
];

final _hoverTrigger = MotionTrigger(
  label: const SampleText(
    th: 'วางตัวชี้บนปุ่ม',
    en: 'Rest the pointer on the button',
  ),
  build: (context, triggered) => _atWindow(
    WindowSize.desktop,
    StratumBackButton(
      semanticLabel: _backToCart.of(context),
      previousTitle: _cartTitle.of(context),
      style: StratumButtonStyle.outline,
      state: triggered ? FullWidgetState.hovered : FullWidgetState.normal,
      onPressed: () {},
    ),
  ),
);

/// Each style in both layouts, one section per layout and style, each at the
/// window size that draws it.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    for (final (name, window, title) in [
      ('arrow alone', WindowSize.mobile, null),
      ('arrow and title', WindowSize.desktop, _cartTitle),
    ])
      for (final style in _backStyles)
        VariantSection(
          title: '$name ${style.name}',
          cells: [
            VariantCell(
              caption: 'normal',
              child: _atWindow(
                window,
                StratumBackButton(
                  semanticLabel: _backToCart.of(context),
                  previousTitle: title?.of(context),
                  style: style,
                  onPressed: () {},
                ),
              ),
            ),
          ],
        ),
  ],
);

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: (context, args) => StratumBackButton(
    semanticLabel: args.semanticLabel,
    previousTitle: args.previousTitle.build(context),
    tooltip: args.tooltip.build(context),
    windowSize: args.windowSize,
    style: args.style,
    customSize: args.customSize.build(context),
    state: args.state,
    disabled: args.disabled,
    themeMode: args.themeMode,
    onPressed: reportCallback(context, 'onPressed'),
    customStyle: args.customStyle.build(context),
    metrics: args.metrics.build(context),
    titleCustomStyle: args.titleCustomStyle.build(context),
    titleMetrics: args.titleMetrics.build(context),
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

const _cartScenario = 'Shopping - leaving the cart for the product list';
const _ordersScenario = 'Account - returning to the order list';
const _mailScenario = 'Messaging - leaving a thread for the inbox';

const _cartHeading = SampleText(th: 'ตะกร้าสินค้า', en: 'Your cart');
const _cartSummary = SampleText(
  th: 'สินค้า 3 ชิ้น รวม 1,240 บาท',
  en: '3 items, 1,240 total',
);
const _orderHeading = SampleText(th: 'คำสั่งซื้อ #4821', en: 'Order #4821');
const _orderSummary = SampleText(
  th: 'จัดส่งแล้ว มาถึงวันพฤหัสบดี',
  en: 'Shipped, arrives Thursday',
);
const _threadHeading = SampleText(
  th: 'นัดหมายทีมวันศุกร์',
  en: 'Team lunch on Friday',
);
const _threadSummary = SampleText(
  th: 'สมหญิงตอบกลับ 2 ข้อความ',
  en: 'Somying replied twice',
);

/// A screen header: the back button, then the [heading] and [summary].
Widget _header(
  BuildContext context, {
  required SampleText back,
  required SampleText title,
  required SampleText heading,
  required SampleText summary,
  StratumButtonStyle style = StratumButtonStyle.ghost,
}) => RowLayout(
  crossAxisAlignment: CrossAxisAlignment.center,
  gap: context.theme.space.sm,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [
    StratumBackButton(
      semanticLabel: back.of(context),
      previousTitle: title.of(context),
      style: style,
      onPressed: () {},
    ),
    Expanded(
      child: ColumnLayout(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        gap: context.theme.space.xs2,
        children: [Text(heading.of(context)), Text(summary.of(context))],
      ),
    ),
  ],
);

Widget _cartScene(BuildContext context) => _header(
  context,
  back: _backToCart,
  title: _cartTitle,
  heading: _cartHeading,
  summary: _cartSummary,
);

Widget _ordersScene(BuildContext context) => _header(
  context,
  back: _backToOrders,
  title: _ordersTitle,
  heading: _orderHeading,
  summary: _orderSummary,
  style: StratumButtonStyle.outline,
);

Widget _mailScene(BuildContext context) => _header(
  context,
  back: _backToInbox,
  title: _inboxTitle,
  heading: _threadHeading,
  summary: _threadSummary,
  style: StratumButtonStyle.shaded,
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _cartScenario, scene: _cartScene),
    ExampleScenario(name: _ordersScenario, scene: _ordersScene),
    ExampleScenario(name: _mailScenario, scene: _mailScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
