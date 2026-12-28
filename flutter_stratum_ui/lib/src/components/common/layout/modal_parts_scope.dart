/// @docImport 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ground_picture.dart';
import 'package:flutter_stratum_ui/src/components/common/model/modal_close_button/stratum_modal_close_button_custom_style.dart';
import 'package:meta/meta.dart';

/// What a [ModalLayout] and a component made for it hand each other.
///
/// The component puts one with its [closeButtonStyle] around the layout; the
/// layout puts one around each of its pages, with no style, so a layout inside
/// it draws its own close button.
///
/// Internal: `layout.dart` does not export it.
@internal
class ModalPartsScope extends InheritedWidget {
  const new({
    super.key,
    this.isSheet = false,
    this.picture,
    this.closeButtonStyle,
    required super.child,
  });

  /// Whether the layout above shows a bottom or a floating sheet.
  final bool isSheet;

  /// Takes the picture that starts at the page's top edge, which the close
  /// button or the handle lies on; null where neither does.
  final MediaGroundPictureLink? picture;

  /// The look of the close button of the layout below, over its part style.
  final StratumModalCloseButtonCustomStyle? closeButtonStyle;

  static ModalPartsScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ModalPartsScope>();

  @override
  bool updateShouldNotify(ModalPartsScope oldWidget) =>
      isSheet != oldWidget.isSheet ||
      !identical(picture, oldWidget.picture) ||
      closeButtonStyle != oldWidget.closeButtonStyle;
}
