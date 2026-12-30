import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/modal_layout_custom_style.freezed.dart';

/// One `WidgetStyle` per part of a `ModalLayout`, each merged field by
/// field over the theme defaults.
///
/// Register one app-wide through `StratumThemeApplication(
/// componentPartDefaults: (theme) =>
/// {ModalLayout: ModalLayoutCustomStyle(...)})`; it has value equality, so an
/// equal map from a new builder call rebuilds no modal layout.
@valueModel
class ModalLayoutCustomStyle with _$ModalLayoutCustomStyle {
  const new({
    this.surface,
    this.top,
    this.pageTop,
    this.tab,
    this.body,
    this.handle,
    this.close,
  });

  /// The card or sheet that holds the slots: fill, shadow, corners, width,
  /// and padding.
  final WidgetStyle? surface;

  /// The box around `ModalLayout.top`.
  final WidgetStyle? top;

  /// The box around the top slot of every page past the first, header
  /// included; null takes the theme's top style, never [top].
  final WidgetStyle? pageTop;

  /// The box around `ModalLayout.tab`.
  final WidgetStyle? tab;

  /// The box around `ModalLayout.body`, which scrolls inside it.
  final WidgetStyle? body;

  /// The drag handle pill of a bottom or floating sheet.
  final WidgetStyle? handle;

  /// The box around the close icon.
  final WidgetStyle? close;

  /// Returns a copy where each part merges [other]'s part over this one
  /// through [WidgetStyle.merge].
  ModalLayoutCustomStyle merge(ModalLayoutCustomStyle? other) {
    if (other == null) return this;
    return ModalLayoutCustomStyle(
      surface: _mergePart(surface, other.surface),
      top: _mergePart(top, other.top),
      pageTop: _mergePart(pageTop, other.pageTop),
      tab: _mergePart(tab, other.tab),
      body: _mergePart(body, other.body),
      handle: _mergePart(handle, other.handle),
      close: _mergePart(close, other.close),
    );
  }

  static WidgetStyle? _mergePart(WidgetStyle? base, WidgetStyle? other) =>
      base?.merge(other) ?? other;
}
