import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_upload.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat_message_input/stratum_chat_message_input_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat_tools/stratum_chat_tools_custom_style.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../display/image_knobs.dart' show samplePicturePath;
import '../kit/preset.dart';
import '../kit/sample_text.dart';
import '../kit/slot_preset.dart';

/// One field per `StratumChatMessageInput` constructor param, the `argsType`
/// of its stories.
///
/// `controller` and `focusNode` have no field: the story's composer keeps its
/// own. The eight callbacks have no field: the story passes callbacks that
/// report `onSend called` and the like, and `removable` decides whether it
/// passes `onUploadRemoved`.
class ChatMessageInputKnobs {
  const ChatMessageInputKnobs({
    required this.thread,
    required this.uploads,
    this.above = SlotPreset.none,
    this.placeholder,
    this.fieldLabel,
    required this.errorText,
    this.attachFileLabel,
    this.takePhotoLabel,
    this.addMediaLabel,
    this.addEmojiLabel,
    this.sendLabel,
    this.stopLabel,
    required this.removeUploadLabel,
    required this.uploadingLabel,
    this.streaming = false,
    this.disabled = false,
    required this.customStyle,
    this.removable = true,
  });

  final RequiredPreset<String> thread;
  final Preset<List<StratumChatUpload>> uploads;
  final SlotPreset above;
  final String? placeholder;
  final String? fieldLabel;
  final Preset<String> errorText;
  final String? attachFileLabel;
  final String? takePhotoLabel;
  final String? addMediaLabel;
  final String? addEmojiLabel;
  final String? sendLabel;
  final String? stopLabel;
  final Preset<String Function(String name)> removeUploadLabel;
  final Preset<String Function(String name)> uploadingLabel;
  final bool streaming;
  final bool disabled;
  final Preset<StratumChatMessageInputCustomStyle> customStyle;
  final bool removable;
}

const _supportThread = SampleText(th: 'ทีมซัพพอร์ต', en: 'Support team');
const _designThread = SampleText(th: 'ทีมออกแบบ', en: 'Design review');

/// The thread names a sample composer writes to.
final chatMessageInputThreadPresets = <RequiredPreset<String>>[
  RequiredPreset(_supportThread.en, _supportThread.of),
  RequiredPreset(_designThread.en, _designThread.of),
];

/// The thread name of the current language, for scenes that fix one.
String chatMessageInputThread(BuildContext context) =>
    _supportThread.of(context);

const _receipt = SampleText(th: 'ใบเสร็จ.png', en: 'receipt.png');
const _photo = SampleText(th: 'รูปสินค้า.png', en: 'photo.png');
const _report = SampleText(th: 'รายงาน.pdf', en: 'report.pdf');

/// A finished upload with a picture.
StratumChatUpload sampleFinishedUpload(BuildContext context) =>
    StratumChatUpload(
      id: 'receipt',
      name: _receipt.of(context),
      preview: const AssetImage(samplePicturePath),
    );

/// An upload still on its way, with a picture.
StratumChatUpload sampleUploadingUpload(BuildContext context) =>
    StratumChatUpload(
      id: 'photo',
      name: _photo.of(context),
      preview: const AssetImage(samplePicturePath),
      uploading: true,
    );

/// A finished upload with no picture, which shows its file name.
StratumChatUpload sampleFileUpload(BuildContext context) =>
    StratumChatUpload(id: 'report', name: _report.of(context));

/// `None`, then a finished file, one still uploading, and a finished file
/// beside one with no picture.
final chatMessageInputUploadPresets = <Preset<List<StratumChatUpload>>>[
  const Preset.none(),
  Preset('One finished', (context) => [sampleFinishedUpload(context)]),
  Preset('One uploading', (context) => [sampleUploadingUpload(context)]),
  Preset(
    'Finished and file',
    (context) => [sampleFinishedUpload(context), sampleFileUpload(context)],
  ),
  Preset(
    'Many',
    (context) => [
      for (var i = 0; i < 6; i++)
        StratumChatUpload(
          id: 'many $i',
          name: '${_photo.of(context)} ${i + 1}',
          preview: const AssetImage(samplePicturePath),
        ),
    ],
  ),
];

const _tooLong = SampleText(
  th: 'ข้อความยาวเกินไป ส่งไม่ได้',
  en: 'The message is too long to send.',
);

/// `None`, which shows no error, then a message the server refused.
final chatMessageInputErrorPresets = <Preset<String>>[
  const Preset.none(),
  Preset(_tooLong.en, (context) => _tooLong.of(context)),
];

/// The refused-message text of the current language.
String chatMessageInputErrorText(BuildContext context) => _tooLong.of(context);

/// `None`, which draws the theme's look, then brand tools and bigger chips.
final chatMessageInputCustomStylePresets =
    <Preset<StratumChatMessageInputCustomStyle>>[
      const Preset.none(),
      Preset(
        'Brand tools',
        (context) => StratumChatMessageInputCustomStyle(
          tools: StratumChatToolsCustomStyle(
            toolColor: context.theme.color.icon.color.brand,
          ),
        ),
      ),
      Preset(
        'Big chips',
        (context) => const StratumChatMessageInputCustomStyle(chipSide: 140),
      ),
    ];

/// `None`, which reads "Remove" and the name, then a wording of the app's own.
final chatMessageInputRemoveLabelPresets =
    <Preset<String Function(String name)>>[
      const Preset.none(),
      Preset(
        'Drop the file',
        (context) =>
            (name) => 'Drop $name',
      ),
    ];

/// `None`, which reads the name and Loading, then a wording of the app's own.
final chatMessageInputUploadingLabelPresets =
    <Preset<String Function(String name)>>[
      const Preset.none(),
      Preset(
        'On its way',
        (context) =>
            (name) => '$name is on its way',
      ),
    ];
