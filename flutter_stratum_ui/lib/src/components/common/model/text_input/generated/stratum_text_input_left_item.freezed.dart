// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_text_input_left_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumTextInputLeftItem {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumTextInputLeftItem);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'StratumTextInputLeftItem()';
}


}

/// @nodoc
class $StratumTextInputLeftItemCopyWith<$Res>  {
$StratumTextInputLeftItemCopyWith(StratumTextInputLeftItem _, $Res Function(StratumTextInputLeftItem) __);
}



/// @nodoc


class StratumTextInputLeftIcon implements StratumTextInputLeftItem {
  const StratumTextInputLeftIcon({required this.icon, this.semanticLabel, this.onPressed}): assert(onPressed == null || (semanticLabel != null && semanticLabel.length > 0), 'An icon item with onPressed needs a semanticLabel');
  

 final  IconData icon;
 final  String? semanticLabel;
 final  VoidCallback? onPressed;

/// Create a copy of StratumTextInputLeftItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumTextInputLeftIconCopyWith<StratumTextInputLeftIcon> get copyWith => _$StratumTextInputLeftIconCopyWithImpl<StratumTextInputLeftIcon>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumTextInputLeftIcon&&(identical(other.icon, icon) || other.icon == icon)&&(identical(other.semanticLabel, semanticLabel) || other.semanticLabel == semanticLabel)&&(identical(other.onPressed, onPressed) || other.onPressed == onPressed));
}


@override
int get hashCode {
    return Object.hash(runtimeType,icon,semanticLabel,onPressed);
}

@override
String toString() {
    return 'StratumTextInputLeftItem.icon(icon: $icon, semanticLabel: $semanticLabel, onPressed: $onPressed)';
}


}

/// @nodoc
abstract mixin class $StratumTextInputLeftIconCopyWith<$Res> implements $StratumTextInputLeftItemCopyWith<$Res> {
  factory $StratumTextInputLeftIconCopyWith(StratumTextInputLeftIcon value, $Res Function(StratumTextInputLeftIcon) _then) = _$StratumTextInputLeftIconCopyWithImpl;
@useResult
$Res call({
 IconData icon, String? semanticLabel, VoidCallback? onPressed
});




}
/// @nodoc
class _$StratumTextInputLeftIconCopyWithImpl<$Res>
    implements $StratumTextInputLeftIconCopyWith<$Res> {
  _$StratumTextInputLeftIconCopyWithImpl(this._self, this._then);

  final StratumTextInputLeftIcon _self;
  final $Res Function(StratumTextInputLeftIcon) _then;

/// Create a copy of StratumTextInputLeftItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? icon = null,Object? semanticLabel = freezed,Object? onPressed = freezed,}) {
  return _then(StratumTextInputLeftIcon(
icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as IconData,semanticLabel: freezed == semanticLabel ? _self.semanticLabel : semanticLabel // ignore: cast_nullable_to_non_nullable
as String?,onPressed: freezed == onPressed ? _self.onPressed : onPressed // ignore: cast_nullable_to_non_nullable
as VoidCallback?,
  ));
}


}

/// @nodoc


class StratumTextInputLeftPrefix implements StratumTextInputLeftItem {
  const StratumTextInputLeftPrefix(this.text);
  

 final  String text;

/// Create a copy of StratumTextInputLeftItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumTextInputLeftPrefixCopyWith<StratumTextInputLeftPrefix> get copyWith => _$StratumTextInputLeftPrefixCopyWithImpl<StratumTextInputLeftPrefix>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumTextInputLeftPrefix&&(identical(other.text, text) || other.text == text));
}


@override
int get hashCode {
    return Object.hash(runtimeType,text);
}

@override
String toString() {
    return 'StratumTextInputLeftItem.prefix(text: $text)';
}


}

/// @nodoc
abstract mixin class $StratumTextInputLeftPrefixCopyWith<$Res> implements $StratumTextInputLeftItemCopyWith<$Res> {
  factory $StratumTextInputLeftPrefixCopyWith(StratumTextInputLeftPrefix value, $Res Function(StratumTextInputLeftPrefix) _then) = _$StratumTextInputLeftPrefixCopyWithImpl;
@useResult
$Res call({
 String text
});




}
/// @nodoc
class _$StratumTextInputLeftPrefixCopyWithImpl<$Res>
    implements $StratumTextInputLeftPrefixCopyWith<$Res> {
  _$StratumTextInputLeftPrefixCopyWithImpl(this._self, this._then);

  final StratumTextInputLeftPrefix _self;
  final $Res Function(StratumTextInputLeftPrefix) _then;

/// Create a copy of StratumTextInputLeftItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? text = null,}) {
  return _then(StratumTextInputLeftPrefix(
null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class StratumTextInputLeftDropdown implements StratumTextInputLeftItem {
  const StratumTextInputLeftDropdown(this.dropdown);
  

 final  Widget dropdown;

/// Create a copy of StratumTextInputLeftItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumTextInputLeftDropdownCopyWith<StratumTextInputLeftDropdown> get copyWith => _$StratumTextInputLeftDropdownCopyWithImpl<StratumTextInputLeftDropdown>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumTextInputLeftDropdown&&(identical(other.dropdown, dropdown) || other.dropdown == dropdown));
}


@override
int get hashCode {
    return Object.hash(runtimeType,dropdown);
}

@override
String toString() {
    return 'StratumTextInputLeftItem.dropdown(dropdown: $dropdown)';
}


}

/// @nodoc
abstract mixin class $StratumTextInputLeftDropdownCopyWith<$Res> implements $StratumTextInputLeftItemCopyWith<$Res> {
  factory $StratumTextInputLeftDropdownCopyWith(StratumTextInputLeftDropdown value, $Res Function(StratumTextInputLeftDropdown) _then) = _$StratumTextInputLeftDropdownCopyWithImpl;
@useResult
$Res call({
 Widget dropdown
});




}
/// @nodoc
class _$StratumTextInputLeftDropdownCopyWithImpl<$Res>
    implements $StratumTextInputLeftDropdownCopyWith<$Res> {
  _$StratumTextInputLeftDropdownCopyWithImpl(this._self, this._then);

  final StratumTextInputLeftDropdown _self;
  final $Res Function(StratumTextInputLeftDropdown) _then;

/// Create a copy of StratumTextInputLeftItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? dropdown = null,}) {
  return _then(StratumTextInputLeftDropdown(
null == dropdown ? _self.dropdown : dropdown // ignore: cast_nullable_to_non_nullable
as Widget,
  ));
}


}

// dart format on
