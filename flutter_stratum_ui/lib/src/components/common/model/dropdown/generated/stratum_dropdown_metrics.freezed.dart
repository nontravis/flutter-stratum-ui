// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_dropdown_metrics.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumDropdownMetrics {

/// The least height of the box; large text grows it.
 double get height;/// The picked label's and the placeholder's text style, before its color.
 StratumTextStyle get textStyle;/// The space between the box edge and its content, at the start.
 double get horizontalPadding;/// The space between the end of the value and the part after it.
 double get itemGap;/// The space between the caret and the box's end edge.
 double get endPadding;/// The space between the clear button and the caret.
 double get clearInset;/// The side of an icon dropdown's glyph, and the content-height floor of a
/// text input's dropdown item; a lead takes its side from its icon step.
 double get iconSize;/// The space between the leading icon and the text.
 double get iconEndPadding;/// The space at the box's start, before the lead;
/// with no lead, the value starts after it plus the lead's end gap.
 double get leadingSpacer;/// The required mark's text style, before its color.
 StratumTextStyle get requiredMarkStyle;/// The space between the required mark and the caret.
 double get requiredMarkEndPadding;/// The side of the spinner shown while the field loads.
 double get spinnerSize;/// The space between the spinner and the caret.
 double get spinnerEndPadding;/// The side of the clear button's drawn square.
 double get clearSide;/// The side of the clear button's glyph.
 double get clearGlyphSize;/// The space between the shortcut hint and the caret.
 double get shortcutEndPadding;
/// Create a copy of StratumDropdownMetrics
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumDropdownMetricsCopyWith<StratumDropdownMetrics> get copyWith => _$StratumDropdownMetricsCopyWithImpl<StratumDropdownMetrics>(this as StratumDropdownMetrics, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StratumDropdownMetrics;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumDropdownMetrics&&(identical(other.height, _this.height) || other.height == _this.height)&&(identical(other.textStyle, _this.textStyle) || other.textStyle == _this.textStyle)&&(identical(other.horizontalPadding, _this.horizontalPadding) || other.horizontalPadding == _this.horizontalPadding)&&(identical(other.itemGap, _this.itemGap) || other.itemGap == _this.itemGap)&&(identical(other.endPadding, _this.endPadding) || other.endPadding == _this.endPadding)&&(identical(other.clearInset, _this.clearInset) || other.clearInset == _this.clearInset)&&(identical(other.iconSize, _this.iconSize) || other.iconSize == _this.iconSize)&&(identical(other.iconEndPadding, _this.iconEndPadding) || other.iconEndPadding == _this.iconEndPadding)&&(identical(other.leadingSpacer, _this.leadingSpacer) || other.leadingSpacer == _this.leadingSpacer)&&(identical(other.requiredMarkStyle, _this.requiredMarkStyle) || other.requiredMarkStyle == _this.requiredMarkStyle)&&(identical(other.requiredMarkEndPadding, _this.requiredMarkEndPadding) || other.requiredMarkEndPadding == _this.requiredMarkEndPadding)&&(identical(other.spinnerSize, _this.spinnerSize) || other.spinnerSize == _this.spinnerSize)&&(identical(other.spinnerEndPadding, _this.spinnerEndPadding) || other.spinnerEndPadding == _this.spinnerEndPadding)&&(identical(other.clearSide, _this.clearSide) || other.clearSide == _this.clearSide)&&(identical(other.clearGlyphSize, _this.clearGlyphSize) || other.clearGlyphSize == _this.clearGlyphSize)&&(identical(other.shortcutEndPadding, _this.shortcutEndPadding) || other.shortcutEndPadding == _this.shortcutEndPadding));
}


@override
int get hashCode {
  final _this = this as StratumDropdownMetrics;
  return Object.hash(runtimeType,_this.height,_this.textStyle,_this.horizontalPadding,_this.itemGap,_this.endPadding,_this.clearInset,_this.iconSize,_this.iconEndPadding,_this.leadingSpacer,_this.requiredMarkStyle,_this.requiredMarkEndPadding,_this.spinnerSize,_this.spinnerEndPadding,_this.clearSide,_this.clearGlyphSize,_this.shortcutEndPadding);
}

@override
String toString() {
  final _this = this as StratumDropdownMetrics;
  return 'StratumDropdownMetrics(height: ${_this.height}, textStyle: ${_this.textStyle}, horizontalPadding: ${_this.horizontalPadding}, itemGap: ${_this.itemGap}, endPadding: ${_this.endPadding}, clearInset: ${_this.clearInset}, iconSize: ${_this.iconSize}, iconEndPadding: ${_this.iconEndPadding}, leadingSpacer: ${_this.leadingSpacer}, requiredMarkStyle: ${_this.requiredMarkStyle}, requiredMarkEndPadding: ${_this.requiredMarkEndPadding}, spinnerSize: ${_this.spinnerSize}, spinnerEndPadding: ${_this.spinnerEndPadding}, clearSide: ${_this.clearSide}, clearGlyphSize: ${_this.clearGlyphSize}, shortcutEndPadding: ${_this.shortcutEndPadding})';
}


}

/// @nodoc
abstract mixin class $StratumDropdownMetricsCopyWith<$Res>  {
  factory $StratumDropdownMetricsCopyWith(StratumDropdownMetrics value, $Res Function(StratumDropdownMetrics) _then) = _$StratumDropdownMetricsCopyWithImpl;
@useResult
$Res call({
 double height, StratumTextStyle textStyle, double horizontalPadding, double itemGap, double endPadding, double clearInset, double iconSize, double iconEndPadding, double leadingSpacer, StratumTextStyle requiredMarkStyle, double requiredMarkEndPadding, double spinnerSize, double spinnerEndPadding, double clearSide, double clearGlyphSize, double shortcutEndPadding
});


$StratumTextStyleCopyWith<$Res> get textStyle;$StratumTextStyleCopyWith<$Res> get requiredMarkStyle;

}
/// @nodoc
class _$StratumDropdownMetricsCopyWithImpl<$Res>
    implements $StratumDropdownMetricsCopyWith<$Res> {
  _$StratumDropdownMetricsCopyWithImpl(this._self, this._then);

  final StratumDropdownMetrics _self;
  final $Res Function(StratumDropdownMetrics) _then;

/// Create a copy of StratumDropdownMetrics
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? height = null,Object? textStyle = null,Object? horizontalPadding = null,Object? itemGap = null,Object? endPadding = null,Object? clearInset = null,Object? iconSize = null,Object? iconEndPadding = null,Object? leadingSpacer = null,Object? requiredMarkStyle = null,Object? requiredMarkEndPadding = null,Object? spinnerSize = null,Object? spinnerEndPadding = null,Object? clearSide = null,Object? clearGlyphSize = null,Object? shortcutEndPadding = null,}) {
  return _then(StratumDropdownMetrics(
height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as double,textStyle: null == textStyle ? _self.textStyle : textStyle // ignore: cast_nullable_to_non_nullable
as StratumTextStyle,horizontalPadding: null == horizontalPadding ? _self.horizontalPadding : horizontalPadding // ignore: cast_nullable_to_non_nullable
as double,itemGap: null == itemGap ? _self.itemGap : itemGap // ignore: cast_nullable_to_non_nullable
as double,endPadding: null == endPadding ? _self.endPadding : endPadding // ignore: cast_nullable_to_non_nullable
as double,clearInset: null == clearInset ? _self.clearInset : clearInset // ignore: cast_nullable_to_non_nullable
as double,iconSize: null == iconSize ? _self.iconSize : iconSize // ignore: cast_nullable_to_non_nullable
as double,iconEndPadding: null == iconEndPadding ? _self.iconEndPadding : iconEndPadding // ignore: cast_nullable_to_non_nullable
as double,leadingSpacer: null == leadingSpacer ? _self.leadingSpacer : leadingSpacer // ignore: cast_nullable_to_non_nullable
as double,requiredMarkStyle: null == requiredMarkStyle ? _self.requiredMarkStyle : requiredMarkStyle // ignore: cast_nullable_to_non_nullable
as StratumTextStyle,requiredMarkEndPadding: null == requiredMarkEndPadding ? _self.requiredMarkEndPadding : requiredMarkEndPadding // ignore: cast_nullable_to_non_nullable
as double,spinnerSize: null == spinnerSize ? _self.spinnerSize : spinnerSize // ignore: cast_nullable_to_non_nullable
as double,spinnerEndPadding: null == spinnerEndPadding ? _self.spinnerEndPadding : spinnerEndPadding // ignore: cast_nullable_to_non_nullable
as double,clearSide: null == clearSide ? _self.clearSide : clearSide // ignore: cast_nullable_to_non_nullable
as double,clearGlyphSize: null == clearGlyphSize ? _self.clearGlyphSize : clearGlyphSize // ignore: cast_nullable_to_non_nullable
as double,shortcutEndPadding: null == shortcutEndPadding ? _self.shortcutEndPadding : shortcutEndPadding // ignore: cast_nullable_to_non_nullable
as double,
  ));
}
/// Create a copy of StratumDropdownMetrics
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StratumTextStyleCopyWith<$Res> get textStyle {
  
  return $StratumTextStyleCopyWith<$Res>(_self.textStyle, (value) {
    return _then(_self.copyWith(textStyle: value));
  });
}/// Create a copy of StratumDropdownMetrics
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StratumTextStyleCopyWith<$Res> get requiredMarkStyle {
  
  return $StratumTextStyleCopyWith<$Res>(_self.requiredMarkStyle, (value) {
    return _then(_self.copyWith(requiredMarkStyle: value));
  });
}
}



/// @nodoc


class _StratumDropdownMetrics extends StratumDropdownMetrics {
  const _StratumDropdownMetrics({required this.height, required this.textStyle, required this.horizontalPadding, required this.itemGap, required this.endPadding, required this.clearInset, required this.iconSize, required this.iconEndPadding, required this.leadingSpacer, required this.requiredMarkStyle, required this.requiredMarkEndPadding, required this.spinnerSize, required this.spinnerEndPadding, required this.clearSide, required this.clearGlyphSize, required this.shortcutEndPadding}): super._();
  

/// The least height of the box; large text grows it.
@override final  double height;
/// The picked label's and the placeholder's text style, before its color.
@override final  StratumTextStyle textStyle;
/// The space between the box edge and its content, at the start.
@override final  double horizontalPadding;
/// The space between the end of the value and the part after it.
@override final  double itemGap;
/// The space between the caret and the box's end edge.
@override final  double endPadding;
/// The space between the clear button and the caret.
@override final  double clearInset;
/// The side of an icon dropdown's glyph, and the content-height floor of a
/// text input's dropdown item; a lead takes its side from its icon step.
@override final  double iconSize;
/// The space between the leading icon and the text.
@override final  double iconEndPadding;
/// The space at the box's start, before the lead;
/// with no lead, the value starts after it plus the lead's end gap.
@override final  double leadingSpacer;
/// The required mark's text style, before its color.
@override final  StratumTextStyle requiredMarkStyle;
/// The space between the required mark and the caret.
@override final  double requiredMarkEndPadding;
/// The side of the spinner shown while the field loads.
@override final  double spinnerSize;
/// The space between the spinner and the caret.
@override final  double spinnerEndPadding;
/// The side of the clear button's drawn square.
@override final  double clearSide;
/// The side of the clear button's glyph.
@override final  double clearGlyphSize;
/// The space between the shortcut hint and the caret.
@override final  double shortcutEndPadding;

/// Create a copy of StratumDropdownMetrics
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StratumDropdownMetricsCopyWith<_StratumDropdownMetrics> get copyWith => __$StratumDropdownMetricsCopyWithImpl<_StratumDropdownMetrics>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StratumDropdownMetrics&&(identical(other.height, height) || other.height == height)&&(identical(other.textStyle, textStyle) || other.textStyle == textStyle)&&(identical(other.horizontalPadding, horizontalPadding) || other.horizontalPadding == horizontalPadding)&&(identical(other.itemGap, itemGap) || other.itemGap == itemGap)&&(identical(other.endPadding, endPadding) || other.endPadding == endPadding)&&(identical(other.clearInset, clearInset) || other.clearInset == clearInset)&&(identical(other.iconSize, iconSize) || other.iconSize == iconSize)&&(identical(other.iconEndPadding, iconEndPadding) || other.iconEndPadding == iconEndPadding)&&(identical(other.leadingSpacer, leadingSpacer) || other.leadingSpacer == leadingSpacer)&&(identical(other.requiredMarkStyle, requiredMarkStyle) || other.requiredMarkStyle == requiredMarkStyle)&&(identical(other.requiredMarkEndPadding, requiredMarkEndPadding) || other.requiredMarkEndPadding == requiredMarkEndPadding)&&(identical(other.spinnerSize, spinnerSize) || other.spinnerSize == spinnerSize)&&(identical(other.spinnerEndPadding, spinnerEndPadding) || other.spinnerEndPadding == spinnerEndPadding)&&(identical(other.clearSide, clearSide) || other.clearSide == clearSide)&&(identical(other.clearGlyphSize, clearGlyphSize) || other.clearGlyphSize == clearGlyphSize)&&(identical(other.shortcutEndPadding, shortcutEndPadding) || other.shortcutEndPadding == shortcutEndPadding));
}


@override
int get hashCode {
    return Object.hash(runtimeType,height,textStyle,horizontalPadding,itemGap,endPadding,clearInset,iconSize,iconEndPadding,leadingSpacer,requiredMarkStyle,requiredMarkEndPadding,spinnerSize,spinnerEndPadding,clearSide,clearGlyphSize,shortcutEndPadding);
}

@override
String toString() {
    return 'StratumDropdownMetrics(height: $height, textStyle: $textStyle, horizontalPadding: $horizontalPadding, itemGap: $itemGap, endPadding: $endPadding, clearInset: $clearInset, iconSize: $iconSize, iconEndPadding: $iconEndPadding, leadingSpacer: $leadingSpacer, requiredMarkStyle: $requiredMarkStyle, requiredMarkEndPadding: $requiredMarkEndPadding, spinnerSize: $spinnerSize, spinnerEndPadding: $spinnerEndPadding, clearSide: $clearSide, clearGlyphSize: $clearGlyphSize, shortcutEndPadding: $shortcutEndPadding)';
}


}

/// @nodoc
abstract mixin class _$StratumDropdownMetricsCopyWith<$Res> implements $StratumDropdownMetricsCopyWith<$Res> {
  factory _$StratumDropdownMetricsCopyWith(_StratumDropdownMetrics value, $Res Function(_StratumDropdownMetrics) _then) = __$StratumDropdownMetricsCopyWithImpl;
@override @useResult
$Res call({
 double height, StratumTextStyle textStyle, double horizontalPadding, double itemGap, double endPadding, double clearInset, double iconSize, double iconEndPadding, double leadingSpacer, StratumTextStyle requiredMarkStyle, double requiredMarkEndPadding, double spinnerSize, double spinnerEndPadding, double clearSide, double clearGlyphSize, double shortcutEndPadding
});


@override $StratumTextStyleCopyWith<$Res> get textStyle;@override $StratumTextStyleCopyWith<$Res> get requiredMarkStyle;

}
/// @nodoc
class __$StratumDropdownMetricsCopyWithImpl<$Res>
    implements _$StratumDropdownMetricsCopyWith<$Res> {
  __$StratumDropdownMetricsCopyWithImpl(this._self, this._then);

  final _StratumDropdownMetrics _self;
  final $Res Function(_StratumDropdownMetrics) _then;

/// Create a copy of StratumDropdownMetrics
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? height = null,Object? textStyle = null,Object? horizontalPadding = null,Object? itemGap = null,Object? endPadding = null,Object? clearInset = null,Object? iconSize = null,Object? iconEndPadding = null,Object? leadingSpacer = null,Object? requiredMarkStyle = null,Object? requiredMarkEndPadding = null,Object? spinnerSize = null,Object? spinnerEndPadding = null,Object? clearSide = null,Object? clearGlyphSize = null,Object? shortcutEndPadding = null,}) {
  return _then(_StratumDropdownMetrics(
height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as double,textStyle: null == textStyle ? _self.textStyle : textStyle // ignore: cast_nullable_to_non_nullable
as StratumTextStyle,horizontalPadding: null == horizontalPadding ? _self.horizontalPadding : horizontalPadding // ignore: cast_nullable_to_non_nullable
as double,itemGap: null == itemGap ? _self.itemGap : itemGap // ignore: cast_nullable_to_non_nullable
as double,endPadding: null == endPadding ? _self.endPadding : endPadding // ignore: cast_nullable_to_non_nullable
as double,clearInset: null == clearInset ? _self.clearInset : clearInset // ignore: cast_nullable_to_non_nullable
as double,iconSize: null == iconSize ? _self.iconSize : iconSize // ignore: cast_nullable_to_non_nullable
as double,iconEndPadding: null == iconEndPadding ? _self.iconEndPadding : iconEndPadding // ignore: cast_nullable_to_non_nullable
as double,leadingSpacer: null == leadingSpacer ? _self.leadingSpacer : leadingSpacer // ignore: cast_nullable_to_non_nullable
as double,requiredMarkStyle: null == requiredMarkStyle ? _self.requiredMarkStyle : requiredMarkStyle // ignore: cast_nullable_to_non_nullable
as StratumTextStyle,requiredMarkEndPadding: null == requiredMarkEndPadding ? _self.requiredMarkEndPadding : requiredMarkEndPadding // ignore: cast_nullable_to_non_nullable
as double,spinnerSize: null == spinnerSize ? _self.spinnerSize : spinnerSize // ignore: cast_nullable_to_non_nullable
as double,spinnerEndPadding: null == spinnerEndPadding ? _self.spinnerEndPadding : spinnerEndPadding // ignore: cast_nullable_to_non_nullable
as double,clearSide: null == clearSide ? _self.clearSide : clearSide // ignore: cast_nullable_to_non_nullable
as double,clearGlyphSize: null == clearGlyphSize ? _self.clearGlyphSize : clearGlyphSize // ignore: cast_nullable_to_non_nullable
as double,shortcutEndPadding: null == shortcutEndPadding ? _self.shortcutEndPadding : shortcutEndPadding // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

/// Create a copy of StratumDropdownMetrics
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StratumTextStyleCopyWith<$Res> get textStyle {
  
  return $StratumTextStyleCopyWith<$Res>(_self.textStyle, (value) {
    return _then(_self.copyWith(textStyle: value));
  });
}/// Create a copy of StratumDropdownMetrics
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StratumTextStyleCopyWith<$Res> get requiredMarkStyle {
  
  return $StratumTextStyleCopyWith<$Res>(_self.requiredMarkStyle, (value) {
    return _then(_self.copyWith(requiredMarkStyle: value));
  });
}
}

// dart format on
