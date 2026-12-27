// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../toast_notice.dart';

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
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumToastNotice&&(identical(other.message, _this.message) || other.message == _this.message)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.accent, _this.accent) || other.accent == _this.accent)&&(identical(other.layout, _this.layout) || other.layout == _this.layout)&&(identical(other.size, _this.size) || other.size == _this.size)&&(identical(other.placement, _this.placement) || other.placement == _this.placement)&&(identical(other.insets, _this.insets) || other.insets == _this.insets)&&(identical(other.pageSnack, _this.pageSnack) || other.pageSnack == _this.pageSnack)&&(identical(other.customStyle, _this.customStyle) || other.customStyle == _this.customStyle)&&(identical(other.primaryButton, _this.primaryButton) || other.primaryButton == _this.primaryButton)&&(identical(other.secondaryButton, _this.secondaryButton) || other.secondaryButton == _this.secondaryButton)&&(identical(other.link, _this.link) || other.link == _this.link)&&(identical(other.icon, _this.icon) || other.icon == _this.icon)&&(identical(other.showIcon, _this.showIcon) || other.showIcon == _this.showIcon)&&(identical(other.showCloseable, _this.showCloseable) || other.showCloseable == _this.showCloseable)&&(identical(other.isBusy, _this.isBusy) || other.isBusy == _this.isBusy)&&(identical(other.close, _this.close) || other.close == _this.close)&&(identical(other.closeLabel, _this.closeLabel) || other.closeLabel == _this.closeLabel)&&(identical(other.kindLabel, _this.kindLabel) || other.kindLabel == _this.kindLabel));
}


@override
int get hashCode {
  final _this = this as StratumToastNotice;
  return Object.hashAll([runtimeType,_this.message,_this.title,_this.kind,_this.accent,_this.layout,_this.size,_this.placement,_this.insets,_this.pageSnack,_this.customStyle,_this.primaryButton,_this.secondaryButton,_this.link,_this.icon,_this.showIcon,_this.showCloseable,_this.isBusy,_this.close,_this.closeLabel,_this.kindLabel]);
}

@override
String toString() {
  final _this = this as StratumToastNotice;
  return 'StratumToastNotice(message: ${_this.message}, title: ${_this.title}, kind: ${_this.kind}, accent: ${_this.accent}, layout: ${_this.layout}, size: ${_this.size}, placement: ${_this.placement}, insets: ${_this.insets}, pageSnack: ${_this.pageSnack}, customStyle: ${_this.customStyle}, primaryButton: ${_this.primaryButton}, secondaryButton: ${_this.secondaryButton}, link: ${_this.link}, icon: ${_this.icon}, showIcon: ${_this.showIcon}, showCloseable: ${_this.showCloseable}, isBusy: ${_this.isBusy}, close: ${_this.close}, closeLabel: ${_this.closeLabel}, kindLabel: ${_this.kindLabel})';
}


}

/// @nodoc
abstract mixin class $StratumToastNoticeCopyWith<$Res>  {
  factory $StratumToastNoticeCopyWith(StratumToastNotice value, $Res Function(StratumToastNotice) _then) = _$StratumToastNoticeCopyWithImpl;
@useResult
$Res call({
 String message, FeedbackState? kind, StratumFeedbackAccent accent, StratumToastLayout layout, WidgetSize size, StratumToastPlacement placement, EdgeInsets insets, WidgetStyle? pageSnack, WidgetStyle? customStyle, VoidCallback close, String closeLabel, String? kindLabel, String? title, StratumButton? primaryButton, StratumButton? secondaryButton, StratumLinkText? link, Widget? icon, bool showIcon, bool showCloseable, bool isBusy
});


$StratumToastPlacementCopyWith<$Res> get placement;$WidgetStyleCopyWith<$Res>? get pageSnack;$WidgetStyleCopyWith<$Res>? get customStyle;

}
/// @nodoc
class _$StratumToastNoticeCopyWithImpl<$Res>
    implements $StratumToastNoticeCopyWith<$Res> {
  _$StratumToastNoticeCopyWithImpl(this._self, this._then);

  final StratumToastNotice _self;
  final $Res Function(StratumToastNotice) _then;

/// Create a copy of StratumToastNotice
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? message = null,Object? kind = freezed,Object? accent = null,Object? layout = null,Object? size = null,Object? placement = null,Object? insets = null,Object? pageSnack = freezed,Object? customStyle = freezed,Object? close = null,Object? closeLabel = null,Object? kindLabel = freezed,Object? title = freezed,Object? primaryButton = freezed,Object? secondaryButton = freezed,Object? link = freezed,Object? icon = freezed,Object? showIcon = null,Object? showCloseable = null,Object? isBusy = null,}) {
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
as String?,primaryButton: freezed == primaryButton ? _self.primaryButton : primaryButton // ignore: cast_nullable_to_non_nullable
as StratumButton?,secondaryButton: freezed == secondaryButton ? _self.secondaryButton : secondaryButton // ignore: cast_nullable_to_non_nullable
as StratumButton?,link: freezed == link ? _self.link : link // ignore: cast_nullable_to_non_nullable
as StratumLinkText?,icon: freezed == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as Widget?,showIcon: null == showIcon ? _self.showIcon : showIcon // ignore: cast_nullable_to_non_nullable
as bool,showCloseable: null == showCloseable ? _self.showCloseable : showCloseable // ignore: cast_nullable_to_non_nullable
as bool,isBusy: null == isBusy ? _self.isBusy : isBusy // ignore: cast_nullable_to_non_nullable
as bool,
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
}
}



// dart format on
