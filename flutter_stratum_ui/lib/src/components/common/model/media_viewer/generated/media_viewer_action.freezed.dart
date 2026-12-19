// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../media_viewer_action.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MediaViewerAction {


/// Create a copy of MediaViewerAction
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MediaViewerActionCopyWith<MediaViewerAction> get copyWith => _$MediaViewerActionCopyWithImpl<MediaViewerAction>(this as MediaViewerAction, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MediaViewerAction;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MediaViewerAction&&(identical(other.icon, _this.icon) || other.icon == _this.icon)&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.onPressed, _this.onPressed) || other.onPressed == _this.onPressed));
}


@override
int get hashCode {
  final _this = this as MediaViewerAction;
  return Object.hash(runtimeType,_this.icon,_this.label,_this.onPressed);
}

@override
String toString() {
  final _this = this as MediaViewerAction;
  return 'MediaViewerAction(icon: ${_this.icon}, label: ${_this.label}, onPressed: ${_this.onPressed})';
}


}

/// @nodoc
abstract mixin class $MediaViewerActionCopyWith<$Res>  {
  factory $MediaViewerActionCopyWith(MediaViewerAction value, $Res Function(MediaViewerAction) _then) = _$MediaViewerActionCopyWithImpl;
@useResult
$Res call({
 IconData icon, String label, void Function(MediaViewerItem item) onPressed
});




}
/// @nodoc
class _$MediaViewerActionCopyWithImpl<$Res>
    implements $MediaViewerActionCopyWith<$Res> {
  _$MediaViewerActionCopyWithImpl(this._self, this._then);

  final MediaViewerAction _self;
  final $Res Function(MediaViewerAction) _then;

/// Create a copy of MediaViewerAction
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? icon = null,Object? label = null,Object? onPressed = null,}) {
  return _then(MediaViewerAction(
icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as IconData,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,onPressed: null == onPressed ? _self.onPressed : onPressed // ignore: cast_nullable_to_non_nullable
as void Function(MediaViewerItem item),
  ));
}

}



// dart format on
