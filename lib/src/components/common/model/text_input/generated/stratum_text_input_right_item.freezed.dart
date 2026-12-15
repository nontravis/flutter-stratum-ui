// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_text_input_right_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumTextInputRightItem {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumTextInputRightItem);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'StratumTextInputRightItem()';
}


}

/// @nodoc
class $StratumTextInputRightItemCopyWith<$Res>  {
$StratumTextInputRightItemCopyWith(StratumTextInputRightItem _, $Res Function(StratumTextInputRightItem) __);
}



/// @nodoc


class StratumTextInputRightIcon implements StratumTextInputRightItem {
  const StratumTextInputRightIcon({required this.icon, this.semanticLabel, this.onPressed}): assert(onPressed == null || (semanticLabel != null && semanticLabel.length > 0), 'An icon item with onPressed needs a semanticLabel');
  

 final  IconData icon;
 final  String? semanticLabel;
 final  VoidCallback? onPressed;

/// Create a copy of StratumTextInputRightItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumTextInputRightIconCopyWith<StratumTextInputRightIcon> get copyWith => _$StratumTextInputRightIconCopyWithImpl<StratumTextInputRightIcon>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumTextInputRightIcon&&(identical(other.icon, icon) || other.icon == icon)&&(identical(other.semanticLabel, semanticLabel) || other.semanticLabel == semanticLabel)&&(identical(other.onPressed, onPressed) || other.onPressed == onPressed));
}


@override
int get hashCode {
    return Object.hash(runtimeType,icon,semanticLabel,onPressed);
}

@override
String toString() {
    return 'StratumTextInputRightItem.icon(icon: $icon, semanticLabel: $semanticLabel, onPressed: $onPressed)';
}


}

/// @nodoc
abstract mixin class $StratumTextInputRightIconCopyWith<$Res> implements $StratumTextInputRightItemCopyWith<$Res> {
  factory $StratumTextInputRightIconCopyWith(StratumTextInputRightIcon value, $Res Function(StratumTextInputRightIcon) _then) = _$StratumTextInputRightIconCopyWithImpl;
@useResult
$Res call({
 IconData icon, String? semanticLabel, VoidCallback? onPressed
});




}
/// @nodoc
class _$StratumTextInputRightIconCopyWithImpl<$Res>
    implements $StratumTextInputRightIconCopyWith<$Res> {
  _$StratumTextInputRightIconCopyWithImpl(this._self, this._then);

  final StratumTextInputRightIcon _self;
  final $Res Function(StratumTextInputRightIcon) _then;

/// Create a copy of StratumTextInputRightItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? icon = null,Object? semanticLabel = freezed,Object? onPressed = freezed,}) {
  return _then(StratumTextInputRightIcon(
icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as IconData,semanticLabel: freezed == semanticLabel ? _self.semanticLabel : semanticLabel // ignore: cast_nullable_to_non_nullable
as String?,onPressed: freezed == onPressed ? _self.onPressed : onPressed // ignore: cast_nullable_to_non_nullable
as VoidCallback?,
  ));
}


}

/// @nodoc


class StratumTextInputRightSuffix implements StratumTextInputRightItem {
  const StratumTextInputRightSuffix(this.text);
  

 final  String text;

/// Create a copy of StratumTextInputRightItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumTextInputRightSuffixCopyWith<StratumTextInputRightSuffix> get copyWith => _$StratumTextInputRightSuffixCopyWithImpl<StratumTextInputRightSuffix>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumTextInputRightSuffix&&(identical(other.text, text) || other.text == text));
}


@override
int get hashCode {
    return Object.hash(runtimeType,text);
}

@override
String toString() {
    return 'StratumTextInputRightItem.suffix(text: $text)';
}


}

/// @nodoc
abstract mixin class $StratumTextInputRightSuffixCopyWith<$Res> implements $StratumTextInputRightItemCopyWith<$Res> {
  factory $StratumTextInputRightSuffixCopyWith(StratumTextInputRightSuffix value, $Res Function(StratumTextInputRightSuffix) _then) = _$StratumTextInputRightSuffixCopyWithImpl;
@useResult
$Res call({
 String text
});




}
/// @nodoc
class _$StratumTextInputRightSuffixCopyWithImpl<$Res>
    implements $StratumTextInputRightSuffixCopyWith<$Res> {
  _$StratumTextInputRightSuffixCopyWithImpl(this._self, this._then);

  final StratumTextInputRightSuffix _self;
  final $Res Function(StratumTextInputRightSuffix) _then;

/// Create a copy of StratumTextInputRightItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? text = null,}) {
  return _then(StratumTextInputRightSuffix(
null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class StratumTextInputRightButton implements StratumTextInputRightItem {
  const StratumTextInputRightButton({required this.label, required this.onPressed}): assert(label.length > 0, 'A button item needs a label');
  

 final  String label;
 final  VoidCallback? onPressed;

/// Create a copy of StratumTextInputRightItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumTextInputRightButtonCopyWith<StratumTextInputRightButton> get copyWith => _$StratumTextInputRightButtonCopyWithImpl<StratumTextInputRightButton>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumTextInputRightButton&&(identical(other.label, label) || other.label == label)&&(identical(other.onPressed, onPressed) || other.onPressed == onPressed));
}


@override
int get hashCode {
    return Object.hash(runtimeType,label,onPressed);
}

@override
String toString() {
    return 'StratumTextInputRightItem.button(label: $label, onPressed: $onPressed)';
}


}

/// @nodoc
abstract mixin class $StratumTextInputRightButtonCopyWith<$Res> implements $StratumTextInputRightItemCopyWith<$Res> {
  factory $StratumTextInputRightButtonCopyWith(StratumTextInputRightButton value, $Res Function(StratumTextInputRightButton) _then) = _$StratumTextInputRightButtonCopyWithImpl;
@useResult
$Res call({
 String label, VoidCallback? onPressed
});




}
/// @nodoc
class _$StratumTextInputRightButtonCopyWithImpl<$Res>
    implements $StratumTextInputRightButtonCopyWith<$Res> {
  _$StratumTextInputRightButtonCopyWithImpl(this._self, this._then);

  final StratumTextInputRightButton _self;
  final $Res Function(StratumTextInputRightButton) _then;

/// Create a copy of StratumTextInputRightItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? label = null,Object? onPressed = freezed,}) {
  return _then(StratumTextInputRightButton(
label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,onPressed: freezed == onPressed ? _self.onPressed : onPressed // ignore: cast_nullable_to_non_nullable
as VoidCallback?,
  ));
}


}

/// @nodoc


class StratumTextInputRightDropdown implements StratumTextInputRightItem {
  const StratumTextInputRightDropdown(this.dropdown);
  

 final  Widget dropdown;

/// Create a copy of StratumTextInputRightItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumTextInputRightDropdownCopyWith<StratumTextInputRightDropdown> get copyWith => _$StratumTextInputRightDropdownCopyWithImpl<StratumTextInputRightDropdown>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumTextInputRightDropdown&&(identical(other.dropdown, dropdown) || other.dropdown == dropdown));
}


@override
int get hashCode {
    return Object.hash(runtimeType,dropdown);
}

@override
String toString() {
    return 'StratumTextInputRightItem.dropdown(dropdown: $dropdown)';
}


}

/// @nodoc
abstract mixin class $StratumTextInputRightDropdownCopyWith<$Res> implements $StratumTextInputRightItemCopyWith<$Res> {
  factory $StratumTextInputRightDropdownCopyWith(StratumTextInputRightDropdown value, $Res Function(StratumTextInputRightDropdown) _then) = _$StratumTextInputRightDropdownCopyWithImpl;
@useResult
$Res call({
 Widget dropdown
});




}
/// @nodoc
class _$StratumTextInputRightDropdownCopyWithImpl<$Res>
    implements $StratumTextInputRightDropdownCopyWith<$Res> {
  _$StratumTextInputRightDropdownCopyWithImpl(this._self, this._then);

  final StratumTextInputRightDropdown _self;
  final $Res Function(StratumTextInputRightDropdown) _then;

/// Create a copy of StratumTextInputRightItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? dropdown = null,}) {
  return _then(StratumTextInputRightDropdown(
null == dropdown ? _self.dropdown : dropdown // ignore: cast_nullable_to_non_nullable
as Widget,
  ));
}


}

// dart format on
