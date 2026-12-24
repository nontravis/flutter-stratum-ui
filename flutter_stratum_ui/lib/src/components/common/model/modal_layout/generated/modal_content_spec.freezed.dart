// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../modal_content_spec.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ModalContentSpec {

 bool get isAlertDialog; String get name; String? get description; bool get dismissOnTapOutside; bool get loading; String? get loadingLabel; bool get showLoadingLabel;
/// Create a copy of ModalContentSpec
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ModalContentSpecCopyWith<ModalContentSpec> get copyWith => _$ModalContentSpecCopyWithImpl<ModalContentSpec>(this as ModalContentSpec, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ModalContentSpec;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ModalContentSpec&&(identical(other.isAlertDialog, _this.isAlertDialog) || other.isAlertDialog == _this.isAlertDialog)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.dismissOnTapOutside, _this.dismissOnTapOutside) || other.dismissOnTapOutside == _this.dismissOnTapOutside)&&(identical(other.loading, _this.loading) || other.loading == _this.loading)&&(identical(other.loadingLabel, _this.loadingLabel) || other.loadingLabel == _this.loadingLabel)&&(identical(other.showLoadingLabel, _this.showLoadingLabel) || other.showLoadingLabel == _this.showLoadingLabel));
}


@override
int get hashCode {
  final _this = this as ModalContentSpec;
  return Object.hash(runtimeType,_this.isAlertDialog,_this.name,_this.description,_this.dismissOnTapOutside,_this.loading,_this.loadingLabel,_this.showLoadingLabel);
}

@override
String toString() {
  final _this = this as ModalContentSpec;
  return 'ModalContentSpec(isAlertDialog: ${_this.isAlertDialog}, name: ${_this.name}, description: ${_this.description}, dismissOnTapOutside: ${_this.dismissOnTapOutside}, loading: ${_this.loading}, loadingLabel: ${_this.loadingLabel}, showLoadingLabel: ${_this.showLoadingLabel})';
}


}

/// @nodoc
abstract mixin class $ModalContentSpecCopyWith<$Res>  {
  factory $ModalContentSpecCopyWith(ModalContentSpec value, $Res Function(ModalContentSpec) _then) = _$ModalContentSpecCopyWithImpl;
@useResult
$Res call({
 bool isAlertDialog, String name, String? description, bool dismissOnTapOutside, bool loading, String? loadingLabel, bool showLoadingLabel
});




}
/// @nodoc
class _$ModalContentSpecCopyWithImpl<$Res>
    implements $ModalContentSpecCopyWith<$Res> {
  _$ModalContentSpecCopyWithImpl(this._self, this._then);

  final ModalContentSpec _self;
  final $Res Function(ModalContentSpec) _then;

/// Create a copy of ModalContentSpec
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? isAlertDialog = null,Object? name = null,Object? description = freezed,Object? dismissOnTapOutside = null,Object? loading = null,Object? loadingLabel = freezed,Object? showLoadingLabel = null,}) {
  return _then(ModalContentSpec(
isAlertDialog: null == isAlertDialog ? _self.isAlertDialog : isAlertDialog // ignore: cast_nullable_to_non_nullable
as bool,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,dismissOnTapOutside: null == dismissOnTapOutside ? _self.dismissOnTapOutside : dismissOnTapOutside // ignore: cast_nullable_to_non_nullable
as bool,loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,loadingLabel: freezed == loadingLabel ? _self.loadingLabel : loadingLabel // ignore: cast_nullable_to_non_nullable
as String?,showLoadingLabel: null == showLoadingLabel ? _self.showLoadingLabel : showLoadingLabel // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}



/// @nodoc


class _ModalContentSpec implements ModalContentSpec {
  const _ModalContentSpec({this.isAlertDialog = false, required this.name, this.description, this.dismissOnTapOutside = true, this.loading = false, this.loadingLabel, this.showLoadingLabel = true});
  

@override@JsonKey() final  bool isAlertDialog;
@override final  String name;
@override final  String? description;
@override@JsonKey() final  bool dismissOnTapOutside;
@override@JsonKey() final  bool loading;
@override final  String? loadingLabel;
@override@JsonKey() final  bool showLoadingLabel;

/// Create a copy of ModalContentSpec
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ModalContentSpecCopyWith<_ModalContentSpec> get copyWith => __$ModalContentSpecCopyWithImpl<_ModalContentSpec>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ModalContentSpec&&(identical(other.isAlertDialog, isAlertDialog) || other.isAlertDialog == isAlertDialog)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.dismissOnTapOutside, dismissOnTapOutside) || other.dismissOnTapOutside == dismissOnTapOutside)&&(identical(other.loading, loading) || other.loading == loading)&&(identical(other.loadingLabel, loadingLabel) || other.loadingLabel == loadingLabel)&&(identical(other.showLoadingLabel, showLoadingLabel) || other.showLoadingLabel == showLoadingLabel));
}


@override
int get hashCode {
    return Object.hash(runtimeType,isAlertDialog,name,description,dismissOnTapOutside,loading,loadingLabel,showLoadingLabel);
}

@override
String toString() {
    return 'ModalContentSpec(isAlertDialog: $isAlertDialog, name: $name, description: $description, dismissOnTapOutside: $dismissOnTapOutside, loading: $loading, loadingLabel: $loadingLabel, showLoadingLabel: $showLoadingLabel)';
}


}

/// @nodoc
abstract mixin class _$ModalContentSpecCopyWith<$Res> implements $ModalContentSpecCopyWith<$Res> {
  factory _$ModalContentSpecCopyWith(_ModalContentSpec value, $Res Function(_ModalContentSpec) _then) = __$ModalContentSpecCopyWithImpl;
@override @useResult
$Res call({
 bool isAlertDialog, String name, String? description, bool dismissOnTapOutside, bool loading, String? loadingLabel, bool showLoadingLabel
});




}
/// @nodoc
class __$ModalContentSpecCopyWithImpl<$Res>
    implements _$ModalContentSpecCopyWith<$Res> {
  __$ModalContentSpecCopyWithImpl(this._self, this._then);

  final _ModalContentSpec _self;
  final $Res Function(_ModalContentSpec) _then;

/// Create a copy of ModalContentSpec
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? isAlertDialog = null,Object? name = null,Object? description = freezed,Object? dismissOnTapOutside = null,Object? loading = null,Object? loadingLabel = freezed,Object? showLoadingLabel = null,}) {
  return _then(_ModalContentSpec(
isAlertDialog: null == isAlertDialog ? _self.isAlertDialog : isAlertDialog // ignore: cast_nullable_to_non_nullable
as bool,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,dismissOnTapOutside: null == dismissOnTapOutside ? _self.dismissOnTapOutside : dismissOnTapOutside // ignore: cast_nullable_to_non_nullable
as bool,loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,loadingLabel: freezed == loadingLabel ? _self.loadingLabel : loadingLabel // ignore: cast_nullable_to_non_nullable
as String?,showLoadingLabel: null == showLoadingLabel ? _self.showLoadingLabel : showLoadingLabel // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
