import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_notice.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_placement.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/show_toast.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_host.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_notice.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_plain_look.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../kit/accessibility_scenarios.dart';
import '../kit/callback_report.dart';
import '../kit/docs/catalog_docs.dart';
import '../kit/docs/catalog_usage.dart';
import '../kit/docs/stratum_docs.dart';
import '../kit/docs/usage_example.dart';
import '../kit/docs/usage_stand_ins.dart' show MyHomePage, undoSave;
import '../kit/example_scenario.dart';
import '../kit/playground_frame.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/slot_preset.dart';
import '../kit/style_presets.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'toast_knobs.dart';

part 'toast.stories.g.dart';
part 'toast.stories.usage.g.dart';

/// The slot names the Playground's stand-ins carry.
const _appSlot = 'app';
const _lookSlot = 'app toast look';

/// The text of the trigger beside the app slot.
const _showToastText = SampleText(th: 'แสดงการแจ้งเตือน', en: 'Show toast');

/// Mounts the toast host that a Run example needs above its button.
Widget _toastHost(BuildContext context, Widget child) =>
    StratumToastHost(child: child);

@UsageExample.setup()
Widget _hostApp() => MaterialApp(
  builder: (context, child) => StratumToastHost(child: child!),
  home: MyHomePage(),
);

/// Anywhere below the host:
@UsageExample.run(host: _toastHost)
void _showSaved(BuildContext context) => context.showToast(
  message: 'Saved',
  kind: FeedbackState.positive,
  action: StratumToastAction(label: 'Undo', onPressed: undoSave),
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ/'
    'Design-System-4-by-Nonthawit?node-id=935-17178',
  ),
  usage: _$usage,
  dos: [
    'Mount one host in `MaterialApp.builder`, below the theme application, '
        'so every route shows its notices.',
    'Call `context.dismissAllToasts()` on logout so a notice from the ended '
        'session never reaches the next one.',
    'Give a notice an action when the user may need more than 4 seconds to '
        'act on it.',
  ],
  donts: [
    'Mount a second root host; toastification keeps one wrapper per process.',
    'Put a secret or personal data in `message`; the host shows and '
        'announces it as is.',
    'Use a notice as the only place a result shows; it closes by itself.',
  ],
  accessibility: [
    'The host announces each notice with its kind name and message.',
    'A notice with an action stays open while a screen reader runs; one '
        'without closes after 4 seconds.',
    'Hover, touch, and focus inside a notice pause its close timer.',
    'The focus shortcut moves focus into the newest notice; Esc closes it.',
    'Every kind differs by icon as well as color.',
  ],
);

/// A look the app supplies, stood in as a slot.
Widget _slotLook(BuildContext context, StratumToastNotice notice) =>
    const StratumSlot(name: _lookSlot);

final _builders = <Preset<StratumToastBuilder>>[
  const Preset.none(),
  Preset('Slot look', (context) => _slotLook),
];

final _closeLabels = <Preset<String>>[
  const Preset.none(),
  Preset('Close', (context) => SampleTexts.close.of(context)),
];

const _infoLabel = SampleText(th: 'ข้อมูล', en: 'Info');
const _negativeLabel = SampleText(th: 'ผิดพลาด', en: 'Error');
const _warningLabel = SampleText(th: 'คำเตือน', en: 'Warning');
const _positiveLabel = SampleText(th: 'สำเร็จ', en: 'Success');

/// Each kind's accessible name, in both toolbar languages.
const _kindSamples = {
  FeedbackState.info: _infoLabel,
  FeedbackState.negative: _negativeLabel,
  FeedbackState.warning: _warningLabel,
  FeedbackState.positive: _positiveLabel,
};

final _kindLabels = <Preset<Map<FeedbackState, String>>>[
  const Preset.none(),
  Preset(
    'Sample',
    (context) => {
      for (final MapEntry(:key, :value) in _kindSamples.entries)
        key: value.of(context),
    },
  ),
];

final _focusShortcuts = <Preset<List<SingleActivator>>>[
  const Preset.none(),
  Preset(
    'Ctrl+Shift+N',
    (context) => const [
      SingleActivator(LogicalKeyboardKey.keyN, control: true, shift: true),
    ],
  ),
];

const _shortcutHint = SampleText(
  th: 'กด Ctrl+Shift+N เพื่อไปที่การแจ้งเตือน',
  en: 'Press Ctrl+Shift+N to reach the notice',
);

final _shortcutHints = <Preset<String>>[
  const Preset.none(),
  Preset('Sample', (context) => _shortcutHint.of(context)),
];

final _messages = <RequiredPreset<String>>[
  RequiredPreset('Message', (context) => SampleTexts.message.of(context)),
  RequiredPreset('Label', (context) => SampleTexts.label.of(context)),
];

final _withAction = Preset<StratumToastAction>(
  'With action',
  (context) => StratumToastAction(
    label: SampleTexts.label.of(context),
    onPressed: reportCallback(context, 'onPressed'),
  ),
);

final _actions = <Preset<StratumToastAction>>[const Preset.none(), _withAction];

final _placements = <Preset<StratumToastPlacement>>[
  const Preset.none(),
  for (final corner in StratumToastCorner.values)
    Preset('float ${corner.name}', (context) => StratumToastFloat(corner)),
  for (final edge in StratumToastEdge.values)
    Preset('solid ${edge.name}', (context) => StratumToastSolid(edge)),
];

const meta = Meta(StratumToastHost.new, argsType: ToastKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Toast',
  path: CatalogSection.feedback.label,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// A fresh set of knobs: one per host param, then one per `showToast` param.
ToastKnobsArgs _knobs() => ToastKnobsArgs(
  child: EnumArg<SlotPreset>(
    SlotPreset.slot,
    name: 'child',
    values: SlotPreset.values,
  ),
  builder: presetKnob('builder', _builders),
  closeButtonLabel: presetKnob('closeButtonLabel', _closeLabels),
  kindLabels: presetKnob('kindLabels', _kindLabels),
  focusShortcuts: presetKnob('focusShortcuts', _focusShortcuts),
  focusShortcutHint: presetKnob('focusShortcutHint', _shortcutHints),
  message: requiredPresetKnob('message', _messages),
  action: presetKnob('action', _actions),
  kind: EnumArg<FeedbackState>(
    FeedbackState.info,
    name: 'kind',
    values: FeedbackState.values,
  ),
  placement: presetKnob('placement', _placements),
  customStyle: presetKnob('customStyle', widgetStylePresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
ToastKnobsArgs _fixedKnobs() => ToastKnobsArgs.fixed(
  child: SlotPreset.slot,
  builder: _builders.first,
  closeButtonLabel: _closeLabels.first,
  kindLabels: _kindLabels.first,
  focusShortcuts: _focusShortcuts.first,
  focusShortcutHint: _shortcutHints.first,
  message: _messages.first,
  action: _actions.first,
  kind: FeedbackState.info,
  placement: _placements.first,
  customStyle: widgetStylePresets.first,
);

/// The `Show toast` trigger: one `showToast` call with the knobs' values.
Widget _trigger(BuildContext context, ToastKnobsArgs args) => TextButton(
  onPressed: () => context.showToast(
    message: args.message.valueOf(context),
    action: args.action.build(context),
    kind: args.kind,
    placement: args.placement.build(context),
    customStyle: args.customStyle.build(context),
  ),
  child: Text(_showToastText.of(context)),
);

/// The app the host wraps: the trigger beside the `child` knob's slot.
Widget _app(ToastKnobsArgs args) => Builder(
  builder: (context) => ColumnLayout(
    mainAxisSize: MainAxisSize.min,
    gap: 8,
    children: [
      _trigger(context, args),
      ?slotFor(context, args.child, name: _appSlot),
    ],
  ),
);

/// The whole host, every knob as passed.
StratumToastHost _hostOf(BuildContext context, ToastKnobsArgs args) =>
    StratumToastHost(
      builder: args.builder.build(context),
      closeButtonLabel: args.closeButtonLabel.build(context),
      kindLabels: args.kindLabels.build(context),
      focusShortcuts: args.focusShortcuts.build(context),
      focusShortcutHint: args.focusShortcutHint.build(context),
      child: _app(args),
    );

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumToastHost _frameChild(BuildContext context, ToastKnobsArgs args) =>
    const StratumToastHost(child: SizedBox.shrink());

/// The component of an Accessibility scenario: a host of its own, nested
/// under the scenario's root host; the kit's stage gives it the [Overlay] its
/// notice draws in, under that stage's window size, text scale, and
/// direction.
Widget _frame(BuildContext context) => StratumToastHost(
  child: Builder(builder: (context) => _trigger(context, _fixedKnobs())),
);

/// Shows one notice each time [triggered] flips, from the host above
/// [child].
class _ShowOnTrigger extends StatefulWidget {
  const _ShowOnTrigger({required this.triggered, required this.child});

  final bool triggered;
  final Widget child;

  @override
  State<_ShowOnTrigger> createState() => _ShowOnTriggerState();
}

class _ShowOnTriggerState extends State<_ShowOnTrigger> {
  @override
  void didUpdateWidget(_ShowOnTrigger oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.triggered == widget.triggered) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context
        ..dismissAllToasts()
        ..showToast(message: SampleTexts.message.of(context));
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

const _showNotice = SampleText(
  th: 'แสดงการแจ้งเตือนหนึ่งรายการ',
  en: 'Show a notice',
);

/// The Reduced motion trigger: the page's own frame, with one notice shown on
/// each press of the scenario's button.
final _noticeTrigger = MotionTrigger(
  label: _showNotice,
  build: (context, triggered) => StratumToastHost(
    child: _ShowOnTrigger(
      triggered: triggered,
      child: Builder(builder: (context) => _trigger(context, _fixedKnobs())),
    ),
  ),
);

/// The cue that tells each kind apart without color, as the plain look draws
/// it.
const _kindCues = {
  FeedbackState.info: SampleText(
    th: 'ตัวอักษร i ในวงกลม',
    en: 'A letter i in a circle',
  ),
  FeedbackState.negative: SampleText(
    th: 'เครื่องหมายตกใจในวงกลม',
    en: 'An exclamation mark in a circle',
  ),
  FeedbackState.warning: SampleText(
    th: 'เครื่องหมายตกใจในสามเหลี่ยม',
    en: 'An exclamation mark in a triangle',
  ),
  FeedbackState.positive: SampleText(
    th: 'เครื่องหมายถูกในวงกลม',
    en: 'A check mark in a circle',
  ),
};

/// One state per kind: the plain look of a notice with no action, as the
/// Variants grid draws it.
final _kindStates = [
  for (final MapEntry(:key, :value) in _kindCues.entries)
    AccessibilityState(
      name: _kindSamples[key]!,
      cue: value,
      build: (context) => CallbackReport(
        child: Builder(
          builder: (context) => StratumToastPlainLook(
            notice: _noticeOf(context, key, withAction: false),
          ),
        ),
      ),
    ),
];

/// The notice's only gesture is the swipe that closes it.
const _swipeAlternative = GestureAlternative(
  gesture: SampleText(th: 'ปัดการแจ้งเตือนออก', en: 'Swipe a notice away'),
  alternative: SampleText(
    th: 'กดปุ่มปิด หรือกด Esc เมื่อโฟกัสอยู่ในการแจ้งเตือน',
    en: 'press its close button, or Esc while focus is inside it',
  ),
);

/// One notice that stays where it is drawn: no host, so no timer.
StratumToastNotice _noticeOf(
  BuildContext context,
  FeedbackState kind, {
  required bool withAction,
}) => StratumToastNotice(
  message: SampleTexts.message.of(context),
  kind: kind,
  placement: const StratumToastFloat(StratumToastCorner.bottomCenter),
  insets: EdgeInsets.zero,
  pageSnack: null,
  customStyle: null,
  action: withAction ? _withAction.build(context) : null,
  close: reportCallback(context, 'close'),
  closeLabel: SampleTexts.close.of(context),
  kindLabel: _kindSamples[kind]!.of(context),
);

/// Every [FeedbackState] with and without an action, each a static
/// [StratumToastPlainLook] under its label.
Widget _variantsGrid() => CallbackReport(
  child: Builder(
    builder: (context) => VariantsGrid(
      sections: [
        for (final withAction in [false, true])
          VariantSection(
            title: withAction ? 'with action' : 'plain',
            cells: [
              for (final kind in FeedbackState.values)
                VariantCell(
                  caption: withAction ? '${kind.name} with action' : kind.name,
                  child: StratumToastPlainLook(
                    notice: _noticeOf(context, kind, withAction: withAction),
                  ),
                ),
            ],
          ),
      ],
    ),
  ),
);

const _foodScenario = 'Food delivery - rider is arriving';
const _bankScenario = 'Banking - transfer failed, retry';
const _chatScenario = 'Chat - message sent while offline';

/// The text of the notice each Example scenario shows over its screen.
const toastExampleNotices = {
  _foodScenario: SampleText(
    th: 'ไรเดอร์สมชายใกล้ถึงแล้ว อีก 3 นาที',
    en: 'Rider Somchai is almost there, 3 minutes away',
  ),
  _bankScenario: SampleText(
    th: 'โอนเงิน ฿1,250 ไม่สำเร็จ',
    en: 'The ฿1,250 transfer did not go through',
  ),
  _chatScenario: SampleText(
    th: 'ข้อความจะถูกส่งเมื่อกลับมาออนไลน์',
    en: 'Your message sends when you are back online',
  ),
};

const _callRider = SampleText(th: 'โทรหาไรเดอร์', en: 'Call rider');
const _retry = SampleText(th: 'ลองอีกครั้ง', en: 'Retry');

const _shopName = SampleText(
  th: 'ร้านข้าวมันไก่ป้าแดง',
  en: 'Pa Daeng Chicken Rice',
);
const _orderEta = SampleText(th: 'ถึงเวลา 14:30', en: 'Arrives at 14:30');
const _riderName = SampleText(th: 'ไรเดอร์สมชาย', en: 'Rider Somchai');
const _mapPart = 'order map';

const _transferTitle = SampleText(th: 'ตรวจสอบการโอน', en: 'Review transfer');
const _transferAmount = SampleText(th: '฿1,250', en: '฿1,250');
const _recipient = SampleText(th: 'ถึง คุณสมศรี ใจดี', en: 'To Somsri Jaidee');
const _transferTime = SampleText(th: 'วันนี้ 14:30', en: 'Today 14:30');

const _chatName = SampleText(th: 'พี่แดง', en: 'Daeng');
const _chatMessages = [
  SampleText(th: 'ถึงร้านกี่โมงคะ', en: 'What time do you get to the shop?'),
  SampleText(th: 'ประมาณ 14:30 ครับ', en: 'Around 14:30'),
  SampleText(th: 'โอเคค่ะ รอนะคะ', en: 'Okay, I will wait'),
];

/// The label of the action that shows a scene's notice again.
const toastShowAgain = SampleText(th: 'แสดงอีกครั้ง', en: 'Show again');

/// Shows its notice after the first frame, so the notice shows without a
/// tap, again in the new language after the toolbar language switches, and
/// again on a tap of the `Show again` action under [child], so the scene
/// keeps its component after the notice closes itself.
class _ReplayableNotice extends StatefulWidget {
  const _ReplayableNotice({
    required this.message,
    required this.kind,
    this.action,
    required this.child,
  });

  final SampleText message;
  final FeedbackState kind;
  final SampleText? action;
  final Widget child;

  @override
  State<_ReplayableNotice> createState() => _ReplayableNoticeState();
}

class _ReplayableNoticeState extends State<_ReplayableNotice> {
  Locale? _shownIn;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final locale = Localizations.localeOf(context);
    if (locale == _shownIn) return;
    _shownIn = locale;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _show();
    });
  }

  @override
  Widget build(BuildContext context) => ColumnLayout(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      widget.child,
      StratumInkWell(
        onTap: _show,
        semantics: SemanticsProperties(
          button: true,
          label: toastShowAgain.of(context),
        ),
        child: ExcludeSemantics(
          child: Padding(
            padding: EdgeInsets.all(context.theme.space.md),
            child: Text(
              toastShowAgain.of(context),
              style: TextStyle(color: context.theme.color.text.color.brand),
            ),
          ),
        ),
      ),
    ],
  );

  /// Closes the notice on show, if any, and shows it in the current language.
  void _show() {
    final action = widget.action;
    context
      ..dismissAllToasts()
      ..showToast(
        message: widget.message.of(context),
        kind: widget.kind,
        action: action == null
            ? null
            : StratumToastAction(
                label: action.of(context),
                onPressed: reportCallback(context, 'onPressed'),
              ),
      );
  }
}

/// One root host over [screen], which shows the scenario's notice of kind
/// [kind] on open, with an action labelled [action] when set.
Widget _screenWithNotice({
  required String scenario,
  required FeedbackState kind,
  SampleText? action,
  required Widget screen,
}) => StratumToastHost(
  child: _ReplayableNotice(
    message: toastExampleNotices[scenario]!,
    kind: kind,
    action: action,
    child: screen,
  ),
);

Widget _foodScene(BuildContext context) => _screenWithNotice(
  scenario: _foodScenario,
  kind: FeedbackState.info,
  action: _callRider,
  screen: Builder(
    builder: (context) => ColumnLayout(
      crossAxisAlignment: CrossAxisAlignment.start,
      gap: context.theme.space.md,
      style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
      children: [
        const StratumSlot(name: _mapPart, height: 160),
        Text(_shopName.of(context)),
        RowLayout(
          gap: context.theme.space.sm,
          children: [
            const Icon(PhosphorIconsRegular.motorcycle),
            Flexible(
              child: ColumnLayout(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_riderName.of(context)),
                  Text(_orderEta.of(context)),
                ],
              ),
            ),
          ],
        ),
      ],
    ),
  ),
);

Widget _bankScene(BuildContext context) => _screenWithNotice(
  scenario: _bankScenario,
  kind: FeedbackState.negative,
  action: _retry,
  screen: Builder(
    builder: (context) => ColumnLayout(
      crossAxisAlignment: CrossAxisAlignment.start,
      gap: context.theme.space.sm,
      style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
      children: [
        Text(_transferTitle.of(context)),
        Text(_transferAmount.of(context)),
        Text(_recipient.of(context)),
        Text(_transferTime.of(context)),
      ],
    ),
  ),
);

Widget _chatScene(BuildContext context) => _screenWithNotice(
  scenario: _chatScenario,
  kind: FeedbackState.warning,
  screen: Builder(
    builder: (context) => ColumnLayout(
      crossAxisAlignment: CrossAxisAlignment.start,
      gap: context.theme.space.sm,
      style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
      children: [
        RowLayout(
          gap: context.theme.space.sm,
          children: [
            const Icon(PhosphorIconsRegular.wifiSlash),
            Text(_chatName.of(context)),
          ],
        ),
        for (final message in _chatMessages)
          ContainerLayout(
            style: WidgetStyle(
              padding: EdgeInsets.all(context.theme.space.sm),
              backgroundColor: context.theme.color.background.color.gray,
            ),
            child: Text(message.of(context)),
          ),
      ],
    ),
  ),
);

final $Playground = _Story(
  args: _knobs(),
  setup: fillingPlaygroundSetup,
  builder: _hostOf,
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (_, _, _) => _variantsGrid(),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _frame,
    wrap: (context, child) => StratumToastHost(child: child!),
    motionTrigger: _noticeTrigger,
    states: _kindStates,
    gestureAlternatives: const [_swipeAlternative],
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

final $Example = _Story(
  scenarios: [
    ExampleScenario(name: _foodScenario, scene: _foodScene),
    ExampleScenario(name: _bankScenario, scene: _bankScene),
    ExampleScenario(name: _chatScenario, scene: _chatScene),
  ],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
