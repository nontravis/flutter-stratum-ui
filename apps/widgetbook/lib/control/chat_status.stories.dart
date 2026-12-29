import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_send_status.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat_status/stratum_chat_status_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/chat_status.dart';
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
import 'chat_status_knobs.dart';

part 'chat_status.stories.g.dart';
part 'chat_status.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumChatStatus(
  status: StratumChatSendStatus.failed,
  onRetryPressed: () {},
  onDiscardPressed: () {},
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ?node-id=40000053-4715',
  ),
  usage: _$usage,
  dos: [
    'Pass the status the app holds for the message: the status follows what '
        'the app passes back after a retry or a discard.',
    'Pass a callback for each action the app can do on a failed message: '
        'Retry and the discard button show only with their callback.',
    'Place it under the bubble of a message the user sent.',
  ],
  donts: [
    'Show it under a message the user received, or one a system actor sent.',
    'Resend or remove the message from inside the status; it fires the '
        'callback and the app does the work.',
    'Rely on the checks alone for the state: sent and read differ by one '
        'check against two, and a failed status shows the Retry text.',
  ],
  accessibility: [
    'Sending, sent, and read read as text in English or Thai; sent and read '
        'differ by one check against two, never by color.',
    'A change into failed announces "Message not sent. Retry" once and '
        'assertively; a rebuild that stays failed announces nothing.',
    'Tab moves from Retry to the discard button; Enter or Space presses the '
        'focused one.',
    'Retry and the discard button keep a 44 by 44 point target.',
    'The change between two looks is instant while the app reduces motion.',
  ],
);

const meta = Meta(StratumChatStatus.new, argsType: ChatStatusKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Chat status',
  path: CatalogFolder.chat,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// A fresh set of knobs: one per constructor param but the callbacks, then the
/// two helper knobs.
ChatStatusKnobsArgs _knobs() => ChatStatusKnobsArgs(
  status: EnumArg<StratumChatSendStatus>(
    StratumChatSendStatus.sent,
    name: 'status',
    values: StratumChatSendStatus.values,
  ),
  customStyle: presetKnob('customStyle', chatStatusCustomStylePresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
ChatStatusKnobsArgs _fixedKnobs() => ChatStatusKnobsArgs.fixed(
  status: StratumChatSendStatus.sent,
  customStyle: chatStatusCustomStylePresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumChatStatus _frameChild(BuildContext context, ChatStatusKnobsArgs args) =>
    const StratumChatStatus(status: StratumChatSendStatus.sent);

/// A status in [status] whose two actions do nothing.
Widget _status(StratumChatSendStatus status) => StratumChatStatus(
  status: status,
  onRetryPressed: () {},
  onDiscardPressed: () {},
);

/// A failed status, the Accessibility scenarios' component.
Widget _failed(BuildContext context) => _status(StratumChatSendStatus.failed);

/// Sent, then read once the other side opens the message.
final _tick = MotionTrigger(
  label: const SampleText(th: 'อ่านแล้ว', en: 'The message is read'),
  build: (context, triggered) => _status(
    triggered ? StratumChatSendStatus.read : StratumChatSendStatus.sent,
  ),
);

/// The states the High contrast scenario names, each with the cue that
/// carries it beside the color.
final _contrastStates = [
  AccessibilityState(
    name: const SampleText(th: 'ส่งแล้ว', en: 'Sent'),
    cue: const SampleText(th: 'เครื่องหมายถูกหนึ่งอัน', en: 'One check'),
    build: (context) => _status(StratumChatSendStatus.sent),
  ),
  AccessibilityState(
    name: const SampleText(th: 'อ่านแล้ว', en: 'Read'),
    cue: const SampleText(th: 'เครื่องหมายถูกสองอัน', en: 'Two checks'),
    build: (context) => _status(StratumChatSendStatus.read),
  ),
  AccessibilityState(
    name: const SampleText(th: 'ส่งไม่สำเร็จ', en: 'Failed'),
    cue: const SampleText(
      th: 'ข้อความปุ่มลองอีกครั้งและไอคอนปุ่มทิ้ง',
      en: 'The Retry text and the discard icon',
    ),
    build: (context) => _status(StratumChatSendStatus.failed),
  ),
];

/// The four statuses, then a failed status with each action set or not.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    VariantSection(
      title: 'status',
      cells: [
        for (final status in StratumChatSendStatus.values)
          VariantCell(caption: status.name, child: _status(status)),
      ],
    ),
    VariantSection(
      title: 'failed actions',
      cells: [
        VariantCell(
          caption: 'retry and discard',
          child: _status(StratumChatSendStatus.failed),
        ),
        VariantCell(
          caption: 'retry only',
          child: StratumChatStatus(
            status: StratumChatSendStatus.failed,
            onRetryPressed: () {},
          ),
        ),
        VariantCell(
          caption: 'discard only',
          child: StratumChatStatus(
            status: StratumChatSendStatus.failed,
            onDiscardPressed: () {},
          ),
        ),
        const VariantCell(
          caption: 'no action',
          child: StratumChatStatus(status: StratumChatSendStatus.failed),
        ),
      ],
    ),
  ],
);

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: (context, args) => StratumChatStatus(
    status: args.status,
    statusLabel: args.statusLabel,
    retryLabel: args.retryLabel,
    discardLabel: args.discardLabel,
    failedAnnouncement: args.failedAnnouncement,
    customStyle: args.customStyle.build(context),
    onRetryPressed: args.retryable
        ? reportCallback(context, 'onRetryPressed')
        : null,
    onDiscardPressed: args.discardable
        ? reportCallback(context, 'onDiscardPressed')
        : null,
  ),
);

final $Variants = _Story(
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: (context, _, _) => _variantsGrid(context),
);

final $Accessibility = _Story(
  scenarios: accessibilityScenarios(
    build: _failed,
    motionTrigger: _tick,
    states: _contrastStates,
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _readScenario = 'Messaging - a message the other person read';
const _failedScenario = 'Support - a message that failed to send';
const _sendingScenario = 'Assistant - a question on its way';

const _readText = SampleText(
  th: 'เจอกันที่ร้านกาแฟตอนเก้าโมง',
  en: 'See you at the cafe at nine.',
);
const _failedText = SampleText(
  th: 'แนบใบเสร็จมาให้แล้วค่ะ',
  en: 'I attached the receipt.',
);
const _sendingText = SampleText(
  th: 'สรุปรายงานนี้ให้หน่อย',
  en: 'Summarize this report for me.',
);

Widget _scene(BuildContext context, SampleText text, Widget status) =>
    ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      gap: context.theme.space.xs,
      style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
      children: [
        StratumSlot(name: text.of(context)),
        status,
      ],
    );

Widget _readScene(BuildContext context) =>
    _scene(context, _readText, _status(StratumChatSendStatus.read));

Widget _failedScene(BuildContext context) =>
    _scene(context, _failedText, _status(StratumChatSendStatus.failed));

Widget _sendingScene(BuildContext context) => _scene(
  context,
  _sendingText,
  const StratumChatStatus(status: StratumChatSendStatus.sending),
);

final $Example = _Story(
  scenarios: exampleScenarios([
    ExampleScenario(name: _readScenario, scene: _readScene),
    ExampleScenario(name: _failedScenario, scene: _failedScene),
    ExampleScenario(name: _sendingScenario, scene: _sendingScene),
  ]),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
