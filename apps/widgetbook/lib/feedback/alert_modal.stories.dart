import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/custom_scroll_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/show_modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/wrap_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/alert_modal/stratum_alert_modal_align.dart';
import 'package:flutter_stratum_ui/src/components/common/model/bottom_actions/stratum_bottom_actions_position.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/illustration/stratum_illustration_name.dart';
import 'package:flutter_stratum_ui/src/components/common/model/modal_layout/modal_layout_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/step/stratum_step_status.dart';
import 'package:flutter_stratum_ui/src/components/common/model/step/stratum_step_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_input/stratum_text_input_right_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/responsive/device_window.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/toggle/left_toggle.dart';
import 'package:flutter_stratum_ui/src/components/control/toggle/toggle_group.dart';
import 'package:flutter_stratum_ui/src/components/display/illustration/stratum_illustration.dart';
import 'package:flutter_stratum_ui/src/components/display/step/step.dart';
import 'package:flutter_stratum_ui/src/components/display/step/steps.dart';
import 'package:flutter_stratum_ui/src/components/feedback/modal/alert_modal.dart';
import 'package:flutter_stratum_ui/src/components/feedback/modal/show_alert_modal.dart';
import 'package:flutter_stratum_ui/src/components/form/file_uploader/drop_zone.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/text_input.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../kit/accessibility_scenarios.dart';
import '../kit/callback_report.dart';
import '../kit/docs/catalog_docs.dart';
import '../kit/docs/catalog_usage.dart';
import '../kit/docs/stratum_docs.dart';
import '../kit/docs/usage_example.dart';
import '../kit/example_gallery.dart';
import '../kit/example_scenario.dart';
import '../kit/playground_frame.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/slot_preset.dart';
import '../kit/style_presets.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'alert_modal_knobs.dart';
import 'message_knobs.dart';

part 'alert_modal.stories.g.dart';
part 'alert_modal.stories.usage.g.dart';

@UsageExample.run()
void _example(BuildContext context) => showAlertModal<bool>(
  context,
  useRootNavigator: false,
  builder: (modalContext) => StratumAlertModal(
    title: 'Delete this file?',
    description: 'You cannot undo this.',
    feedbackState: FeedbackState.negative,
    primaryButton: StratumButton(
      label: 'Delete',
      style: StratumButtonStyle.destructive,
      onPressed: () => Navigator.of(modalContext).pop(true),
    ),
    secondaryButton: StratumButton(
      label: 'Cancel',
      onPressed: () => Navigator.of(modalContext).pop(false),
    ),
  ),
);

@UsageExample.run()
void _acknowledge(BuildContext context) => showAlertModal<void>(
  context,
  useRootNavigator: false,
  builder: (modalContext) => StratumAlertModal(
    title: 'Payment declined',
    description: 'Your bank refused the card. Try another card.',
    feedbackState: FeedbackState.warning,
    primaryButton: StratumButton(
      label: 'Change card',
      onPressed: () => Navigator.of(modalContext).pop(),
    ),
  ),
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=40002547-380884',
  ),
  usage: _$usage,
  dos: [
    'Open it through showAlertModal before a destructive or irreversible '
        'action, or for an outcome that blocks the next step.',
    'Label the primary button with the verb of the title, such as "Delete", '
        'and give a destructive alert a "Cancel" secondary button.',
    'While the action runs, keep the alert open and loading; close it on '
        'success, and show a failure in the same alert.',
  ],
  donts: [
    'Use it for inputs, a list, or more than one decision; use ModalLayout.',
    'Use it for a status that stays on the page; use the alert.',
    'Open a second alert over an open one.',
  ],
  accessibility: [
    'A screen reader reads it as an alert dialog named by the title, then the '
        'description; the graphic is hidden.',
    'Focus starts on the primary button, or on the secondary one when the '
        'primary is destructive.',
    'Esc and back close it with no result; while loading nothing does.',
    'Buttons that do not fit one row stack at full width.',
  ],
);

const meta = Meta(StratumAlertModal.new, argsType: AlertModalKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Alert modal',
  path: CatalogSection.feedback.label,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// The frame width of the Figma content and actions variants.
const _cellWidth = 420.0;

/// The frame widths of the Figma sheet styles and of the centered style.
const _sheetWidth = 380.0;
const _centerWidth = 1200.0;

/// The height of the drawn illustration's slot.
const _illustrationSize = Size(256, 194);

const _primaryLabel = SampleText(th: 'ลบ', en: 'Delete');
const _secondaryLabel = SampleText(th: 'ยกเลิก', en: 'Cancel');
const _tertiaryLabel = SampleText(th: 'ดูรายละเอียด', en: 'View details');
const _failedTitle = SampleText(th: 'ลบไฟล์ไม่สำเร็จ', en: 'Delete failed');
const _failedBody = SampleText(
  th: 'ตรวจสอบการเชื่อมต่อแล้วลองอีกครั้ง',
  en: 'Check your connection and try again.',
);
const _figmaButton = SampleText(th: 'ปุ่ม', en: 'Button');
const _busyLabel = SampleText(th: 'กำลังลบ', en: 'Deleting');

StratumButton _button(
  BuildContext context,
  SampleText label, {
  VoidCallback? onPressed,
  StratumButtonStyle? style,
}) => StratumButton(
  label: label.of(context),
  style: style,
  onPressed: onPressed ?? () {},
);

Preset<StratumButton> _buttonPreset(
  String name,
  SampleText label, [
  StratumButtonStyle? style,
]) => Preset(
  label.en,
  (context) => _button(
    context,
    label,
    style: style,
    onPressed: reportCallback(context, name),
  ),
);

final _titles = <RequiredPreset<String>>[
  RequiredPreset('Short', (context) => blockFigmaText.title.of(context)),
  RequiredPreset('Long', (context) => SampleTexts.message.of(context)),
];

final _descriptions = <RequiredPreset<String>>[
  RequiredPreset('Long', (context) => blockFigmaText.description.of(context)),
  RequiredPreset('Short', (context) => _failedBody.of(context)),
];

final _primaryButtons = <Preset<StratumButton>>[
  _buttonPreset('primaryButton', _primaryLabel, StratumButtonStyle.destructive),
  _buttonPreset('primaryButton', const SampleText(th: 'ยืนยัน', en: 'Confirm')),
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

final _loadingLabels = <Preset<String>>[
  const Preset.none(),
  Preset('Deleting', (context) => _busyLabel.of(context)),
];

final _customStyles = <Preset<ModalLayoutCustomStyle>>[
  const Preset.none(),
  Preset('Card', (context) {
    final card = stylePreset('Card').build(context);
    return ModalLayoutCustomStyle(body: card);
  }),
];

/// A fresh set of knobs: one per constructor param, in constructor order,
/// then the helper knob.
AlertModalKnobsArgs _knobs() => AlertModalKnobsArgs(
  title: requiredPresetKnob('title', _titles),
  description: requiredPresetKnob('description', _descriptions),
  primaryButton: presetKnob('primaryButton', _primaryButtons),
  secondaryButton: presetKnob('secondaryButton', _secondaryButtons),
  tertiaryButton: presetKnob('tertiaryButton', _tertiaryButtons),
  loadingLabel: presetKnob('loadingLabel', _loadingLabels),
  customStyle: presetKnob('customStyle', _customStyles),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
AlertModalKnobsArgs _fixedKnobs() => AlertModalKnobsArgs.fixed(
  title: _titles.first,
  description: _descriptions.first,
  primaryButton: _primaryButtons.first,
  secondaryButton: _secondaryButtons.first,
  tertiaryButton: _tertiaryButtons.first,
  loadingLabel: _loadingLabels.first,
  customStyle: _customStyles.first,
);

/// The alert the Playground builds from [args], drawn inline or in a route.
StratumAlertModal _playgroundAlert(
  BuildContext context,
  AlertModalKnobsArgs args,
) {
  final illustration = slotFor(
    context,
    args.illustration,
    name: 'illustration',
  );
  return StratumAlertModal(
    title: args.changedText
        ? _failedTitle.of(context)
        : args.title.valueOf(context),
    description: args.changedText
        ? _failedBody.of(context)
        : args.description.valueOf(context),
    content: slotFor(context, args.content, name: 'content'),
    // The alert takes one of the two; the illustration wins.
    icon: illustration == null
        ? slotFor(context, args.icon, name: 'icon')
        : null,
    illustration: illustration,
    showGraphic: args.showGraphic,
    align: args.align,
    primaryButton: args.primaryButton.build(context),
    secondaryButton: args.secondaryButton.build(context),
    tertiaryButton: args.tertiaryButton.build(context),
    actions: slotFor(context, args.actions, name: 'actions'),
    loadingLabel: args.loadingLabel.build(context),
    showLoadingLabel: args.showLoadingLabel,
    actionsPosition: args.actionsPosition,
    showClose: args.showClose,
    dismissOnTapOutside: args.dismissOnTapOutside,
    layoutSize: args.layoutSize,
    feedbackState: args.feedbackState,
    loading: args.loading,
    themeMode: args.themeMode,
    customStyle: args.customStyle.build(context),
  );
}

/// A show call the stage can run; every one takes the same two arguments here.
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
  _Call('showAlertModal', showAlertModal<void>),
  _Call('showCenterModal', showCenterModal<void>),
  _Call('showFloatModal', showFloatModal<void>),
  _Call('showSheetModal', showSheetModal<void>),
];

/// Builds the screen of a [_RouteStage]; [open] runs a show call.
typedef _StageScreen = Widget Function(
  BuildContext context,
  void Function(_ShowCall show) open,
);

/// A screen on a navigator of its own, so the route and its loading layer draw
/// inside the stage instead of over the catalog.
///
/// The open route rebuilds with the stage, so a knob reaches it. A flip of
/// [triggered] opens `showAlertModal`.
class _RouteStage extends StatefulWidget {
  const _RouteStage({
    required this.screen,
    required this.alert,
    this.triggered = false,
  });

  final _StageScreen screen;

  /// The content of the route a show call opens.
  final WidgetBuilder alert;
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
      if (mounted && stage != null) _open(stage, showAlertModal<void>);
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
        builder: (context, _) => widget.alert(context),
      ),
    ).whenComplete(() => _isOpen = false);
  }
}

/// The inline alert, centered on the stage as a layout of the window's style,
/// with the close button the route would give it.
Widget _playgroundPreview(
  BuildContext context,
  Widget child,
  AlertModalKnobsArgs args,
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
      alert: (route) => _playgroundAlert(route, args),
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
  builder: _playgroundAlert,
);

/// [alert] inline as a layout of [style], with the close button a route draws.
///
/// The width is loose, so the close button stays on the card.
Widget _inline(
  Widget alert, {
  ModalLayoutStyle style = ModalLayoutStyle.modal,
}) => Align(
  alignment: Alignment.topCenter,
  heightFactor: 1,
  child: ModalLayoutScope(style: style, onDismiss: () {}, child: alert),
);

Widget _illustrationSlot() => StratumSlot(
  name: 'illustration',
  width: _illustrationSize.width,
  height: _illustrationSize.height,
);

/// The alert of the Figma default instance, one variant property changed.
StratumAlertModal _figmaAlert(
  BuildContext context, {
  FeedbackState? feedbackState,
  Widget? content,
  Widget? illustration,
  StratumAlertModalAlign align = StratumAlertModalAlign.center,
  StratumBottomActionsPosition actionsPosition =
      StratumBottomActionsPosition.horizontal,
  Widget? actions,
}) => StratumAlertModal(
  title: blockFigmaText.title.of(context),
  description: blockFigmaText.description.of(context),
  feedbackState: feedbackState,
  content: content,
  illustration: illustration,
  align: align,
  actionsPosition: actionsPosition,
  actions: actions,
  primaryButton: _button(context, _figmaButton),
  secondaryButton: _button(context, _figmaButton),
);

/// [child] at the Figma frame [width], or at the stage's own where that is
/// narrower, so a centered card never sits past the edge of the stage.
Widget _framed(double width, Widget child) => Builder(
  builder: (context) => ContainerLayout(
    style: WidgetStyle(
      width: math.min(width, MediaQuery.sizeOf(context).width),
    ),
    child: child,
  ),
);

/// One Figma variant at its frame width, or the stage's.
VariantCell _cell(
  String caption,
  StratumAlertModal alert, {
  ModalLayoutStyle style = ModalLayoutStyle.modal,
  double width = _cellWidth,
}) => VariantCell(
  caption: caption,
  child: _framed(width, _inline(alert, style: style)),
);

const _styles = [
  ('CENTER', '40002547:381038', ModalLayoutStyle.modal, _centerWidth),
  ('FLOAT', '40002547:381024', ModalLayoutStyle.float, _sheetWidth),
  (
    'BOTTOM_SHEET',
    '40002547:381027',
    ModalLayoutStyle.bottomSheet,
    _sheetWidth,
  ),
];

/// The node id of each content variant, by kind, graphic, and align.
const _contentNodes = [
  (
    FeedbackState.positive,
    '🟢 POSITIVE',
    ['55955:97446', '55955:97189', '55955:97539', '55955:97533'],
  ),
  (
    FeedbackState.warning,
    '🟡 WARNING',
    ['55955:97452', '55955:97308', '55955:97551', '55955:97545'],
  ),
  (
    FeedbackState.negative,
    '🔴 NEGATIVE',
    ['55955:97458', '55955:97314', '55955:97563', '55955:97557'],
  ),
  (
    FeedbackState.info,
    '🔵 INFO',
    ['55955:97464', '55955:97325', '55955:97575', '55955:97569'],
  ),
];

/// The order of each kind's node ids in [_contentNodes].
const _contentLooks = [
  ('ICON', 'CENTER', false, StratumAlertModalAlign.center),
  ('ICON', 'LEFT', false, StratumAlertModalAlign.start),
  ('ILLUSTRATION', 'CENTER', true, StratumAlertModalAlign.center),
  ('ILLUSTRATION', 'LEFT', true, StratumAlertModalAlign.start),
];

const _positions = [
  ('← LEFT', '55955:97067', StratumBottomActionsPosition.start),
  ('→ RIGHT', '55955:97066', StratumBottomActionsPosition.end),
  ('CENTER', '56656:3215', StratumBottomActionsPosition.center),
  ('HORIZONTAL', '55955:97065', StratumBottomActionsPosition.horizontal),
  ('VERTICAL', '55955:97064', StratumBottomActionsPosition.vertical),
];

/// One cell per Figma variant: the styles, the content, and the actions.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    VariantSection(
      title: 'style',
      cells: [
        for (final (name, node, style, width) in _styles)
          _cell(
            '🕶️ style=$name · $node',
            _figmaAlert(context),
            style: style,
            width: width,
          ),
      ],
    ),
    VariantSection(
      title: 'type, graphic, align',
      cells: [
        for (final (kind, type, nodes) in _contentNodes)
          for (final (index, (graphic, side, illustrated, align))
              in _contentLooks.indexed)
            _cell(
              '🔖 type=$type, 🏞️ graphic=$graphic, 📍 align=$side · '
              '${nodes[index]}',
              _figmaAlert(
                context,
                feedbackState: kind,
                align: align,
                illustration: illustrated ? _illustrationSlot() : null,
              ),
            ),
        _cell(
          '🔖 type=SLOT, 🏞️ graphic=ICON, 📍 align=CENTER · 55955:97407',
          _figmaAlert(context, content: const StratumSlot(name: 'content')),
        ),
      ],
    ),
    VariantSection(
      title: 'position',
      cells: [
        for (final (name, node, position) in _positions)
          _cell(
            '📍 position=$name · $node',
            _figmaAlert(context, actionsPosition: position),
          ),
        _cell(
          '📍 position=HORIZONTAL_RESPONSIVE',
          _figmaAlert(
            context,
            actionsPosition: StratumBottomActionsPosition.horizontalResponsive,
          ),
        ),
        _cell(
          '📍 position=SLOT · 55959:96768',
          _figmaAlert(context, actions: const StratumSlot(name: 'actions')),
        ),
      ],
    ),
  ],
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _playgroundAlert,
  setup: (context, _, _) => _variantsGrid(context),
);

/// The alert of the Accessibility scenarios, bare as a route takes it.
StratumAlertModal _sampleAlert(
  BuildContext context, {
  FeedbackState? feedbackState,
}) => StratumAlertModal(
  title: blockFigmaText.title.of(context),
  description: _failedBody.of(context),
  feedbackState: feedbackState,
  primaryButton: _button(context, _primaryLabel),
  secondaryButton: _button(context, _secondaryLabel),
);

/// [_sampleAlert] inline, with its close button.
Widget _sample(BuildContext context) => _inline(_sampleAlert(context));

const _kindNames = {
  FeedbackState.info: SampleText(th: 'ข้อมูล', en: 'Info'),
  FeedbackState.negative: SampleText(th: 'ผิดพลาด', en: 'Error'),
  FeedbackState.warning: SampleText(th: 'คำเตือน', en: 'Warning'),
  FeedbackState.positive: SampleText(th: 'สำเร็จ', en: 'Success'),
};

const _kindCues = {
  FeedbackState.info: SampleText(
    th: 'ตัวอักษร i ในวงกลม',
    en: 'A letter i in a circle',
  ),
  FeedbackState.negative: SampleText(
    th: 'เครื่องหมายตกใจในสามเหลี่ยม',
    en: 'An exclamation mark in a triangle',
  ),
  FeedbackState.warning: SampleText(
    th: 'เครื่องหมายตกใจในสี่เหลี่ยมข้าวหลามตัด',
    en: 'An exclamation mark in a diamond',
  ),
  FeedbackState.positive: SampleText(th: 'เครื่องหมายถูก', en: 'A check mark'),
};

const _openAlert = SampleText(th: 'เปิดกล่องแจ้งเตือน', en: 'Open the alert');

const _sheetDrag = GestureAlternative(
  gesture: SampleText(th: 'ลากแผ่นลงเพื่อปิด', en: 'Drag the sheet down'),
  alternative: SampleText(
    th: 'แตะที่จับของแผ่น หรือกด Esc',
    en: 'tap the sheet handle, or press Esc',
  ),
);

/// The Reduced motion trigger: the alert opens on each press.
final _alertTrigger = MotionTrigger(
  label: _openAlert,
  build: (context, triggered) => _RouteStage(
    triggered: triggered,
    alert: _sampleAlert,
    screen: (context, _) => _sample(context),
  ),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _sample,
    motionTrigger: _alertTrigger,
    states: [
      for (final kind in FeedbackState.values)
        AccessibilityState(
          name: _kindNames[kind]!,
          cue: _kindCues[kind]!,
          build: (context) =>
              _inline(_sampleAlert(context, feedbackState: kind)),
        ),
    ],
    gestureAlternatives: const [_sheetDrag],
  ),
  args: _fixedKnobs(),
  builder: _playgroundAlert,
  setup: accessibilitySetup,
);

const _addedTitle = SampleText(
  th: 'เพิ่ม Stratum แล้ว',
  en: 'Stratum has been added',
);
const _addedBody = SampleText(
  th: 'ตอนนี้ใช้นิติบุคคลนี้จ้างงานได้อย่างถูกต้องตามกฎหมายแล้ว',
  en: 'You can now use this legal entity to hire talent compliantly.',
);
const _checklist = SampleText(
  th: 'ดูรายการเตรียมความพร้อม',
  en: 'View Onboarding Checklist',
);
const _addCompany = SampleText(
  th: 'เพิ่มบริษัทอื่น',
  en: 'Add Another Company',
);
const _removeTitle = SampleText(
  th: 'ลบ 5 รายการออกจากลิสต์',
  en: 'Remove 5 records from list',
);
const _removeBody = SampleText(
  th: 'แน่ใจไหม การลบรายการจะลบข้อมูลคุณลักษณะในลิสต์ไปด้วย',
  en:
      'Are you sure? Removing records will also delete their list attribute '
      'data.',
);
const _removeAction = SampleText(th: 'ลบออกจากลิสต์', en: 'Remove from list');
const _accessTitle = SampleText(
  th: 'อนุญาตให้เข้าถึงบัญชี Google',
  en: 'Allow access to your Google Account',
);
const _accessBody = SampleText(
  th: 'เชื่อมต่อบัญชีที่ต้องการ สมาชิกส่วนใหญ่เชื่อมทั้งปฏิทินและอีเมลตั้งแต่แรก',
  en:
      'Please connect your preferred accounts. Most members connect both '
      'calendar and email to start.',
);
const _accounts = [
  SampleText(th: 'Google Calendar', en: 'Google Calendar'),
  SampleText(th: 'Google Email', en: 'Google Email'),
];
const _accountsLabel = SampleText(th: 'บัญชีที่เชื่อมต่อ', en: 'Accounts');
const _accountsNote = SampleText(
  th: 'Figma ไม่วาดป้าย Accounts ของกลุ่ม toggle ป้ายนี้มาจาก toggle group',
  en: 'Figma draws no Accounts label; the toggle group needs one.',
);
const _connect = SampleText(th: 'เชื่อมต่อ', en: 'Connect');
const _publishTitle = SampleText(th: 'เผยแพร่ NFT', en: 'Publish your NFT');
const _publishBody = SampleText(
  th: 'ทำตามขั้นตอนทั้งสี่',
  en: 'Follow the four steps.',
);
const _steps = [
  (
    title: SampleText(th: 'อัปโหลด', en: 'Upload'),
    description: SampleText(
      th: 'อัปโหลดไฟล์สื่อและข้อมูลกำกับทั้งหมดขึ้น IPFS',
      en: 'Uploading of all media assets and metadata to IPFS',
    ),
  ),
  (
    title: SampleText(th: 'สร้าง', en: 'Mint'),
    description: SampleText(
      th: 'ส่งธุรกรรมเพื่อสร้าง NFT',
      en: 'Send transaction to create your NFT',
    ),
  ),
  (
    title: SampleText(th: 'อนุมัติ', en: 'Approve'),
    description: SampleText(
      th: 'ธุรกรรมนี้ทำครั้งเดียวต่อคอลเลกชัน',
      en: 'This transaction is conducted only once per collection',
    ),
  ),
  (
    title: SampleText(th: 'ตั้งขาย', en: 'Put on sale'),
    description: SampleText(
      th: 'ลงนามข้อความเพื่อตั้งราคาคงที่',
      en: 'Sign message to set fixed price',
    ),
  ),
];
const _photoTitle = SampleText(
  th: 'คุณต้องอัปโหลดรูป',
  en: 'You need to upload a photo',
);
const _photoBody = SampleText(
  th: 'ครั้งละไม่เกิน 10 รูป',
  en: 'Maximum of 10 photos at a time',
);
const _dropLabel = SampleText(
  th: 'ลากรูปมาวาง หรือคลิกเพื่ออัปโหลด',
  en: 'Drop photos here or click to upload',
);
const _dropHelper = SampleText(
  th: 'PNG, JPG, WEBP ไม่เกิน 5 MB',
  en: 'PNG, JPG, WEBP, max 5 MB',
);
const _surveyTitle = SampleText(
  th: 'แบบสำรวจของคุณเปิดแล้ว',
  en: 'Your survey is live!',
);
const _surveyBody = SampleText(
  th: 'แชร์ลิงก์ให้ผู้ใช้ ระบบจะบันทึกทุกคำตอบ',
  en: 'Share the link with your users. All responses will be recorded.',
);
const _surveyLink = 'https://stratumkit.com/bmt1VjhrTXV2NEF3fnNpZD...';
const _linkLabel = SampleText(th: 'ลิงก์แบบสำรวจ', en: 'Survey link');
const _copyLabel = SampleText(th: 'คัดลอกลิงก์', en: 'Copy link');

/// The height the Figma frame draws its drop zone at.
const _dropHeight = 168.0;

const _untitledNote = SampleText(
  th: 'Figma ไม่วาดหัวข้อของตัวอย่างนี้ หัวข้อมีไว้ให้โปรแกรมอ่านหน้าจอ',
  en:
      'Figma draws no title here; this one gives screen readers the alert '
      'name.',
);
const _snippetNote = SampleText(
  th: 'ยังไม่มีส่วนประกอบ code snippet และ copy button ใช้ช่องอ่านอย่างเดียวแทน',
  en:
      'Code snippet and copy button are still to come; a read-only field '
      'stands in.',
);

const _illustrationNote = SampleText(
  th: 'ธีมยังไม่มีภาพประกอบ success ใช้ภาพ done แทน',
  en: 'The theme has no success illustration yet; done stands in.',
);

/// The title and description an example draws inside its content, which
/// takes their place.
Widget _heading(
  BuildContext context,
  SampleText title,
  SampleText description, {
  required Widget child,
}) => ColumnLayout(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.stretch,
  gap: context.theme.space.md,
  children: [
    Text(
      title.of(context),
      style: StratumTextStyle.header.s18.colorPrimary.build(context),
    ),
    Text(
      description.of(context),
      style: StratumTextStyle.paragraph.s16.regular.colorPrimary.build(context),
    ),
    child,
  ],
);

/// The two account toggles, which keep their own values.
class _Accounts extends StatefulWidget {
  const _Accounts();

  @override
  State<_Accounts> createState() => _AccountsState();
}

class _AccountsState extends State<_Accounts> {
  final _values = List<bool?>.filled(_accounts.length, true);

  @override
  Widget build(BuildContext context) => StratumToggleGroup(
    groupLabel: _accountsLabel.of(context),
    size: WidgetSize.large,
    children: [
      for (final (index, account) in _accounts.indexed)
        StratumLeftToggle(
          value: _values[index],
          label: account.of(context),
          style: StratumFieldStyle.shaded,
          onChanged: (value) => setState(() => _values[index] = value),
        ),
    ],
  );
}

/// The survey's link in one read-only line with its copy button.
class _LinkField extends StatefulWidget {
  const _LinkField();

  @override
  State<_LinkField> createState() => _LinkFieldState();
}

class _LinkFieldState extends State<_LinkField> {
  final _link = TextEditingController(text: _surveyLink);

  @override
  void dispose() {
    _link.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => StratumTextInput(
    controller: _link,
    label: _linkLabel.of(context),
    readOnly: true,
    size: WidgetSize.large,
    rightItem: StratumTextInputRightItem.icon(
      icon: PhosphorIconsRegular.copy,
      semanticLabel: _copyLabel.of(context),
      onPressed: () =>
          unawaited(Clipboard.setData(ClipboardData(text: _link.text))),
    ),
  );
}

StratumAlertModal _addedExample(BuildContext context) => StratumAlertModal(
  title: _addedTitle.of(context),
  description: _addedBody.of(context),
  illustration: StratumIllustration.decorative(
    StratumIllustrationName.done,
    width: _illustrationSize.width,
    height: _illustrationSize.height,
  ),
  actionsPosition: StratumBottomActionsPosition.vertical,
  primaryButton: _button(context, _checklist),
  secondaryButton: _button(context, _addCompany),
);

StratumAlertModal _removeExample(BuildContext context) => StratumAlertModal(
  title: _removeTitle.of(context),
  description: _removeBody.of(context),
  feedbackState: FeedbackState.info,
  showGraphic: false,
  align: StratumAlertModalAlign.start,
  primaryButton: _button(
    context,
    _removeAction,
    style: StratumButtonStyle.destructive,
  ),
  secondaryButton: _button(context, _secondaryLabel),
);

StratumAlertModal _accessExample(BuildContext context) => StratumAlertModal(
  title: _accessTitle.of(context),
  description: _accessBody.of(context),
  content: _heading(
    context,
    _accessTitle,
    _accessBody,
    child: const _Accounts(),
  ),
  actionsPosition: StratumBottomActionsPosition.start,
  primaryButton: _button(context, _connect, style: StratumButtonStyle.filled),
  secondaryButton: _button(context, _secondaryLabel),
);

StratumAlertModal _publishExample(BuildContext context) => StratumAlertModal(
  title: _publishTitle.of(context),
  description: _publishBody.of(context),
  content: StratumSteps(
    axis: Axis.vertical,
    colored: false,
    size: WidgetSize.large,
    style: StratumStepStyle.number,
    steps: [
      for (final (index, step) in _steps.indexed)
        StratumStep(
          title: step.title.of(context),
          description: step.description.of(context),
          status: index == 0
              ? StratumStepStatus.completed
              : StratumStepStatus.incomplete,
          loading: index == 1,
        ),
    ],
  ),
  secondaryButton: _button(
    context,
    _secondaryLabel,
    style: StratumButtonStyle.shaded,
  ),
);

StratumAlertModal _photoExample(BuildContext context) => StratumAlertModal(
  title: _photoTitle.of(context),
  description: _photoBody.of(context),
  feedbackState: FeedbackState.info,
  showGraphic: false,
  actions: StratumDropZone(
    label: _dropLabel.of(context),
    helperText: _dropHelper.of(context),
    customHeight: _dropHeight,
    onPressed: () {},
  ),
);

StratumAlertModal _surveyExample(BuildContext context) => StratumAlertModal(
  title: _surveyTitle.of(context),
  description: _surveyBody.of(context),
  feedbackState: FeedbackState.positive,
  actions: const _LinkField(),
);

/// One gallery item, with [note] under an example that stands in for a part.
GalleryExample _galleryExample(
  String caption,
  StratumAlertModal Function(BuildContext context) alert, {
  SampleText? note,
}) => (
  caption: caption,
  build: (context) => _framed(
    _cellWidth,
    ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      gap: context.theme.space.sm,
      children: [
        _inline(alert(context)),
        if (note != null) Text(note.of(context)),
      ],
    ),
  ),
);

final $Example = _Story(
  scenarios: [
    ExampleGalleryScenario(
      examples: [
        _galleryExample(
          'An illustration with stacked buttons',
          _addedExample,
          note: _illustrationNote,
        ),
        _galleryExample(
          'A destructive confirm with no graphic, aligned to the start',
          _removeExample,
        ),
        _galleryExample(
          'A permission request with toggles in place of the content',
          _accessExample,
          note: _accountsNote,
        ),
        _galleryExample(
          'Upload progress as vertical steps with one button',
          _publishExample,
          note: _untitledNote,
        ),
        _galleryExample('A photo upload with a drop zone', _photoExample),
        _galleryExample(
          'A published survey with a link to copy',
          _surveyExample,
          note: _snippetNote,
        ),
      ],
    ),
  ],
  args: _fixedKnobs(),
  builder: _playgroundAlert,
  setup: exampleSetup,
);
