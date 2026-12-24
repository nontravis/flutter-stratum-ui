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





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MediaViewerAction);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'MediaViewerAction()';
}


}

/// @nodoc
class $MediaViewerActionCopyWith<$Res>  {
$MediaViewerActionCopyWith(MediaViewerAction _, $Res Function(MediaViewerAction) __);
}



/// @nodoc


class MediaViewerAppAction extends MediaViewerAction {
  const MediaViewerAppAction({required this.icon, required this.label, required this.onPressed}): super._();
  

/// The button's icon.
 final  IconData icon;
/// The button's name on screen and to a screen reader.
 final  String label;
/// Runs with the item in view.
 final  void Function(MediaViewerItem item) onPressed;

/// Create a copy of MediaViewerAction
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MediaViewerAppActionCopyWith<MediaViewerAppAction> get copyWith => _$MediaViewerAppActionCopyWithImpl<MediaViewerAppAction>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MediaViewerAppAction&&(identical(other.icon, icon) || other.icon == icon)&&(identical(other.label, label) || other.label == label)&&(identical(other.onPressed, onPressed) || other.onPressed == onPressed));
}


@override
int get hashCode {
    return Object.hash(runtimeType,icon,label,onPressed);
}

@override
String toString() {
    return 'MediaViewerAction(icon: $icon, label: $label, onPressed: $onPressed)';
}


}

/// @nodoc
abstract mixin class $MediaViewerAppActionCopyWith<$Res> implements $MediaViewerActionCopyWith<$Res> {
  factory $MediaViewerAppActionCopyWith(MediaViewerAppAction value, $Res Function(MediaViewerAppAction) _then) = _$MediaViewerAppActionCopyWithImpl;
@useResult
$Res call({
 IconData icon, String label, void Function(MediaViewerItem item) onPressed
});




}
/// @nodoc
class _$MediaViewerAppActionCopyWithImpl<$Res>
    implements $MediaViewerAppActionCopyWith<$Res> {
  _$MediaViewerAppActionCopyWithImpl(this._self, this._then);

  final MediaViewerAppAction _self;
  final $Res Function(MediaViewerAppAction) _then;

/// Create a copy of MediaViewerAction
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? icon = null,Object? label = null,Object? onPressed = null,}) {
  return _then(MediaViewerAppAction(
icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as IconData,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,onPressed: null == onPressed ? _self.onPressed : onPressed // ignore: cast_nullable_to_non_nullable
as void Function(MediaViewerItem item),
  ));
}


}

/// @nodoc


class MediaViewerReadyEntry extends MediaViewerAction {
  const MediaViewerReadyEntry(this.action): super._();
  

 final  MediaViewerReadyAction action;

/// Create a copy of MediaViewerAction
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MediaViewerReadyEntryCopyWith<MediaViewerReadyEntry> get copyWith => _$MediaViewerReadyEntryCopyWithImpl<MediaViewerReadyEntry>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MediaViewerReadyEntry&&(identical(other.action, action) || other.action == action));
}


@override
int get hashCode {
    return Object.hash(runtimeType,action);
}

@override
String toString() {
    return 'MediaViewerAction.ready(action: $action)';
}


}

/// @nodoc
abstract mixin class $MediaViewerReadyEntryCopyWith<$Res> implements $MediaViewerActionCopyWith<$Res> {
  factory $MediaViewerReadyEntryCopyWith(MediaViewerReadyEntry value, $Res Function(MediaViewerReadyEntry) _then) = _$MediaViewerReadyEntryCopyWithImpl;
@useResult
$Res call({
 MediaViewerReadyAction action
});




}
/// @nodoc
class _$MediaViewerReadyEntryCopyWithImpl<$Res>
    implements $MediaViewerReadyEntryCopyWith<$Res> {
  _$MediaViewerReadyEntryCopyWithImpl(this._self, this._then);

  final MediaViewerReadyEntry _self;
  final $Res Function(MediaViewerReadyEntry) _then;

/// Create a copy of MediaViewerAction
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? action = null,}) {
  return _then(MediaViewerReadyEntry(
null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as MediaViewerReadyAction,
  ));
}


}

// dart format on
