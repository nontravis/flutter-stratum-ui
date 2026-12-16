import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/touch_selection_handles.dart';
import 'package:flutter_test/flutter_test.dart';

const _color = Color(0xFF2B7FFF);

/// A host of the mixin that records each build's selection color.
class _Host extends StatefulWidget {
  const new({required this.focusNode, required this.colors});

  final FocusNode focusNode;
  final List<Color?> colors;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> with TouchSelectionHandles<_Host> {
  @override
  final TextEditingController selectionController = TextEditingController();

  @override
  bool get isSelectionReadOnly => false;

  @override
  bool get isSelectionDisabled => false;

  @override
  void dispose() {
    selectionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    widget.colors.add(selectionColorWhenFocused(widget.focusNode, _color));
    return Focus(focusNode: widget.focusNode, child: const SizedBox());
  }
}

void main() {
  testWidgets('a swapped focus node drives the selection color and the old '
      'node leaves no listener', (tester) async {
    final first = FocusNode();
    final second = FocusNode();
    addTearDown(first.dispose);
    addTearDown(second.dispose);
    final colors = <Color?>[];
    await tester.pumpWidget(_Host(focusNode: first, colors: colors));
    await tester.pumpWidget(_Host(focusNode: second, colors: colors));
    colors.clear();

    second.requestFocus();
    await tester.pumpAndSettle();

    expect(colors.last, _color);

    // The framework's own listeners left the old node with the swap, so any
    // listener still on it is the mixin's.
    // ignore: invalid_use_of_protected_member
    expect(first.hasListeners, isFalse);
  });
}
