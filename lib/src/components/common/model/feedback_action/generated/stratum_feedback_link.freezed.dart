// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_feedback_link.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumFeedbackLink {


/// Create a copy of StratumFeedbackLink
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumFeedbackLinkCopyWith<StratumFeedbackLink> get copyWith => _$StratumFeedbackLinkCopyWithImpl<StratumFeedbackLink>(this as StratumFeedbackLink, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StratumFeedbackLink;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumFeedbackLink&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.onPressed, _this.onPressed) || other.onPressed == _this.onPressed)&&(identical(other.isExternal, _this.isExternal) || other.isExternal == _this.isExternal)&&(identical(other.externalLabel, _this.externalLabel) || other.externalLabel == _this.externalLabel));
}


@override
int get hashCode {
  final _this = this as StratumFeedbackLink;
  return Object.hash(runtimeType,_this.label,_this.onPressed,_this.isExternal,_this.externalLabel);
}

@override
String toString() {
  final _this = this as StratumFeedbackLink;
  return 'StratumFeedbackLink(label: ${_this.label}, onPressed: ${_this.onPressed}, isExternal: ${_this.isExternal}, externalLabel: ${_this.externalLabel})';
}


}

/// @nodoc
abstract mixin class $StratumFeedbackLinkCopyWith<$Res>  {
  factory $StratumFeedbackLinkCopyWith(StratumFeedbackLink value, $Res Function(StratumFeedbackLink) _then) = _$StratumFeedbackLinkCopyWithImpl;
@useResult
$Res call({
 String label, VoidCallback onPressed, bool isExternal, String? externalLabel
});




}
/// @nodoc
class _$StratumFeedbackLinkCopyWithImpl<$Res>
    implements $StratumFeedbackLinkCopyWith<$Res> {
  _$StratumFeedbackLinkCopyWithImpl(this._self, this._then);

  final StratumFeedbackLink _self;
  final $Res Function(StratumFeedbackLink) _then;

/// Create a copy of StratumFeedbackLink
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? label = null,Object? onPressed = null,Object? isExternal = null,Object? externalLabel = freezed,}) {
  return _then(StratumFeedbackLink(
label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,onPressed: null == onPressed ? _self.onPressed : onPressed // ignore: cast_nullable_to_non_nullable
as VoidCallback,isExternal: null == isExternal ? _self.isExternal : isExternal // ignore: cast_nullable_to_non_nullable
as bool,externalLabel: freezed == externalLabel ? _self.externalLabel : externalLabel // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}



// dart format on
