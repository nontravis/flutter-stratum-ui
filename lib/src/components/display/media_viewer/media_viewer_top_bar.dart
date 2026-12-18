import 'dart:math' as math;

import 'package:flutter/foundation.dart' show ValueListenable;

import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/stratum_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item_lead.dart';
import 'package:flutter_stratum_ui/src/components/common/style/text_style_builder.dart';
import 'package:flutter_stratum_ui/src/components/control/back_button/back_button.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/popup_menu.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_scroll_box.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_zoom.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The viewer's top bar: the back arrow, the item's title and subtitle, then
/// the trailing buttons, in reading order.
///
/// The trailing buttons are zoom out, zoom in, the app's first two actions,
/// and a More menu holding the other actions. In a compact window the zoom
/// commands sit first in More instead, which then always shows.
///
/// A title taller than the bar's room scrolls inside it; the buttons stay.
///
/// Each zoom button disables at its limit, and rebuilds only when it does.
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
    this.moreLabel,
    required this.onClose,
  });

  /// The items the viewer holds.
  final List<MediaViewerItem> items;

  /// The zero-based place of the item in view.
  final ValueListenable<int> index;

  /// The app's actions: the first two draw as buttons, the rest sit in More.
  final List<MediaViewerAction> actions;

  /// The zoom the zoom buttons step.
  final MediaViewerZoomController zoom;

  /// Whether a zoom in step still changes the scale.
  final ValueListenable<bool> canZoomIn;

  /// Whether a zoom out step still changes the scale.
  final ValueListenable<bool> canZoomOut;

  /// Called when the back arrow is pressed.
  final VoidCallback onClose;

  /// The zoom in button's name; null reads the built-in label.
  final String? zoomInLabel;

  /// The zoom out button's name; null reads the built-in label.
  final String? zoomOutLabel;

  /// The More button's name; null reads the built-in label.
  final String? moreLabel;

  static double _top(BuildContext context) => math.max(
    MediaQuery.viewPaddingOf(context).top,
    StratumTheme.of(context).space.lg,
  );

  static double get _target =>
      math.max(_targetSize, TapTargetSize.currentMinimum.width);

  @override
  Widget build(BuildContext context) {
    final labels = builtInLabelsOf(context);
    final isCompact = context.windowSize <= WindowSize.mobile;
    final space = StratumTheme.of(context).space;
    final barActions = actions.take(_barActionCount);
    final extra = (math.max(_rowHeight, _target) - _rowHeight) / 2;
    final top = _top(context) - extra;
    final bottom = space.sm - extra;
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: math.max(
          MediaQuery.sizeOf(context).height * _maxHeightShare,
          top + _target + bottom,
        ),
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          space.pageSpaceHalf,
          top,
          space.pageSpaceHalf,
          bottom,
        ),
        child: RowLayout(
          children: [
            StratumBackButton(
              semanticLabel: labels.closeButtonLabel,
              customSize: _targetSize,
              themeMode: ThemeMode.dark,
              onPressed: onClose,
            ),
            Expanded(child: _titleBlock()),
            if (!isCompact) ...[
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
            ],
            for (final action in barActions)
              _button(
                icon: action.icon,
                label: action.label,
                isEnabled: true,
                onPressed: () => action.onPressed(items[index.value]),
              ),
            if (isCompact || actions.length > _barActionCount)
              _more(labels, isCompact: isCompact),
          ],
        ),
      ),
    );
  }

  /// The title and subtitle of the item in view, start-aligned and wrapping
  /// whole, scrolling once the bar's room runs out; empty when the item has
  /// neither.
  Widget _titleBlock() {
    return ValueListenableBuilder<int>(
      valueListenable: index,
      builder: (context, index, _) {
        final item = items[index];
        final title = _textOrNull(item.title);
        final subtitle = _textOrNull(item.subtitle);
        if (title == null && subtitle == null) return const SizedBox.shrink();
        return MediaViewerScrollBox(
          key: ValueKey(index),
          child: Padding(
            padding: EdgeInsetsDirectional.symmetric(
              horizontal: StratumTheme.of(context).space.sm,
            ),
            child: ColumnLayout(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (title != null)
                  Text(
                    title,
                    softWrap: true,
                    style: StratumTextStyle
                        .body
                        .s14
                        .medium
                        .darkTheme
                        .colorPrimary
                        .build(context),
                  ),
                if (subtitle != null)
                  Text(
                    subtitle,
                    softWrap: true,
                    style: StratumTextStyle
                        .body
                        .s12
                        .regular
                        .darkTheme
                        .colorSecondary
                        .build(context),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  String? _textOrNull(String? text) =>
      text == null || text.isEmpty ? null : text;

  /// The More button, opening the menu of the zoom commands (when [isCompact])
  /// and the actions the bar leaves out.
  Widget _more(StratumLabels labels, {required bool isCompact}) {
    final label = moreLabel ?? labels.moreLabel;
    return ListenableBuilder(
      listenable: Listenable.merge([canZoomIn, canZoomOut]),
      builder: (context, _) => StratumPopupMenu(
        triggerLabel: label,
        themeMode: ThemeMode.dark,
        items: [
          if (isCompact) ...[
            _zoomRow(
              icon: PhosphorIconsRegular.magnifyingGlassMinus,
              label: zoomOutLabel ?? labels.zoomOutLabel,
              isEnabled: canZoomOut.value,
              onPressed: zoom.zoomOut,
            ),
            _zoomRow(
              icon: PhosphorIconsRegular.magnifyingGlassPlus,
              label: zoomInLabel ?? labels.zoomInLabel,
              isEnabled: canZoomIn.value,
              onPressed: zoom.zoomIn,
            ),
          ],
          for (final action in actions.skip(_barActionCount))
            StratumMenuItem.action(
              label: action.label,
              lead: StratumMenuItemLead.icon(action.icon),
              onPressed: () => action.onPressed(items[index.value]),
            ),
        ],
        child: StratumIconButton(
          icon: PhosphorIconsRegular.dotsThreeVertical,
          semanticLabel: label,
          style: StratumButtonStyle.ghost,
          customSize: _targetSize,
          themeMode: ThemeMode.dark,
          // The popup menu opens on the press; a handler keeps the button
          // in the focus order.
          onPressed: () {},
        ),
      ),
    );
  }

  StratumMenuItem _zoomRow({
    required IconData icon,
    required String label,
    required bool isEnabled,
    required VoidCallback onPressed,
  }) => StratumMenuItem.action(
    label: label,
    lead: StratumMenuItemLead.icon(icon),
    disabled: !isEnabled,
    onPressed: onPressed,
  );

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

/// The height of the row Figma draws.
const double _rowHeight = 40;

/// The share of the viewer's height the bar may take before the title
/// scrolls: with the counter's row below, about the third the caption takes,
/// so the page keeps the rest.
const double _maxHeightShare = 0.25;

/// How many of the app's actions draw as bar buttons before More.
const int _barActionCount = 2;
