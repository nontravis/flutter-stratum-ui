import 'package:flutter/services.dart' show TextSelection;
import 'package:flutter/widgets.dart'
    show
        EditableTextState,
        GlobalKey,
        SelectionChangedCause,
        State,
        StatefulWidget,
        TextEditingController,
        TextSelectionGestureDetectorBuilder,
        TextSelectionGestureDetectorBuilderDelegate;

/// Owns a text editor's selection gestures and when its touch selection
/// handles show.
///
/// The editor passes [editableTextKey] and [showsSelectionHandles] to its
/// `EditableText`, wraps its text in [selectionGestures], and passes
/// [handleSelectionChanged] as `onSelectionChanged`.
///
/// Internal: no barrel exports this file.
mixin TouchSelectionHandles<T extends StatefulWidget> on State<T>
    implements TextSelectionGestureDetectorBuilderDelegate {
  /// The controller whose text and selection decide the handles.
  TextEditingController get selectionController;

  /// Whether the editor takes no edits now.
  bool get isSelectionReadOnly;

  /// Whether the editor is disabled, by its own prop or an ancestor; a
  /// disabled editor draws no handles.
  bool get isSelectionDisabled;

  @override
  final GlobalKey<EditableTextState> editableTextKey =
      GlobalKey<EditableTextState>();

  @override
  bool get forcePressEnabled => false;

  @override
  bool get selectionEnabled => true;

  /// The gesture builder the editor wraps its text in.
  late final TextSelectionGestureDetectorBuilder selectionGestures =
      TextSelectionGestureDetectorBuilder(delegate: this);

  bool _showsSelectionHandles = false;

  /// Whether the editor draws the selection handles now.
  bool get showsSelectionHandles =>
      _showsSelectionHandles && !isSelectionDisabled && !_isReadOnlyCaret;

  bool get _isReadOnlyCaret =>
      isSelectionReadOnly && selectionController.selection.isCollapsed;

  /// Hides the handles for the next build; call it inside `setState` when an
  /// edit session ends or starts, or when the editor writes the text itself.
  void hideSelectionHandles() => _showsSelectionHandles = false;

  /// Decides the handles after a selection change by [cause]: after a touch
  /// or stylus gesture only, as the platform text fields decide.
  void handleSelectionChanged(
    TextSelection selection,
    SelectionChangedCause? cause,
  ) {
    final shows = _handlesShowFor(cause);
    if (shows == _showsSelectionHandles) return;
    setState(() => _showsSelectionHandles = shows);
  }

  bool _handlesShowFor(SelectionChangedCause? cause) {
    if (!selectionGestures.shouldShowSelectionToolbar ||
        !selectionGestures.shouldShowSelectionHandles) {
      return false;
    }
    if (isSelectionDisabled) return false;
    if (cause == SelectionChangedCause.keyboard) return false;
    if (_isReadOnlyCaret) return false;
    if (cause == SelectionChangedCause.longPress ||
        cause == SelectionChangedCause.stylusHandwriting) {
      return true;
    }
    return selectionController.text.isNotEmpty;
  }
}
