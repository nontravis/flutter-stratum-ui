import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_attachment.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_send_status.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat_message/stratum_chat_message_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_ratio.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/display/image/image.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../display/image_knobs.dart' show samplePicturePath;
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/slot_preset.dart';
import 'file_attachment_knobs.dart' show sampleFiles;
import 'media_attachment_knobs.dart'
    show sampleMedia, sampleTallMedia, sampleWideMedia;

/// One field per `StratumChatMessage` constructor param but the four
/// callbacks, the `argsType` of its stories, then the helper knob `pressable`.
///
/// The callbacks have no field: the story passes callbacks that report
/// `onMediaPressed called` and the like. `pressable` decides whether all four
/// are set, which turns each picture, file name, Retry, and discard icon into
/// a control.
class ChatMessageKnobs {
  const ChatMessageKnobs({
    required this.sender,
    required this.avatar,
    this.title,
    required this.text,
    this.textBuilder = SlotPreset.none,
    required this.attachments,
    required this.time,
    required this.now,
    required this.status,
    this.badge,
    required this.cover,
    required this.actions,
    this.above = SlotPreset.none,
    this.below = SlotPreset.none,
    this.outgoing = false,
    this.edited = false,
    this.deleted = false,
    this.showAvatar = true,
    this.showTime = true,
    this.semanticsLabel,
    this.editedLabel,
    this.deletedLabel,
    this.replyLabel,
    this.messageOptionsLabel,
    required this.customStyle,
    this.pressable = true,
  });

  final RequiredPreset<String> sender;
  final Preset<ImageProvider> avatar;
  final String? title;
  final Preset<String> text;
  final SlotPreset textBuilder;
  final Preset<List<StratumChatAttachment>> attachments;
  final Preset<DateTime> time;
  final Preset<DateTime> now;
  final Preset<StratumChatSendStatus> status;
  final String? badge;
  final Preset<Widget> cover;
  final Preset<List<Widget>> actions;
  final SlotPreset above;
  final SlotPreset below;
  final bool outgoing;
  final bool edited;
  final bool deleted;
  final bool showAvatar;
  final bool showTime;
  final String? semanticsLabel;
  final String? editedLabel;
  final String? deletedLabel;
  final String? replyLabel;
  final String? messageOptionsLabel;
  final Preset<StratumChatMessageCustomStyle> customStyle;
  final bool pressable;
}

const _anna = SampleText(th: 'สมหญิง ใจดี', en: 'Anna');
const _ben = SampleText(th: 'วิชัย รักไทย', en: 'Ben');

/// The sender names a sample message shows.
final chatMessageSenderPresets = <RequiredPreset<String>>[
  RequiredPreset(_anna.en, _anna.of),
  RequiredPreset(_ben.en, _ben.of),
];

/// The first sender, for scenes that fix one.
String chatMessageSender(BuildContext context) => _anna.of(context);

/// `None`, which draws the sender's initials, then a sample picture.
final chatMessageAvatarPresets = <Preset<ImageProvider>>[
  const Preset.none(),
  const Preset('Picture', _samplePicture),
];

ImageProvider _samplePicture(BuildContext context) =>
    const AssetImage(samplePicturePath);

const _short = SampleText(
  th: 'สวัสดี นี่เป็นข้อความตัวอย่างสั้น ๆ',
  en: 'Hi, this is just a simple message',
);
const _long = SampleText(
  th:
      'ขอบคุณสำหรับข้อมูลเมื่อวานนี้ ผมอ่านรายงานทั้งหมดแล้ว และมีข้อสังเกต'
      'สามข้อที่อยากคุยกันต่อในการประชุมสัปดาห์หน้า',
  en:
      'Thanks for the update yesterday. I read the whole report and have '
      'three notes I would like to talk through at next week\'s meeting.',
);

/// The text a sample message shows: a short line, a long one that wraps, then
/// `None`, which draws no text.
final chatMessageTextPresets = <Preset<String>>[
  Preset('Short', _short.of),
  Preset('Long', _long.of),
  const Preset.none(),
];

/// The short sample text of the current language.
String chatMessageShortText(BuildContext context) => _short.of(context);

/// The long sample text of the current language.
String chatMessageLongText(BuildContext context) => _long.of(context);

/// `None`, then two and four pictures, one tall and one wide picture, one
/// file, and two pictures with two files.
final chatMessageAttachmentPresets = <Preset<List<StratumChatAttachment>>>[
  const Preset.none(),
  Preset('Two pictures', (context) => sampleMedia(context, 2)),
  Preset('Four pictures', (context) => sampleMedia(context, 4)),
  const Preset('One tall picture', sampleTallMedia),
  const Preset('One wide picture', sampleWideMedia),
  Preset('One file', (context) => sampleFiles(context, 1)),
  Preset(
    'Pictures and files',
    (context) => [...sampleMedia(context, 2), ...sampleFiles(context, 2)],
  ),
];

/// Five minutes ago, three hours ago, three days ago, then `None`.
final chatMessageTimePresets = <Preset<DateTime>>[
  Preset(
    '5 minutes ago',
    (context) => DateTime.now().subtract(const Duration(minutes: 5)),
  ),
  Preset(
    '3 hours ago',
    (context) => DateTime.now().subtract(const Duration(hours: 3)),
  ),
  Preset(
    '3 days ago',
    (context) => DateTime.now().subtract(const Duration(days: 3)),
  ),
  const Preset.none(),
];

/// `None`, which reads the clock, then a fixed moment.
final chatMessageNowPresets = <Preset<DateTime>>[
  const Preset.none(),
  Preset('Dec 12 2026, 10:00', (context) => DateTime(2026, 12, 12, 10)),
];

/// `None`, then each send status.
final chatMessageStatusPresets = <Preset<StratumChatSendStatus>>[
  const Preset.none(),
  for (final status in StratumChatSendStatus.values)
    Preset(status.name, (context) => status),
];

const _coverLabel = SampleText(th: 'ภาพปก', en: 'Cover picture');

/// `None`, then a sample picture in the 16:10 box Figma draws the cover in.
final chatMessageCoverPresets = <Preset<Widget>>[
  const Preset.none(),
  Preset(
    'Picture',
    (context) => StratumImage(
      image: const AssetImage('assets/sample_ocean.png'),
      semanticLabel: _coverLabel.of(context),
      ratio: StratumMediaRatio.r16x10,
    ),
  ),
];

const _track = SampleText(th: 'ติดตามพัสดุ', en: 'Track order');
const _details = SampleText(th: 'ดูรายละเอียด', en: 'View details');

/// `None`, then two buttons.
final chatMessageActionPresets = <Preset<List<Widget>>>[
  const Preset.none(),
  Preset(
    'Two actions',
    (context) => [
      StratumButton(label: _details.of(context), onPressed: () {}),
      StratumButton(label: _track.of(context), onPressed: () {}),
    ],
  ),
];

/// `None`, which draws the theme's colors, then two own looks: a brand bubble
/// and a dark time.
final chatMessageCustomStylePresets = <Preset<StratumChatMessageCustomStyle>>[
  const Preset.none(),
  Preset(
    'Brand bubble',
    (context) => StratumChatMessageCustomStyle(
      bubbleColor: context.theme.color.background.color.brand,
      textColor: context.theme.color.text.defaults.primaryOnColor,
    ),
  ),
  Preset(
    'Dark time',
    (context) => StratumChatMessageCustomStyle(
      timeColor: context.theme.color.text.defaults.primary,
    ),
  ),
];
