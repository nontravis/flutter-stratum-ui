import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/custom_scroll_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/show_modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/wrap_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/bottom_actions/stratum_bottom_actions_position.dart';
import 'package:flutter_stratum_ui/src/components/common/model/illustration/stratum_illustration_name.dart';
import 'package:flutter_stratum_ui/src/components/common/model/marketing_modal/stratum_marketing_modal_position.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_ratio.dart';
import 'package:flutter_stratum_ui/src/components/common/model/modal_close_button/stratum_modal_close_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/modal_layout/modal_layout_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scroll.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/responsive/device_window.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/display/illustration/stratum_illustration.dart';
import 'package:flutter_stratum_ui/src/components/display/image/image.dart';
import 'package:flutter_stratum_ui/src/components/feedback/marketing_modal/marketing_modal.dart';
import 'package:flutter_stratum_ui/src/components/feedback/marketing_modal/show_marketing_modal.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/text_input.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../display/image_knobs.dart' show samplePicturePath;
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
import '../kit/slot_preset.dart';
import '../kit/style_presets.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'marketing_modal_knobs.dart';

part 'marketing_modal.stories.g.dart';
part 'marketing_modal.stories.usage.g.dart';

@UsageExample.run()
void _example(BuildContext context) => showMarketingModal<bool>(
  context,
  useRootNavigator: false,
  builder: (modalContext) => StratumMarketingModal(
    title: 'Upgrade to Premium',
    description: 'Get unlimited projects and priority support.',
    position: StratumMarketingModalPosition.top,
    actionsPosition: StratumBottomActionsPosition.vertical,
    primaryButton: StratumButton(
      label: 'Upgrade now',
      onPressed: () => Navigator.of(modalContext).pop(true),
    ),
    secondaryButton: StratumButton(
      label: 'Maybe later',
      onPressed: () => Navigator.of(modalContext).pop(false),
    ),
  ),
);

@UsageExample.show()
Widget _card(BuildContext context) => StratumMarketingModal(
  title: 'Try shared folders',
  description: 'Work on the same files with your whole team.',
  primaryButton: StratumButton(label: 'Create folder', onPressed: () {}),
  // The card never hides itself: remove it from the page here.
  onClose: () {},
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=40002647-516983',
  ),
  usage: _$usage,
  dos: [
    'Open it through showMarketingModal to announce a feature, prompt an '
        'upgrade, or collect a subscription at a natural pause.',
    'Put it in the page as a card for a promotion that can wait, and remove '
        'it in onClose.',
    'Leave onClose out of an opened one, and its close button closes it; set '
        'it to close the modal yourself.',
    'Label the primary button with a verb and a noun, and the secondary one as '
        'a low-commitment exit such as "Maybe later".',
  ],
  donts: [
    'Use it for an error, a warning, or a system status; use the alert modal '
        'or the alert.',
    'Ask for more than one input field; use ModalLayout.',
    'Add a second primary action.',
  ],
  accessibility: [
    'A screen reader reads an opened one as a dialog named by the title, then '
        'the description; the icon and the illustration are skipped.',
    'Focus starts on the first button, destructive ones last, never on the '
        'text input, and returns to the opener at the close.',
    'A tap on the backdrop, Esc, back, the close button of a centered modal, '
        'and a drag down on a sheet close it with no result.',
    'A card in a page takes no focus and announces nothing.',
  ],
);

const meta = Meta(StratumMarketingModal.new, argsType: MarketingModalKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Marketing modal',
  path: CatalogSection.feedback.label,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The frame widths of the Figma sheet styles.
const _sheetWidth = 380.0;

/// The widths of a centered modal: graphic on top, mark beside the text, and
/// picture beside the text.
const _topWidth = 400.0;
const _besideMarkWidth = 600.0;
const _besideMediaWidth = 800.0;

/// The box of the illustration on top.
const _illustrationSize = Size(256, 194);

/// The Figma component set the Variants captions name.
const _setNode = '40002647:516983';

const _title = SampleText(th: 'ลองฟีเจอร์ใหม่', en: 'Try the new feature');
const _longTitle = SampleText(
  th: 'ทำงานเป็นทีมได้ง่ายกว่าที่เคย',
  en: 'Work together as a team more easily than ever',
);
const _description = SampleText(
  th: 'ในโลกที่สมบูรณ์แบบ เนื้อหาควรสั้น แต่เมื่อต้องอธิบายเพิ่ม ก็จะยาวแบบนี้',
  en:
      'In a perfect world, content stays brief. Yet, when more words are '
      'essential, it unfolds like this.',
);
const _shortDescription = SampleText(
  th: 'ใช้งานได้ทันที',
  en: 'Ready to use today.',
);
const _primaryLabel = SampleText(th: 'เริ่มทดลองใช้', en: 'Start trial');
const _secondaryLabel = SampleText(th: 'ไว้ทีหลัง', en: 'Maybe later');
const _tertiaryLabel = SampleText(th: 'ดูรายละเอียด', en: 'View details');
const _emailLabel = SampleText(th: 'อีเมล', en: 'Email');
const _subscribeLabel = SampleText(th: 'สมัครรับข่าว', en: 'Subscribe');
const _pictureLabel = SampleText(th: 'ชายหาดยามเย็น', en: 'Beach at dusk');

StratumImage _picture(BuildContext context) => StratumImage(
  image: const AssetImage(samplePicturePath),
  semanticLabel: _pictureLabel.of(context),
  ratio: StratumMediaRatio.r16x10,
);

Widget _illustrationSlot() => StratumSlot(
  name: 'illustration',
  width: _illustrationSize.width,
  height: _illustrationSize.height,
);

StratumButton _button(
  BuildContext context,
  SampleText label, {
  VoidCallback? onPressed,
}) => StratumButton(label: label.of(context), onPressed: onPressed ?? () {});

Preset<StratumButton> _buttonPreset(String name, SampleText label) => Preset(
  label.en,
  (context) =>
      _button(context, label, onPressed: reportCallback(context, name)),
);

StratumTextInput _emailField(BuildContext context) => StratumTextInput(
  label: _emailLabel.of(context),
  keyboardType: TextInputType.emailAddress,
  autofillHints: const [AutofillHints.email],
);

final _titles = <RequiredPreset<String>>[
  RequiredPreset('Short', (context) => _title.of(context)),
  RequiredPreset('Long', (context) => _longTitle.of(context)),
];

final _descriptions = <RequiredPreset<String>>[
  RequiredPreset('Long', (context) => _description.of(context)),
  RequiredPreset('Short', (context) => _shortDescription.of(context)),
];

final _media = <Preset<Widget>>[
  const Preset.none(),
  const Preset('Photo', _picture),
];

final _primaryButtons = <Preset<StratumButton>>[
  _buttonPreset('primaryButton', _primaryLabel),
  const Preset.none(),
];

final _secondaryButtons = <Preset<StratumButton>>[
  _buttonPreset('secondaryButton', _secondaryLabel),
  const Preset.none(),
];

final _tertiaryButtons = <Preset<StratumButton>>[
  const Preset.none(),
  _buttonPreset('tertiaryButton', _tertiaryLabel),
];

final _textInputs = <Preset<StratumTextInput>>[
  const Preset.none(),
  const Preset('Email', _emailField),
];

final _closeStyles = <Preset<StratumModalCloseButtonCustomStyle>>[
  const Preset.none(),
  Preset(
    'Large',
    (_) => const StratumModalCloseButtonCustomStyle(side: 56, glyphSide: 28),
  ),
];

final _customStyles = <Preset<ModalLayoutCustomStyle>>[
  const Preset.none(),
  Preset('Card', (context) {
    final card = stylePreset('Card').build(context);
    return ModalLayoutCustomStyle(body: card);
  }),
];

/// A fresh set of knobs: one per constructor param, in constructor order.
MarketingModalKnobsArgs _knobs() => MarketingModalKnobsArgs(
  title: requiredPresetKnob('title', _titles),
  description: requiredPresetKnob('description', _descriptions),
  media: presetKnob('media', _media),
  primaryButton: presetKnob('primaryButton', _primaryButtons),
  secondaryButton: presetKnob('secondaryButton', _secondaryButtons),
  tertiaryButton: presetKnob('tertiaryButton', _tertiaryButtons),
  textInput: presetKnob('textInput', _textInputs),
  closeButtonStyle: presetKnob('closeButtonStyle', _closeStyles),
  customStyle: presetKnob('customStyle', _customStyles),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
MarketingModalKnobsArgs _fixedKnobs() => MarketingModalKnobsArgs.fixed(
  title: _titles.first,
  description: _descriptions.first,
  media: _media.first,
  primaryButton: _primaryButtons.first,
  secondaryButton: _secondaryButtons.first,
  tertiaryButton: _tertiaryButtons.first,
  textInput: _textInputs.first,
  closeButtonStyle: _closeStyles.first,
  customStyle: _customStyles.first,
);

/// The modal the Playground builds from [args], drawn inline or in a route,
/// which [onClose] closes.
StratumMarketingModal _playgroundModal(
  BuildContext context,
  MarketingModalKnobsArgs args, {
  VoidCallback? onClose,
}) {
  final media = args.media.build(context);
  final illustration = media == null
      ? slotFor(context, args.illustration, name: 'illustration')
      : null;
  return StratumMarketingModal(
    title: args.title.valueOf(context),
    description: args.description.valueOf(context),
    content: slotFor(context, args.content, name: 'content'),
    icon: media == null && illustration == null
        ? slotFor(context, args.icon, name: 'icon')
        : null,
    illustration: illustration,
    media: media,
    position: args.position,
    primaryButton: args.primaryButton.build(context),
    secondaryButton: args.secondaryButton.build(context),
    tertiaryButton: args.tertiaryButton.build(context),
    textInput: args.textInput.build(context),
    actions: slotFor(context, args.actions, name: 'actions'),
    actionsPosition: args.actionsPosition,
    showClose: args.showClose,
    closeButtonStyle: args.closeButtonStyle.build(context),
    layoutSize: args.layoutSize,
    themeMode: args.themeMode,
    onClose: () {
      reportCallback(context, 'onClose')();
      onClose?.call();
    },
    customStyle: args.customStyle.build(context),
  );
}

/// A show call the stage can run.
typedef _ShowCall = Future<void> Function(
  BuildContext context, {
  required WidgetBuilder builder,
  bool useRootNavigator,
});

/// A show call with the name its button carries.
class _Call {
  const _Call(this.name, this.show);

  final String name;
  final _ShowCall show;
}

final _calls = [
  _Call('showMarketingModal', showMarketingModal<void>),
  _Call('showCenterModal', showCenterModal<void>),
  _Call('showFloatModal', showFloatModal<void>),
  _Call('showSheetModal', showSheetModal<void>),
];

/// Builds the screen of a [_RouteStage]; [open] runs a show call.
typedef _StageScreen = Widget Function(
  BuildContext context,
  void Function(_ShowCall show) open,
);

/// A screen on a navigator of its own, so the route draws inside the stage
/// instead of over the catalog.
///
/// The open route rebuilds with the stage, so a knob reaches it. A flip of
/// [triggered] opens `showMarketingModal`.
class _RouteStage extends StatefulWidget {
  const _RouteStage({
    required this.screen,
    required this.modal,
    this.triggered = false,
  });

  final _StageScreen screen;

  /// The content of the route a show call opens; its context is the route's.
  final WidgetBuilder modal;
  final bool triggered;

  @override
  State<_RouteStage> createState() => _RouteStageState();
}

class _RouteStageState extends State<_RouteStage> with WidgetsBindingObserver {
  final _navigator = GlobalKey<NavigatorState>();
  final _revision = ValueNotifier(0);
  var _isOpen = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didUpdateWidget(_RouteStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The listeners sit below this widget, so they may be marked here.
    _revision.value++;
    if (oldWidget.triggered == widget.triggered) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final stage = _navigator.currentState?.overlay?.context;
      if (mounted && stage != null) _open(stage, showMarketingModal<void>);
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _revision.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Navigator(
    key: _navigator,
    onGenerateRoute: (_) => PageRouteBuilder<void>(
      pageBuilder: (context, _, _) => ListenableBuilder(
        listenable: _revision,
        builder: (context, _) =>
            widget.screen(context, (show) => _open(context, show)),
      ),
    ),
  );

  /// Pops the stage's open route; false when none is open, so the back goes
  /// on to the catalog, whose navigators never see the stage's routes.
  @override
  Future<bool> didPopRoute() async {
    final navigator = _navigator.currentState;
    if (navigator == null || !navigator.canPop()) return false;
    return navigator.maybePop();
  }

  void _open(BuildContext context, _ShowCall show) {
    if (_isOpen) return;
    _isOpen = true;
    show(
      context,
      useRootNavigator: false,
      builder: (_) => ListenableBuilder(
        listenable: _revision,
        builder: (context, _) => widget.modal(context),
      ),
    ).whenComplete(() => _isOpen = false);
  }
}

/// The inline modal, centered on the stage as a layout of the window's style,
/// with the close button the route would give it.
Widget _playgroundPreview(
  BuildContext context,
  Widget child,
  MarketingModalKnobsArgs args,
) => PlaygroundFrame(
  keepsOutsideRoom: false,
  child: ModalLayoutScope(
    style: resolveModalLayoutStyle(
      null,
      context.windowSize,
      screen: context.deviceWindow.radius,
    ),
    onDismiss: reportCallback(context, 'close'),
    child: Story.defaultSetup(context, child, args),
  ),
);

/// The least height the Playground's preview keeps before the stage scrolls.
const _minPreviewHeight = 200.0;

/// The height of the preview under a button band of [band] px on a [stage] px
/// tall stage.
///
/// It leaves as much room under the preview as the band takes, so the preview
/// sits at the stage's center, while that keeps a usable height; else the
/// preview takes the room below the band, and never less than
/// [_minPreviewHeight].
double _previewHeight(double stage, double band) {
  final mirrored = stage - band * 2;
  return mirrored >= _minPreviewHeight
      ? mirrored
      : math.max(_minPreviewHeight, stage - band);
}

final $Playground = _Story(
  args: _knobs(),
  setup: (context, child, args) => CallbackReport(
    pinned: true,
    child: _RouteStage(
      modal: (route) => _playgroundModal(
        route,
        args,
        onClose: () => Navigator.of(route).pop(),
      ),
      screen: (stage, open) => CustomScrollViewLayout(
        slivers: [
          SliverToBoxAdapter(
            child: WrapLayout(
              gap: stage.theme.space.sm,
              runGap: stage.theme.space.sm,
              style: WidgetStyle(padding: EdgeInsets.all(stage.theme.space.sm)),
              children: [
                for (final call in _calls)
                  StratumButton(
                    label: call.name,
                    size: WidgetSize.small,
                    onPressed: () => open(call.show),
                  ),
              ],
            ),
          ),
          SliverLayoutBuilder(
            builder: (_, constraints) => SliverToBoxAdapter(
              child: SizedBox(
                height: _previewHeight(
                  constraints.viewportMainAxisExtent,
                  constraints.precedingScrollExtent,
                ),
                child: _playgroundPreview(stage, child, args),
              ),
            ),
          ),
        ],
      ),
    ),
  ),
  builder: _playgroundModal,
);

/// The modal of the Figma default instance, one variant property changed.
StratumMarketingModal _figmaModal(
  BuildContext context, {
  StratumMarketingModalPosition position = StratumMarketingModalPosition.start,
  Widget? illustration,
  Widget? media,
}) => StratumMarketingModal(
  title: _title.of(context),
  description: _description.of(context),
  position: position,
  illustration: illustration,
  media: media,
  primaryButton: _button(context, _primaryLabel),
  secondaryButton: _button(context, _secondaryLabel),
  onClose: () {},
);

const _positions = [
  ('← LEFT', StratumMarketingModalPosition.start),
  ('→ RIGHT', StratumMarketingModalPosition.end),
  ('↑ TOP', StratumMarketingModalPosition.top),
];

const _graphics = ['ICON', 'ILLUSTRATION', 'IMAGE_VIDEO'];

/// One card of the position and graphic pairs, at the width its look needs; a
/// narrower window scrolls the cell, so the card keeps that look.
VariantCell _pairCell(
  BuildContext context,
  String graphic,
  String positionName,
  StratumMarketingModalPosition position,
) {
  final width = position == StratumMarketingModalPosition.top
      ? _topWidth
      : graphic == 'IMAGE_VIDEO'
      ? _besideMediaWidth
      : _besideMarkWidth;
  return VariantCell(
    caption: '📍 position=$positionName, 🏞️ graphic=$graphic · $_setNode',
    child: RowLayout(
      scroll: const Scroll(),
      children: [
        ContainerLayout(
          style: WidgetStyle(width: width),
          child: _figmaModal(
            context,
            position: position,
            illustration: graphic == 'ILLUSTRATION'
                ? _illustrationSlot()
                : null,
            media: graphic == 'IMAGE_VIDEO' ? _picture(context) : null,
          ),
        ),
      ],
    ),
  );
}

const _styles = [
  ('CENTER', ModalLayoutStyle.modal, _besideMarkWidth),
  ('FLOAT', ModalLayoutStyle.float, _sheetWidth),
  ('BOTTOM_SHEET', ModalLayoutStyle.bottomSheet, _sheetWidth),
];

/// [modal] as a layout of [style] with the close button a route draws, at the
/// Figma frame [width] or the window's where that is narrower.
Widget _framed(Widget modal, ModalLayoutStyle style, double width) => Builder(
  builder: (context) => ContainerLayout(
    style: WidgetStyle(
      width: math.min(width, MediaQuery.sizeOf(context).width),
    ),
    child: Align(
      alignment: Alignment.topCenter,
      heightFactor: 1,
      child: ModalLayoutScope(style: style, onDismiss: () {}, child: modal),
    ),
  ),
);

Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    VariantSection(
      title: 'position, graphic',
      cells: [
        for (final graphic in _graphics)
          for (final (name, position) in _positions)
            _pairCell(context, graphic, name, position),
      ],
    ),
    VariantSection(
      title: 'style',
      cells: [
        for (final (name, style, width) in _styles)
          VariantCell(
            caption: '🕶️ style=$name · $_setNode',
            child: _framed(_figmaModal(context), style, width),
          ),
      ],
    ),
  ],
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _playgroundModal,
  setup: (context, _, _) => _variantsGrid(context),
);

/// The modal of the Accessibility scenarios, bare as a route takes it.
StratumMarketingModal _sampleModal(BuildContext context) =>
    StratumMarketingModal(
      title: _title.of(context),
      description: _description.of(context),
      primaryButton: _button(context, _primaryLabel),
      secondaryButton: _button(context, _secondaryLabel),
    );

/// [_sampleModal] inline, with its close button.
Widget _sample(BuildContext context) =>
    _framed(_sampleModal(context), ModalLayoutStyle.modal, _besideMarkWidth);

const _openModal = SampleText(th: 'เปิดกล่องโปรโมชัน', en: 'Open the offer');

const _sheetDrag = GestureAlternative(
  gesture: SampleText(th: 'ลากแผ่นลงเพื่อปิด', en: 'Drag the sheet down'),
  alternative: SampleText(
    th: 'แตะฉากหลังหรือที่จับของแผ่น หรือกด Esc',
    en: 'tap the backdrop or the sheet handle, or press Esc',
  ),
);

/// The Reduced motion trigger: the modal opens on each press.
final _modalTrigger = MotionTrigger(
  label: _openModal,
  build: (context, triggered) => _RouteStage(
    triggered: triggered,
    modal: _sampleModal,
    screen: (context, _) => _sample(context),
  ),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _sample,
    motionTrigger: _modalTrigger,
    gestureAlternatives: const [_sheetDrag],
  ),
  args: _fixedKnobs(),
  builder: _playgroundModal,
  setup: accessibilitySetup,
);

const _showOffer = SampleText(th: 'ดูข้อเสนอ', en: 'Show the offer');

const _upgradeTitle = SampleText(
  th: 'ถึงเวลาอัปเกรดแล้ว',
  en: 'Time for an upgrade',
);
const _upgradeBody = SampleText(
  th: 'รับพื้นที่เก็บรูปเพิ่มและเครื่องมือแต่งภาพใหม่',
  en: 'Get more photo storage and new editing tools.',
);
const _upgradeAction = SampleText(th: 'อัปเกรดเลย', en: 'Upgrade now');
const _newsTitle = SampleText(th: 'ติดตาม Stratum', en: 'Subscribe to Stratum');
const _newsBody = SampleText(
  th: 'รับข่าวคอมโพเนนต์ใหม่เดือนละครั้ง',
  en: 'Get news of new components once a month.',
);
const _premiumTitle = SampleText(
  th: 'อัปเกรดเป็น Premium',
  en: 'Upgrade to Premium',
);
const _premiumBody = SampleText(
  th: 'โปรเจกต์ไม่จำกัดและบริการช่วยเหลือแบบเร่งด่วน',
  en: 'Unlimited projects and priority support.',
);
const _folderTitle = SampleText(
  th: 'ลองใช้โฟลเดอร์ร่วม',
  en: 'Try shared folders',
);
const _folderBody = SampleText(
  th: 'ทำงานกับไฟล์เดียวกันได้ทั้งทีม',
  en: 'Work on the same files with your whole team.',
);
const _folderAction = SampleText(th: 'สร้างโฟลเดอร์', en: 'Create folder');
const _homeTitle = SampleText(th: 'หน้าร้านของคุณ', en: 'Your store');
const _showAgain = SampleText(
  th: 'แสดงข้อเสนออีกครั้ง',
  en: 'Show the offer again',
);

/// A button of an opened offer: it reports [label] and closes the route.
StratumButton _offerButton(BuildContext route, SampleText label) {
  final report = reportCallback(route, label.en);
  return _button(
    route,
    label,
    onPressed: () {
      report();
      Navigator.of(route).pop();
    },
  );
}

StratumMarketingModal _upgradeOffer(BuildContext route) =>
    StratumMarketingModal(
      title: _upgradeTitle.of(route),
      description: _upgradeBody.of(route),
      media: _picture(route),
      position: StratumMarketingModalPosition.top,
      actionsPosition: StratumBottomActionsPosition.vertical,
      primaryButton: _offerButton(route, _upgradeAction),
    );

StratumMarketingModal _newsOffer(BuildContext route) => StratumMarketingModal(
  title: _newsTitle.of(route),
  description: _newsBody.of(route),
  icon: const Icon(PhosphorIconsFill.envelopeSimple),
  textInput: _emailField(route),
  primaryButton: _offerButton(route, _subscribeLabel),
);

StratumMarketingModal _premiumOffer(BuildContext route) {
  final upgrade = _offerButton(route, _upgradeAction);
  return StratumMarketingModal(
    title: _premiumTitle.of(route),
    description: _premiumBody.of(route),
    illustration: StratumIllustration.decorative(
      // The catalog theme has no upgrade illustration file; done stands in.
      StratumIllustrationName.done,
      width: _illustrationSize.width,
      height: _illustrationSize.height,
    ),
    position: StratumMarketingModalPosition.top,
    actionsPosition: StratumBottomActionsPosition.vertical,
    primaryButton: StratumButton(
      label: upgrade.label,
      leadingIcon: PhosphorIconsRegular.crown,
      onPressed: upgrade.onPressed,
    ),
    secondaryButton: _offerButton(route, _secondaryLabel),
  );
}

/// An app screen whose button opens [offer] over it.
Widget _offerScene(WidgetBuilder offer) => _RouteStage(
  modal: offer,
  screen: (context, open) => Center(
    child: _button(
      context,
      _showOffer,
      onPressed: () => open(showMarketingModal<void>),
    ),
  ),
);

/// A home page with an offer card that leaves at its close button.
class _StorePage extends StatefulWidget {
  const _StorePage();

  @override
  State<_StorePage> createState() => _StorePageState();
}

class _StorePageState extends State<_StorePage> {
  var _shown = true;

  @override
  Widget build(BuildContext context) => ColumnLayout(
    scroll: const Scroll(),
    crossAxisAlignment: CrossAxisAlignment.stretch,
    gap: context.theme.space.md,
    style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
    children: [
      Semantics(header: true, child: Text(_homeTitle.of(context))),
      if (_shown)
        StratumMarketingModal(
          title: _folderTitle.of(context),
          description: _folderBody.of(context),
          primaryButton: _button(
            context,
            _folderAction,
            onPressed: reportCallback(context, _folderAction.en),
          ),
          onClose: () => setState(() => _shown = false),
        )
      else
        Center(
          child: _button(
            context,
            _showAgain,
            onPressed: () => setState(() => _shown = true),
          ),
        ),
    ],
  );
}

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(
      name: 'Photo app: time for an upgrade',
      scene: (_) => _offerScene(_upgradeOffer),
      needsWholeStage: true,
    ),
    ExampleScenario(
      name: 'News: subscribe to Stratum',
      scene: (_) => _offerScene(_newsOffer),
      needsWholeStage: true,
    ),
    ExampleScenario(
      name: 'Software: upgrade to Premium',
      scene: (_) => _offerScene(_premiumOffer),
      needsWholeStage: true,
    ),
    ExampleScenario(
      name: 'Store: an offer card on the home page',
      scene: (_) => const _StorePage(),
      needsWholeStage: true,
    ),
  ]),
  args: _fixedKnobs(),
  builder: _playgroundModal,
  setup: exampleSetup,
);
