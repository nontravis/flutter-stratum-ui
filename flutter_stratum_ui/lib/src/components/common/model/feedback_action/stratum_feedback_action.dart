import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_feedback_action.freezed.dart';

/// One button on a message widget: a tap runs [onPressed].
@valueModel
class StratumFeedbackAction with _$StratumFeedbackAction {
  const new({required this.label, required this.onPressed})
    : assert(label != '', 'StratumFeedbackAction.label must not be empty.');

  /// The button's text, one to three words that start with a verb; an empty
  /// string asserts in debug builds.
  final String label;

  final VoidCallback onPressed;
}
