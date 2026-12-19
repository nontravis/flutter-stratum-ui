// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_tree_node.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumTreeNode {

 String get id; String get label; String? get trailingCaption; String? get bottomCaption; Widget? get icon; bool get disabled; bool get expandable; bool get loading; List<StratumTreeNode> get children;
/// Create a copy of StratumTreeNode
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumTreeNodeCopyWith<StratumTreeNode> get copyWith => _$StratumTreeNodeCopyWithImpl<StratumTreeNode>(this as StratumTreeNode, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StratumTreeNode;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumTreeNode&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.trailingCaption, _this.trailingCaption) || other.trailingCaption == _this.trailingCaption)&&(identical(other.bottomCaption, _this.bottomCaption) || other.bottomCaption == _this.bottomCaption)&&(identical(other.icon, _this.icon) || other.icon == _this.icon)&&(identical(other.disabled, _this.disabled) || other.disabled == _this.disabled)&&(identical(other.expandable, _this.expandable) || other.expandable == _this.expandable)&&(identical(other.loading, _this.loading) || other.loading == _this.loading)&&const DeepCollectionEquality().equals(other.children, _this.children));
}


@override
int get hashCode {
  final _this = this as StratumTreeNode;
  return Object.hash(runtimeType,_this.id,_this.label,_this.trailingCaption,_this.bottomCaption,_this.icon,_this.disabled,_this.expandable,_this.loading,const DeepCollectionEquality().hash(_this.children));
}

@override
String toString() {
  final _this = this as StratumTreeNode;
  return 'StratumTreeNode(id: ${_this.id}, label: ${_this.label}, trailingCaption: ${_this.trailingCaption}, bottomCaption: ${_this.bottomCaption}, icon: ${_this.icon}, disabled: ${_this.disabled}, expandable: ${_this.expandable}, loading: ${_this.loading}, children: ${_this.children})';
}


}

/// @nodoc
abstract mixin class $StratumTreeNodeCopyWith<$Res>  {
  factory $StratumTreeNodeCopyWith(StratumTreeNode value, $Res Function(StratumTreeNode) _then) = _$StratumTreeNodeCopyWithImpl;
@useResult
$Res call({
 String id, String label, String? trailingCaption, String? bottomCaption, Widget? icon, bool disabled, bool expandable, bool loading, List<StratumTreeNode> children
});




}
/// @nodoc
class _$StratumTreeNodeCopyWithImpl<$Res>
    implements $StratumTreeNodeCopyWith<$Res> {
  _$StratumTreeNodeCopyWithImpl(this._self, this._then);

  final StratumTreeNode _self;
  final $Res Function(StratumTreeNode) _then;

/// Create a copy of StratumTreeNode
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? label = null,Object? trailingCaption = freezed,Object? bottomCaption = freezed,Object? icon = freezed,Object? disabled = null,Object? expandable = null,Object? loading = null,Object? children = null,}) {
  return _then(StratumTreeNode(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,trailingCaption: freezed == trailingCaption ? _self.trailingCaption : trailingCaption // ignore: cast_nullable_to_non_nullable
as String?,bottomCaption: freezed == bottomCaption ? _self.bottomCaption : bottomCaption // ignore: cast_nullable_to_non_nullable
as String?,icon: freezed == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as Widget?,disabled: null == disabled ? _self.disabled : disabled // ignore: cast_nullable_to_non_nullable
as bool,expandable: null == expandable ? _self.expandable : expandable // ignore: cast_nullable_to_non_nullable
as bool,loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,children: null == children ? _self.children : children // ignore: cast_nullable_to_non_nullable
as List<StratumTreeNode>,
  ));
}

}



/// @nodoc


class _StratumTreeNode implements StratumTreeNode {
  const _StratumTreeNode({required this.id, required this.label, this.trailingCaption, this.bottomCaption, this.icon, this.disabled = false, this.expandable = false, this.loading = false,  List<StratumTreeNode> children = const <StratumTreeNode>[]}): assert(id.length > 0, 'StratumTreeNode.id must not be empty'),assert(label.length > 0, 'StratumTreeNode.label must not be empty'),assert(trailingCaption == null || trailingCaption.length > 0, 'StratumTreeNode.trailingCaption must not be empty'),assert(bottomCaption == null || bottomCaption.length > 0, 'StratumTreeNode.bottomCaption must not be empty'),_children = children;
  

@override final  String id;
@override final  String label;
@override final  String? trailingCaption;
@override final  String? bottomCaption;
@override final  Widget? icon;
@override@JsonKey() final  bool disabled;
@override@JsonKey() final  bool expandable;
@override@JsonKey() final  bool loading;
 final  List<StratumTreeNode> _children;
@override@JsonKey() List<StratumTreeNode> get children {
  if (_children is EqualUnmodifiableListView) return _children;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_children);
}


/// Create a copy of StratumTreeNode
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StratumTreeNodeCopyWith<_StratumTreeNode> get copyWith => __$StratumTreeNodeCopyWithImpl<_StratumTreeNode>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StratumTreeNode&&(identical(other.id, id) || other.id == id)&&(identical(other.label, label) || other.label == label)&&(identical(other.trailingCaption, trailingCaption) || other.trailingCaption == trailingCaption)&&(identical(other.bottomCaption, bottomCaption) || other.bottomCaption == bottomCaption)&&(identical(other.icon, icon) || other.icon == icon)&&(identical(other.disabled, disabled) || other.disabled == disabled)&&(identical(other.expandable, expandable) || other.expandable == expandable)&&(identical(other.loading, loading) || other.loading == loading)&&const DeepCollectionEquality().equals(other.children, _children));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,label,trailingCaption,bottomCaption,icon,disabled,expandable,loading,const DeepCollectionEquality().hash(_children));
}

@override
String toString() {
    return 'StratumTreeNode(id: $id, label: $label, trailingCaption: $trailingCaption, bottomCaption: $bottomCaption, icon: $icon, disabled: $disabled, expandable: $expandable, loading: $loading, children: $children)';
}


}

/// @nodoc
abstract mixin class _$StratumTreeNodeCopyWith<$Res> implements $StratumTreeNodeCopyWith<$Res> {
  factory _$StratumTreeNodeCopyWith(_StratumTreeNode value, $Res Function(_StratumTreeNode) _then) = __$StratumTreeNodeCopyWithImpl;
@override @useResult
$Res call({
 String id, String label, String? trailingCaption, String? bottomCaption, Widget? icon, bool disabled, bool expandable, bool loading, List<StratumTreeNode> children
});




}
/// @nodoc
class __$StratumTreeNodeCopyWithImpl<$Res>
    implements _$StratumTreeNodeCopyWith<$Res> {
  __$StratumTreeNodeCopyWithImpl(this._self, this._then);

  final _StratumTreeNode _self;
  final $Res Function(_StratumTreeNode) _then;

/// Create a copy of StratumTreeNode
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? label = null,Object? trailingCaption = freezed,Object? bottomCaption = freezed,Object? icon = freezed,Object? disabled = null,Object? expandable = null,Object? loading = null,Object? children = null,}) {
  return _then(_StratumTreeNode(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,trailingCaption: freezed == trailingCaption ? _self.trailingCaption : trailingCaption // ignore: cast_nullable_to_non_nullable
as String?,bottomCaption: freezed == bottomCaption ? _self.bottomCaption : bottomCaption // ignore: cast_nullable_to_non_nullable
as String?,icon: freezed == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as Widget?,disabled: null == disabled ? _self.disabled : disabled // ignore: cast_nullable_to_non_nullable
as bool,expandable: null == expandable ? _self.expandable : expandable // ignore: cast_nullable_to_non_nullable
as bool,loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,children: null == children ? _self._children : children // ignore: cast_nullable_to_non_nullable
as List<StratumTreeNode>,
  ));
}


}

// dart format on
