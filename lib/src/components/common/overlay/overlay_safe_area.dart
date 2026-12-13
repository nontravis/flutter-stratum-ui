import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Builds overlay content for the [safeArea] it is placed in.
@internal
typedef OverlaySafeAreaBuilder = Widget Function(
  BuildContext context,
  Rect safeArea,
);

/// Owns the fact that overlay content sits inside the screen safe area.
///
/// The builder gets that area, the screen of [overlaySize] less the padding
/// and the view insets. Those are the hosting overlay's, which the framework
/// hands overlay content, so a trigger whose own were zeroed by a safe area
/// or a resizing page still keeps the content clear of the status bar and the
/// keyboard. What it builds sees no screen padding on any side, so a scroll
/// view or a safe area inside it adds none of its own.
@internal
class OverlaySafeArea extends StatelessWidget {
  const new({super.key, required this.overlaySize, required this.builder});

  /// The size of the overlay the content is placed in.
  final Size overlaySize;

  final OverlaySafeAreaBuilder builder;

  @override
  Widget build(BuildContext context) {
    final screen = Offset.zero & overlaySize;
    final safeArea = MediaQuery.paddingOf(context)
        .deflateRect(MediaQuery.viewInsetsOf(context).deflateRect(screen));
    return MediaQuery.removePadding(
      context: context,
      removeLeft: true,
      removeTop: true,
      removeRight: true,
      removeBottom: true,
      child: builder(context, safeArea),
    );
  }
}
