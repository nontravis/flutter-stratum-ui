import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_attachment.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_send_status.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat_message/stratum_chat_message_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/chat/chat_message.dart';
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
import '../kit/slot_preset.dart';
import '../kit/variants_grid.dart';
import '../shell/catalog_section.dart';
import 'chat_message_knobs.dart';
import 'file_attachment_knobs.dart' show sampleFiles;
import 'media_attachment_knobs.dart' show sampleMedia;

part 'chat_message.stories.g.dart';
part 'chat_message.stories.usage.g.dart';

@UsageExample.show()
Widget _example(BuildContext context) => StratumChatMessage(
  sender: 'Anna',
  text: 'Hi, this is just a simple message',
  time: DateTime.now().subtract(const Duration(minutes: 5)),
);

final _docs = CatalogDocs(
  figma: Uri.parse(
    'https://www.figma.com/design/wjRe9eL7863nMRfFats8jZ?node-id=1286-24055',
  ),
  usage: _$usage,
  dos: [
    'Show the text exactly as the user wrote it; the bubble never truncates.',
    'Pass the pictures and files in one attachments list: the files show in '
        'the bubble under the text, and the pictures in one row under the '
        'bubble.',
    'Pass the status the app holds for a message the user sent, with '
        'onRetryPressed and onDiscardPressed for a failed one.',
    'Group consecutive messages of one sender: show the avatar and the time '
        'on the last and pass showAvatar false on the rest.',
    'Fill the slots for later pieces: textBuilder for formatted text, above '
        'for a quoted reply, and below for reactions.',
  ],
  donts: [
    'Show a system event such as "User joined" here; use the inline alert.',
    'Build the scrolling conversation from it; use the chat view.',
    'Pass a status for a received message; it never shows one.',
    'Open a file or a picture from inside the message; the callbacks hand it '
        'to the app.',
  ],
  accessibility: [
    'Each message is one node read as "sender: title. text", then its '
        'files, actions, pictures, time, and status as its own nodes in order.',
    'The time reads "5 min ago" and "3 hr ago" for a day, then an absolute '
        'time, in English or Thai.',
    'File names, actions, and pictures are reached by Tab in reading order and '
        'keep the platform\'s smallest tap target.',
    'A failed message shows the Retry text and an icon, never color alone.',
    'Own messages sit on the end side, and tails mirror in right-to-left.',
    'The outgoing bubble draws white text on the brand blue as the design '
        'does: 3.76:1 in the light theme and 5.25:1 in the dark theme; high '
        'contrast lifts the light theme to 5.25:1.',
  ],
);

const meta = Meta(StratumChatMessage.new, argsType: ChatMessageKnobs.new);

final componentMeta = ComponentMeta(
  name: 'Chat message',
  path: CatalogFolder.chat,
  docsBuilder: stratumDocs(
    _docs,
    args: [for (final arg in $Playground.args.list) ?arg],
  ),
);

/// A fresh set of knobs: one per constructor param but the callbacks, then the
/// helper knob.
ChatMessageKnobsArgs _knobs() => ChatMessageKnobsArgs(
  sender: RequiredPresetArg(
    chatMessageSenderPresets.first,
    name: 'sender',
    values: chatMessageSenderPresets,
  ),
  avatar: presetKnob('avatar', chatMessageAvatarPresets),
  text: presetKnob('text', chatMessageTextPresets),
  attachments: presetKnob('attachments', chatMessageAttachmentPresets),
  time: presetKnob('time', chatMessageTimePresets),
  now: presetKnob('now', chatMessageNowPresets),
  status: presetKnob('status', chatMessageStatusPresets),
  cover: presetKnob('cover', chatMessageCoverPresets),
  actions: presetKnob('actions', chatMessageActionPresets),
  customStyle: presetKnob('customStyle', chatMessageCustomStylePresets),
);

/// Knobs for a story that has no Playground: fixed, so the panel hides them.
ChatMessageKnobsArgs _fixedKnobs() => ChatMessageKnobsArgs.fixed(
  sender: chatMessageSenderPresets.first,
  avatar: chatMessageAvatarPresets.first,
  text: chatMessageTextPresets.first,
  attachments: chatMessageAttachmentPresets.first,
  time: chatMessageTimePresets.first,
  now: chatMessageNowPresets.first,
  status: chatMessageStatusPresets.first,
  cover: chatMessageCoverPresets.first,
  actions: chatMessageActionPresets.first,
  customStyle: chatMessageCustomStylePresets.first,
);

/// The page widget Widgetbook's builder must return; the frame stories show
/// their own layout through `setup`, which drops this child.
StratumChatMessage _frameChild(
  BuildContext context,
  ChatMessageKnobsArgs args,
) => _received(context);

DateTime _ago(Duration age) => DateTime.now().subtract(age);

/// A received text message, five minutes old.
StratumChatMessage _received(BuildContext context) => StratumChatMessage(
  sender: chatMessageSender(context),
  text: chatMessageShortText(context),
  time: _ago(const Duration(minutes: 5)),
);

/// A sent message in [status], with its buttons doing nothing.
StratumChatMessage _sent(
  BuildContext context,
  StratumChatSendStatus status, {
  List<StratumChatAttachment> attachments = const [],
}) => StratumChatMessage(
  sender: chatMessageSender(context),
  text: chatMessageShortText(context),
  attachments: attachments,
  time: _ago(const Duration(minutes: 5)),
  status: status,
  outgoing: true,
  onRetryPressed: () {},
  onDiscardPressed: () {},
);

/// A received message with a title, a cover, two actions, and a badge.
StratumChatMessage _rich(BuildContext context) => StratumChatMessage(
  sender: chatMessageSender(context),
  title: SampleTexts.title.of(context),
  badge: SampleTexts.label.of(context),
  text: chatMessageShortText(context),
  cover: chatMessageCoverPresets.last.build(context),
  actions: chatMessageActionPresets.last.build(context)!,
  time: _ago(const Duration(minutes: 5)),
);

/// A received message with two pictures and two files.
StratumChatMessage _withAttachments(BuildContext context) => StratumChatMessage(
  sender: chatMessageSender(context),
  text: chatMessageShortText(context),
  attachments: [...sampleMedia(context, 2), ...sampleFiles(context, 2)],
  time: _ago(const Duration(minutes: 5)),
  onMediaPressed: (picture) {},
  onFilePressed: (file) {},
);

/// The message the Accessibility scenarios draw: sent, failed, with files.
Widget _accessible(BuildContext context) => _sent(
  context,
  StratumChatSendStatus.failed,
  attachments: sampleFiles(context, 1),
);

/// The states the High contrast scenario names, each with the cue that
/// carries it beside the color.
final _contrastStates = [
  AccessibilityState(
    name: const SampleText(th: 'ส่งไม่สำเร็จ', en: 'Failed to send'),
    cue: const SampleText(
      th: 'ข้อความปุ่มลองอีกครั้งและไอคอนปุ่มทิ้ง',
      en: 'The Retry text and the discard icon',
    ),
    build: (context) => _sent(context, StratumChatSendStatus.failed),
  ),
  AccessibilityState(
    name: const SampleText(th: 'ข้อความที่ถูกลบ', en: 'Deleted message'),
    cue: const SampleText(th: 'คำว่าข้อความถูกลบ', en: 'The deleted word'),
    build: (context) => StratumChatMessage(
      sender: chatMessageSender(context),
      deleted: true,
      time: _ago(const Duration(minutes: 5)),
    ),
  ),
];

/// Incoming and outgoing, the four statuses, the attachments, and the edited
/// and deleted looks.
Widget _variantsGrid(BuildContext context) => VariantsGrid(
  sections: [
    VariantSection(
      title: 'direction',
      cells: [
        VariantCell(caption: 'incoming', child: _received(context)),
        VariantCell(
          caption: 'outgoing',
          child: _sent(context, StratumChatSendStatus.sent),
        ),
      ],
    ),
    VariantSection(
      title: 'status',
      cells: [
        for (final status in StratumChatSendStatus.values)
          VariantCell(caption: status.name, child: _sent(context, status)),
      ],
    ),
    VariantSection(
      title: 'content',
      cells: [
        VariantCell(caption: 'title, cover, actions', child: _rich(context)),
        VariantCell(
          caption: 'pictures and files',
          child: _withAttachments(context),
        ),
      ],
    ),
    VariantSection(
      title: 'state',
      cells: [
        VariantCell(
          caption: 'edited',
          child: StratumChatMessage(
            sender: chatMessageSender(context),
            text: chatMessageShortText(context),
            time: _ago(const Duration(minutes: 5)),
            edited: true,
          ),
        ),
        VariantCell(
          caption: 'deleted',
          child: StratumChatMessage(
            sender: chatMessageSender(context),
            time: _ago(const Duration(minutes: 5)),
            deleted: true,
          ),
        ),
        VariantCell(
          caption: 'grouped, no avatar',
          child: StratumChatMessage(
            sender: chatMessageSender(context),
            text: chatMessageShortText(context),
            showAvatar: false,
            showTime: false,
          ),
        ),
      ],
    ),
    VariantSection(
      title: 'custom style',
      cells: [
        for (final preset in chatMessageCustomStylePresets.skip(1))
          VariantCell(
            caption: preset.name,
            child: StratumChatMessage(
              sender: chatMessageSender(context),
              text: chatMessageShortText(context),
              time: _ago(const Duration(minutes: 5)),
              customStyle: preset.build(context),
            ),
          ),
      ],
    ),
  ],
);

final $Playground = _Story(
  args: _knobs(),
  setup: playgroundSetup,
  builder: (context, args) => StratumChatMessage(
    sender: args.sender.valueOf(context),
    avatar: args.avatar.build(context),
    title: args.title,
    text: args.text.build(context),
    textBuilder: slotFor(context, args.textBuilder, name: 'textBuilder'),
    attachments: args.attachments.build(context) ?? const [],
    time: args.time.build(context),
    now: args.now.build(context),
    status: args.status.build(context),
    badge: args.badge,
    cover: args.cover.build(context),
    actions: args.actions.build(context) ?? const [],
    above: slotFor(context, args.above, name: 'above'),
    below: slotFor(context, args.below, name: 'below'),
    outgoing: args.outgoing,
    edited: args.edited,
    deleted: args.deleted,
    showAvatar: args.showAvatar,
    showTime: args.showTime,
    semanticsLabel: args.semanticsLabel,
    editedLabel: args.editedLabel,
    deletedLabel: args.deletedLabel,
    replyLabel: args.replyLabel,
    messageOptionsLabel: args.messageOptionsLabel,
    customStyle: args.customStyle.build(context),
    onMediaPressed: args.pressable
        ? reportValue(context, 'onMediaPressed')
        : null,
    onFilePressed: args.pressable
        ? reportValue(context, 'onFilePressed')
        : null,
    onRetryPressed: args.pressable
        ? reportCallback(context, 'onRetryPressed')
        : null,
    onDiscardPressed: args.pressable
        ? reportCallback(context, 'onDiscardPressed')
        : null,
    onReplyPressed: args.pressable
        ? reportCallback(context, 'onReplyPressed')
        : null,
    onLongPress: args.pressable
        ? (at) => reportCallback(context, 'onLongPress')()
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
    build: _accessible,
    states: _contrastStates,
  ),
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: accessibilitySetup,
);

const _textScenario = 'Messaging - a received text message';
const _richScenario = 'Support - a message with a title, a cover, and actions';
const _filesScenario = 'Shop - a message with a file and pictures';
const _sentScenario = 'Team chat - a message the user sent';
const _failedScenario = 'Booking - a message that failed to send';

Widget _scene(BuildContext context, Widget message) => ColumnLayout(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  gap: context.theme.space.xs,
  style: WidgetStyle(padding: EdgeInsets.all(context.theme.space.md)),
  children: [message],
);

Widget _textScene(BuildContext context) => _scene(context, _received(context));

Widget _richScene(BuildContext context) => _scene(context, _rich(context));

Widget _filesScene(BuildContext context) =>
    _scene(context, _withAttachments(context));

Widget _sentScene(BuildContext context) =>
    _scene(context, _sent(context, StratumChatSendStatus.read));

Widget _failedScene(BuildContext context) =>
    _scene(context, _sent(context, StratumChatSendStatus.failed));

final $Example = _Story(
  scenarios: [
    ExampleScenario(name: _textScenario, scene: _textScene),
    ExampleScenario(name: _richScenario, scene: _richScene),
    ExampleScenario(name: _filesScenario, scene: _filesScene),
    ExampleScenario(name: _sentScenario, scene: _sentScene),
    ExampleScenario(name: _failedScenario, scene: _failedScene),
  ],
  args: _fixedKnobs(),
  builder: _frameChild,
  setup: exampleSetup,
);
