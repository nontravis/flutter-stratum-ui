import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

/// The name the field carries.
const fieldFrameFixtureLabel = 'Email';

/// The hint shown until the check fails.
const fieldFrameFixtureHelper = 'We never share it';

/// The message the failed check shows.
const fieldFrameFixtureError = 'Enter an email address';

/// The name of the button that runs the check.
const fieldFrameFixtureAction = 'Check';

/// Fixture for the field frame: one empty field and a button whose check
/// always fails.
///
/// The field is one node named `Email`, hinted `We never share it`. Pressing
/// `Check` replaces the hint with the error `Enter an email address`, which a
/// screen reader announces once, and the field node reads it as its hint.
class FieldFrameFixture extends StatefulWidget {
  const FieldFrameFixture({super.key});

  @override
  State<FieldFrameFixture> createState() => _FieldFrameFixtureState();
}

class _FieldFrameFixtureState extends State<FieldFrameFixture> {
  bool _failed = false;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          StratumFieldFrame(
            label: fieldFrameFixtureLabel,
            helperText: fieldFrameFixtureHelper,
            errorText: _failed ? fieldFrameFixtureError : null,
            builder: (context, state) => Semantics(
              textField: true,
              child: ContainerLayout(
                style: state.boxStyle.copyWith(width: 240, height: 40),
              ),
            ),
          ),
          Semantics(
            button: true,
            label: fieldFrameFixtureAction,
            excludeSemantics: true,
            onTap: () => setState(() => _failed = true),
            child: GestureDetector(
              onTap: () => setState(() => _failed = true),
              child: const Padding(
                padding: EdgeInsets.all(16),
                child: Text(fieldFrameFixtureAction),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
