// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../toast_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumToastRequest {


/// Create a copy of StratumToastRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumToastRequestCopyWith<StratumToastRequest> get copyWith => _$StratumToastRequestCopyWithImpl<StratumToastRequest>(this as StratumToastRequest, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StratumToastRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumToastRequest&&(identical(other.message, _this.message) || other.message == _this.message)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.accent, _this.accent) || other.accent == _this.accent)&&(identical(other.layout, _this.layout) || other.layout == _this.layout)&&(identical(other.size, _this.size) || other.size == _this.size)&&(identical(other.placement, _this.placement) || other.placement == _this.placement)&&(identical(other.primaryButton, _this.primaryButton) || other.primaryButton == _this.primaryButton)&&(identical(other.secondaryButton, _this.secondaryButton) || other.secondaryButton == _this.secondaryButton)&&(identical(other.link, _this.link) || other.link == _this.link)&&(identical(other.icon, _this.icon) || other.icon == _this.icon)&&(identical(other.showIcon, _this.showIcon) || other.showIcon == _this.showIcon)&&(identical(other.showCloseable, _this.showCloseable) || other.showCloseable == _this.showCloseable)&&(identical(other.isBusy, _this.isBusy) || other.isBusy == _this.isBusy)&&(identical(other.customStyle, _this.customStyle) || other.customStyle == _this.customStyle));
}


@override
int get hashCode {
  final _this = this as StratumToastRequest;
  return Object.hash(runtimeType,_this.message,_this.title,_this.kind,_this.accent,_this.layout,_this.size,_this.placement,_this.primaryButton,_this.secondaryButton,_this.link,_this.icon,_this.showIcon,_this.showCloseable,_this.isBusy,_this.customStyle);
}

@override
String toString() {
  final _this = this as StratumToastRequest;
  return 'StratumToastRequest(message: ${_this.message}, title: ${_this.title}, kind: ${_this.kind}, accent: ${_this.accent}, layout: ${_this.layout}, size: ${_this.size}, placement: ${_this.placement}, primaryButton: ${_this.primaryButton}, secondaryButton: ${_this.secondaryButton}, link: ${_this.link}, icon: ${_this.icon}, showIcon: ${_this.showIcon}, showCloseable: ${_this.showCloseable}, isBusy: ${_this.isBusy}, customStyle: ${_this.customStyle})';
}


}

/// @nodoc
abstract mixin class $StratumToastRequestCopyWith<$Res>  {
  factory $StratumToastRequestCopyWith(StratumToastRequest value, $Res Function(StratumToastRequest) _then) = _$StratumToastRequestCopyWithImpl;
@useResult
$Res call({
 String message, FeedbackState? kind, StratumFeedbackAccent accent, StratumToastLayout layout, String? title, WidgetSize? size, StratumToastPlacement? placement, StratumButton? primaryButton, StratumButton? secondaryButton, StratumLinkText? link, Widget? icon, bool showIcon, bool showCloseable, bool isBusy, WidgetStyle? customStyle
});


$StratumToastPlacementCopyWith<$Res>? get placement;$WidgetStyleCopyWith<$Res>? get customStyle;

}
/// @nodoc
class _$StratumToastRequestCopyWithImpl<$Res>
    implements $StratumToastRequestCopyWith<$Res> {
  _$StratumToastRequestCopyWithImpl(this._self, this._then);

  final StratumToastRequest _self;
  final $Res Function(StratumToastRequest) _then;

/// Create a copy of StratumToastRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? message = null,Object? kind = freezed,Object? accent = null,Object? layout = null,Object? title = freezed,Object? size = freezed,Object? placement = freezed,Object? primaryButton = freezed,Object? secondaryButton = freezed,Object? link = freezed,Object? icon = freezed,Object? showIcon = null,Object? showCloseable = null,Object? isBusy = null,Object? customStyle = freezed,}) {
  return _then(StratumToastRequest(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,kind: freezed == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as FeedbackState?,accent: null == accent ? _self.accent : accent // ignore: cast_nullable_to_non_nullable
as StratumFeedbackAccent,layout: null == layout ? _self.layout : layout // ignore: cast_nullable_to_non_nullable
as StratumToastLayout,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,size: freezed == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as WidgetSize?,placement: freezed == placement ? _self.placement : placement // ignore: cast_nullable_to_non_nullable
as StratumToastPlacement?,primaryButton: freezed == primaryButton ? _self.primaryButton : primaryButton // ignore: cast_nullable_to_non_nullable
as StratumButton?,secondaryButton: freezed == secondaryButton ? _self.secondaryButton : secondaryButton // ignore: cast_nullable_to_non_nullable
as StratumButton?,link: freezed == link ? _self.link : link // ignore: cast_nullable_to_non_nullable
as StratumLinkText?,icon: freezed == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as Widget?,showIcon: null == showIcon ? _self.showIcon : showIcon // ignore: cast_nullable_to_non_nullable
as bool,showCloseable: null == showCloseable ? _self.showCloseable : showCloseable // ignore: cast_nullable_to_non_nullable
as bool,isBusy: null == isBusy ? _self.isBusy : isBusy // ignore: cast_nullable_to_non_nullable
as bool,customStyle: freezed == customStyle ? _self.customStyle : customStyle // ignore: cast_nullable_to_non_nullable
as WidgetStyle?,
  ));
}
/// Create a copy of StratumToastRequest
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StratumToastPlacementCopyWith<$Res>? get placement {
    if (_self.placement == null) {
    return null;
  }

  return $StratumToastPlacementCopyWith<$Res>(_self.placement!, (value) {
    return _then(_self.copyWith(placement: value));
  });
}/// Create a copy of StratumToastRequest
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
}
}



// dart format on
