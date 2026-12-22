// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_breadcrumb_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumBreadcrumbItem {

 String? get label; String? get semanticLabel; VoidCallback? get onPressed; Widget? get icon; bool get disabled;
/// Create a copy of StratumBreadcrumbItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumBreadcrumbItemCopyWith<StratumBreadcrumbItem> get copyWith => _$StratumBreadcrumbItemCopyWithImpl<StratumBreadcrumbItem>(this as StratumBreadcrumbItem, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StratumBreadcrumbItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumBreadcrumbItem&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.semanticLabel, _this.semanticLabel) || other.semanticLabel == _this.semanticLabel)&&(identical(other.onPressed, _this.onPressed) || other.onPressed == _this.onPressed)&&(identical(other.icon, _this.icon) || other.icon == _this.icon)&&(identical(other.disabled, _this.disabled) || other.disabled == _this.disabled));
}


@override
int get hashCode {
  final _this = this as StratumBreadcrumbItem;
  return Object.hash(runtimeType,_this.label,_this.semanticLabel,_this.onPressed,_this.icon,_this.disabled);
}

@override
String toString() {
  final _this = this as StratumBreadcrumbItem;
  return 'StratumBreadcrumbItem(label: ${_this.label}, semanticLabel: ${_this.semanticLabel}, onPressed: ${_this.onPressed}, icon: ${_this.icon}, disabled: ${_this.disabled})';
}


}

/// @nodoc
abstract mixin class $StratumBreadcrumbItemCopyWith<$Res>  {
  factory $StratumBreadcrumbItemCopyWith(StratumBreadcrumbItem value, $Res Function(StratumBreadcrumbItem) _then) = _$StratumBreadcrumbItemCopyWithImpl;
@useResult
$Res call({
 String? label, String? semanticLabel, VoidCallback? onPressed, Widget? icon, bool disabled
});




}
/// @nodoc
class _$StratumBreadcrumbItemCopyWithImpl<$Res>
    implements $StratumBreadcrumbItemCopyWith<$Res> {
  _$StratumBreadcrumbItemCopyWithImpl(this._self, this._then);

  final StratumBreadcrumbItem _self;
  final $Res Function(StratumBreadcrumbItem) _then;

/// Create a copy of StratumBreadcrumbItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? label = freezed,Object? semanticLabel = freezed,Object? onPressed = freezed,Object? icon = freezed,Object? disabled = null,}) {
  return _then(StratumBreadcrumbItem(
label: freezed == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String?,semanticLabel: freezed == semanticLabel ? _self.semanticLabel : semanticLabel // ignore: cast_nullable_to_non_nullable
as String?,onPressed: freezed == onPressed ? _self.onPressed : onPressed // ignore: cast_nullable_to_non_nullable
as VoidCallback?,icon: freezed == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as Widget?,disabled: null == disabled ? _self.disabled : disabled // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}



/// @nodoc


class _StratumBreadcrumbItem implements StratumBreadcrumbItem {
  const _StratumBreadcrumbItem({this.label, this.semanticLabel, this.onPressed, this.icon, this.disabled = false}): assert((label != null && label.length > 0) || (icon != null && semanticLabel != null && semanticLabel.length > 0), 'StratumBreadcrumbItem.label must not be empty, or an icon needs a semanticLabel');
  

@override final  String? label;
@override final  String? semanticLabel;
@override final  VoidCallback? onPressed;
@override final  Widget? icon;
@override@JsonKey() final  bool disabled;

/// Create a copy of StratumBreadcrumbItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StratumBreadcrumbItemCopyWith<_StratumBreadcrumbItem> get copyWith => __$StratumBreadcrumbItemCopyWithImpl<_StratumBreadcrumbItem>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StratumBreadcrumbItem&&(identical(other.label, label) || other.label == label)&&(identical(other.semanticLabel, semanticLabel) || other.semanticLabel == semanticLabel)&&(identical(other.onPressed, onPressed) || other.onPressed == onPressed)&&(identical(other.icon, icon) || other.icon == icon)&&(identical(other.disabled, disabled) || other.disabled == disabled));
}


@override
int get hashCode {
    return Object.hash(runtimeType,label,semanticLabel,onPressed,icon,disabled);
}

@override
String toString() {
    return 'StratumBreadcrumbItem(label: $label, semanticLabel: $semanticLabel, onPressed: $onPressed, icon: $icon, disabled: $disabled)';
}


}

/// @nodoc
abstract mixin class _$StratumBreadcrumbItemCopyWith<$Res> implements $StratumBreadcrumbItemCopyWith<$Res> {
  factory _$StratumBreadcrumbItemCopyWith(_StratumBreadcrumbItem value, $Res Function(_StratumBreadcrumbItem) _then) = __$StratumBreadcrumbItemCopyWithImpl;
@override @useResult
$Res call({
 String? label, String? semanticLabel, VoidCallback? onPressed, Widget? icon, bool disabled
});




}
/// @nodoc
class __$StratumBreadcrumbItemCopyWithImpl<$Res>
    implements _$StratumBreadcrumbItemCopyWith<$Res> {
  __$StratumBreadcrumbItemCopyWithImpl(this._self, this._then);

  final _StratumBreadcrumbItem _self;
  final $Res Function(_StratumBreadcrumbItem) _then;

/// Create a copy of StratumBreadcrumbItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? label = freezed,Object? semanticLabel = freezed,Object? onPressed = freezed,Object? icon = freezed,Object? disabled = null,}) {
  return _then(_StratumBreadcrumbItem(
label: freezed == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String?,semanticLabel: freezed == semanticLabel ? _self.semanticLabel : semanticLabel // ignore: cast_nullable_to_non_nullable
as String?,onPressed: freezed == onPressed ? _self.onPressed : onPressed // ignore: cast_nullable_to_non_nullable
as VoidCallback?,icon: freezed == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as Widget?,disabled: null == disabled ? _self.disabled : disabled // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
