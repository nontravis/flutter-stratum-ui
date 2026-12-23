import 'dart:math' as math;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter_stratum_ui/src/animations/screen_transition.dart'
    show curveOf, durationOf;
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart'
    show TapTargetSize;
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The previous and next buttons at the viewer's start and end sides, each
/// absent where the item has no neighbor that way.
///
/// Rebuilds only when a button comes or goes. Focus on a button that goes
/// moves to the other one, never to nothing.
class MediaViewerSideButtons extends StatefulWidget {
  const new({
    super.key,
    required this.index,
    required this.count,
    required this.endRoom,
    this.previousLabel,
    this.nextLabel,
    required this.onPrevious,
    required this.onNext,
  });

  /// The zero-based place of the item in view.
  final ValueListenable<int> index;

  /// How many items the viewer holds.
  final int count;

  /// The width the item in view keeps at the end side, which the button there
  /// moves clear of.
  final ValueListenable<double> endRoom;

  /// Called when the previous button is pressed.
  final VoidCallback onPrevious;

  /// Called when the next button is pressed.
  final VoidCallback onNext;

  /// The previous button's name; null reads the built-in label.
  final String? previousLabel;

  /// The next button's name; null reads the built-in label.
  final String? nextLabel;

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

  @override
  Widget build(BuildContext context) {
    final labels = builtInLabelsOf(context);
    // The ink well pads a button to the platform's tap target; the padding
    // comes out of the inset so the drawn box sits on the token.
    final extra =
        (math.max(_targetSize, TapTargetSize.currentMinimum.width) -
            _targetSize) /
        2;
    final gap = math.max(
      0.0,
      StratumTheme.of(context).space.pageSpaceHalf - extra,
    );
    final motion = StratumTheme.of(context).animation.normal;
    return StackLayout(
      fit: StackFit.expand,
      children: [
        if (_hasPrevious)
          _side(
            key: const ValueKey(_Side.previous),
            focusNode: _previousFocus,
            alignment: AlignmentDirectional.centerStart,
            gap: gap,
            icon: PhosphorIconsRegular.caretLeft,
            label: widget.previousLabel ?? labels.previousLabel,
            onPressed: widget.onPrevious,
          ),
        if (_hasNext)
          ValueListenableBuilder<double>(
            key: const ValueKey(_Side.next),
            valueListenable: widget.endRoom,
            builder: (context, room, button) => AnimatedPadding(
              padding: EdgeInsetsDirectional.only(end: room),
              duration: context.reducesMotion
                  ? Duration.zero
                  : durationOf(motion),
              curve: curveOf(motion),
              child: button,
            ),
            child: _side(
              focusNode: _nextFocus,
              alignment: AlignmentDirectional.centerEnd,
              gap: gap,
              icon: PhosphorIconsRegular.caretRight,
              label: widget.nextLabel ?? labels.nextLabel,
              onPressed: widget.onNext,
            ),
          ),
      ],
    );
  }

  /// A button at [alignment], its icon mirrored under right-to-left text.
  Widget _side({
    Key? key,
    required FocusNode focusNode,
    required AlignmentDirectional alignment,
    required double gap,
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) {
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
        ),
      ),
    );
  }
}

enum _Side { previous, next }

const double _targetSize = 44;
