// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_text_area_metrics.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumTextAreaMetrics {

/// The width of the whole field when the app sets none.
 double get width;/// The least height of the input box, which a resize never goes below.
 double get minHeight;/// The space between the box edge and the text, above and below.
 double get verticalPadding;/// The space between the box edge and the text, at the start and end.
 double get horizontalPadding;/// The side of the resize corner's painted glyph.
 double get cornerGlyphSize;/// The space between the box's corner and the resize corner's glyph.
 double get cornerInset;/// The side of the resize corner's hit box, which holds the glyph.
 double get cornerHitSize;
/// Create a copy of StratumTextAreaMetrics
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumTextAreaMetricsCopyWith<StratumTextAreaMetrics> get copyWith => _$StratumTextAreaMetricsCopyWithImpl<StratumTextAreaMetrics>(this as StratumTextAreaMetrics, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StratumTextAreaMetrics;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumTextAreaMetrics&&(identical(other.width, _this.width) || other.width == _this.width)&&(identical(other.minHeight, _this.minHeight) || other.minHeight == _this.minHeight)&&(identical(other.verticalPadding, _this.verticalPadding) || other.verticalPadding == _this.verticalPadding)&&(identical(other.horizontalPadding, _this.horizontalPadding) || other.horizontalPadding == _this.horizontalPadding)&&(identical(other.cornerGlyphSize, _this.cornerGlyphSize) || other.cornerGlyphSize == _this.cornerGlyphSize)&&(identical(other.cornerInset, _this.cornerInset) || other.cornerInset == _this.cornerInset)&&(identical(other.cornerHitSize, _this.cornerHitSize) || other.cornerHitSize == _this.cornerHitSize));
}


@override
int get hashCode {
  final _this = this as StratumTextAreaMetrics;
  return Object.hash(runtimeType,_this.width,_this.minHeight,_this.verticalPadding,_this.horizontalPadding,_this.cornerGlyphSize,_this.cornerInset,_this.cornerHitSize);
}

@override
String toString() {
  final _this = this as StratumTextAreaMetrics;
  return 'StratumTextAreaMetrics(width: ${_this.width}, minHeight: ${_this.minHeight}, verticalPadding: ${_this.verticalPadding}, horizontalPadding: ${_this.horizontalPadding}, cornerGlyphSize: ${_this.cornerGlyphSize}, cornerInset: ${_this.cornerInset}, cornerHitSize: ${_this.cornerHitSize})';
}


}

/// @nodoc
abstract mixin class $StratumTextAreaMetricsCopyWith<$Res>  {
  factory $StratumTextAreaMetricsCopyWith(StratumTextAreaMetrics value, $Res Function(StratumTextAreaMetrics) _then) = _$StratumTextAreaMetricsCopyWithImpl;
@useResult
$Res call({
 double width, double minHeight, double verticalPadding, double horizontalPadding, double cornerGlyphSize, double cornerInset, double cornerHitSize
});




}
/// @nodoc
class _$StratumTextAreaMetricsCopyWithImpl<$Res>
    implements $StratumTextAreaMetricsCopyWith<$Res> {
  _$StratumTextAreaMetricsCopyWithImpl(this._self, this._then);

  final StratumTextAreaMetrics _self;
  final $Res Function(StratumTextAreaMetrics) _then;

/// Create a copy of StratumTextAreaMetrics
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? width = null,Object? minHeight = null,Object? verticalPadding = null,Object? horizontalPadding = null,Object? cornerGlyphSize = null,Object? cornerInset = null,Object? cornerHitSize = null,}) {
  return _then(StratumTextAreaMetrics(
width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as double,minHeight: null == minHeight ? _self.minHeight : minHeight // ignore: cast_nullable_to_non_nullable
as double,verticalPadding: null == verticalPadding ? _self.verticalPadding : verticalPadding // ignore: cast_nullable_to_non_nullable
as double,horizontalPadding: null == horizontalPadding ? _self.horizontalPadding : horizontalPadding // ignore: cast_nullable_to_non_nullable
as double,cornerGlyphSize: null == cornerGlyphSize ? _self.cornerGlyphSize : cornerGlyphSize // ignore: cast_nullable_to_non_nullable
as double,cornerInset: null == cornerInset ? _self.cornerInset : cornerInset // ignore: cast_nullable_to_non_nullable
as double,cornerHitSize: null == cornerHitSize ? _self.cornerHitSize : cornerHitSize // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}



/// @nodoc


class _StratumTextAreaMetrics extends StratumTextAreaMetrics {
  const _StratumTextAreaMetrics({this.width = 280.0, this.minHeight = 96.0, this.verticalPadding = 8.0, this.horizontalPadding = 12.0, this.cornerGlyphSize = 8.0, this.cornerInset = 4.0, this.cornerHitSize = 24.0}): super._();
  

/// The width of the whole field when the app sets none.
@override@JsonKey() final  double width;
/// The least height of the input box, which a resize never goes below.
@override@JsonKey() final  double minHeight;
/// The space between the box edge and the text, above and below.
@override@JsonKey() final  double verticalPadding;
/// The space between the box edge and the text, at the start and end.
@override@JsonKey() final  double horizontalPadding;
/// The side of the resize corner's painted glyph.
@override@JsonKey() final  double cornerGlyphSize;
/// The space between the box's corner and the resize corner's glyph.
@override@JsonKey() final  double cornerInset;
/// The side of the resize corner's hit box, which holds the glyph.
@override@JsonKey() final  double cornerHitSize;

/// Create a copy of StratumTextAreaMetrics
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StratumTextAreaMetricsCopyWith<_StratumTextAreaMetrics> get copyWith => __$StratumTextAreaMetricsCopyWithImpl<_StratumTextAreaMetrics>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StratumTextAreaMetrics&&(identical(other.width, width) || other.width == width)&&(identical(other.minHeight, minHeight) || other.minHeight == minHeight)&&(identical(other.verticalPadding, verticalPadding) || other.verticalPadding == verticalPadding)&&(identical(other.horizontalPadding, horizontalPadding) || other.horizontalPadding == horizontalPadding)&&(identical(other.cornerGlyphSize, cornerGlyphSize) || other.cornerGlyphSize == cornerGlyphSize)&&(identical(other.cornerInset, cornerInset) || other.cornerInset == cornerInset)&&(identical(other.cornerHitSize, cornerHitSize) || other.cornerHitSize == cornerHitSize));
}


@override
int get hashCode {
    return Object.hash(runtimeType,width,minHeight,verticalPadding,horizontalPadding,cornerGlyphSize,cornerInset,cornerHitSize);
}

@override
String toString() {
    return 'StratumTextAreaMetrics(width: $width, minHeight: $minHeight, verticalPadding: $verticalPadding, horizontalPadding: $horizontalPadding, cornerGlyphSize: $cornerGlyphSize, cornerInset: $cornerInset, cornerHitSize: $cornerHitSize)';
}


}

/// @nodoc
abstract mixin class _$StratumTextAreaMetricsCopyWith<$Res> implements $StratumTextAreaMetricsCopyWith<$Res> {
  factory _$StratumTextAreaMetricsCopyWith(_StratumTextAreaMetrics value, $Res Function(_StratumTextAreaMetrics) _then) = __$StratumTextAreaMetricsCopyWithImpl;
@override @useResult
$Res call({
 double width, double minHeight, double verticalPadding, double horizontalPadding, double cornerGlyphSize, double cornerInset, double cornerHitSize
});




}
/// @nodoc
class __$StratumTextAreaMetricsCopyWithImpl<$Res>
    implements _$StratumTextAreaMetricsCopyWith<$Res> {
  __$StratumTextAreaMetricsCopyWithImpl(this._self, this._then);

  final _StratumTextAreaMetrics _self;
  final $Res Function(_StratumTextAreaMetrics) _then;

/// Create a copy of StratumTextAreaMetrics
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? width = null,Object? minHeight = null,Object? verticalPadding = null,Object? horizontalPadding = null,Object? cornerGlyphSize = null,Object? cornerInset = null,Object? cornerHitSize = null,}) {
  return _then(_StratumTextAreaMetrics(
width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as double,minHeight: null == minHeight ? _self.minHeight : minHeight // ignore: cast_nullable_to_non_nullable
as double,verticalPadding: null == verticalPadding ? _self.verticalPadding : verticalPadding // ignore: cast_nullable_to_non_nullable
as double,horizontalPadding: null == horizontalPadding ? _self.horizontalPadding : horizontalPadding // ignore: cast_nullable_to_non_nullable
as double,cornerGlyphSize: null == cornerGlyphSize ? _self.cornerGlyphSize : cornerGlyphSize // ignore: cast_nullable_to_non_nullable
as double,cornerInset: null == cornerInset ? _self.cornerInset : cornerInset // ignore: cast_nullable_to_non_nullable
as double,cornerHitSize: null == cornerHitSize ? _self.cornerHitSize : cornerHitSize // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
