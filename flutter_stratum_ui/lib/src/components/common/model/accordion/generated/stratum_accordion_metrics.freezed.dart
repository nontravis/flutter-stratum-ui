// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../stratum_accordion_metrics.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StratumAccordionMetrics {

/// The height of the header with a helper text under its label. It picks
/// the step of a custom height and floors that height; a header hugs its
/// content, so one without helper text is shorter.
 double get headerHeight;/// The space above and below the header's parts; the header hugs them, so
/// a header with only a label is this twice plus the label line.
 double get headerPadding;/// The space before the first and after the last part of the header: the
/// outline's box sits close to its border, so its parts sit in from it;
/// the other looks draw their parts flush to their own inset.
 double get headerInset;/// The space between the caret, the icon, and the label.
 double get headerGap;/// The height of the frame the caret sits centered in, at the top of the
/// header.
 double get caretFrame;/// The space between the label and the helper text under it.
 double get labelHelperGap;/// The side of the box of the loading spinner.
 double get spinnerBox;/// The side of the leading icon.
 double get iconSide;/// The side of the caret box.
 double get caretBox;/// The text size of the label.
 FontSize get labelSize;/// The text size of the helper text under the label.
 FontSize get helperSize;/// The text size of the helper text at the header end.
 FontSize get helperEndSize;/// The text size of the content of a text section.
 FontSize get contentSize;/// The space between the box and the header on the left and right.
 double get boxInset;/// The space below the body while the section is open.
 double get expandedBottomInset;/// The space below the content of a text section while it is open.
 double get textExpandedBottomInset;/// The space above and below the content of a text section, inside the
/// panel it sits on; 0 draws none.
 double get textPanelInset;/// The space left and right of the content inside a shaded text panel; 0
/// draws none.
 double get textPanelSide;/// The space right of the content of a simple or outlined text section.
 double get textBodyEnd;/// The width of the border; 0 draws none.
 double get borderWidth;
/// Create a copy of StratumAccordionMetrics
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StratumAccordionMetricsCopyWith<StratumAccordionMetrics> get copyWith => _$StratumAccordionMetricsCopyWithImpl<StratumAccordionMetrics>(this as StratumAccordionMetrics, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StratumAccordionMetrics;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StratumAccordionMetrics&&(identical(other.headerHeight, _this.headerHeight) || other.headerHeight == _this.headerHeight)&&(identical(other.headerPadding, _this.headerPadding) || other.headerPadding == _this.headerPadding)&&(identical(other.headerInset, _this.headerInset) || other.headerInset == _this.headerInset)&&(identical(other.headerGap, _this.headerGap) || other.headerGap == _this.headerGap)&&(identical(other.caretFrame, _this.caretFrame) || other.caretFrame == _this.caretFrame)&&(identical(other.labelHelperGap, _this.labelHelperGap) || other.labelHelperGap == _this.labelHelperGap)&&(identical(other.spinnerBox, _this.spinnerBox) || other.spinnerBox == _this.spinnerBox)&&(identical(other.iconSide, _this.iconSide) || other.iconSide == _this.iconSide)&&(identical(other.caretBox, _this.caretBox) || other.caretBox == _this.caretBox)&&(identical(other.labelSize, _this.labelSize) || other.labelSize == _this.labelSize)&&(identical(other.helperSize, _this.helperSize) || other.helperSize == _this.helperSize)&&(identical(other.helperEndSize, _this.helperEndSize) || other.helperEndSize == _this.helperEndSize)&&(identical(other.contentSize, _this.contentSize) || other.contentSize == _this.contentSize)&&(identical(other.boxInset, _this.boxInset) || other.boxInset == _this.boxInset)&&(identical(other.expandedBottomInset, _this.expandedBottomInset) || other.expandedBottomInset == _this.expandedBottomInset)&&(identical(other.textExpandedBottomInset, _this.textExpandedBottomInset) || other.textExpandedBottomInset == _this.textExpandedBottomInset)&&(identical(other.textPanelInset, _this.textPanelInset) || other.textPanelInset == _this.textPanelInset)&&(identical(other.textPanelSide, _this.textPanelSide) || other.textPanelSide == _this.textPanelSide)&&(identical(other.textBodyEnd, _this.textBodyEnd) || other.textBodyEnd == _this.textBodyEnd)&&(identical(other.borderWidth, _this.borderWidth) || other.borderWidth == _this.borderWidth));
}


@override
int get hashCode {
  final _this = this as StratumAccordionMetrics;
  return Object.hashAll([runtimeType,_this.headerHeight,_this.headerPadding,_this.headerInset,_this.headerGap,_this.caretFrame,_this.labelHelperGap,_this.spinnerBox,_this.iconSide,_this.caretBox,_this.labelSize,_this.helperSize,_this.helperEndSize,_this.contentSize,_this.boxInset,_this.expandedBottomInset,_this.textExpandedBottomInset,_this.textPanelInset,_this.textPanelSide,_this.textBodyEnd,_this.borderWidth]);
}

@override
String toString() {
  final _this = this as StratumAccordionMetrics;
  return 'StratumAccordionMetrics(headerHeight: ${_this.headerHeight}, headerPadding: ${_this.headerPadding}, headerInset: ${_this.headerInset}, headerGap: ${_this.headerGap}, caretFrame: ${_this.caretFrame}, labelHelperGap: ${_this.labelHelperGap}, spinnerBox: ${_this.spinnerBox}, iconSide: ${_this.iconSide}, caretBox: ${_this.caretBox}, labelSize: ${_this.labelSize}, helperSize: ${_this.helperSize}, helperEndSize: ${_this.helperEndSize}, contentSize: ${_this.contentSize}, boxInset: ${_this.boxInset}, expandedBottomInset: ${_this.expandedBottomInset}, textExpandedBottomInset: ${_this.textExpandedBottomInset}, textPanelInset: ${_this.textPanelInset}, textPanelSide: ${_this.textPanelSide}, textBodyEnd: ${_this.textBodyEnd}, borderWidth: ${_this.borderWidth})';
}


}

/// @nodoc
abstract mixin class $StratumAccordionMetricsCopyWith<$Res>  {
  factory $StratumAccordionMetricsCopyWith(StratumAccordionMetrics value, $Res Function(StratumAccordionMetrics) _then) = _$StratumAccordionMetricsCopyWithImpl;
@useResult
$Res call({
 double headerHeight, double headerPadding, double headerInset, double headerGap, double caretFrame, double labelHelperGap, double spinnerBox, double iconSide, double caretBox, FontSize labelSize, FontSize helperSize, FontSize helperEndSize, FontSize contentSize, double boxInset, double expandedBottomInset, double textExpandedBottomInset, double textPanelInset, double textPanelSide, double textBodyEnd, double borderWidth
});




}
/// @nodoc
class _$StratumAccordionMetricsCopyWithImpl<$Res>
    implements $StratumAccordionMetricsCopyWith<$Res> {
  _$StratumAccordionMetricsCopyWithImpl(this._self, this._then);

  final StratumAccordionMetrics _self;
  final $Res Function(StratumAccordionMetrics) _then;

/// Create a copy of StratumAccordionMetrics
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? headerHeight = null,Object? headerPadding = null,Object? headerInset = null,Object? headerGap = null,Object? caretFrame = null,Object? labelHelperGap = null,Object? spinnerBox = null,Object? iconSide = null,Object? caretBox = null,Object? labelSize = null,Object? helperSize = null,Object? helperEndSize = null,Object? contentSize = null,Object? boxInset = null,Object? expandedBottomInset = null,Object? textExpandedBottomInset = null,Object? textPanelInset = null,Object? textPanelSide = null,Object? textBodyEnd = null,Object? borderWidth = null,}) {
  return _then(StratumAccordionMetrics(
headerHeight: null == headerHeight ? _self.headerHeight : headerHeight // ignore: cast_nullable_to_non_nullable
as double,headerPadding: null == headerPadding ? _self.headerPadding : headerPadding // ignore: cast_nullable_to_non_nullable
as double,headerInset: null == headerInset ? _self.headerInset : headerInset // ignore: cast_nullable_to_non_nullable
as double,headerGap: null == headerGap ? _self.headerGap : headerGap // ignore: cast_nullable_to_non_nullable
as double,caretFrame: null == caretFrame ? _self.caretFrame : caretFrame // ignore: cast_nullable_to_non_nullable
as double,labelHelperGap: null == labelHelperGap ? _self.labelHelperGap : labelHelperGap // ignore: cast_nullable_to_non_nullable
as double,spinnerBox: null == spinnerBox ? _self.spinnerBox : spinnerBox // ignore: cast_nullable_to_non_nullable
as double,iconSide: null == iconSide ? _self.iconSide : iconSide // ignore: cast_nullable_to_non_nullable
as double,caretBox: null == caretBox ? _self.caretBox : caretBox // ignore: cast_nullable_to_non_nullable
as double,labelSize: null == labelSize ? _self.labelSize : labelSize // ignore: cast_nullable_to_non_nullable
as FontSize,helperSize: null == helperSize ? _self.helperSize : helperSize // ignore: cast_nullable_to_non_nullable
as FontSize,helperEndSize: null == helperEndSize ? _self.helperEndSize : helperEndSize // ignore: cast_nullable_to_non_nullable
as FontSize,contentSize: null == contentSize ? _self.contentSize : contentSize // ignore: cast_nullable_to_non_nullable
as FontSize,boxInset: null == boxInset ? _self.boxInset : boxInset // ignore: cast_nullable_to_non_nullable
as double,expandedBottomInset: null == expandedBottomInset ? _self.expandedBottomInset : expandedBottomInset // ignore: cast_nullable_to_non_nullable
as double,textExpandedBottomInset: null == textExpandedBottomInset ? _self.textExpandedBottomInset : textExpandedBottomInset // ignore: cast_nullable_to_non_nullable
as double,textPanelInset: null == textPanelInset ? _self.textPanelInset : textPanelInset // ignore: cast_nullable_to_non_nullable
as double,textPanelSide: null == textPanelSide ? _self.textPanelSide : textPanelSide // ignore: cast_nullable_to_non_nullable
as double,textBodyEnd: null == textBodyEnd ? _self.textBodyEnd : textBodyEnd // ignore: cast_nullable_to_non_nullable
as double,borderWidth: null == borderWidth ? _self.borderWidth : borderWidth // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}



/// @nodoc


class _StratumAccordionMetrics extends StratumAccordionMetrics {
  const _StratumAccordionMetrics({required this.headerHeight, required this.headerPadding, required this.headerInset, required this.headerGap, required this.caretFrame, required this.labelHelperGap, required this.spinnerBox, required this.iconSide, required this.caretBox, required this.labelSize, required this.helperSize, required this.helperEndSize, required this.contentSize, required this.boxInset, required this.expandedBottomInset, required this.textExpandedBottomInset, required this.textPanelInset, required this.textPanelSide, required this.textBodyEnd, required this.borderWidth}): super._();
  

/// The height of the header with a helper text under its label. It picks
/// the step of a custom height and floors that height; a header hugs its
/// content, so one without helper text is shorter.
@override final  double headerHeight;
/// The space above and below the header's parts; the header hugs them, so
/// a header with only a label is this twice plus the label line.
@override final  double headerPadding;
/// The space before the first and after the last part of the header: the
/// outline's box sits close to its border, so its parts sit in from it;
/// the other looks draw their parts flush to their own inset.
@override final  double headerInset;
/// The space between the caret, the icon, and the label.
@override final  double headerGap;
/// The height of the frame the caret sits centered in, at the top of the
/// header.
@override final  double caretFrame;
/// The space between the label and the helper text under it.
@override final  double labelHelperGap;
/// The side of the box of the loading spinner.
@override final  double spinnerBox;
/// The side of the leading icon.
@override final  double iconSide;
/// The side of the caret box.
@override final  double caretBox;
/// The text size of the label.
@override final  FontSize labelSize;
/// The text size of the helper text under the label.
@override final  FontSize helperSize;
/// The text size of the helper text at the header end.
@override final  FontSize helperEndSize;
/// The text size of the content of a text section.
@override final  FontSize contentSize;
/// The space between the box and the header on the left and right.
@override final  double boxInset;
/// The space below the body while the section is open.
@override final  double expandedBottomInset;
/// The space below the content of a text section while it is open.
@override final  double textExpandedBottomInset;
/// The space above and below the content of a text section, inside the
/// panel it sits on; 0 draws none.
@override final  double textPanelInset;
/// The space left and right of the content inside a shaded text panel; 0
/// draws none.
@override final  double textPanelSide;
/// The space right of the content of a simple or outlined text section.
@override final  double textBodyEnd;
/// The width of the border; 0 draws none.
@override final  double borderWidth;

/// Create a copy of StratumAccordionMetrics
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StratumAccordionMetricsCopyWith<_StratumAccordionMetrics> get copyWith => __$StratumAccordionMetricsCopyWithImpl<_StratumAccordionMetrics>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StratumAccordionMetrics&&(identical(other.headerHeight, headerHeight) || other.headerHeight == headerHeight)&&(identical(other.headerPadding, headerPadding) || other.headerPadding == headerPadding)&&(identical(other.headerInset, headerInset) || other.headerInset == headerInset)&&(identical(other.headerGap, headerGap) || other.headerGap == headerGap)&&(identical(other.caretFrame, caretFrame) || other.caretFrame == caretFrame)&&(identical(other.labelHelperGap, labelHelperGap) || other.labelHelperGap == labelHelperGap)&&(identical(other.spinnerBox, spinnerBox) || other.spinnerBox == spinnerBox)&&(identical(other.iconSide, iconSide) || other.iconSide == iconSide)&&(identical(other.caretBox, caretBox) || other.caretBox == caretBox)&&(identical(other.labelSize, labelSize) || other.labelSize == labelSize)&&(identical(other.helperSize, helperSize) || other.helperSize == helperSize)&&(identical(other.helperEndSize, helperEndSize) || other.helperEndSize == helperEndSize)&&(identical(other.contentSize, contentSize) || other.contentSize == contentSize)&&(identical(other.boxInset, boxInset) || other.boxInset == boxInset)&&(identical(other.expandedBottomInset, expandedBottomInset) || other.expandedBottomInset == expandedBottomInset)&&(identical(other.textExpandedBottomInset, textExpandedBottomInset) || other.textExpandedBottomInset == textExpandedBottomInset)&&(identical(other.textPanelInset, textPanelInset) || other.textPanelInset == textPanelInset)&&(identical(other.textPanelSide, textPanelSide) || other.textPanelSide == textPanelSide)&&(identical(other.textBodyEnd, textBodyEnd) || other.textBodyEnd == textBodyEnd)&&(identical(other.borderWidth, borderWidth) || other.borderWidth == borderWidth));
}


@override
int get hashCode {
    return Object.hashAll([runtimeType,headerHeight,headerPadding,headerInset,headerGap,caretFrame,labelHelperGap,spinnerBox,iconSide,caretBox,labelSize,helperSize,helperEndSize,contentSize,boxInset,expandedBottomInset,textExpandedBottomInset,textPanelInset,textPanelSide,textBodyEnd,borderWidth]);
}

@override
String toString() {
    return 'StratumAccordionMetrics(headerHeight: $headerHeight, headerPadding: $headerPadding, headerInset: $headerInset, headerGap: $headerGap, caretFrame: $caretFrame, labelHelperGap: $labelHelperGap, spinnerBox: $spinnerBox, iconSide: $iconSide, caretBox: $caretBox, labelSize: $labelSize, helperSize: $helperSize, helperEndSize: $helperEndSize, contentSize: $contentSize, boxInset: $boxInset, expandedBottomInset: $expandedBottomInset, textExpandedBottomInset: $textExpandedBottomInset, textPanelInset: $textPanelInset, textPanelSide: $textPanelSide, textBodyEnd: $textBodyEnd, borderWidth: $borderWidth)';
}


}

/// @nodoc
abstract mixin class _$StratumAccordionMetricsCopyWith<$Res> implements $StratumAccordionMetricsCopyWith<$Res> {
  factory _$StratumAccordionMetricsCopyWith(_StratumAccordionMetrics value, $Res Function(_StratumAccordionMetrics) _then) = __$StratumAccordionMetricsCopyWithImpl;
@override @useResult
$Res call({
 double headerHeight, double headerPadding, double headerInset, double headerGap, double caretFrame, double labelHelperGap, double spinnerBox, double iconSide, double caretBox, FontSize labelSize, FontSize helperSize, FontSize helperEndSize, FontSize contentSize, double boxInset, double expandedBottomInset, double textExpandedBottomInset, double textPanelInset, double textPanelSide, double textBodyEnd, double borderWidth
});




}
/// @nodoc
class __$StratumAccordionMetricsCopyWithImpl<$Res>
    implements _$StratumAccordionMetricsCopyWith<$Res> {
  __$StratumAccordionMetricsCopyWithImpl(this._self, this._then);

  final _StratumAccordionMetrics _self;
  final $Res Function(_StratumAccordionMetrics) _then;

/// Create a copy of StratumAccordionMetrics
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? headerHeight = null,Object? headerPadding = null,Object? headerInset = null,Object? headerGap = null,Object? caretFrame = null,Object? labelHelperGap = null,Object? spinnerBox = null,Object? iconSide = null,Object? caretBox = null,Object? labelSize = null,Object? helperSize = null,Object? helperEndSize = null,Object? contentSize = null,Object? boxInset = null,Object? expandedBottomInset = null,Object? textExpandedBottomInset = null,Object? textPanelInset = null,Object? textPanelSide = null,Object? textBodyEnd = null,Object? borderWidth = null,}) {
  return _then(_StratumAccordionMetrics(
headerHeight: null == headerHeight ? _self.headerHeight : headerHeight // ignore: cast_nullable_to_non_nullable
as double,headerPadding: null == headerPadding ? _self.headerPadding : headerPadding // ignore: cast_nullable_to_non_nullable
as double,headerInset: null == headerInset ? _self.headerInset : headerInset // ignore: cast_nullable_to_non_nullable
as double,headerGap: null == headerGap ? _self.headerGap : headerGap // ignore: cast_nullable_to_non_nullable
as double,caretFrame: null == caretFrame ? _self.caretFrame : caretFrame // ignore: cast_nullable_to_non_nullable
as double,labelHelperGap: null == labelHelperGap ? _self.labelHelperGap : labelHelperGap // ignore: cast_nullable_to_non_nullable
as double,spinnerBox: null == spinnerBox ? _self.spinnerBox : spinnerBox // ignore: cast_nullable_to_non_nullable
as double,iconSide: null == iconSide ? _self.iconSide : iconSide // ignore: cast_nullable_to_non_nullable
as double,caretBox: null == caretBox ? _self.caretBox : caretBox // ignore: cast_nullable_to_non_nullable
as double,labelSize: null == labelSize ? _self.labelSize : labelSize // ignore: cast_nullable_to_non_nullable
as FontSize,helperSize: null == helperSize ? _self.helperSize : helperSize // ignore: cast_nullable_to_non_nullable
as FontSize,helperEndSize: null == helperEndSize ? _self.helperEndSize : helperEndSize // ignore: cast_nullable_to_non_nullable
as FontSize,contentSize: null == contentSize ? _self.contentSize : contentSize // ignore: cast_nullable_to_non_nullable
as FontSize,boxInset: null == boxInset ? _self.boxInset : boxInset // ignore: cast_nullable_to_non_nullable
as double,expandedBottomInset: null == expandedBottomInset ? _self.expandedBottomInset : expandedBottomInset // ignore: cast_nullable_to_non_nullable
as double,textExpandedBottomInset: null == textExpandedBottomInset ? _self.textExpandedBottomInset : textExpandedBottomInset // ignore: cast_nullable_to_non_nullable
as double,textPanelInset: null == textPanelInset ? _self.textPanelInset : textPanelInset // ignore: cast_nullable_to_non_nullable
as double,textPanelSide: null == textPanelSide ? _self.textPanelSide : textPanelSide // ignore: cast_nullable_to_non_nullable
as double,textBodyEnd: null == textBodyEnd ? _self.textBodyEnd : textBodyEnd // ignore: cast_nullable_to_non_nullable
as double,borderWidth: null == borderWidth ? _self.borderWidth : borderWidth // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
