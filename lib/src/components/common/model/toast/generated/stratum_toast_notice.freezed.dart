// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_toast_notice.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumToastNotice {


/// Create a copy of StratumToastNotice
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumToastNoticeCopyWith<StratumToastNotice> get copyWith => _$StratumToastNoticeCopyWithImpl<StratumToastNotice>(this as StratumToastNotice, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StratumToastNotice;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumToastNotice&&(identical(other.message, _this.message) || other.message == _this.message)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.accent, _this.accent) || other.accent == _this.accent)&&(identical(other.layout, _this.layout) || other.layout == _this.layout)&&(identical(other.size, _this.size) || other.size == _this.size)&&(identical(other.placement, _this.placement) || other.placement == _this.placement)&&(identical(other.insets, _this.insets) || other.insets == _this.insets)&&(identical(other.pageSnack, _this.pageSnack) || other.pageSnack == _this.pageSnack)&&(identical(other.customStyle, _this.customStyle) || other.customStyle == _this.customStyle)&&(identical(other.primaryAction, _this.primaryAction) || other.primaryAction == _this.primaryAction)&&(identical(other.secondaryAction, _this.secondaryAction) || other.secondaryAction == _this.secondaryAction)&&(identical(other.link, _this.link) || other.link == _this.link)&&(identical(other.close, _this.close) || other.close == _this.close)&&(identical(other.closeLabel, _this.closeLabel) || other.closeLabel == _this.closeLabel)&&(identical(other.kindLabel, _this.kindLabel) || other.kindLabel == _this.kindLabel));
}


@override
int get hashCode {
  final _this = this as StratumToastNotice;
  return Object.hash(runtimeType,_this.message,_this.title,_this.kind,_this.accent,_this.layout,_this.size,_this.placement,_this.insets,_this.pageSnack,_this.customStyle,_this.primaryAction,_this.secondaryAction,_this.link,_this.close,_this.closeLabel,_this.kindLabel);
}

@override
String toString() {
  final _this = this as StratumToastNotice;
  return 'StratumToastNotice(message: ${_this.message}, title: ${_this.title}, kind: ${_this.kind}, accent: ${_this.accent}, layout: ${_this.layout}, size: ${_this.size}, placement: ${_this.placement}, insets: ${_this.insets}, pageSnack: ${_this.pageSnack}, customStyle: ${_this.customStyle}, primaryAction: ${_this.primaryAction}, secondaryAction: ${_this.secondaryAction}, link: ${_this.link}, close: ${_this.close}, closeLabel: ${_this.closeLabel}, kindLabel: ${_this.kindLabel})';
}


}

/// @nodoc
abstract mixin class $StratumToastNoticeCopyWith<$Res>  {
  factory $StratumToastNoticeCopyWith(StratumToastNotice value, $Res Function(StratumToastNotice) _then) = _$StratumToastNoticeCopyWithImpl;
@useResult
$Res call({
 String message, FeedbackState? kind, StratumFeedbackAccent accent, StratumToastLayout layout, WidgetSize size, StratumToastPlacement placement, EdgeInsets insets, WidgetStyle? pageSnack, WidgetStyle? customStyle, VoidCallback close, String closeLabel, String? kindLabel, String? title, StratumFeedbackAction? primaryAction, StratumFeedbackAction? secondaryAction, StratumFeedbackLink? link
});


$StratumToastPlacementCopyWith<$Res> get placement;$WidgetStyleCopyWith<$Res>? get pageSnack;$WidgetStyleCopyWith<$Res>? get customStyle;$StratumFeedbackActionCopyWith<$Res>? get primaryAction;$StratumFeedbackActionCopyWith<$Res>? get secondaryAction;$StratumFeedbackLinkCopyWith<$Res>? get link;

}
/// @nodoc
class _$StratumToastNoticeCopyWithImpl<$Res>
    implements $StratumToastNoticeCopyWith<$Res> {
  _$StratumToastNoticeCopyWithImpl(this._self, this._then);

  final StratumToastNotice _self;
  final $Res Function(StratumToastNotice) _then;

/// Create a copy of StratumToastNotice
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? message = null,Object? kind = freezed,Object? accent = null,Object? layout = null,Object? size = null,Object? placement = null,Object? insets = null,Object? pageSnack = freezed,Object? customStyle = freezed,Object? close = null,Object? closeLabel = null,Object? kindLabel = freezed,Object? title = freezed,Object? primaryAction = freezed,Object? secondaryAction = freezed,Object? link = freezed,}) {
  return _then(StratumToastNotice(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,kind: freezed == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as FeedbackState?,accent: null == accent ? _self.accent : accent // ignore: cast_nullable_to_non_nullable
as StratumFeedbackAccent,layout: null == layout ? _self.layout : layout // ignore: cast_nullable_to_non_nullable
as StratumToastLayout,size: null == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as WidgetSize,placement: null == placement ? _self.placement : placement // ignore: cast_nullable_to_non_nullable
as StratumToastPlacement,insets: null == insets ? _self.insets : insets // ignore: cast_nullable_to_non_nullable
as EdgeInsets,pageSnack: freezed == pageSnack ? _self.pageSnack : pageSnack // ignore: cast_nullable_to_non_nullable
as WidgetStyle?,customStyle: freezed == customStyle ? _self.customStyle : customStyle // ignore: cast_nullable_to_non_nullable
as WidgetStyle?,close: null == close ? _self.close : close // ignore: cast_nullable_to_non_nullable
as VoidCallback,closeLabel: null == closeLabel ? _self.closeLabel : closeLabel // ignore: cast_nullable_to_non_nullable
as String,kindLabel: freezed == kindLabel ? _self.kindLabel : kindLabel // ignore: cast_nullable_to_non_nullable
as String?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,primaryAction: freezed == primaryAction ? _self.primaryAction : primaryAction // ignore: cast_nullable_to_non_nullable
as StratumFeedbackAction?,secondaryAction: freezed == secondaryAction ? _self.secondaryAction : secondaryAction // ignore: cast_nullable_to_non_nullable
as StratumFeedbackAction?,link: freezed == link ? _self.link : link // ignore: cast_nullable_to_non_nullable
as StratumFeedbackLink?,
  ));
}
/// Create a copy of StratumToastNotice
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StratumToastPlacementCopyWith<$Res> get placement {
  
  return $StratumToastPlacementCopyWith<$Res>(_self.placement, (value) {
    return _then(_self.copyWith(placement: value));
  });
}/// Create a copy of StratumToastNotice
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WidgetStyleCopyWith<$Res>? get pageSnack {
    if (_self.pageSnack == null) {
    return null;
  }

  return $WidgetStyleCopyWith<$Res>(_self.pageSnack!, (value) {
    return _then(_self.copyWith(pageSnack: value));
  });
}/// Create a copy of StratumToastNotice
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WidgetStyleCopyWith<$Res>? get customStyle {
    if (_self.customStyle == null) {
    return null;
  }

  return $WidgetStyleCopyWith<$Res>(_self.customStyle!, (value) {
    return _then(_self.copyWith(customStyle: value));
  });
}/// Create a copy of StratumToastNotice
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StratumFeedbackActionCopyWith<$Res>? get primaryAction {
    if (_self.primaryAction == null) {
    return null;
  }

  return $StratumFeedbackActionCopyWith<$Res>(_self.primaryAction!, (value) {
    return _then(_self.copyWith(primaryAction: value));
  });
}/// Create a copy of StratumToastNotice
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StratumFeedbackActionCopyWith<$Res>? get secondaryAction {
    if (_self.secondaryAction == null) {
    return null;
  }

  return $StratumFeedbackActionCopyWith<$Res>(_self.secondaryAction!, (value) {
    return _then(_self.copyWith(secondaryAction: value));
  });
}/// Create a copy of StratumToastNotice
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StratumFeedbackLinkCopyWith<$Res>? get link {
    if (_self.link == null) {
    return null;
  }

  return $StratumFeedbackLinkCopyWith<$Res>(_self.link!, (value) {
    return _then(_self.copyWith(link: value));
  });
}
}



// dart format on
