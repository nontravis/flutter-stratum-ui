// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_avatar_metrics.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumAvatarMetrics {

/// The side of the square box.
 double get side;/// The side of the person glyph drawn with no picture and no name.
 double get icon;/// The side of the status dot, and of the count's dot below `large`.
 double get statusDot;/// The width of the white ring that parts the dot or the count from the
/// box.
 double get cutOut;/// The space between the box and the status ring.
 double get ringGap;/// The stroke width of the status ring.
 double get ringWidth;/// How far in from the bottom end corner a circle's status dot sits, so
/// it rests on the circle at 45 degrees; a squared box's dot sits on the
/// corner.
 double get circleDotInset;/// How far in from the top end corner a circle's count sits, likewise; a
/// squared box's count sits on the corner.
 double get circleBadgeInset;
/// Create a copy of StratumAvatarMetrics
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumAvatarMetricsCopyWith<StratumAvatarMetrics> get copyWith => _$StratumAvatarMetricsCopyWithImpl<StratumAvatarMetrics>(this as StratumAvatarMetrics, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StratumAvatarMetrics;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumAvatarMetrics&&(identical(other.side, _this.side) || other.side == _this.side)&&(identical(other.icon, _this.icon) || other.icon == _this.icon)&&(identical(other.statusDot, _this.statusDot) || other.statusDot == _this.statusDot)&&(identical(other.cutOut, _this.cutOut) || other.cutOut == _this.cutOut)&&(identical(other.ringGap, _this.ringGap) || other.ringGap == _this.ringGap)&&(identical(other.ringWidth, _this.ringWidth) || other.ringWidth == _this.ringWidth)&&(identical(other.circleDotInset, _this.circleDotInset) || other.circleDotInset == _this.circleDotInset)&&(identical(other.circleBadgeInset, _this.circleBadgeInset) || other.circleBadgeInset == _this.circleBadgeInset));
}


@override
int get hashCode {
  final _this = this as StratumAvatarMetrics;
  return Object.hash(runtimeType,_this.side,_this.icon,_this.statusDot,_this.cutOut,_this.ringGap,_this.ringWidth,_this.circleDotInset,_this.circleBadgeInset);
}

@override
String toString() {
  final _this = this as StratumAvatarMetrics;
  return 'StratumAvatarMetrics(side: ${_this.side}, icon: ${_this.icon}, statusDot: ${_this.statusDot}, cutOut: ${_this.cutOut}, ringGap: ${_this.ringGap}, ringWidth: ${_this.ringWidth}, circleDotInset: ${_this.circleDotInset}, circleBadgeInset: ${_this.circleBadgeInset})';
}


}

/// @nodoc
abstract mixin class $StratumAvatarMetricsCopyWith<$Res>  {
  factory $StratumAvatarMetricsCopyWith(StratumAvatarMetrics value, $Res Function(StratumAvatarMetrics) _then) = _$StratumAvatarMetricsCopyWithImpl;
@useResult
$Res call({
 double side, double icon, double statusDot, double cutOut, double ringGap, double ringWidth, double circleDotInset, double circleBadgeInset
});




}
/// @nodoc
class _$StratumAvatarMetricsCopyWithImpl<$Res>
    implements $StratumAvatarMetricsCopyWith<$Res> {
  _$StratumAvatarMetricsCopyWithImpl(this._self, this._then);

  final StratumAvatarMetrics _self;
  final $Res Function(StratumAvatarMetrics) _then;

/// Create a copy of StratumAvatarMetrics
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? side = null,Object? icon = null,Object? statusDot = null,Object? cutOut = null,Object? ringGap = null,Object? ringWidth = null,Object? circleDotInset = null,Object? circleBadgeInset = null,}) {
  return _then(StratumAvatarMetrics(
side: null == side ? _self.side : side // ignore: cast_nullable_to_non_nullable
as double,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as double,statusDot: null == statusDot ? _self.statusDot : statusDot // ignore: cast_nullable_to_non_nullable
as double,cutOut: null == cutOut ? _self.cutOut : cutOut // ignore: cast_nullable_to_non_nullable
as double,ringGap: null == ringGap ? _self.ringGap : ringGap // ignore: cast_nullable_to_non_nullable
as double,ringWidth: null == ringWidth ? _self.ringWidth : ringWidth // ignore: cast_nullable_to_non_nullable
as double,circleDotInset: null == circleDotInset ? _self.circleDotInset : circleDotInset // ignore: cast_nullable_to_non_nullable
as double,circleBadgeInset: null == circleBadgeInset ? _self.circleBadgeInset : circleBadgeInset // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}



/// @nodoc


class _StratumAvatarMetrics extends StratumAvatarMetrics {
  const _StratumAvatarMetrics({required this.side, required this.icon, required this.statusDot, required this.cutOut, required this.ringGap, required this.ringWidth, required this.circleDotInset, required this.circleBadgeInset}): super._();
  

/// The side of the square box.
@override final  double side;
/// The side of the person glyph drawn with no picture and no name.
@override final  double icon;
/// The side of the status dot, and of the count's dot below `large`.
@override final  double statusDot;
/// The width of the white ring that parts the dot or the count from the
/// box.
@override final  double cutOut;
/// The space between the box and the status ring.
@override final  double ringGap;
/// The stroke width of the status ring.
@override final  double ringWidth;
/// How far in from the bottom end corner a circle's status dot sits, so
/// it rests on the circle at 45 degrees; a squared box's dot sits on the
/// corner.
@override final  double circleDotInset;
/// How far in from the top end corner a circle's count sits, likewise; a
/// squared box's count sits on the corner.
@override final  double circleBadgeInset;

/// Create a copy of StratumAvatarMetrics
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StratumAvatarMetricsCopyWith<_StratumAvatarMetrics> get copyWith => __$StratumAvatarMetricsCopyWithImpl<_StratumAvatarMetrics>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StratumAvatarMetrics&&(identical(other.side, side) || other.side == side)&&(identical(other.icon, icon) || other.icon == icon)&&(identical(other.statusDot, statusDot) || other.statusDot == statusDot)&&(identical(other.cutOut, cutOut) || other.cutOut == cutOut)&&(identical(other.ringGap, ringGap) || other.ringGap == ringGap)&&(identical(other.ringWidth, ringWidth) || other.ringWidth == ringWidth)&&(identical(other.circleDotInset, circleDotInset) || other.circleDotInset == circleDotInset)&&(identical(other.circleBadgeInset, circleBadgeInset) || other.circleBadgeInset == circleBadgeInset));
}


@override
int get hashCode {
    return Object.hash(runtimeType,side,icon,statusDot,cutOut,ringGap,ringWidth,circleDotInset,circleBadgeInset);
}

@override
String toString() {
    return 'StratumAvatarMetrics(side: $side, icon: $icon, statusDot: $statusDot, cutOut: $cutOut, ringGap: $ringGap, ringWidth: $ringWidth, circleDotInset: $circleDotInset, circleBadgeInset: $circleBadgeInset)';
}


}

/// @nodoc
abstract mixin class _$StratumAvatarMetricsCopyWith<$Res> implements $StratumAvatarMetricsCopyWith<$Res> {
  factory _$StratumAvatarMetricsCopyWith(_StratumAvatarMetrics value, $Res Function(_StratumAvatarMetrics) _then) = __$StratumAvatarMetricsCopyWithImpl;
@override @useResult
$Res call({
 double side, double icon, double statusDot, double cutOut, double ringGap, double ringWidth, double circleDotInset, double circleBadgeInset
});




}
/// @nodoc
class __$StratumAvatarMetricsCopyWithImpl<$Res>
    implements _$StratumAvatarMetricsCopyWith<$Res> {
  __$StratumAvatarMetricsCopyWithImpl(this._self, this._then);

  final _StratumAvatarMetrics _self;
  final $Res Function(_StratumAvatarMetrics) _then;

/// Create a copy of StratumAvatarMetrics
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? side = null,Object? icon = null,Object? statusDot = null,Object? cutOut = null,Object? ringGap = null,Object? ringWidth = null,Object? circleDotInset = null,Object? circleBadgeInset = null,}) {
  return _then(_StratumAvatarMetrics(
side: null == side ? _self.side : side // ignore: cast_nullable_to_non_nullable
as double,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as double,statusDot: null == statusDot ? _self.statusDot : statusDot // ignore: cast_nullable_to_non_nullable
as double,cutOut: null == cutOut ? _self.cutOut : cutOut // ignore: cast_nullable_to_non_nullable
as double,ringGap: null == ringGap ? _self.ringGap : ringGap // ignore: cast_nullable_to_non_nullable
as double,ringWidth: null == ringWidth ? _self.ringWidth : ringWidth // ignore: cast_nullable_to_non_nullable
as double,circleDotInset: null == circleDotInset ? _self.circleDotInset : circleDotInset // ignore: cast_nullable_to_non_nullable
as double,circleBadgeInset: null == circleBadgeInset ? _self.circleBadgeInset : circleBadgeInset // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
