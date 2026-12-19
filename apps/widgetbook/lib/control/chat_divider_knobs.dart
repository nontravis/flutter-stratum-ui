import 'package:flutter_stratum_ui/src/components/common/model/chat_divider/stratum_chat_divider_custom_style.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';

import '../kit/preset.dart';

/// One field per `StratumChatDivider` constructor param, the `argsType` of its
/// stories.
class ChatDividerKnobs {
  const ChatDividerKnobs({
    required this.day,
    required this.now,
    this.showDivider = true,
    this.label,
    required this.customStyle,
  });

  final RequiredPreset<DateTime> day;
  final Preset<DateTime> now;
  final bool showDivider;
  final String? label;
  final Preset<StratumChatDividerCustomStyle> customStyle;
}

/// Noon of the day [daysAgo] days before today, in local time.
DateTime _daysAgo(int daysAgo) {
  final today = DateTime.now();
  return DateTime(today.year, today.month, today.day - daysAgo, 12);
}

/// The days a divider starts: today, yesterday, and one that reads as a short
/// date.
final chatDividerDayPresets = <RequiredPreset<DateTime>>[
  RequiredPreset('Today', (context) => _daysAgo(0)),
  RequiredPreset('Yesterday', (context) => _daysAgo(1)),
  RequiredPreset('Five days ago', (context) => _daysAgo(5)),
];

/// The `now` presets: `None`, which reads the clock, then a clock one day
/// ahead, which moves today's divider to "Yesterday".
final chatDividerNowPresets = <Preset<DateTime>>[
  const Preset.none(),
  Preset('One day ahead', (context) => _daysAgo(-1)),
];

/// `None`, which draws the theme's colors, then two own looks: a brand label
/// and a stronger line.
final chatDividerCustomStylePresets = <Preset<StratumChatDividerCustomStyle>>[
  const Preset.none(),
  Preset(
    'Brand label',
    (context) => StratumChatDividerCustomStyle(
      labelColor: context.theme.color.text.color.brand,
    ),
  ),
  Preset(
    'Strong line',
    (context) => StratumChatDividerCustomStyle(
      lineColor: context.theme.color.border.defaults.contrast,
    ),
  ),
];
