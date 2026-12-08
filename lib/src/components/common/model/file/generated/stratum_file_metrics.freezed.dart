// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_file_metrics.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumFileMetrics {

/// The tile's narrowest width at the large step; at the small step, the
/// kind glyph's width.
 double get markWidth;/// The tile's height at the large step; at the small step, the kind
/// glyph's height. The glyph draws at the shorter of the two.
 double get markHeight;/// Whether the mark is the kind's glyph alone, with no tile, and the name
/// takes the small text.
 bool get isGlyphOnly;
/// Create a copy of StratumFileMetrics
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumFileMetricsCopyWith<StratumFileMetrics> get copyWith => _$StratumFileMetricsCopyWithImpl<StratumFileMetrics>(this as StratumFileMetrics, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StratumFileMetrics;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumFileMetrics&&(identical(other.markWidth, _this.markWidth) || other.markWidth == _this.markWidth)&&(identical(other.markHeight, _this.markHeight) || other.markHeight == _this.markHeight)&&(identical(other.isGlyphOnly, _this.isGlyphOnly) || other.isGlyphOnly == _this.isGlyphOnly));
}


@override
int get hashCode {
  final _this = this as StratumFileMetrics;
  return Object.hash(runtimeType,_this.markWidth,_this.markHeight,_this.isGlyphOnly);
}

@override
String toString() {
  final _this = this as StratumFileMetrics;
  return 'StratumFileMetrics(markWidth: ${_this.markWidth}, markHeight: ${_this.markHeight}, isGlyphOnly: ${_this.isGlyphOnly})';
}


}

/// @nodoc
abstract mixin class $StratumFileMetricsCopyWith<$Res>  {
  factory $StratumFileMetricsCopyWith(StratumFileMetrics value, $Res Function(StratumFileMetrics) _then) = _$StratumFileMetricsCopyWithImpl;
@useResult
$Res call({
 double markWidth, double markHeight, bool isGlyphOnly
});




}
/// @nodoc
class _$StratumFileMetricsCopyWithImpl<$Res>
    implements $StratumFileMetricsCopyWith<$Res> {
  _$StratumFileMetricsCopyWithImpl(this._self, this._then);

  final StratumFileMetrics _self;
  final $Res Function(StratumFileMetrics) _then;

/// Create a copy of StratumFileMetrics
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? markWidth = null,Object? markHeight = null,Object? isGlyphOnly = null,}) {
  return _then(StratumFileMetrics(
markWidth: null == markWidth ? _self.markWidth : markWidth // ignore: cast_nullable_to_non_nullable
as double,markHeight: null == markHeight ? _self.markHeight : markHeight // ignore: cast_nullable_to_non_nullable
as double,isGlyphOnly: null == isGlyphOnly ? _self.isGlyphOnly : isGlyphOnly // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}



/// @nodoc


class _StratumFileMetrics extends StratumFileMetrics {
  const _StratumFileMetrics({required this.markWidth, required this.markHeight, required this.isGlyphOnly}): super._();
  

/// The tile's narrowest width at the large step; at the small step, the
/// kind glyph's width.
@override final  double markWidth;
/// The tile's height at the large step; at the small step, the kind
/// glyph's height. The glyph draws at the shorter of the two.
@override final  double markHeight;
/// Whether the mark is the kind's glyph alone, with no tile, and the name
/// takes the small text.
@override final  bool isGlyphOnly;

/// Create a copy of StratumFileMetrics
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StratumFileMetricsCopyWith<_StratumFileMetrics> get copyWith => __$StratumFileMetricsCopyWithImpl<_StratumFileMetrics>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StratumFileMetrics&&(identical(other.markWidth, markWidth) || other.markWidth == markWidth)&&(identical(other.markHeight, markHeight) || other.markHeight == markHeight)&&(identical(other.isGlyphOnly, isGlyphOnly) || other.isGlyphOnly == isGlyphOnly));
}


@override
int get hashCode {
    return Object.hash(runtimeType,markWidth,markHeight,isGlyphOnly);
}

@override
String toString() {
    return 'StratumFileMetrics(markWidth: $markWidth, markHeight: $markHeight, isGlyphOnly: $isGlyphOnly)';
}


}

/// @nodoc
abstract mixin class _$StratumFileMetricsCopyWith<$Res> implements $StratumFileMetricsCopyWith<$Res> {
  factory _$StratumFileMetricsCopyWith(_StratumFileMetrics value, $Res Function(_StratumFileMetrics) _then) = __$StratumFileMetricsCopyWithImpl;
@override @useResult
$Res call({
 double markWidth, double markHeight, bool isGlyphOnly
});




}
/// @nodoc
class __$StratumFileMetricsCopyWithImpl<$Res>
    implements _$StratumFileMetricsCopyWith<$Res> {
  __$StratumFileMetricsCopyWithImpl(this._self, this._then);

  final _StratumFileMetrics _self;
  final $Res Function(_StratumFileMetrics) _then;

/// Create a copy of StratumFileMetrics
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? markWidth = null,Object? markHeight = null,Object? isGlyphOnly = null,}) {
  return _then(_StratumFileMetrics(
markWidth: null == markWidth ? _self.markWidth : markWidth // ignore: cast_nullable_to_non_nullable
as double,markHeight: null == markHeight ? _self.markHeight : markHeight // ignore: cast_nullable_to_non_nullable
as double,isGlyphOnly: null == isGlyphOnly ? _self.isGlyphOnly : isGlyphOnly // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
