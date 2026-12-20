import 'dart:async';

import 'package:desktop_drop/desktop_drop.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/file_drop/file_drop_adapter.dart';
import 'package:flutter_stratum_ui/src/components/common/file_drop/file_drop_scope.dart';

/// An area that takes files dropped from the operating system.
///
/// With no drop scope above, it takes a drop only over its own area and
/// reports [builder]'s `dragged` as true only while the drag is over it. Under
/// a [FileDropScope], the scope decides which target shows `dragged`; a target
/// hidden by an offstage route, an `IndexedStack`, or a `Visibility` leaves
/// the scope until it shows again.
class FileDropTarget extends StatefulWidget {
  const new({
    super.key,
    required this.builder,
    this.primary = false,
    this.borderRadius = BorderRadius.zero,
    this.disabled = false,
    this.onFilesDropped,
  });

  /// Builds the area; `dragged` is true while a drag is over it.
  final Widget Function(BuildContext context, bool dragged) builder;

  /// Whether the area takes a page drop over no other target; only under a
  /// [FileDropScope].
  final bool primary;

  /// The corner radius of the area, so the page dim under a [FileDropScope]
  /// leaves its corners dimmed as the area's own look draws them.
  final BorderRadius borderRadius;

  /// Whether the area takes no drop; a disabled target never shows `dragged`.
  final bool disabled;

  /// Called with the files of a drop on this area; null makes the area take
  /// no drop, as [disabled] does.
  ///
  /// Read the files inside the callback and return the future of the reads:
  /// the operating system may release a dropped file once that future
  /// completes.
  final FutureOr<void> Function(List<XFile> files)? onFilesDropped;

  @override
  State<FileDropTarget> createState() => _FileDropTargetState();
}

class _FileDropTargetState extends State<FileDropTarget>
    implements FileDropTargetHandle {
  /// The scope above, which routes this target's drag events.
  FileDropScopeState? _scope;

  /// The scope this target is registered with, while it takes drops and shows.
  FileDropScopeState? _joined;
  bool _isShown = true;
  bool _dragged = false;

  bool get _takesDrops => !widget.disabled && widget.onFilesDropped != null;

  @override
  bool get primary => widget.primary;

  @override
  BorderRadius get borderRadius => widget.borderRadius;

  @override
  Rect? get rect {
    final box = context.findRenderObject();
    final scopeBox = _scope?.context.findRenderObject();
    if (box is! RenderBox || scopeBox is! RenderBox) return null;
    if (!box.attached || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero, ancestor: scopeBox) & box.size;
  }

  @override
  void setDragged(bool dragged) => _setDragged(dragged);

  @override
  FutureOr<void> deliver(List<XFile> files) => _handleDrop(files);

  void _setDragged(bool dragged) {
    if (_dragged == dragged) return;
    setState(() => _dragged = dragged);
  }

  /// Ends the dragged look at once, then hands the files on and returns the
  /// app's future, so the bridge keeps the files readable until it completes.
  FutureOr<void> _handleDrop(List<XFile> files) {
    _setDragged(false);
    final onFilesDropped = widget.onFilesDropped;
    if (widget.disabled || onFilesDropped == null) return null;
    return onFilesDropped(List.unmodifiable(files));
  }

  void _handleEnter(FileDragInfo info) {
    final scope = _scope;
    if (scope != null) return scope.enterTarget(this, info);
    _setDragged(info.hasFiles && _takesDrops);
  }

  void _handleLeave() {
    final scope = _scope;
    if (scope == null) return _setDragged(false);
    scope.leaveTarget(this);
  }

  FutureOr<void> _handleWrappedDrop(List<XFile> files) {
    final scope = _scope;
    if (scope == null) return _handleDrop(files);
    return scope.dropOnTarget(this, files);
  }

  /// Joins the scope while the target takes drops and shows, and leaves it
  /// otherwise; a primary change joins again so the scope sees it.
  void _syncScope({bool isPrimaryChanged = false}) {
    final isActive = _takesDrops && _isShown;
    if (!isActive) _dragged = false;
    final scope = isActive ? _scope : null;
    if (identical(scope, _joined) && !isPrimaryChanged) return;
    _joined?.unregister(this);
    _joined = scope;
    scope?.register(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _scope = FileDropScope.maybeOf(context);
    _isShown = TickerMode.valuesOf(context).enabled && Visibility.of(context);
    _syncScope();
  }

  @override
  void didUpdateWidget(FileDropTarget oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncScope(isPrimaryChanged: widget.primary != oldWidget.primary);
  }

  @override
  void deactivate() {
    _joined?.unregister(this);
    _joined = null;
    super.deactivate();
  }

  @override
  void activate() {
    super.activate();
    _scope = FileDropScope.maybeOf(context);
    _syncScope();
  }

  @override
  Widget build(BuildContext context) => FileDropAdapterScope.of(context).wrap(
    enabled: _takesDrops,
    onEnter: _handleEnter,
    onMove: (_) {},
    onLeave: _handleLeave,
    onDrop: _handleWrappedDrop,
    child: widget.builder(context, _dragged && _takesDrops),
  );
}
