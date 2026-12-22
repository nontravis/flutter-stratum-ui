// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_scrollbar_metrics.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumScrollbarMetrics {

/// The bar's thickness across the scroll axis.
 double get barThickness;/// The space between the bar's edge and the thumb across the scroll axis.
 double get crossPadding;/// The space between the bar's end and the thumb along the scroll axis.
 double get mainPadding;/// The thumb's thickness at rest.
 double get thumbThickness;/// The thumb's thickness while the pointer is over the bar or drags it.
 double get hoverThumbThickness;/// The thumb's corner radius.
 double get thumbRadius;/// The thumb's color at rest; null reads the look's theme color.
 Color? get thumbColor;/// The track's fill; null reads the look's theme color, if it has one.
 Color? get trackColor;/// The hairline along the bar's content side; null reads the look's theme
/// color, if it has one.
 Color? get borderColor;/// The length along the scroll axis of an arrow button at each end; 0
/// draws no buttons.
 double get buttonLength;/// The arrow glyph's size across the scroll axis.
 double get arrowWidth;/// The arrow glyph's size along the scroll axis.
 double get arrowHeight;/// The arrow glyph's color; null reads the look's theme color.
 Color? get arrowColor;/// How far one arrow press scrolls.
 double get arrowStep;/// How long a held arrow waits before it repeats its step.
 Duration get arrowRepeatDelay;/// The time between repeated steps of a held arrow.
 Duration get arrowRepeatInterval;/// How far the thumb color moves toward full contrast while hovered.
 double get hoverEmphasis;/// How far the thumb color moves toward full contrast while dragged.
 double get dragEmphasis;
/// Create a copy of StratumScrollbarMetrics
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumScrollbarMetricsCopyWith<StratumScrollbarMetrics> get copyWith => _$StratumScrollbarMetricsCopyWithImpl<StratumScrollbarMetrics>(this as StratumScrollbarMetrics, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StratumScrollbarMetrics;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumScrollbarMetrics&&(identical(other.barThickness, _this.barThickness) || other.barThickness == _this.barThickness)&&(identical(other.crossPadding, _this.crossPadding) || other.crossPadding == _this.crossPadding)&&(identical(other.mainPadding, _this.mainPadding) || other.mainPadding == _this.mainPadding)&&(identical(other.thumbThickness, _this.thumbThickness) || other.thumbThickness == _this.thumbThickness)&&(identical(other.hoverThumbThickness, _this.hoverThumbThickness) || other.hoverThumbThickness == _this.hoverThumbThickness)&&(identical(other.thumbRadius, _this.thumbRadius) || other.thumbRadius == _this.thumbRadius)&&(identical(other.thumbColor, _this.thumbColor) || other.thumbColor == _this.thumbColor)&&(identical(other.trackColor, _this.trackColor) || other.trackColor == _this.trackColor)&&(identical(other.borderColor, _this.borderColor) || other.borderColor == _this.borderColor)&&(identical(other.buttonLength, _this.buttonLength) || other.buttonLength == _this.buttonLength)&&(identical(other.arrowWidth, _this.arrowWidth) || other.arrowWidth == _this.arrowWidth)&&(identical(other.arrowHeight, _this.arrowHeight) || other.arrowHeight == _this.arrowHeight)&&(identical(other.arrowColor, _this.arrowColor) || other.arrowColor == _this.arrowColor)&&(identical(other.arrowStep, _this.arrowStep) || other.arrowStep == _this.arrowStep)&&(identical(other.arrowRepeatDelay, _this.arrowRepeatDelay) || other.arrowRepeatDelay == _this.arrowRepeatDelay)&&(identical(other.arrowRepeatInterval, _this.arrowRepeatInterval) || other.arrowRepeatInterval == _this.arrowRepeatInterval)&&(identical(other.hoverEmphasis, _this.hoverEmphasis) || other.hoverEmphasis == _this.hoverEmphasis)&&(identical(other.dragEmphasis, _this.dragEmphasis) || other.dragEmphasis == _this.dragEmphasis));
}


@override
int get hashCode {
  final _this = this as StratumScrollbarMetrics;
  return Object.hash(runtimeType,_this.barThickness,_this.crossPadding,_this.mainPadding,_this.thumbThickness,_this.hoverThumbThickness,_this.thumbRadius,_this.thumbColor,_this.trackColor,_this.borderColor,_this.buttonLength,_this.arrowWidth,_this.arrowHeight,_this.arrowColor,_this.arrowStep,_this.arrowRepeatDelay,_this.arrowRepeatInterval,_this.hoverEmphasis,_this.dragEmphasis);
}

@override
String toString() {
  final _this = this as StratumScrollbarMetrics;
  return 'StratumScrollbarMetrics(barThickness: ${_this.barThickness}, crossPadding: ${_this.crossPadding}, mainPadding: ${_this.mainPadding}, thumbThickness: ${_this.thumbThickness}, hoverThumbThickness: ${_this.hoverThumbThickness}, thumbRadius: ${_this.thumbRadius}, thumbColor: ${_this.thumbColor}, trackColor: ${_this.trackColor}, borderColor: ${_this.borderColor}, buttonLength: ${_this.buttonLength}, arrowWidth: ${_this.arrowWidth}, arrowHeight: ${_this.arrowHeight}, arrowColor: ${_this.arrowColor}, arrowStep: ${_this.arrowStep}, arrowRepeatDelay: ${_this.arrowRepeatDelay}, arrowRepeatInterval: ${_this.arrowRepeatInterval}, hoverEmphasis: ${_this.hoverEmphasis}, dragEmphasis: ${_this.dragEmphasis})';
}


}

/// @nodoc
abstract mixin class $StratumScrollbarMetricsCopyWith<$Res>  {
  factory $StratumScrollbarMetricsCopyWith(StratumScrollbarMetrics value, $Res Function(StratumScrollbarMetrics) _then) = _$StratumScrollbarMetricsCopyWithImpl;
@useResult
$Res call({
 double barThickness, double crossPadding, double mainPadding, double thumbThickness, double hoverThumbThickness, double thumbRadius, Color? thumbColor, Color? trackColor, Color? borderColor, double buttonLength, double arrowWidth, double arrowHeight, Color? arrowColor, double arrowStep, Duration arrowRepeatDelay, Duration arrowRepeatInterval, double hoverEmphasis, double dragEmphasis
});




}
/// @nodoc
class _$StratumScrollbarMetricsCopyWithImpl<$Res>
    implements $StratumScrollbarMetricsCopyWith<$Res> {
  _$StratumScrollbarMetricsCopyWithImpl(this._self, this._then);

  final StratumScrollbarMetrics _self;
  final $Res Function(StratumScrollbarMetrics) _then;

/// Create a copy of StratumScrollbarMetrics
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? barThickness = null,Object? crossPadding = null,Object? mainPadding = null,Object? thumbThickness = null,Object? hoverThumbThickness = null,Object? thumbRadius = null,Object? thumbColor = freezed,Object? trackColor = freezed,Object? borderColor = freezed,Object? buttonLength = null,Object? arrowWidth = null,Object? arrowHeight = null,Object? arrowColor = freezed,Object? arrowStep = null,Object? arrowRepeatDelay = null,Object? arrowRepeatInterval = null,Object? hoverEmphasis = null,Object? dragEmphasis = null,}) {
  return _then(StratumScrollbarMetrics(
barThickness: null == barThickness ? _self.barThickness : barThickness // ignore: cast_nullable_to_non_nullable
as double,crossPadding: null == crossPadding ? _self.crossPadding : crossPadding // ignore: cast_nullable_to_non_nullable
as double,mainPadding: null == mainPadding ? _self.mainPadding : mainPadding // ignore: cast_nullable_to_non_nullable
as double,thumbThickness: null == thumbThickness ? _self.thumbThickness : thumbThickness // ignore: cast_nullable_to_non_nullable
as double,hoverThumbThickness: null == hoverThumbThickness ? _self.hoverThumbThickness : hoverThumbThickness // ignore: cast_nullable_to_non_nullable
as double,thumbRadius: null == thumbRadius ? _self.thumbRadius : thumbRadius // ignore: cast_nullable_to_non_nullable
as double,thumbColor: freezed == thumbColor ? _self.thumbColor : thumbColor // ignore: cast_nullable_to_non_nullable
as Color?,trackColor: freezed == trackColor ? _self.trackColor : trackColor // ignore: cast_nullable_to_non_nullable
as Color?,borderColor: freezed == borderColor ? _self.borderColor : borderColor // ignore: cast_nullable_to_non_nullable
as Color?,buttonLength: null == buttonLength ? _self.buttonLength : buttonLength // ignore: cast_nullable_to_non_nullable
as double,arrowWidth: null == arrowWidth ? _self.arrowWidth : arrowWidth // ignore: cast_nullable_to_non_nullable
as double,arrowHeight: null == arrowHeight ? _self.arrowHeight : arrowHeight // ignore: cast_nullable_to_non_nullable
as double,arrowColor: freezed == arrowColor ? _self.arrowColor : arrowColor // ignore: cast_nullable_to_non_nullable
as Color?,arrowStep: null == arrowStep ? _self.arrowStep : arrowStep // ignore: cast_nullable_to_non_nullable
as double,arrowRepeatDelay: null == arrowRepeatDelay ? _self.arrowRepeatDelay : arrowRepeatDelay // ignore: cast_nullable_to_non_nullable
as Duration,arrowRepeatInterval: null == arrowRepeatInterval ? _self.arrowRepeatInterval : arrowRepeatInterval // ignore: cast_nullable_to_non_nullable
as Duration,hoverEmphasis: null == hoverEmphasis ? _self.hoverEmphasis : hoverEmphasis // ignore: cast_nullable_to_non_nullable
as double,dragEmphasis: null == dragEmphasis ? _self.dragEmphasis : dragEmphasis // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}



/// @nodoc


class _StratumScrollbarMetrics extends StratumScrollbarMetrics {
  const _StratumScrollbarMetrics({required this.barThickness, required this.crossPadding, required this.mainPadding, required this.thumbThickness, required this.hoverThumbThickness, required this.thumbRadius, this.thumbColor, this.trackColor, this.borderColor, this.buttonLength = 0.0, this.arrowWidth = 0.0, this.arrowHeight = 0.0, this.arrowColor, this.arrowStep = 40.0, this.arrowRepeatDelay = const Duration(milliseconds: 400), this.arrowRepeatInterval = const Duration(milliseconds: 50), this.hoverEmphasis = 0.25, this.dragEmphasis = 0.5}): super._();
  

/// The bar's thickness across the scroll axis.
@override final  double barThickness;
/// The space between the bar's edge and the thumb across the scroll axis.
@override final  double crossPadding;
/// The space between the bar's end and the thumb along the scroll axis.
@override final  double mainPadding;
/// The thumb's thickness at rest.
@override final  double thumbThickness;
/// The thumb's thickness while the pointer is over the bar or drags it.
@override final  double hoverThumbThickness;
/// The thumb's corner radius.
@override final  double thumbRadius;
/// The thumb's color at rest; null reads the look's theme color.
@override final  Color? thumbColor;
/// The track's fill; null reads the look's theme color, if it has one.
@override final  Color? trackColor;
/// The hairline along the bar's content side; null reads the look's theme
/// color, if it has one.
@override final  Color? borderColor;
/// The length along the scroll axis of an arrow button at each end; 0
/// draws no buttons.
@override@JsonKey() final  double buttonLength;
/// The arrow glyph's size across the scroll axis.
@override@JsonKey() final  double arrowWidth;
/// The arrow glyph's size along the scroll axis.
@override@JsonKey() final  double arrowHeight;
/// The arrow glyph's color; null reads the look's theme color.
@override final  Color? arrowColor;
/// How far one arrow press scrolls.
@override@JsonKey() final  double arrowStep;
/// How long a held arrow waits before it repeats its step.
@override@JsonKey() final  Duration arrowRepeatDelay;
/// The time between repeated steps of a held arrow.
@override@JsonKey() final  Duration arrowRepeatInterval;
/// How far the thumb color moves toward full contrast while hovered.
@override@JsonKey() final  double hoverEmphasis;
/// How far the thumb color moves toward full contrast while dragged.
@override@JsonKey() final  double dragEmphasis;

/// Create a copy of StratumScrollbarMetrics
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StratumScrollbarMetricsCopyWith<_StratumScrollbarMetrics> get copyWith => __$StratumScrollbarMetricsCopyWithImpl<_StratumScrollbarMetrics>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StratumScrollbarMetrics&&(identical(other.barThickness, barThickness) || other.barThickness == barThickness)&&(identical(other.crossPadding, crossPadding) || other.crossPadding == crossPadding)&&(identical(other.mainPadding, mainPadding) || other.mainPadding == mainPadding)&&(identical(other.thumbThickness, thumbThickness) || other.thumbThickness == thumbThickness)&&(identical(other.hoverThumbThickness, hoverThumbThickness) || other.hoverThumbThickness == hoverThumbThickness)&&(identical(other.thumbRadius, thumbRadius) || other.thumbRadius == thumbRadius)&&(identical(other.thumbColor, thumbColor) || other.thumbColor == thumbColor)&&(identical(other.trackColor, trackColor) || other.trackColor == trackColor)&&(identical(other.borderColor, borderColor) || other.borderColor == borderColor)&&(identical(other.buttonLength, buttonLength) || other.buttonLength == buttonLength)&&(identical(other.arrowWidth, arrowWidth) || other.arrowWidth == arrowWidth)&&(identical(other.arrowHeight, arrowHeight) || other.arrowHeight == arrowHeight)&&(identical(other.arrowColor, arrowColor) || other.arrowColor == arrowColor)&&(identical(other.arrowStep, arrowStep) || other.arrowStep == arrowStep)&&(identical(other.arrowRepeatDelay, arrowRepeatDelay) || other.arrowRepeatDelay == arrowRepeatDelay)&&(identical(other.arrowRepeatInterval, arrowRepeatInterval) || other.arrowRepeatInterval == arrowRepeatInterval)&&(identical(other.hoverEmphasis, hoverEmphasis) || other.hoverEmphasis == hoverEmphasis)&&(identical(other.dragEmphasis, dragEmphasis) || other.dragEmphasis == dragEmphasis));
}


@override
int get hashCode {
    return Object.hash(runtimeType,barThickness,crossPadding,mainPadding,thumbThickness,hoverThumbThickness,thumbRadius,thumbColor,trackColor,borderColor,buttonLength,arrowWidth,arrowHeight,arrowColor,arrowStep,arrowRepeatDelay,arrowRepeatInterval,hoverEmphasis,dragEmphasis);
}

@override
String toString() {
    return 'StratumScrollbarMetrics(barThickness: $barThickness, crossPadding: $crossPadding, mainPadding: $mainPadding, thumbThickness: $thumbThickness, hoverThumbThickness: $hoverThumbThickness, thumbRadius: $thumbRadius, thumbColor: $thumbColor, trackColor: $trackColor, borderColor: $borderColor, buttonLength: $buttonLength, arrowWidth: $arrowWidth, arrowHeight: $arrowHeight, arrowColor: $arrowColor, arrowStep: $arrowStep, arrowRepeatDelay: $arrowRepeatDelay, arrowRepeatInterval: $arrowRepeatInterval, hoverEmphasis: $hoverEmphasis, dragEmphasis: $dragEmphasis)';
}


}

/// @nodoc
abstract mixin class _$StratumScrollbarMetricsCopyWith<$Res> implements $StratumScrollbarMetricsCopyWith<$Res> {
  factory _$StratumScrollbarMetricsCopyWith(_StratumScrollbarMetrics value, $Res Function(_StratumScrollbarMetrics) _then) = __$StratumScrollbarMetricsCopyWithImpl;
@override @useResult
$Res call({
 double barThickness, double crossPadding, double mainPadding, double thumbThickness, double hoverThumbThickness, double thumbRadius, Color? thumbColor, Color? trackColor, Color? borderColor, double buttonLength, double arrowWidth, double arrowHeight, Color? arrowColor, double arrowStep, Duration arrowRepeatDelay, Duration arrowRepeatInterval, double hoverEmphasis, double dragEmphasis
});




}
/// @nodoc
class __$StratumScrollbarMetricsCopyWithImpl<$Res>
    implements _$StratumScrollbarMetricsCopyWith<$Res> {
  __$StratumScrollbarMetricsCopyWithImpl(this._self, this._then);

  final _StratumScrollbarMetrics _self;
  final $Res Function(_StratumScrollbarMetrics) _then;

/// Create a copy of StratumScrollbarMetrics
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? barThickness = null,Object? crossPadding = null,Object? mainPadding = null,Object? thumbThickness = null,Object? hoverThumbThickness = null,Object? thumbRadius = null,Object? thumbColor = freezed,Object? trackColor = freezed,Object? borderColor = freezed,Object? buttonLength = null,Object? arrowWidth = null,Object? arrowHeight = null,Object? arrowColor = freezed,Object? arrowStep = null,Object? arrowRepeatDelay = null,Object? arrowRepeatInterval = null,Object? hoverEmphasis = null,Object? dragEmphasis = null,}) {
  return _then(_StratumScrollbarMetrics(
barThickness: null == barThickness ? _self.barThickness : barThickness // ignore: cast_nullable_to_non_nullable
as double,crossPadding: null == crossPadding ? _self.crossPadding : crossPadding // ignore: cast_nullable_to_non_nullable
as double,mainPadding: null == mainPadding ? _self.mainPadding : mainPadding // ignore: cast_nullable_to_non_nullable
as double,thumbThickness: null == thumbThickness ? _self.thumbThickness : thumbThickness // ignore: cast_nullable_to_non_nullable
as double,hoverThumbThickness: null == hoverThumbThickness ? _self.hoverThumbThickness : hoverThumbThickness // ignore: cast_nullable_to_non_nullable
as double,thumbRadius: null == thumbRadius ? _self.thumbRadius : thumbRadius // ignore: cast_nullable_to_non_nullable
as double,thumbColor: freezed == thumbColor ? _self.thumbColor : thumbColor // ignore: cast_nullable_to_non_nullable
as Color?,trackColor: freezed == trackColor ? _self.trackColor : trackColor // ignore: cast_nullable_to_non_nullable
as Color?,borderColor: freezed == borderColor ? _self.borderColor : borderColor // ignore: cast_nullable_to_non_nullable
as Color?,buttonLength: null == buttonLength ? _self.buttonLength : buttonLength // ignore: cast_nullable_to_non_nullable
as double,arrowWidth: null == arrowWidth ? _self.arrowWidth : arrowWidth // ignore: cast_nullable_to_non_nullable
as double,arrowHeight: null == arrowHeight ? _self.arrowHeight : arrowHeight // ignore: cast_nullable_to_non_nullable
as double,arrowColor: freezed == arrowColor ? _self.arrowColor : arrowColor // ignore: cast_nullable_to_non_nullable
as Color?,arrowStep: null == arrowStep ? _self.arrowStep : arrowStep // ignore: cast_nullable_to_non_nullable
as double,arrowRepeatDelay: null == arrowRepeatDelay ? _self.arrowRepeatDelay : arrowRepeatDelay // ignore: cast_nullable_to_non_nullable
as Duration,arrowRepeatInterval: null == arrowRepeatInterval ? _self.arrowRepeatInterval : arrowRepeatInterval // ignore: cast_nullable_to_non_nullable
as Duration,hoverEmphasis: null == hoverEmphasis ? _self.hoverEmphasis : hoverEmphasis // ignore: cast_nullable_to_non_nullable
as double,dragEmphasis: null == dragEmphasis ? _self.dragEmphasis : dragEmphasis // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
