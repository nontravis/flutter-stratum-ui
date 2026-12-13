import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart'
    show StratumDisabledScope;
import 'package:material_ui/material_ui.dart' hide Badge;

/// Shows the forbidden mouse cursor over [child] while the field is disabled,
/// and leaves every inner cursor as built otherwise.
///
/// Internal: no barrel exports this file.
class FieldCursorRegion extends StatelessWidget {
  const new({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => MouseRegion(
    cursor: StratumDisabledScope.of(context)
        ? SystemMouseCursors.forbidden
        : MouseCursor.defer,
    child: child,
  );
}
