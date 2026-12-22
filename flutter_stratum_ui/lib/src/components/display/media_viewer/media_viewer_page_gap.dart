import 'package:material_ui/material_ui.dart' hide Badge;

/// Shifts [child] along the reading direction by [gap] for each page it lies
/// from the page [controller] shows, clipped to its slot.
class MediaViewerPageGap extends StatelessWidget {
  const new({
    super.key,
    required this.controller,
    required this.index,
    required this.child,
  });

  /// The logical px between two pages that move together.
  static const double gap = 16;

  final PageController controller;
  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final sign = Directionality.of(context) == TextDirection.rtl ? -1.0 : 1.0;
    return ClipRect(
      child: AnimatedBuilder(
        animation: controller,
        child: RepaintBoundary(child: child),
        builder: (context, child) {
          final page = controller.hasClients ? controller.page : null;
          final shift = page == null ? 0.0 : (index - page) * gap * sign;
          return Transform.translate(offset: Offset(shift, 0), child: child);
        },
      ),
    );
  }
}
