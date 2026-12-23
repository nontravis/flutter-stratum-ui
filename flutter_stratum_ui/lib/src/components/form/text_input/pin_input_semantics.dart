import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Gives the text field node of its [child] the field's own paste and set
/// text, in place of the editor's, and keeps the two as one node.
///
/// The editor offers them only while it has focus and the clipboard holds text,
/// and its paste inserts at the caret. A null callback adds no action.
class PinFieldSemantics extends SingleChildRenderObjectWidget {
  const new({
    super.key,
    required super.child,
    required this.onPaste,
    required this.onSetText,
  });

  /// Replaces the code with the clipboard's digits.
  final VoidCallback? onPaste;

  /// Replaces the code with the digits of the given text.
  final SetTextHandler? onSetText;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderPinFieldSemantics(onPaste, onSetText);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderPinFieldSemantics).update(onPaste, onSetText);
  }
}

class _RenderPinFieldSemantics extends RenderProxyBox {
  new(this._onPaste, this._onSetText);

  VoidCallback? _onPaste;

  SetTextHandler? _onSetText;

  void update(VoidCallback? onPaste, SetTextHandler? onSetText) {
    if (onPaste == _onPaste && onSetText == _onSetText) return;
    _onPaste = onPaste;
    _onSetText = onSetText;
    markNeedsSemanticsUpdate();
  }

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    config.childConfigurationsDelegate = (configs) {
      final result = ChildSemanticsConfigurationsResultBuilder();
      for (final child in configs) {
        // On the field's own config: two configs that hold one action cannot
        // merge, so an outer node would split the field in two.
        if (child.isTextField) {
          if (_onPaste case final onPaste?) child.onPaste = onPaste;
          if (_onSetText case final onSetText?) child.onSetText = onSetText;
        }
        result.markAsMergeUp(child);
      }
      return result.build();
    };
  }
}
