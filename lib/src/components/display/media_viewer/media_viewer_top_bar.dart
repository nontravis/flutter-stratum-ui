import 'dart:math' as math;

import 'package:flutter/foundation.dart' show ValueListenable;

import 'package:flutter_stratum_ui/src/components/common/ink_well.dart'
    show TapTargetSize;
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/common/style/text_style_builder.dart';
import 'package:flutter_stratum_ui/src/components/control/close_button/close_button.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_zoom.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The viewer's top bar: close, the counter, zoom out, zoom in, then the
/// app's actions, in reading order.
///
/// The counter shows only with 2 or more items. Each zoom button disables at
/// its limit, and rebuilds only when it does.
class MediaViewerTopBar extends StatelessWidget {
  const new({
    super.key,
    required this.items,
    required this.index,
    required this.actions,
    required this.zoom,
    required this.canZoomIn,
    required this.canZoomOut,
    this.zoomInLabel,
    this.zoomOutLabel,
    this.positionLabelBuilder,
    required this.onClose,
  });

  /// The items the viewer holds.
  final List<MediaViewerItem> items;

  /// The zero-based place of the item in view.
  final ValueListenable<int> index;

  /// The app's actions, drawn after the zoom buttons.
  final List<MediaViewerAction> actions;

  /// The zoom the zoom buttons step.
  final MediaViewerZoomController zoom;

  /// Whether a zoom in step still changes the scale.
  final ValueListenable<bool> canZoomIn;

  /// Whether a zoom out step still changes the scale.
  final ValueListenable<bool> canZoomOut;

  /// Called when the close button is pressed.
  final VoidCallback onClose;

  /// The zoom in button's name; null reads the built-in label.
  final String? zoomInLabel;

  /// The zoom out button's name; null reads the built-in label.
  final String? zoomOutLabel;

  /// Words the position of an item; null reads the built-in text.
  final String Function(int position, int count, MediaViewerItem item)?
  positionLabelBuilder;

  @override
  Widget build(BuildContext context) {
    final labels = builtInLabelsOf(context);
    final gap = StratumTheme.of(context).space.md;
    return Padding(
      padding: EdgeInsetsDirectional.symmetric(horizontal: gap),
      child: LayoutBuilder(
        builder: (context, constraints) => RowLayout(
          children: [
            StratumCloseButton(
              semanticLabel: labels.closeButtonLabel,
              customSize: _targetSize,
              themeMode: ThemeMode.dark,
              onPressed: onClose,
            ),
            Expanded(
              child: ValueListenableBuilder<int>(
                valueListenable: index,
                builder: (context, index, _) =>
                    _counter(context, index, labels.mediaPositionPhrase),
              ),
            ),
            _zoomButton(
              canZoom: canZoomOut,
              icon: PhosphorIconsRegular.magnifyingGlassMinus,
              label: zoomOutLabel ?? labels.zoomOutLabel,
              onPressed: zoom.zoomOut,
            ),
            _zoomButton(
              canZoom: canZoomIn,
              icon: PhosphorIconsRegular.magnifyingGlassPlus,
              label: zoomInLabel ?? labels.zoomInLabel,
              onPressed: zoom.zoomIn,
            ),
            _actions(
              math.max(
                0,
                constraints.maxWidth -
                    _fixedWidth -
                    _counterWidth(context, labels.mediaPositionPhrase),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The app's action buttons, scrolling sideways when they outgrow the
  /// [room] the fixed buttons and the counter leave, so every one stays
  /// reachable.
  Widget _actions(double room) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: room),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: RowLayout(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final action in actions)
              _button(
                icon: action.icon,
                label: action.label,
                isEnabled: true,
                onPressed: () => action.onPressed(items[index.value]),
              ),
          ],
        ),
      ),
    );
  }

  /// The position text with 2 or more items, else the empty space between
  /// close and zoom out.
  Widget _counter(
    BuildContext context,
    int index,
    String Function(int position, int count) builtIn,
  ) {
    if (items.length < 2) return const SizedBox.shrink();
    return Text(
      _counterText(index, builtIn),
      textAlign: TextAlign.center,
      style: _counterStyle(context),
    );
  }

  /// The room the counter's text takes on one line at the last item, so the
  /// actions never squeeze it.
  double _counterWidth(
    BuildContext context,
    String Function(int position, int count) builtIn,
  ) {
    if (items.length < 2) return 0;
    final painter = TextPainter(
      text: TextSpan(
        text: _counterText(items.length - 1, builtIn),
        style: _counterStyle(context),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final width = painter.width.ceilToDouble();
    painter.dispose();
    return width;
  }

  String _counterText(
    int index,
    String Function(int position, int count) builtIn,
  ) {
    final position = index + 1;
    final count = items.length;
    return positionLabelBuilder?.call(position, count, items[index]) ??
        builtIn(position, count);
  }

  TextStyle _counterStyle(BuildContext context) =>
      StratumTextStyle.body.s14.medium.darkTheme.colorPrimary.build(context);

  /// A zoom button that rebuilds only when [canZoom] flips.
  Widget _zoomButton({
    required ValueListenable<bool> canZoom,
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    return ValueListenableBuilder<bool>(
      valueListenable: canZoom,
      builder: (context, isEnabled, _) => _button(
        icon: icon,
        label: label,
        isEnabled: isEnabled,
        onPressed: onPressed,
      ),
    );
  }

  Widget _button({
    required IconData icon,
    required String label,
    required bool isEnabled,
    required VoidCallback onPressed,
  }) {
    return StratumIconButton(
      icon: icon,
      semanticLabel: label,
      style: StratumButtonStyle.ghost,
      customSize: _targetSize,
      disabled: !isEnabled,
      themeMode: ThemeMode.dark,
      onPressed: onPressed,
    );
  }
}

const double _targetSize = 44;

/// The room of the close and two zoom buttons, each as wide as its target:
/// 44 px, or the platform's larger minimum.
double get _fixedWidth =>
    3 * math.max(_targetSize, TapTargetSize.currentMinimum.width);
