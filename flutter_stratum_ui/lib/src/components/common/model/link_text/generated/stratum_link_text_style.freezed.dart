// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_link_text_style.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumLinkTextStyle {

/// The color of the text, the underline, and the icon in every state.
 Color? get color;/// The color of the underline in every state, drawn as given; null keeps
/// the underline of [color] at the theme's idle, hover, and press
/// strengths, whole on a `MediaPlate`.
 Color? get underlineColor;
/// Create a copy of StratumLinkTextStyle
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumLinkTextStyleCopyWith<StratumLinkTextStyle> get copyWith => _$StratumLinkTextStyleCopyWithImpl<StratumLinkTextStyle>(this as StratumLinkTextStyle, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StratumLinkTextStyle;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumLinkTextStyle&&(identical(other.color, _this.color) || other.color == _this.color)&&(identical(other.underlineColor, _this.underlineColor) || other.underlineColor == _this.underlineColor));
}


@override
int get hashCode {
  final _this = this as StratumLinkTextStyle;
  return Object.hash(runtimeType,_this.color,_this.underlineColor);
}

@override
String toString() {
  final _this = this as StratumLinkTextStyle;
  return 'StratumLinkTextStyle(color: ${_this.color}, underlineColor: ${_this.underlineColor})';
}


}

/// @nodoc
abstract mixin class $StratumLinkTextStyleCopyWith<$Res>  {
  factory $StratumLinkTextStyleCopyWith(StratumLinkTextStyle value, $Res Function(StratumLinkTextStyle) _then) = _$StratumLinkTextStyleCopyWithImpl;
@useResult
$Res call({
 Color? color, Color? underlineColor
});




}
/// @nodoc
class _$StratumLinkTextStyleCopyWithImpl<$Res>
    implements $StratumLinkTextStyleCopyWith<$Res> {
  _$StratumLinkTextStyleCopyWithImpl(this._self, this._then);

  final StratumLinkTextStyle _self;
  final $Res Function(StratumLinkTextStyle) _then;

/// Create a copy of StratumLinkTextStyle
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? color = freezed,Object? underlineColor = freezed,}) {
  return _then(StratumLinkTextStyle(
color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as Color?,underlineColor: freezed == underlineColor ? _self.underlineColor : underlineColor // ignore: cast_nullable_to_non_nullable
as Color?,
  ));
}

}



/// @nodoc


class _StratumLinkTextStyle extends StratumLinkTextStyle {
  const _StratumLinkTextStyle({this.color, this.underlineColor}): super._();
  

/// The color of the text, the underline, and the icon in every state.
@override final  Color? color;
/// The color of the underline in every state, drawn as given; null keeps
/// the underline of [color] at the theme's idle, hover, and press
/// strengths, whole on a `MediaPlate`.
@override final  Color? underlineColor;

/// Create a copy of StratumLinkTextStyle
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StratumLinkTextStyleCopyWith<_StratumLinkTextStyle> get copyWith => __$StratumLinkTextStyleCopyWithImpl<_StratumLinkTextStyle>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StratumLinkTextStyle&&(identical(other.color, color) || other.color == color)&&(identical(other.underlineColor, underlineColor) || other.underlineColor == underlineColor));
}


@override
int get hashCode {
    return Object.hash(runtimeType,color,underlineColor);
}

@override
String toString() {
    return 'StratumLinkTextStyle(color: $color, underlineColor: $underlineColor)';
}


}

/// @nodoc
abstract mixin class _$StratumLinkTextStyleCopyWith<$Res> implements $StratumLinkTextStyleCopyWith<$Res> {
  factory _$StratumLinkTextStyleCopyWith(_StratumLinkTextStyle value, $Res Function(_StratumLinkTextStyle) _then) = __$StratumLinkTextStyleCopyWithImpl;
@override @useResult
$Res call({
 Color? color, Color? underlineColor
});




}
/// @nodoc
class __$StratumLinkTextStyleCopyWithImpl<$Res>
    implements _$StratumLinkTextStyleCopyWith<$Res> {
  __$StratumLinkTextStyleCopyWithImpl(this._self, this._then);

  final _StratumLinkTextStyle _self;
  final $Res Function(_StratumLinkTextStyle) _then;

/// Create a copy of StratumLinkTextStyle
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? color = freezed,Object? underlineColor = freezed,}) {
  return _then(_StratumLinkTextStyle(
color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as Color?,underlineColor: freezed == underlineColor ? _self.underlineColor : underlineColor // ignore: cast_nullable_to_non_nullable
as Color?,
  ));
}


}

// dart format on
