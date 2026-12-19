// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../link_run.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LinkRun {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is LinkRun);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'LinkRun()';
}


}

/// @nodoc
class $LinkRunCopyWith<$Res>  {
$LinkRunCopyWith(LinkRun _, $Res Function(LinkRun) __);
}



/// @nodoc


class LinkTextRun implements LinkRun {
  const LinkTextRun(this.text);
  

 final  String text;

/// Create a copy of LinkRun
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LinkTextRunCopyWith<LinkTextRun> get copyWith => _$LinkTextRunCopyWithImpl<LinkTextRun>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is LinkTextRun&&(identical(other.text, text) || other.text == text));
}


@override
int get hashCode {
    return Object.hash(runtimeType,text);
}

@override
String toString() {
    return 'LinkRun.text(text: $text)';
}


}

/// @nodoc
abstract mixin class $LinkTextRunCopyWith<$Res> implements $LinkRunCopyWith<$Res> {
  factory $LinkTextRunCopyWith(LinkTextRun value, $Res Function(LinkTextRun) _then) = _$LinkTextRunCopyWithImpl;
@useResult
$Res call({
 String text
});




}
/// @nodoc
class _$LinkTextRunCopyWithImpl<$Res>
    implements $LinkTextRunCopyWith<$Res> {
  _$LinkTextRunCopyWithImpl(this._self, this._then);

  final LinkTextRun _self;
  final $Res Function(LinkTextRun) _then;

/// Create a copy of LinkRun
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? text = null,}) {
  return _then(LinkTextRun(
null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class LinkAddressRun implements LinkRun {
  const LinkAddressRun({required this.label, required this.uri});
  

 final  String label;
 final  Uri uri;

/// Create a copy of LinkRun
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LinkAddressRunCopyWith<LinkAddressRun> get copyWith => _$LinkAddressRunCopyWithImpl<LinkAddressRun>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is LinkAddressRun&&(identical(other.label, label) || other.label == label)&&(identical(other.uri, uri) || other.uri == uri));
}


@override
int get hashCode {
    return Object.hash(runtimeType,label,uri);
}

@override
String toString() {
    return 'LinkRun.link(label: $label, uri: $uri)';
}


}

/// @nodoc
abstract mixin class $LinkAddressRunCopyWith<$Res> implements $LinkRunCopyWith<$Res> {
  factory $LinkAddressRunCopyWith(LinkAddressRun value, $Res Function(LinkAddressRun) _then) = _$LinkAddressRunCopyWithImpl;
@useResult
$Res call({
 String label, Uri uri
});




}
/// @nodoc
class _$LinkAddressRunCopyWithImpl<$Res>
    implements $LinkAddressRunCopyWith<$Res> {
  _$LinkAddressRunCopyWithImpl(this._self, this._then);

  final LinkAddressRun _self;
  final $Res Function(LinkAddressRun) _then;

/// Create a copy of LinkRun
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? label = null,Object? uri = null,}) {
  return _then(LinkAddressRun(
label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,uri: null == uri ? _self.uri : uri // ignore: cast_nullable_to_non_nullable
as Uri,
  ));
}


}

// dart format on
