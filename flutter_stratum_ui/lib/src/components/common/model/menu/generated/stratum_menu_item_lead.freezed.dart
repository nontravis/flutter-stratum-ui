// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_menu_item_lead.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumMenuItemLead {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumMenuItemLead);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'StratumMenuItemLead()';
}


}

/// @nodoc
class $StratumMenuItemLeadCopyWith<$Res>  {
$StratumMenuItemLeadCopyWith(StratumMenuItemLead _, $Res Function(StratumMenuItemLead) __);
}



/// @nodoc


class StratumMenuItemLeadIcon implements StratumMenuItemLead {
  const StratumMenuItemLeadIcon(this.icon);
  

 final  IconData icon;

/// Create a copy of StratumMenuItemLead
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumMenuItemLeadIconCopyWith<StratumMenuItemLeadIcon> get copyWith => _$StratumMenuItemLeadIconCopyWithImpl<StratumMenuItemLeadIcon>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumMenuItemLeadIcon&&(identical(other.icon, icon) || other.icon == icon));
}


@override
int get hashCode {
    return Object.hash(runtimeType,icon);
}

@override
String toString() {
    return 'StratumMenuItemLead.icon(icon: $icon)';
}


}

/// @nodoc
abstract mixin class $StratumMenuItemLeadIconCopyWith<$Res> implements $StratumMenuItemLeadCopyWith<$Res> {
  factory $StratumMenuItemLeadIconCopyWith(StratumMenuItemLeadIcon value, $Res Function(StratumMenuItemLeadIcon) _then) = _$StratumMenuItemLeadIconCopyWithImpl;
@useResult
$Res call({
 IconData icon
});




}
/// @nodoc
class _$StratumMenuItemLeadIconCopyWithImpl<$Res>
    implements $StratumMenuItemLeadIconCopyWith<$Res> {
  _$StratumMenuItemLeadIconCopyWithImpl(this._self, this._then);

  final StratumMenuItemLeadIcon _self;
  final $Res Function(StratumMenuItemLeadIcon) _then;

/// Create a copy of StratumMenuItemLead
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? icon = null,}) {
  return _then(StratumMenuItemLeadIcon(
null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as IconData,
  ));
}


}

/// @nodoc


class StratumMenuItemLeadAvatar implements StratumMenuItemLead {
  const StratumMenuItemLeadAvatar({required this.name, this.image});
  

 final  String name;
 final  ImageProvider<Object>? image;

/// Create a copy of StratumMenuItemLead
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumMenuItemLeadAvatarCopyWith<StratumMenuItemLeadAvatar> get copyWith => _$StratumMenuItemLeadAvatarCopyWithImpl<StratumMenuItemLeadAvatar>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumMenuItemLeadAvatar&&(identical(other.name, name) || other.name == name)&&(identical(other.image, image) || other.image == image));
}


@override
int get hashCode {
    return Object.hash(runtimeType,name,image);
}

@override
String toString() {
    return 'StratumMenuItemLead.avatar(name: $name, image: $image)';
}


}

/// @nodoc
abstract mixin class $StratumMenuItemLeadAvatarCopyWith<$Res> implements $StratumMenuItemLeadCopyWith<$Res> {
  factory $StratumMenuItemLeadAvatarCopyWith(StratumMenuItemLeadAvatar value, $Res Function(StratumMenuItemLeadAvatar) _then) = _$StratumMenuItemLeadAvatarCopyWithImpl;
@useResult
$Res call({
 String name, ImageProvider<Object>? image
});




}
/// @nodoc
class _$StratumMenuItemLeadAvatarCopyWithImpl<$Res>
    implements $StratumMenuItemLeadAvatarCopyWith<$Res> {
  _$StratumMenuItemLeadAvatarCopyWithImpl(this._self, this._then);

  final StratumMenuItemLeadAvatar _self;
  final $Res Function(StratumMenuItemLeadAvatar) _then;

/// Create a copy of StratumMenuItemLead
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? name = null,Object? image = freezed,}) {
  return _then(StratumMenuItemLeadAvatar(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as ImageProvider<Object>?,
  ));
}


}

// dart format on
