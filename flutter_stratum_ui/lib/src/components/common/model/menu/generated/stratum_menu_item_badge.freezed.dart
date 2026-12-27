// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_menu_item_badge.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumMenuItemBadge {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumMenuItemBadge);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'StratumMenuItemBadge()';
}


}

/// @nodoc
class $StratumMenuItemBadgeCopyWith<$Res>  {
$StratumMenuItemBadgeCopyWith(StratumMenuItemBadge _, $Res Function(StratumMenuItemBadge) __);
}



/// @nodoc


class StratumMenuItemBadgeText extends StratumMenuItemBadge {
  const StratumMenuItemBadgeText(this.label): assert(label != '', 'A text badge needs a label'),super._();
  

 final  String label;

/// Create a copy of StratumMenuItemBadge
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumMenuItemBadgeTextCopyWith<StratumMenuItemBadgeText> get copyWith => _$StratumMenuItemBadgeTextCopyWithImpl<StratumMenuItemBadgeText>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumMenuItemBadgeText&&(identical(other.label, label) || other.label == label));
}


@override
int get hashCode {
    return Object.hash(runtimeType,label);
}

@override
String toString() {
    return 'StratumMenuItemBadge.text(label: $label)';
}


}

/// @nodoc
abstract mixin class $StratumMenuItemBadgeTextCopyWith<$Res> implements $StratumMenuItemBadgeCopyWith<$Res> {
  factory $StratumMenuItemBadgeTextCopyWith(StratumMenuItemBadgeText value, $Res Function(StratumMenuItemBadgeText) _then) = _$StratumMenuItemBadgeTextCopyWithImpl;
@useResult
$Res call({
 String label
});




}
/// @nodoc
class _$StratumMenuItemBadgeTextCopyWithImpl<$Res>
    implements $StratumMenuItemBadgeTextCopyWith<$Res> {
  _$StratumMenuItemBadgeTextCopyWithImpl(this._self, this._then);

  final StratumMenuItemBadgeText _self;
  final $Res Function(StratumMenuItemBadgeText) _then;

/// Create a copy of StratumMenuItemBadge
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? label = null,}) {
  return _then(StratumMenuItemBadgeText(
null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class StratumMenuItemBadgeCount extends StratumMenuItemBadge {
  const StratumMenuItemBadgeCount(this.count, {this.max = 99}): assert(max > 0, 'A count badge needs a max above zero'),super._();
  

 final  int count;
@JsonKey() final  int max;

/// Create a copy of StratumMenuItemBadge
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumMenuItemBadgeCountCopyWith<StratumMenuItemBadgeCount> get copyWith => _$StratumMenuItemBadgeCountCopyWithImpl<StratumMenuItemBadgeCount>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumMenuItemBadgeCount&&(identical(other.count, count) || other.count == count)&&(identical(other.max, max) || other.max == max));
}


@override
int get hashCode {
    return Object.hash(runtimeType,count,max);
}

@override
String toString() {
    return 'StratumMenuItemBadge.count(count: $count, max: $max)';
}


}

/// @nodoc
abstract mixin class $StratumMenuItemBadgeCountCopyWith<$Res> implements $StratumMenuItemBadgeCopyWith<$Res> {
  factory $StratumMenuItemBadgeCountCopyWith(StratumMenuItemBadgeCount value, $Res Function(StratumMenuItemBadgeCount) _then) = _$StratumMenuItemBadgeCountCopyWithImpl;
@useResult
$Res call({
 int count, int max
});




}
/// @nodoc
class _$StratumMenuItemBadgeCountCopyWithImpl<$Res>
    implements $StratumMenuItemBadgeCountCopyWith<$Res> {
  _$StratumMenuItemBadgeCountCopyWithImpl(this._self, this._then);

  final StratumMenuItemBadgeCount _self;
  final $Res Function(StratumMenuItemBadgeCount) _then;

/// Create a copy of StratumMenuItemBadge
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? count = null,Object? max = null,}) {
  return _then(StratumMenuItemBadgeCount(
null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,max: null == max ? _self.max : max // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
