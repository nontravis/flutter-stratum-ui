import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

/// The name the field carries.
const tagInputFixtureLabel = 'Emails';

/// The tags the field starts with.
const tagInputFixtureTags = ['a', 'b'];

/// Fixture for the tag input: one field named `Emails` that starts with the
/// tags `a` and `b` and keeps the list its `onChanged` hands back.
class TagInputFixture extends StatefulWidget {
  const TagInputFixture({super.key});

  @override
  State<TagInputFixture> createState() => _TagInputFixtureState();
}

class _TagInputFixtureState extends State<TagInputFixture> {
  List<String> _tags = tagInputFixtureTags;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: 300,
        child: StratumTagInput(
          label: tagInputFixtureLabel,
          value: _tags,
          onChanged: (next) => setState(() => _tags = next),
        ),
      ),
    );
  }
}
