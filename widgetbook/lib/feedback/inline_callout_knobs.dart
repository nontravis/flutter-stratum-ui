import 'package:flutter_stratum_ui/src/components/common/model/feedback_accent/stratum_feedback_accent.dart';
import 'package:flutter_stratum_ui/src/components/common/model/callout/stratum_inline_callout_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/feedback_action/stratum_feedback_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/feedback_action/stratum_feedback_link.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/preset.dart';

/// One field per `StratumInlineCallout` constructor param, then the helper knob,
/// the `argsType` of its stories.
///
/// `onClose` has no field: `closable` switches it, and the story passes a
/// callback that reports `onClose called`.
class InlineCalloutKnobs {
  const InlineCalloutKnobs({
    required this.description,
    required this.title,
    required this.closeLabel,
    this.showIcon = true,
    required this.primaryAction,
    required this.secondaryAction,
    required this.link,
    this.accent = StratumFeedbackAccent.light,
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
  final bool showIcon;
  final Preset<StratumFeedbackAction> primaryAction;
  final Preset<StratumFeedbackAction> secondaryAction;
  final Preset<StratumFeedbackLink> link;
  final StratumFeedbackAccent accent;
  final WidgetSize? size;
  final Preset<double> customWidth;
  final Preset<double> customHeight;
  final ThemeMode? themeMode;
  final Preset<StratumInlineCalloutCustomStyle> customStyle;
  final bool closable;
}
