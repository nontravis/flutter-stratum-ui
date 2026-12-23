// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../media_viewer_action_outcome.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MediaViewerActionOutcome {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MediaViewerActionOutcome);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'MediaViewerActionOutcome()';
}


}

/// @nodoc
class $MediaViewerActionOutcomeCopyWith<$Res>  {
$MediaViewerActionOutcomeCopyWith(MediaViewerActionOutcome _, $Res Function(MediaViewerActionOutcome) __);
}



/// @nodoc


class MediaViewerActionDone implements MediaViewerActionOutcome {
  const MediaViewerActionDone();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MediaViewerActionDone);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'MediaViewerActionOutcome.done()';
}


}




/// @nodoc


class MediaViewerActionCancelled implements MediaViewerActionOutcome {
  const MediaViewerActionCancelled();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MediaViewerActionCancelled);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'MediaViewerActionOutcome.cancelled()';
}


}




/// @nodoc


class MediaViewerActionFailed implements MediaViewerActionOutcome {
  const MediaViewerActionFailed(this.error);
  

 final  Object error;

/// Create a copy of MediaViewerActionOutcome
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MediaViewerActionFailedCopyWith<MediaViewerActionFailed> get copyWith => _$MediaViewerActionFailedCopyWithImpl<MediaViewerActionFailed>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MediaViewerActionFailed&&const DeepCollectionEquality().equals(other.error, error));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(error));
}

@override
String toString() {
    return 'MediaViewerActionOutcome.failed(error: $error)';
}


}

/// @nodoc
abstract mixin class $MediaViewerActionFailedCopyWith<$Res> implements $MediaViewerActionOutcomeCopyWith<$Res> {
  factory $MediaViewerActionFailedCopyWith(MediaViewerActionFailed value, $Res Function(MediaViewerActionFailed) _then) = _$MediaViewerActionFailedCopyWithImpl;
@useResult
$Res call({
 Object error
});




}
/// @nodoc
class _$MediaViewerActionFailedCopyWithImpl<$Res>
    implements $MediaViewerActionFailedCopyWith<$Res> {
  _$MediaViewerActionFailedCopyWithImpl(this._self, this._then);

  final MediaViewerActionFailed _self;
  final $Res Function(MediaViewerActionFailed) _then;

/// Create a copy of MediaViewerActionOutcome
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? error = null,}) {
  return _then(MediaViewerActionFailed(
null == error ? _self.error : error ,
  ));
}


}

/// @nodoc


class MediaViewerActionUnsupported implements MediaViewerActionOutcome {
  const MediaViewerActionUnsupported();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MediaViewerActionUnsupported);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'MediaViewerActionOutcome.unsupported()';
}


}




/// @nodoc


class MediaViewerActionNoApp implements MediaViewerActionOutcome {
  const MediaViewerActionNoApp();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MediaViewerActionNoApp);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'MediaViewerActionOutcome.noApp()';
}


}




// dart format on
