// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../comment_row_key.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CommentRowKey {


/// Create a copy of CommentRowKey
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CommentRowKeyCopyWith<CommentRowKey> get copyWith => _$CommentRowKeyCopyWithImpl<CommentRowKey>(this as CommentRowKey, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CommentRowKey;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CommentRowKey&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&const DeepCollectionEquality().equals(other.ids, _this.ids));
}


@override
int get hashCode {
  final _this = this as CommentRowKey;
  return Object.hash(runtimeType,_this.kind,const DeepCollectionEquality().hash(_this.ids));
}

@override
String toString() {
  final _this = this as CommentRowKey;
  return 'CommentRowKey(kind: ${_this.kind}, ids: ${_this.ids})';
}


}

/// @nodoc
abstract mixin class $CommentRowKeyCopyWith<$Res>  {
  factory $CommentRowKeyCopyWith(CommentRowKey value, $Res Function(CommentRowKey) _then) = _$CommentRowKeyCopyWithImpl;
@useResult
$Res call({
 CommentRowKind kind, List<String> ids
});




}
/// @nodoc
class _$CommentRowKeyCopyWithImpl<$Res>
    implements $CommentRowKeyCopyWith<$Res> {
  _$CommentRowKeyCopyWithImpl(this._self, this._then);

  final CommentRowKey _self;
  final $Res Function(CommentRowKey) _then;

/// Create a copy of CommentRowKey
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kind = null,Object? ids = null,}) {
  return _then(CommentRowKey(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as CommentRowKind,ids: null == ids ? _self.ids : ids // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}



// dart format on
