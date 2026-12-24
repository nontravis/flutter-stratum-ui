import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/model/solid_fill.dart';
import 'package:flutter_stratum_ui/src/components/common/model/spinner/stratum_spinner_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_bar_fill.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_asset_view.dart';

/// The layer that blocks what it covers while [loading]:
/// built only while [loading] holds or its fade-out runs, so its spinner
/// schedules no frame once hidden. It paints [wash] under its content and
/// declares the wash's color at this frame to the system bars, and announces
/// [label] in place of the built-in loading label; its default content draws
/// [label], else the built-in loading label, under itself when [showLabel].
/// It absorbs pointers and leaves the semantics behind it to its caller.
///
/// Internal: `layout.dart` does not export it.
@internal
class LoadingLayer extends StatefulWidget {
  const new({
    super.key,
    required this.builder,
    required this.label,
    required this.showLabel,
    required this.inverse,
    required this.wash,
    this.wrap,
    required this.loading,
    required this.spinnerMetrics,
  });

  final bool loading;
  final WidgetBuilder? builder;
  final String? label;
  final bool showLabel;

  /// Whether the wash is the light one, which reads a secondary label.
  final bool inverse;

  /// The values of the default spinner, null for its own.
  final StratumSpinnerMetrics? spinnerMetrics;

  final WidgetStyle wash;

  /// Wraps the layer only while it is built, inside what lets pointers through
  /// during its fade-out; null wraps it in nothing.
  final Widget Function(Widget layer)? wrap;

  /// The wash of [theme]: its `normal-inverse` color, or `normal` with
  /// [inverse], at the scrim opacity, over a blur.
  static WidgetStyle washOf(StratumTheme theme, {bool inverse = false}) {
    final fills = theme.color.background.defaults;
    final wash = inverse ? fills.normal : fills.normalInverse;
    return WidgetStyle(
      backgroundColor: wash.withValues(
        alpha: wash.a * theme.data.opacity.scrim,
      ),
      backgroundBlur: theme.blur.level1,
    );
  }

  @override
  State<LoadingLayer> createState() => _LoadingLayerState();
}

class _LoadingLayerState extends State<LoadingLayer>
    with SingleTickerProviderStateMixin {
  late final _fade = AnimationController(vsync: this)
    ..addStatusListener(_onStatus);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final motion = context.theme.animation.fast;
    final duration = motion.duration ?? Duration.zero;
    _fade
      ..duration = duration
      ..reverseDuration = motion.reverseDuration ?? duration;
    if (widget.loading && _fade.status == AnimationStatus.dismissed) {
      _fade.forward();
    }
  }

  @override
  void didUpdateWidget(LoadingLayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.loading == oldWidget.loading) return;
    if (widget.loading) {
      _fade.forward();
    } else {
      _fade.reverse();
    }
  }

  @override
  void dispose() {
    _fade.dispose();
    super.dispose();
  }

  /// Rebuilds once the fade-out ends, to drop the layer.
  void _onStatus(AnimationStatus status) {
    if (status.isDismissed && mounted) setState(() {});
  }

  /// The theme's loading asset, scaled to fit a box the spinner's extra-huge
  /// side, else a large [StratumSpinnerIndeterminate]; the spinner also
  /// stands in for an asset that fails to load, at its own size in the middle
  /// of the box. The box keeps that side whatever `spinnerMetrics`
  /// names, so a larger forwarded spinner is scaled down inside it. The
  /// spinner's ring is in the inverse icon color, or the tertiary one over the
  /// light wash; it adds no node and no announcement, since the layer's own
  /// live region reads the label.
  Widget _themeContent(StratumTheme theme) {
    final icon = theme.color.icon.defaults;
    final spinner = StratumSpinnerIndeterminate(
      size: WidgetSize.large,
      metrics: widget.spinnerMetrics,
      customStyle: WidgetStyle(
        foregroundColor: widget.inverse ? icon.tertiary : icon.primaryInverse,
      ),
    );
    if (theme.assets.loading == null) return spinner;
    return SizedBox.square(
      dimension: StratumSpinnerMetrics.of(WidgetSize.extraHuge).side,
      child: StratumThemeAssetView.loading(
        fit: BoxFit.contain,
        placeholder: Center(child: spinner),
      ),
    );
  }

  StratumTextStyle get _labelStyle {
    final label = StratumTextStyle.paragraph.s18.regular;
    return widget.inverse ? label.colorSecondary : label.colorPrimaryInverse;
  }

  String _spokenLabel(BuildContext context) =>
      widget.label ?? builtInLabelsOf(context).loadingLabel;

  /// [_themeContent] with the label under it, when [LoadingLayer.showLabel].
  /// The text stays out of the semantics tree, since the layer's own node
  /// reads it.
  Widget _defaultContent(StratumTheme theme) {
    final content = _themeContent(theme);
    if (!widget.showLabel) return content;
    final label = _spokenLabel(context);
    return ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      gap: theme.space.md,
      children: [
        content,
        ExcludeSemantics(
          child: ContainerLayout(
            style: WidgetStyle(
              padding: EdgeInsetsDirectional.symmetric(
                horizontal: theme.space.md,
              ),
            ),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: _labelStyle.build(context),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final loading = widget.loading;
    if (!loading && _fade.isDismissed) return const SizedBox.shrink();
    final theme = context.theme;
    final curve = theme.animation.normal.curve ?? Curves.easeInOutSine;
    final opacity = _fade.drive(CurveTween(curve: curve));
    final layer = ExcludeSemantics(
      excluding: !loading,
      child: FadeTransition(
        opacity: opacity,
        alwaysIncludeSemantics: true,
        child: AbsorbPointer(
          child: Semantics(
            container: true,
            liveRegion: true,
            label: _spokenLabel(context),
            child: StackLayout(
              fit: StackFit.expand,
              children: [
                _washBox(opacity),
                Center(
                  child:
                      widget.builder?.call(context) ?? _defaultContent(theme),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return IgnorePointer(
      ignoring: !loading,
      child: widget.wrap?.call(layer) ?? layer,
    );
  }

  /// The wash under the content, declaring its color scaled by [opacity] at
  /// every frame, so the bar icons follow the page as it is seen during the
  /// fade. The box behind the boundary paints the same pixels each frame;
  /// the boundary stops the changing declaration from repainting the blur.
  Widget _washBox(Animation<double> opacity) {
    final base = solidFillColor(widget.wash);
    return AnimatedBuilder(
      animation: opacity,
      builder: (context, child) => SystemBarFill(
        color: base.withValues(alpha: base.a * opacity.value),
        child: child!,
      ),
      child: RepaintBoundary(child: ContainerLayout(style: widget.wash)),
    );
  }
}
