import 'package:flutter_stratum_ui/src/components/common/model/chat/stratum_chat_send_status.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chat_status/stratum_chat_status_custom_style.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';

import '../kit/preset.dart';

/// One field per `StratumChatStatus` constructor param, the `argsType` of its
/// stories, then the helper knobs `retryable` and `discardable`.
///
/// The two callbacks have no field: the story passes callbacks that report
/// `onRetryPressed called` and the like. `retryable` and `discardable` decide
/// whether each callback is set, which makes Retry and the discard button show
/// on a failed status.
class ChatStatusKnobs {
  const ChatStatusKnobs({
    this.status = StratumChatSendStatus.sent,
    this.statusLabel,
    this.retryLabel,
    this.discardLabel,
    this.failedAnnouncement,
    required this.customStyle,
    this.retryable = true,
    this.discardable = true,
  });

  final StratumChatSendStatus status;
  final String? statusLabel;
  final String? retryLabel;
  final String? discardLabel;
  final String? failedAnnouncement;
  final Preset<StratumChatStatusCustomStyle> customStyle;
  final bool retryable;
  final bool discardable;
}

/// `None`, which draws the theme's colors, then two own looks: full-strength
/// brand checks and a brand failure icon.
final chatStatusCustomStylePresets = <Preset<StratumChatStatusCustomStyle>>[
  const Preset.none(),
  Preset(
    'Brand checks',
    (context) => StratumChatStatusCustomStyle(
      checkColor: context.theme.color.icon.color.brand,
    ),
  ),
  Preset(
    'Brand failure icon',
    (context) => StratumChatStatusCustomStyle(
      failureIconColor: context.theme.color.icon.color.brand,
    ),
  ),
];
