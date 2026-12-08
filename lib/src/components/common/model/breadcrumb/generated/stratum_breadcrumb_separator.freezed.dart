// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_breadcrumb_separator.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumBreadcrumbSeparator {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumBreadcrumbSeparator);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'StratumBreadcrumbSeparator()';
}


}

/// @nodoc
class $StratumBreadcrumbSeparatorCopyWith<$Res>  {
$StratumBreadcrumbSeparatorCopyWith(StratumBreadcrumbSeparator _, $Res Function(StratumBreadcrumbSeparator) __);
}



/// @nodoc


class StratumBreadcrumbArrow implements StratumBreadcrumbSeparator {
  const StratumBreadcrumbArrow();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumBreadcrumbArrow);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'StratumBreadcrumbSeparator.arrow()';
}


}




/// @nodoc


class StratumBreadcrumbSlash implements StratumBreadcrumbSeparator {
  const StratumBreadcrumbSlash();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumBreadcrumbSlash);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'StratumBreadcrumbSeparator.slash()';
}


}




/// @nodoc


class StratumBreadcrumbText implements StratumBreadcrumbSeparator {
  const StratumBreadcrumbText(this.mark): assert(mark.length > 0, 'StratumBreadcrumbSeparator.mark must not be empty');
  

 final  String mark;

/// Create a copy of StratumBreadcrumbSeparator
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumBreadcrumbTextCopyWith<StratumBreadcrumbText> get copyWith => _$StratumBreadcrumbTextCopyWithImpl<StratumBreadcrumbText>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumBreadcrumbText&&(identical(other.mark, mark) || other.mark == mark));
}


@override
int get hashCode {
    return Object.hash(runtimeType,mark);
}

@override
String toString() {
    return 'StratumBreadcrumbSeparator.text(mark: $mark)';
}


}

/// @nodoc
abstract mixin class $StratumBreadcrumbTextCopyWith<$Res> implements $StratumBreadcrumbSeparatorCopyWith<$Res> {
  factory $StratumBreadcrumbTextCopyWith(StratumBreadcrumbText value, $Res Function(StratumBreadcrumbText) _then) = _$StratumBreadcrumbTextCopyWithImpl;
@useResult
$Res call({
 String mark
});




}
/// @nodoc
class _$StratumBreadcrumbTextCopyWithImpl<$Res>
    implements $StratumBreadcrumbTextCopyWith<$Res> {
  _$StratumBreadcrumbTextCopyWithImpl(this._self, this._then);

  final StratumBreadcrumbText _self;
  final $Res Function(StratumBreadcrumbText) _then;

/// Create a copy of StratumBreadcrumbSeparator
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? mark = null,}) {
  return _then(StratumBreadcrumbText(
null == mark ? _self.mark : mark // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
