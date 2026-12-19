// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_chat_user.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumChatUser {

/// What tells this user from the others of the same chat.
 String get id;/// The name the message shows and a screen reader reads; not empty. Give a
/// user with no display name a placeholder such as "Guest".
 String get name;/// The picture of the user; null shows the initials of [name]. Build the
/// provider once and keep it: one without value equality, such as a fresh
/// `MemoryImage` on each build, makes the list update every message on
/// each rebuild.
 ImageProvider<Object>? get avatar;
/// Create a copy of StratumChatUser
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumChatUserCopyWith<StratumChatUser> get copyWith => _$StratumChatUserCopyWithImpl<StratumChatUser>(this as StratumChatUser, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StratumChatUser;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumChatUser&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.avatar, _this.avatar) || other.avatar == _this.avatar));
}


@override
int get hashCode {
  final _this = this as StratumChatUser;
  return Object.hash(runtimeType,_this.id,_this.name,_this.avatar);
}

@override
String toString() {
  final _this = this as StratumChatUser;
  return 'StratumChatUser(id: ${_this.id}, name: ${_this.name}, avatar: ${_this.avatar})';
}


}

/// @nodoc
abstract mixin class $StratumChatUserCopyWith<$Res>  {
  factory $StratumChatUserCopyWith(StratumChatUser value, $Res Function(StratumChatUser) _then) = _$StratumChatUserCopyWithImpl;
@useResult
$Res call({
 String id, String name, ImageProvider<Object>? avatar
});




}
/// @nodoc
class _$StratumChatUserCopyWithImpl<$Res>
    implements $StratumChatUserCopyWith<$Res> {
  _$StratumChatUserCopyWithImpl(this._self, this._then);

  final StratumChatUser _self;
  final $Res Function(StratumChatUser) _then;

/// Create a copy of StratumChatUser
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? avatar = freezed,}) {
  return _then(StratumChatUser(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,avatar: freezed == avatar ? _self.avatar : avatar // ignore: cast_nullable_to_non_nullable
as ImageProvider<Object>?,
  ));
}

}



/// @nodoc


class _StratumChatUser implements StratumChatUser {
  const _StratumChatUser({required this.id, required this.name, this.avatar}): assert(name != '', 'StratumChatUser.name must not be empty.');
  

/// What tells this user from the others of the same chat.
@override final  String id;
/// The name the message shows and a screen reader reads; not empty. Give a
/// user with no display name a placeholder such as "Guest".
@override final  String name;
/// The picture of the user; null shows the initials of [name]. Build the
/// provider once and keep it: one without value equality, such as a fresh
/// `MemoryImage` on each build, makes the list update every message on
/// each rebuild.
@override final  ImageProvider<Object>? avatar;

/// Create a copy of StratumChatUser
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StratumChatUserCopyWith<_StratumChatUser> get copyWith => __$StratumChatUserCopyWithImpl<_StratumChatUser>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StratumChatUser&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.avatar, avatar) || other.avatar == avatar));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,name,avatar);
}

@override
String toString() {
    return 'StratumChatUser(id: $id, name: $name, avatar: $avatar)';
}


}

/// @nodoc
abstract mixin class _$StratumChatUserCopyWith<$Res> implements $StratumChatUserCopyWith<$Res> {
  factory _$StratumChatUserCopyWith(_StratumChatUser value, $Res Function(_StratumChatUser) _then) = __$StratumChatUserCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, ImageProvider<Object>? avatar
});




}
/// @nodoc
class __$StratumChatUserCopyWithImpl<$Res>
    implements _$StratumChatUserCopyWith<$Res> {
  __$StratumChatUserCopyWithImpl(this._self, this._then);

  final _StratumChatUser _self;
  final $Res Function(_StratumChatUser) _then;

/// Create a copy of StratumChatUser
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? avatar = freezed,}) {
  return _then(_StratumChatUser(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,avatar: freezed == avatar ? _self.avatar : avatar // ignore: cast_nullable_to_non_nullable
as ImageProvider<Object>?,
  ));
}


}

// dart format on
