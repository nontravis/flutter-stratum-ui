// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_comment_data.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumCommentData {


/// Create a copy of StratumCommentData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumCommentDataCopyWith<StratumCommentData> get copyWith => _$StratumCommentDataCopyWithImpl<StratumCommentData>(this as StratumCommentData, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StratumCommentData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumCommentData&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.author, _this.author) || other.author == _this.author)&&(identical(other.body, _this.body) || other.body == _this.body)&&(identical(other.time, _this.time) || other.time == _this.time)&&(identical(other.avatar, _this.avatar) || other.avatar == _this.avatar)&&(identical(other.likeCount, _this.likeCount) || other.likeCount == _this.likeCount)&&(identical(other.dislikeCount, _this.dislikeCount) || other.dislikeCount == _this.dislikeCount)&&(identical(other.ownReaction, _this.ownReaction) || other.ownReaction == _this.ownReaction)&&(identical(other.edited, _this.edited) || other.edited == _this.edited)&&(identical(other.highlighted, _this.highlighted) || other.highlighted == _this.highlighted)&&(identical(other.isOwn, _this.isOwn) || other.isOwn == _this.isOwn)&&const DeepCollectionEquality().equals(other.replies, _this.replies)&&(identical(other.hiddenReplyCount, _this.hiddenReplyCount) || other.hiddenReplyCount == _this.hiddenReplyCount));
}


@override
int get hashCode {
  final _this = this as StratumCommentData;
  return Object.hash(runtimeType,_this.id,_this.author,_this.body,_this.time,_this.avatar,_this.likeCount,_this.dislikeCount,_this.ownReaction,_this.edited,_this.highlighted,_this.isOwn,const DeepCollectionEquality().hash(_this.replies),_this.hiddenReplyCount);
}

@override
String toString() {
  final _this = this as StratumCommentData;
  return 'StratumCommentData(id: ${_this.id}, author: ${_this.author}, body: ${_this.body}, time: ${_this.time}, avatar: ${_this.avatar}, likeCount: ${_this.likeCount}, dislikeCount: ${_this.dislikeCount}, ownReaction: ${_this.ownReaction}, edited: ${_this.edited}, highlighted: ${_this.highlighted}, isOwn: ${_this.isOwn}, replies: ${_this.replies}, hiddenReplyCount: ${_this.hiddenReplyCount})';
}


}

/// @nodoc
abstract mixin class $StratumCommentDataCopyWith<$Res>  {
  factory $StratumCommentDataCopyWith(StratumCommentData value, $Res Function(StratumCommentData) _then) = _$StratumCommentDataCopyWithImpl;
@useResult
$Res call({
 String id, String author, String body, DateTime time, ImageProvider<Object>? avatar, int likeCount, int dislikeCount, StratumCommentReaction? ownReaction, bool edited, bool highlighted, bool isOwn, List<StratumCommentData> replies, int hiddenReplyCount
});




}
/// @nodoc
class _$StratumCommentDataCopyWithImpl<$Res>
    implements $StratumCommentDataCopyWith<$Res> {
  _$StratumCommentDataCopyWithImpl(this._self, this._then);

  final StratumCommentData _self;
  final $Res Function(StratumCommentData) _then;

/// Create a copy of StratumCommentData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? author = null,Object? body = null,Object? time = null,Object? avatar = freezed,Object? likeCount = null,Object? dislikeCount = null,Object? ownReaction = freezed,Object? edited = null,Object? highlighted = null,Object? isOwn = null,Object? replies = null,Object? hiddenReplyCount = null,}) {
  return _then(StratumCommentData(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,author: null == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,time: null == time ? _self.time : time // ignore: cast_nullable_to_non_nullable
as DateTime,avatar: freezed == avatar ? _self.avatar : avatar // ignore: cast_nullable_to_non_nullable
as ImageProvider<Object>?,likeCount: null == likeCount ? _self.likeCount : likeCount // ignore: cast_nullable_to_non_nullable
as int,dislikeCount: null == dislikeCount ? _self.dislikeCount : dislikeCount // ignore: cast_nullable_to_non_nullable
as int,ownReaction: freezed == ownReaction ? _self.ownReaction : ownReaction // ignore: cast_nullable_to_non_nullable
as StratumCommentReaction?,edited: null == edited ? _self.edited : edited // ignore: cast_nullable_to_non_nullable
as bool,highlighted: null == highlighted ? _self.highlighted : highlighted // ignore: cast_nullable_to_non_nullable
as bool,isOwn: null == isOwn ? _self.isOwn : isOwn // ignore: cast_nullable_to_non_nullable
as bool,replies: null == replies ? _self.replies : replies // ignore: cast_nullable_to_non_nullable
as List<StratumCommentData>,hiddenReplyCount: null == hiddenReplyCount ? _self.hiddenReplyCount : hiddenReplyCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}



// dart format on
