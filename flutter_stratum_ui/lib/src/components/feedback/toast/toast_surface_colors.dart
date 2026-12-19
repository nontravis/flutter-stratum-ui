import 'package:flutter_stratum_ui/src/components/common/model/feedback_accent/stratum_feedback_accent.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The surface fill of a notice of [kind] at [accent]: the popover fill on
/// the light and medium accents; on the strong one, the kind's own fill, or
/// the inverse fill with no kind.
///
/// The look and the stack's slivers read it, so a sliver never drifts from
/// the notice in front of it.
Color toastFillOf(
  StratumTheme theme,
  FeedbackState? kind,
  StratumFeedbackAccent accent,
) {
  final background = theme.color.background;
  if (accent != StratumFeedbackAccent.strong) {
    return background.control.popover;
  }
  return switch (kind) {
    null => background.defaults.normalInverse,
    FeedbackState.info => background.color.blue,
    FeedbackState.negative => background.color.negative,
    FeedbackState.warning => background.color.warning,
    FeedbackState.positive => background.color.positive,
  };
}

/// The icon color of [kind] on the light and medium accents, which is also
/// the medium accent's bar color: `info` reads brand and no kind the neutral
/// icon color.
Color toastSoftIconOf(StratumTheme theme, FeedbackState? kind) {
  final icon = theme.color.icon;
  return switch (kind) {
    FeedbackState.positive => icon.color.positive,
    FeedbackState.negative => icon.color.negative,
    FeedbackState.warning => icon.color.warning,
    FeedbackState.info => icon.color.brand,
    null => icon.defaults.primary,
  };
}
