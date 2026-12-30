import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Shows the callbacks the last action called under its [child], one line each
/// in call order.
///
/// Calls that come before the next build belong to one action; a callback it
/// calls twice shows once.
class CallbackReport extends StatefulWidget {
  const CallbackReport({super.key, this.pinned = false, required this.child});

  /// Whether the lines float at the bottom over [child], which then gets the
  /// whole stage and never moves when they appear.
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
  /// The lines of the last action.
  List<String> _lines = const [];

  /// Whether a build drew [_lines], so the next call starts a new action.
  bool _isDrawn = false;

  void _show(String line) => setState(() {
    final earlier = _isDrawn ? const <String>[] : _lines;
    _lines = earlier.contains(line) ? earlier : [...earlier, line];
    _isDrawn = false;
  });

  @override
  Widget build(BuildContext context) {
    _isDrawn = true;
    return _layout();
  }

  Widget _layout() => widget.pinned
      ? Stack(
          fit: StackFit.expand,
          children: [
            widget.child,
            if (_lines.isNotEmpty)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: IgnorePointer(
                  child: ColumnLayout(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final line in _lines)
                        Text(line, textAlign: TextAlign.center),
                    ],
                  ),
                ),
              ),
          ],
        )
      : ColumnLayout(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(child: widget.child),
            for (final line in _lines) Text(line),
          ],
        );
}

/// A `VoidCallback` that reports `'$name called'`.
VoidCallback reportCallback(BuildContext context, String name) =>
    CallbackReport.reporter(context, name);

/// [child] under a scope that declares [shortcuts], each reporting
/// `'<its id> shortcut called'` when its keys are pressed. A part of [child] that
/// shows one of them finds it by its id.
Widget reportShortcuts(
  List<StratumKeyboardShortcut> shortcuts, {
  required Widget child,
}) => Builder(
  builder: (context) => StratumShortcutScope(
    shortcuts: [
      for (final shortcut in shortcuts)
        shortcut.copyWith(
          onInvoked: reportCallback(context, '${shortcut.id} shortcut'),
        ),
    ],
    child: child,
  ),
);

/// [reportShortcuts] with a report of its own, for a story whose setup adds
/// none.
Widget shortcutReport(
  List<StratumKeyboardShortcut> shortcuts, {
  required Widget child,
}) => CallbackReport(child: reportShortcuts(shortcuts, child: child));

/// A `ValueChanged<T>` that reports `'$name called'`.
ValueChanged<T> reportValue<T>(BuildContext context, String name) {
  final report = CallbackReport.reporter(context, name);
  return (_) => report();
}
