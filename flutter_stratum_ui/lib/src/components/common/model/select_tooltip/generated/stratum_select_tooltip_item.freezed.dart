// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_select_tooltip_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumSelectTooltipItem {

 StratumSelectTooltipAction get action; String? get label; VoidCallback get onPressed; StratumKeyboardShortcut? get shortcut;
/// Create a copy of StratumSelectTooltipItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumSelectTooltipItemCopyWith<StratumSelectTooltipItem> get copyWith => _$StratumSelectTooltipItemCopyWithImpl<StratumSelectTooltipItem>(this as StratumSelectTooltipItem, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StratumSelectTooltipItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumSelectTooltipItem&&(identical(other.action, _this.action) || other.action == _this.action)&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.onPressed, _this.onPressed) || other.onPressed == _this.onPressed)&&(identical(other.shortcut, _this.shortcut) || other.shortcut == _this.shortcut));
}


@override
int get hashCode {
  final _this = this as StratumSelectTooltipItem;
  return Object.hash(runtimeType,_this.action,_this.label,_this.onPressed,_this.shortcut);
}

@override
String toString() {
  final _this = this as StratumSelectTooltipItem;
  return 'StratumSelectTooltipItem(action: ${_this.action}, label: ${_this.label}, onPressed: ${_this.onPressed}, shortcut: ${_this.shortcut})';
}


}

/// @nodoc
abstract mixin class $StratumSelectTooltipItemCopyWith<$Res>  {
  factory $StratumSelectTooltipItemCopyWith(StratumSelectTooltipItem value, $Res Function(StratumSelectTooltipItem) _then) = _$StratumSelectTooltipItemCopyWithImpl;
@useResult
$Res call({
 StratumSelectTooltipAction action, String? label, VoidCallback onPressed, StratumKeyboardShortcut? shortcut
});


$StratumKeyboardShortcutCopyWith<$Res>? get shortcut;

}
/// @nodoc
class _$StratumSelectTooltipItemCopyWithImpl<$Res>
    implements $StratumSelectTooltipItemCopyWith<$Res> {
  _$StratumSelectTooltipItemCopyWithImpl(this._self, this._then);

  final StratumSelectTooltipItem _self;
  final $Res Function(StratumSelectTooltipItem) _then;

/// Create a copy of StratumSelectTooltipItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? action = null,Object? label = freezed,Object? onPressed = null,Object? shortcut = freezed,}) {
  return _then(StratumSelectTooltipItem(
action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as StratumSelectTooltipAction,label: freezed == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String?,onPressed: null == onPressed ? _self.onPressed : onPressed // ignore: cast_nullable_to_non_nullable
as VoidCallback,shortcut: freezed == shortcut ? _self.shortcut : shortcut // ignore: cast_nullable_to_non_nullable
as StratumKeyboardShortcut?,
  ));
}
/// Create a copy of StratumSelectTooltipItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StratumKeyboardShortcutCopyWith<$Res>? get shortcut {
    if (_self.shortcut == null) {
    return null;
  }

  return $StratumKeyboardShortcutCopyWith<$Res>(_self.shortcut!, (value) {
    return _then(_self.copyWith(shortcut: value));
  });
}
}



/// @nodoc


class _StratumSelectTooltipItem implements StratumSelectTooltipItem {
  const _StratumSelectTooltipItem({required this.action, this.label, required this.onPressed, this.shortcut}): assert(action != StratumSelectTooltipAction.custom || (label != null && label.length > 0), 'A custom item needs a non-empty label');
  

@override final  StratumSelectTooltipAction action;
@override final  String? label;
@override final  VoidCallback onPressed;
@override final  StratumKeyboardShortcut? shortcut;

/// Create a copy of StratumSelectTooltipItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StratumSelectTooltipItemCopyWith<_StratumSelectTooltipItem> get copyWith => __$StratumSelectTooltipItemCopyWithImpl<_StratumSelectTooltipItem>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StratumSelectTooltipItem&&(identical(other.action, action) || other.action == action)&&(identical(other.label, label) || other.label == label)&&(identical(other.onPressed, onPressed) || other.onPressed == onPressed)&&(identical(other.shortcut, shortcut) || other.shortcut == shortcut));
}


@override
int get hashCode {
    return Object.hash(runtimeType,action,label,onPressed,shortcut);
}

@override
String toString() {
    return 'StratumSelectTooltipItem(action: $action, label: $label, onPressed: $onPressed, shortcut: $shortcut)';
}


}

/// @nodoc
abstract mixin class _$StratumSelectTooltipItemCopyWith<$Res> implements $StratumSelectTooltipItemCopyWith<$Res> {
  factory _$StratumSelectTooltipItemCopyWith(_StratumSelectTooltipItem value, $Res Function(_StratumSelectTooltipItem) _then) = __$StratumSelectTooltipItemCopyWithImpl;
@override @useResult
$Res call({
 StratumSelectTooltipAction action, String? label, VoidCallback onPressed, StratumKeyboardShortcut? shortcut
});


@override $StratumKeyboardShortcutCopyWith<$Res>? get shortcut;

}
/// @nodoc
class __$StratumSelectTooltipItemCopyWithImpl<$Res>
    implements _$StratumSelectTooltipItemCopyWith<$Res> {
  __$StratumSelectTooltipItemCopyWithImpl(this._self, this._then);

  final _StratumSelectTooltipItem _self;
  final $Res Function(_StratumSelectTooltipItem) _then;

/// Create a copy of StratumSelectTooltipItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? action = null,Object? label = freezed,Object? onPressed = null,Object? shortcut = freezed,}) {
  return _then(_StratumSelectTooltipItem(
action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as StratumSelectTooltipAction,label: freezed == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String?,onPressed: null == onPressed ? _self.onPressed : onPressed // ignore: cast_nullable_to_non_nullable
as VoidCallback,shortcut: freezed == shortcut ? _self.shortcut : shortcut // ignore: cast_nullable_to_non_nullable
as StratumKeyboardShortcut?,
  ));
}

/// Create a copy of StratumSelectTooltipItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StratumKeyboardShortcutCopyWith<$Res>? get shortcut {
    if (_self.shortcut == null) {
    return null;
  }

  return $StratumKeyboardShortcutCopyWith<$Res>(_self.shortcut!, (value) {
    return _then(_self.copyWith(shortcut: value));
  });
}
}

// dart format on
