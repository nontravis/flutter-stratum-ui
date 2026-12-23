// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_slider_metrics.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumSliderMetrics {

/// The thickness of the rail and its fill.
 double get thickness;/// The length of a track that no parent bounds and no custom length sets.
 double get trackLength;/// The corner radius of the rail and its fill.
 double get railRadius;/// The side of the handle of a one-value slider, and the height across
/// the rail of each handle of a range.
 double get handle;/// The corner radius of the handle of a one-value slider.
 double get handleRadius;/// The extent along the rail of each handle of a range.
 double get rangeHandle;/// The width of the ring around the handle of a one-value slider.
 double get ringWidth;/// The width of the ring around each handle of a range.
 double get rangeRingWidth;/// The radius of the outer corners of each handle of a range.
 double get rangeCornerRadius;/// The space between the ticks and a horizontal track.
 double get marksGap;/// The space between the ticks and a vertical track, on top of
/// [verticalMarksGap].
 double get marksInset;/// The space below a horizontal track with its boundary labels beside it.
 double get sideTrackBottomInset;/// The space between a horizontal track and a boundary label beside it.
 double get sideLabelGap;/// The space between two boundary labels on one row.
 double get rowLabelGap;/// The space above the helper text.
 double get helperInset;/// The space between a vertical track and its ticks, before
/// [marksInset] is added to it.
 double get verticalMarksGap;/// The style of the label, before its color.
 StratumTextStyle get labelStyle;/// The style of the boundary labels, before their color.
 StratumTextStyle get boundaryLabelStyle;/// The style of the helper text, before its color.
 StratumTextStyle get helperStyle;/// The style of the tick labels, before their color.
 StratumTextStyle get markStyle;/// The design step the other values belong to: small, medium, or large.
 WidgetSize get step;
/// Create a copy of StratumSliderMetrics
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumSliderMetricsCopyWith<StratumSliderMetrics> get copyWith => _$StratumSliderMetricsCopyWithImpl<StratumSliderMetrics>(this as StratumSliderMetrics, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StratumSliderMetrics;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumSliderMetrics&&(identical(other.thickness, _this.thickness) || other.thickness == _this.thickness)&&(identical(other.trackLength, _this.trackLength) || other.trackLength == _this.trackLength)&&(identical(other.railRadius, _this.railRadius) || other.railRadius == _this.railRadius)&&(identical(other.handle, _this.handle) || other.handle == _this.handle)&&(identical(other.handleRadius, _this.handleRadius) || other.handleRadius == _this.handleRadius)&&(identical(other.rangeHandle, _this.rangeHandle) || other.rangeHandle == _this.rangeHandle)&&(identical(other.ringWidth, _this.ringWidth) || other.ringWidth == _this.ringWidth)&&(identical(other.rangeRingWidth, _this.rangeRingWidth) || other.rangeRingWidth == _this.rangeRingWidth)&&(identical(other.rangeCornerRadius, _this.rangeCornerRadius) || other.rangeCornerRadius == _this.rangeCornerRadius)&&(identical(other.marksGap, _this.marksGap) || other.marksGap == _this.marksGap)&&(identical(other.marksInset, _this.marksInset) || other.marksInset == _this.marksInset)&&(identical(other.sideTrackBottomInset, _this.sideTrackBottomInset) || other.sideTrackBottomInset == _this.sideTrackBottomInset)&&(identical(other.sideLabelGap, _this.sideLabelGap) || other.sideLabelGap == _this.sideLabelGap)&&(identical(other.rowLabelGap, _this.rowLabelGap) || other.rowLabelGap == _this.rowLabelGap)&&(identical(other.helperInset, _this.helperInset) || other.helperInset == _this.helperInset)&&(identical(other.verticalMarksGap, _this.verticalMarksGap) || other.verticalMarksGap == _this.verticalMarksGap)&&(identical(other.labelStyle, _this.labelStyle) || other.labelStyle == _this.labelStyle)&&(identical(other.boundaryLabelStyle, _this.boundaryLabelStyle) || other.boundaryLabelStyle == _this.boundaryLabelStyle)&&(identical(other.helperStyle, _this.helperStyle) || other.helperStyle == _this.helperStyle)&&(identical(other.markStyle, _this.markStyle) || other.markStyle == _this.markStyle)&&(identical(other.step, _this.step) || other.step == _this.step));
}


@override
int get hashCode {
  final _this = this as StratumSliderMetrics;
  return Object.hashAll([runtimeType,_this.thickness,_this.trackLength,_this.railRadius,_this.handle,_this.handleRadius,_this.rangeHandle,_this.ringWidth,_this.rangeRingWidth,_this.rangeCornerRadius,_this.marksGap,_this.marksInset,_this.sideTrackBottomInset,_this.sideLabelGap,_this.rowLabelGap,_this.helperInset,_this.verticalMarksGap,_this.labelStyle,_this.boundaryLabelStyle,_this.helperStyle,_this.markStyle,_this.step]);
}

@override
String toString() {
  final _this = this as StratumSliderMetrics;
  return 'StratumSliderMetrics(thickness: ${_this.thickness}, trackLength: ${_this.trackLength}, railRadius: ${_this.railRadius}, handle: ${_this.handle}, handleRadius: ${_this.handleRadius}, rangeHandle: ${_this.rangeHandle}, ringWidth: ${_this.ringWidth}, rangeRingWidth: ${_this.rangeRingWidth}, rangeCornerRadius: ${_this.rangeCornerRadius}, marksGap: ${_this.marksGap}, marksInset: ${_this.marksInset}, sideTrackBottomInset: ${_this.sideTrackBottomInset}, sideLabelGap: ${_this.sideLabelGap}, rowLabelGap: ${_this.rowLabelGap}, helperInset: ${_this.helperInset}, verticalMarksGap: ${_this.verticalMarksGap}, labelStyle: ${_this.labelStyle}, boundaryLabelStyle: ${_this.boundaryLabelStyle}, helperStyle: ${_this.helperStyle}, markStyle: ${_this.markStyle}, step: ${_this.step})';
}


}

/// @nodoc
abstract mixin class $StratumSliderMetricsCopyWith<$Res>  {
  factory $StratumSliderMetricsCopyWith(StratumSliderMetrics value, $Res Function(StratumSliderMetrics) _then) = _$StratumSliderMetricsCopyWithImpl;
@useResult
$Res call({
 double thickness, double trackLength, double railRadius, double handle, double handleRadius, double rangeHandle, double ringWidth, double rangeRingWidth, double rangeCornerRadius, double marksGap, double marksInset, double sideTrackBottomInset, double sideLabelGap, double rowLabelGap, double helperInset, double verticalMarksGap, StratumTextStyle labelStyle, StratumTextStyle boundaryLabelStyle, StratumTextStyle helperStyle, StratumTextStyle markStyle, WidgetSize step
});


$StratumTextStyleCopyWith<$Res> get labelStyle;$StratumTextStyleCopyWith<$Res> get boundaryLabelStyle;$StratumTextStyleCopyWith<$Res> get helperStyle;$StratumTextStyleCopyWith<$Res> get markStyle;

}
/// @nodoc
class _$StratumSliderMetricsCopyWithImpl<$Res>
    implements $StratumSliderMetricsCopyWith<$Res> {
  _$StratumSliderMetricsCopyWithImpl(this._self, this._then);

  final StratumSliderMetrics _self;
  final $Res Function(StratumSliderMetrics) _then;

/// Create a copy of StratumSliderMetrics
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? thickness = null,Object? trackLength = null,Object? railRadius = null,Object? handle = null,Object? handleRadius = null,Object? rangeHandle = null,Object? ringWidth = null,Object? rangeRingWidth = null,Object? rangeCornerRadius = null,Object? marksGap = null,Object? marksInset = null,Object? sideTrackBottomInset = null,Object? sideLabelGap = null,Object? rowLabelGap = null,Object? helperInset = null,Object? verticalMarksGap = null,Object? labelStyle = null,Object? boundaryLabelStyle = null,Object? helperStyle = null,Object? markStyle = null,Object? step = null,}) {
  return _then(StratumSliderMetrics(
thickness: null == thickness ? _self.thickness : thickness // ignore: cast_nullable_to_non_nullable
as double,trackLength: null == trackLength ? _self.trackLength : trackLength // ignore: cast_nullable_to_non_nullable
as double,railRadius: null == railRadius ? _self.railRadius : railRadius // ignore: cast_nullable_to_non_nullable
as double,handle: null == handle ? _self.handle : handle // ignore: cast_nullable_to_non_nullable
as double,handleRadius: null == handleRadius ? _self.handleRadius : handleRadius // ignore: cast_nullable_to_non_nullable
as double,rangeHandle: null == rangeHandle ? _self.rangeHandle : rangeHandle // ignore: cast_nullable_to_non_nullable
as double,ringWidth: null == ringWidth ? _self.ringWidth : ringWidth // ignore: cast_nullable_to_non_nullable
as double,rangeRingWidth: null == rangeRingWidth ? _self.rangeRingWidth : rangeRingWidth // ignore: cast_nullable_to_non_nullable
as double,rangeCornerRadius: null == rangeCornerRadius ? _self.rangeCornerRadius : rangeCornerRadius // ignore: cast_nullable_to_non_nullable
as double,marksGap: null == marksGap ? _self.marksGap : marksGap // ignore: cast_nullable_to_non_nullable
as double,marksInset: null == marksInset ? _self.marksInset : marksInset // ignore: cast_nullable_to_non_nullable
as double,sideTrackBottomInset: null == sideTrackBottomInset ? _self.sideTrackBottomInset : sideTrackBottomInset // ignore: cast_nullable_to_non_nullable
as double,sideLabelGap: null == sideLabelGap ? _self.sideLabelGap : sideLabelGap // ignore: cast_nullable_to_non_nullable
as double,rowLabelGap: null == rowLabelGap ? _self.rowLabelGap : rowLabelGap // ignore: cast_nullable_to_non_nullable
as double,helperInset: null == helperInset ? _self.helperInset : helperInset // ignore: cast_nullable_to_non_nullable
as double,verticalMarksGap: null == verticalMarksGap ? _self.verticalMarksGap : verticalMarksGap // ignore: cast_nullable_to_non_nullable
as double,labelStyle: null == labelStyle ? _self.labelStyle : labelStyle // ignore: cast_nullable_to_non_nullable
as StratumTextStyle,boundaryLabelStyle: null == boundaryLabelStyle ? _self.boundaryLabelStyle : boundaryLabelStyle // ignore: cast_nullable_to_non_nullable
as StratumTextStyle,helperStyle: null == helperStyle ? _self.helperStyle : helperStyle // ignore: cast_nullable_to_non_nullable
as StratumTextStyle,markStyle: null == markStyle ? _self.markStyle : markStyle // ignore: cast_nullable_to_non_nullable
as StratumTextStyle,step: null == step ? _self.step : step // ignore: cast_nullable_to_non_nullable
as WidgetSize,
  ));
}
/// Create a copy of StratumSliderMetrics
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StratumTextStyleCopyWith<$Res> get labelStyle {
  
  return $StratumTextStyleCopyWith<$Res>(_self.labelStyle, (value) {
    return _then(_self.copyWith(labelStyle: value));
  });
}/// Create a copy of StratumSliderMetrics
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StratumTextStyleCopyWith<$Res> get boundaryLabelStyle {
  
  return $StratumTextStyleCopyWith<$Res>(_self.boundaryLabelStyle, (value) {
    return _then(_self.copyWith(boundaryLabelStyle: value));
  });
}/// Create a copy of StratumSliderMetrics
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StratumTextStyleCopyWith<$Res> get helperStyle {
  
  return $StratumTextStyleCopyWith<$Res>(_self.helperStyle, (value) {
    return _then(_self.copyWith(helperStyle: value));
  });
}/// Create a copy of StratumSliderMetrics
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StratumTextStyleCopyWith<$Res> get markStyle {
  
  return $StratumTextStyleCopyWith<$Res>(_self.markStyle, (value) {
    return _then(_self.copyWith(markStyle: value));
  });
}
}



/// @nodoc


class _StratumSliderMetrics extends StratumSliderMetrics {
  const _StratumSliderMetrics({required this.thickness, required this.trackLength, required this.railRadius, required this.handle, required this.handleRadius, required this.rangeHandle, required this.ringWidth, required this.rangeRingWidth, required this.rangeCornerRadius, required this.marksGap, required this.marksInset, required this.sideTrackBottomInset, required this.sideLabelGap, required this.rowLabelGap, required this.helperInset, required this.verticalMarksGap, required this.labelStyle, required this.boundaryLabelStyle, required this.helperStyle, required this.markStyle, required this.step}): super._();
  

/// The thickness of the rail and its fill.
@override final  double thickness;
/// The length of a track that no parent bounds and no custom length sets.
@override final  double trackLength;
/// The corner radius of the rail and its fill.
@override final  double railRadius;
/// The side of the handle of a one-value slider, and the height across
/// the rail of each handle of a range.
@override final  double handle;
/// The corner radius of the handle of a one-value slider.
@override final  double handleRadius;
/// The extent along the rail of each handle of a range.
@override final  double rangeHandle;
/// The width of the ring around the handle of a one-value slider.
@override final  double ringWidth;
/// The width of the ring around each handle of a range.
@override final  double rangeRingWidth;
/// The radius of the outer corners of each handle of a range.
@override final  double rangeCornerRadius;
/// The space between the ticks and a horizontal track.
@override final  double marksGap;
/// The space between the ticks and a vertical track, on top of
/// [verticalMarksGap].
@override final  double marksInset;
/// The space below a horizontal track with its boundary labels beside it.
@override final  double sideTrackBottomInset;
/// The space between a horizontal track and a boundary label beside it.
@override final  double sideLabelGap;
/// The space between two boundary labels on one row.
@override final  double rowLabelGap;
/// The space above the helper text.
@override final  double helperInset;
/// The space between a vertical track and its ticks, before
/// [marksInset] is added to it.
@override final  double verticalMarksGap;
/// The style of the label, before its color.
@override final  StratumTextStyle labelStyle;
/// The style of the boundary labels, before their color.
@override final  StratumTextStyle boundaryLabelStyle;
/// The style of the helper text, before its color.
@override final  StratumTextStyle helperStyle;
/// The style of the tick labels, before their color.
@override final  StratumTextStyle markStyle;
/// The design step the other values belong to: small, medium, or large.
@override final  WidgetSize step;

/// Create a copy of StratumSliderMetrics
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StratumSliderMetricsCopyWith<_StratumSliderMetrics> get copyWith => __$StratumSliderMetricsCopyWithImpl<_StratumSliderMetrics>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StratumSliderMetrics&&(identical(other.thickness, thickness) || other.thickness == thickness)&&(identical(other.trackLength, trackLength) || other.trackLength == trackLength)&&(identical(other.railRadius, railRadius) || other.railRadius == railRadius)&&(identical(other.handle, handle) || other.handle == handle)&&(identical(other.handleRadius, handleRadius) || other.handleRadius == handleRadius)&&(identical(other.rangeHandle, rangeHandle) || other.rangeHandle == rangeHandle)&&(identical(other.ringWidth, ringWidth) || other.ringWidth == ringWidth)&&(identical(other.rangeRingWidth, rangeRingWidth) || other.rangeRingWidth == rangeRingWidth)&&(identical(other.rangeCornerRadius, rangeCornerRadius) || other.rangeCornerRadius == rangeCornerRadius)&&(identical(other.marksGap, marksGap) || other.marksGap == marksGap)&&(identical(other.marksInset, marksInset) || other.marksInset == marksInset)&&(identical(other.sideTrackBottomInset, sideTrackBottomInset) || other.sideTrackBottomInset == sideTrackBottomInset)&&(identical(other.sideLabelGap, sideLabelGap) || other.sideLabelGap == sideLabelGap)&&(identical(other.rowLabelGap, rowLabelGap) || other.rowLabelGap == rowLabelGap)&&(identical(other.helperInset, helperInset) || other.helperInset == helperInset)&&(identical(other.verticalMarksGap, verticalMarksGap) || other.verticalMarksGap == verticalMarksGap)&&(identical(other.labelStyle, labelStyle) || other.labelStyle == labelStyle)&&(identical(other.boundaryLabelStyle, boundaryLabelStyle) || other.boundaryLabelStyle == boundaryLabelStyle)&&(identical(other.helperStyle, helperStyle) || other.helperStyle == helperStyle)&&(identical(other.markStyle, markStyle) || other.markStyle == markStyle)&&(identical(other.step, step) || other.step == step));
}


@override
int get hashCode {
    return Object.hashAll([runtimeType,thickness,trackLength,railRadius,handle,handleRadius,rangeHandle,ringWidth,rangeRingWidth,rangeCornerRadius,marksGap,marksInset,sideTrackBottomInset,sideLabelGap,rowLabelGap,helperInset,verticalMarksGap,labelStyle,boundaryLabelStyle,helperStyle,markStyle,step]);
}

@override
String toString() {
    return 'StratumSliderMetrics(thickness: $thickness, trackLength: $trackLength, railRadius: $railRadius, handle: $handle, handleRadius: $handleRadius, rangeHandle: $rangeHandle, ringWidth: $ringWidth, rangeRingWidth: $rangeRingWidth, rangeCornerRadius: $rangeCornerRadius, marksGap: $marksGap, marksInset: $marksInset, sideTrackBottomInset: $sideTrackBottomInset, sideLabelGap: $sideLabelGap, rowLabelGap: $rowLabelGap, helperInset: $helperInset, verticalMarksGap: $verticalMarksGap, labelStyle: $labelStyle, boundaryLabelStyle: $boundaryLabelStyle, helperStyle: $helperStyle, markStyle: $markStyle, step: $step)';
}


}

/// @nodoc
abstract mixin class _$StratumSliderMetricsCopyWith<$Res> implements $StratumSliderMetricsCopyWith<$Res> {
  factory _$StratumSliderMetricsCopyWith(_StratumSliderMetrics value, $Res Function(_StratumSliderMetrics) _then) = __$StratumSliderMetricsCopyWithImpl;
@override @useResult
$Res call({
 double thickness, double trackLength, double railRadius, double handle, double handleRadius, double rangeHandle, double ringWidth, double rangeRingWidth, double rangeCornerRadius, double marksGap, double marksInset, double sideTrackBottomInset, double sideLabelGap, double rowLabelGap, double helperInset, double verticalMarksGap, StratumTextStyle labelStyle, StratumTextStyle boundaryLabelStyle, StratumTextStyle helperStyle, StratumTextStyle markStyle, WidgetSize step
});


@override $StratumTextStyleCopyWith<$Res> get labelStyle;@override $StratumTextStyleCopyWith<$Res> get boundaryLabelStyle;@override $StratumTextStyleCopyWith<$Res> get helperStyle;@override $StratumTextStyleCopyWith<$Res> get markStyle;

}
/// @nodoc
class __$StratumSliderMetricsCopyWithImpl<$Res>
    implements _$StratumSliderMetricsCopyWith<$Res> {
  __$StratumSliderMetricsCopyWithImpl(this._self, this._then);

  final _StratumSliderMetrics _self;
  final $Res Function(_StratumSliderMetrics) _then;

/// Create a copy of StratumSliderMetrics
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? thickness = null,Object? trackLength = null,Object? railRadius = null,Object? handle = null,Object? handleRadius = null,Object? rangeHandle = null,Object? ringWidth = null,Object? rangeRingWidth = null,Object? rangeCornerRadius = null,Object? marksGap = null,Object? marksInset = null,Object? sideTrackBottomInset = null,Object? sideLabelGap = null,Object? rowLabelGap = null,Object? helperInset = null,Object? verticalMarksGap = null,Object? labelStyle = null,Object? boundaryLabelStyle = null,Object? helperStyle = null,Object? markStyle = null,Object? step = null,}) {
  return _then(_StratumSliderMetrics(
thickness: null == thickness ? _self.thickness : thickness // ignore: cast_nullable_to_non_nullable
as double,trackLength: null == trackLength ? _self.trackLength : trackLength // ignore: cast_nullable_to_non_nullable
as double,railRadius: null == railRadius ? _self.railRadius : railRadius // ignore: cast_nullable_to_non_nullable
as double,handle: null == handle ? _self.handle : handle // ignore: cast_nullable_to_non_nullable
as double,handleRadius: null == handleRadius ? _self.handleRadius : handleRadius // ignore: cast_nullable_to_non_nullable
as double,rangeHandle: null == rangeHandle ? _self.rangeHandle : rangeHandle // ignore: cast_nullable_to_non_nullable
as double,ringWidth: null == ringWidth ? _self.ringWidth : ringWidth // ignore: cast_nullable_to_non_nullable
as double,rangeRingWidth: null == rangeRingWidth ? _self.rangeRingWidth : rangeRingWidth // ignore: cast_nullable_to_non_nullable
as double,rangeCornerRadius: null == rangeCornerRadius ? _self.rangeCornerRadius : rangeCornerRadius // ignore: cast_nullable_to_non_nullable
as double,marksGap: null == marksGap ? _self.marksGap : marksGap // ignore: cast_nullable_to_non_nullable
as double,marksInset: null == marksInset ? _self.marksInset : marksInset // ignore: cast_nullable_to_non_nullable
as double,sideTrackBottomInset: null == sideTrackBottomInset ? _self.sideTrackBottomInset : sideTrackBottomInset // ignore: cast_nullable_to_non_nullable
as double,sideLabelGap: null == sideLabelGap ? _self.sideLabelGap : sideLabelGap // ignore: cast_nullable_to_non_nullable
as double,rowLabelGap: null == rowLabelGap ? _self.rowLabelGap : rowLabelGap // ignore: cast_nullable_to_non_nullable
as double,helperInset: null == helperInset ? _self.helperInset : helperInset // ignore: cast_nullable_to_non_nullable
as double,verticalMarksGap: null == verticalMarksGap ? _self.verticalMarksGap : verticalMarksGap // ignore: cast_nullable_to_non_nullable
as double,labelStyle: null == labelStyle ? _self.labelStyle : labelStyle // ignore: cast_nullable_to_non_nullable
as StratumTextStyle,boundaryLabelStyle: null == boundaryLabelStyle ? _self.boundaryLabelStyle : boundaryLabelStyle // ignore: cast_nullable_to_non_nullable
as StratumTextStyle,helperStyle: null == helperStyle ? _self.helperStyle : helperStyle // ignore: cast_nullable_to_non_nullable
as StratumTextStyle,markStyle: null == markStyle ? _self.markStyle : markStyle // ignore: cast_nullable_to_non_nullable
as StratumTextStyle,step: null == step ? _self.step : step // ignore: cast_nullable_to_non_nullable
as WidgetSize,
  ));
}

/// Create a copy of StratumSliderMetrics
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StratumTextStyleCopyWith<$Res> get labelStyle {
  
  return $StratumTextStyleCopyWith<$Res>(_self.labelStyle, (value) {
    return _then(_self.copyWith(labelStyle: value));
  });
}/// Create a copy of StratumSliderMetrics
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StratumTextStyleCopyWith<$Res> get boundaryLabelStyle {
  
  return $StratumTextStyleCopyWith<$Res>(_self.boundaryLabelStyle, (value) {
    return _then(_self.copyWith(boundaryLabelStyle: value));
  });
}/// Create a copy of StratumSliderMetrics
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StratumTextStyleCopyWith<$Res> get helperStyle {
  
  return $StratumTextStyleCopyWith<$Res>(_self.helperStyle, (value) {
    return _then(_self.copyWith(helperStyle: value));
  });
}/// Create a copy of StratumSliderMetrics
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StratumTextStyleCopyWith<$Res> get markStyle {
  
  return $StratumTextStyleCopyWith<$Res>(_self.markStyle, (value) {
    return _then(_self.copyWith(markStyle: value));
  });
}
}

// dart format on
