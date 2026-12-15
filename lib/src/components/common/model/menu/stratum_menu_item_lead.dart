import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_menu_item_lead.freezed.dart';

/// The leading mark of a menu row, drawn before its label.
@valueModel
sealed class StratumMenuItemLead with _$StratumMenuItemLead {
  /// A decorative [icon].
  const factory icon(IconData icon) = StratumMenuItemLeadIcon;

  /// A circle avatar of [name], showing [image] or else the name's initials.
  const factory avatar({required String name, ImageProvider? image}) =
      StratumMenuItemLeadAvatar;
}
