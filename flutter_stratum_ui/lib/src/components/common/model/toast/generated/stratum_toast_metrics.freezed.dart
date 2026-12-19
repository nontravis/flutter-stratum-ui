// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_toast_metrics.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumToastMetrics {

/// The least width of the notice.
 double get minWidth;/// The least height of the notice; null sets none.
 double? get minHeight;/// The side of the kind icon.
 double get iconSize;/// The space between the title and the message.
 double get textGap;/// The width of the light accent's border.
 double get ringWidth;/// The width of the medium accent's bar, on top of a card and at the
/// start of an inline row.
 double get barWidth;
/// Create a copy of StratumToastMetrics
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumToastMetricsCopyWith<StratumToastMetrics> get copyWith => _$StratumToastMetricsCopyWithImpl<StratumToastMetrics>(this as StratumToastMetrics, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StratumToastMetrics;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumToastMetrics&&(identical(other.minWidth, _this.minWidth) || other.minWidth == _this.minWidth)&&(identical(other.minHeight, _this.minHeight) || other.minHeight == _this.minHeight)&&(identical(other.iconSize, _this.iconSize) || other.iconSize == _this.iconSize)&&(identical(other.textGap, _this.textGap) || other.textGap == _this.textGap)&&(identical(other.ringWidth, _this.ringWidth) || other.ringWidth == _this.ringWidth)&&(identical(other.barWidth, _this.barWidth) || other.barWidth == _this.barWidth));
}


@override
int get hashCode {
  final _this = this as StratumToastMetrics;
  return Object.hash(runtimeType,_this.minWidth,_this.minHeight,_this.iconSize,_this.textGap,_this.ringWidth,_this.barWidth);
}

@override
String toString() {
  final _this = this as StratumToastMetrics;
  return 'StratumToastMetrics(minWidth: ${_this.minWidth}, minHeight: ${_this.minHeight}, iconSize: ${_this.iconSize}, textGap: ${_this.textGap}, ringWidth: ${_this.ringWidth}, barWidth: ${_this.barWidth})';
}


}

/// @nodoc
abstract mixin class $StratumToastMetricsCopyWith<$Res>  {
  factory $StratumToastMetricsCopyWith(StratumToastMetrics value, $Res Function(StratumToastMetrics) _then) = _$StratumToastMetricsCopyWithImpl;
@useResult
$Res call({
 double minWidth, double? minHeight, double iconSize, double textGap, double ringWidth, double barWidth
});




}
/// @nodoc
class _$StratumToastMetricsCopyWithImpl<$Res>
    implements $StratumToastMetricsCopyWith<$Res> {
  _$StratumToastMetricsCopyWithImpl(this._self, this._then);

  final StratumToastMetrics _self;
  final $Res Function(StratumToastMetrics) _then;

/// Create a copy of StratumToastMetrics
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? minWidth = null,Object? minHeight = freezed,Object? iconSize = null,Object? textGap = null,Object? ringWidth = null,Object? barWidth = null,}) {
  return _then(StratumToastMetrics(
minWidth: null == minWidth ? _self.minWidth : minWidth // ignore: cast_nullable_to_non_nullable
as double,minHeight: freezed == minHeight ? _self.minHeight : minHeight // ignore: cast_nullable_to_non_nullable
as double?,iconSize: null == iconSize ? _self.iconSize : iconSize // ignore: cast_nullable_to_non_nullable
as double,textGap: null == textGap ? _self.textGap : textGap // ignore: cast_nullable_to_non_nullable
as double,ringWidth: null == ringWidth ? _self.ringWidth : ringWidth // ignore: cast_nullable_to_non_nullable
as double,barWidth: null == barWidth ? _self.barWidth : barWidth // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}



/// @nodoc


class _StratumToastMetrics extends StratumToastMetrics {
  const _StratumToastMetrics({required this.minWidth, this.minHeight, required this.iconSize, required this.textGap, required this.ringWidth, required this.barWidth}): super._();
  

/// The least width of the notice.
@override final  double minWidth;
/// The least height of the notice; null sets none.
@override final  double? minHeight;
/// The side of the kind icon.
@override final  double iconSize;
/// The space between the title and the message.
@override final  double textGap;
/// The width of the light accent's border.
@override final  double ringWidth;
/// The width of the medium accent's bar, on top of a card and at the
/// start of an inline row.
@override final  double barWidth;

/// Create a copy of StratumToastMetrics
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StratumToastMetricsCopyWith<_StratumToastMetrics> get copyWith => __$StratumToastMetricsCopyWithImpl<_StratumToastMetrics>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StratumToastMetrics&&(identical(other.minWidth, minWidth) || other.minWidth == minWidth)&&(identical(other.minHeight, minHeight) || other.minHeight == minHeight)&&(identical(other.iconSize, iconSize) || other.iconSize == iconSize)&&(identical(other.textGap, textGap) || other.textGap == textGap)&&(identical(other.ringWidth, ringWidth) || other.ringWidth == ringWidth)&&(identical(other.barWidth, barWidth) || other.barWidth == barWidth));
}


@override
int get hashCode {
    return Object.hash(runtimeType,minWidth,minHeight,iconSize,textGap,ringWidth,barWidth);
}

@override
String toString() {
    return 'StratumToastMetrics(minWidth: $minWidth, minHeight: $minHeight, iconSize: $iconSize, textGap: $textGap, ringWidth: $ringWidth, barWidth: $barWidth)';
}


}

/// @nodoc
abstract mixin class _$StratumToastMetricsCopyWith<$Res> implements $StratumToastMetricsCopyWith<$Res> {
  factory _$StratumToastMetricsCopyWith(_StratumToastMetrics value, $Res Function(_StratumToastMetrics) _then) = __$StratumToastMetricsCopyWithImpl;
@override @useResult
$Res call({
 double minWidth, double? minHeight, double iconSize, double textGap, double ringWidth, double barWidth
});




}
/// @nodoc
class __$StratumToastMetricsCopyWithImpl<$Res>
    implements _$StratumToastMetricsCopyWith<$Res> {
  __$StratumToastMetricsCopyWithImpl(this._self, this._then);

  final _StratumToastMetrics _self;
  final $Res Function(_StratumToastMetrics) _then;

/// Create a copy of StratumToastMetrics
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? minWidth = null,Object? minHeight = freezed,Object? iconSize = null,Object? textGap = null,Object? ringWidth = null,Object? barWidth = null,}) {
  return _then(_StratumToastMetrics(
minWidth: null == minWidth ? _self.minWidth : minWidth // ignore: cast_nullable_to_non_nullable
as double,minHeight: freezed == minHeight ? _self.minHeight : minHeight // ignore: cast_nullable_to_non_nullable
as double?,iconSize: null == iconSize ? _self.iconSize : iconSize // ignore: cast_nullable_to_non_nullable
as double,textGap: null == textGap ? _self.textGap : textGap // ignore: cast_nullable_to_non_nullable
as double,ringWidth: null == ringWidth ? _self.ringWidth : ringWidth // ignore: cast_nullable_to_non_nullable
as double,barWidth: null == barWidth ? _self.barWidth : barWidth // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
