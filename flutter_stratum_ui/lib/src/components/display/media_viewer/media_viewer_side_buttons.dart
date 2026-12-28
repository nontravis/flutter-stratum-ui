import 'dart:math' as math;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart'
    show TapTargetSize;
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_metrics.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_scrollbar.dart'
    show mediaViewerScrollbarLook;
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The previous and next buttons at the viewer's start and end sides, each
/// absent where the item has no neighbor that way.
///
/// A button that lies on a text or PDF page takes a dark round ground, so it
/// reads over a white page and over words. The ground is lighter than the
/// chrome's bands, which hold text. Both buttons keep one inset on every item,
/// clear of the viewer's scrollbar. Focus on a button that goes moves to the
/// other one, never to nothing.
class MediaViewerSideButtons extends StatefulWidget {
  const new({
    super.key,
    required this.index,
    required this.count,
    required this.columnWidth,
    required this.isZoomed,
    this.previousLabel,
    this.nextLabel,
    required this.onPrevious,
    required this.onNext,
  });

  /// The zero-based place of the item in view.
  final ValueListenable<int> index;

  /// How many items the viewer holds.
  final int count;

  /// The width of the centered column the item in view draws in; 0 for a
  /// picture and a card, which need no ground under a button.
  final ValueListenable<double> columnWidth;

  /// Whether a zoom has carried that column past its width.
  final ValueListenable<bool> isZoomed;

  /// Called when the previous button is pressed.
  final VoidCallback onPrevious;

  /// Called when the next button is pressed.
  final VoidCallback onNext;

  /// The previous button's name; null reads the built-in label.
  final String? previousLabel;

  /// The next button's name; null reads the built-in label.
  final String? nextLabel;

  /// The height and width of the largest platform's target of a button.
  static const double targetSize = 48;

  /// How far a button's target reaches in from its side of the viewer.
  static double reachOf(BuildContext context) =>
      _insetOf(context) + (_targetSize + targetSize) / 2;

  // One inset for every item, so a button never moves as the item changes.
  static double _insetOf(BuildContext context) => math.max(
    StratumTheme.of(context).space.pageSpaceHalf,
    StratumScrollbarMetrics.of(mediaViewerScrollbarLook).barThickness,
  );

  @override
  State<MediaViewerSideButtons> createState() => _MediaViewerSideButtonsState();
}

class _MediaViewerSideButtonsState extends State<MediaViewerSideButtons> {
  late bool _hasPrevious = _hasPreviousNow;
  late bool _hasNext = _hasNextNow;
  final _previousFocus = FocusNode();
  final _nextFocus = FocusNode();

  bool get _hasPreviousNow => widget.index.value > 0;

  bool get _hasNextNow => widget.index.value < widget.count - 1;

  @override
  void initState() {
    super.initState();
    widget.index.addListener(_onIndex);
  }

  @override
  void didUpdateWidget(MediaViewerSideButtons oldWidget) {
    super.didUpdateWidget(oldWidget);
    oldWidget.index.removeListener(_onIndex);
    widget.index.addListener(_onIndex);
    _hasPrevious = _hasPreviousNow;
    _hasNext = _hasNextNow;
  }

  @override
  void dispose() {
    widget.index.removeListener(_onIndex);
    _previousFocus.dispose();
    _nextFocus.dispose();
    super.dispose();
  }

  void _onIndex() {
    final hasPrevious = _hasPreviousNow;
    final hasNext = _hasNextNow;
    if (hasPrevious == _hasPrevious && hasNext == _hasNext) return;
    final heir = switch ((hasPrevious, hasNext)) {
      (false, _) when _previousFocus.hasPrimaryFocus => _nextFocus,
      (_, false) when _nextFocus.hasPrimaryFocus => _previousFocus,
      _ => null,
    };
    setState(() {
      _hasPrevious = hasPrevious;
      _hasNext = hasNext;
    });
    if (heir == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) heir.requestFocus();
    });
  }

  /// Whether a button whose drawn box ends [reach] from its side of a viewer
  /// [width] wide lies on the column of the item in view.
  bool _isOnColumn(double width, double reach) {
    final column = widget.columnWidth.value;
    if (column == 0) return false;
    return widget.isZoomed.value || (width - column) / 2 < reach;
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([widget.columnWidth, widget.isZoomed]),
    builder: (context, _) => LayoutBuilder(
      builder: (context, constraints) =>
          _buttons(context, constraints.maxWidth),
    ),
  );

  Widget _buttons(BuildContext context, double width) {
    final labels = builtInLabelsOf(context);
    final inset = MediaViewerSideButtons._insetOf(context);
    // The ink well pads a button to the platform's tap target; the padding
    // comes out of the inset so the drawn box sits on it.
    final extra =
        (math.max(_targetSize, TapTargetSize.currentMinimum.width) -
            _targetSize) /
        2;
    final gap = math.max(0.0, inset - extra);
    final hasGround = _isOnColumn(width, gap + extra + _targetSize);
    return StackLayout(
      fit: StackFit.expand,
      children: [
        if (_hasPrevious)
          _side(
            key: const ValueKey(_Side.previous),
            focusNode: _previousFocus,
            alignment: AlignmentDirectional.centerStart,
            gap: gap,
            hasGround: hasGround,
            icon: PhosphorIconsRegular.caretLeft,
            label: widget.previousLabel ?? labels.previousLabel,
            onPressed: widget.onPrevious,
          ),
        if (_hasNext)
          _side(
            key: const ValueKey(_Side.next),
            focusNode: _nextFocus,
            alignment: AlignmentDirectional.centerEnd,
            gap: gap,
            hasGround: hasGround,
            icon: PhosphorIconsRegular.caretRight,
            label: widget.nextLabel ?? labels.nextLabel,
            onPressed: widget.onNext,
          ),
      ],
    );
  }

  /// A button at [alignment], its icon mirrored under right-to-left text.
  Widget _side({
    required Key key,
    required FocusNode focusNode,
    required AlignmentDirectional alignment,
    required double gap,
    required bool hasGround,
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    final theme = StratumTheme.of(context);
    return Align(
      key: key,
      alignment: alignment,
      child: Padding(
        padding: EdgeInsetsDirectional.symmetric(horizontal: gap),
        child: StratumIconButton(
          focusNode: focusNode,
          icon: icon,
          semanticLabel: label,
          style: StratumButtonStyle.ghost,
          customSize: _targetSize,
          themeMode: ThemeMode.dark,
          onPressed: onPressed,
          customStyle: hasGround
              ? StratumIconButtonCustomStyle(
                  background: theme.transparent.black.p50,
                  borderRadius: BorderRadius.circular(theme.radius.full),
                )
              : null,
        ),
      ),
    );
  }
}

enum _Side { previous, next }

const double _targetSize = 44;
