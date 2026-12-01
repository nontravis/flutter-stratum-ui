import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_toast_action.freezed.dart';

/// One button on a notice: a tap runs [onPressed] and closes the notice.
@valueModel
class StratumToastAction with _$StratumToastAction {
  const new({required this.label, required this.onPressed})
    : assert(label != '', 'StratumToastAction.label must not be empty.');

  /// The button's text; an empty string asserts in debug builds.
  final String label;
  final VoidCallback onPressed;
}
