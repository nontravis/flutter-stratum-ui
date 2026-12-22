import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

/// The name the first field carries.
const textInputFixtureLabel = 'Email address';

/// The text the first field shows while it is empty.
const textInputFixturePlaceholder = 'name@example.com';

/// The hint under the first field.
const textInputFixtureHelperText = 'We never share it';

/// The name of the icon item before the first field's value.
const textInputFixtureLeftLabel = 'Mail options';

/// The name of the button item after the first field's value.
const textInputFixtureRightLabel = 'Send';

/// The name the second field carries; it hides its text.
const textInputFixtureMaskedLabel = 'Password';

/// The name the third field carries; it wraps its value over three lines.
const textInputFixtureNotesLabel = 'Notes';

/// The words before the value the notes submit line shows.
const textInputFixtureNotesSentPrefix = 'Notes sent:';

/// The words before the value the first submit line shows.
const textInputFixtureSubmittedPrefix = 'Submitted:';

/// The words before the item the press line shows.
const textInputFixturePressedPrefix = 'Pressed:';

/// Fixture for the text input: a field named `Email address` with a clear
/// button, an acting icon item before its value and an acting button item
/// after it, a second field named `Password` that hides its text, and a third
/// field named `Notes` that wraps its value over three lines.
///
/// Enter in the first field updates the line `Submitted: <value>`; pressing
/// either item updates the line `Pressed: <item>`; Enter in the third field
/// updates the line `Notes sent: <value>` and adds no line to the value.
class TextInputFixture extends StatefulWidget {
  const TextInputFixture({super.key});

  @override
  State<TextInputFixture> createState() => _TextInputFixtureState();
}

class _TextInputFixtureState extends State<TextInputFixture> {
  String _submitted = '-';
  String _pressed = '-';
  String _notesSent = '-';

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          StratumTextInput(
            label: textInputFixtureLabel,
            placeholder: textInputFixturePlaceholder,
            helperText: textInputFixtureHelperText,
            isClearable: true,
            leftItem: StratumTextInputLeftItem.icon(
              icon: Icons.mail_outline,
              semanticLabel: textInputFixtureLeftLabel,
              onPressed: () =>
                  setState(() => _pressed = textInputFixtureLeftLabel),
            ),
            rightItem: StratumTextInputRightItem.button(
              label: textInputFixtureRightLabel,
              onPressed: () =>
                  setState(() => _pressed = textInputFixtureRightLabel),
            ),
            onSubmitted: (value) => setState(() => _submitted = value),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text('$textInputFixtureSubmittedPrefix $_submitted'),
          ),
          Text('$textInputFixturePressedPrefix $_pressed'),
          const Padding(
            padding: EdgeInsets.only(top: 16),
            child: StratumTextInput(
              label: textInputFixtureMaskedLabel,
              obscureText: true,
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: StratumTextInput(
              label: textInputFixtureNotesLabel,
              maxLines: 3,
              onSubmitted: (value) => setState(() => _notesSent = value),
            ),
          ),
          Text('$textInputFixtureNotesSentPrefix $_notesSent'),
        ],
      ),
    );
  }
}
