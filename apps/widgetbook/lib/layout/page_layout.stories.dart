import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/page_drawer.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/page_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/split_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/page_layout/page_layout_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/page_layout/page_safe_area.dart';
import 'package:flutter_stratum_ui/src/components/common/model/page_layout/page_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/responsive/responsive.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scroll.dart';
import 'package:flutter_stratum_ui/src/components/common/model/side_divider/stratum_side_divider_handle.dart';
import 'package:flutter_stratum_ui/src/components/common/model/spinner/stratum_spinner_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/split_layout/split_divider_state.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_setting/widget_setting_key.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:flutter_stratum_ui/src/components/control/bottom_actions/bottom_actions.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/show_toast.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_host.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_style.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../kit/accessibility_scenarios.dart';
import '../kit/callback_report.dart';
import '../kit/docs/catalog_docs.dart';
import '../kit/docs/catalog_usage.dart';
import '../kit/docs/stratum_docs.dart';
import '../kit/docs/usage_example.dart';
import '../kit/docs/usage_stand_ins.dart'
    show ActionBar, AppHeader, Content, Navigation;
import '../kit/example_scenario.dart';
import '../kit/playground_frame.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/scene_scale.dart';
import '../kit/slot_preset.dart';
import '../kit/story_set.dart';
import '../kit/style_presets.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'layout_page.dart';
import 'page_layout_knobs.dart';
import '../kit/sideways_sample.dart';

part 'page_layout.stories.g.dart';
part 'page_layout.stories.usage.g.dart';

@UsageExample.show(fill: true)
Widget _example(BuildContext context) => PageLayout(
  header: AppHeader(),
  left: Navigation(),
  body: Content(),
  footer: ActionBar(),
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=3008-112348',
  ),
  usage: _$usage,
  dos: [
    'Use it for a whole screen: every slot is optional, and a null slot '
        'takes no space.',
    'Give it bounded constraints, such as a screen or a SizedBox.',
    'Pass a PageLayoutController to open and close the drawers from code.',
  ],
  donts: [
    'Nest a Scaffold in a slot; each slot already hosts any widget on a '
        'transparent Material.',
    'Expect the left or right slot inline where inlinePanes resolves '
        'false; they are drawers there and take no space until opened.',
  ],
  accessibility: [
    'An open drawer keeps focus inside it, reads as its own named screen, '
        'and hides the page behind it from a screen reader.',
    'The divider beside an inline pane is a Tab stop; the arrow keys step '
        'its width. With no divider builder (the none preset) it paints the '
        "side divider with its side's handle.",
    'The loading layer blocks the page and announces that it is busy; with a '
        'loading label it draws that text under the spinner and announces it.',
  ],
);

const meta = Meta(PageLayout.new, argsType: PageLayoutKnobs.new);

final componentMeta = ComponentMeta(
  name: 'PageLayout',
  path: CatalogSection.layout.label,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The height the page stories give the page, since a page needs bounded
/// constraints.
const _height = 480.0;

/// The `inlinePanes` choices: the first is the param's default, inline from
/// the tablet window size up, then each other window size to start from, and
/// never.
final _inlinePanes = <RequiredPreset<Responsive<bool>>>[
  RequiredPreset(
    'From tablet',
    (context) => const Responsive(false, tablet: true),
  ),
  RequiredPreset('Always', (context) => const Responsive(true)),
  RequiredPreset(
    'From mobile',
    (context) => const Responsive(false, mobile: true),
  ),
  RequiredPreset(
    'From desktop',
    (context) => const Responsive(false, desktop: true),
  ),
  RequiredPreset(
    'From big desktop',
    (context) => const Responsive(false, bigDesktop: true),
  ),
  RequiredPreset('Never', (context) => const Responsive(false)),
];

/// A fresh set of knobs: one per constructor param, in constructor order.
PageLayoutKnobsArgs _knobs() => PageLayoutKnobsArgs(
  bottom: presetKnob('bottom', _bottoms),
  safeArea: requiredPresetKnob('safeArea', _safeAreas),
  loadingBuilder: presetKnob('loadingBuilder', _loadingBuilders),
  loadingLabel: presetKnob('loadingLabel', _loadingLabels),
  spinnerMetrics: presetKnob('spinnerMetrics', _spinnerMetrics),
  controller: presetKnob('controller', _controllers),
  leftSide: requiredPresetKnob('leftSide', _sides),
  rightSide: requiredPresetKnob('rightSide', _sides),
  inlinePanes: requiredPresetKnob('inlinePanes', _inlinePanes),
  leftDividerBuilder: presetKnob('leftDividerBuilder', _leftDividers),
  rightDividerBuilder: presetKnob('rightDividerBuilder', _rightDividers),
  customStyle: presetKnob('customStyle', _customStyles),
  systemStyle: presetKnob('systemStyle', _systemStyles),
  setting: presetKnob('setting', widgetSettingPresets),
);

/// The height of the block the first `bottom` preset puts in the slot.
const _bottomBlockHeight = 120.0;

const _backToTop = SampleText(th: 'เลื่อนขึ้นบนสุด', en: 'Back to top');
const _bottomPrimary = SampleText(th: 'ดำเนินการต่อ', en: 'Continue');
const _bottomSecondary = SampleText(th: 'ย้อนกลับ', en: 'Back');

/// The `bottom` choices: the first, a block the height of a tall bar, is the
/// default; then none, a pill that hugs its text, and an action bar.
final _bottoms = <Preset<Widget>>[
  Preset(
    'Block 120 px',
    (_) => const StratumSlot(name: 'bottom', height: _bottomBlockHeight),
  ),
  const Preset.none(),
  const Preset('Pill', _bottomPill),
  const Preset('Bottom actions', _bottomActions),
];

Widget _bottomPill(BuildContext context) => Align(
  child: ContainerLayout(
    style: WidgetStyle(
      padding: EdgeInsets.symmetric(
        horizontal: context.theme.space.md,
        vertical: context.theme.space.sm,
      ),
      borderRadius: BorderRadius.circular(context.theme.radius.full),
      backgroundColor: context.theme.color.background.color.gray,
    ),
    child: Text(_backToTop.of(context)),
  ),
);

Widget _bottomActions(BuildContext context) => StratumBottomActions(
  secondaryButton: StratumButton(
    label: _bottomSecondary.of(context),
    style: StratumButtonStyle.outline,
    onPressed: () {},
  ),
  primaryButton: StratumButton(
    label: _bottomPrimary.of(context),
    onPressed: () {},
  ),
);

final _safeAreas = <RequiredPreset<PageSafeArea>>[
  const RequiredPreset('Default', _defaultSafeArea),
  const RequiredPreset('None', _noSafeArea),
];

PageSafeArea _defaultSafeArea(BuildContext context) => const PageSafeArea();
PageSafeArea _noSafeArea(BuildContext context) =>
    const PageSafeArea(top: false, bottom: false, left: false, right: false);

final _loadingBuilders = <Preset<WidgetBuilder>>[
  const Preset.none(),
  Preset(
    'Slot',
    (_) =>
        (context) => const StratumSlot(name: 'loading'),
  ),
];

final _loadingLabels = <Preset<String>>[
  const Preset.none(),
  Preset('Saving', (context) => _savingLabel.of(context)),
];

final _spinnerMetrics = <Preset<StratumSpinnerMetrics>>[
  const Preset.none(),
  Preset(
    'Wide ring',
    (context) =>
        StratumSpinnerMetrics.of(WidgetSize.large)
            .copyWith(side: 56, stroke: 5),
  ),
];

final _controllers = <Preset<PageLayoutController>>[
  const Preset.none(),
  Preset(
    'Story controller',
    (context) => LayoutStoryScope.held(context, PageLayoutController.new),
  ),
];

final _sides = <RequiredPreset<PageSide>>[
  const RequiredPreset('Default', _defaultSide),
  const RequiredPreset('Wide', _wideSide),
  const RequiredPreset('Top-bottom hide handle', _hideHandleSide),
  const RequiredPreset('Labeled divider', _labeledSide),
];

PageSide _defaultSide(BuildContext context) => const PageSide();
PageSide _wideSide(BuildContext context) =>
    const PageSide(minWidth: 320, maxWidth: 400);

PageSide _hideHandleSide(BuildContext context) =>
    const PageSide(dividerHandle: StratumSideDividerHandle.topBottomHide);
PageSide _labeledSide(BuildContext context) =>
    const PageSide(dividerLabel: 'ปรับความกว้างของแผง / Resize the pane');

final _leftDividers = <Preset<SplitDividerBuilder>>[
  const Preset.none(),
  Preset(
    'Slot',
    (_) =>
        (context, state) => const StratumSlot(name: 'left divider'),
  ),
];

final _rightDividers = <Preset<SplitDividerBuilder>>[
  const Preset.none(),
  Preset(
    'Slot',
    (_) =>
        (context, state) => const StratumSlot(name: 'right divider'),
  ),
];

final _customStyles = <Preset<PageLayoutStyle>>[
  const Preset.none(),
  Preset('Framed areas', (context) {
    final card = stylePreset('Card').build(context);
    return PageLayoutStyle(
      header: card,
      mainTop: card,
      top: card,
      tab: card,
      left: card,
      body: card,
      right: card,
      bottom: card,
      footer: card,
      snack: card,
    );
  }),
  Preset(
    'Tinted loading wash',
    (context) => PageLayoutStyle(
      loading: WidgetStyle(
        backgroundColor: context.theme.color.background.muted.brand,
      ),
    ),
  ),
];

final _systemStyles = <Preset<SystemStyle>>[
  const Preset.none(),
  const Preset('Light icons', _lightIcons),
  const Preset('Dark icons', _darkIcons),
];

SystemStyle? _lightIcons(BuildContext context) =>
    const SystemStyle(statusBarIcons: SystemBarIcons.light);
SystemStyle? _darkIcons(BuildContext context) =>
    const SystemStyle(statusBarIcons: SystemBarIcons.dark);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
PageLayoutKnobsArgs _fixedKnobs() => PageLayoutKnobsArgs.fixed(
  bottom: _bottoms.first,
  safeArea: _safeAreas.first,
  loadingBuilder: _loadingBuilders.first,
  loadingLabel: _loadingLabels.first,
  spinnerMetrics: _spinnerMetrics.first,
  controller: _controllers.first,
  leftSide: _sides.first,
  rightSide: _sides.first,
  inlinePanes: _inlinePanes.first,
  leftDividerBuilder: _leftDividers.first,
  rightDividerBuilder: _rightDividers.first,
  customStyle: _customStyles.first,
  systemStyle: _systemStyles.first,
  setting: widgetSettingPresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
PageLayout _frameChild(BuildContext context, PageLayoutKnobsArgs args) =>
    _samplePage;

/// A page of a header, a start drawer, a body, and a footer.
const _samplePage = PageLayout(
  header: StratumSlot(name: 'header'),
  left: StratumSlot(name: 'left'),
  body: StratumSlot(name: 'body'),
  footer: StratumSlot(name: 'footer'),
);

/// The sample page on a bounded height, the layout every frame story shows.
Widget _sample(BuildContext context) =>
    const SizedBox(height: _height, child: _samplePage);

/// The sample page with its blocking loading layer on, the loading look of
/// the accessibility states; the layer shows a slot, since a spinner never
/// lets a test settle.
Widget _loadingSample(BuildContext context) => const SizedBox(
  height: _height,
  child: PageLayout(
    header: StratumSlot(name: 'header'),
    left: StratumSlot(name: 'left'),
    body: StratumSlot(name: 'body'),
    footer: StratumSlot(name: 'footer'),
    loading: true,
    loadingBuilder: _loadingSlot,
  ),
);

Widget _loadingSlot(BuildContext context) =>
    const StratumSlot(name: 'loading layer');

final $Playground = _Story(
  args: _knobs(),
  setup: (context, child, args) => LayoutStoryScope(
    withSettings: true,
    child: fillingPlaygroundSetup(context, child, args),
  ),
  builder: (context, args) => PageLayout(
    header: slotFor(context, args.header, name: 'header'),
    left: slotFor(context, args.left, name: 'left'),
    mainTop: slotFor(context, args.mainTop, name: 'mainTop'),
    top: slotFor(context, args.top, name: 'top'),
    tab: slotFor(context, args.tab, name: 'tab'),
    body: slotFor(context, args.body, name: 'body'),
    bottom: args.bottom.build(context),
    right: slotFor(context, args.right, name: 'right'),
    footer: slotFor(context, args.footer, name: 'footer'),
    snack: slotFor(context, args.snack, name: 'snack'),
    safeArea: args.safeArea.valueOf(context),
    resizeToAvoidKeyboard: args.resizeToAvoidKeyboard,
    loading: args.loading,
    loadingBuilder: args.loadingBuilder.build(context),
    loadingLabel: args.loadingLabel.build(context),
    showLoadingLabel: args.showLoadingLabel,
    loadingInverse: args.loadingInverse,
    spinnerMetrics: args.spinnerMetrics.build(context),
    controller: args.controller.build(context),
    leftSide: args.leftSide.valueOf(context),
    rightSide: args.rightSide.valueOf(context),
    inlinePanes: args.inlinePanes.valueOf(context),
    rightAsOverlay: args.rightAsOverlay,
    minCenterWidth: args.minCenterWidth,
    leftDividerBuilder: args.leftDividerBuilder.build(context),
    rightDividerBuilder: args.rightDividerBuilder.build(context),
    edgeSwipe: args.edgeSwipe,
    onDrawerChanged: reportValue<PageDrawerSide?>(context, 'onDrawerChanged'),
    customStyle: args.customStyle.build(context),
    systemStyle: args.systemStyle.build(context),
    setting: args.setting.build(context),
  ),
);

/// One Figma variant of the page: its caption, Figma name and node, frame
/// size, and the slots it fills.
class _Variant {
  const _Variant({
    required this.value,
    required this.figmaName,
    required this.nodeId,
    required this.size,
    required this.page,
  });

  final String value;
  final String figmaName;
  final String nodeId;
  final Size size;
  final PageLayout page;

  String get caption => '$value ($figmaName, node $nodeId)';
}

const _mobileFrame = Size(380, 829);
const _tabletFrame = Size(1200, 800);
const _desktopFrame = Size(1600, 950);

/// A page of a header, a start pane, a body, and a footer.
PageLayout _pagePage({required bool inline}) => PageLayout(
  header: const StratumSlot(name: 'header'),
  left: const StratumSlot(name: 'left'),
  body: const StratumSlot(name: 'body'),
  footer: const StratumSlot(name: 'footer'),
  inlinePanes: Responsive(inline),
);

/// A page with an end pane beside its body.
PageLayout _drawerPage({required bool inline}) => PageLayout(
  header: const StratumSlot(name: 'header'),
  body: const StratumSlot(name: 'body'),
  right: const StratumSlot(name: 'right'),
  footer: const StratumSlot(name: 'footer'),
  inlinePanes: Responsive(inline),
);

/// A page drawn as a modal: a title, a tab row, and a body.
PageLayout _modalPage() => const PageLayout(
  top: StratumSlot(name: 'top'),
  tab: StratumSlot(name: 'tab'),
  body: StratumSlot(name: 'body'),
);

/// [variant] at its Figma frame size; a frame wider than the window scrolls
/// sideways and never shrinks.
Widget _variantFrame(_Variant variant) => ContainerLayout(
  style: WidgetStyle(maxWidth: variant.size.width),
  child: SidewaysSample(
    child: ContainerLayout(
      style: WidgetStyle(
        width: variant.size.width,
        height: variant.size.height,
      ),
      child: variant.page,
    ),
  ),
);

/// One Figma variant of the page, named by its `platform` and `layout`.
_Variant _variant({
  required String value,
  required String platform,
  required String layout,
  required String nodeId,
  required Size size,
  required PageLayout page,
}) => _Variant(
  value: value,
  figmaName: 'platform=$platform, layout=$layout',
  nodeId: nodeId,
  size: size,
  page: page,
);

/// The `platform` variants, each the PAGE layout at the platform's frame.
final _platformVariants = <_Variant>[
  _variant(
    value: 'DESKTOP',
    platform: 'DESKTOP',
    layout: 'PAGE',
    nodeId: '3008:112349',
    size: _desktopFrame,
    page: _pagePage(inline: true),
  ),
  _variant(
    value: 'TABLET',
    platform: 'TABLET',
    layout: 'PAGE',
    nodeId: '3972:1091',
    size: _tabletFrame,
    page: _pagePage(inline: true),
  ),
  _variant(
    value: 'IOS',
    platform: 'IOS',
    layout: 'PAGE',
    nodeId: '3008:112364',
    size: _mobileFrame,
    page: _pagePage(inline: false),
  ),
  _variant(
    value: 'IOS_NO_FRAME',
    platform: 'IOS_NO_FRAME',
    layout: 'PAGE',
    nodeId: '3558:5883',
    size: _mobileFrame,
    page: _pagePage(inline: false),
  ),
  _variant(
    value: 'ANDROID',
    platform: 'ANDROID',
    layout: 'PAGE',
    nodeId: '3202:701',
    size: _mobileFrame,
    page: _pagePage(inline: false),
  ),
];

/// The `layout` variants, each on the IOS frame, and the end drawer on the
/// desktop frame, which has no IOS variant.
final _layoutVariants = <_Variant>[
  _variant(
    value: 'MODAL',
    platform: 'IOS',
    layout: 'MODAL',
    nodeId: '3237:429793',
    size: _mobileFrame,
    page: _modalPage(),
  ),
  _variant(
    value: 'PAGE',
    platform: 'IOS',
    layout: 'PAGE',
    nodeId: '3008:112364',
    size: _mobileFrame,
    page: _pagePage(inline: false),
  ),
  _variant(
    value: 'RIGHT_DRAWER',
    platform: 'DESKTOP',
    layout: 'RIGHT_DRAWER',
    nodeId: '3105:3020',
    size: _desktopFrame,
    page: _drawerPage(inline: true),
  ),
];

/// The Figma variants of the page, one captioned cell each.
Widget _variantsGrid() => VariantsGrid(
  sections: [
    VariantSection(
      title: 'platform',
      cells: [
        for (final variant in _platformVariants)
          VariantCell(caption: variant.caption, child: _variantFrame(variant)),
      ],
    ),
    VariantSection(
      title: 'layout',
      cells: [
        for (final variant in _layoutVariants)
          VariantCell(caption: variant.caption, child: _variantFrame(variant)),
      ],
    ),
  ],
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (_, _, _) => _variantsGrid(),
);

const _defaultState = SampleText(th: 'ปกติ', en: 'Default');
const _defaultCue = SampleText(
  th: 'พื้นที่ของหน้าวางครบ ไม่มีชั้นทับ',
  en: 'The page areas show with no layer over them',
);
const _loadingState = SampleText(th: 'กำลังโหลด', en: 'Loading');
const _loadingCue = SampleText(
  th: 'ชั้นที่มีป้าย loading layer ครอบทั้งหน้า',
  en: 'A layer labeled loading layer covers the whole page',
);

final _pageStates = [
  const AccessibilityState(
    name: _defaultState,
    cue: _defaultCue,
    build: _sample,
  ),
  const AccessibilityState(
    name: _loadingState,
    cue: _loadingCue,
    build: _loadingSample,
  ),
];

/// The drawer opens by a swipe from the page edge.
const _drawerSwipe = GestureAlternative(
  gesture: SampleText(
    th: 'ปัดจากขอบหน้าเพื่อเปิดลิ้นชัก',
    en: 'Swipe from the page edge to open a drawer',
  ),
  alternative: SampleText(
    th:
        'แตะปุ่มเมนูที่เรียกตัวควบคุมของหน้า; ปิดด้วยการแตะฉากหลัง หรือแตะปุ่มปิด'
        'ของลิ้นชักเต็มความกว้าง',
    en:
        'tap a menu button that calls the page controller; close with a tap '
        'on the scrim or on the close button of a full-width drawer',
  ),
);

/// A side pane's divider resizes the pane by a drag.
const _sideDividerDrag = GestureAlternative(
  gesture: SampleText(
    th: 'ลากตัวแบ่งของช่องด้านข้างเพื่อปรับขนาด',
    en: "Drag a side pane's divider",
  ),
  alternative: SampleText(
    th:
        'แตะตัวแบ่ง แล้วแตะปุ่มขยับปุ่มใดปุ่มหนึ่ง; แตะสองครั้งที่ตัวแบ่งเพื่อกลับ'
        'ไปขนาดเริ่มต้น',
    en:
        'tap the divider, then tap a step button; double tap the divider for '
        'the default size',
  ),
);

const _openDrawer = SampleText(th: 'เปิดลิ้นชัก', en: 'Open the drawer');

/// The sample page with a controller that opens its start drawer each time
/// [triggered] flips.
class _DrawerStage extends StatefulWidget {
  const _DrawerStage({required this.triggered});

  final bool triggered;

  @override
  State<_DrawerStage> createState() => _DrawerStageState();
}

class _DrawerStageState extends State<_DrawerStage> {
  final _controller = PageLayoutController();

  @override
  void didUpdateWidget(_DrawerStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.triggered == widget.triggered) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _controller.openLeft();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    height: _height,
    child: PageLayout(
      controller: _controller,
      header: const StratumSlot(name: 'header'),
      left: const StratumSlot(name: 'left'),
      body: const StratumSlot(name: 'body'),
      footer: const StratumSlot(name: 'footer'),
    ),
  );
}

/// The Reduced motion trigger: the start drawer opens on each press.
final _drawerTrigger = MotionTrigger(
  label: _openDrawer,
  build: (context, triggered) => _DrawerStage(triggered: triggered),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _sample,
    motionTrigger: _drawerTrigger,
    states: _pageStates,
    gestureAlternatives: const [_drawerSwipe, _sideDividerDrag],
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _savingLabel = SampleText(
  th: 'กำลังบันทึกการเปลี่ยนแปลง',
  en: 'Saving your changes',
);

const _foodScenario = 'Food delivery: checkout with the pay bar';
const _chatScenario = 'Chat: conversation with the message composer';
const _bankScenario = 'Banking: home with bottom navigation';
const _cartScenario = 'Shopping: order list with a floating checkout bar';

const _checkoutTitle = SampleText(th: 'ตะกร้าของคุณ', en: 'Your basket');
const _orderLines = [
  SampleText(th: 'ข้าวมันไก่ต้ม x2  ฿100', en: 'Boiled chicken rice x2  ฿100'),
  SampleText(th: 'น้ำเก๊กฮวย x1  ฿25', en: 'Chrysanthemum tea x1  ฿25'),
  SampleText(th: 'ค่าจัดส่ง  ฿15', en: 'Delivery fee  ฿15'),
];
const _payTotal = SampleText(th: 'รวมทั้งหมด ฿140', en: 'Total ฿140');
const _payButtonPart = 'pay button';
const _payingLabel = SampleText(
  th: 'กำลังชำระเงิน',
  en: 'Processing your payment',
);

const _chatName = SampleText(th: 'ร้านกาแฟบ้านสวน', en: 'Baan Suan Coffee');

/// One chat message of the chat scene and whether the customer sent it.
class _ChatMessage {
  const _ChatMessage(this.text, {this.fromCustomer = false});

  final SampleText text;
  final bool fromCustomer;
}

const _chatMessages = [
  _ChatMessage(
    SampleText(th: 'ออเดอร์พร้อมรับแล้วค่ะ', en: 'Your order is ready'),
  ),
  _ChatMessage(
    SampleText(
      th: 'ขอบคุณครับ ไปถึงสิบนาที',
      en: 'Thanks, I arrive in ten minutes',
    ),
    fromCustomer: true,
  ),
  _ChatMessage(
    SampleText(
      th: 'ได้เลยค่ะ เก็บไว้ให้นะคะ',
      en: 'Sure, we will keep it for you',
    ),
  ),
];
const _composerPart = 'message composer';

const _bankGreeting = SampleText(th: 'สวัสดี คุณสมศรี', en: 'Hello, Somsri');
const _bankBalance = SampleText(
  th: 'ยอดเงินคงเหลือ ฿48,250',
  en: 'Balance ฿48,250',
);
const _bankRecent = [
  SampleText(th: 'ร้านสะดวกซื้อ  -฿85', en: 'Corner shop  -฿85'),
  SampleText(th: 'เงินเดือน  +฿32,000', en: 'Salary  +฿32,000'),
];
const _bottomNavPart = 'bottom navigation';

/// [page] on a phone-sized height, taller as the text grows.
Widget _pageScene(BuildContext context, PageLayout page) =>
    fixedBox(height: _height * sceneTextScale(context), child: page);

/// A page body of [children] that scrolls, as a page body does.
Widget _pageBody(BuildContext context, List<Widget> children) => ColumnLayout(
  scroll: const Scroll(),
  crossAxisAlignment: CrossAxisAlignment.start,
  gap: context.theme.space.sm,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: children,
);

Widget _foodScene(BuildContext context) => _pageScene(
  context,
  PageLayout(
    loading: true,
    loadingLabel: _payingLabel.of(context),
    header: Builder(
      builder: (context) => Padding(
        padding: EdgeInsets.all(context.theme.space.md),
        child: Text(_checkoutTitle.of(context)),
      ),
    ),
    body: Builder(
      builder: (context) => _pageBody(context, [
        for (final line in _orderLines) Text(line.of(context)),
      ]),
    ),
    bottom: Builder(
      builder: (context) => RowLayout(
        gap: context.theme.space.md,
        style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
        children: [
          Flexible(child: Text(_payTotal.of(context))),
          const Flexible(child: StratumSlot(name: _payButtonPart)),
        ],
      ),
    ),
  ),
);

Widget _chatScene(BuildContext context) => _pageScene(
  context,
  PageLayout(
    header: Builder(
      builder: (context) => RowLayout(
        gap: context.theme.space.sm,
        style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
        children: [
          const Icon(PhosphorIconsRegular.chat),
          Flexible(child: Text(_chatName.of(context))),
        ],
      ),
    ),
    body: Builder(
      builder: (context) => _pageBody(context, [
        for (final message in _chatMessages)
          Align(
            alignment: message.fromCustomer
                ? AlignmentDirectional.centerEnd
                : AlignmentDirectional.centerStart,
            child: ContainerLayout(
              style: WidgetStyle(
                padding: EdgeInsets.all(context.theme.space.sm),
                backgroundColor: message.fromCustomer
                    ? context.theme.color.background.color.sky
                    : context.theme.color.background.color.gray,
              ),
              child: Text(message.text.of(context)),
            ),
          ),
      ]),
    ),
    footer: const StratumSlot(name: _composerPart),
  ),
);

Widget _bankScene(BuildContext context) => _pageScene(
  context,
  PageLayout(
    header: Builder(
      builder: (context) => RowLayout(
        gap: context.theme.space.sm,
        style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
        children: [
          const Icon(PhosphorIconsRegular.wallet),
          Flexible(child: Text(_bankGreeting.of(context))),
        ],
      ),
    ),
    body: Builder(
      builder: (context) => _pageBody(context, [
        Text(_bankBalance.of(context)),
        for (final item in _bankRecent) Text(item.of(context)),
      ]),
    ),
    bottom: const StratumSlot(name: _bottomNavPart),
  ),
);

const _cartTitle = SampleText(th: 'คำสั่งซื้อของฉัน', en: 'My orders');
const _cartNotice = SampleText(
  th: 'แจ้งเตือนสถานะการจัดส่ง',
  en: 'Notify me about delivery',
);
const _cartNoticeMessage = SampleText(
  th: 'พัสดุของคุณออกจากคลังแล้ว',
  en: 'Your parcel has left the warehouse',
);
const _cartCheckout = SampleText(th: 'ชำระเงิน', en: 'Check out');
const _cartRows = 12;
const _cartRow = SampleText(th: 'รายการสั่งซื้อ', en: 'Order');

Widget _cartScene(BuildContext context) => StratumToastHost(
  child: Builder(
    builder: (context) => _pageScene(
      context,
      PageLayout(
        header: Builder(builder: _cartHeader),
        body: Builder(builder: _cartBody),
        bottom: Builder(builder: _cartBottom),
      ),
    ),
  ),
);

Widget _cartHeader(BuildContext context) => Padding(
  padding: EdgeInsets.all(context.theme.space.md),
  child: Text(_cartTitle.of(context)),
);

Widget _cartBody(BuildContext context) => _pageBody(context, [
  StratumButton(
    label: _cartNotice.of(context),
    style: StratumButtonStyle.outline,
    onPressed: () => context.showToast(message: _cartNoticeMessage.of(context)),
  ),
  for (var i = 1; i <= _cartRows; i++) Text('${_cartRow.of(context)} $i'),
]);

Widget _cartBottom(BuildContext context) => StratumBottomActions(
  primaryButton: StratumButton(
    label: _cartCheckout.of(context),
    onPressed: () {},
  ),
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(
      name: _foodScenario,
      scene: _foodScene,
      needsWholeStage: true,
    ),
    ExampleScenario(
      name: _chatScenario,
      scene: _chatScene,
      needsWholeStage: true,
    ),
    ExampleScenario(
      name: _bankScenario,
      scene: _bankScene,
      needsWholeStage: true,
    ),
    ExampleScenario(
      name: _cartScenario,
      scene: _cartScene,
      needsWholeStage: true,
    ),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
