import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;
import 'package:flutter/services.dart' show TextEditingValue, TextSelection;
import 'package:flutter/widgets.dart'
    show
        Color,
        EditableTextState,
        FocusNode,
        GlobalKey,
        HitTestBehavior,
        Key,
        SelectionChangedCause,
        State,
        StatefulWidget,
        TextEditingController,
        TextSelectionGestureDetectorBuilder,
        TextSelectionGestureDetectorBuilderDelegate,
        Widget;
import 'package:flutter_stratum_ui/src/animations/shared_element/click_watch.dart';

/// Owns a text editor's selection gestures and when its touch selection
/// handles show.
///
/// The editor passes [editableTextKey] and [showsSelectionHandles] to its
/// `EditableText`, wraps its text in [selectionGestures], and passes
/// [handleSelectionChanged] as `onSelectionChanged`. It passes its selection
/// color through [selectionColorWhenFocused], so a field that lost focus keeps
/// its selection but paints no highlight.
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
      _SelectionGestures(delegate: this);

  bool _showsSelectionHandles = false;

  /// The text and selection at the last `onSelectionChanged` call.
  TextEditingValue? _reported;

  TextEditingController? _listenedController;

  /// Whether the editor draws the selection handles now.
  bool get showsSelectionHandles {
    _listenToWrites();
    return _showsSelectionHandles && !isSelectionDisabled && !_isReadOnlyCaret;
  }

  bool get _isReadOnlyCaret =>
      isSelectionReadOnly && selectionController.selection.isCollapsed;

  FocusNode? _listenedFocus;

  /// [color] while [node] has focus, else null, which paints no highlight;
  /// the editor builds again when the focus changes.
  Color? selectionColorWhenFocused(FocusNode node, Color color) {
    if (!identical(node, _listenedFocus)) {
      _listenedFocus?.removeListener(_rebuildOnFocusChange);
      _listenedFocus = node..addListener(_rebuildOnFocusChange);
    }
    return node.hasFocus ? color : null;
  }

  void _rebuildOnFocusChange() {
    if (mounted) setState(() {});
  }

  /// Hides the handles for the next build; call it inside `setState` when an
  /// edit session ends or starts, or when the editor writes the text itself.
  void hideSelectionHandles() => _showsSelectionHandles = false;

  @override
  void dispose() {
    _listenedController?.removeListener(_hideAfterWrite);
    _listenedFocus?.removeListener(_rebuildOnFocusChange);
    super.dispose();
  }

  /// Decides the handles after a selection change by [cause]: after a touch
  /// or stylus gesture only, as the platform text fields decide. A change
  /// with no cause (focus gained by Tab or by code) draws none.
  void handleSelectionChanged(
    TextSelection selection,
    SelectionChangedCause? cause,
  ) {
    _reported = TextEditingValue(
      text: selectionController.text,
      selection: selection,
    );
    final shows = _handlesShowFor(cause);
    if (shows == _showsSelectionHandles) return;
    setState(() => _showsSelectionHandles = shows);
  }

  /// Follows the controller, since `EditableText` reports no change to
  /// `onSelectionChanged` when code writes the selection or the text.
  void _listenToWrites() {
    final controller = selectionController;
    if (identical(controller, _listenedController)) return;
    _listenedController?.removeListener(_hideAfterWrite);
    _listenedController = controller..addListener(_hideAfterWrite);
    if (_differsFromReported(controller)) _showsSelectionHandles = false;
  }

  /// Hides the handles when the text or selection is not the one last
  /// reported: a gesture reports what it sets in the same call stack, right
  /// after its write, and recomputes the handles from its cause.
  void _hideAfterWrite() {
    final controller = _listenedController;
    if (!mounted || controller == null || !_showsSelectionHandles) return;
    if (!_differsFromReported(controller)) return;
    setState(() => _showsSelectionHandles = false);
  }

  bool _differsFromReported(TextEditingController controller) {
    final reported = _reported;
    return reported == null ||
        reported.text != controller.text ||
        reported.selection != controller.selection;
  }

  bool _handlesShowFor(SelectionChangedCause? cause) {
    if (!selectionGestures.shouldShowSelectionToolbar ||
        !selectionGestures.shouldShowSelectionHandles) {
      return false;
    }
    if (cause == null) return false;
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

/// Keeps a mouse click that slips on the editor from the drags of its page, and
/// opens the selection menu on a right click at the caret of an editor whose
/// selection has not changed since it took focus, such as one focused by code.
class _SelectionGestures extends TextSelectionGestureDetectorBuilder {
  new({required super.delegate});

  @override
  Widget buildGestureDetector({
    Key? key,
    HitTestBehavior? behavior,
    required Widget child,
  }) => ClickSurface(
    key: key,
    takesDrags: true,
    child: super.buildGestureDetector(behavior: behavior, child: child),
  );

  @override
  void onSecondaryTap() {
    super.onSecondaryTap();
    final isApple =
        defaultTargetPlatform == TargetPlatform.macOS ||
        defaultTargetPlatform == TargetPlatform.iOS;
    if (!isApple || !shouldShowSelectionToolbar) return;
    // Apple platforms only show the menu, which opens nothing until the
    // selection changes after a focus; toggling a hidden one builds it.
    editableText
      ..hideToolbar()
      ..toggleToolbar();
  }
}
