// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_rating_metrics.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumRatingMetrics {

/// The height of the box of each symbol: a star and a heart are square,
/// and a dot is three quarters as wide.
 double get side;/// The space between two symbols.
 double get symbolGap;/// The space between the symbols and the label.
 double get labelGap;/// The number text of the label, before its color.
 StratumTextStyle get labelStyle;/// The Figma step the other lengths belong to: small, medium, or large.
 WidgetSize get step;
/// Create a copy of StratumRatingMetrics
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumRatingMetricsCopyWith<StratumRatingMetrics> get copyWith => _$StratumRatingMetricsCopyWithImpl<StratumRatingMetrics>(this as StratumRatingMetrics, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StratumRatingMetrics;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumRatingMetrics&&(identical(other.side, _this.side) || other.side == _this.side)&&(identical(other.symbolGap, _this.symbolGap) || other.symbolGap == _this.symbolGap)&&(identical(other.labelGap, _this.labelGap) || other.labelGap == _this.labelGap)&&(identical(other.labelStyle, _this.labelStyle) || other.labelStyle == _this.labelStyle)&&(identical(other.step, _this.step) || other.step == _this.step));
}


@override
int get hashCode {
  final _this = this as StratumRatingMetrics;
  return Object.hash(runtimeType,_this.side,_this.symbolGap,_this.labelGap,_this.labelStyle,_this.step);
}

@override
String toString() {
  final _this = this as StratumRatingMetrics;
  return 'StratumRatingMetrics(side: ${_this.side}, symbolGap: ${_this.symbolGap}, labelGap: ${_this.labelGap}, labelStyle: ${_this.labelStyle}, step: ${_this.step})';
}


}

/// @nodoc
abstract mixin class $StratumRatingMetricsCopyWith<$Res>  {
  factory $StratumRatingMetricsCopyWith(StratumRatingMetrics value, $Res Function(StratumRatingMetrics) _then) = _$StratumRatingMetricsCopyWithImpl;
@useResult
$Res call({
 double side, double symbolGap, double labelGap, StratumTextStyle labelStyle, WidgetSize step
});


$StratumTextStyleCopyWith<$Res> get labelStyle;

}
/// @nodoc
class _$StratumRatingMetricsCopyWithImpl<$Res>
    implements $StratumRatingMetricsCopyWith<$Res> {
  _$StratumRatingMetricsCopyWithImpl(this._self, this._then);

  final StratumRatingMetrics _self;
  final $Res Function(StratumRatingMetrics) _then;

/// Create a copy of StratumRatingMetrics
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? side = null,Object? symbolGap = null,Object? labelGap = null,Object? labelStyle = null,Object? step = null,}) {
  return _then(StratumRatingMetrics(
side: null == side ? _self.side : side // ignore: cast_nullable_to_non_nullable
as double,symbolGap: null == symbolGap ? _self.symbolGap : symbolGap // ignore: cast_nullable_to_non_nullable
as double,labelGap: null == labelGap ? _self.labelGap : labelGap // ignore: cast_nullable_to_non_nullable
as double,labelStyle: null == labelStyle ? _self.labelStyle : labelStyle // ignore: cast_nullable_to_non_nullable
as StratumTextStyle,step: null == step ? _self.step : step // ignore: cast_nullable_to_non_nullable
as WidgetSize,
  ));
}
/// Create a copy of StratumRatingMetrics
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StratumTextStyleCopyWith<$Res> get labelStyle {
  
  return $StratumTextStyleCopyWith<$Res>(_self.labelStyle, (value) {
    return _then(_self.copyWith(labelStyle: value));
  });
}
}



/// @nodoc


class _StratumRatingMetrics extends StratumRatingMetrics {
  const _StratumRatingMetrics({required this.side, required this.symbolGap, required this.labelGap, required this.labelStyle, required this.step}): super._();
  

/// The height of the box of each symbol: a star and a heart are square,
/// and a dot is three quarters as wide.
@override final  double side;
/// The space between two symbols.
@override final  double symbolGap;
/// The space between the symbols and the label.
@override final  double labelGap;
/// The number text of the label, before its color.
@override final  StratumTextStyle labelStyle;
/// The Figma step the other lengths belong to: small, medium, or large.
@override final  WidgetSize step;

/// Create a copy of StratumRatingMetrics
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StratumRatingMetricsCopyWith<_StratumRatingMetrics> get copyWith => __$StratumRatingMetricsCopyWithImpl<_StratumRatingMetrics>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StratumRatingMetrics&&(identical(other.side, side) || other.side == side)&&(identical(other.symbolGap, symbolGap) || other.symbolGap == symbolGap)&&(identical(other.labelGap, labelGap) || other.labelGap == labelGap)&&(identical(other.labelStyle, labelStyle) || other.labelStyle == labelStyle)&&(identical(other.step, step) || other.step == step));
}


@override
int get hashCode {
    return Object.hash(runtimeType,side,symbolGap,labelGap,labelStyle,step);
}

@override
String toString() {
    return 'StratumRatingMetrics(side: $side, symbolGap: $symbolGap, labelGap: $labelGap, labelStyle: $labelStyle, step: $step)';
}


}

/// @nodoc
abstract mixin class _$StratumRatingMetricsCopyWith<$Res> implements $StratumRatingMetricsCopyWith<$Res> {
  factory _$StratumRatingMetricsCopyWith(_StratumRatingMetrics value, $Res Function(_StratumRatingMetrics) _then) = __$StratumRatingMetricsCopyWithImpl;
@override @useResult
$Res call({
 double side, double symbolGap, double labelGap, StratumTextStyle labelStyle, WidgetSize step
});


@override $StratumTextStyleCopyWith<$Res> get labelStyle;

}
/// @nodoc
class __$StratumRatingMetricsCopyWithImpl<$Res>
    implements _$StratumRatingMetricsCopyWith<$Res> {
  __$StratumRatingMetricsCopyWithImpl(this._self, this._then);

  final _StratumRatingMetrics _self;
  final $Res Function(_StratumRatingMetrics) _then;

/// Create a copy of StratumRatingMetrics
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? side = null,Object? symbolGap = null,Object? labelGap = null,Object? labelStyle = null,Object? step = null,}) {
  return _then(_StratumRatingMetrics(
side: null == side ? _self.side : side // ignore: cast_nullable_to_non_nullable
as double,symbolGap: null == symbolGap ? _self.symbolGap : symbolGap // ignore: cast_nullable_to_non_nullable
as double,labelGap: null == labelGap ? _self.labelGap : labelGap // ignore: cast_nullable_to_non_nullable
as double,labelStyle: null == labelStyle ? _self.labelStyle : labelStyle // ignore: cast_nullable_to_non_nullable
as StratumTextStyle,step: null == step ? _self.step : step // ignore: cast_nullable_to_non_nullable
as WidgetSize,
  ));
}

/// Create a copy of StratumRatingMetrics
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StratumTextStyleCopyWith<$Res> get labelStyle {
  
  return $StratumTextStyleCopyWith<$Res>(_self.labelStyle, (value) {
    return _then(_self.copyWith(labelStyle: value));
  });
}
}

// dart format on
