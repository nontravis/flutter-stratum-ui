// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_avatar_group_member.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumAvatarGroupMember {


/// Create a copy of StratumAvatarGroupMember
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumAvatarGroupMemberCopyWith<StratumAvatarGroupMember> get copyWith => _$StratumAvatarGroupMemberCopyWithImpl<StratumAvatarGroupMember>(this as StratumAvatarGroupMember, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StratumAvatarGroupMember;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumAvatarGroupMember&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.initials, _this.initials) || other.initials == _this.initials)&&(identical(other.image, _this.image) || other.image == _this.image)&&(identical(other.style, _this.style) || other.style == _this.style)&&(identical(other.color, _this.color) || other.color == _this.color)&&(identical(other.onPressed, _this.onPressed) || other.onPressed == _this.onPressed));
}


@override
int get hashCode {
  final _this = this as StratumAvatarGroupMember;
  return Object.hash(runtimeType,_this.name,_this.initials,_this.image,_this.style,_this.color,_this.onPressed);
}

@override
String toString() {
  final _this = this as StratumAvatarGroupMember;
  return 'StratumAvatarGroupMember(name: ${_this.name}, initials: ${_this.initials}, image: ${_this.image}, style: ${_this.style}, color: ${_this.color}, onPressed: ${_this.onPressed})';
}


}

/// @nodoc
abstract mixin class $StratumAvatarGroupMemberCopyWith<$Res>  {
  factory $StratumAvatarGroupMemberCopyWith(StratumAvatarGroupMember value, $Res Function(StratumAvatarGroupMember) _then) = _$StratumAvatarGroupMemberCopyWithImpl;
@useResult
$Res call({
 String? name, String? initials, ImageProvider<Object>? image, StratumAvatarStyle style, StratumBadgeColor? color, VoidCallback? onPressed
});




}
/// @nodoc
class _$StratumAvatarGroupMemberCopyWithImpl<$Res>
    implements $StratumAvatarGroupMemberCopyWith<$Res> {
  _$StratumAvatarGroupMemberCopyWithImpl(this._self, this._then);

  final StratumAvatarGroupMember _self;
  final $Res Function(StratumAvatarGroupMember) _then;

/// Create a copy of StratumAvatarGroupMember
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = freezed,Object? initials = freezed,Object? image = freezed,Object? style = null,Object? color = freezed,Object? onPressed = freezed,}) {
  return _then(StratumAvatarGroupMember(
name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,initials: freezed == initials ? _self.initials : initials // ignore: cast_nullable_to_non_nullable
as String?,image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as ImageProvider<Object>?,style: null == style ? _self.style : style // ignore: cast_nullable_to_non_nullable
as StratumAvatarStyle,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as StratumBadgeColor?,onPressed: freezed == onPressed ? _self.onPressed : onPressed // ignore: cast_nullable_to_non_nullable
as VoidCallback?,
  ));
}

}



// dart format on
