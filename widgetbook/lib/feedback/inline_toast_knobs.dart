import 'package:flutter_stratum_ui/src/components/common/model/feedback_accent/stratum_feedback_accent.dart';
import 'package:flutter_stratum_ui/src/components/common/model/feedback_action/stratum_feedback_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/feedback_action/stratum_feedback_link.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_placement.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_notice.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/preset.dart';
import '../kit/slot_preset.dart';

/// One field per `StratumToastHost` constructor param, then one per
/// `showToast` param, the `argsType` of its stories.
class InlineToastKnobs {
  const InlineToastKnobs({
    this.child = SlotPreset.slot,
    required this.builder,
    required this.closeButtonLabel,
    required this.kindLabels,
    required this.focusShortcuts,
    required this.focusShortcutHint,
    required this.message,
    required this.title,
    this.kind,
    this.accent = StratumFeedbackAccent.light,
    this.layout = StratumToastLayout.inline,
    this.size,
    required this.primaryAction,
    required this.secondaryAction,
    required this.link,
    required this.placement,
    required this.customStyle,
  });

  final SlotPreset child;
  final Preset<StratumToastBuilder> builder;
  final Preset<String> closeButtonLabel;
  final Preset<Map<FeedbackState, String>> kindLabels;
  final Preset<List<SingleActivator>> focusShortcuts;
  final Preset<String> focusShortcutHint;
  final RequiredPreset<String> message;
  final Preset<String> title;
  final FeedbackState? kind;
  final StratumFeedbackAccent accent;
  final StratumToastLayout layout;
  final WidgetSize? size;
  final Preset<StratumFeedbackAction> primaryAction;
  final Preset<StratumFeedbackAction> secondaryAction;
  final Preset<StratumFeedbackLink> link;
  final Preset<StratumToastPlacement> placement;
  final Preset<WidgetStyle> customStyle;
}
