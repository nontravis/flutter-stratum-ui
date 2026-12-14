import 'package:flutter_stratum_ui/src/components/common/model/feedback_accent/stratum_feedback_accent.dart';
import 'package:flutter_stratum_ui/src/components/common/model/alert/stratum_inline_alert_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/feedback_action/stratum_feedback_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/feedback_action/stratum_feedback_link.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/preset.dart';

/// One field per `StratumInlineAlert` constructor param, then the helper
/// knob, the `argsType` of its stories.
///
/// `onClose` has no field: `closable` switches it, and the story passes a
/// callback that reports `onClose called`.
class InlineAlertKnobs {
  const InlineAlertKnobs({
    required this.description,
    required this.title,
    required this.closeLabel,
    required this.kindLabel,
    this.announce = false,
    this.showIcon = true,
    required this.primaryAction,
    required this.secondaryAction,
    required this.link,
    this.accent = StratumFeedbackAccent.light,
    this.feedbackState,
    this.size,
    required this.customWidth,
    required this.customHeight,
    this.themeMode,
    required this.customStyle,
    this.closable = false,
  });

  final RequiredPreset<String> description;
  final Preset<String> title;
  final Preset<String> closeLabel;
  final Preset<String> kindLabel;
  final bool? announce;
  final bool showIcon;
  final Preset<StratumFeedbackAction> primaryAction;
  final Preset<StratumFeedbackAction> secondaryAction;
  final Preset<StratumFeedbackLink> link;
  final StratumFeedbackAccent accent;
  final FeedbackState? feedbackState;
  final WidgetSize? size;
  final Preset<double> customWidth;
  final Preset<double> customHeight;
  final ThemeMode? themeMode;
  final Preset<StratumInlineAlertCustomStyle> customStyle;
  final bool closable;
}
