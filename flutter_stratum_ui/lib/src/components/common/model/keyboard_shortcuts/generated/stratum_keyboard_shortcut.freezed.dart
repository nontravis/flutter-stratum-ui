// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_keyboard_shortcut.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumKeyboardShortcut {


/// Create a copy of StratumKeyboardShortcut
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumKeyboardShortcutCopyWith<StratumKeyboardShortcut> get copyWith => _$StratumKeyboardShortcutCopyWithImpl<StratumKeyboardShortcut>(this as StratumKeyboardShortcut, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StratumKeyboardShortcut;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumKeyboardShortcut&&(identical(other.id, _this.id) || other.id == _this.id)&&const DeepCollectionEquality().equals(other.keys, _this.keys)&&(identical(other.onInvoked, _this.onInvoked) || other.onInvoked == _this.onInvoked)&&(identical(other.disabled, _this.disabled) || other.disabled == _this.disabled));
}


@override
int get hashCode {
  final _this = this as StratumKeyboardShortcut;
  return Object.hash(runtimeType,_this.id,const DeepCollectionEquality().hash(_this.keys),_this.onInvoked,_this.disabled);
}

@override
String toString() {
  final _this = this as StratumKeyboardShortcut;
  return 'StratumKeyboardShortcut(id: ${_this.id}, keys: ${_this.keys}, onInvoked: ${_this.onInvoked}, disabled: ${_this.disabled})';
}


}

/// @nodoc
abstract mixin class $StratumKeyboardShortcutCopyWith<$Res>  {
  factory $StratumKeyboardShortcutCopyWith(StratumKeyboardShortcut value, $Res Function(StratumKeyboardShortcut) _then) = _$StratumKeyboardShortcutCopyWithImpl;
@useResult
$Res call({
 String id, List<StratumKey> keys, VoidCallback onInvoked, bool disabled
});




}
/// @nodoc
class _$StratumKeyboardShortcutCopyWithImpl<$Res>
    implements $StratumKeyboardShortcutCopyWith<$Res> {
  _$StratumKeyboardShortcutCopyWithImpl(this._self, this._then);

  final StratumKeyboardShortcut _self;
  final $Res Function(StratumKeyboardShortcut) _then;

/// Create a copy of StratumKeyboardShortcut
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? keys = null,Object? onInvoked = null,Object? disabled = null,}) {
  return _then(StratumKeyboardShortcut(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,keys: null == keys ? _self.keys : keys // ignore: cast_nullable_to_non_nullable
as List<StratumKey>,onInvoked: null == onInvoked ? _self.onInvoked : onInvoked // ignore: cast_nullable_to_non_nullable
as VoidCallback,disabled: null == disabled ? _self.disabled : disabled // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}



// dart format on
