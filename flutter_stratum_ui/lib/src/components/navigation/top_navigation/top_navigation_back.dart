import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/close_drawer_button/stratum_drawer_edge.dart';
import 'package:flutter_stratum_ui/src/components/control/back_button/back_button.dart';
import 'package:flutter_stratum_ui/src/components/control/back_forward_button/back_forward_button.dart';
import 'package:flutter_stratum_ui/src/components/control/close_drawer_button/close_drawer_button.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_end.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_options.dart';
import 'package:material_ui/material_ui.dart';

/// The keys and focus of the parts a switch of look or align moves or swaps.
/// Library-internal: the barrel never exports it.
class TopNavigationKeys {
  /// The key of the Back control.
  final GlobalKey<State<StatefulWidget>> back = GlobalKey();

  /// The key of the icon.
  final GlobalKey<State<StatefulWidget>> icon = GlobalKey();

  /// The key of the info control.
  final GlobalKey<State<StatefulWidget>> info = GlobalKey();

  /// Holds no focus itself; tells whether the Back control holds it.
  final FocusNode _backFocus = FocusNode(
    debugLabel: 'TopNavigationKeys.back',
    canRequestFocus: false,
    skipTraversal: true,
  );

  Type? _drawnBack;

  /// Gives focus to the [drawn] Back control when it replaces a focused one;
  /// on the back and forward pair, to its previous half.
  void _keepBackFocus(Type? drawn) {
    final isSwap = _drawnBack != null && drawn != null && drawn != _drawnBack;
    _drawnBack = drawn;
    if (!isSwap || !_backFocus.hasFocus) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _backFocus.traversalDescendants.firstOrNull?.requestFocus();
    });
  }
}

/// Owns the [TopNavigationKeys] of one bar. Library-internal: the barrel never
/// exports it.
class TopNavigationKeep extends StatefulWidget {
  /// Creates the holder of the keys [builder] builds the bar with.
  const new({super.key, required this.builder});

  /// Builds the bar.
  final Widget Function(BuildContext context, TopNavigationKeys keys) builder;

  @override
  State<TopNavigationKeep> createState() => _TopNavigationKeepState();
}

class _TopNavigationKeepState extends State<TopNavigationKeep> {
  final TopNavigationKeys _keys = TopNavigationKeys();

  @override
  void dispose() {
    _keys._backFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _keys);
}

/// The Back control [look] draws, keyed by [keys], or null when [onBack] is
/// null: a back arrow on the phone look, a close drawer button on the right
/// side, and a back and forward pair on the desktop look.
Widget? topNavigationBack(
  BuildContext context,
  TopNavigationKeys keys, {
  required TopNavigationLook look,
  required VoidCallback? onBack,
  VoidCallback? onForward,
  String? backLabel,
  String? forwardLabel,
}) {
  final control = onBack == null
      ? null
      : _control(
          context,
          look: look,
          onBack: onBack,
          onForward: onForward,
          backLabel: backLabel,
          forwardLabel: forwardLabel,
        );
  keys._keepBackFocus(control?.runtimeType);
  if (control == null) return null;
  return KeyedSubtree(
    key: keys.back,
    child: Focus(
      focusNode: keys._backFocus,
      includeSemantics: false,
      child: TopNavigationHitOnlyControl(child: control),
    ),
  );
}

Widget _control(
  BuildContext context, {
  required TopNavigationLook look,
  required VoidCallback onBack,
  required VoidCallback? onForward,
  required String? backLabel,
  required String? forwardLabel,
}) {
  final labels = builtInLabelsOf(context);
  final back = backLabel ?? labels.backLabel;
  return switch (look) {
    TopNavigationLook.rightSide => StratumCloseDrawerButton(
      semanticLabel: back,
      edge: StratumDrawerEdge.end,
      style: StratumButtonStyle.ghost,
      onPressed: onBack,
    ),
    TopNavigationLook.phone => StratumBackButton(
      semanticLabel: back,
      style: StratumButtonStyle.ghost,
      onPressed: onBack,
    ),
    TopNavigationLook.desktop => StratumBackForwardButton(
      previousSemanticLabel: back,
      nextSemanticLabel: forwardLabel ?? labels.nextLabel,
      style: StratumButtonStyle.ghost,
      onPreviousPressed: onBack,
      onNextPressed: onForward,
    ),
  };
}
