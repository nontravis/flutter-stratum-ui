import 'package:flutter/rendering.dart' show Selectable, SelectionRegistrar;
import 'package:flutter/widgets.dart';
import 'package:meta/meta.dart';

/// Keeps the text of [child] out of an enclosing `SelectionArea` while
/// [excluding], by registering its selectables with a registrar that takes in
/// none; a text left out then shows the pointer of what lies around it.
///
/// Not [SelectionContainer.disabled]: a null registrar rebuilds a [Text]
/// with no [MouseRegion], so a flip would remount it. With no enclosing
/// registrar there is nothing to leave, and [child] passes through.
@internal
class ExcludeSelection extends StatelessWidget {
  const new({super.key, required this.excluding, required this.child});

  final bool excluding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final registrar = SelectionContainer.maybeOf(context);
    if (registrar == null) return child;
    return SelectionRegistrarScope(
      registrar: excluding ? const _NoSelection() : registrar,
      child: DefaultSelectionStyle.merge(
        mouseCursor: excluding ? MouseCursor.defer : null,
        child: child,
      ),
    );
  }
}

/// A [SelectionRegistrar] that takes in no selectable, so select-all and
/// copy never reach the text under it.
final class _NoSelection implements SelectionRegistrar {
  const new();

  @override
  void add(Selectable selectable) {}

  @override
  void remove(Selectable selectable) {}
}
