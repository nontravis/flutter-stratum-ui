// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_field_frame_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumFieldFrameState {


/// Create a copy of StratumFieldFrameState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumFieldFrameStateCopyWith<StratumFieldFrameState> get copyWith => _$StratumFieldFrameStateCopyWithImpl<StratumFieldFrameState>(this as StratumFieldFrameState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StratumFieldFrameState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumFieldFrameState&&(identical(other.isFocused, _this.isFocused) || other.isFocused == _this.isFocused)&&(identical(other.isHovered, _this.isHovered) || other.isHovered == _this.isHovered)&&(identical(other.isDisabled, _this.isDisabled) || other.isDisabled == _this.isDisabled)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.fill, _this.fill) || other.fill == _this.fill)&&(identical(other.borderColor, _this.borderColor) || other.borderColor == _this.borderColor)&&(identical(other.borderWidth, _this.borderWidth) || other.borderWidth == _this.borderWidth)&&(identical(other.borderAlign, _this.borderAlign) || other.borderAlign == _this.borderAlign)&&(identical(other.borderRadius, _this.borderRadius) || other.borderRadius == _this.borderRadius)&&(identical(other.animationStyle, _this.animationStyle) || other.animationStyle == _this.animationStyle)&&(identical(other.ringState, _this.ringState) || other.ringState == _this.ringState)&&(identical(other.ringStyle, _this.ringStyle) || other.ringStyle == _this.ringStyle));
}


@override
int get hashCode {
  final _this = this as StratumFieldFrameState;
  return Object.hash(runtimeType,_this.isFocused,_this.isHovered,_this.isDisabled,_this.status,_this.fill,_this.borderColor,_this.borderWidth,_this.borderAlign,_this.borderRadius,_this.animationStyle,_this.ringState,_this.ringStyle);
}

@override
String toString() {
  final _this = this as StratumFieldFrameState;
  return 'StratumFieldFrameState(isFocused: ${_this.isFocused}, isHovered: ${_this.isHovered}, isDisabled: ${_this.isDisabled}, status: ${_this.status}, fill: ${_this.fill}, borderColor: ${_this.borderColor}, borderWidth: ${_this.borderWidth}, borderAlign: ${_this.borderAlign}, borderRadius: ${_this.borderRadius}, animationStyle: ${_this.animationStyle}, ringState: ${_this.ringState}, ringStyle: ${_this.ringStyle})';
}


}

/// @nodoc
abstract mixin class $StratumFieldFrameStateCopyWith<$Res>  {
  factory $StratumFieldFrameStateCopyWith(StratumFieldFrameState value, $Res Function(StratumFieldFrameState) _then) = _$StratumFieldFrameStateCopyWithImpl;
@useResult
$Res call({
 bool isFocused, bool isHovered, bool isDisabled, StratumFieldStatus? status, Color fill, Color? borderColor, double borderWidth, double borderAlign, BorderRadius borderRadius, AnimationStyle animationStyle, FullWidgetState ringState, StratumFocusBorderStyle ringStyle
});


$StratumFocusBorderStyleCopyWith<$Res> get ringStyle;

}
/// @nodoc
class _$StratumFieldFrameStateCopyWithImpl<$Res>
    implements $StratumFieldFrameStateCopyWith<$Res> {
  _$StratumFieldFrameStateCopyWithImpl(this._self, this._then);

  final StratumFieldFrameState _self;
  final $Res Function(StratumFieldFrameState) _then;

/// Create a copy of StratumFieldFrameState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? isFocused = null,Object? isHovered = null,Object? isDisabled = null,Object? status = freezed,Object? fill = null,Object? borderColor = freezed,Object? borderWidth = null,Object? borderAlign = null,Object? borderRadius = null,Object? animationStyle = null,Object? ringState = null,Object? ringStyle = null,}) {
  return _then(StratumFieldFrameState(
isFocused: null == isFocused ? _self.isFocused : isFocused // ignore: cast_nullable_to_non_nullable
as bool,isHovered: null == isHovered ? _self.isHovered : isHovered // ignore: cast_nullable_to_non_nullable
as bool,isDisabled: null == isDisabled ? _self.isDisabled : isDisabled // ignore: cast_nullable_to_non_nullable
as bool,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StratumFieldStatus?,fill: null == fill ? _self.fill : fill // ignore: cast_nullable_to_non_nullable
as Color,borderColor: freezed == borderColor ? _self.borderColor : borderColor // ignore: cast_nullable_to_non_nullable
as Color?,borderWidth: null == borderWidth ? _self.borderWidth : borderWidth // ignore: cast_nullable_to_non_nullable
as double,borderAlign: null == borderAlign ? _self.borderAlign : borderAlign // ignore: cast_nullable_to_non_nullable
as double,borderRadius: null == borderRadius ? _self.borderRadius : borderRadius // ignore: cast_nullable_to_non_nullable
as BorderRadius,animationStyle: null == animationStyle ? _self.animationStyle : animationStyle // ignore: cast_nullable_to_non_nullable
as AnimationStyle,ringState: null == ringState ? _self.ringState : ringState // ignore: cast_nullable_to_non_nullable
as FullWidgetState,ringStyle: null == ringStyle ? _self.ringStyle : ringStyle // ignore: cast_nullable_to_non_nullable
as StratumFocusBorderStyle,
  ));
}
/// Create a copy of StratumFieldFrameState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StratumFocusBorderStyleCopyWith<$Res> get ringStyle {
  
  return $StratumFocusBorderStyleCopyWith<$Res>(_self.ringStyle, (value) {
    return _then(_self.copyWith(ringStyle: value));
  });
}
}



// dart format on
