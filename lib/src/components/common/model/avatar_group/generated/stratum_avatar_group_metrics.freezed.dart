// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_avatar_group_metrics.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumAvatarGroupMetrics {

/// The width of the ring around each avatar and the overflow button, which
/// parts them where they overlap.
 double get ringWidth;/// The space between two ringed boxes; negative, so each overlaps the one
/// before it.
 double get gap;
/// Create a copy of StratumAvatarGroupMetrics
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumAvatarGroupMetricsCopyWith<StratumAvatarGroupMetrics> get copyWith => _$StratumAvatarGroupMetricsCopyWithImpl<StratumAvatarGroupMetrics>(this as StratumAvatarGroupMetrics, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StratumAvatarGroupMetrics;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumAvatarGroupMetrics&&(identical(other.ringWidth, _this.ringWidth) || other.ringWidth == _this.ringWidth)&&(identical(other.gap, _this.gap) || other.gap == _this.gap));
}


@override
int get hashCode {
  final _this = this as StratumAvatarGroupMetrics;
  return Object.hash(runtimeType,_this.ringWidth,_this.gap);
}

@override
String toString() {
  final _this = this as StratumAvatarGroupMetrics;
  return 'StratumAvatarGroupMetrics(ringWidth: ${_this.ringWidth}, gap: ${_this.gap})';
}


}

/// @nodoc
abstract mixin class $StratumAvatarGroupMetricsCopyWith<$Res>  {
  factory $StratumAvatarGroupMetricsCopyWith(StratumAvatarGroupMetrics value, $Res Function(StratumAvatarGroupMetrics) _then) = _$StratumAvatarGroupMetricsCopyWithImpl;
@useResult
$Res call({
 double ringWidth, double gap
});




}
/// @nodoc
class _$StratumAvatarGroupMetricsCopyWithImpl<$Res>
    implements $StratumAvatarGroupMetricsCopyWith<$Res> {
  _$StratumAvatarGroupMetricsCopyWithImpl(this._self, this._then);

  final StratumAvatarGroupMetrics _self;
  final $Res Function(StratumAvatarGroupMetrics) _then;

/// Create a copy of StratumAvatarGroupMetrics
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ringWidth = null,Object? gap = null,}) {
  return _then(StratumAvatarGroupMetrics(
ringWidth: null == ringWidth ? _self.ringWidth : ringWidth // ignore: cast_nullable_to_non_nullable
as double,gap: null == gap ? _self.gap : gap // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}



/// @nodoc


class _StratumAvatarGroupMetrics extends StratumAvatarGroupMetrics {
  const _StratumAvatarGroupMetrics({required this.ringWidth, required this.gap}): assert(gap < 0, 'gap must be negative, so each box overlaps the one before'),assert(ringWidth >= 0, 'ringWidth must be at least 0'),super._();
  

/// The width of the ring around each avatar and the overflow button, which
/// parts them where they overlap.
@override final  double ringWidth;
/// The space between two ringed boxes; negative, so each overlaps the one
/// before it.
@override final  double gap;

/// Create a copy of StratumAvatarGroupMetrics
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StratumAvatarGroupMetricsCopyWith<_StratumAvatarGroupMetrics> get copyWith => __$StratumAvatarGroupMetricsCopyWithImpl<_StratumAvatarGroupMetrics>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StratumAvatarGroupMetrics&&(identical(other.ringWidth, ringWidth) || other.ringWidth == ringWidth)&&(identical(other.gap, gap) || other.gap == gap));
}


@override
int get hashCode {
    return Object.hash(runtimeType,ringWidth,gap);
}

@override
String toString() {
    return 'StratumAvatarGroupMetrics(ringWidth: $ringWidth, gap: $gap)';
}


}

/// @nodoc
abstract mixin class _$StratumAvatarGroupMetricsCopyWith<$Res> implements $StratumAvatarGroupMetricsCopyWith<$Res> {
  factory _$StratumAvatarGroupMetricsCopyWith(_StratumAvatarGroupMetrics value, $Res Function(_StratumAvatarGroupMetrics) _then) = __$StratumAvatarGroupMetricsCopyWithImpl;
@override @useResult
$Res call({
 double ringWidth, double gap
});




}
/// @nodoc
class __$StratumAvatarGroupMetricsCopyWithImpl<$Res>
    implements _$StratumAvatarGroupMetricsCopyWith<$Res> {
  __$StratumAvatarGroupMetricsCopyWithImpl(this._self, this._then);

  final _StratumAvatarGroupMetrics _self;
  final $Res Function(_StratumAvatarGroupMetrics) _then;

/// Create a copy of StratumAvatarGroupMetrics
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? ringWidth = null,Object? gap = null,}) {
  return _then(_StratumAvatarGroupMetrics(
ringWidth: null == ringWidth ? _self.ringWidth : ringWidth // ignore: cast_nullable_to_non_nullable
as double,gap: null == gap ? _self.gap : gap // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
