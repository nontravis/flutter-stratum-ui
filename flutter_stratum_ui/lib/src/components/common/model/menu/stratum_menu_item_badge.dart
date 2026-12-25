import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_menu_item_badge.freezed.dart';

/// The badge of a menu row or group heading: a short word or a number.
///
/// A developer sets the content only; the row picks the size and color.
@valueModel
sealed class StratumMenuItemBadge with _$StratumMenuItemBadge {
  /// A short word, such as "New" or a status.
  @Assert("label != ''", 'A text badge needs a label')
  const factory text(String label) = StratumMenuItemBadgeText;

  /// A number, shown as `"$max+"` once [count] passes [max]; a [count] of zero
  /// or below shows as given.
  @Assert('max > 0', 'A count badge needs a max above zero')
  const factory count(int count, {@Default(99) int max}) =
      StratumMenuItemBadgeCount;

  const new _();

  /// The text the badge draws, which a screen reader reads as the row's value.
  String get shownText => switch (this) {
    StratumMenuItemBadgeText(:final label) => label,
    StratumMenuItemBadgeCount(:final count, :final max) =>
      count > max ? '$max+' : '$count',
  };
}
