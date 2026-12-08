import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

/// The name the field carries.
const textAreaFixtureLabel = 'Message';

/// The text the field shows while it is empty.
const textAreaFixturePlaceholder = 'Your message';

/// The words before the line count the echo line shows.
const textAreaFixtureLinesPrefix = 'Lines:';

/// Fixture for the text area: one empty field and a line that counts the
/// lines of its text as the framework holds them.
///
/// The field is one multiline text field named `Message`. Each change the
/// user types, Enter included, updates the line `Lines: <n>`; Enter adds a
/// line and never leaves the field.
class TextAreaFixture extends StatefulWidget {
  const TextAreaFixture({super.key});

  @override
  State<TextAreaFixture> createState() => _TextAreaFixtureState();
}

class _TextAreaFixtureState extends State<TextAreaFixture> {
  int _lines = 1;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          StratumTextArea(
            label: textAreaFixtureLabel,
            placeholder: textAreaFixturePlaceholder,
            onChanged: (text) =>
                setState(() => _lines = '\n'.allMatches(text).length + 1),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text('$textAreaFixtureLinesPrefix $_lines'),
          ),
        ],
      ),
    );
  }
}
