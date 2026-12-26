import 'package:flutter_stratum_ui/src/components/feedback/progress_bar/bar_frame.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The loading bar of a media preview, which adds no semantics node and sends
/// no announcement: the preview's own name carries the state.
///
/// Not exported: the media preview draws it.
class MediaPreviewBar extends StatefulWidget {
  const new({super.key, required this.fraction, required this.themeMode});

  /// The share of the track to fill, from 0.0 to 1.0; null moves with no end.
  final double? fraction;

  /// The theme mode of the track and fill; null follows the app's.
  final ThemeMode? themeMode;

  @override
  State<MediaPreviewBar> createState() => _MediaPreviewBarState();
}

class _MediaPreviewBarState extends State<MediaPreviewBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _cycle = AnimationController(vsync: this);

  StratumTheme get _theme =>
      StratumTheme.of(context, themeMode: widget.themeMode);

  Duration get _length => _theme.component.indeterminateProgressBar.cycle;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncCycle();
  }

  @override
  void didUpdateWidget(MediaPreviewBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncCycle();
  }

  @override
  void dispose() {
    _cycle.dispose();
    super.dispose();
  }

  /// Runs the cycle only for a bar with no end, in an app that allows motion.
  void _syncCycle() {
    final length = _length;
    final runs =
        widget.fraction == null &&
        !context.reducesMotion &&
        length > Duration.zero;
    if (!runs) return _cycle.stop();
    if (_cycle.duration != length) {
      _cycle
        ..stop()
        ..duration = length;
    }
    if (!_cycle.isAnimating) _cycle.repeat();
  }

  @override
  Widget build(BuildContext context) {
    final theme = _theme;
    return linearBarFill(
      context: context,
      theme: theme,
      size: WidgetSize.small,
      color: barFillColor(theme, null, colored: false),
      value: widget.fraction,
      cycle: _cycle,
      holdStill: _length == Duration.zero,
    );
  }
}
