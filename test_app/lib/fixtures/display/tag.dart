import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

/// The name the tag carries.
const tagFixtureName = 'Jane Cooper';

/// Shown once the app has removed the tag.
const tagFixtureEmptyLabel = 'No people picked';

/// Fixture for the removable tag: one tag, whose close button the app answers
/// by taking the tag out in the same frame, as a multi-select field does.
///
/// The close button is one node named `Remove Jane Cooper`; once it is
/// pressed the tag leaves and the line `No people picked` shows, so a screen
/// reader has only the tag's announcement `Removed Jane Cooper` to hear.
class TagFixture extends StatefulWidget {
  const TagFixture({super.key});

  @override
  State<TagFixture> createState() => _TagFixtureState();
}

class _TagFixtureState extends State<TagFixture> {
  bool _present = true;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: _present
          ? StratumTag(
              label: tagFixtureName,
              onRemove: () => setState(() => _present = false),
            )
          : const Text(tagFixtureEmptyLabel),
    );
  }
}
