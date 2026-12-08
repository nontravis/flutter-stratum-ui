import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

/// The label of the row the surface sits behind.
const selectBackgroundChosenLabel = 'Chosen row';

/// The label of the row with no surface.
const selectBackgroundOtherLabel = 'Other row';

/// Fixture for `StratumSelectBackground`: two rows in a column, the first
/// chosen and the second not.
///
/// Each row is one labeled node, `Chosen row` and `Other row`, so a test
/// reads each row's selected state from the OS tree by its label.
class SelectBackgroundFixture extends StatelessWidget {
  const SelectBackgroundFixture({super.key});

  @override
  Widget build(BuildContext context) {
    return const ColumnLayout(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _Row(label: selectBackgroundChosenLabel, isSelected: true),
        _Row(label: selectBackgroundOtherLabel, isSelected: false),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.isSelected});

  final String label;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return StratumSelectBackground(
      isSelected: isSelected,
      child: ContainerLayout(
        style: const WidgetStyle(
          padding: EdgeInsetsDirectional.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
        ),
        semantics: SemanticsProperties(label: label),
        child: ExcludeSemantics(child: Text(label)),
      ),
    );
  }
}
