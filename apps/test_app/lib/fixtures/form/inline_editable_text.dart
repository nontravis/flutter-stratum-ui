import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

/// The name the field carries.
const inlineEditableTextFixtureLabel = 'Board name';

/// The text the field starts with.
const inlineEditableTextFixtureStart = 'Roadmap';

/// The words before the text the echo line shows.
const inlineEditableTextFixtureEchoPrefix = 'Name:';

/// Fixture for the inline editable text: one field named `Board name` and a
/// line that echoes the text the app holds.
///
/// A commit the user makes with Enter or by moving focus away updates the
/// line `Name: <text>`; Esc leaves it as it was.
class InlineEditableTextFixture extends StatefulWidget {
  const InlineEditableTextFixture({super.key});

  @override
  State<InlineEditableTextFixture> createState() =>
      _InlineEditableTextFixtureState();
}

class _InlineEditableTextFixtureState extends State<InlineEditableTextFixture> {
  String _name = inlineEditableTextFixtureStart;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 240,
            child: StratumInlineEditableText(
              text: _name,
              semanticLabel: inlineEditableTextFixtureLabel,
              onSubmitted: (text) => setState(() => _name = text),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text('$inlineEditableTextFixtureEchoPrefix $_name'),
          ),
        ],
      ),
    );
  }
}
