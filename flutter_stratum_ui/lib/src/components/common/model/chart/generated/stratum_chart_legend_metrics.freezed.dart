// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_chart_legend_metrics.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumChartLegendMetrics {

/// The least height of the entry, which a custom height is held against to
/// pick the step.
 double get height;/// The side of the swatch, and of the square that stands for it while
/// loading.
 double get dot;/// The corner radius of the swatch; null where Figma binds it to the
/// theme's `radius.2xs`.
 double? get dotRadius;/// The width of the bar that stands for the text while loading.
 double get loadingTextWidth;
/// Create a copy of StratumChartLegendMetrics
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumChartLegendMetricsCopyWith<StratumChartLegendMetrics> get copyWith => _$StratumChartLegendMetricsCopyWithImpl<StratumChartLegendMetrics>(this as StratumChartLegendMetrics, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StratumChartLegendMetrics;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumChartLegendMetrics&&(identical(other.height, _this.height) || other.height == _this.height)&&(identical(other.dot, _this.dot) || other.dot == _this.dot)&&(identical(other.dotRadius, _this.dotRadius) || other.dotRadius == _this.dotRadius)&&(identical(other.loadingTextWidth, _this.loadingTextWidth) || other.loadingTextWidth == _this.loadingTextWidth));
}


@override
int get hashCode {
  final _this = this as StratumChartLegendMetrics;
  return Object.hash(runtimeType,_this.height,_this.dot,_this.dotRadius,_this.loadingTextWidth);
}

@override
String toString() {
  final _this = this as StratumChartLegendMetrics;
  return 'StratumChartLegendMetrics(height: ${_this.height}, dot: ${_this.dot}, dotRadius: ${_this.dotRadius}, loadingTextWidth: ${_this.loadingTextWidth})';
}


}

/// @nodoc
abstract mixin class $StratumChartLegendMetricsCopyWith<$Res>  {
  factory $StratumChartLegendMetricsCopyWith(StratumChartLegendMetrics value, $Res Function(StratumChartLegendMetrics) _then) = _$StratumChartLegendMetricsCopyWithImpl;
@useResult
$Res call({
 double height, double dot, double? dotRadius, double loadingTextWidth
});




}
/// @nodoc
class _$StratumChartLegendMetricsCopyWithImpl<$Res>
    implements $StratumChartLegendMetricsCopyWith<$Res> {
  _$StratumChartLegendMetricsCopyWithImpl(this._self, this._then);

  final StratumChartLegendMetrics _self;
  final $Res Function(StratumChartLegendMetrics) _then;

/// Create a copy of StratumChartLegendMetrics
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? height = null,Object? dot = null,Object? dotRadius = freezed,Object? loadingTextWidth = null,}) {
  return _then(StratumChartLegendMetrics(
height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as double,dot: null == dot ? _self.dot : dot // ignore: cast_nullable_to_non_nullable
as double,dotRadius: freezed == dotRadius ? _self.dotRadius : dotRadius // ignore: cast_nullable_to_non_nullable
as double?,loadingTextWidth: null == loadingTextWidth ? _self.loadingTextWidth : loadingTextWidth // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}



/// @nodoc


class _StratumChartLegendMetrics extends StratumChartLegendMetrics {
  const _StratumChartLegendMetrics({required this.height, required this.dot, this.dotRadius, required this.loadingTextWidth}): super._();
  

/// The least height of the entry, which a custom height is held against to
/// pick the step.
@override final  double height;
/// The side of the swatch, and of the square that stands for it while
/// loading.
@override final  double dot;
/// The corner radius of the swatch; null where Figma binds it to the
/// theme's `radius.2xs`.
@override final  double? dotRadius;
/// The width of the bar that stands for the text while loading.
@override final  double loadingTextWidth;

/// Create a copy of StratumChartLegendMetrics
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StratumChartLegendMetricsCopyWith<_StratumChartLegendMetrics> get copyWith => __$StratumChartLegendMetricsCopyWithImpl<_StratumChartLegendMetrics>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StratumChartLegendMetrics&&(identical(other.height, height) || other.height == height)&&(identical(other.dot, dot) || other.dot == dot)&&(identical(other.dotRadius, dotRadius) || other.dotRadius == dotRadius)&&(identical(other.loadingTextWidth, loadingTextWidth) || other.loadingTextWidth == loadingTextWidth));
}


@override
int get hashCode {
    return Object.hash(runtimeType,height,dot,dotRadius,loadingTextWidth);
}

@override
String toString() {
    return 'StratumChartLegendMetrics(height: $height, dot: $dot, dotRadius: $dotRadius, loadingTextWidth: $loadingTextWidth)';
}


}

/// @nodoc
abstract mixin class _$StratumChartLegendMetricsCopyWith<$Res> implements $StratumChartLegendMetricsCopyWith<$Res> {
  factory _$StratumChartLegendMetricsCopyWith(_StratumChartLegendMetrics value, $Res Function(_StratumChartLegendMetrics) _then) = __$StratumChartLegendMetricsCopyWithImpl;
@override @useResult
$Res call({
 double height, double dot, double? dotRadius, double loadingTextWidth
});




}
/// @nodoc
class __$StratumChartLegendMetricsCopyWithImpl<$Res>
    implements _$StratumChartLegendMetricsCopyWith<$Res> {
  __$StratumChartLegendMetricsCopyWithImpl(this._self, this._then);

  final _StratumChartLegendMetrics _self;
  final $Res Function(_StratumChartLegendMetrics) _then;

/// Create a copy of StratumChartLegendMetrics
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? height = null,Object? dot = null,Object? dotRadius = freezed,Object? loadingTextWidth = null,}) {
  return _then(_StratumChartLegendMetrics(
height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as double,dot: null == dot ? _self.dot : dot // ignore: cast_nullable_to_non_nullable
as double,dotRadius: freezed == dotRadius ? _self.dotRadius : dotRadius // ignore: cast_nullable_to_non_nullable
as double?,loadingTextWidth: null == loadingTextWidth ? _self.loadingTextWidth : loadingTextWidth // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
