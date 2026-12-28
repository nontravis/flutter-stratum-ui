// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_menu_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumMenuItem {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumMenuItem);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'StratumMenuItem()';
}


}

/// @nodoc
class $StratumMenuItemCopyWith<$Res>  {
$StratumMenuItemCopyWith(StratumMenuItem _, $Res Function(StratumMenuItem) __);
}



/// @nodoc


class StratumMenuItemAction implements StratumMenuItem {
  const StratumMenuItemAction({required this.label, this.description, this.lead, this.leadStyle = StratumIconStyle.ghost, this.badge, this.shortcut,  List<StratumMenuItem>? submenu, this.morePopover, this.moreButtonLabel, this.isDestructive = false, this.disabled = false, this.loading = false, this.onPressed}): assert(morePopover == null || (moreButtonLabel != null && moreButtonLabel.length > 0), 'A more popover needs a moreButtonLabel'),assert(submenu == null || onPressed == null, 'A row with a submenu runs no onPressed of its own'),_submenu = submenu;
  

 final  String label;
 final  String? description;
 final  StratumIconContent? lead;
@JsonKey() final  StratumIconStyle leadStyle;
 final  StratumMenuItemBadge? badge;
 final  StratumKeyboardShortcut? shortcut;
 final  List<StratumMenuItem>? _submenu;
 List<StratumMenuItem>? get submenu {
  final value = _submenu;
  if (value == null) return null;
  if (_submenu is EqualUnmodifiableListView) return _submenu;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  Widget? morePopover;
 final  String? moreButtonLabel;
@JsonKey() final  bool isDestructive;
@JsonKey() final  bool disabled;
@JsonKey() final  bool loading;
 final  VoidCallback? onPressed;

/// Create a copy of StratumMenuItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumMenuItemActionCopyWith<StratumMenuItemAction> get copyWith => _$StratumMenuItemActionCopyWithImpl<StratumMenuItemAction>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumMenuItemAction&&(identical(other.label, label) || other.label == label)&&(identical(other.description, description) || other.description == description)&&(identical(other.lead, lead) || other.lead == lead)&&(identical(other.leadStyle, leadStyle) || other.leadStyle == leadStyle)&&(identical(other.badge, badge) || other.badge == badge)&&(identical(other.shortcut, shortcut) || other.shortcut == shortcut)&&const DeepCollectionEquality().equals(other.submenu, _submenu)&&(identical(other.morePopover, morePopover) || other.morePopover == morePopover)&&(identical(other.moreButtonLabel, moreButtonLabel) || other.moreButtonLabel == moreButtonLabel)&&(identical(other.isDestructive, isDestructive) || other.isDestructive == isDestructive)&&(identical(other.disabled, disabled) || other.disabled == disabled)&&(identical(other.loading, loading) || other.loading == loading)&&(identical(other.onPressed, onPressed) || other.onPressed == onPressed));
}


@override
int get hashCode {
    return Object.hash(runtimeType,label,description,lead,leadStyle,badge,shortcut,const DeepCollectionEquality().hash(_submenu),morePopover,moreButtonLabel,isDestructive,disabled,loading,onPressed);
}

@override
String toString() {
    return 'StratumMenuItem.action(label: $label, description: $description, lead: $lead, leadStyle: $leadStyle, badge: $badge, shortcut: $shortcut, submenu: $submenu, morePopover: $morePopover, moreButtonLabel: $moreButtonLabel, isDestructive: $isDestructive, disabled: $disabled, loading: $loading, onPressed: $onPressed)';
}


}

/// @nodoc
abstract mixin class $StratumMenuItemActionCopyWith<$Res> implements $StratumMenuItemCopyWith<$Res> {
  factory $StratumMenuItemActionCopyWith(StratumMenuItemAction value, $Res Function(StratumMenuItemAction) _then) = _$StratumMenuItemActionCopyWithImpl;
@useResult
$Res call({
 String label, String? description, StratumIconContent? lead, StratumIconStyle leadStyle, StratumMenuItemBadge? badge, StratumKeyboardShortcut? shortcut, List<StratumMenuItem>? submenu, Widget? morePopover, String? moreButtonLabel, bool isDestructive, bool disabled, bool loading, VoidCallback? onPressed
});


$StratumIconContentCopyWith<$Res>? get lead;$StratumMenuItemBadgeCopyWith<$Res>? get badge;$StratumKeyboardShortcutCopyWith<$Res>? get shortcut;

}
/// @nodoc
class _$StratumMenuItemActionCopyWithImpl<$Res>
    implements $StratumMenuItemActionCopyWith<$Res> {
  _$StratumMenuItemActionCopyWithImpl(this._self, this._then);

  final StratumMenuItemAction _self;
  final $Res Function(StratumMenuItemAction) _then;

/// Create a copy of StratumMenuItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? label = null,Object? description = freezed,Object? lead = freezed,Object? leadStyle = null,Object? badge = freezed,Object? shortcut = freezed,Object? submenu = freezed,Object? morePopover = freezed,Object? moreButtonLabel = freezed,Object? isDestructive = null,Object? disabled = null,Object? loading = null,Object? onPressed = freezed,}) {
  return _then(StratumMenuItemAction(
label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,lead: freezed == lead ? _self.lead : lead // ignore: cast_nullable_to_non_nullable
as StratumIconContent?,leadStyle: null == leadStyle ? _self.leadStyle : leadStyle // ignore: cast_nullable_to_non_nullable
as StratumIconStyle,badge: freezed == badge ? _self.badge : badge // ignore: cast_nullable_to_non_nullable
as StratumMenuItemBadge?,shortcut: freezed == shortcut ? _self.shortcut : shortcut // ignore: cast_nullable_to_non_nullable
as StratumKeyboardShortcut?,submenu: freezed == submenu ? _self._submenu : submenu // ignore: cast_nullable_to_non_nullable
as List<StratumMenuItem>?,morePopover: freezed == morePopover ? _self.morePopover : morePopover // ignore: cast_nullable_to_non_nullable
as Widget?,moreButtonLabel: freezed == moreButtonLabel ? _self.moreButtonLabel : moreButtonLabel // ignore: cast_nullable_to_non_nullable
as String?,isDestructive: null == isDestructive ? _self.isDestructive : isDestructive // ignore: cast_nullable_to_non_nullable
as bool,disabled: null == disabled ? _self.disabled : disabled // ignore: cast_nullable_to_non_nullable
as bool,loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,onPressed: freezed == onPressed ? _self.onPressed : onPressed // ignore: cast_nullable_to_non_nullable
as VoidCallback?,
  ));
}

/// Create a copy of StratumMenuItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StratumIconContentCopyWith<$Res>? get lead {
    if (_self.lead == null) {
    return null;
  }

  return $StratumIconContentCopyWith<$Res>(_self.lead!, (value) {
    return _then(_self.copyWith(lead: value));
  });
}/// Create a copy of StratumMenuItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StratumMenuItemBadgeCopyWith<$Res>? get badge {
    if (_self.badge == null) {
    return null;
  }

  return $StratumMenuItemBadgeCopyWith<$Res>(_self.badge!, (value) {
    return _then(_self.copyWith(badge: value));
  });
}/// Create a copy of StratumMenuItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StratumKeyboardShortcutCopyWith<$Res>? get shortcut {
    if (_self.shortcut == null) {
    return null;
  }

  return $StratumKeyboardShortcutCopyWith<$Res>(_self.shortcut!, (value) {
    return _then(_self.copyWith(shortcut: value));
  });
}
}

/// @nodoc


class StratumMenuItemCheckbox implements StratumMenuItem {
  const StratumMenuItemCheckbox({required this.label, this.description, this.lead, this.leadStyle = StratumIconStyle.ghost, this.badge, this.shortcut, required this.value, this.disabled = false, this.loading = false, required this.onChanged, this.onContentPressed});
  

 final  String label;
 final  String? description;
 final  StratumIconContent? lead;
@JsonKey() final  StratumIconStyle leadStyle;
 final  StratumMenuItemBadge? badge;
 final  StratumKeyboardShortcut? shortcut;
 final  bool value;
@JsonKey() final  bool disabled;
@JsonKey() final  bool loading;
 final  ValueChanged<bool>? onChanged;
/// Runs on a press of the text side, then the menu closes; null leaves the
/// row whole, with one press target.
 final  VoidCallback? onContentPressed;

/// Create a copy of StratumMenuItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumMenuItemCheckboxCopyWith<StratumMenuItemCheckbox> get copyWith => _$StratumMenuItemCheckboxCopyWithImpl<StratumMenuItemCheckbox>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumMenuItemCheckbox&&(identical(other.label, label) || other.label == label)&&(identical(other.description, description) || other.description == description)&&(identical(other.lead, lead) || other.lead == lead)&&(identical(other.leadStyle, leadStyle) || other.leadStyle == leadStyle)&&(identical(other.badge, badge) || other.badge == badge)&&(identical(other.shortcut, shortcut) || other.shortcut == shortcut)&&(identical(other.value, value) || other.value == value)&&(identical(other.disabled, disabled) || other.disabled == disabled)&&(identical(other.loading, loading) || other.loading == loading)&&(identical(other.onChanged, onChanged) || other.onChanged == onChanged)&&(identical(other.onContentPressed, onContentPressed) || other.onContentPressed == onContentPressed));
}


@override
int get hashCode {
    return Object.hash(runtimeType,label,description,lead,leadStyle,badge,shortcut,value,disabled,loading,onChanged,onContentPressed);
}

@override
String toString() {
    return 'StratumMenuItem.checkbox(label: $label, description: $description, lead: $lead, leadStyle: $leadStyle, badge: $badge, shortcut: $shortcut, value: $value, disabled: $disabled, loading: $loading, onChanged: $onChanged, onContentPressed: $onContentPressed)';
}


}

/// @nodoc
abstract mixin class $StratumMenuItemCheckboxCopyWith<$Res> implements $StratumMenuItemCopyWith<$Res> {
  factory $StratumMenuItemCheckboxCopyWith(StratumMenuItemCheckbox value, $Res Function(StratumMenuItemCheckbox) _then) = _$StratumMenuItemCheckboxCopyWithImpl;
@useResult
$Res call({
 String label, String? description, StratumIconContent? lead, StratumIconStyle leadStyle, StratumMenuItemBadge? badge, StratumKeyboardShortcut? shortcut, bool value, bool disabled, bool loading, ValueChanged<bool>? onChanged, VoidCallback? onContentPressed
});


$StratumIconContentCopyWith<$Res>? get lead;$StratumMenuItemBadgeCopyWith<$Res>? get badge;$StratumKeyboardShortcutCopyWith<$Res>? get shortcut;

}
/// @nodoc
class _$StratumMenuItemCheckboxCopyWithImpl<$Res>
    implements $StratumMenuItemCheckboxCopyWith<$Res> {
  _$StratumMenuItemCheckboxCopyWithImpl(this._self, this._then);

  final StratumMenuItemCheckbox _self;
  final $Res Function(StratumMenuItemCheckbox) _then;

/// Create a copy of StratumMenuItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? label = null,Object? description = freezed,Object? lead = freezed,Object? leadStyle = null,Object? badge = freezed,Object? shortcut = freezed,Object? value = null,Object? disabled = null,Object? loading = null,Object? onChanged = freezed,Object? onContentPressed = freezed,}) {
  return _then(StratumMenuItemCheckbox(
label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,lead: freezed == lead ? _self.lead : lead // ignore: cast_nullable_to_non_nullable
as StratumIconContent?,leadStyle: null == leadStyle ? _self.leadStyle : leadStyle // ignore: cast_nullable_to_non_nullable
as StratumIconStyle,badge: freezed == badge ? _self.badge : badge // ignore: cast_nullable_to_non_nullable
as StratumMenuItemBadge?,shortcut: freezed == shortcut ? _self.shortcut : shortcut // ignore: cast_nullable_to_non_nullable
as StratumKeyboardShortcut?,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool,disabled: null == disabled ? _self.disabled : disabled // ignore: cast_nullable_to_non_nullable
as bool,loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,onChanged: freezed == onChanged ? _self.onChanged : onChanged // ignore: cast_nullable_to_non_nullable
as ValueChanged<bool>?,onContentPressed: freezed == onContentPressed ? _self.onContentPressed : onContentPressed // ignore: cast_nullable_to_non_nullable
as VoidCallback?,
  ));
}

/// Create a copy of StratumMenuItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StratumIconContentCopyWith<$Res>? get lead {
    if (_self.lead == null) {
    return null;
  }

  return $StratumIconContentCopyWith<$Res>(_self.lead!, (value) {
    return _then(_self.copyWith(lead: value));
  });
}/// Create a copy of StratumMenuItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StratumMenuItemBadgeCopyWith<$Res>? get badge {
    if (_self.badge == null) {
    return null;
  }

  return $StratumMenuItemBadgeCopyWith<$Res>(_self.badge!, (value) {
    return _then(_self.copyWith(badge: value));
  });
}/// Create a copy of StratumMenuItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StratumKeyboardShortcutCopyWith<$Res>? get shortcut {
    if (_self.shortcut == null) {
    return null;
  }

  return $StratumKeyboardShortcutCopyWith<$Res>(_self.shortcut!, (value) {
    return _then(_self.copyWith(shortcut: value));
  });
}
}

/// @nodoc


class StratumMenuItemRadio implements StratumMenuItem {
  const StratumMenuItemRadio({required this.label, this.description, this.lead, this.leadStyle = StratumIconStyle.ghost, this.badge, this.shortcut, required this.value, this.disabled = false, this.loading = false, required this.onChanged, this.onContentPressed});
  

 final  String label;
 final  String? description;
 final  StratumIconContent? lead;
@JsonKey() final  StratumIconStyle leadStyle;
 final  StratumMenuItemBadge? badge;
 final  StratumKeyboardShortcut? shortcut;
 final  bool value;
@JsonKey() final  bool disabled;
@JsonKey() final  bool loading;
 final  ValueChanged<bool>? onChanged;
/// Runs on a press of the text side, then the menu closes; null leaves the
/// row whole, with one press target.
 final  VoidCallback? onContentPressed;

/// Create a copy of StratumMenuItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumMenuItemRadioCopyWith<StratumMenuItemRadio> get copyWith => _$StratumMenuItemRadioCopyWithImpl<StratumMenuItemRadio>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumMenuItemRadio&&(identical(other.label, label) || other.label == label)&&(identical(other.description, description) || other.description == description)&&(identical(other.lead, lead) || other.lead == lead)&&(identical(other.leadStyle, leadStyle) || other.leadStyle == leadStyle)&&(identical(other.badge, badge) || other.badge == badge)&&(identical(other.shortcut, shortcut) || other.shortcut == shortcut)&&(identical(other.value, value) || other.value == value)&&(identical(other.disabled, disabled) || other.disabled == disabled)&&(identical(other.loading, loading) || other.loading == loading)&&(identical(other.onChanged, onChanged) || other.onChanged == onChanged)&&(identical(other.onContentPressed, onContentPressed) || other.onContentPressed == onContentPressed));
}


@override
int get hashCode {
    return Object.hash(runtimeType,label,description,lead,leadStyle,badge,shortcut,value,disabled,loading,onChanged,onContentPressed);
}

@override
String toString() {
    return 'StratumMenuItem.radio(label: $label, description: $description, lead: $lead, leadStyle: $leadStyle, badge: $badge, shortcut: $shortcut, value: $value, disabled: $disabled, loading: $loading, onChanged: $onChanged, onContentPressed: $onContentPressed)';
}


}

/// @nodoc
abstract mixin class $StratumMenuItemRadioCopyWith<$Res> implements $StratumMenuItemCopyWith<$Res> {
  factory $StratumMenuItemRadioCopyWith(StratumMenuItemRadio value, $Res Function(StratumMenuItemRadio) _then) = _$StratumMenuItemRadioCopyWithImpl;
@useResult
$Res call({
 String label, String? description, StratumIconContent? lead, StratumIconStyle leadStyle, StratumMenuItemBadge? badge, StratumKeyboardShortcut? shortcut, bool value, bool disabled, bool loading, ValueChanged<bool>? onChanged, VoidCallback? onContentPressed
});


$StratumIconContentCopyWith<$Res>? get lead;$StratumMenuItemBadgeCopyWith<$Res>? get badge;$StratumKeyboardShortcutCopyWith<$Res>? get shortcut;

}
/// @nodoc
class _$StratumMenuItemRadioCopyWithImpl<$Res>
    implements $StratumMenuItemRadioCopyWith<$Res> {
  _$StratumMenuItemRadioCopyWithImpl(this._self, this._then);

  final StratumMenuItemRadio _self;
  final $Res Function(StratumMenuItemRadio) _then;

/// Create a copy of StratumMenuItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? label = null,Object? description = freezed,Object? lead = freezed,Object? leadStyle = null,Object? badge = freezed,Object? shortcut = freezed,Object? value = null,Object? disabled = null,Object? loading = null,Object? onChanged = freezed,Object? onContentPressed = freezed,}) {
  return _then(StratumMenuItemRadio(
label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,lead: freezed == lead ? _self.lead : lead // ignore: cast_nullable_to_non_nullable
as StratumIconContent?,leadStyle: null == leadStyle ? _self.leadStyle : leadStyle // ignore: cast_nullable_to_non_nullable
as StratumIconStyle,badge: freezed == badge ? _self.badge : badge // ignore: cast_nullable_to_non_nullable
as StratumMenuItemBadge?,shortcut: freezed == shortcut ? _self.shortcut : shortcut // ignore: cast_nullable_to_non_nullable
as StratumKeyboardShortcut?,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool,disabled: null == disabled ? _self.disabled : disabled // ignore: cast_nullable_to_non_nullable
as bool,loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,onChanged: freezed == onChanged ? _self.onChanged : onChanged // ignore: cast_nullable_to_non_nullable
as ValueChanged<bool>?,onContentPressed: freezed == onContentPressed ? _self.onContentPressed : onContentPressed // ignore: cast_nullable_to_non_nullable
as VoidCallback?,
  ));
}

/// Create a copy of StratumMenuItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StratumIconContentCopyWith<$Res>? get lead {
    if (_self.lead == null) {
    return null;
  }

  return $StratumIconContentCopyWith<$Res>(_self.lead!, (value) {
    return _then(_self.copyWith(lead: value));
  });
}/// Create a copy of StratumMenuItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StratumMenuItemBadgeCopyWith<$Res>? get badge {
    if (_self.badge == null) {
    return null;
  }

  return $StratumMenuItemBadgeCopyWith<$Res>(_self.badge!, (value) {
    return _then(_self.copyWith(badge: value));
  });
}/// Create a copy of StratumMenuItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StratumKeyboardShortcutCopyWith<$Res>? get shortcut {
    if (_self.shortcut == null) {
    return null;
  }

  return $StratumKeyboardShortcutCopyWith<$Res>(_self.shortcut!, (value) {
    return _then(_self.copyWith(shortcut: value));
  });
}
}

/// @nodoc


class StratumMenuItemToggle implements StratumMenuItem {
  const StratumMenuItemToggle({required this.label, this.description, this.lead, this.leadStyle = StratumIconStyle.ghost, this.badge, this.shortcut, required this.value, this.disabled = false, this.loading = false, required this.onChanged, this.onContentPressed});
  

 final  String label;
 final  String? description;
 final  StratumIconContent? lead;
@JsonKey() final  StratumIconStyle leadStyle;
 final  StratumMenuItemBadge? badge;
 final  StratumKeyboardShortcut? shortcut;
 final  bool value;
@JsonKey() final  bool disabled;
@JsonKey() final  bool loading;
 final  ValueChanged<bool>? onChanged;
/// Runs on a press of the text side, then the menu closes; null leaves the
/// row whole, with one press target.
 final  VoidCallback? onContentPressed;

/// Create a copy of StratumMenuItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumMenuItemToggleCopyWith<StratumMenuItemToggle> get copyWith => _$StratumMenuItemToggleCopyWithImpl<StratumMenuItemToggle>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumMenuItemToggle&&(identical(other.label, label) || other.label == label)&&(identical(other.description, description) || other.description == description)&&(identical(other.lead, lead) || other.lead == lead)&&(identical(other.leadStyle, leadStyle) || other.leadStyle == leadStyle)&&(identical(other.badge, badge) || other.badge == badge)&&(identical(other.shortcut, shortcut) || other.shortcut == shortcut)&&(identical(other.value, value) || other.value == value)&&(identical(other.disabled, disabled) || other.disabled == disabled)&&(identical(other.loading, loading) || other.loading == loading)&&(identical(other.onChanged, onChanged) || other.onChanged == onChanged)&&(identical(other.onContentPressed, onContentPressed) || other.onContentPressed == onContentPressed));
}


@override
int get hashCode {
    return Object.hash(runtimeType,label,description,lead,leadStyle,badge,shortcut,value,disabled,loading,onChanged,onContentPressed);
}

@override
String toString() {
    return 'StratumMenuItem.toggle(label: $label, description: $description, lead: $lead, leadStyle: $leadStyle, badge: $badge, shortcut: $shortcut, value: $value, disabled: $disabled, loading: $loading, onChanged: $onChanged, onContentPressed: $onContentPressed)';
}


}

/// @nodoc
abstract mixin class $StratumMenuItemToggleCopyWith<$Res> implements $StratumMenuItemCopyWith<$Res> {
  factory $StratumMenuItemToggleCopyWith(StratumMenuItemToggle value, $Res Function(StratumMenuItemToggle) _then) = _$StratumMenuItemToggleCopyWithImpl;
@useResult
$Res call({
 String label, String? description, StratumIconContent? lead, StratumIconStyle leadStyle, StratumMenuItemBadge? badge, StratumKeyboardShortcut? shortcut, bool value, bool disabled, bool loading, ValueChanged<bool>? onChanged, VoidCallback? onContentPressed
});


$StratumIconContentCopyWith<$Res>? get lead;$StratumMenuItemBadgeCopyWith<$Res>? get badge;$StratumKeyboardShortcutCopyWith<$Res>? get shortcut;

}
/// @nodoc
class _$StratumMenuItemToggleCopyWithImpl<$Res>
    implements $StratumMenuItemToggleCopyWith<$Res> {
  _$StratumMenuItemToggleCopyWithImpl(this._self, this._then);

  final StratumMenuItemToggle _self;
  final $Res Function(StratumMenuItemToggle) _then;

/// Create a copy of StratumMenuItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? label = null,Object? description = freezed,Object? lead = freezed,Object? leadStyle = null,Object? badge = freezed,Object? shortcut = freezed,Object? value = null,Object? disabled = null,Object? loading = null,Object? onChanged = freezed,Object? onContentPressed = freezed,}) {
  return _then(StratumMenuItemToggle(
label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,lead: freezed == lead ? _self.lead : lead // ignore: cast_nullable_to_non_nullable
as StratumIconContent?,leadStyle: null == leadStyle ? _self.leadStyle : leadStyle // ignore: cast_nullable_to_non_nullable
as StratumIconStyle,badge: freezed == badge ? _self.badge : badge // ignore: cast_nullable_to_non_nullable
as StratumMenuItemBadge?,shortcut: freezed == shortcut ? _self.shortcut : shortcut // ignore: cast_nullable_to_non_nullable
as StratumKeyboardShortcut?,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool,disabled: null == disabled ? _self.disabled : disabled // ignore: cast_nullable_to_non_nullable
as bool,loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,onChanged: freezed == onChanged ? _self.onChanged : onChanged // ignore: cast_nullable_to_non_nullable
as ValueChanged<bool>?,onContentPressed: freezed == onContentPressed ? _self.onContentPressed : onContentPressed // ignore: cast_nullable_to_non_nullable
as VoidCallback?,
  ));
}

/// Create a copy of StratumMenuItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StratumIconContentCopyWith<$Res>? get lead {
    if (_self.lead == null) {
    return null;
  }

  return $StratumIconContentCopyWith<$Res>(_self.lead!, (value) {
    return _then(_self.copyWith(lead: value));
  });
}/// Create a copy of StratumMenuItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StratumMenuItemBadgeCopyWith<$Res>? get badge {
    if (_self.badge == null) {
    return null;
  }

  return $StratumMenuItemBadgeCopyWith<$Res>(_self.badge!, (value) {
    return _then(_self.copyWith(badge: value));
  });
}/// Create a copy of StratumMenuItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StratumKeyboardShortcutCopyWith<$Res>? get shortcut {
    if (_self.shortcut == null) {
    return null;
  }

  return $StratumKeyboardShortcutCopyWith<$Res>(_self.shortcut!, (value) {
    return _then(_self.copyWith(shortcut: value));
  });
}
}

/// @nodoc


class StratumMenuItemTextField implements StratumMenuItem {
  const StratumMenuItemTextField({this.controller, this.placeholder, required this.semanticLabel, this.onChanged}): assert(semanticLabel.length > 0, 'A text field row needs a semanticLabel');
  

 final  TextEditingController? controller;
 final  String? placeholder;
 final  String semanticLabel;
 final  ValueChanged<String>? onChanged;

/// Create a copy of StratumMenuItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumMenuItemTextFieldCopyWith<StratumMenuItemTextField> get copyWith => _$StratumMenuItemTextFieldCopyWithImpl<StratumMenuItemTextField>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumMenuItemTextField&&(identical(other.controller, controller) || other.controller == controller)&&(identical(other.placeholder, placeholder) || other.placeholder == placeholder)&&(identical(other.semanticLabel, semanticLabel) || other.semanticLabel == semanticLabel)&&(identical(other.onChanged, onChanged) || other.onChanged == onChanged));
}


@override
int get hashCode {
    return Object.hash(runtimeType,controller,placeholder,semanticLabel,onChanged);
}

@override
String toString() {
    return 'StratumMenuItem.textField(controller: $controller, placeholder: $placeholder, semanticLabel: $semanticLabel, onChanged: $onChanged)';
}


}

/// @nodoc
abstract mixin class $StratumMenuItemTextFieldCopyWith<$Res> implements $StratumMenuItemCopyWith<$Res> {
  factory $StratumMenuItemTextFieldCopyWith(StratumMenuItemTextField value, $Res Function(StratumMenuItemTextField) _then) = _$StratumMenuItemTextFieldCopyWithImpl;
@useResult
$Res call({
 TextEditingController? controller, String? placeholder, String semanticLabel, ValueChanged<String>? onChanged
});




}
/// @nodoc
class _$StratumMenuItemTextFieldCopyWithImpl<$Res>
    implements $StratumMenuItemTextFieldCopyWith<$Res> {
  _$StratumMenuItemTextFieldCopyWithImpl(this._self, this._then);

  final StratumMenuItemTextField _self;
  final $Res Function(StratumMenuItemTextField) _then;

/// Create a copy of StratumMenuItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? controller = freezed,Object? placeholder = freezed,Object? semanticLabel = null,Object? onChanged = freezed,}) {
  return _then(StratumMenuItemTextField(
controller: freezed == controller ? _self.controller : controller // ignore: cast_nullable_to_non_nullable
as TextEditingController?,placeholder: freezed == placeholder ? _self.placeholder : placeholder // ignore: cast_nullable_to_non_nullable
as String?,semanticLabel: null == semanticLabel ? _self.semanticLabel : semanticLabel // ignore: cast_nullable_to_non_nullable
as String,onChanged: freezed == onChanged ? _self.onChanged : onChanged // ignore: cast_nullable_to_non_nullable
as ValueChanged<String>?,
  ));
}


}

/// @nodoc


class StratumMenuItemGroupHeading implements StratumMenuItem {
  const StratumMenuItemGroupHeading(this.label, {this.badge, this.lead, this.leadStyle = StratumIconStyle.ghost, this.right,  List<StratumMenuItem>? submenu, this.morePopover, this.moreButtonLabel}): assert(morePopover == null || (moreButtonLabel != null && moreButtonLabel.length > 0), 'A more popover needs a moreButtonLabel'),_submenu = submenu;
  

 final  String label;
 final  StratumMenuItemBadge? badge;
 final  StratumIconContent? lead;
@JsonKey() final  StratumIconStyle leadStyle;
 final  Widget? right;
 final  List<StratumMenuItem>? _submenu;
 List<StratumMenuItem>? get submenu {
  final value = _submenu;
  if (value == null) return null;
  if (_submenu is EqualUnmodifiableListView) return _submenu;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  Widget? morePopover;
 final  String? moreButtonLabel;

/// Create a copy of StratumMenuItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumMenuItemGroupHeadingCopyWith<StratumMenuItemGroupHeading> get copyWith => _$StratumMenuItemGroupHeadingCopyWithImpl<StratumMenuItemGroupHeading>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumMenuItemGroupHeading&&(identical(other.label, label) || other.label == label)&&(identical(other.badge, badge) || other.badge == badge)&&(identical(other.lead, lead) || other.lead == lead)&&(identical(other.leadStyle, leadStyle) || other.leadStyle == leadStyle)&&(identical(other.right, right) || other.right == right)&&const DeepCollectionEquality().equals(other.submenu, _submenu)&&(identical(other.morePopover, morePopover) || other.morePopover == morePopover)&&(identical(other.moreButtonLabel, moreButtonLabel) || other.moreButtonLabel == moreButtonLabel));
}


@override
int get hashCode {
    return Object.hash(runtimeType,label,badge,lead,leadStyle,right,const DeepCollectionEquality().hash(_submenu),morePopover,moreButtonLabel);
}

@override
String toString() {
    return 'StratumMenuItem.groupHeading(label: $label, badge: $badge, lead: $lead, leadStyle: $leadStyle, right: $right, submenu: $submenu, morePopover: $morePopover, moreButtonLabel: $moreButtonLabel)';
}


}

/// @nodoc
abstract mixin class $StratumMenuItemGroupHeadingCopyWith<$Res> implements $StratumMenuItemCopyWith<$Res> {
  factory $StratumMenuItemGroupHeadingCopyWith(StratumMenuItemGroupHeading value, $Res Function(StratumMenuItemGroupHeading) _then) = _$StratumMenuItemGroupHeadingCopyWithImpl;
@useResult
$Res call({
 String label, StratumMenuItemBadge? badge, StratumIconContent? lead, StratumIconStyle leadStyle, Widget? right, List<StratumMenuItem>? submenu, Widget? morePopover, String? moreButtonLabel
});


$StratumMenuItemBadgeCopyWith<$Res>? get badge;$StratumIconContentCopyWith<$Res>? get lead;

}
/// @nodoc
class _$StratumMenuItemGroupHeadingCopyWithImpl<$Res>
    implements $StratumMenuItemGroupHeadingCopyWith<$Res> {
  _$StratumMenuItemGroupHeadingCopyWithImpl(this._self, this._then);

  final StratumMenuItemGroupHeading _self;
  final $Res Function(StratumMenuItemGroupHeading) _then;

/// Create a copy of StratumMenuItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? label = null,Object? badge = freezed,Object? lead = freezed,Object? leadStyle = null,Object? right = freezed,Object? submenu = freezed,Object? morePopover = freezed,Object? moreButtonLabel = freezed,}) {
  return _then(StratumMenuItemGroupHeading(
null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,badge: freezed == badge ? _self.badge : badge // ignore: cast_nullable_to_non_nullable
as StratumMenuItemBadge?,lead: freezed == lead ? _self.lead : lead // ignore: cast_nullable_to_non_nullable
as StratumIconContent?,leadStyle: null == leadStyle ? _self.leadStyle : leadStyle // ignore: cast_nullable_to_non_nullable
as StratumIconStyle,right: freezed == right ? _self.right : right // ignore: cast_nullable_to_non_nullable
as Widget?,submenu: freezed == submenu ? _self._submenu : submenu // ignore: cast_nullable_to_non_nullable
as List<StratumMenuItem>?,morePopover: freezed == morePopover ? _self.morePopover : morePopover // ignore: cast_nullable_to_non_nullable
as Widget?,moreButtonLabel: freezed == moreButtonLabel ? _self.moreButtonLabel : moreButtonLabel // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of StratumMenuItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StratumMenuItemBadgeCopyWith<$Res>? get badge {
    if (_self.badge == null) {
    return null;
  }

  return $StratumMenuItemBadgeCopyWith<$Res>(_self.badge!, (value) {
    return _then(_self.copyWith(badge: value));
  });
}/// Create a copy of StratumMenuItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StratumIconContentCopyWith<$Res>? get lead {
    if (_self.lead == null) {
    return null;
  }

  return $StratumIconContentCopyWith<$Res>(_self.lead!, (value) {
    return _then(_self.copyWith(lead: value));
  });
}
}

/// @nodoc


class StratumMenuItemDivider implements StratumMenuItem {
  const StratumMenuItemDivider();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumMenuItemDivider);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'StratumMenuItem.divider()';
}


}




/// @nodoc


class StratumMenuItemSlot implements StratumMenuItem {
  const StratumMenuItemSlot({required this.child, this.semanticLabel, this.disabled = false, this.onPressed}): assert(onPressed == null || (semanticLabel != null && semanticLabel.length > 0), 'A slot with onPressed needs a semanticLabel');
  

 final  Widget child;
 final  String? semanticLabel;
@JsonKey() final  bool disabled;
 final  VoidCallback? onPressed;

/// Create a copy of StratumMenuItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumMenuItemSlotCopyWith<StratumMenuItemSlot> get copyWith => _$StratumMenuItemSlotCopyWithImpl<StratumMenuItemSlot>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumMenuItemSlot&&(identical(other.child, child) || other.child == child)&&(identical(other.semanticLabel, semanticLabel) || other.semanticLabel == semanticLabel)&&(identical(other.disabled, disabled) || other.disabled == disabled)&&(identical(other.onPressed, onPressed) || other.onPressed == onPressed));
}


@override
int get hashCode {
    return Object.hash(runtimeType,child,semanticLabel,disabled,onPressed);
}

@override
String toString() {
    return 'StratumMenuItem.slot(child: $child, semanticLabel: $semanticLabel, disabled: $disabled, onPressed: $onPressed)';
}


}

/// @nodoc
abstract mixin class $StratumMenuItemSlotCopyWith<$Res> implements $StratumMenuItemCopyWith<$Res> {
  factory $StratumMenuItemSlotCopyWith(StratumMenuItemSlot value, $Res Function(StratumMenuItemSlot) _then) = _$StratumMenuItemSlotCopyWithImpl;
@useResult
$Res call({
 Widget child, String? semanticLabel, bool disabled, VoidCallback? onPressed
});




}
/// @nodoc
class _$StratumMenuItemSlotCopyWithImpl<$Res>
    implements $StratumMenuItemSlotCopyWith<$Res> {
  _$StratumMenuItemSlotCopyWithImpl(this._self, this._then);

  final StratumMenuItemSlot _self;
  final $Res Function(StratumMenuItemSlot) _then;

/// Create a copy of StratumMenuItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? child = null,Object? semanticLabel = freezed,Object? disabled = null,Object? onPressed = freezed,}) {
  return _then(StratumMenuItemSlot(
child: null == child ? _self.child : child // ignore: cast_nullable_to_non_nullable
as Widget,semanticLabel: freezed == semanticLabel ? _self.semanticLabel : semanticLabel // ignore: cast_nullable_to_non_nullable
as String?,disabled: null == disabled ? _self.disabled : disabled // ignore: cast_nullable_to_non_nullable
as bool,onPressed: freezed == onPressed ? _self.onPressed : onPressed // ignore: cast_nullable_to_non_nullable
as VoidCallback?,
  ));
}


}

// dart format on
