import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

/// The name the field carries.
const tagDropdownFixtureLabel = 'Skills';

/// The name of the button that picks the next skill.
const tagDropdownFixtureAction = 'Pick next';

/// The skills the list offers.
const tagDropdownFixtureSkills = ['Dart', 'Flutter', 'Figma'];

/// Fixture for the tag dropdown: one field named `Skills` that starts with the
/// first skill picked, and a button that picks the next one.
///
/// Each pick changes the picked set, which a screen reader announces once as
/// the picked count.
class TagDropdownFixture extends StatefulWidget {
  const TagDropdownFixture({super.key});

  @override
  State<TagDropdownFixture> createState() => _TagDropdownFixtureState();
}

class _TagDropdownFixtureState extends State<TagDropdownFixture> {
  Set<int> _picked = {0};

  void _pickNext() {
    if (_picked.length == tagDropdownFixtureSkills.length) return;
    setState(() => _picked = {..._picked, _picked.length});
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          StratumTagDropdown<int>(
            label: tagDropdownFixtureLabel,
            options: [
              for (final (index, name) in tagDropdownFixtureSkills.indexed)
                StratumDropdownOption(value: index, label: name),
            ],
            value: _picked,
            onChanged: (next) => setState(() => _picked = next),
          ),
          Semantics(
            button: true,
            label: tagDropdownFixtureAction,
            excludeSemantics: true,
            onTap: _pickNext,
            child: GestureDetector(
              onTap: _pickNext,
              child: const Padding(
                padding: EdgeInsets.all(16),
                child: Text(tagDropdownFixtureAction),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
