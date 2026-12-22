import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
// ignore: implementation_imports, the fixture builds an editor the way a Stratum text field will.
import 'package:flutter_stratum_ui/src/components/common/overlay/select_tooltip_input.dart';

/// The text of the field a secondary click acts on.
const selectTooltipFixtureFieldText = 'Selectable field text';

/// The text of the app's own selectable area.
const selectTooltipFixtureAreaText = 'Selectable area text';

/// Key of the field that holds [selectTooltipFixtureFieldText].
const selectTooltipFixtureFieldKey = Key('select-tooltip-field');

/// Key of the Stratum text input that holds [selectTooltipFixtureFieldText].
const selectTooltipFixtureInputKey = Key('select-tooltip-input');

/// Key of the read-only empty field, whose every action is off.
const selectTooltipFixtureEmptyKey = Key('select-tooltip-empty');

/// Key of the app's own selectable area.
const selectTooltipFixtureAreaKey = Key('select-tooltip-area');

/// Fixture for the select tooltip over text a secondary click reaches.
///
/// It holds a Stratum text input with text, a field with text and a read-only
/// empty field, both plain editors inside the input scope, and a plain
/// selectable area built the way an app builds one. A host that wraps it in the app wrapper shows the actions list
/// in place of the browser menu.
class SelectTooltipFixture extends StatelessWidget {
  const SelectTooltipFixture({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            key: selectTooltipFixtureInputKey,
            width: 240,
            child: _Input(),
          ),
          const SizedBox(height: 24),
          const SizedBox(
            key: selectTooltipFixtureFieldKey,
            width: 240,
            child: _Editor(
              text: selectTooltipFixtureFieldText,
              readOnly: false,
            ),
          ),
          const SizedBox(height: 24),
          const SizedBox(
            key: selectTooltipFixtureEmptyKey,
            width: 240,
            height: 24,
            child: _Editor(text: '', readOnly: true),
          ),
          const SizedBox(height: 24),
          SelectionArea(
            key: selectTooltipFixtureAreaKey,
            contextMenuBuilder: selectTooltipForSelectableRegion,
            child: const Text(selectTooltipFixtureAreaText),
          ),
        ],
      ),
    );
  }
}

/// A Stratum text input that holds [selectTooltipFixtureFieldText].
class _Input extends StatefulWidget {
  const _Input();

  @override
  State<_Input> createState() => _InputState();
}

class _InputState extends State<_Input> {
  final _controller = TextEditingController(
    text: selectTooltipFixtureFieldText,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      StratumTextInput(controller: _controller, label: 'Name');
}

/// A plain editor in the input scope, with Flutter's own selection gestures.
class _Editor extends StatefulWidget {
  const _Editor({required this.text, required this.readOnly});

  final String text;
  final bool readOnly;

  @override
  State<_Editor> createState() => _EditorState();
}

class _EditorState extends State<_Editor>
    implements TextSelectionGestureDetectorBuilderDelegate {
  late final _controller = TextEditingController(text: widget.text);
  final _focusNode = FocusNode();
  late final _gestures = TextSelectionGestureDetectorBuilder(delegate: this);

  @override
  final editableTextKey = GlobalKey<EditableTextState>();

  @override
  bool get forcePressEnabled => false;

  @override
  bool get selectionEnabled => true;

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SelectTooltipInputScope(
    onMenuKey: () => editableTextKey.currentState?.showToolbar(),
    child: _gestures.buildGestureDetector(
      behavior: HitTestBehavior.translucent,
      child: EditableText(
        key: editableTextKey,
        controller: _controller,
        focusNode: _focusNode,
        readOnly: widget.readOnly,
        rendererIgnoresPointer: true,
        style: DefaultTextStyle.of(context).style,
        cursorColor: const Color(0xFF000000),
        backgroundCursorColor: const Color(0xFF888888),
        contextMenuBuilder: selectTooltipForEditableText,
      ),
    ),
  );
}
