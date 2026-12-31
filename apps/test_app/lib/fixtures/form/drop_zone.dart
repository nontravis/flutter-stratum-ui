import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

/// The line the zone shows and a screen reader names it by.
const dropZoneFixtureLabel = 'Drop files here';

/// The line a screen reader reads as the zone's hint.
const dropZoneFixtureHelper = 'PNG, up to 5 MB';

/// The line the zone shows as its error, a live region.
const dropZoneFixtureError = 'File is larger than 5 MB';

/// Fixture for the drop zone: one zone with a helper line and an error line,
/// over the real OS drop bridge of the engine under test.
class DropZoneFixture extends StatelessWidget {
  const DropZoneFixture({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: 320,
        child: StratumDropZone(
          onPressed: () {},
          label: dropZoneFixtureLabel,
          helperText: dropZoneFixtureHelper,
          errorText: dropZoneFixtureError,
        ),
      ),
    );
  }
}
