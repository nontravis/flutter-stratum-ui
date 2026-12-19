// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../focus_group.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FocusGroup {

/// The semantics role of the group node.
///
/// Flutter's debug checks constrain the items, which take their role
/// through their own `semantics:` (`SemanticsProperties(role: ...)`):
/// `tabBar` needs at least one item and every item with role `tab`;
/// `menu` and `menuBar` need at least one item, and a `menuItem` must sit
/// under one of them; `radioGroup` allows at most one checked item;
/// `list` has no check. Set `menu`, `menuBar`, or `tabBar` only when
/// items exist.
 SemanticsRole? get role;/// Whether arrows wrap from the last item to the first and back.
 bool get loop;/// The name a screen reader reads for the group node; it sits on the
/// same node as [role], so it applies only when [role] is set.
 String? get label;/// The item, counted in reading order from 0, that Tab enters on.
///
/// It wins over the item that last held focus. Null, or an index past
/// the last item, keeps the rule above.
 int? get entryIndex;
/// Create a copy of FocusGroup
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FocusGroupCopyWith<FocusGroup> get copyWith => _$FocusGroupCopyWithImpl<FocusGroup>(this as FocusGroup, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as FocusGroup;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FocusGroup&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.loop, _this.loop) || other.loop == _this.loop)&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.entryIndex, _this.entryIndex) || other.entryIndex == _this.entryIndex));
}


@override
int get hashCode {
  final _this = this as FocusGroup;
  return Object.hash(runtimeType,_this.role,_this.loop,_this.label,_this.entryIndex);
}

@override
String toString() {
  final _this = this as FocusGroup;
  return 'FocusGroup(role: ${_this.role}, loop: ${_this.loop}, label: ${_this.label}, entryIndex: ${_this.entryIndex})';
}


}

/// @nodoc
abstract mixin class $FocusGroupCopyWith<$Res>  {
  factory $FocusGroupCopyWith(FocusGroup value, $Res Function(FocusGroup) _then) = _$FocusGroupCopyWithImpl;
@useResult
$Res call({
 SemanticsRole? role, bool loop, String? label, int? entryIndex
});




}
/// @nodoc
class _$FocusGroupCopyWithImpl<$Res>
    implements $FocusGroupCopyWith<$Res> {
  _$FocusGroupCopyWithImpl(this._self, this._then);

  final FocusGroup _self;
  final $Res Function(FocusGroup) _then;

/// Create a copy of FocusGroup
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? role = freezed,Object? loop = null,Object? label = freezed,Object? entryIndex = freezed,}) {
  return _then(FocusGroup(
role: freezed == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as SemanticsRole?,loop: null == loop ? _self.loop : loop // ignore: cast_nullable_to_non_nullable
as bool,label: freezed == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String?,entryIndex: freezed == entryIndex ? _self.entryIndex : entryIndex // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}



/// @nodoc


class _FocusGroup implements FocusGroup {
  const _FocusGroup({this.role, this.loop = false, this.label, this.entryIndex});
  

/// The semantics role of the group node.
///
/// Flutter's debug checks constrain the items, which take their role
/// through their own `semantics:` (`SemanticsProperties(role: ...)`):
/// `tabBar` needs at least one item and every item with role `tab`;
/// `menu` and `menuBar` need at least one item, and a `menuItem` must sit
/// under one of them; `radioGroup` allows at most one checked item;
/// `list` has no check. Set `menu`, `menuBar`, or `tabBar` only when
/// items exist.
@override final  SemanticsRole? role;
/// Whether arrows wrap from the last item to the first and back.
@override@JsonKey() final  bool loop;
/// The name a screen reader reads for the group node; it sits on the
/// same node as [role], so it applies only when [role] is set.
@override final  String? label;
/// The item, counted in reading order from 0, that Tab enters on.
///
/// It wins over the item that last held focus. Null, or an index past
/// the last item, keeps the rule above.
@override final  int? entryIndex;

/// Create a copy of FocusGroup
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FocusGroupCopyWith<_FocusGroup> get copyWith => __$FocusGroupCopyWithImpl<_FocusGroup>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FocusGroup&&(identical(other.role, role) || other.role == role)&&(identical(other.loop, loop) || other.loop == loop)&&(identical(other.label, label) || other.label == label)&&(identical(other.entryIndex, entryIndex) || other.entryIndex == entryIndex));
}


@override
int get hashCode {
    return Object.hash(runtimeType,role,loop,label,entryIndex);
}

@override
String toString() {
    return 'FocusGroup(role: $role, loop: $loop, label: $label, entryIndex: $entryIndex)';
}


}

/// @nodoc
abstract mixin class _$FocusGroupCopyWith<$Res> implements $FocusGroupCopyWith<$Res> {
  factory _$FocusGroupCopyWith(_FocusGroup value, $Res Function(_FocusGroup) _then) = __$FocusGroupCopyWithImpl;
@override @useResult
$Res call({
 SemanticsRole? role, bool loop, String? label, int? entryIndex
});




}
/// @nodoc
class __$FocusGroupCopyWithImpl<$Res>
    implements _$FocusGroupCopyWith<$Res> {
  __$FocusGroupCopyWithImpl(this._self, this._then);

  final _FocusGroup _self;
  final $Res Function(_FocusGroup) _then;

/// Create a copy of FocusGroup
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? role = freezed,Object? loop = null,Object? label = freezed,Object? entryIndex = freezed,}) {
  return _then(_FocusGroup(
role: freezed == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as SemanticsRole?,loop: null == loop ? _self.loop : loop // ignore: cast_nullable_to_non_nullable
as bool,label: freezed == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String?,entryIndex: freezed == entryIndex ? _self.entryIndex : entryIndex // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
