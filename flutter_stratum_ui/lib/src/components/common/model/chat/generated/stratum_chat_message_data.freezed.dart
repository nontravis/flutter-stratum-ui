// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_chat_message_data.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumChatMessageData {

/// What tells this message from the others of the same chat; it never
/// changes while the message lives.
 String get id;/// Who wrote the message.
 StratumChatUser get author;/// When the message was sent.
 DateTime get time;/// The words of the message; null for a message of attachments alone.
 String? get text;/// How far the message the current user sent has got; null for a message
/// of someone else.
 StratumChatSendStatus? get status;/// The pictures and files of the message.
 List<StratumChatAttachment> get attachments;/// The id of the message this one answers; null when it answers none.
 String? get replyTo;/// The emoji on the message.
 List<StratumChatReaction> get reactions;/// When the author last edited the message; null when never.
 DateTime? get editedAt;/// Whether the author deleted the message; it then shows the deleted word.
 bool get deleted;/// Whether the words are still arriving.
 bool get streaming;/// Whether an AI assistant wrote the message; it shows as markdown with
/// the copy and regenerate bar.
 bool get isAssistant;
/// Create a copy of StratumChatMessageData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumChatMessageDataCopyWith<StratumChatMessageData> get copyWith => _$StratumChatMessageDataCopyWithImpl<StratumChatMessageData>(this as StratumChatMessageData, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StratumChatMessageData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumChatMessageData&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.author, _this.author) || other.author == _this.author)&&(identical(other.time, _this.time) || other.time == _this.time)&&(identical(other.text, _this.text) || other.text == _this.text)&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.attachments, _this.attachments)&&(identical(other.replyTo, _this.replyTo) || other.replyTo == _this.replyTo)&&const DeepCollectionEquality().equals(other.reactions, _this.reactions)&&(identical(other.editedAt, _this.editedAt) || other.editedAt == _this.editedAt)&&(identical(other.deleted, _this.deleted) || other.deleted == _this.deleted)&&(identical(other.streaming, _this.streaming) || other.streaming == _this.streaming)&&(identical(other.isAssistant, _this.isAssistant) || other.isAssistant == _this.isAssistant));
}


@override
int get hashCode {
  final _this = this as StratumChatMessageData;
  return Object.hash(runtimeType,_this.id,_this.author,_this.time,_this.text,_this.status,const DeepCollectionEquality().hash(_this.attachments),_this.replyTo,const DeepCollectionEquality().hash(_this.reactions),_this.editedAt,_this.deleted,_this.streaming,_this.isAssistant);
}

@override
String toString() {
  final _this = this as StratumChatMessageData;
  return 'StratumChatMessageData(id: ${_this.id}, author: ${_this.author}, time: ${_this.time}, text: ${_this.text}, status: ${_this.status}, attachments: ${_this.attachments}, replyTo: ${_this.replyTo}, reactions: ${_this.reactions}, editedAt: ${_this.editedAt}, deleted: ${_this.deleted}, streaming: ${_this.streaming}, isAssistant: ${_this.isAssistant})';
}


}

/// @nodoc
abstract mixin class $StratumChatMessageDataCopyWith<$Res>  {
  factory $StratumChatMessageDataCopyWith(StratumChatMessageData value, $Res Function(StratumChatMessageData) _then) = _$StratumChatMessageDataCopyWithImpl;
@useResult
$Res call({
 String id, StratumChatUser author, DateTime time, String? text, StratumChatSendStatus? status, List<StratumChatAttachment> attachments, String? replyTo, List<StratumChatReaction> reactions, DateTime? editedAt, bool deleted, bool streaming, bool isAssistant
});


$StratumChatUserCopyWith<$Res> get author;

}
/// @nodoc
class _$StratumChatMessageDataCopyWithImpl<$Res>
    implements $StratumChatMessageDataCopyWith<$Res> {
  _$StratumChatMessageDataCopyWithImpl(this._self, this._then);

  final StratumChatMessageData _self;
  final $Res Function(StratumChatMessageData) _then;

/// Create a copy of StratumChatMessageData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? author = null,Object? time = null,Object? text = freezed,Object? status = freezed,Object? attachments = null,Object? replyTo = freezed,Object? reactions = null,Object? editedAt = freezed,Object? deleted = null,Object? streaming = null,Object? isAssistant = null,}) {
  return _then(StratumChatMessageData(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,author: null == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as StratumChatUser,time: null == time ? _self.time : time // ignore: cast_nullable_to_non_nullable
as DateTime,text: freezed == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StratumChatSendStatus?,attachments: null == attachments ? _self.attachments : attachments // ignore: cast_nullable_to_non_nullable
as List<StratumChatAttachment>,replyTo: freezed == replyTo ? _self.replyTo : replyTo // ignore: cast_nullable_to_non_nullable
as String?,reactions: null == reactions ? _self.reactions : reactions // ignore: cast_nullable_to_non_nullable
as List<StratumChatReaction>,editedAt: freezed == editedAt ? _self.editedAt : editedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,deleted: null == deleted ? _self.deleted : deleted // ignore: cast_nullable_to_non_nullable
as bool,streaming: null == streaming ? _self.streaming : streaming // ignore: cast_nullable_to_non_nullable
as bool,isAssistant: null == isAssistant ? _self.isAssistant : isAssistant // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of StratumChatMessageData
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StratumChatUserCopyWith<$Res> get author {
  
  return $StratumChatUserCopyWith<$Res>(_self.author, (value) {
    return _then(_self.copyWith(author: value));
  });
}
}



/// @nodoc


class _StratumChatMessageData implements StratumChatMessageData {
  const _StratumChatMessageData({required this.id, required this.author, required this.time, this.text, this.status,  List<StratumChatAttachment> attachments = const <StratumChatAttachment>[], this.replyTo,  List<StratumChatReaction> reactions = const <StratumChatReaction>[], this.editedAt, this.deleted = false, this.streaming = false, this.isAssistant = false}): _attachments = attachments,_reactions = reactions;
  

/// What tells this message from the others of the same chat; it never
/// changes while the message lives.
@override final  String id;
/// Who wrote the message.
@override final  StratumChatUser author;
/// When the message was sent.
@override final  DateTime time;
/// The words of the message; null for a message of attachments alone.
@override final  String? text;
/// How far the message the current user sent has got; null for a message
/// of someone else.
@override final  StratumChatSendStatus? status;
/// The pictures and files of the message.
 final  List<StratumChatAttachment> _attachments;
/// The pictures and files of the message.
@override@JsonKey() List<StratumChatAttachment> get attachments {
  if (_attachments is EqualUnmodifiableListView) return _attachments;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_attachments);
}

/// The id of the message this one answers; null when it answers none.
@override final  String? replyTo;
/// The emoji on the message.
 final  List<StratumChatReaction> _reactions;
/// The emoji on the message.
@override@JsonKey() List<StratumChatReaction> get reactions {
  if (_reactions is EqualUnmodifiableListView) return _reactions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_reactions);
}

/// When the author last edited the message; null when never.
@override final  DateTime? editedAt;
/// Whether the author deleted the message; it then shows the deleted word.
@override@JsonKey() final  bool deleted;
/// Whether the words are still arriving.
@override@JsonKey() final  bool streaming;
/// Whether an AI assistant wrote the message; it shows as markdown with
/// the copy and regenerate bar.
@override@JsonKey() final  bool isAssistant;

/// Create a copy of StratumChatMessageData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StratumChatMessageDataCopyWith<_StratumChatMessageData> get copyWith => __$StratumChatMessageDataCopyWithImpl<_StratumChatMessageData>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StratumChatMessageData&&(identical(other.id, id) || other.id == id)&&(identical(other.author, author) || other.author == author)&&(identical(other.time, time) || other.time == time)&&(identical(other.text, text) || other.text == text)&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.attachments, _attachments)&&(identical(other.replyTo, replyTo) || other.replyTo == replyTo)&&const DeepCollectionEquality().equals(other.reactions, _reactions)&&(identical(other.editedAt, editedAt) || other.editedAt == editedAt)&&(identical(other.deleted, deleted) || other.deleted == deleted)&&(identical(other.streaming, streaming) || other.streaming == streaming)&&(identical(other.isAssistant, isAssistant) || other.isAssistant == isAssistant));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,author,time,text,status,const DeepCollectionEquality().hash(_attachments),replyTo,const DeepCollectionEquality().hash(_reactions),editedAt,deleted,streaming,isAssistant);
}

@override
String toString() {
    return 'StratumChatMessageData(id: $id, author: $author, time: $time, text: $text, status: $status, attachments: $attachments, replyTo: $replyTo, reactions: $reactions, editedAt: $editedAt, deleted: $deleted, streaming: $streaming, isAssistant: $isAssistant)';
}


}

/// @nodoc
abstract mixin class _$StratumChatMessageDataCopyWith<$Res> implements $StratumChatMessageDataCopyWith<$Res> {
  factory _$StratumChatMessageDataCopyWith(_StratumChatMessageData value, $Res Function(_StratumChatMessageData) _then) = __$StratumChatMessageDataCopyWithImpl;
@override @useResult
$Res call({
 String id, StratumChatUser author, DateTime time, String? text, StratumChatSendStatus? status, List<StratumChatAttachment> attachments, String? replyTo, List<StratumChatReaction> reactions, DateTime? editedAt, bool deleted, bool streaming, bool isAssistant
});


@override $StratumChatUserCopyWith<$Res> get author;

}
/// @nodoc
class __$StratumChatMessageDataCopyWithImpl<$Res>
    implements _$StratumChatMessageDataCopyWith<$Res> {
  __$StratumChatMessageDataCopyWithImpl(this._self, this._then);

  final _StratumChatMessageData _self;
  final $Res Function(_StratumChatMessageData) _then;

/// Create a copy of StratumChatMessageData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? author = null,Object? time = null,Object? text = freezed,Object? status = freezed,Object? attachments = null,Object? replyTo = freezed,Object? reactions = null,Object? editedAt = freezed,Object? deleted = null,Object? streaming = null,Object? isAssistant = null,}) {
  return _then(_StratumChatMessageData(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,author: null == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as StratumChatUser,time: null == time ? _self.time : time // ignore: cast_nullable_to_non_nullable
as DateTime,text: freezed == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as StratumChatSendStatus?,attachments: null == attachments ? _self._attachments : attachments // ignore: cast_nullable_to_non_nullable
as List<StratumChatAttachment>,replyTo: freezed == replyTo ? _self.replyTo : replyTo // ignore: cast_nullable_to_non_nullable
as String?,reactions: null == reactions ? _self._reactions : reactions // ignore: cast_nullable_to_non_nullable
as List<StratumChatReaction>,editedAt: freezed == editedAt ? _self.editedAt : editedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,deleted: null == deleted ? _self.deleted : deleted // ignore: cast_nullable_to_non_nullable
as bool,streaming: null == streaming ? _self.streaming : streaming // ignore: cast_nullable_to_non_nullable
as bool,isAssistant: null == isAssistant ? _self.isAssistant : isAssistant // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of StratumChatMessageData
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StratumChatUserCopyWith<$Res> get author {
  
  return $StratumChatUserCopyWith<$Res>(_self.author, (value) {
    return _then(_self.copyWith(author: value));
  });
}
}

// dart format on
