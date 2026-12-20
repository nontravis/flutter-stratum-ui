import 'dart:async';

import 'package:desktop_drop/desktop_drop.dart';
import 'package:flutter/widgets.dart';
import 'package:meta/meta.dart';

/// The seam between a drop target and the OS drag and drop bridge, so widget
/// tests drive a drag with a fake instead of a native event.
@internal
abstract interface class FileDropAdapter {
  /// Wraps [child] so the OS drag over its area reaches the callbacks.
  ///
  /// With [enabled] false the wrapped area takes no drag.
  Widget wrap({
    required Widget child,
    required bool enabled,
    required ValueChanged<FileDragInfo> onEnter,
    required ValueChanged<FileDragInfo> onMove,
    required VoidCallback onLeave,
    required FutureOr<void> Function(List<XFile>) onDrop,
  });
}

/// What a drag over a wrapped area tells before the drop.
@internal
final class FileDragInfo {
  const new({required this.hasFiles, required this.globalPosition});

  /// Whether the drag carries at least one file.
  final bool hasFiles;

  /// The pointer position in global coordinates.
  final Offset globalPosition;
}

/// The files among [items], in order, dropping folders, text, and URLs.
@internal
List<XFile> filesOf(List<DropItem> items) => [
  for (final item in items)
    if (item is DropFileItem) item.file,
];

/// The adapter over the `desktop_drop` bridge, taking file drags only.
@internal
class DesktopDropAdapter implements FileDropAdapter {
  const new();

  @override
  Widget wrap({
    required Widget child,
    required bool enabled,
    required ValueChanged<FileDragInfo> onEnter,
    required ValueChanged<FileDragInfo> onMove,
    required VoidCallback onLeave,
    required FutureOr<void> Function(List<XFile>) onDrop,
  }) => DropTarget(
    acceptedKinds: const {DropItemKind.file},
    enabled: enabled,
    onEnter: (details) => onEnter(_infoOf(details)),
    onMove: (details) => onMove(_infoOf(details)),
    onLeave: onLeave,
    onDrop: (details) => onDrop(filesOf(details.items)),
    child: child,
  );

  static FileDragInfo _infoOf(DragDetails details) => FileDragInfo(
    hasFiles: details.items.any((item) => item.kind == DropItemKind.file),
    globalPosition: details.globalPosition,
  );
}

/// An adapter that takes no drag, so a target builds with no native bridge.
///
/// Internal: tests reach it through `useInertFileDropBridge`.
@internal
class InertFileDropAdapter implements FileDropAdapter {
  const new();

  @override
  Widget wrap({
    required Widget child,
    required bool enabled,
    required ValueChanged<FileDragInfo> onEnter,
    required ValueChanged<FileDragInfo> onMove,
    required VoidCallback onLeave,
    required FutureOr<void> Function(List<XFile>) onDrop,
  }) => child;
}

/// The adapter a target uses with no [FileDropAdapterScope] above it.
@internal
FileDropAdapter defaultFileDropAdapter = const DesktopDropAdapter();

/// Replaces the adapter the drop targets below it use; with none above, they
/// use [defaultFileDropAdapter].
@internal
class FileDropAdapterScope extends InheritedWidget {
  const new({super.key, required this.adapter, required super.child});

  final FileDropAdapter adapter;

  /// The adapter of the nearest scope above [context], else the default one.
  static FileDropAdapter of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<FileDropAdapterScope>()
          ?.adapter ??
      defaultFileDropAdapter;

  @override
  bool updateShouldNotify(FileDropAdapterScope oldWidget) =>
      adapter != oldWidget.adapter;
}
