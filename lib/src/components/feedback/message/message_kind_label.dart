import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The word an alert speaks for [kind]: [kindLabel] when given, else the
/// built-in name in the language of [context]'s locale.
///
/// Internal: no barrel exports this file.
String messageKindLabel(
  BuildContext context,
  FeedbackState kind,
  String? kindLabel,
) {
  if (kindLabel != null) return kindLabel;
  final labels = builtInLabelsOf(context);
  return switch (kind) {
    FeedbackState.positive => labels.noticePositiveLabel,
    FeedbackState.negative => labels.noticeNegativeLabel,
    FeedbackState.warning => labels.noticeWarningLabel,
    FeedbackState.info => labels.noticeInfoLabel,
  };
}
