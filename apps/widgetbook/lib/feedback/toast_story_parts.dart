import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/feedback_accent/stratum_feedback_accent.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_placement.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/show_toast.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_host.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_notice.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_plain_look.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_stack.dart'
    show ToastStackPreview;
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/accessibility_scenarios.dart';
import '../kit/callback_report.dart';
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/variants_grid.dart';
import 'message_knobs.dart';

/// What the Toast, Inline toast, and Compact toast pages share: the knob
/// presets, the Variants grid, the Accessibility states, and the Example scenes, each
/// taking the layout of the page that draws it.

/// The name of the slot that stands in for an app toast look.
const _lookSlot = 'app toast look';

/// The text of the trigger beside the app slot.
const toastShowText = SampleText(th: 'แสดงการแจ้งเตือน', en: 'Show toast');

/// A look the app supplies, stood in as a slot.
Widget _slotLook(BuildContext context, StratumToastNotice notice) =>
    const StratumSlot(name: _lookSlot);

final toastBuilders = <Preset<StratumToastBuilder>>[
  const Preset.none(),
  Preset('Slot look', (context) => _slotLook),
];

/// `None` keeps the kind's icon, then a heart drawn at the icon's size.
final toastIcons = <Preset<Widget>>[
  const Preset.none(),
  Preset('Heart', (context) => const Icon(PhosphorIconsRegular.heart)),
];

final toastCloseLabels = <Preset<String>>[
  const Preset.none(),
  Preset('Close', (context) => SampleTexts.close.of(context)),
];

/// A message that keeps to one line in a Figma frame.
const toastOneLineMessage = SampleText(th: 'บันทึกแล้ว', en: 'Saved');

const _infoLabel = SampleText(th: 'ข้อมูล', en: 'Info');
const _negativeLabel = SampleText(th: 'ผิดพลาด', en: 'Error');
const _warningLabel = SampleText(th: 'คำเตือน', en: 'Warning');
const _positiveLabel = SampleText(th: 'สำเร็จ', en: 'Success');

/// Each kind's accessible name, in both toolbar languages.
const toastKindSamples = {
  FeedbackState.info: _infoLabel,
  FeedbackState.negative: _negativeLabel,
  FeedbackState.warning: _warningLabel,
  FeedbackState.positive: _positiveLabel,
};

final toastKindLabelSets = <Preset<Map<FeedbackState, String>>>[
  const Preset.none(),
  Preset(
    'Sample',
    (context) => {
      for (final MapEntry(:key, :value) in toastKindSamples.entries)
        key: value.of(context),
    },
  ),
];

final toastFocusShortcuts = <Preset<List<SingleActivator>>>[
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

final toastShortcutHints = <Preset<String>>[
  const Preset.none(),
  Preset('Sample', (context) => _shortcutHint.of(context)),
];

final toastMessages = <RequiredPreset<String>>[
  RequiredPreset('Message', (context) => SampleTexts.message.of(context)),
  RequiredPreset('Label', (context) => SampleTexts.label.of(context)),
];

/// The pill's messages: a few words each, then a long one that wraps.
final compactToastMessages = <RequiredPreset<String>>[
  RequiredPreset('Copied', (context) => _copied.of(context)),
  RequiredPreset('Saved', (context) => _saved.of(context)),
  RequiredPreset('Long message', (context) => SampleTexts.message.of(context)),
];

/// The message a notice of [layout] shows when a story names none.
String _sampleMessage(BuildContext context, StratumToastLayout layout) =>
    (layout == StratumToastLayout.compact ? _copied : SampleTexts.message).of(
      context,
    );

final toastPlacements = <Preset<StratumToastPlacement>>[
  const Preset.none(),
  for (final corner in StratumToastCorner.values)
    Preset('float ${corner.name}', (context) => StratumToastFloat(corner)),
  for (final edge in StratumToastEdge.values)
    Preset('solid ${edge.name}', (context) => StratumToastSolid(edge)),
];

/// The width of every Figma toast variant, and the most a pill takes.
const _frameWidth = 320.0;

/// Wide enough that a card keeps its icon beside one line of text.
const _oneLineFrameWidth = 360.0;

/// The message of the Figma default card.
const _figmaCardMessage = SampleText(
  th:
      'ในโลกที่สมบูรณ์แบบ เนื้อหาจะสั้นกระชับ แต่เมื่อต้องใช้คำมากขึ้น '
      'ก็จะขยายความแบบนี้',
  en:
      'In a perfect world, content stays brief. Yet, when more words, it '
      'unfolds like this.',
);

/// The label of every button of the Figma default instance.
const _figmaButton = SampleText(th: 'ปุ่ม', en: 'Button');

/// The title, message, and buttons the Figma default instance of [layout]
/// shows: the card has a title and both buttons, the inline row a message and
/// the primary button, the pill a message alone.
class _FigmaDefault {
  _FigmaDefault(BuildContext context, StratumToastLayout layout)
    : message =
          (layout == StratumToastLayout.card
                  ? _figmaCardMessage
                  : inlineFigmaText.description)
              .of(context),
      title = layout == StratumToastLayout.card
          ? blockFigmaText.title.of(context)
          : null,
      primary = layout == StratumToastLayout.compact
          ? null
          : StratumButton(
              label: _figmaButton.of(context),
              onPressed: reportCallback(context, 'primaryButton'),
            ),
      secondary = layout == StratumToastLayout.card
          ? StratumButton(
              label: _figmaButton.of(context),
              onPressed: reportCallback(context, 'secondaryButton'),
            )
          : null;

  final String message;
  final String? title;
  final StratumButton? primary;
  final StratumButton? secondary;
}

/// One notice that stays where it is drawn: no host, so no timer.
StratumToastNotice toastNoticeOf(
  BuildContext context, {
  required FeedbackState? kind,
  required StratumToastLayout layout,
  StratumFeedbackAccent accent = StratumFeedbackAccent.light,
  WidgetSize size = WidgetSize.medium,
  bool figmaDefault = false,
  bool isBusy = false,
  SampleText? message,
}) {
  final defaults = figmaDefault ? _FigmaDefault(context, layout) : null;
  return StratumToastNotice(
    message:
        message?.of(context) ??
        defaults?.message ??
        _sampleMessage(context, layout),
    title: defaults?.title,
    kind: kind,
    accent: accent,
    layout: layout,
    size: size,
    placement: const StratumToastFloat(StratumToastCorner.bottomCenter),
    insets: EdgeInsets.zero,
    pageSnack: null,
    customStyle: null,
    primaryButton: defaults?.primary,
    secondaryButton: defaults?.secondary,
    close: reportCallback(context, 'close'),
    closeLabel: SampleTexts.close.of(context),
    kindLabel: toastKindSamples[kind]?.of(context),
    isBusy: isBusy,
  );
}

/// The node id of each Figma variant of each layout, by its color, accent,
/// and size.
const toastVariantNodeIds = <StratumToastLayout, Map<String, String>>{
  StratumToastLayout.card: {
    'INFO LIGHT LARGE': '40002235:380651',
    'NORMAL LIGHT LARGE': '40002235:380666',
    'NEGATIVE LIGHT LARGE': '40002235:380681',
    'WARNING LIGHT LARGE': '40002235:380696',
    'POSITIVE LIGHT LARGE': '40002235:380711',
    'INFO MEDIUM LARGE': '40002235:380726',
    'NORMAL MEDIUM LARGE': '40002235:380741',
    'NEGATIVE MEDIUM LARGE': '40002235:380756',
    'WARNING MEDIUM LARGE': '40002235:380771',
    'POSITIVE MEDIUM LARGE': '40002235:380786',
    'INFO STRONG LARGE': '40002235:380801',
    'NORMAL STRONG LARGE': '40002235:380816',
    'NEGATIVE STRONG LARGE': '40002235:380831',
    'WARNING STRONG LARGE': '40002235:380846',
    'POSITIVE STRONG LARGE': '40002235:380861',
    'INFO LIGHT MEDIUM': '40002235:380876',
    'NORMAL LIGHT MEDIUM': '40002235:380891',
    'NEGATIVE LIGHT MEDIUM': '40002235:380906',
    'WARNING LIGHT MEDIUM': '40002235:380921',
    'POSITIVE LIGHT MEDIUM': '40002235:380936',
    'INFO MEDIUM MEDIUM': '40002235:380951',
    'NORMAL MEDIUM MEDIUM': '40002235:380966',
    'NEGATIVE MEDIUM MEDIUM': '40002235:380981',
    'WARNING MEDIUM MEDIUM': '40002235:380996',
    'POSITIVE MEDIUM MEDIUM': '40002235:381011',
    'INFO STRONG MEDIUM': '40002235:381026',
    'NORMAL STRONG MEDIUM': '40002235:381041',
    'NEGATIVE STRONG MEDIUM': '40002235:381056',
    'WARNING STRONG MEDIUM': '40002235:381071',
    'POSITIVE STRONG MEDIUM': '40002235:381086',
  },
  StratumToastLayout.inline: {
    'INFO LIGHT LARGE': '40002239:25698',
    'NORMAL LIGHT LARGE': '40002239:25711',
    'NEGATIVE LIGHT LARGE': '40002239:25745',
    'WARNING LIGHT LARGE': '40002239:25758',
    'POSITIVE LIGHT LARGE': '40002239:25771',
    'INFO MEDIUM LARGE': '40002239:25784',
    'NORMAL MEDIUM LARGE': '40002239:25797',
    'NEGATIVE MEDIUM LARGE': '40002239:25810',
    'WARNING MEDIUM LARGE': '40002239:25823',
    'POSITIVE MEDIUM LARGE': '40002239:25836',
    'INFO STRONG LARGE': '40002239:25849',
    'NORMAL STRONG LARGE': '40002239:25862',
    'NEGATIVE STRONG LARGE': '40002239:25875',
    'WARNING STRONG LARGE': '40002239:25888',
    'POSITIVE STRONG LARGE': '40002239:25901',
    'INFO LIGHT MEDIUM': '40002239:25914',
    'NORMAL LIGHT MEDIUM': '40002239:25927',
    'NEGATIVE LIGHT MEDIUM': '40002239:25940',
    'WARNING LIGHT MEDIUM': '40002239:25953',
    'POSITIVE LIGHT MEDIUM': '40002239:25966',
    'INFO MEDIUM MEDIUM': '40002239:25979',
    'NORMAL MEDIUM MEDIUM': '40002239:25992',
    'NEGATIVE MEDIUM MEDIUM': '40002239:26005',
    'WARNING MEDIUM MEDIUM': '40002239:26018',
    'POSITIVE MEDIUM MEDIUM': '40002239:26031',
    'INFO STRONG MEDIUM': '40002239:26044',
    'NORMAL STRONG MEDIUM': '40002239:26057',
    'NEGATIVE STRONG MEDIUM': '40002239:26070',
    'WARNING STRONG MEDIUM': '40002239:26083',
    'POSITIVE STRONG MEDIUM': '40002239:26096',
  },
  StratumToastLayout.compact: {
    'INFO LIGHT LARGE': '40002694:21967',
    'NORMAL LIGHT LARGE': '40002694:21982',
    'NEGATIVE LIGHT LARGE': '40002694:21997',
    'WARNING LIGHT LARGE': '40002694:22012',
    'POSITIVE LIGHT LARGE': '40002694:22027',
    'INFO STRONG LARGE': '40002694:22042',
    'NORMAL STRONG LARGE': '40002694:22057',
    'NEGATIVE STRONG LARGE': '40002694:22072',
    'WARNING STRONG LARGE': '40002694:22087',
    'POSITIVE STRONG LARGE': '40002694:22102',
    'INFO LIGHT MEDIUM': '40002694:22117',
    'NORMAL LIGHT MEDIUM': '40002694:22132',
    'NEGATIVE LIGHT MEDIUM': '40002694:22147',
    'WARNING LIGHT MEDIUM': '40002694:22162',
    'POSITIVE LIGHT MEDIUM': '40002694:22177',
    'INFO STRONG MEDIUM': '40002694:22192',
    'NORMAL STRONG MEDIUM': '40002694:22207',
    'NEGATIVE STRONG MEDIUM': '40002694:22222',
    'WARNING STRONG MEDIUM': '40002694:22237',
    'POSITIVE STRONG MEDIUM': '40002694:22252',
  },
};

/// The accents Figma draws for [layout]: a pill has no `medium` one.
List<StratumFeedbackAccent> _accentsOf(StratumToastLayout layout) =>
    layout == StratumToastLayout.compact
    ? const [StratumFeedbackAccent.light, StratumFeedbackAccent.strong]
    : StratumFeedbackAccent.values;

/// [look] at its own width when [layout] is the pill, which fills a tight one.
Widget _hugged(StratumToastLayout layout, Widget look) =>
    layout == StratumToastLayout.compact
    ? Align(
        alignment: AlignmentDirectional.centerStart,
        widthFactor: 1,
        heightFactor: 1,
        child: look,
      )
    : look;

/// Figma's color value of each kind; `NORMAL` is a notice with no kind.
String _figmaColor(FeedbackState? kind) => switch (kind) {
  null => '⚫️ NORMAL',
  FeedbackState.info => '🔵 INFO',
  FeedbackState.negative => '🔴 NEGATIVE',
  FeedbackState.warning => '🟡 WARNING',
  FeedbackState.positive => '🟢 POSITIVE',
};

/// The Figma name and node id of one variant; throws for a variant with no
/// node id.
String _figmaCaption(
  StratumToastLayout layout,
  FeedbackState? kind,
  StratumFeedbackAccent accent,
  WidgetSize size,
) {
  final accentName = accent.name.toUpperCase();
  final sizeName = size.name.toUpperCase();
  final key = '${kind?.name.toUpperCase() ?? 'NORMAL'} $accentName $sizeName';
  final id =
      toastVariantNodeIds[layout]?[key] ??
      (throw StateError('No Figma node id for $layout $key'));
  return '🌈 color=${_figmaColor(kind)}, 💡 accent=$accentName, '
      '📐 size=$sizeName · $id';
}

/// The end of the caption of a cell Figma draws no variant for.
const _noFigmaVariant = 'no Figma variant';

/// The caption of a kind Figma draws no variant for: `normal` for no kind.
String _kindCaption(FeedbackState? kind) => kind?.name ?? 'normal';

/// The sizes the Figma toast draws, large first as Figma lays them out.
const _figmaSizes = [WidgetSize.large, WidgetSize.medium];

/// Every kind, none included, at every Figma accent and both sizes, each a static
/// [StratumToastPlainLook] of the Figma default instance of [layout], then
/// the busy and stacked looks, and for a card one line beside its close
/// button.
Widget toastVariantsGrid(StratumToastLayout layout) => CallbackReport(
  child: Builder(
    builder: (context) => VariantsGrid(
      sections: [
        for (final size in _figmaSizes)
          for (final accent in _accentsOf(layout))
            VariantSection(
              title: size == WidgetSize.large
                  ? 'accent ${accent.name}'
                  : 'accent ${accent.name} medium',
              cells: [
                for (final kind in <FeedbackState?>[
                  null,
                  ...FeedbackState.values,
                ])
                  _variantCell(
                    context,
                    caption: _figmaCaption(layout, kind, accent, size),
                    kind: kind,
                    layout: layout,
                    accent: accent,
                    size: size,
                  ),
              ],
            ),
        VariantSection(
          title: 'busy',
          cells: [
            for (final accent in _accentsOf(layout))
              for (final kind in <FeedbackState?>[null, FeedbackState.info])
                _variantCell(
                  context,
                  caption:
                      '${accent.name} ${_kindCaption(kind)} busy · '
                      '$_noFigmaVariant',
                  kind: kind,
                  layout: layout,
                  accent: accent,
                  isBusy: true,
                ),
          ],
        ),
        VariantSection(
          title: 'stacked',
          cells: [
            VariantCell(
              caption: 'stacked · $_noFigmaVariant',
              child: SizedBox(
                width: _frameWidth,
                child: _stackedNotice(context, layout),
              ),
            ),
          ],
        ),
        if (layout == StratumToastLayout.card)
          VariantSection(
            title: 'one line',
            cells: [
              for (final size in _figmaSizes)
                VariantCell(
                  caption: 'one line ${size.name} · $_noFigmaVariant',
                  child: SizedBox(
                    width: _oneLineFrameWidth,
                    child: StratumToastPlainLook(
                      notice: toastNoticeOf(
                        context,
                        kind: FeedbackState.positive,
                        layout: layout,
                        size: size,
                        message: toastOneLineMessage,
                      ),
                    ),
                  ),
                ),
            ],
          ),
      ],
    ),
  ),
);

/// One cell of the grid: the Figma default instance at the variant's own
/// width.
VariantCell _variantCell(
  BuildContext context, {
  required String caption,
  required FeedbackState? kind,
  required StratumToastLayout layout,
  required StratumFeedbackAccent accent,
  WidgetSize size = WidgetSize.medium,
  bool isBusy = false,
}) => VariantCell(
  caption: caption,
  child: SizedBox(
    width: _frameWidth,
    child: _hugged(
      layout,
      StratumToastPlainLook(
        notice: toastNoticeOf(
          context,
          kind: kind,
          layout: layout,
          accent: accent,
          size: size,
          figmaDefault: true,
          isBusy: isBusy,
        ),
      ),
    ),
  ),
);

/// Three notices stacked as a bottom corner of the host draws them at
/// rest: the newest whole, each older one the same card scaled down behind
/// it, built from the host's own stack layout.
Widget _stackedNotice(BuildContext context, StratumToastLayout layout) =>
    ToastStackPreview(
      side: -1,
      size: WidgetSize.medium,
      looks: [
        for (var index = 0; index < 3; index++)
          StratumToastPlainLook(
            notice: toastNoticeOf(
              context,
              kind: FeedbackState.info,
              layout: layout,
              figmaDefault: true,
            ),
          ),
      ],
    );

/// Shows one notice each time [triggered] flips, from the host above
/// [child].
class _ShowOnTrigger extends StatefulWidget {
  const _ShowOnTrigger({
    required this.layout,
    required this.triggered,
    required this.child,
  });

  final StratumToastLayout layout;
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
        ..showToast(
          message: _sampleMessage(context, widget.layout),
          layout: widget.layout,
        );
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

const _showNotice = SampleText(
  th: 'แสดงการแจ้งเตือนหนึ่งรายการ',
  en: 'Show a notice',
);

/// The Reduced motion trigger: the page's own frame, with one notice of
/// [layout] shown on each press of the scenario's button.
MotionTrigger toastNoticeTrigger({
  required StratumToastLayout layout,
  required WidgetBuilder trigger,
}) => MotionTrigger(
  label: _showNotice,
  build: (context, triggered) => StratumToastHost(
    child: _ShowOnTrigger(
      layout: layout,
      triggered: triggered,
      child: Builder(builder: trigger),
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

const _busyName = SampleText(th: 'กำลังทำงาน', en: 'Busy');

const _busyCue = SampleText(
  th: 'วงหมุนแสดงแทนไอคอน และโปรแกรมอ่านหน้าจออ่านคำว่ากำลังโหลด',
  en:
      'A spinner in place of the icon, and the loading label a screen reader '
      'reads',
);

/// One state per kind and one busy state: the plain look of a notice of
/// [layout] with no action.
List<AccessibilityState> toastKindStates(StratumToastLayout layout) => [
  for (final MapEntry(:key, :value) in _kindCues.entries)
    AccessibilityState(
      name: toastKindSamples[key]!,
      cue: value,
      build: (context) => CallbackReport(
        child: Builder(
          builder: (context) => _hugged(
            layout,
            StratumToastPlainLook(
              notice: toastNoticeOf(context, kind: key, layout: layout),
            ),
          ),
        ),
      ),
    ),
  AccessibilityState(
    name: _busyName,
    cue: _busyCue,
    build: (context) => CallbackReport(
      child: Builder(
        builder: (context) => _hugged(
          layout,
          StratumToastPlainLook(
            notice: toastNoticeOf(
              context,
              kind: FeedbackState.info,
              layout: layout,
              isBusy: true,
              message: toastExampleNotices[_uploadScenario],
            ),
          ),
        ),
      ),
    ),
  ),
];

/// The notice's only gesture is the swipe that closes it.
const toastSwipeAlternative = GestureAlternative(
  gesture: SampleText(th: 'ปัดการแจ้งเตือนออก', en: 'Swipe a notice away'),
  alternative: SampleText(
    th: 'กดปุ่มปิด หรือกด Esc เมื่อโฟกัสอยู่ในการแจ้งเตือน',
    en: 'press its close button, or Esc while focus is inside it',
  ),
);

/// The pill's swipe alternative: only a busy pill takes a swipe.
const toastBusySwipeAlternative = GestureAlternative(
  gesture: SampleText(
    th: 'ปัดการแจ้งเตือนที่กำลังทำงานออก',
    en: 'Swipe a busy notice away',
  ),
  alternative: SampleText(
    th: 'กดปุ่มปิด หรือกด Esc เมื่อโฟกัสอยู่ในการแจ้งเตือน',
    en: 'press its close button, or Esc while focus is inside it',
  ),
);

const _foodScenario = 'Food delivery: rider is arriving';
const _bankScenario = 'Banking: transfer failed, retry';
const _chatScenario = 'Chat: message sent while offline';
const _uploadScenario = 'File storage: upload, then its outcome';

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
  _uploadScenario: SampleText(th: 'กำลังอัปโหลดไฟล์', en: 'Uploading the file'),
};

const _linkScenario = 'Chat: link copied';
const _pictureScenario = 'Gallery: picture copied';
const _copyScenario = 'Files: copy, then its outcome';

/// The text of the pill each Compact toast Example scenario shows.
const _pillNotices = {
  _linkScenario: SampleText(th: 'คัดลอกลิงก์แล้ว', en: 'Link copied'),
  _pictureScenario: SampleText(th: 'คัดลอกรูปแล้ว', en: 'Picture copied'),
  _copyScenario: SampleText(th: 'กำลังคัดลอก', en: 'Copying'),
};

const _copied = SampleText(th: 'คัดลอกแล้ว', en: 'Copied');
const _saved = SampleText(th: 'บันทึกแล้ว', en: 'Saved');
const _sharedLink = SampleText(
  th: 'shop.example/menu',
  en: 'shop.example/menu',
);
const _albumTitle = SampleText(th: 'อัลบั้มของฉัน', en: 'My album');
const _picturePart = 'picture';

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

const _filesTitle = SampleText(th: 'ไฟล์ของฉัน', en: 'My files');
const _fileName = SampleText(th: 'รายงานประจำปี.pdf', en: 'Annual report.pdf');
const _fileSize = SampleText(th: '2.4 MB', en: '2.4 MB');

const _uploaded = SampleText(
  th: 'อัปโหลดไฟล์เรียบร้อยแล้ว',
  en: 'File uploaded',
);

/// How long a scene's busy notice works before its outcome.
const _workTime = Duration(seconds: 3);

/// The label of the action that shows a scene's notice again.
const toastShowAgain = SampleText(th: 'แสดงอีกครั้ง', en: 'Show again');

/// Shows its notice after the first frame, so the notice shows without a
/// tap, again in the new language after the toolbar language switches, and
/// again on a tap of the `Show again` action under [child], so the scene
/// keeps its component after the notice closes itself. With an [outcome] the
/// notice shows busy, then changes to it and ends positive on its own.
class _ReplayableNotice extends StatefulWidget {
  const _ReplayableNotice({
    required this.message,
    required this.kind,
    required this.layout,
    this.action,
    this.outcome,
    required this.child,
  });

  final SampleText message;
  final FeedbackState kind;
  final StratumToastLayout layout;
  final SampleText? action;
  final SampleText? outcome;
  final Widget child;

  @override
  State<_ReplayableNotice> createState() => _ReplayableNoticeState();
}

class _ReplayableNoticeState extends State<_ReplayableNotice> {
  Locale? _shownIn;

  /// Ends the work of the busy notice on show, if any.
  Timer? _workTimer;

  @override
  void dispose() {
    _workTimer?.cancel();
    super.dispose();
  }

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
    final outcome = widget.outcome;
    _workTimer?.cancel();
    context.dismissAllToasts();
    final notice = context.showToast(
      message: widget.message.of(context),
      kind: widget.kind,
      layout: widget.layout,
      primaryButton: action == null
          ? null
          : StratumButton(
              label: action.of(context),
              onPressed: reportCallback(context, 'onPressed'),
            ),
      isBusy: outcome != null,
    );
    if (outcome == null) return;
    _workTimer = Timer(
      _workTime,
      () => notice.update(
        message: outcome.of(context),
        kind: FeedbackState.positive,
      ),
    );
  }
}

/// One root host over [screen], which shows [message] as a notice of kind
/// [kind] and layout [layout] on open, with an action labelled [action] when
/// set.
Widget _screenWithNotice({
  required SampleText message,
  required FeedbackState kind,
  required StratumToastLayout layout,
  SampleText? action,
  SampleText? outcome,
  required Widget screen,
}) => StratumToastHost(
  child: _ReplayableNotice(
    message: message,
    kind: kind,
    layout: layout,
    action: action,
    outcome: outcome,
    child: screen,
  ),
);

Widget _foodScene(BuildContext context, StratumToastLayout layout) =>
    _screenWithNotice(
      message: toastExampleNotices[_foodScenario]!,
      kind: FeedbackState.info,
      layout: layout,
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

Widget _bankScene(BuildContext context, StratumToastLayout layout) =>
    _screenWithNotice(
      message: toastExampleNotices[_bankScenario]!,
      kind: FeedbackState.negative,
      layout: layout,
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

/// The chat with [status] beside its name, and [link] as its last message.
Widget _chatScreen(IconData status, {SampleText? link}) => Builder(
  builder: (context) => ColumnLayout(
    crossAxisAlignment: CrossAxisAlignment.start,
    gap: context.theme.space.sm,
    style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
    children: [
      RowLayout(
        gap: context.theme.space.sm,
        children: [Icon(status), Text(_chatName.of(context))],
      ),
      for (final message in [..._chatMessages, ?link])
        ContainerLayout(
          style: WidgetStyle(
            padding: EdgeInsets.all(context.theme.space.sm),
            backgroundColor: context.theme.color.background.color.gray,
          ),
          child: Text(message.of(context)),
        ),
    ],
  ),
);

final Widget _filesScreen = Builder(
  builder: (context) => ColumnLayout(
    crossAxisAlignment: CrossAxisAlignment.start,
    gap: context.theme.space.sm,
    style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
    children: [
      Text(_filesTitle.of(context)),
      RowLayout(
        gap: context.theme.space.sm,
        children: [
          const Icon(PhosphorIconsRegular.filePdf),
          Flexible(child: Text(_fileName.of(context))),
          Text(_fileSize.of(context)),
        ],
      ),
    ],
  ),
);

Widget _chatScene(BuildContext context, StratumToastLayout layout) =>
    _screenWithNotice(
      message: toastExampleNotices[_chatScenario]!,
      kind: FeedbackState.warning,
      layout: layout,
      screen: _chatScreen(PhosphorIconsRegular.wifiSlash),
    );

Widget _uploadScene(BuildContext context, StratumToastLayout layout) =>
    _screenWithNotice(
      message: toastExampleNotices[_uploadScenario]!,
      kind: FeedbackState.info,
      layout: layout,
      outcome: _uploaded,
      screen: _filesScreen,
    );

Widget _linkScene(BuildContext context) => _screenWithNotice(
  message: _pillNotices[_linkScenario]!,
  kind: FeedbackState.positive,
  layout: StratumToastLayout.compact,
  screen: _chatScreen(PhosphorIconsRegular.chatCircle, link: _sharedLink),
);

Widget _pictureScene(BuildContext context) => _screenWithNotice(
  message: _pillNotices[_pictureScenario]!,
  kind: FeedbackState.positive,
  layout: StratumToastLayout.compact,
  screen: Builder(
    builder: (context) => ColumnLayout(
      crossAxisAlignment: CrossAxisAlignment.start,
      gap: context.theme.space.sm,
      style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
      children: [
        Text(_albumTitle.of(context)),
        const StratumSlot(name: _picturePart, height: 160),
      ],
    ),
  ),
);

Widget _copyScene(BuildContext context) => _screenWithNotice(
  message: _pillNotices[_copyScenario]!,
  kind: FeedbackState.info,
  layout: StratumToastLayout.compact,
  outcome: _copied,
  screen: _filesScreen,
);

/// The Example scenes of a page of [layout], by scenario name, in order.
///
/// The pill has scenes of its own: the others carry buttons or long texts.
Map<String, WidgetBuilder> toastExampleScenes(StratumToastLayout layout) =>
    layout == StratumToastLayout.compact
    ? const {
        _linkScenario: _linkScene,
        _pictureScenario: _pictureScene,
        _copyScenario: _copyScene,
      }
    : {
        _foodScenario: (context) => _foodScene(context, layout),
        _bankScenario: (context) => _bankScene(context, layout),
        _chatScenario: (context) => _chatScene(context, layout),
        _uploadScenario: (context) => _uploadScene(context, layout),
      };
