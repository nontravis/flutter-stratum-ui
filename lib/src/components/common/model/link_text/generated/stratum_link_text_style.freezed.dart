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

/// The color of the text, the underline, and the icon while the link is
/// enabled, in every state but disabled.
 Color? get color;/// The color of the text, the underline, and the icon while the link is
/// disabled, before the underline's own opacity.
 Color? get disabledColor;
/// Create a copy of StratumLinkTextStyle
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumLinkTextStyleCopyWith<StratumLinkTextStyle> get copyWith => _$StratumLinkTextStyleCopyWithImpl<StratumLinkTextStyle>(this as StratumLinkTextStyle, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StratumLinkTextStyle;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumLinkTextStyle&&(identical(other.color, _this.color) || other.color == _this.color)&&(identical(other.disabledColor, _this.disabledColor) || other.disabledColor == _this.disabledColor));
}


@override
int get hashCode {
  final _this = this as StratumLinkTextStyle;
  return Object.hash(runtimeType,_this.color,_this.disabledColor);
}

@override
String toString() {
  final _this = this as StratumLinkTextStyle;
  return 'StratumLinkTextStyle(color: ${_this.color}, disabledColor: ${_this.disabledColor})';
}


}

/// @nodoc
abstract mixin class $StratumLinkTextStyleCopyWith<$Res>  {
  factory $StratumLinkTextStyleCopyWith(StratumLinkTextStyle value, $Res Function(StratumLinkTextStyle) _then) = _$StratumLinkTextStyleCopyWithImpl;
@useResult
$Res call({
 Color? color, Color? disabledColor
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
@pragma('vm:prefer-inline') @override $Res call({Object? color = freezed,Object? disabledColor = freezed,}) {
  return _then(StratumLinkTextStyle(
color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as Color?,disabledColor: freezed == disabledColor ? _self.disabledColor : disabledColor // ignore: cast_nullable_to_non_nullable
as Color?,
  ));
}

}



/// @nodoc


class _StratumLinkTextStyle extends StratumLinkTextStyle {
  const _StratumLinkTextStyle({this.color, this.disabledColor}): super._();
  

/// The color of the text, the underline, and the icon while the link is
/// enabled, in every state but disabled.
@override final  Color? color;
/// The color of the text, the underline, and the icon while the link is
/// disabled, before the underline's own opacity.
@override final  Color? disabledColor;

/// Create a copy of StratumLinkTextStyle
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StratumLinkTextStyleCopyWith<_StratumLinkTextStyle> get copyWith => __$StratumLinkTextStyleCopyWithImpl<_StratumLinkTextStyle>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StratumLinkTextStyle&&(identical(other.color, color) || other.color == color)&&(identical(other.disabledColor, disabledColor) || other.disabledColor == disabledColor));
}


@override
int get hashCode {
    return Object.hash(runtimeType,color,disabledColor);
}

@override
String toString() {
    return 'StratumLinkTextStyle(color: $color, disabledColor: $disabledColor)';
}


}

/// @nodoc
abstract mixin class _$StratumLinkTextStyleCopyWith<$Res> implements $StratumLinkTextStyleCopyWith<$Res> {
  factory _$StratumLinkTextStyleCopyWith(_StratumLinkTextStyle value, $Res Function(_StratumLinkTextStyle) _then) = __$StratumLinkTextStyleCopyWithImpl;
@override @useResult
$Res call({
 Color? color, Color? disabledColor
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
@override @pragma('vm:prefer-inline') $Res call({Object? color = freezed,Object? disabledColor = freezed,}) {
  return _then(_StratumLinkTextStyle(
color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as Color?,disabledColor: freezed == disabledColor ? _self.disabledColor : disabledColor // ignore: cast_nullable_to_non_nullable
as Color?,
  ));
}


}

// dart format on
