// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_spinner_metrics.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumSpinnerMetrics {

/// The side of the square box of the arc, ring, pie, and outcome disc.
 double get side;/// The line width of the arc and the progress ring.
 double get stroke;/// The space between the box and the arc, ring, pie, or outcome disc;
/// null takes the design's inset for the step, a theme space token at
/// the large step and a fixed length below and above it, and 0 draws
/// none.
 double? get inset;/// The line width of the pie's outline ring.
 double get pieOutline;/// The diameter of the pie's sector circle.
 double get pieSegment;/// The side of the outcome glyph.
 double get glyph;/// The space between the arc and its label.
 double get labelGap;
/// Create a copy of StratumSpinnerMetrics
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumSpinnerMetricsCopyWith<StratumSpinnerMetrics> get copyWith => _$StratumSpinnerMetricsCopyWithImpl<StratumSpinnerMetrics>(this as StratumSpinnerMetrics, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StratumSpinnerMetrics;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumSpinnerMetrics&&(identical(other.side, _this.side) || other.side == _this.side)&&(identical(other.stroke, _this.stroke) || other.stroke == _this.stroke)&&(identical(other.inset, _this.inset) || other.inset == _this.inset)&&(identical(other.pieOutline, _this.pieOutline) || other.pieOutline == _this.pieOutline)&&(identical(other.pieSegment, _this.pieSegment) || other.pieSegment == _this.pieSegment)&&(identical(other.glyph, _this.glyph) || other.glyph == _this.glyph)&&(identical(other.labelGap, _this.labelGap) || other.labelGap == _this.labelGap));
}


@override
int get hashCode {
  final _this = this as StratumSpinnerMetrics;
  return Object.hash(runtimeType,_this.side,_this.stroke,_this.inset,_this.pieOutline,_this.pieSegment,_this.glyph,_this.labelGap);
}

@override
String toString() {
  final _this = this as StratumSpinnerMetrics;
  return 'StratumSpinnerMetrics(side: ${_this.side}, stroke: ${_this.stroke}, inset: ${_this.inset}, pieOutline: ${_this.pieOutline}, pieSegment: ${_this.pieSegment}, glyph: ${_this.glyph}, labelGap: ${_this.labelGap})';
}


}

/// @nodoc
abstract mixin class $StratumSpinnerMetricsCopyWith<$Res>  {
  factory $StratumSpinnerMetricsCopyWith(StratumSpinnerMetrics value, $Res Function(StratumSpinnerMetrics) _then) = _$StratumSpinnerMetricsCopyWithImpl;
@useResult
$Res call({
 double side, double stroke, double? inset, double pieOutline, double pieSegment, double glyph, double labelGap
});




}
/// @nodoc
class _$StratumSpinnerMetricsCopyWithImpl<$Res>
    implements $StratumSpinnerMetricsCopyWith<$Res> {
  _$StratumSpinnerMetricsCopyWithImpl(this._self, this._then);

  final StratumSpinnerMetrics _self;
  final $Res Function(StratumSpinnerMetrics) _then;

/// Create a copy of StratumSpinnerMetrics
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? side = null,Object? stroke = null,Object? inset = freezed,Object? pieOutline = null,Object? pieSegment = null,Object? glyph = null,Object? labelGap = null,}) {
  return _then(StratumSpinnerMetrics(
side: null == side ? _self.side : side // ignore: cast_nullable_to_non_nullable
as double,stroke: null == stroke ? _self.stroke : stroke // ignore: cast_nullable_to_non_nullable
as double,inset: freezed == inset ? _self.inset : inset // ignore: cast_nullable_to_non_nullable
as double?,pieOutline: null == pieOutline ? _self.pieOutline : pieOutline // ignore: cast_nullable_to_non_nullable
as double,pieSegment: null == pieSegment ? _self.pieSegment : pieSegment // ignore: cast_nullable_to_non_nullable
as double,glyph: null == glyph ? _self.glyph : glyph // ignore: cast_nullable_to_non_nullable
as double,labelGap: null == labelGap ? _self.labelGap : labelGap // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}



/// @nodoc


class _StratumSpinnerMetrics extends StratumSpinnerMetrics {
  const _StratumSpinnerMetrics({required this.side, required this.stroke, this.inset, required this.pieOutline, required this.pieSegment, required this.glyph, required this.labelGap}): super._();
  

/// The side of the square box of the arc, ring, pie, and outcome disc.
@override final  double side;
/// The line width of the arc and the progress ring.
@override final  double stroke;
/// The space between the box and the arc, ring, pie, or outcome disc;
/// null takes the design's inset for the step, a theme space token at
/// the large step and a fixed length below and above it, and 0 draws
/// none.
@override final  double? inset;
/// The line width of the pie's outline ring.
@override final  double pieOutline;
/// The diameter of the pie's sector circle.
@override final  double pieSegment;
/// The side of the outcome glyph.
@override final  double glyph;
/// The space between the arc and its label.
@override final  double labelGap;

/// Create a copy of StratumSpinnerMetrics
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StratumSpinnerMetricsCopyWith<_StratumSpinnerMetrics> get copyWith => __$StratumSpinnerMetricsCopyWithImpl<_StratumSpinnerMetrics>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StratumSpinnerMetrics&&(identical(other.side, side) || other.side == side)&&(identical(other.stroke, stroke) || other.stroke == stroke)&&(identical(other.inset, inset) || other.inset == inset)&&(identical(other.pieOutline, pieOutline) || other.pieOutline == pieOutline)&&(identical(other.pieSegment, pieSegment) || other.pieSegment == pieSegment)&&(identical(other.glyph, glyph) || other.glyph == glyph)&&(identical(other.labelGap, labelGap) || other.labelGap == labelGap));
}


@override
int get hashCode {
    return Object.hash(runtimeType,side,stroke,inset,pieOutline,pieSegment,glyph,labelGap);
}

@override
String toString() {
    return 'StratumSpinnerMetrics(side: $side, stroke: $stroke, inset: $inset, pieOutline: $pieOutline, pieSegment: $pieSegment, glyph: $glyph, labelGap: $labelGap)';
}


}

/// @nodoc
abstract mixin class _$StratumSpinnerMetricsCopyWith<$Res> implements $StratumSpinnerMetricsCopyWith<$Res> {
  factory _$StratumSpinnerMetricsCopyWith(_StratumSpinnerMetrics value, $Res Function(_StratumSpinnerMetrics) _then) = __$StratumSpinnerMetricsCopyWithImpl;
@override @useResult
$Res call({
 double side, double stroke, double? inset, double pieOutline, double pieSegment, double glyph, double labelGap
});




}
/// @nodoc
class __$StratumSpinnerMetricsCopyWithImpl<$Res>
    implements _$StratumSpinnerMetricsCopyWith<$Res> {
  __$StratumSpinnerMetricsCopyWithImpl(this._self, this._then);

  final _StratumSpinnerMetrics _self;
  final $Res Function(_StratumSpinnerMetrics) _then;

/// Create a copy of StratumSpinnerMetrics
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? side = null,Object? stroke = null,Object? inset = freezed,Object? pieOutline = null,Object? pieSegment = null,Object? glyph = null,Object? labelGap = null,}) {
  return _then(_StratumSpinnerMetrics(
side: null == side ? _self.side : side // ignore: cast_nullable_to_non_nullable
as double,stroke: null == stroke ? _self.stroke : stroke // ignore: cast_nullable_to_non_nullable
as double,inset: freezed == inset ? _self.inset : inset // ignore: cast_nullable_to_non_nullable
as double?,pieOutline: null == pieOutline ? _self.pieOutline : pieOutline // ignore: cast_nullable_to_non_nullable
as double,pieSegment: null == pieSegment ? _self.pieSegment : pieSegment // ignore: cast_nullable_to_non_nullable
as double,glyph: null == glyph ? _self.glyph : glyph // ignore: cast_nullable_to_non_nullable
as double,labelGap: null == labelGap ? _self.labelGap : labelGap // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
