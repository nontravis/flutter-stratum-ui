// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_inline_audio_player_metrics.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumInlineAudioPlayerMetrics {

/// The height of the player's box.
 double get height;/// The least height of the row that holds the scrubber and the time.
 double get timelineHeight;/// The space between the scrubber and the time.
 double get timelineGap;/// The size of the play and volume icon buttons.
 WidgetSize get buttonSize;/// The size of the bare track of the scrubber.
 WidgetSize get trackSize;/// The style of the time, before its color.
 StratumTextStyle get timeStyle;/// The width of the player under a parent that sets none.
 double get width;/// The design step the other values belong to: small, medium, or large.
 WidgetSize get step;
/// Create a copy of StratumInlineAudioPlayerMetrics
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumInlineAudioPlayerMetricsCopyWith<StratumInlineAudioPlayerMetrics> get copyWith => _$StratumInlineAudioPlayerMetricsCopyWithImpl<StratumInlineAudioPlayerMetrics>(this as StratumInlineAudioPlayerMetrics, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StratumInlineAudioPlayerMetrics;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumInlineAudioPlayerMetrics&&(identical(other.height, _this.height) || other.height == _this.height)&&(identical(other.timelineHeight, _this.timelineHeight) || other.timelineHeight == _this.timelineHeight)&&(identical(other.timelineGap, _this.timelineGap) || other.timelineGap == _this.timelineGap)&&(identical(other.buttonSize, _this.buttonSize) || other.buttonSize == _this.buttonSize)&&(identical(other.trackSize, _this.trackSize) || other.trackSize == _this.trackSize)&&(identical(other.timeStyle, _this.timeStyle) || other.timeStyle == _this.timeStyle)&&(identical(other.width, _this.width) || other.width == _this.width)&&(identical(other.step, _this.step) || other.step == _this.step));
}


@override
int get hashCode {
  final _this = this as StratumInlineAudioPlayerMetrics;
  return Object.hash(runtimeType,_this.height,_this.timelineHeight,_this.timelineGap,_this.buttonSize,_this.trackSize,_this.timeStyle,_this.width,_this.step);
}

@override
String toString() {
  final _this = this as StratumInlineAudioPlayerMetrics;
  return 'StratumInlineAudioPlayerMetrics(height: ${_this.height}, timelineHeight: ${_this.timelineHeight}, timelineGap: ${_this.timelineGap}, buttonSize: ${_this.buttonSize}, trackSize: ${_this.trackSize}, timeStyle: ${_this.timeStyle}, width: ${_this.width}, step: ${_this.step})';
}


}

/// @nodoc
abstract mixin class $StratumInlineAudioPlayerMetricsCopyWith<$Res>  {
  factory $StratumInlineAudioPlayerMetricsCopyWith(StratumInlineAudioPlayerMetrics value, $Res Function(StratumInlineAudioPlayerMetrics) _then) = _$StratumInlineAudioPlayerMetricsCopyWithImpl;
@useResult
$Res call({
 double height, double timelineHeight, double timelineGap, WidgetSize buttonSize, WidgetSize trackSize, StratumTextStyle timeStyle, double width, WidgetSize step
});


$StratumTextStyleCopyWith<$Res> get timeStyle;

}
/// @nodoc
class _$StratumInlineAudioPlayerMetricsCopyWithImpl<$Res>
    implements $StratumInlineAudioPlayerMetricsCopyWith<$Res> {
  _$StratumInlineAudioPlayerMetricsCopyWithImpl(this._self, this._then);

  final StratumInlineAudioPlayerMetrics _self;
  final $Res Function(StratumInlineAudioPlayerMetrics) _then;

/// Create a copy of StratumInlineAudioPlayerMetrics
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? height = null,Object? timelineHeight = null,Object? timelineGap = null,Object? buttonSize = null,Object? trackSize = null,Object? timeStyle = null,Object? width = null,Object? step = null,}) {
  return _then(StratumInlineAudioPlayerMetrics(
height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as double,timelineHeight: null == timelineHeight ? _self.timelineHeight : timelineHeight // ignore: cast_nullable_to_non_nullable
as double,timelineGap: null == timelineGap ? _self.timelineGap : timelineGap // ignore: cast_nullable_to_non_nullable
as double,buttonSize: null == buttonSize ? _self.buttonSize : buttonSize // ignore: cast_nullable_to_non_nullable
as WidgetSize,trackSize: null == trackSize ? _self.trackSize : trackSize // ignore: cast_nullable_to_non_nullable
as WidgetSize,timeStyle: null == timeStyle ? _self.timeStyle : timeStyle // ignore: cast_nullable_to_non_nullable
as StratumTextStyle,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as double,step: null == step ? _self.step : step // ignore: cast_nullable_to_non_nullable
as WidgetSize,
  ));
}
/// Create a copy of StratumInlineAudioPlayerMetrics
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StratumTextStyleCopyWith<$Res> get timeStyle {
  
  return $StratumTextStyleCopyWith<$Res>(_self.timeStyle, (value) {
    return _then(_self.copyWith(timeStyle: value));
  });
}
}



/// @nodoc


class _StratumInlineAudioPlayerMetrics implements StratumInlineAudioPlayerMetrics {
  const _StratumInlineAudioPlayerMetrics({required this.height, required this.timelineHeight, required this.timelineGap, required this.buttonSize, required this.trackSize, required this.timeStyle, required this.width, required this.step});
  

/// The height of the player's box.
@override final  double height;
/// The least height of the row that holds the scrubber and the time.
@override final  double timelineHeight;
/// The space between the scrubber and the time.
@override final  double timelineGap;
/// The size of the play and volume icon buttons.
@override final  WidgetSize buttonSize;
/// The size of the bare track of the scrubber.
@override final  WidgetSize trackSize;
/// The style of the time, before its color.
@override final  StratumTextStyle timeStyle;
/// The width of the player under a parent that sets none.
@override final  double width;
/// The design step the other values belong to: small, medium, or large.
@override final  WidgetSize step;

/// Create a copy of StratumInlineAudioPlayerMetrics
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StratumInlineAudioPlayerMetricsCopyWith<_StratumInlineAudioPlayerMetrics> get copyWith => __$StratumInlineAudioPlayerMetricsCopyWithImpl<_StratumInlineAudioPlayerMetrics>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StratumInlineAudioPlayerMetrics&&(identical(other.height, height) || other.height == height)&&(identical(other.timelineHeight, timelineHeight) || other.timelineHeight == timelineHeight)&&(identical(other.timelineGap, timelineGap) || other.timelineGap == timelineGap)&&(identical(other.buttonSize, buttonSize) || other.buttonSize == buttonSize)&&(identical(other.trackSize, trackSize) || other.trackSize == trackSize)&&(identical(other.timeStyle, timeStyle) || other.timeStyle == timeStyle)&&(identical(other.width, width) || other.width == width)&&(identical(other.step, step) || other.step == step));
}


@override
int get hashCode {
    return Object.hash(runtimeType,height,timelineHeight,timelineGap,buttonSize,trackSize,timeStyle,width,step);
}

@override
String toString() {
    return 'StratumInlineAudioPlayerMetrics(height: $height, timelineHeight: $timelineHeight, timelineGap: $timelineGap, buttonSize: $buttonSize, trackSize: $trackSize, timeStyle: $timeStyle, width: $width, step: $step)';
}


}

/// @nodoc
abstract mixin class _$StratumInlineAudioPlayerMetricsCopyWith<$Res> implements $StratumInlineAudioPlayerMetricsCopyWith<$Res> {
  factory _$StratumInlineAudioPlayerMetricsCopyWith(_StratumInlineAudioPlayerMetrics value, $Res Function(_StratumInlineAudioPlayerMetrics) _then) = __$StratumInlineAudioPlayerMetricsCopyWithImpl;
@override @useResult
$Res call({
 double height, double timelineHeight, double timelineGap, WidgetSize buttonSize, WidgetSize trackSize, StratumTextStyle timeStyle, double width, WidgetSize step
});


@override $StratumTextStyleCopyWith<$Res> get timeStyle;

}
/// @nodoc
class __$StratumInlineAudioPlayerMetricsCopyWithImpl<$Res>
    implements _$StratumInlineAudioPlayerMetricsCopyWith<$Res> {
  __$StratumInlineAudioPlayerMetricsCopyWithImpl(this._self, this._then);

  final _StratumInlineAudioPlayerMetrics _self;
  final $Res Function(_StratumInlineAudioPlayerMetrics) _then;

/// Create a copy of StratumInlineAudioPlayerMetrics
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? height = null,Object? timelineHeight = null,Object? timelineGap = null,Object? buttonSize = null,Object? trackSize = null,Object? timeStyle = null,Object? width = null,Object? step = null,}) {
  return _then(_StratumInlineAudioPlayerMetrics(
height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as double,timelineHeight: null == timelineHeight ? _self.timelineHeight : timelineHeight // ignore: cast_nullable_to_non_nullable
as double,timelineGap: null == timelineGap ? _self.timelineGap : timelineGap // ignore: cast_nullable_to_non_nullable
as double,buttonSize: null == buttonSize ? _self.buttonSize : buttonSize // ignore: cast_nullable_to_non_nullable
as WidgetSize,trackSize: null == trackSize ? _self.trackSize : trackSize // ignore: cast_nullable_to_non_nullable
as WidgetSize,timeStyle: null == timeStyle ? _self.timeStyle : timeStyle // ignore: cast_nullable_to_non_nullable
as StratumTextStyle,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as double,step: null == step ? _self.step : step // ignore: cast_nullable_to_non_nullable
as WidgetSize,
  ));
}

/// Create a copy of StratumInlineAudioPlayerMetrics
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StratumTextStyleCopyWith<$Res> get timeStyle {
  
  return $StratumTextStyleCopyWith<$Res>(_self.timeStyle, (value) {
    return _then(_self.copyWith(timeStyle: value));
  });
}
}

// dart format on
