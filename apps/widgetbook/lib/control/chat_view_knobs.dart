import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_attachment.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_first_load.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_message_data.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_send_status.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_upload.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_user.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat_view/stratum_chat_view_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/preset.dart';
import '../kit/sample_text.dart';
import 'file_attachment_knobs.dart' show sampleFiles;
import 'media_attachment_knobs.dart' show sampleMedia;

/// One field per `StratumChatView` constructor param but the callbacks, the
/// `argsType` of its stories, then the helper knob `pressable`.
///
/// The callbacks have no field: the story passes callbacks that report
/// `onSend called` and the like, and its demo answers a send and a load of
/// older messages. `pressable` decides whether the four callbacks of a
/// message are set, which turns each picture, file name, Retry, and discard
/// icon into a control.
class ChatViewKnobs {
  const ChatViewKnobs({
    required this.messages,
    required this.currentUser,
    required this.thread,
    required this.uploads,
    required this.typingUsers,
    required this.editing,
    this.firstLoad = StratumChatFirstLoad.done,
    this.hasOlder = false,
    required this.now,
    required this.errorText,
    this.placeholder,
    this.fieldLabel,
    this.emptyLabel,
    this.loadErrorText,
    this.retryLabel,
    this.jumpToLatestLabel,
    required this.newMessagesLabel,
    required this.typingLabel,
    this.replyLabel,
    this.editedLabel,
    this.deletedLabel,
    required this.replyToLabel,
    this.closeLabel,
    this.originalMessageLabel,
    this.messageOptionsLabel,
    this.stopLabel,
    this.copyLabel,
    this.regenerateLabel,
    this.alertNoteLabel,
    this.alertTipLabel,
    this.alertImportantLabel,
    this.alertWarningLabel,
    this.alertCautionLabel,
    required this.customStyle,
    this.pressable = true,
  });

  final RequiredPreset<List<StratumChatMessageData>> messages;
  final RequiredPreset<StratumChatUser> currentUser;
  final RequiredPreset<String> thread;
  final Preset<List<StratumChatUpload>> uploads;
  final Preset<List<StratumChatUser>> typingUsers;
  final Preset<StratumChatMessageData> editing;
  final StratumChatFirstLoad firstLoad;
  final bool hasOlder;
  final Preset<DateTime> now;
  final Preset<String> errorText;
  final String? placeholder;
  final String? fieldLabel;
  final String? emptyLabel;
  final String? loadErrorText;
  final String? retryLabel;
  final String? jumpToLatestLabel;
  final Preset<String Function(int count)> newMessagesLabel;
  final Preset<String Function(String names)> typingLabel;
  final String? replyLabel;
  final String? editedLabel;
  final String? deletedLabel;
  final Preset<String Function(String author)> replyToLabel;
  final String? closeLabel;
  final String? originalMessageLabel;
  final String? messageOptionsLabel;
  final String? stopLabel;
  final String? copyLabel;
  final String? regenerateLabel;
  final String? alertNoteLabel;
  final String? alertTipLabel;
  final String? alertImportantLabel;
  final String? alertWarningLabel;
  final String? alertCautionLabel;
  final Preset<StratumChatViewCustomStyle> customStyle;
  final bool pressable;
}

const _me = SampleText(th: 'ฉัน', en: 'Me');
const _anna = SampleText(th: 'สมหญิง ใจดี', en: 'Anna');

/// The reader of every sample thread.
StratumChatUser sampleChatMe(BuildContext context) =>
    StratumChatUser(id: 'me', name: _me.of(context));

/// The other person of every sample thread.
StratumChatUser sampleChatOther(BuildContext context) =>
    StratumChatUser(id: 'anna', name: _anna.of(context));

/// The moment the sample messages count their time from.
final DateTime sampleChatNow = DateTime(2026, 12, 12, 10);

const _lines = [
  SampleText(th: 'สวัสดีค่ะ มีอะไรให้ช่วยไหมคะ', en: 'Hi, how can we help?'),
  SampleText(th: 'ขอเปลี่ยนสินค้าชิ้นนี้ได้ไหม', en: 'Can I swap this item?'),
  SampleText(
    th: 'ได้ค่ะ ส่งเลขที่คำสั่งซื้อมาให้หน่อยนะคะ',
    en: 'Of course. Send me the order number, please.',
  ),
  SampleText(th: 'เลขที่ 48213 ค่ะ', en: 'It is order 48213.'),
  SampleText(
    th: 'ขอบคุณค่ะ กำลังตรวจสอบให้ รอสักครู่นะคะ',
    en: 'Thanks. I am checking it now, one moment.',
  ),
  SampleText(th: 'ได้เลยครับ', en: 'Sure, take your time.'),
];

/// The message numbered [number] of the sample thread: an even number is the
/// reader's, an odd one the other person's, and a higher number is newer.
StratumChatMessageData sampleChatMessage(
  BuildContext context,
  int number, {
  StratumChatSendStatus? status,
  List<StratumChatAttachment> attachments = const [],
}) {
  final mine = number.isEven;
  return StratumChatMessageData(
    id: 'm$number',
    author: mine ? sampleChatMe(context) : sampleChatOther(context),
    time: sampleChatNow.subtract(Duration(minutes: (200 - number) * 20)),
    text: _lines[number % _lines.length].of(context),
    status: mine ? (status ?? StratumChatSendStatus.read) : null,
    attachments: attachments,
  );
}

/// The numbers a thread of [count] messages starts at, which leaves room for
/// older messages under it.
const int sampleChatFirstNumber = 101;

/// [count] messages, the first numbered [first].
List<StratumChatMessageData> sampleChatThread(
  BuildContext context,
  int count, {
  int first = sampleChatFirstNumber,
}) => [
  for (var number = first; number < first + count; number++)
    sampleChatMessage(context, number),
];

/// The markdown an assistant answers with: a heading, a list, an alert, and a
/// code block.
const String sampleChatAnswer =
    '## Plan\n\n- Read the **order**\n- Check the stock\n\n'
    '> [!TIP]\n> Ask for the order number first.\n\n'
    '```dart\nprint(order);\n```';

/// The sample thread with an assistant's answer last, still streaming when
/// [streaming] is true.
List<StratumChatMessageData> sampleChatAssistantThread(
  BuildContext context, {
  required bool streaming,
}) => [
  ...sampleChatThread(context, 4),
  StratumChatMessageData(
    id: 'assistant',
    author: const StratumChatUser(id: 'assistant', name: 'Assistant'),
    time: sampleChatNow.subtract(const Duration(minutes: 1)),
    text: sampleChatAnswer,
    streaming: streaming,
    isAssistant: true,
  ),
];

/// A long thread, a short one, an empty one, one whose last message failed to
/// send, one with pictures and files, and two with an assistant's answer.
final chatViewMessagePresets = <RequiredPreset<List<StratumChatMessageData>>>[
  RequiredPreset('Long thread', (context) => sampleChatThread(context, 40)),
  RequiredPreset('Short thread', (context) => sampleChatThread(context, 5)),
  const RequiredPreset('Empty', _empty),
  RequiredPreset(
    'A failed send',
    (context) => [
      ...sampleChatThread(context, 5),
      sampleChatMessage(
        context,
        sampleChatFirstNumber + 5,
        status: StratumChatSendStatus.failed,
      ),
    ],
  ),
  RequiredPreset(
    'Pictures and files',
    (context) => [
      for (final message in sampleChatThread(context, 6))
        if (message.id == 'm103')
          message.copyWith(attachments: sampleMedia(context, 2))
        else if (message.id == 'm104')
          message.copyWith(attachments: sampleFiles(context, 1))
        else
          message,
    ],
  ),
  RequiredPreset(
    'An assistant answer',
    (context) => sampleChatAssistantThread(context, streaming: false),
  ),
  RequiredPreset(
    'A streaming answer',
    (context) => sampleChatAssistantThread(context, streaming: true),
  ),
];

List<StratumChatMessageData> _empty(BuildContext context) => const [];

/// The reader of the sample threads.
final chatViewUserPresets = <RequiredPreset<StratumChatUser>>[
  RequiredPreset(_me.en, sampleChatMe),
];

/// A fixed moment, so the times read the same, then `None`, which reads the
/// clock.
final chatViewNowPresets = <Preset<DateTime>>[
  Preset('Dec 12 2026, 10:00', (context) => sampleChatNow),
  const Preset.none(),
];

/// `None`, which words the pill as "3 new messages", then a wording of the
/// app's own.
final chatViewNewMessagesLabelPresets = <Preset<String Function(int count)>>[
  const Preset.none(),
  Preset(
    'Unread',
    (context) =>
        (count) => '$count unread',
  ),
];

/// `None`, which shows nobody, then one person, then two.
final chatViewTypingUsersPresets = <Preset<List<StratumChatUser>>>[
  const Preset.none(),
  Preset('Anna', (context) => [sampleChatOther(context)]),
  Preset(
    'Anna and Ben',
    (context) => [
      sampleChatOther(context),
      const StratumChatUser(id: 'ben', name: 'Ben'),
    ],
  ),
];

/// `None`, which leaves edit mode off, then one of the reader's own messages
/// of the long sample thread.
final chatViewEditingPresets = <Preset<StratumChatMessageData>>[
  const Preset.none(),
  Preset(
    'An own message',
    (context) => sampleChatMessage(context, sampleChatFirstNumber + 1),
  ),
];

/// `None`, which words the indicator as "Anna is typing", then a wording of
/// the app's own.
final chatViewTypingLabelPresets = <Preset<String Function(String names)>>[
  const Preset.none(),
  Preset(
    'Writing',
    (context) =>
        (names) => '$names writes',
  ),
];

/// `None`, which words the bar as "Reply to Anna", then a wording of the
/// app's own.
final chatViewReplyToLabelPresets = <Preset<String Function(String author)>>[
  const Preset.none(),
  Preset(
    'Answering',
    (context) =>
        (author) => 'Answering $author',
  ),
];

/// `None`, which draws the theme's looks, then a brand text and brand buttons.
final chatViewCustomStylePresets = <Preset<StratumChatViewCustomStyle>>[
  const Preset.none(),
  Preset(
    'Brand looks',
    (context) => StratumChatViewCustomStyle(
      textColor: context.theme.color.text.color.brand,
      pillStyle: StratumButtonCustomStyle(
        foreground: context.theme.color.text.color.brand,
      ),
      jumpButtonStyle: StratumIconButtonCustomStyle(
        foreground: context.theme.color.text.color.brand,
      ),
    ),
  ),
];
