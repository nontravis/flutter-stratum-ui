// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_brand_button_metrics.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumBrandButtonMetrics {

/// The least height of the box; a wrapped label or a larger text scale
/// grows the box past it.
 double get height;/// The side of the brand mark.
 double get markSide;/// The least space between the mark and the label.
 double get gap;/// The space between the box's edge and its content; null takes the
/// step's own padding, and 0 draws none.
 EdgeInsetsGeometry? get padding;/// The space between the box's top and bottom edges and its content; null
/// takes the theme space token of the step, or 14 px held by the huge
/// step. A `padding` wins over it.
 double? get verticalPadding;
/// Create a copy of StratumBrandButtonMetrics
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumBrandButtonMetricsCopyWith<StratumBrandButtonMetrics> get copyWith => _$StratumBrandButtonMetricsCopyWithImpl<StratumBrandButtonMetrics>(this as StratumBrandButtonMetrics, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StratumBrandButtonMetrics;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumBrandButtonMetrics&&(identical(other.height, _this.height) || other.height == _this.height)&&(identical(other.markSide, _this.markSide) || other.markSide == _this.markSide)&&(identical(other.gap, _this.gap) || other.gap == _this.gap)&&(identical(other.padding, _this.padding) || other.padding == _this.padding)&&(identical(other.verticalPadding, _this.verticalPadding) || other.verticalPadding == _this.verticalPadding));
}


@override
int get hashCode {
  final _this = this as StratumBrandButtonMetrics;
  return Object.hash(runtimeType,_this.height,_this.markSide,_this.gap,_this.padding,_this.verticalPadding);
}

@override
String toString() {
  final _this = this as StratumBrandButtonMetrics;
  return 'StratumBrandButtonMetrics(height: ${_this.height}, markSide: ${_this.markSide}, gap: ${_this.gap}, padding: ${_this.padding}, verticalPadding: ${_this.verticalPadding})';
}


}

/// @nodoc
abstract mixin class $StratumBrandButtonMetricsCopyWith<$Res>  {
  factory $StratumBrandButtonMetricsCopyWith(StratumBrandButtonMetrics value, $Res Function(StratumBrandButtonMetrics) _then) = _$StratumBrandButtonMetricsCopyWithImpl;
@useResult
$Res call({
 double height, double markSide, double gap, EdgeInsetsGeometry? padding, double? verticalPadding
});




}
/// @nodoc
class _$StratumBrandButtonMetricsCopyWithImpl<$Res>
    implements $StratumBrandButtonMetricsCopyWith<$Res> {
  _$StratumBrandButtonMetricsCopyWithImpl(this._self, this._then);

  final StratumBrandButtonMetrics _self;
  final $Res Function(StratumBrandButtonMetrics) _then;

/// Create a copy of StratumBrandButtonMetrics
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? height = null,Object? markSide = null,Object? gap = null,Object? padding = freezed,Object? verticalPadding = freezed,}) {
  return _then(StratumBrandButtonMetrics(
height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as double,markSide: null == markSide ? _self.markSide : markSide // ignore: cast_nullable_to_non_nullable
as double,gap: null == gap ? _self.gap : gap // ignore: cast_nullable_to_non_nullable
as double,padding: freezed == padding ? _self.padding : padding // ignore: cast_nullable_to_non_nullable
as EdgeInsetsGeometry?,verticalPadding: freezed == verticalPadding ? _self.verticalPadding : verticalPadding // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}



/// @nodoc


class _StratumBrandButtonMetrics extends StratumBrandButtonMetrics {
  const _StratumBrandButtonMetrics({required this.height, required this.markSide, required this.gap, this.padding, this.verticalPadding}): super._();
  

/// The least height of the box; a wrapped label or a larger text scale
/// grows the box past it.
@override final  double height;
/// The side of the brand mark.
@override final  double markSide;
/// The least space between the mark and the label.
@override final  double gap;
/// The space between the box's edge and its content; null takes the
/// step's own padding, and 0 draws none.
@override final  EdgeInsetsGeometry? padding;
/// The space between the box's top and bottom edges and its content; null
/// takes the theme space token of the step, or 14 px held by the huge
/// step. A `padding` wins over it.
@override final  double? verticalPadding;

/// Create a copy of StratumBrandButtonMetrics
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StratumBrandButtonMetricsCopyWith<_StratumBrandButtonMetrics> get copyWith => __$StratumBrandButtonMetricsCopyWithImpl<_StratumBrandButtonMetrics>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StratumBrandButtonMetrics&&(identical(other.height, height) || other.height == height)&&(identical(other.markSide, markSide) || other.markSide == markSide)&&(identical(other.gap, gap) || other.gap == gap)&&(identical(other.padding, padding) || other.padding == padding)&&(identical(other.verticalPadding, verticalPadding) || other.verticalPadding == verticalPadding));
}


@override
int get hashCode {
    return Object.hash(runtimeType,height,markSide,gap,padding,verticalPadding);
}

@override
String toString() {
    return 'StratumBrandButtonMetrics(height: $height, markSide: $markSide, gap: $gap, padding: $padding, verticalPadding: $verticalPadding)';
}


}

/// @nodoc
abstract mixin class _$StratumBrandButtonMetricsCopyWith<$Res> implements $StratumBrandButtonMetricsCopyWith<$Res> {
  factory _$StratumBrandButtonMetricsCopyWith(_StratumBrandButtonMetrics value, $Res Function(_StratumBrandButtonMetrics) _then) = __$StratumBrandButtonMetricsCopyWithImpl;
@override @useResult
$Res call({
 double height, double markSide, double gap, EdgeInsetsGeometry? padding, double? verticalPadding
});




}
/// @nodoc
class __$StratumBrandButtonMetricsCopyWithImpl<$Res>
    implements _$StratumBrandButtonMetricsCopyWith<$Res> {
  __$StratumBrandButtonMetricsCopyWithImpl(this._self, this._then);

  final _StratumBrandButtonMetrics _self;
  final $Res Function(_StratumBrandButtonMetrics) _then;

/// Create a copy of StratumBrandButtonMetrics
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? height = null,Object? markSide = null,Object? gap = null,Object? padding = freezed,Object? verticalPadding = freezed,}) {
  return _then(_StratumBrandButtonMetrics(
height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as double,markSide: null == markSide ? _self.markSide : markSide // ignore: cast_nullable_to_non_nullable
as double,gap: null == gap ? _self.gap : gap // ignore: cast_nullable_to_non_nullable
as double,padding: freezed == padding ? _self.padding : padding // ignore: cast_nullable_to_non_nullable
as EdgeInsetsGeometry?,verticalPadding: freezed == verticalPadding ? _self.verticalPadding : verticalPadding // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}

// dart format on
