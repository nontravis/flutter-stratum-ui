import 'dart:async';

import 'package:desktop_drop/desktop_drop.dart';
import 'package:flutter/foundation.dart' show ValueListenable, describeIdentity;
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/file_drop/file_drop_adapter.dart';
import 'package:flutter_stratum_ui/src/components/common/file_drop/file_drop_dim.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:meta/meta.dart';

/// A drop target as its [FileDropScope] drives it.
@internal
abstract interface class FileDropTargetHandle {
  /// Whether the target takes a drop over no secondary target.
  bool get primary;

  /// The corner radius of the target's area.
  BorderRadius get borderRadius;

  /// The target's area in the scope's coordinates, or null while unmounted.
  Rect? get rect;

  /// Shows or hides the target's `dragged` look.
  void setDragged(bool dragged);

  /// Gives the target the files of a drop and returns the app's future, which
  /// the bridge awaits before it releases the files.
  FutureOr<void> deliver(List<XFile> files);
}

/// Routes an OS file drag over a page to its primary `FileDropTarget`.
///
/// `desktop_drop` sends a drag to the innermost target under the pointer, so
/// the scope's own page-wide wrapper receives the drag only over no target.
/// Over a target, `desktop_drop` sends the scope's wrapper a leave; the scope
/// keeps its session open across that leave.
class FileDropScope extends StatefulWidget {
  const new({super.key, required this.child});

  final Widget child;

  /// The scope above [context], or null when the page has none.
  @internal
  static FileDropScopeState? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_FileDropRegistry>()?.scope;

  @override
  State<FileDropScope> createState() => FileDropScopeState();
}

/// The state of a [FileDropScope], which owns the drag session.
@internal
class FileDropScopeState extends State<FileDropScope> {
  final List<FileDropTargetHandle> _targets = [];
  final Set<Object> _receivers = {};
  FileDropTargetHandle? _secondary;
  final ValueNotifier<bool> _dragging = ValueNotifier(false);
  bool _isEndCheckScheduled = false;
  bool _isPrimaryCheckScheduled = false;
  bool _isLookSyncScheduled = false;

  /// Whether a drag carrying a file is over the page.
  @visibleForTesting
  bool get isDragging => _dragging.value;

  /// Whether a drag carrying a file is over the page, as a listenable.
  @internal
  ValueListenable<bool> get dragging => _dragging;

  /// The rounded area of each registered target, in the scope's coordinates.
  @internal
  Iterable<RRect> get targetShapes sync* {
    for (final target in _targets) {
      final rect = target.rect;
      if (rect != null) yield target.borderRadius.toRRect(rect);
    }
  }

  /// The primary among [targets], in registration order: the last one, which a
  /// release build uses when a scope holds more than one.
  @visibleForTesting
  static FileDropTargetHandle? resolvePrimary(
    Iterable<FileDropTargetHandle> targets,
  ) => targets.where((target) => target.primary).lastOrNull;

  /// The target that takes a drop over no secondary, or null when none does.
  @visibleForTesting
  FileDropTargetHandle? get primaryTarget => resolvePrimary(_targets);

  /// Adds a [target] that takes drops and shows; any other never registers.
  ///
  /// A debug build fails an assertion after the frame when the scope then holds
  /// a second primary. The check waits for the frame because a list that swaps
  /// a keyed target registers the new one before it deactivates the old one.
  @internal
  void register(FileDropTargetHandle target) {
    _targets.add(target);
    assert(_scheduleSinglePrimaryCheck(), 'unreachable');
    _scheduleLookSync();
  }

  bool _scheduleSinglePrimaryCheck() {
    if (_isPrimaryCheckScheduled) return true;
    _isPrimaryCheckScheduled = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _isPrimaryCheckScheduled = false;
      assert(
        !mounted || _targets.where((target) => target.primary).length < 2,
        '${describeIdentity(widget)} (key: ${widget.key}) holds two primary '
        'drop targets; mark only one `FileDropTarget` as primary.',
      );
    });
    return true;
  }

  /// Removes [target]; when a drag over it is live, the page takes the drag
  /// over, as the pointer is still over the page.
  @internal
  void unregister(FileDropTargetHandle target) {
    _targets.remove(target);
    if (_secondary == target) _secondary = null;
    if (_receivers.remove(target) && _dragging.value) _receivers.add(this);
    _scheduleLookSync();
  }

  /// Shows the dragged look on the right targets after the frame, once a
  /// target joins or leaves during a drag. It waits for the frame because a
  /// target joins and leaves while the tree builds.
  void _scheduleLookSync() {
    if (!_dragging.value || _isLookSyncScheduled) return;
    _isLookSyncScheduled = true;
    SchedulerBinding.instance
      ..addPostFrameCallback((_) {
        _isLookSyncScheduled = false;
        if (mounted) _syncLooks();
      })
      ..scheduleFrame();
  }

  void _syncLooks() {
    if (!_dragging.value) return;
    final primary = primaryTarget;
    for (final target in _targets) {
      target.setDragged(
        identical(target, _secondary) ||
            (identical(target, primary) && _secondary == null),
      );
    }
  }

  /// A drag over [target]'s own area; a primary target acts as the page.
  @internal
  void enterTarget(FileDropTargetHandle target, FileDragInfo info) =>
      _enter(info, target.primary ? null : target);

  /// A drag that left [target]'s own area.
  @internal
  void leaveTarget(FileDropTargetHandle target) =>
      _leave(target.primary ? this : target);

  /// A drop on [target]'s own area; returns the future of the app's reads.
  @internal
  FutureOr<void> dropOnTarget(FileDropTargetHandle target, List<XFile> files) {
    if (target.primary) return _drop(files);
    _end();
    return target.deliver(files);
  }

  void _enterPage(FileDragInfo info) => _enter(info, null);

  void _leavePage() => _leave(this);

  void _enter(FileDragInfo info, FileDropTargetHandle? secondary) {
    if (!info.hasFiles) return;
    _receivers.add(secondary ?? this);
    _dragging.value = true;
    if (_secondary != secondary) _secondary?.setDragged(false);
    _secondary = secondary;
    primaryTarget?.setDragged(secondary == null);
    secondary?.setDragged(true);
  }

  /// Ends the session at the drop, then returns the future of the primary's
  /// reads, so the dim does not wait on them.
  FutureOr<void> _drop(List<XFile> files) {
    final primary = primaryTarget;
    _end();
    return primary?.deliver(files);
  }

  /// Ends the session after the frame unless a receiver entered meanwhile, so
  /// a leave and an enter in one frame do not flicker the dim.
  void _leave(Object receiver) {
    if (!_receivers.remove(receiver) || _isEndCheckScheduled) return;
    _isEndCheckScheduled = true;
    SchedulerBinding.instance
      ..addPostFrameCallback((_) {
        _isEndCheckScheduled = false;
        if (mounted && _receivers.isEmpty) _end();
      })
      ..scheduleFrame();
  }

  void _end() {
    _receivers.clear();
    _dragging.value = false;
    _secondary = null;
    for (final target in _targets) {
      target.setDragged(false);
    }
  }

  @override
  void dispose() {
    _dragging.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _FileDropRegistry(
    scope: this,
    child: FileDropAdapterScope.of(context).wrap(
      enabled: true,
      onEnter: _enterPage,
      onMove: _enterPage,
      onLeave: _leavePage,
      onDrop: _drop,
      child: StackLayout(
        fit: StackFit.passthrough,
        clipBehavior: Clip.none,
        children: [
          widget.child,
          Positioned.fill(
            child: IgnorePointer(child: FileDropDim(scope: this)),
          ),
        ],
      ),
    ),
  );
}

class _FileDropRegistry extends InheritedWidget {
  const new({required this.scope, required super.child});

  final FileDropScopeState scope;

  @override
  bool updateShouldNotify(_FileDropRegistry oldWidget) => false;
}
