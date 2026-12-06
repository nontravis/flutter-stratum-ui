// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_vertical_button_metrics.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumVerticalButtonMetrics {

/// The least height of the box; a wrapped label or a larger text scale
/// grows the box past it.
 double get height;/// The side of the icon, which is also the side of the busy spinner and
/// the height of the busy bar's row.
 double get iconSide;/// The space between the icon's box and the label; negative pulls the
/// label up under the icon.
 double get gap;/// The size of the label's type.
 FontSize get labelSize;/// The space between the box's top edge and the icon; null takes the
/// design's padding for the step, a theme space token, and 0 draws none.
 double? get topPadding;/// The space between the label and the box's bottom edge; null takes the
/// design's padding for the step, a theme space token, and 0 draws none.
 double? get bottomPadding;/// The space between the box's start and end edges and its content; null
/// takes the design's padding for the step, a theme space token, and 0
/// draws none.
 double? get horizontalPadding;
/// Create a copy of StratumVerticalButtonMetrics
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumVerticalButtonMetricsCopyWith<StratumVerticalButtonMetrics> get copyWith => _$StratumVerticalButtonMetricsCopyWithImpl<StratumVerticalButtonMetrics>(this as StratumVerticalButtonMetrics, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StratumVerticalButtonMetrics;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumVerticalButtonMetrics&&(identical(other.height, _this.height) || other.height == _this.height)&&(identical(other.iconSide, _this.iconSide) || other.iconSide == _this.iconSide)&&(identical(other.gap, _this.gap) || other.gap == _this.gap)&&(identical(other.labelSize, _this.labelSize) || other.labelSize == _this.labelSize)&&(identical(other.topPadding, _this.topPadding) || other.topPadding == _this.topPadding)&&(identical(other.bottomPadding, _this.bottomPadding) || other.bottomPadding == _this.bottomPadding)&&(identical(other.horizontalPadding, _this.horizontalPadding) || other.horizontalPadding == _this.horizontalPadding));
}


@override
int get hashCode {
  final _this = this as StratumVerticalButtonMetrics;
  return Object.hash(runtimeType,_this.height,_this.iconSide,_this.gap,_this.labelSize,_this.topPadding,_this.bottomPadding,_this.horizontalPadding);
}

@override
String toString() {
  final _this = this as StratumVerticalButtonMetrics;
  return 'StratumVerticalButtonMetrics(height: ${_this.height}, iconSide: ${_this.iconSide}, gap: ${_this.gap}, labelSize: ${_this.labelSize}, topPadding: ${_this.topPadding}, bottomPadding: ${_this.bottomPadding}, horizontalPadding: ${_this.horizontalPadding})';
}


}

/// @nodoc
abstract mixin class $StratumVerticalButtonMetricsCopyWith<$Res>  {
  factory $StratumVerticalButtonMetricsCopyWith(StratumVerticalButtonMetrics value, $Res Function(StratumVerticalButtonMetrics) _then) = _$StratumVerticalButtonMetricsCopyWithImpl;
@useResult
$Res call({
 double height, double iconSide, double gap, FontSize labelSize, double? topPadding, double? bottomPadding, double? horizontalPadding
});




}
/// @nodoc
class _$StratumVerticalButtonMetricsCopyWithImpl<$Res>
    implements $StratumVerticalButtonMetricsCopyWith<$Res> {
  _$StratumVerticalButtonMetricsCopyWithImpl(this._self, this._then);

  final StratumVerticalButtonMetrics _self;
  final $Res Function(StratumVerticalButtonMetrics) _then;

/// Create a copy of StratumVerticalButtonMetrics
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? height = null,Object? iconSide = null,Object? gap = null,Object? labelSize = null,Object? topPadding = freezed,Object? bottomPadding = freezed,Object? horizontalPadding = freezed,}) {
  return _then(StratumVerticalButtonMetrics(
height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as double,iconSide: null == iconSide ? _self.iconSide : iconSide // ignore: cast_nullable_to_non_nullable
as double,gap: null == gap ? _self.gap : gap // ignore: cast_nullable_to_non_nullable
as double,labelSize: null == labelSize ? _self.labelSize : labelSize // ignore: cast_nullable_to_non_nullable
as FontSize,topPadding: freezed == topPadding ? _self.topPadding : topPadding // ignore: cast_nullable_to_non_nullable
as double?,bottomPadding: freezed == bottomPadding ? _self.bottomPadding : bottomPadding // ignore: cast_nullable_to_non_nullable
as double?,horizontalPadding: freezed == horizontalPadding ? _self.horizontalPadding : horizontalPadding // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}



/// @nodoc


class _StratumVerticalButtonMetrics extends StratumVerticalButtonMetrics {
  const _StratumVerticalButtonMetrics({required this.height, required this.iconSide, required this.gap, required this.labelSize, this.topPadding, this.bottomPadding, this.horizontalPadding}): super._();
  

/// The least height of the box; a wrapped label or a larger text scale
/// grows the box past it.
@override final  double height;
/// The side of the icon, which is also the side of the busy spinner and
/// the height of the busy bar's row.
@override final  double iconSide;
/// The space between the icon's box and the label; negative pulls the
/// label up under the icon.
@override final  double gap;
/// The size of the label's type.
@override final  FontSize labelSize;
/// The space between the box's top edge and the icon; null takes the
/// design's padding for the step, a theme space token, and 0 draws none.
@override final  double? topPadding;
/// The space between the label and the box's bottom edge; null takes the
/// design's padding for the step, a theme space token, and 0 draws none.
@override final  double? bottomPadding;
/// The space between the box's start and end edges and its content; null
/// takes the design's padding for the step, a theme space token, and 0
/// draws none.
@override final  double? horizontalPadding;

/// Create a copy of StratumVerticalButtonMetrics
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StratumVerticalButtonMetricsCopyWith<_StratumVerticalButtonMetrics> get copyWith => __$StratumVerticalButtonMetricsCopyWithImpl<_StratumVerticalButtonMetrics>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StratumVerticalButtonMetrics&&(identical(other.height, height) || other.height == height)&&(identical(other.iconSide, iconSide) || other.iconSide == iconSide)&&(identical(other.gap, gap) || other.gap == gap)&&(identical(other.labelSize, labelSize) || other.labelSize == labelSize)&&(identical(other.topPadding, topPadding) || other.topPadding == topPadding)&&(identical(other.bottomPadding, bottomPadding) || other.bottomPadding == bottomPadding)&&(identical(other.horizontalPadding, horizontalPadding) || other.horizontalPadding == horizontalPadding));
}


@override
int get hashCode {
    return Object.hash(runtimeType,height,iconSide,gap,labelSize,topPadding,bottomPadding,horizontalPadding);
}

@override
String toString() {
    return 'StratumVerticalButtonMetrics(height: $height, iconSide: $iconSide, gap: $gap, labelSize: $labelSize, topPadding: $topPadding, bottomPadding: $bottomPadding, horizontalPadding: $horizontalPadding)';
}


}

/// @nodoc
abstract mixin class _$StratumVerticalButtonMetricsCopyWith<$Res> implements $StratumVerticalButtonMetricsCopyWith<$Res> {
  factory _$StratumVerticalButtonMetricsCopyWith(_StratumVerticalButtonMetrics value, $Res Function(_StratumVerticalButtonMetrics) _then) = __$StratumVerticalButtonMetricsCopyWithImpl;
@override @useResult
$Res call({
 double height, double iconSide, double gap, FontSize labelSize, double? topPadding, double? bottomPadding, double? horizontalPadding
});




}
/// @nodoc
class __$StratumVerticalButtonMetricsCopyWithImpl<$Res>
    implements _$StratumVerticalButtonMetricsCopyWith<$Res> {
  __$StratumVerticalButtonMetricsCopyWithImpl(this._self, this._then);

  final _StratumVerticalButtonMetrics _self;
  final $Res Function(_StratumVerticalButtonMetrics) _then;

/// Create a copy of StratumVerticalButtonMetrics
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? height = null,Object? iconSide = null,Object? gap = null,Object? labelSize = null,Object? topPadding = freezed,Object? bottomPadding = freezed,Object? horizontalPadding = freezed,}) {
  return _then(_StratumVerticalButtonMetrics(
height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as double,iconSide: null == iconSide ? _self.iconSide : iconSide // ignore: cast_nullable_to_non_nullable
as double,gap: null == gap ? _self.gap : gap // ignore: cast_nullable_to_non_nullable
as double,labelSize: null == labelSize ? _self.labelSize : labelSize // ignore: cast_nullable_to_non_nullable
as FontSize,topPadding: freezed == topPadding ? _self.topPadding : topPadding // ignore: cast_nullable_to_non_nullable
as double?,bottomPadding: freezed == bottomPadding ? _self.bottomPadding : bottomPadding // ignore: cast_nullable_to_non_nullable
as double?,horizontalPadding: freezed == horizontalPadding ? _self.horizontalPadding : horizontalPadding // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}

// dart format on
