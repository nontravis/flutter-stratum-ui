/// @docImport 'package:flutter_stratum_ui/src/components/feedback/list_skeleton/list_skeleton.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/feedback/oval_skeleton/oval_skeleton.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/feedback/square_skeleton/square_skeleton.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/feedback/text_skeleton/text_skeleton.dart';
library;

import 'package:flutter/semantics.dart';
import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/feedback/skeleton/skeleton_shape.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:skeletonizer/skeletonizer.dart' hide ShimmerEffect;

/// Turns its [child] widget tree into skeleton shapes on one shared shimmer
/// while [enabled], so a screen keeps its real shape while its data loads.
///
/// Also called: Skeleton screen, Skeletonizer, Shimmer.
///
/// Draws the text, images, and icons of [child] as skeleton shapes on the
/// theme's loading colors, ignores taps on it, takes its nodes out of the Tab
/// order, and reads to a screen reader as one busy node with the built-in
/// loading label. A skeleton shape inside it joins the one shimmer. The
/// shimmer stops on the base color while `context.reducesMotion` is true.
/// Disabled, it shows [child] as normal.
///
/// ## Use when
///
/// - A screen or a list of real widgets waits for its data and a skeleton of
///   its own would drift from it
/// - Many skeleton shapes show on one screen; put them all under one
///   [StratumSkeleton], which runs one ticker and one shimmer, where each
///   bare shape runs its own
///
/// ## Don't use when
///
/// - One placeholder is enough; use [StratumSquareSkeleton],
///   [StratumOvalSkeleton], [StratumTextSkeleton], or [StratumListSkeleton]
///   instead
/// - The load can fail; show the failure in [child] once it is known
///
/// ## Accessibility
///
/// - Exposes one busy node with the built-in loading label and hides the
///   text of [child] while enabled
/// - Takes the nodes of [child] out of the Tab order and ignores taps while
///   enabled
/// - Honors reduced motion by showing the shapes without the shimmer
class StratumSkeleton extends StratumStatelessWidget {
  const new({
    super.key,
    this.enabled = true,
    required this.child,
    super.themeMode,
  });

  /// True draws [child] as skeleton shapes; false shows it as normal.
  final bool enabled;

  /// The widget tree to draw as skeleton shapes.
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      _SkeletonHost(enabled: enabled, themeMode: themeMode, child: child);
}

/// Holds the key that keeps the child's state across `enabled` switches:
/// `skeletonizer` swaps its render object for a plain subtree on a switch, so
/// without a [GlobalKey] the child would mount again each time.
class _SkeletonHost extends StatefulWidget {
  const new({
    required this.enabled,
    required this.themeMode,
    required this.child,
  });

  final bool enabled;
  final ThemeMode? themeMode;
  final Widget child;

  @override
  State<_SkeletonHost> createState() => _SkeletonHostState();
}

class _SkeletonHostState extends State<_SkeletonHost> {
  final GlobalKey _childKey = GlobalKey();

  @override
  void didUpdateWidget(_SkeletonHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.enabled && !oldWidget.enabled) _releaseChildFocus();
  }

  /// Drops the focus a node of the child holds. `skeletonizer` mounts the
  /// excluding subtree anew on a switch, so [ExcludeFocus] never sees it.
  /// Unfocuses the outermost focus node of the child: unfocusing the held node
  /// hands focus to its enclosing scope, which lies inside the child when the
  /// child nests a focus scope.
  void _releaseChildFocus() {
    final focused = FocusManager.instance.primaryFocus;
    if (focused == null) return;
    FocusNode? outermost;
    for (final node in [focused, ...focused.ancestors]) {
      if (!_isInChild(node)) break;
      outermost = node;
    }
    outermost?.unfocus();
  }

  bool _isInChild(FocusNode node) {
    final child = _childKey.currentContext;
    if (child == null) return false;
    var inside = false;
    node.context?.visitAncestorElements((ancestor) {
      inside = identical(ancestor, child);
      return !inside;
    });
    return inside;
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.enabled;
    return Semantics(
      container: enabled,
      role: enabled ? SemanticsRole.loadingSpinner : null,
      label: enabled ? builtInLabelsOf(context).loadingLabel : null,
      child: SkeletonModeScope(
        enabled: enabled,
        child: Skeletonizer(
          enabled: enabled,
          ignorePointers: true,
          effect: skeletonEffect(context, themeMode: widget.themeMode),
          child: ExcludeSemantics(
            excluding: enabled,
            child: ExcludeFocus(
              excluding: enabled,
              child: KeyedSubtree(key: _childKey, child: widget.child),
            ),
          ),
        ),
      ),
    );
  }
}
