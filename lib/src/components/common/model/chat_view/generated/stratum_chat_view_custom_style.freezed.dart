// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_chat_view_custom_style.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumChatViewCustomStyle {

/// The color of the empty text and of the error text of a failed first
/// load.
 Color? get textColor;/// The look of the unread pill's button.
 StratumButtonCustomStyle? get pillStyle;/// The look of the jump-to-latest button.
 StratumIconButtonCustomStyle? get jumpButtonStyle;
/// Create a copy of StratumChatViewCustomStyle
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumChatViewCustomStyleCopyWith<StratumChatViewCustomStyle> get copyWith => _$StratumChatViewCustomStyleCopyWithImpl<StratumChatViewCustomStyle>(this as StratumChatViewCustomStyle, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StratumChatViewCustomStyle;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumChatViewCustomStyle&&(identical(other.textColor, _this.textColor) || other.textColor == _this.textColor)&&(identical(other.pillStyle, _this.pillStyle) || other.pillStyle == _this.pillStyle)&&(identical(other.jumpButtonStyle, _this.jumpButtonStyle) || other.jumpButtonStyle == _this.jumpButtonStyle));
}


@override
int get hashCode {
  final _this = this as StratumChatViewCustomStyle;
  return Object.hash(runtimeType,_this.textColor,_this.pillStyle,_this.jumpButtonStyle);
}

@override
String toString() {
  final _this = this as StratumChatViewCustomStyle;
  return 'StratumChatViewCustomStyle(textColor: ${_this.textColor}, pillStyle: ${_this.pillStyle}, jumpButtonStyle: ${_this.jumpButtonStyle})';
}


}

/// @nodoc
abstract mixin class $StratumChatViewCustomStyleCopyWith<$Res>  {
  factory $StratumChatViewCustomStyleCopyWith(StratumChatViewCustomStyle value, $Res Function(StratumChatViewCustomStyle) _then) = _$StratumChatViewCustomStyleCopyWithImpl;
@useResult
$Res call({
 Color? textColor, StratumButtonCustomStyle? pillStyle, StratumIconButtonCustomStyle? jumpButtonStyle
});


$StratumButtonCustomStyleCopyWith<$Res>? get pillStyle;$StratumIconButtonCustomStyleCopyWith<$Res>? get jumpButtonStyle;

}
/// @nodoc
class _$StratumChatViewCustomStyleCopyWithImpl<$Res>
    implements $StratumChatViewCustomStyleCopyWith<$Res> {
  _$StratumChatViewCustomStyleCopyWithImpl(this._self, this._then);

  final StratumChatViewCustomStyle _self;
  final $Res Function(StratumChatViewCustomStyle) _then;

/// Create a copy of StratumChatViewCustomStyle
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? textColor = freezed,Object? pillStyle = freezed,Object? jumpButtonStyle = freezed,}) {
  return _then(StratumChatViewCustomStyle(
textColor: freezed == textColor ? _self.textColor : textColor // ignore: cast_nullable_to_non_nullable
as Color?,pillStyle: freezed == pillStyle ? _self.pillStyle : pillStyle // ignore: cast_nullable_to_non_nullable
as StratumButtonCustomStyle?,jumpButtonStyle: freezed == jumpButtonStyle ? _self.jumpButtonStyle : jumpButtonStyle // ignore: cast_nullable_to_non_nullable
as StratumIconButtonCustomStyle?,
  ));
}
/// Create a copy of StratumChatViewCustomStyle
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StratumButtonCustomStyleCopyWith<$Res>? get pillStyle {
    if (_self.pillStyle == null) {
    return null;
  }

  return $StratumButtonCustomStyleCopyWith<$Res>(_self.pillStyle!, (value) {
    return _then(_self.copyWith(pillStyle: value));
  });
}/// Create a copy of StratumChatViewCustomStyle
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StratumIconButtonCustomStyleCopyWith<$Res>? get jumpButtonStyle {
    if (_self.jumpButtonStyle == null) {
    return null;
  }

  return $StratumIconButtonCustomStyleCopyWith<$Res>(_self.jumpButtonStyle!, (value) {
    return _then(_self.copyWith(jumpButtonStyle: value));
  });
}
}



/// @nodoc


class _StratumChatViewCustomStyle implements StratumChatViewCustomStyle {
  const _StratumChatViewCustomStyle({this.textColor, this.pillStyle, this.jumpButtonStyle});
  

/// The color of the empty text and of the error text of a failed first
/// load.
@override final  Color? textColor;
/// The look of the unread pill's button.
@override final  StratumButtonCustomStyle? pillStyle;
/// The look of the jump-to-latest button.
@override final  StratumIconButtonCustomStyle? jumpButtonStyle;

/// Create a copy of StratumChatViewCustomStyle
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StratumChatViewCustomStyleCopyWith<_StratumChatViewCustomStyle> get copyWith => __$StratumChatViewCustomStyleCopyWithImpl<_StratumChatViewCustomStyle>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StratumChatViewCustomStyle&&(identical(other.textColor, textColor) || other.textColor == textColor)&&(identical(other.pillStyle, pillStyle) || other.pillStyle == pillStyle)&&(identical(other.jumpButtonStyle, jumpButtonStyle) || other.jumpButtonStyle == jumpButtonStyle));
}


@override
int get hashCode {
    return Object.hash(runtimeType,textColor,pillStyle,jumpButtonStyle);
}

@override
String toString() {
    return 'StratumChatViewCustomStyle(textColor: $textColor, pillStyle: $pillStyle, jumpButtonStyle: $jumpButtonStyle)';
}


}

/// @nodoc
abstract mixin class _$StratumChatViewCustomStyleCopyWith<$Res> implements $StratumChatViewCustomStyleCopyWith<$Res> {
  factory _$StratumChatViewCustomStyleCopyWith(_StratumChatViewCustomStyle value, $Res Function(_StratumChatViewCustomStyle) _then) = __$StratumChatViewCustomStyleCopyWithImpl;
@override @useResult
$Res call({
 Color? textColor, StratumButtonCustomStyle? pillStyle, StratumIconButtonCustomStyle? jumpButtonStyle
});


@override $StratumButtonCustomStyleCopyWith<$Res>? get pillStyle;@override $StratumIconButtonCustomStyleCopyWith<$Res>? get jumpButtonStyle;

}
/// @nodoc
class __$StratumChatViewCustomStyleCopyWithImpl<$Res>
    implements _$StratumChatViewCustomStyleCopyWith<$Res> {
  __$StratumChatViewCustomStyleCopyWithImpl(this._self, this._then);

  final _StratumChatViewCustomStyle _self;
  final $Res Function(_StratumChatViewCustomStyle) _then;

/// Create a copy of StratumChatViewCustomStyle
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? textColor = freezed,Object? pillStyle = freezed,Object? jumpButtonStyle = freezed,}) {
  return _then(_StratumChatViewCustomStyle(
textColor: freezed == textColor ? _self.textColor : textColor // ignore: cast_nullable_to_non_nullable
as Color?,pillStyle: freezed == pillStyle ? _self.pillStyle : pillStyle // ignore: cast_nullable_to_non_nullable
as StratumButtonCustomStyle?,jumpButtonStyle: freezed == jumpButtonStyle ? _self.jumpButtonStyle : jumpButtonStyle // ignore: cast_nullable_to_non_nullable
as StratumIconButtonCustomStyle?,
  ));
}

/// Create a copy of StratumChatViewCustomStyle
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StratumButtonCustomStyleCopyWith<$Res>? get pillStyle {
    if (_self.pillStyle == null) {
    return null;
  }

  return $StratumButtonCustomStyleCopyWith<$Res>(_self.pillStyle!, (value) {
    return _then(_self.copyWith(pillStyle: value));
  });
}/// Create a copy of StratumChatViewCustomStyle
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StratumIconButtonCustomStyleCopyWith<$Res>? get jumpButtonStyle {
    if (_self.jumpButtonStyle == null) {
    return null;
  }

  return $StratumIconButtonCustomStyleCopyWith<$Res>(_self.jumpButtonStyle!, (value) {
    return _then(_self.copyWith(jumpButtonStyle: value));
  });
}
}

// dart format on
