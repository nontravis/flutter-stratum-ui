import 'package:flutter_stratum_ui/src/animations/screen_transition.dart'
    show curveOf;
import 'package:flutter_stratum_ui/src/components/common/loading/loading_fraction.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Fades [child] in over what lies under it once [isReady], by the motion a
/// picture arrives with, and shows it at once under reduced motion.
///
/// While it fades it stands on the viewer's own ground, so at the end nothing
/// under it shows through. [onEnd] runs once, after a frame at full strength.
class MediaViewerArrival extends StatefulWidget {
  const new({
    super.key,
    this.isReady = true,
    required this.onEnd,
    required this.child,
  });

  final bool isReady;
  final VoidCallback onEnd;
  final Widget child;

  @override
  State<MediaViewerArrival> createState() => _MediaViewerArrivalState();
}

class _MediaViewerArrivalState extends State<MediaViewerArrival>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fade;
  bool _hasEnded = false;

  @override
  void initState() {
    super.initState();
    _fade = AnimationController(vsync: this)..addStatusListener(_onStatus);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _start();
  }

  @override
  void didUpdateWidget(MediaViewerArrival oldWidget) {
    super.didUpdateWidget(oldWidget);
    _start();
  }

  void _start() {
    if (!widget.isReady || _fade.duration != null) return;
    _fade
      ..duration = loadingFillDuration(
        context,
        StratumTheme.of(context).animation,
      )
      ..forward();
  }

  @override
  void dispose() {
    _fade.dispose();
    super.dispose();
  }

  void _onStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    // Without motion it ends inside the build that starts it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() => _hasEnded = true);
      widget.onEnd();
    });
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _fade.drive(
      CurveTween(curve: curveOf(StratumTheme.of(context).animation.normal)),
    ),
    // A screen reader hears the file from its first frame.
    alwaysIncludeSemantics: true,
    child: ColoredBox(
      // A drag to close shows the opener around the pages.
      color: _hasEnded ? Colors.transparent : mediaViewerGroundOf(context),
      child: widget.child,
    ),
  );
}

/// The viewer's black, behind what must hide what lies under it.
Color mediaViewerGroundOf(BuildContext context) => StratumTheme.of(
  context,
  themeMode: ThemeMode.dark,
).color.background.defaults.normal;
