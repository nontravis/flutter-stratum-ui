import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

/// The code a press copies.
const addressTextFixtureCode = '123-4-56789-0';

/// The name of the code.
const addressTextFixtureName = 'Account number';

/// The words before the outcome the result line shows.
const addressTextFixtureResultPrefix = 'Result:';

/// Fixture for the address text: one short code, and a line that shows how the
/// last copy ended.
///
/// The line reads `Result: copied` or `Result: failed`, since the tooltip that
/// says so on screen is not in the accessibility tree.
class AddressTextFixture extends StatefulWidget {
  const AddressTextFixture({super.key});

  @override
  State<AddressTextFixture> createState() => _AddressTextFixtureState();
}

class _AddressTextFixtureState extends State<AddressTextFixture> {
  String _result = '-';

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          StratumAddressText(
            addressTextFixtureCode,
            name: addressTextFixtureName,
            onCopied: () => setState(() => _result = 'copied'),
            onCopyFailed: (_) => setState(() => _result = 'failed'),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text('$addressTextFixtureResultPrefix $_result'),
          ),
        ],
      ),
    );
  }
}
