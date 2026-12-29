import 'dart:math' as math;

import 'package:flutter/foundation.dart' show ValueListenable;

import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/stratum_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_content.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_ready_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/tap_target_padding.dart';
import 'package:flutter_stratum_ui/src/components/control/back_button/back_button.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/popup_menu.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_action_runner.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_leaving_focus.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_scroll_box.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_zoom.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The name of the ready [action] in the viewer: its own label, else
/// [openWithLabel] for an Open with action, else its built-in text.
String readyActionName(
  MediaViewerReadyAction action,
  StratumLabels labels, {
  required String? openWithLabel,
}) {
  final viewerLabel = action.role == MediaViewerReadyRole.openWith
      ? openWithLabel
      : null;
  return action.label ?? viewerLabel ?? action.builtInLabel(labels);
}

/// The viewer's top bar: the back arrow, the item's title and subtitle, then
/// the trailing buttons, in reading order.
///
/// The trailing buttons are zoom out, zoom in, the first two actions the item
/// in view can take, and a More menu holding the other ones. An action the
/// item cannot take hides, leaving no gap, so the bar changes as the page
/// settles; focus on a button that goes moves by [onFocusLeaving], never to
/// another button. In a compact window the zoom commands sit first in More
/// instead, which then always shows.
///
/// A title taller than the bar's room scrolls inside it, through the bar's
/// padding to both its edges; the buttons stay.
///
/// A ready action's button, or its More row, swaps its icon for a spinner
/// while the action runs and reads as busy; it rebuilds only when a run
/// starts or ends.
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
    required this.runner,
    this.moreMenu,
    this.openWithLabel,
    this.zoomInLabel,
    this.zoomOutLabel,
    this.moreLabel,
    required this.onClose,
    required this.onReadyPressed,
    required this.onFocusLeaving,
  });

  /// The items the viewer holds; with none only the back arrow shows.
  final List<MediaViewerItem> items;

  /// The zero-based place of the item in view.
  final ValueListenable<int> index;

  /// The app's actions: the first two the item in view can take draw as
  /// buttons, the other ones it can take sit in More.
  final List<MediaViewerAction> actions;

  /// The zoom the zoom buttons step.
  final MediaViewerZoomController zoom;

  /// Whether a zoom in step still changes the scale.
  final ValueListenable<bool> canZoomIn;

  /// Whether a zoom out step still changes the scale.
  final ValueListenable<bool> canZoomOut;

  /// Called when the back arrow is pressed.
  final VoidCallback onClose;

  /// Tells which ready actions run.
  final MediaViewerActionRunner runner;

  /// Called when the button or More row of a ready action is pressed, with
  /// the item in view and the window rect of the pressed button, or of the
  /// More button for a More row.
  final void Function(
    MediaViewerReadyAction action,
    MediaViewerItem item,
    Rect anchor,
  )
  onReadyPressed;

  /// Called when the button that holds focus is about to leave the bar.
  final VoidCallback onFocusLeaving;

  /// Opens and closes the More menu; null uses the menu's own.
  final StratumOverlayController? moreMenu;

  /// The name of an Open with action that has no label of its own; null reads
  /// the built-in label.
  final String? openWithLabel;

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

  /// The side of each button's tap target: the viewer's floor, or the
  /// platform's minimum when that is larger.
  static double get _target =>
      math.max(_minTarget, TapTargetSize.currentMinimum.width);

  /// [button], drawn at its own size, with the tap target grown to [_target]
  /// and read by a screen reader as one node of that size.
  static Widget _withTarget(Widget button) => MergeSemantics(
    child: TapTargetPadding(minSize: Size.square(_target), child: button),
  );

  @override
  Widget build(BuildContext context) {
    final labels = builtInLabelsOf(context);
    final isCompact = switch (context.windowSize) {
      WindowSize.watch || WindowSize.mobile => true,
      WindowSize.tablet || WindowSize.desktop || WindowSize.bigDesktop => false,
    };
    final space = StratumTheme.of(context).space;
    final extra = (math.max(_rowHeight, _target) - _rowHeight) / 2;
    final top = math.max(0.0, _top(context) - extra);
    final bottom = math.max(0.0, space.sm - extra);
    final side = math.max(0.0, space.pageSpaceHalf - extra);
    // Each part of the row keeps this room itself, so the title's scrolls with
    // it.
    final room = EdgeInsets.only(top: top, bottom: bottom);
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: math.max(
          MediaQuery.sizeOf(context).height * _maxHeightShare,
          top + _target + bottom,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: side),
        child: ValueListenableBuilder<int>(
          valueListenable: index,
          builder: (context, page, _) {
            final item = items.isEmpty ? null : items[page];
            final shown = [
              if (item != null)
                for (final (place, action) in actions.indexed)
                  if (action.canTake(item)) (place, action),
            ];
            return RowLayout(
              children: [
                Padding(
                  padding: room,
                  child: _withTarget(
                    StratumBackButton(
                      semanticLabel: labels.closeButtonLabel,
                      themeMode: ThemeMode.dark,
                      onPressed: onClose,
                    ),
                  ),
                ),
                Expanded(child: _titleBlock(room)),
                Padding(
                  padding: room,
                  child: RowLayout(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (item != null && !isCompact) ...[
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
                      for (final (place, action) in shown.take(_barActionCount))
                        _leaving(
                          // Two actions may be equal, so the place names one.
                          key: ValueKey(place),
                          child: _actionButton(action, labels),
                        ),
                      if (item != null &&
                          (isCompact || shown.length > _barActionCount))
                        _leaving(
                          key: const ValueKey(_moreKey),
                          child: _more(
                            labels,
                            isCompact: isCompact,
                            rest: [
                              for (final (_, action) in shown.skip(
                                _barActionCount,
                              ))
                                action,
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// A button that comes and goes with the item in view, keyed so it never
  /// takes over the focus of the one it replaces.
  Widget _leaving({required Key key, required Widget child}) =>
      MediaViewerLeavingFocus(key: key, onLeave: onFocusLeaving, child: child);

  static IconData _iconOf(MediaViewerAction action) => switch (action) {
    MediaViewerAppAction(:final icon) => icon,
    MediaViewerReadyEntry(:final action) => action.icon,
  };

  String _labelOf(MediaViewerAction action, StratumLabels labels) =>
      switch (action) {
        MediaViewerAppAction(:final label) => label,
        MediaViewerReadyEntry(:final action) => readyActionName(
          action,
          labels,
          openWithLabel: openWithLabel,
        ),
      };

  /// Runs [action] with the item in view; a ready one gets [anchor], the rect
  /// of the button the press came from.
  void _press(MediaViewerAction action, Rect Function() anchor) {
    final item = items[index.value];
    switch (action) {
      case MediaViewerAppAction(:final onPressed):
        onPressed(item);
      case MediaViewerReadyEntry(:final action):
        onReadyPressed(action, item, anchor());
    }
  }

  /// The window rect of the button [context] builds, with its tap target.
  static Rect _rectOf(BuildContext context) {
    final box = context.findRenderObject()! as RenderBox;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  /// The bar button of [action], busy while a ready action runs.
  Widget _actionButton(MediaViewerAction action, StratumLabels labels) {
    final label = _labelOf(action, labels);
    Widget button(bool isBusy) => Builder(
      builder: (context) => _button(
        icon: _iconOf(action),
        label: label,
        isEnabled: true,
        isBusy: isBusy,
        onPressed: () => _press(action, () => _rectOf(context)),
      ),
    );
    return switch (action) {
      MediaViewerAppAction() => button(false),
      MediaViewerReadyEntry(:final action) => ListenableBuilder(
        listenable: runner,
        builder: (context, _) => button(runner.isRunning(action)),
      ),
    };
  }

  /// The title and subtitle of the item in view, start-aligned and wrapping
  /// whole, scrolling with the [room] above and below it once the bar's room
  /// runs out; empty when the item has neither.
  Widget _titleBlock(EdgeInsets room) {
    return ValueListenableBuilder<int>(
      valueListenable: index,
      builder: (context, index, _) {
        if (items.isEmpty) return const SizedBox.shrink();
        final item = items[index];
        final title = _textOrNull(item.title);
        final subtitle = _textOrNull(item.subtitle);
        if (title == null && subtitle == null) return const SizedBox.shrink();
        return MediaViewerScrollBox(
          key: ObjectKey(item),
          child: Padding(
            padding:
                room +
                EdgeInsets.symmetric(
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
  /// and the actions the bar leaves out, [rest].
  Widget _more(
    StratumLabels labels, {
    required bool isCompact,
    required Iterable<MediaViewerAction> rest,
  }) {
    final label = moreLabel ?? labels.moreLabel;
    return ListenableBuilder(
      listenable: Listenable.merge([canZoomIn, canZoomOut, runner]),
      builder: (context, _) => _withTarget(
        StratumPopupMenu(
          triggerLabel: label,
          controller: moreMenu,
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
            for (final action in rest)
              _moreRow(action, labels, () => _rectOf(context)),
          ],
          child: StratumIconButton(
            icon: PhosphorIconsRegular.dotsThreeVertical,
            semanticLabel: label,
            style: StratumButtonStyle.ghost,
            size: WidgetSize.medium,
            themeMode: ThemeMode.dark,
            // The popup menu opens on the press; a handler keeps the button
            // in the focus order.
            onPressed: () {},
          ),
        ),
      ),
    );
  }

  /// The More row of [action]; while a ready action runs, a row of its name
  /// that takes no press, with the spinner in the place of its icon.
  StratumMenuItem _moreRow(
    MediaViewerAction action,
    StratumLabels labels,
    Rect Function() anchor,
  ) {
    final label = _labelOf(action, labels);
    if (action case MediaViewerReadyEntry(:final action)
        when runner.isRunning(action)) {
      return StratumMenuItem.slot(
        semanticLabel: '$label, ${labels.loadingLabel}',
        disabled: true,
        // A slot with no press reads no label; the disabled press runs
        // nothing.
        onPressed: () {},
        child: _BusyRow(label: label),
      );
    }
    return StratumMenuItem.action(
      label: label,
      lead: StratumIconContent.icon(_iconOf(action)),
      onPressed: () => _press(action, anchor),
    );
  }

  StratumMenuItem _zoomRow({
    required IconData icon,
    required String label,
    required bool isEnabled,
    required VoidCallback onPressed,
  }) => StratumMenuItem.action(
    label: label,
    lead: StratumIconContent.icon(icon),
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
    bool isBusy = false,
  }) {
    return _withTarget(
      StratumIconButton(
        icon: icon,
        semanticLabel: label,
        style: StratumButtonStyle.ghost,
        size: WidgetSize.medium,
        disabled: !isEnabled,
        loading: isBusy,
        themeMode: ThemeMode.dark,
        onPressed: onPressed,
      ),
    );
  }
}

/// A More row that shows the spinner in the place of its icon and [label]
/// beside it, as a menu row of the same size reads.
class _BusyRow extends StatelessWidget {
  const new({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return RowLayout(
      gap: StratumTheme.of(context).space.xs4,
      children: [
        const ContainerLayout(
          style: WidgetStyle(width: _busyLeadSide, height: _busyLeadSide),
          child: StratumSpinnerIndeterminate(
            customSize: _busyLeadSide,
            themeMode: ThemeMode.dark,
          ),
        ),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: StratumTextStyle.body.s14.regular.darkTheme.colorPrimary
                .build(context),
          ),
        ),
      ],
    );
  }
}

/// The side of the spinner in a busy More row, the menu's lead slot.
const double _busyLeadSide = 24;

/// The side every chrome button's tap target holds at least, on any platform.
const double _minTarget = 44;

/// The side of each button's drawn box, which is the row's height.
const double _rowHeight = 40;

/// The share of the viewer's height the bar may take before the title
/// scrolls: with the counter's row below, about the third the caption takes,
/// so the page keeps the rest.
const double _maxHeightShare = 0.25;

/// The key of the More button beside the action buttons.
const String _moreKey = 'more';

/// How many of the app's actions draw as bar buttons before More.
const int _barActionCount = 2;
