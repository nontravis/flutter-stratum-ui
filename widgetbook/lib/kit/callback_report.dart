import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Shows the last callback a story reported under its [child].
class CallbackReport extends StatefulWidget {
  const CallbackReport({super.key, this.pinned = false, required this.child});

  /// Whether the line floats at the bottom over [child], which then gets the
  /// whole stage and never moves when the line appears.
  final bool pinned;
  final Widget child;

  /// Shows `'$name called'` in the nearest report above [context], for a
  /// callback that a rebuild replaces.
  static void report(BuildContext context, String name) =>
      reporter(context, name)();

  /// Returns a function that shows `'$name called'` in the nearest report
  /// above [context].
  ///
  /// It looks the report up now, not when it is called, because the caller
  /// may be a notice that outlives the context after a knob change; it shows
  /// nothing once that report is gone.
  static VoidCallback reporter(BuildContext context, String name) {
    final state = context.findAncestorStateOfType<_CallbackReportState>();
    assert(
      state != null,
      'reportCallback needs a CallbackReport above it; playgroundSetup adds one',
    );
    return () {
      if (state != null && state.mounted) state._show('$name called');
    };
  }

  @override
  State<CallbackReport> createState() => _CallbackReportState();
}

class _CallbackReportState extends State<CallbackReport> {
  String? _last;

  void _show(String line) => setState(() => _last = line);

  @override
  Widget build(BuildContext context) => widget.pinned
      ? Stack(
          fit: StackFit.expand,
          children: [
            widget.child,
            if (_last != null)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: IgnorePointer(
                  child: Text(_last!, textAlign: TextAlign.center),
                ),
              ),
          ],
        )
      : ColumnLayout(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(child: widget.child),
            if (_last != null) Text(_last!),
          ],
        );
}

/// A `VoidCallback` that reports `'$name called'`.
VoidCallback reportCallback(BuildContext context, String name) =>
    CallbackReport.reporter(context, name);

/// A `ValueChanged<T>` that reports `'$name called'`.
ValueChanged<T> reportValue<T>(BuildContext context, String name) {
  final report = CallbackReport.reporter(context, name);
  return (_) => report();
}
