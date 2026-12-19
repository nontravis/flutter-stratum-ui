// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_stepper_metrics.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumStepperMetrics {

/// The least width of the whole stepper; a long number widens it.
 double get width;/// The height of the box and of each button.
 double get height;/// The width of each of the two buttons.
 double get buttonWidth;/// The side of the plus, minus, and trash glyphs.
 double get glyphSize;/// The thickness of the line between a button and the number in the
/// outline style.
 double get dividerThickness;/// The space between a button and the number in the shaded style.
 double get shadedGap;/// The space between the number and the edge of its cell, at the start
/// and end.
 double get numberPadding;
/// Create a copy of StratumStepperMetrics
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumStepperMetricsCopyWith<StratumStepperMetrics> get copyWith => _$StratumStepperMetricsCopyWithImpl<StratumStepperMetrics>(this as StratumStepperMetrics, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StratumStepperMetrics;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumStepperMetrics&&(identical(other.width, _this.width) || other.width == _this.width)&&(identical(other.height, _this.height) || other.height == _this.height)&&(identical(other.buttonWidth, _this.buttonWidth) || other.buttonWidth == _this.buttonWidth)&&(identical(other.glyphSize, _this.glyphSize) || other.glyphSize == _this.glyphSize)&&(identical(other.dividerThickness, _this.dividerThickness) || other.dividerThickness == _this.dividerThickness)&&(identical(other.shadedGap, _this.shadedGap) || other.shadedGap == _this.shadedGap)&&(identical(other.numberPadding, _this.numberPadding) || other.numberPadding == _this.numberPadding));
}


@override
int get hashCode {
  final _this = this as StratumStepperMetrics;
  return Object.hash(runtimeType,_this.width,_this.height,_this.buttonWidth,_this.glyphSize,_this.dividerThickness,_this.shadedGap,_this.numberPadding);
}

@override
String toString() {
  final _this = this as StratumStepperMetrics;
  return 'StratumStepperMetrics(width: ${_this.width}, height: ${_this.height}, buttonWidth: ${_this.buttonWidth}, glyphSize: ${_this.glyphSize}, dividerThickness: ${_this.dividerThickness}, shadedGap: ${_this.shadedGap}, numberPadding: ${_this.numberPadding})';
}


}

/// @nodoc
abstract mixin class $StratumStepperMetricsCopyWith<$Res>  {
  factory $StratumStepperMetricsCopyWith(StratumStepperMetrics value, $Res Function(StratumStepperMetrics) _then) = _$StratumStepperMetricsCopyWithImpl;
@useResult
$Res call({
 double width, double height, double buttonWidth, double glyphSize, double dividerThickness, double shadedGap, double numberPadding
});




}
/// @nodoc
class _$StratumStepperMetricsCopyWithImpl<$Res>
    implements $StratumStepperMetricsCopyWith<$Res> {
  _$StratumStepperMetricsCopyWithImpl(this._self, this._then);

  final StratumStepperMetrics _self;
  final $Res Function(StratumStepperMetrics) _then;

/// Create a copy of StratumStepperMetrics
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? width = null,Object? height = null,Object? buttonWidth = null,Object? glyphSize = null,Object? dividerThickness = null,Object? shadedGap = null,Object? numberPadding = null,}) {
  return _then(StratumStepperMetrics(
width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as double,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as double,buttonWidth: null == buttonWidth ? _self.buttonWidth : buttonWidth // ignore: cast_nullable_to_non_nullable
as double,glyphSize: null == glyphSize ? _self.glyphSize : glyphSize // ignore: cast_nullable_to_non_nullable
as double,dividerThickness: null == dividerThickness ? _self.dividerThickness : dividerThickness // ignore: cast_nullable_to_non_nullable
as double,shadedGap: null == shadedGap ? _self.shadedGap : shadedGap // ignore: cast_nullable_to_non_nullable
as double,numberPadding: null == numberPadding ? _self.numberPadding : numberPadding // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}



/// @nodoc


class _StratumStepperMetrics extends StratumStepperMetrics {
  const _StratumStepperMetrics({required this.width, required this.height, required this.buttonWidth, this.glyphSize = 16.0, this.dividerThickness = 1.0, this.shadedGap = 4.0, this.numberPadding = 8.0}): super._();
  

/// The least width of the whole stepper; a long number widens it.
@override final  double width;
/// The height of the box and of each button.
@override final  double height;
/// The width of each of the two buttons.
@override final  double buttonWidth;
/// The side of the plus, minus, and trash glyphs.
@override@JsonKey() final  double glyphSize;
/// The thickness of the line between a button and the number in the
/// outline style.
@override@JsonKey() final  double dividerThickness;
/// The space between a button and the number in the shaded style.
@override@JsonKey() final  double shadedGap;
/// The space between the number and the edge of its cell, at the start
/// and end.
@override@JsonKey() final  double numberPadding;

/// Create a copy of StratumStepperMetrics
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StratumStepperMetricsCopyWith<_StratumStepperMetrics> get copyWith => __$StratumStepperMetricsCopyWithImpl<_StratumStepperMetrics>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StratumStepperMetrics&&(identical(other.width, width) || other.width == width)&&(identical(other.height, height) || other.height == height)&&(identical(other.buttonWidth, buttonWidth) || other.buttonWidth == buttonWidth)&&(identical(other.glyphSize, glyphSize) || other.glyphSize == glyphSize)&&(identical(other.dividerThickness, dividerThickness) || other.dividerThickness == dividerThickness)&&(identical(other.shadedGap, shadedGap) || other.shadedGap == shadedGap)&&(identical(other.numberPadding, numberPadding) || other.numberPadding == numberPadding));
}


@override
int get hashCode {
    return Object.hash(runtimeType,width,height,buttonWidth,glyphSize,dividerThickness,shadedGap,numberPadding);
}

@override
String toString() {
    return 'StratumStepperMetrics(width: $width, height: $height, buttonWidth: $buttonWidth, glyphSize: $glyphSize, dividerThickness: $dividerThickness, shadedGap: $shadedGap, numberPadding: $numberPadding)';
}


}

/// @nodoc
abstract mixin class _$StratumStepperMetricsCopyWith<$Res> implements $StratumStepperMetricsCopyWith<$Res> {
  factory _$StratumStepperMetricsCopyWith(_StratumStepperMetrics value, $Res Function(_StratumStepperMetrics) _then) = __$StratumStepperMetricsCopyWithImpl;
@override @useResult
$Res call({
 double width, double height, double buttonWidth, double glyphSize, double dividerThickness, double shadedGap, double numberPadding
});




}
/// @nodoc
class __$StratumStepperMetricsCopyWithImpl<$Res>
    implements _$StratumStepperMetricsCopyWith<$Res> {
  __$StratumStepperMetricsCopyWithImpl(this._self, this._then);

  final _StratumStepperMetrics _self;
  final $Res Function(_StratumStepperMetrics) _then;

/// Create a copy of StratumStepperMetrics
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? width = null,Object? height = null,Object? buttonWidth = null,Object? glyphSize = null,Object? dividerThickness = null,Object? shadedGap = null,Object? numberPadding = null,}) {
  return _then(_StratumStepperMetrics(
width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as double,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as double,buttonWidth: null == buttonWidth ? _self.buttonWidth : buttonWidth // ignore: cast_nullable_to_non_nullable
as double,glyphSize: null == glyphSize ? _self.glyphSize : glyphSize // ignore: cast_nullable_to_non_nullable
as double,dividerThickness: null == dividerThickness ? _self.dividerThickness : dividerThickness // ignore: cast_nullable_to_non_nullable
as double,shadedGap: null == shadedGap ? _self.shadedGap : shadedGap // ignore: cast_nullable_to_non_nullable
as double,numberPadding: null == numberPadding ? _self.numberPadding : numberPadding // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
