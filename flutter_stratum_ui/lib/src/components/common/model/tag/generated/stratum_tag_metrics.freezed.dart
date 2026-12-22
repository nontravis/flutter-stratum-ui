// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_tag_metrics.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumTagMetrics {

/// The height of the box at the text scale of 1.
 double get height;/// The space between the lead and the label frame, before the label
/// frame's own start inset.
 double get leadGap;/// The space between the label frame and the close button; negative pulls
/// them together.
 double get closeGap;/// The label frame's inset at its start edge.
 double get labelPaddingStart;/// The label frame's inset at its end edge.
 double get labelPaddingEnd;/// The icon step the lead draws at; its side is the lead's side.
 WidgetSize get leadStep;/// The side of the close button's box, which wins over the box the
/// forwarded close button metrics hold.
 double get closeBox;/// The close glyph's inset from the box's start edge.
 double get closePaddingStart;/// The close glyph's inset from the box's end edge.
 double get closePaddingEnd;
/// Create a copy of StratumTagMetrics
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumTagMetricsCopyWith<StratumTagMetrics> get copyWith => _$StratumTagMetricsCopyWithImpl<StratumTagMetrics>(this as StratumTagMetrics, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StratumTagMetrics;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumTagMetrics&&(identical(other.height, _this.height) || other.height == _this.height)&&(identical(other.leadGap, _this.leadGap) || other.leadGap == _this.leadGap)&&(identical(other.closeGap, _this.closeGap) || other.closeGap == _this.closeGap)&&(identical(other.labelPaddingStart, _this.labelPaddingStart) || other.labelPaddingStart == _this.labelPaddingStart)&&(identical(other.labelPaddingEnd, _this.labelPaddingEnd) || other.labelPaddingEnd == _this.labelPaddingEnd)&&(identical(other.leadStep, _this.leadStep) || other.leadStep == _this.leadStep)&&(identical(other.closeBox, _this.closeBox) || other.closeBox == _this.closeBox)&&(identical(other.closePaddingStart, _this.closePaddingStart) || other.closePaddingStart == _this.closePaddingStart)&&(identical(other.closePaddingEnd, _this.closePaddingEnd) || other.closePaddingEnd == _this.closePaddingEnd));
}


@override
int get hashCode {
  final _this = this as StratumTagMetrics;
  return Object.hash(runtimeType,_this.height,_this.leadGap,_this.closeGap,_this.labelPaddingStart,_this.labelPaddingEnd,_this.leadStep,_this.closeBox,_this.closePaddingStart,_this.closePaddingEnd);
}

@override
String toString() {
  final _this = this as StratumTagMetrics;
  return 'StratumTagMetrics(height: ${_this.height}, leadGap: ${_this.leadGap}, closeGap: ${_this.closeGap}, labelPaddingStart: ${_this.labelPaddingStart}, labelPaddingEnd: ${_this.labelPaddingEnd}, leadStep: ${_this.leadStep}, closeBox: ${_this.closeBox}, closePaddingStart: ${_this.closePaddingStart}, closePaddingEnd: ${_this.closePaddingEnd})';
}


}

/// @nodoc
abstract mixin class $StratumTagMetricsCopyWith<$Res>  {
  factory $StratumTagMetricsCopyWith(StratumTagMetrics value, $Res Function(StratumTagMetrics) _then) = _$StratumTagMetricsCopyWithImpl;
@useResult
$Res call({
 double height, double leadGap, double closeGap, double labelPaddingStart, double labelPaddingEnd, WidgetSize leadStep, double closeBox, double closePaddingStart, double closePaddingEnd
});




}
/// @nodoc
class _$StratumTagMetricsCopyWithImpl<$Res>
    implements $StratumTagMetricsCopyWith<$Res> {
  _$StratumTagMetricsCopyWithImpl(this._self, this._then);

  final StratumTagMetrics _self;
  final $Res Function(StratumTagMetrics) _then;

/// Create a copy of StratumTagMetrics
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? height = null,Object? leadGap = null,Object? closeGap = null,Object? labelPaddingStart = null,Object? labelPaddingEnd = null,Object? leadStep = null,Object? closeBox = null,Object? closePaddingStart = null,Object? closePaddingEnd = null,}) {
  return _then(StratumTagMetrics(
height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as double,leadGap: null == leadGap ? _self.leadGap : leadGap // ignore: cast_nullable_to_non_nullable
as double,closeGap: null == closeGap ? _self.closeGap : closeGap // ignore: cast_nullable_to_non_nullable
as double,labelPaddingStart: null == labelPaddingStart ? _self.labelPaddingStart : labelPaddingStart // ignore: cast_nullable_to_non_nullable
as double,labelPaddingEnd: null == labelPaddingEnd ? _self.labelPaddingEnd : labelPaddingEnd // ignore: cast_nullable_to_non_nullable
as double,leadStep: null == leadStep ? _self.leadStep : leadStep // ignore: cast_nullable_to_non_nullable
as WidgetSize,closeBox: null == closeBox ? _self.closeBox : closeBox // ignore: cast_nullable_to_non_nullable
as double,closePaddingStart: null == closePaddingStart ? _self.closePaddingStart : closePaddingStart // ignore: cast_nullable_to_non_nullable
as double,closePaddingEnd: null == closePaddingEnd ? _self.closePaddingEnd : closePaddingEnd // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}



/// @nodoc


class _StratumTagMetrics extends StratumTagMetrics {
  const _StratumTagMetrics({required this.height, required this.leadGap, required this.closeGap, required this.labelPaddingStart, required this.labelPaddingEnd, required this.leadStep, required this.closeBox, required this.closePaddingStart, required this.closePaddingEnd}): super._();
  

/// The height of the box at the text scale of 1.
@override final  double height;
/// The space between the lead and the label frame, before the label
/// frame's own start inset.
@override final  double leadGap;
/// The space between the label frame and the close button; negative pulls
/// them together.
@override final  double closeGap;
/// The label frame's inset at its start edge.
@override final  double labelPaddingStart;
/// The label frame's inset at its end edge.
@override final  double labelPaddingEnd;
/// The icon step the lead draws at; its side is the lead's side.
@override final  WidgetSize leadStep;
/// The side of the close button's box, which wins over the box the
/// forwarded close button metrics hold.
@override final  double closeBox;
/// The close glyph's inset from the box's start edge.
@override final  double closePaddingStart;
/// The close glyph's inset from the box's end edge.
@override final  double closePaddingEnd;

/// Create a copy of StratumTagMetrics
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StratumTagMetricsCopyWith<_StratumTagMetrics> get copyWith => __$StratumTagMetricsCopyWithImpl<_StratumTagMetrics>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StratumTagMetrics&&(identical(other.height, height) || other.height == height)&&(identical(other.leadGap, leadGap) || other.leadGap == leadGap)&&(identical(other.closeGap, closeGap) || other.closeGap == closeGap)&&(identical(other.labelPaddingStart, labelPaddingStart) || other.labelPaddingStart == labelPaddingStart)&&(identical(other.labelPaddingEnd, labelPaddingEnd) || other.labelPaddingEnd == labelPaddingEnd)&&(identical(other.leadStep, leadStep) || other.leadStep == leadStep)&&(identical(other.closeBox, closeBox) || other.closeBox == closeBox)&&(identical(other.closePaddingStart, closePaddingStart) || other.closePaddingStart == closePaddingStart)&&(identical(other.closePaddingEnd, closePaddingEnd) || other.closePaddingEnd == closePaddingEnd));
}


@override
int get hashCode {
    return Object.hash(runtimeType,height,leadGap,closeGap,labelPaddingStart,labelPaddingEnd,leadStep,closeBox,closePaddingStart,closePaddingEnd);
}

@override
String toString() {
    return 'StratumTagMetrics(height: $height, leadGap: $leadGap, closeGap: $closeGap, labelPaddingStart: $labelPaddingStart, labelPaddingEnd: $labelPaddingEnd, leadStep: $leadStep, closeBox: $closeBox, closePaddingStart: $closePaddingStart, closePaddingEnd: $closePaddingEnd)';
}


}

/// @nodoc
abstract mixin class _$StratumTagMetricsCopyWith<$Res> implements $StratumTagMetricsCopyWith<$Res> {
  factory _$StratumTagMetricsCopyWith(_StratumTagMetrics value, $Res Function(_StratumTagMetrics) _then) = __$StratumTagMetricsCopyWithImpl;
@override @useResult
$Res call({
 double height, double leadGap, double closeGap, double labelPaddingStart, double labelPaddingEnd, WidgetSize leadStep, double closeBox, double closePaddingStart, double closePaddingEnd
});




}
/// @nodoc
class __$StratumTagMetricsCopyWithImpl<$Res>
    implements _$StratumTagMetricsCopyWith<$Res> {
  __$StratumTagMetricsCopyWithImpl(this._self, this._then);

  final _StratumTagMetrics _self;
  final $Res Function(_StratumTagMetrics) _then;

/// Create a copy of StratumTagMetrics
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? height = null,Object? leadGap = null,Object? closeGap = null,Object? labelPaddingStart = null,Object? labelPaddingEnd = null,Object? leadStep = null,Object? closeBox = null,Object? closePaddingStart = null,Object? closePaddingEnd = null,}) {
  return _then(_StratumTagMetrics(
height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as double,leadGap: null == leadGap ? _self.leadGap : leadGap // ignore: cast_nullable_to_non_nullable
as double,closeGap: null == closeGap ? _self.closeGap : closeGap // ignore: cast_nullable_to_non_nullable
as double,labelPaddingStart: null == labelPaddingStart ? _self.labelPaddingStart : labelPaddingStart // ignore: cast_nullable_to_non_nullable
as double,labelPaddingEnd: null == labelPaddingEnd ? _self.labelPaddingEnd : labelPaddingEnd // ignore: cast_nullable_to_non_nullable
as double,leadStep: null == leadStep ? _self.leadStep : leadStep // ignore: cast_nullable_to_non_nullable
as WidgetSize,closeBox: null == closeBox ? _self.closeBox : closeBox // ignore: cast_nullable_to_non_nullable
as double,closePaddingStart: null == closePaddingStart ? _self.closePaddingStart : closePaddingStart // ignore: cast_nullable_to_non_nullable
as double,closePaddingEnd: null == closePaddingEnd ? _self.closePaddingEnd : closePaddingEnd // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
