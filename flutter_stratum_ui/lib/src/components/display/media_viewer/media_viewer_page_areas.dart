import 'package:flutter/scheduler.dart' show SchedulerBinding;
import 'package:flutter_stratum_ui/src/components/common/layout/page_areas.dart';
import 'package:flutter_stratum_ui/src/components/common/model/page_layout/page_areas.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_chrome_extents.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_chrome_visibility.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Publishes the viewer's page areas, as a `PageLayout` does its own, so a
/// notice keeps clear of the controls at the viewer's bottom.
///
/// The areas come from the viewer's box and [extents] at rest, so no drag,
/// fade, or slide of the controls moves a notice. The room at the bottom ends
/// once the controls have faded out, and is back as they start to show.
class MediaViewerPageAreas extends StatefulWidget {
  const new({
    super.key,
    required this.visibility,
    required this.extents,
    required this.child,
  });

  final MediaViewerChromeVisibility visibility;
  final MediaViewerChromeExtents extents;

  /// The whole viewer.
  final Widget child;

  @override
  State<MediaViewerPageAreas> createState() => MediaViewerPageAreasState();
}

/// The state of [MediaViewerPageAreas], which hears the controls' fade end.
class MediaViewerPageAreasState extends State<MediaViewerPageAreas> {
  final _handle = PageAreasHandle();
  PageAreasController? _registry;

  /// Whether the controls take their room: from the start of a show to the end
  /// of a hide.
  bool _hasControls = true;

  @override
  void initState() {
    super.initState();
    widget.visibility.addListener(_onVisibility);
    widget.extents.addListener(_publish);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _register();
  }

  @override
  void didUpdateWidget(MediaViewerPageAreas oldWidget) {
    super.didUpdateWidget(oldWidget);
    _register();
  }

  @override
  void dispose() {
    widget.visibility.removeListener(_onVisibility);
    widget.extents.removeListener(_publish);
    _handle.detach();
    _leave(_registry);
    _handle.dispose();
    super.dispose();
  }

  /// Drops the handle from [registry] after the frame, mounted or not.
  void _leave(PageAreasController? registry) {
    if (registry == null) return;
    SchedulerBinding.instance.addPostFrameCallback(
      (_) => registry.remove(_handle),
    );
  }

  /// Takes the end of the controls' fade, whichever way it went.
  void onFadeEnd() => _afterFrame(() {
    if (!widget.visibility.isShown) _setControls(false);
  });

  /// Reads the visibility after the frame, so a show that a hide follows at
  /// once, and that so starts no fade, takes no room.
  void _onVisibility() => _afterFrame(() {
    if (widget.visibility.isShown) _setControls(true);
  });

  void _setControls(bool value) {
    _hasControls = value;
    _publish();
  }

  /// Joins the nearest registry, with no dependency on what others write there.
  void _register() {
    final registry = PageAreasRegistry.controllerOf(context);
    if (identical(registry, _registry)) return;
    _leave(_registry);
    _registry = registry;
    _afterFrame(() {
      registry?.add(_handle);
      _publish();
    });
  }

  /// Runs [change] after the frame, since a write rebuilds the registry's
  /// readers, which sit above this widget.
  void _afterFrame(VoidCallback change) =>
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted) change();
      });

  void _publish() {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return;
    final bottom = _hasControls ? widget.extents.value.bottom : 0.0;
    _handle.value = PageAreas(
      body: box.localToGlobal(Offset.zero) & box.size,
      footerTop: bottom == 0
          ? null
          : box.localToGlobal(Offset(0, box.size.height - bottom)).dy,
    );
  }

  @override
  Widget build(BuildContext context) => PageAreasProbe(
    handle: _handle,
    child: PageAreasReporter(report: (_) => _publish(), child: widget.child),
  );
}
