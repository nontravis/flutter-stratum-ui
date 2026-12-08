// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_link_text_metrics.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumLinkTextMetrics {

/// The named text size of the link's words.
 FontSize get textSize;/// The side of the outside-link icon in logical px.
 double get iconSize;
/// Create a copy of StratumLinkTextMetrics
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumLinkTextMetricsCopyWith<StratumLinkTextMetrics> get copyWith => _$StratumLinkTextMetricsCopyWithImpl<StratumLinkTextMetrics>(this as StratumLinkTextMetrics, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StratumLinkTextMetrics;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumLinkTextMetrics&&(identical(other.textSize, _this.textSize) || other.textSize == _this.textSize)&&(identical(other.iconSize, _this.iconSize) || other.iconSize == _this.iconSize));
}


@override
int get hashCode {
  final _this = this as StratumLinkTextMetrics;
  return Object.hash(runtimeType,_this.textSize,_this.iconSize);
}

@override
String toString() {
  final _this = this as StratumLinkTextMetrics;
  return 'StratumLinkTextMetrics(textSize: ${_this.textSize}, iconSize: ${_this.iconSize})';
}


}

/// @nodoc
abstract mixin class $StratumLinkTextMetricsCopyWith<$Res>  {
  factory $StratumLinkTextMetricsCopyWith(StratumLinkTextMetrics value, $Res Function(StratumLinkTextMetrics) _then) = _$StratumLinkTextMetricsCopyWithImpl;
@useResult
$Res call({
 FontSize textSize, double iconSize
});




}
/// @nodoc
class _$StratumLinkTextMetricsCopyWithImpl<$Res>
    implements $StratumLinkTextMetricsCopyWith<$Res> {
  _$StratumLinkTextMetricsCopyWithImpl(this._self, this._then);

  final StratumLinkTextMetrics _self;
  final $Res Function(StratumLinkTextMetrics) _then;

/// Create a copy of StratumLinkTextMetrics
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? textSize = null,Object? iconSize = null,}) {
  return _then(StratumLinkTextMetrics(
textSize: null == textSize ? _self.textSize : textSize // ignore: cast_nullable_to_non_nullable
as FontSize,iconSize: null == iconSize ? _self.iconSize : iconSize // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}



/// @nodoc


class _StratumLinkTextMetrics extends StratumLinkTextMetrics {
  const _StratumLinkTextMetrics({required this.textSize, required this.iconSize}): super._();
  

/// The named text size of the link's words.
@override final  FontSize textSize;
/// The side of the outside-link icon in logical px.
@override final  double iconSize;

/// Create a copy of StratumLinkTextMetrics
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StratumLinkTextMetricsCopyWith<_StratumLinkTextMetrics> get copyWith => __$StratumLinkTextMetricsCopyWithImpl<_StratumLinkTextMetrics>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StratumLinkTextMetrics&&(identical(other.textSize, textSize) || other.textSize == textSize)&&(identical(other.iconSize, iconSize) || other.iconSize == iconSize));
}


@override
int get hashCode {
    return Object.hash(runtimeType,textSize,iconSize);
}

@override
String toString() {
    return 'StratumLinkTextMetrics(textSize: $textSize, iconSize: $iconSize)';
}


}

/// @nodoc
abstract mixin class _$StratumLinkTextMetricsCopyWith<$Res> implements $StratumLinkTextMetricsCopyWith<$Res> {
  factory _$StratumLinkTextMetricsCopyWith(_StratumLinkTextMetrics value, $Res Function(_StratumLinkTextMetrics) _then) = __$StratumLinkTextMetricsCopyWithImpl;
@override @useResult
$Res call({
 FontSize textSize, double iconSize
});




}
/// @nodoc
class __$StratumLinkTextMetricsCopyWithImpl<$Res>
    implements _$StratumLinkTextMetricsCopyWith<$Res> {
  __$StratumLinkTextMetricsCopyWithImpl(this._self, this._then);

  final _StratumLinkTextMetrics _self;
  final $Res Function(_StratumLinkTextMetrics) _then;

/// Create a copy of StratumLinkTextMetrics
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? textSize = null,Object? iconSize = null,}) {
  return _then(_StratumLinkTextMetrics(
textSize: null == textSize ? _self.textSize : textSize // ignore: cast_nullable_to_non_nullable
as FontSize,iconSize: null == iconSize ? _self.iconSize : iconSize // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
