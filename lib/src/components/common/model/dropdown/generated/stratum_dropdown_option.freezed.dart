// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_dropdown_option.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumDropdownOption<T extends Object> {

/// The value the app receives when the user picks the option.
 T get value;/// The text of the option's row, and of the field once it is picked.
 String get label;/// A line under the label in the option's row; null draws none.
 String? get description;/// A decorative icon before the label in the option's row; null draws
/// none.
 IconData? get icon;/// Whether the row takes no focus and no pick.
 bool get disabled;
/// Create a copy of StratumDropdownOption
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumDropdownOptionCopyWith<T, StratumDropdownOption<T>> get copyWith => _$StratumDropdownOptionCopyWithImpl<T, StratumDropdownOption<T>>(this as StratumDropdownOption<T>, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StratumDropdownOption<T>;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumDropdownOption<T>&&const DeepCollectionEquality().equals(other.value, _this.value)&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.icon, _this.icon) || other.icon == _this.icon)&&(identical(other.disabled, _this.disabled) || other.disabled == _this.disabled));
}


@override
int get hashCode {
  final _this = this as StratumDropdownOption<T>;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.value),_this.label,_this.description,_this.icon,_this.disabled);
}

@override
String toString() {
  final _this = this as StratumDropdownOption<T>;
  return 'StratumDropdownOption<$T>(value: ${_this.value}, label: ${_this.label}, description: ${_this.description}, icon: ${_this.icon}, disabled: ${_this.disabled})';
}


}

/// @nodoc
abstract mixin class $StratumDropdownOptionCopyWith<T extends Object,$Res>  {
  factory $StratumDropdownOptionCopyWith(StratumDropdownOption<T> value, $Res Function(StratumDropdownOption<T>) _then) = _$StratumDropdownOptionCopyWithImpl;
@useResult
$Res call({
 T value, String label, String? description, IconData? icon, bool disabled
});




}
/// @nodoc
class _$StratumDropdownOptionCopyWithImpl<T extends Object,$Res>
    implements $StratumDropdownOptionCopyWith<T, $Res> {
  _$StratumDropdownOptionCopyWithImpl(this._self, this._then);

  final StratumDropdownOption<T> _self;
  final $Res Function(StratumDropdownOption<T>) _then;

/// Create a copy of StratumDropdownOption
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? value = null,Object? label = null,Object? description = freezed,Object? icon = freezed,Object? disabled = null,}) {
  return _then(StratumDropdownOption(
value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as T,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,icon: freezed == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as IconData?,disabled: null == disabled ? _self.disabled : disabled // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}



/// @nodoc


class _StratumDropdownOption<T extends Object> extends StratumDropdownOption<T> {
  const _StratumDropdownOption({required this.value, required this.label, this.description, this.icon, this.disabled = false}): assert(label.length > 0, 'A dropdown option needs a label'),super._();
  

/// The value the app receives when the user picks the option.
@override final  T value;
/// The text of the option's row, and of the field once it is picked.
@override final  String label;
/// A line under the label in the option's row; null draws none.
@override final  String? description;
/// A decorative icon before the label in the option's row; null draws
/// none.
@override final  IconData? icon;
/// Whether the row takes no focus and no pick.
@override@JsonKey() final  bool disabled;

/// Create a copy of StratumDropdownOption
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StratumDropdownOptionCopyWith<T, _StratumDropdownOption<T>> get copyWith => __$StratumDropdownOptionCopyWithImpl<T, _StratumDropdownOption<T>>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StratumDropdownOption<T>&&const DeepCollectionEquality().equals(other.value, value)&&(identical(other.label, label) || other.label == label)&&(identical(other.description, description) || other.description == description)&&(identical(other.icon, icon) || other.icon == icon)&&(identical(other.disabled, disabled) || other.disabled == disabled));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(value),label,description,icon,disabled);
}

@override
String toString() {
    return 'StratumDropdownOption<$T>(value: $value, label: $label, description: $description, icon: $icon, disabled: $disabled)';
}


}

/// @nodoc
abstract mixin class _$StratumDropdownOptionCopyWith<T extends Object,$Res> implements $StratumDropdownOptionCopyWith<T, $Res> {
  factory _$StratumDropdownOptionCopyWith(_StratumDropdownOption<T> value, $Res Function(_StratumDropdownOption<T>) _then) = __$StratumDropdownOptionCopyWithImpl;
@override @useResult
$Res call({
 T value, String label, String? description, IconData? icon, bool disabled
});




}
/// @nodoc
class __$StratumDropdownOptionCopyWithImpl<T extends Object,$Res>
    implements _$StratumDropdownOptionCopyWith<T, $Res> {
  __$StratumDropdownOptionCopyWithImpl(this._self, this._then);

  final _StratumDropdownOption<T> _self;
  final $Res Function(_StratumDropdownOption<T>) _then;

/// Create a copy of StratumDropdownOption
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? value = null,Object? label = null,Object? description = freezed,Object? icon = freezed,Object? disabled = null,}) {
  return _then(_StratumDropdownOption<T>(
value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as T,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,icon: freezed == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as IconData?,disabled: null == disabled ? _self.disabled : disabled // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
