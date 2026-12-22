import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

/// Shortcut fixture for listening key caps beside a text field and an app
/// shortcut.
///
/// Text field `Note`, a line `Echo: <text>` that shows the field's text as the
/// framework holds it, and three listening caps: Command, Shift, and K. A line
/// `Command cap: down|up` and a line `Shift cap: down|up` read where each cap
/// is drawn, measured every frame from its glyph against the cap's own box, so
/// a browser test sees the sink itself. Command+K and Control+K run the app
/// shortcut, counted in the line `Shortcut runs: <n>`. Each line is its own
/// semantics node.
class ShortcutFixture extends StatefulWidget {
  const ShortcutFixture({super.key});

  @override
  State<ShortcutFixture> createState() => _ShortcutFixtureState();
}

class _ShortcutFixtureState extends State<ShortcutFixture>
    with SingleTickerProviderStateMixin {
  final _controller = TextEditingController();
  final _commandCap = GlobalKey();
  final _shiftCap = GlobalKey();
  late final Ticker _ticker = createTicker((_) => _measure());

  /// Each cap's glyph offset from its box top at rest, read on the first
  /// frame.
  final Map<GlobalKey, double> _rest = {};
  bool _commandDown = false;
  bool _shiftDown = false;
  int _shortcutRuns = 0;

  @override
  void initState() {
    super.initState();
    _ticker.start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _controller.dispose();
    super.dispose();
  }

  /// How far the cap's glyph sits below the cap's own top, or null before
  /// layout.
  double? _glyphOffset(GlobalKey cap) {
    final box = cap.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return null;
    RenderParagraph? glyph;
    void visit(RenderObject child) {
      if (child is RenderParagraph) {
        glyph = child;
        return;
      }
      child.visitChildren(visit);
    }

    box.visitChildren(visit);
    final paragraph = glyph;
    if (paragraph == null) return null;
    return paragraph.localToGlobal(Offset.zero).dy -
        box.localToGlobal(Offset.zero).dy;
  }

  bool _isDown(GlobalKey cap) {
    final offset = _glyphOffset(cap);
    if (offset == null) return false;
    final rest = _rest.putIfAbsent(cap, () => offset);
    return offset - rest > 1;
  }

  void _measure() {
    final command = _isDown(_commandCap);
    final shift = _isDown(_shiftCap);
    if (command == _commandDown && shift == _shiftDown) return;
    setState(() {
      _commandDown = command;
      _shiftDown = shift;
    });
  }

  @override
  Widget build(BuildContext context) {
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyK, meta: true):
            _runShortcut,
        const SingleActivator(LogicalKeyboardKey.keyK, control: true):
            _runShortcut,
      },
      child: ColumnLayout(
        mainAxisAlignment: MainAxisAlignment.center,
        gap: 8,
        children: [
          TextField(
            controller: _controller,
            decoration: const InputDecoration(labelText: 'Note'),
          ),
          RowLayout(
            mainAxisAlignment: MainAxisAlignment.center,
            gap: 8,
            children: [
              StratumShortcut(
                key: _commandCap,
                keyboardKey: const StratumKey.command(),
                pressesOnKey: true,
              ),
              StratumShortcut(
                key: _shiftCap,
                keyboardKey: const StratumKey.shift(),
                pressesOnKey: true,
              ),
              const StratumShortcut(
                keyboardKey: StratumKey.character('K'),
                pressesOnKey: true,
              ),
            ],
          ),
          _line('Command cap: ${_commandDown ? 'down' : 'up'}'),
          _line('Shift cap: ${_shiftDown ? 'down' : 'up'}'),
          _line('Shortcut runs: $_shortcutRuns'),
          ListenableBuilder(
            listenable: _controller,
            builder: (context, _) => _line('Echo: ${_controller.text}'),
          ),
        ],
      ),
    );
  }

  void _runShortcut() => setState(() => _shortcutRuns++);

  static Widget _line(String text) =>
      Semantics(container: true, child: Text(text));
}
