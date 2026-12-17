import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// The shortcut ids whose key names the components under a tooltip trigger
/// read in their names, so the trigger's text leaves those names out.
///
/// Each [ShownShortcutReporter] holds one id. It reports after the frame
/// that builds it, never during a build, and drops its id when it leaves the
/// tree; listeners hear each change once that frame ends.
@internal
final class ShownShortcuts with ChangeNotifier {
  final Map<BuildContext, String> _idOf = {};

  bool _isDisposed = false;

  /// Whether a component below reads the key names of [id].
  bool shows(String id) => _idOf.containsValue(id);

  /// Records, after this frame, that [reporter] reads the key names of [id],
  /// or none when [id] is null.
  void reportAfterFrame(BuildContext reporter, String? id) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_isDisposed || !reporter.mounted) return;
      if (_idOf[reporter] == id) return;
      if (id == null) {
        _idOf.remove(reporter);
      } else {
        _idOf[reporter] = id;
      }
      notifyListeners();
    });
  }

  /// Drops [reporter]'s id now and tells the listeners once this frame ends,
  /// as a listener may not rebuild while the tree unmounts.
  void dropAfterFrame(BuildContext reporter) {
    if (_idOf.remove(reporter) == null) return;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (!_isDisposed) notifyListeners();
      })
      ..scheduleFrame();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}

/// Publishes a [ShownShortcuts] to the components below it.
@internal
class ShownShortcutsScope extends InheritedWidget {
  const new({super.key, required this.shortcuts, required super.child});

  final ShownShortcuts shortcuts;

  /// The registry above [context], else null; [context] depends on it.
  static ShownShortcuts? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<ShownShortcutsScope>()
      ?.shortcuts;

  @override
  bool updateShouldNotify(ShownShortcutsScope oldWidget) =>
      shortcuts != oldWidget.shortcuts;
}

/// Reports to the [ShownShortcuts] above that [child] reads the key names of
/// [id], for as long as it stays in the tree; a null [id] reports none.
///
/// A component places one around its tap surface and passes
/// `ShortcutHint.shownId`, so a cleared shortcut and a component that
/// leaves both drop the id. It passes `ShortcutHint.keyPhrase` as
/// [keyPhrase], which the surface keeps after a tooltip trigger's name when
/// that name replaces the component's own.
@internal
class ShownShortcutReporter extends StatefulWidget {
  const new({
    super.key,
    required this.id,
    required this.keyPhrase,
    required this.child,
  });

  final String? id;

  /// The key names that end the component's name, else null.
  final String? keyPhrase;

  final Widget child;

  /// The [keyPhrase] of the nearest reporter above [context], else null.
  static String? keyPhraseOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_KeyPhraseScope>()?.keyPhrase;

  @override
  State<ShownShortcutReporter> createState() => _ShownShortcutReporterState();
}

class _ShownShortcutReporterState extends State<ShownShortcutReporter> {
  ShownShortcuts? _registry;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final registry = ShownShortcutsScope.maybeOf(context);
    if (registry != _registry) _registry?.dropAfterFrame(context);
    _registry = registry;
    _report();
  }

  @override
  void didUpdateWidget(ShownShortcutReporter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.id != oldWidget.id) _report();
  }

  void _report() => _registry?.reportAfterFrame(context, widget.id);

  @override
  void dispose() {
    _registry?.dropAfterFrame(context);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      _KeyPhraseScope(keyPhrase: widget.keyPhrase, child: widget.child);
}

class _KeyPhraseScope extends InheritedWidget {
  const new({required this.keyPhrase, required super.child});

  final String? keyPhrase;

  @override
  bool updateShouldNotify(_KeyPhraseScope oldWidget) =>
      keyPhrase != oldWidget.keyPhrase;
}
