// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_tab_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumTabItem {

 String get label; bool get closable; Widget? get badge; Widget? get icon; bool get disabled; bool get showLabel; String? get semanticsLabel;
/// Create a copy of StratumTabItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumTabItemCopyWith<StratumTabItem> get copyWith => _$StratumTabItemCopyWithImpl<StratumTabItem>(this as StratumTabItem, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StratumTabItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumTabItem&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.closable, _this.closable) || other.closable == _this.closable)&&(identical(other.badge, _this.badge) || other.badge == _this.badge)&&(identical(other.icon, _this.icon) || other.icon == _this.icon)&&(identical(other.disabled, _this.disabled) || other.disabled == _this.disabled)&&(identical(other.showLabel, _this.showLabel) || other.showLabel == _this.showLabel)&&(identical(other.semanticsLabel, _this.semanticsLabel) || other.semanticsLabel == _this.semanticsLabel));
}


@override
int get hashCode {
  final _this = this as StratumTabItem;
  return Object.hash(runtimeType,_this.label,_this.closable,_this.badge,_this.icon,_this.disabled,_this.showLabel,_this.semanticsLabel);
}

@override
String toString() {
  final _this = this as StratumTabItem;
  return 'StratumTabItem(label: ${_this.label}, closable: ${_this.closable}, badge: ${_this.badge}, icon: ${_this.icon}, disabled: ${_this.disabled}, showLabel: ${_this.showLabel}, semanticsLabel: ${_this.semanticsLabel})';
}


}

/// @nodoc
abstract mixin class $StratumTabItemCopyWith<$Res>  {
  factory $StratumTabItemCopyWith(StratumTabItem value, $Res Function(StratumTabItem) _then) = _$StratumTabItemCopyWithImpl;
@useResult
$Res call({
 String label, bool closable, Widget? badge, Widget? icon, bool disabled, bool showLabel, String? semanticsLabel
});




}
/// @nodoc
class _$StratumTabItemCopyWithImpl<$Res>
    implements $StratumTabItemCopyWith<$Res> {
  _$StratumTabItemCopyWithImpl(this._self, this._then);

  final StratumTabItem _self;
  final $Res Function(StratumTabItem) _then;

/// Create a copy of StratumTabItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? label = null,Object? closable = null,Object? badge = freezed,Object? icon = freezed,Object? disabled = null,Object? showLabel = null,Object? semanticsLabel = freezed,}) {
  return _then(StratumTabItem(
label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,closable: null == closable ? _self.closable : closable // ignore: cast_nullable_to_non_nullable
as bool,badge: freezed == badge ? _self.badge : badge // ignore: cast_nullable_to_non_nullable
as Widget?,icon: freezed == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as Widget?,disabled: null == disabled ? _self.disabled : disabled // ignore: cast_nullable_to_non_nullable
as bool,showLabel: null == showLabel ? _self.showLabel : showLabel // ignore: cast_nullable_to_non_nullable
as bool,semanticsLabel: freezed == semanticsLabel ? _self.semanticsLabel : semanticsLabel // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}



/// @nodoc


class _StratumTabItem implements StratumTabItem {
  const _StratumTabItem({required this.label, this.closable = false, this.badge, this.icon, this.disabled = false, this.showLabel = true, this.semanticsLabel}): assert(label.length > 0, 'StratumTabItem.label must not be empty'),assert(semanticsLabel == null || semanticsLabel.length > 0, 'StratumTabItem.semanticsLabel must not be empty');
  

@override final  String label;
@override@JsonKey() final  bool closable;
@override final  Widget? badge;
@override final  Widget? icon;
@override@JsonKey() final  bool disabled;
@override@JsonKey() final  bool showLabel;
@override final  String? semanticsLabel;

/// Create a copy of StratumTabItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StratumTabItemCopyWith<_StratumTabItem> get copyWith => __$StratumTabItemCopyWithImpl<_StratumTabItem>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StratumTabItem&&(identical(other.label, label) || other.label == label)&&(identical(other.closable, closable) || other.closable == closable)&&(identical(other.badge, badge) || other.badge == badge)&&(identical(other.icon, icon) || other.icon == icon)&&(identical(other.disabled, disabled) || other.disabled == disabled)&&(identical(other.showLabel, showLabel) || other.showLabel == showLabel)&&(identical(other.semanticsLabel, semanticsLabel) || other.semanticsLabel == semanticsLabel));
}


@override
int get hashCode {
    return Object.hash(runtimeType,label,closable,badge,icon,disabled,showLabel,semanticsLabel);
}

@override
String toString() {
    return 'StratumTabItem(label: $label, closable: $closable, badge: $badge, icon: $icon, disabled: $disabled, showLabel: $showLabel, semanticsLabel: $semanticsLabel)';
}


}

/// @nodoc
abstract mixin class _$StratumTabItemCopyWith<$Res> implements $StratumTabItemCopyWith<$Res> {
  factory _$StratumTabItemCopyWith(_StratumTabItem value, $Res Function(_StratumTabItem) _then) = __$StratumTabItemCopyWithImpl;
@override @useResult
$Res call({
 String label, bool closable, Widget? badge, Widget? icon, bool disabled, bool showLabel, String? semanticsLabel
});




}
/// @nodoc
class __$StratumTabItemCopyWithImpl<$Res>
    implements _$StratumTabItemCopyWith<$Res> {
  __$StratumTabItemCopyWithImpl(this._self, this._then);

  final _StratumTabItem _self;
  final $Res Function(_StratumTabItem) _then;

/// Create a copy of StratumTabItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? label = null,Object? closable = null,Object? badge = freezed,Object? icon = freezed,Object? disabled = null,Object? showLabel = null,Object? semanticsLabel = freezed,}) {
  return _then(_StratumTabItem(
label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,closable: null == closable ? _self.closable : closable // ignore: cast_nullable_to_non_nullable
as bool,badge: freezed == badge ? _self.badge : badge // ignore: cast_nullable_to_non_nullable
as Widget?,icon: freezed == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as Widget?,disabled: null == disabled ? _self.disabled : disabled // ignore: cast_nullable_to_non_nullable
as bool,showLabel: null == showLabel ? _self.showLabel : showLabel // ignore: cast_nullable_to_non_nullable
as bool,semanticsLabel: freezed == semanticsLabel ? _self.semanticsLabel : semanticsLabel // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
