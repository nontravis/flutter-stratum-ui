import 'dart:async';

import 'package:desktop_drop/desktop_drop.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/file_drop/file_drop_adapter.dart';
import 'package:meta/meta.dart';

/// One wrapped target as the fake holds it: the callbacks it was handed last.
class FakeDropRegistration {
  bool enabled = true;
  late ValueChanged<FileDragInfo> onEnter;
  late ValueChanged<FileDragInfo> onMove;
  late VoidCallback onLeave;
  late FutureOr<void> Function(List<XFile>) onDrop;
}

/// Keeps the callbacks each wrapped target registered, in mount order, and
/// drives them as the OS bridge would.
class FakeFileDropAdapter implements FileDropAdapter {
  final List<FakeDropRegistration> registrations = [];

  /// The target of a drop scope's own wrapper, which mounts before every
  /// target below it.
  int get scopeTarget => 0;

  /// Each event is ignored for a target wrapped with `enabled: false`, as
  /// `desktop_drop` does.
  void enter(
    int target, {
    bool hasFiles = true,
    Offset position = Offset.zero,
  }) {
    final registration = registrations[target];
    if (!registration.enabled) return;
    registration.onEnter(
      FileDragInfo(hasFiles: hasFiles, globalPosition: position),
    );
  }

  void move(int target, {required Offset position}) {
    final registration = registrations[target];
    if (!registration.enabled) return;
    registration.onMove(FileDragInfo(hasFiles: true, globalPosition: position));
  }

  void leave(int target) {
    final registration = registrations[target];
    if (!registration.enabled) return;
    registration.onLeave();
  }

  /// Returns what the target's drop callback returns, which the bridge awaits
  /// before it releases the dropped files; most tests need not wait on it.
  @awaitNotRequired
  FutureOr<void> drop(int target, List<XFile> files) {
    final registration = registrations[target];
    if (!registration.enabled) return null;
    return registration.onDrop(files);
  }

  @override
  Widget wrap({
    required Widget child,
    required bool enabled,
    required ValueChanged<FileDragInfo> onEnter,
    required ValueChanged<FileDragInfo> onMove,
    required VoidCallback onLeave,
    required FutureOr<void> Function(List<XFile>) onDrop,
  }) => _FakeDropSlot(
    adapter: this,
    enabled: enabled,
    onEnter: onEnter,
    onMove: onMove,
    onLeave: onLeave,
    onDrop: onDrop,
    child: child,
  );
}

class _FakeDropSlot extends StatefulWidget {
  const new({
    required this.adapter,
    required this.enabled,
    required this.onEnter,
    required this.onMove,
    required this.onLeave,
    required this.onDrop,
    required this.child,
  });

  final FakeFileDropAdapter adapter;
  final bool enabled;
  final ValueChanged<FileDragInfo> onEnter;
  final ValueChanged<FileDragInfo> onMove;
  final VoidCallback onLeave;
  final FutureOr<void> Function(List<XFile>) onDrop;
  final Widget child;

  @override
  State<_FakeDropSlot> createState() => _FakeDropSlotState();
}

class _FakeDropSlotState extends State<_FakeDropSlot> {
  late final FakeDropRegistration _registration = FakeDropRegistration();

  void _sync() => _registration
    ..enabled = widget.enabled
    ..onEnter = widget.onEnter
    ..onMove = widget.onMove
    ..onLeave = widget.onLeave
    ..onDrop = widget.onDrop;

  @override
  void initState() {
    super.initState();
    _sync();
    widget.adapter.registrations.add(_registration);
  }

  @override
  void didUpdateWidget(_FakeDropSlot oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  @override
  void dispose() {
    widget.adapter.registrations.remove(_registration);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
