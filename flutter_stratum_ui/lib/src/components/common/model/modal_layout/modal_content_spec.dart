import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/modal_content_spec.freezed.dart';

/// What the content of a modal layout asks of the route around it.
///
/// Internal: `model.dart` does not export it.
@valueModel
abstract class ModalContentSpec with _$ModalContentSpec {
  const factory({
    @Default(false) bool isAlertDialog,
    required String name,
    String? description,
    @Default(true) bool dismissOnTapOutside,
    @Default(false) bool loading,
    String? loadingLabel,
    @Default(true) bool showLoadingLabel,
  }) = _ModalContentSpec;
}
