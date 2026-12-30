/// @docImport 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ground_picture.dart';
import 'package:flutter_stratum_ui/src/components/common/model/modal_close_button/stratum_modal_close_button_custom_style.dart';
import 'package:meta/meta.dart';

/// What a [ModalLayout] and a component made for it hand each other.
///
/// The component puts one around the layout for its close button; the layout
/// puts one around each of its pages for the page's content, so a layout in the
/// content draws a close button of its own.
///
/// Internal: `layout.dart` does not export it.
@internal
class ModalPartsScope extends InheritedWidget {
  const new({
    super.key,
    this.isSheet = false,
    this.picture,
    this.closeButtonStyle,
    this.readsCloseLast = false,
    required super.child,
  });

  /// Whether the layout above shows a bottom or a floating sheet.
  final bool isSheet;

  /// Takes the picture that starts at the page's top edge, which the close
  /// button or the handle lies on; null where neither does.
  final MediaGroundPictureLink? picture;

  /// The look of the close button of the layout below, over its part style.
  final StratumModalCloseButtonCustomStyle? closeButtonStyle;

  /// Whether a screen reader reads the close button of the layout below after
  /// its content, as Tab reaches it, not by its place.
  final bool readsCloseLast;

  static ModalPartsScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ModalPartsScope>();

  @override
  bool updateShouldNotify(ModalPartsScope oldWidget) =>
      isSheet != oldWidget.isSheet ||
      !identical(picture, oldWidget.picture) ||
      closeButtonStyle != oldWidget.closeButtonStyle ||
      readsCloseLast != oldWidget.readsCloseLast;
}
