import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_dropdown_option.freezed.dart';

/// One option of a dropdown list: the [value] the app receives and the
/// [label] the user reads.
@valueModel
abstract class StratumDropdownOption<T extends Object>
    with _$StratumDropdownOption<T> {
  @Assert('label.length > 0', 'A dropdown option needs a label')
  const factory({
    /// The value the app receives when the user picks the option.
    required T value,

    /// The text of the option's row, and of the field once it is picked.
    required String label,

    /// A line under the label in the option's row; null draws none.
    String? description,

    /// A decorative icon before the label in the option's row; null draws
    /// none.
    IconData? icon,

    /// Whether the row takes no focus and no pick.
    @Default(false) bool disabled,
  }) = _StratumDropdownOption<T>;

  const new _();
}
