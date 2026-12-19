// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../setting_layout_item_style.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SettingLayoutItemStyle {


/// Create a copy of SettingLayoutItemStyle
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SettingLayoutItemStyleCopyWith<SettingLayoutItemStyle> get copyWith => _$SettingLayoutItemStyleCopyWithImpl<SettingLayoutItemStyle>(this as SettingLayoutItemStyle, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SettingLayoutItemStyle;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SettingLayoutItemStyle&&(identical(other.row, _this.row) || other.row == _this.row)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.requiredMark, _this.requiredMark) || other.requiredMark == _this.requiredMark));
}


@override
int get hashCode {
  final _this = this as SettingLayoutItemStyle;
  return Object.hash(runtimeType,_this.row,_this.title,_this.description,_this.requiredMark);
}

@override
String toString() {
  final _this = this as SettingLayoutItemStyle;
  return 'SettingLayoutItemStyle(row: ${_this.row}, title: ${_this.title}, description: ${_this.description}, requiredMark: ${_this.requiredMark})';
}


}

/// @nodoc
abstract mixin class $SettingLayoutItemStyleCopyWith<$Res>  {
  factory $SettingLayoutItemStyleCopyWith(SettingLayoutItemStyle value, $Res Function(SettingLayoutItemStyle) _then) = _$SettingLayoutItemStyleCopyWithImpl;
@useResult
$Res call({
 WidgetStyle? row, TextStyle? title, TextStyle? description, TextStyle? requiredMark
});


$WidgetStyleCopyWith<$Res>? get row;

}
/// @nodoc
class _$SettingLayoutItemStyleCopyWithImpl<$Res>
    implements $SettingLayoutItemStyleCopyWith<$Res> {
  _$SettingLayoutItemStyleCopyWithImpl(this._self, this._then);

  final SettingLayoutItemStyle _self;
  final $Res Function(SettingLayoutItemStyle) _then;

/// Create a copy of SettingLayoutItemStyle
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? row = freezed,Object? title = freezed,Object? description = freezed,Object? requiredMark = freezed,}) {
  return _then(SettingLayoutItemStyle(
row: freezed == row ? _self.row : row // ignore: cast_nullable_to_non_nullable
as WidgetStyle?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as TextStyle?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as TextStyle?,requiredMark: freezed == requiredMark ? _self.requiredMark : requiredMark // ignore: cast_nullable_to_non_nullable
as TextStyle?,
  ));
}
/// Create a copy of SettingLayoutItemStyle
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WidgetStyleCopyWith<$Res>? get row {
    if (_self.row == null) {
    return null;
  }

  return $WidgetStyleCopyWith<$Res>(_self.row!, (value) {
    return _then(_self.copyWith(row: value));
  });
}
}



// dart format on
