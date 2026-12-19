import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

/// The header label of the accordion.
const accordionFixtureLabel = 'Shipping options';

/// Fixture for the accordion's Toggle state: one self-managed section that
/// starts closed, whose header reports its open or closed state to the
/// operating system's accessibility tree before and after each toggle.
class AccordionFixture extends StatelessWidget {
  const AccordionFixture({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: StratumAccordion(
        label: accordionFixtureLabel,
        body: Text('Standard delivery, 3 to 5 days'),
      ),
    );
  }
}
