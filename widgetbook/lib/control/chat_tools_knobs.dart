import 'package:flutter_stratum_ui/src/components/common/model/chat_tools/stratum_chat_tools_custom_style.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';

import '../kit/preset.dart';

/// One field per `StratumChatTools` constructor param, the `argsType` of its
/// stories.
///
/// The six callbacks have no field: the story passes callbacks that report
/// `onAttachFilePressed called` and the like. The show flags decide which
/// tools the story draws.
class ChatToolsKnobs {
  const ChatToolsKnobs({
    this.showFile = true,
    this.showCamera = true,
    this.showMedia = true,
    this.showEmoji = true,
    this.canSend = true,
    this.streaming = false,
    this.attachFileLabel,
    this.takePhotoLabel,
    this.addMediaLabel,
    this.addEmojiLabel,
    this.sendLabel,
    this.stopLabel,
    this.disabled = false,
    required this.customStyle,
  });

  final bool showFile;
  final bool showCamera;
  final bool showMedia;
  final bool showEmoji;
  final bool canSend;
  final bool streaming;
  final String? attachFileLabel;
  final String? takePhotoLabel;
  final String? addMediaLabel;
  final String? addEmojiLabel;
  final String? sendLabel;
  final String? stopLabel;
  final bool disabled;
  final Preset<StratumChatToolsCustomStyle> customStyle;
}

/// `None`, which draws the theme's colors, then two own looks: brand tools
/// and a primary send.
final chatToolsCustomStylePresets = <Preset<StratumChatToolsCustomStyle>>[
  const Preset.none(),
  Preset(
    'Brand tools',
    (context) => StratumChatToolsCustomStyle(
      toolColor: context.theme.color.icon.color.brand,
    ),
  ),
  Preset(
    'Primary send',
    (context) => StratumChatToolsCustomStyle(
      sendColor: context.theme.color.icon.defaults.primary,
    ),
  ),
];
