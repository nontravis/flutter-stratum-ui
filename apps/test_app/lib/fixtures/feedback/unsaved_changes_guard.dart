import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';

/// Unsaved-changes fixture: a guarded page whose two buttons set whether its
/// changes are saved, and a line that says which.
class UnsavedChangesGuardFixture extends StatefulWidget {
  const UnsavedChangesGuardFixture({super.key});

  @override
  State<UnsavedChangesGuardFixture> createState() =>
      _UnsavedChangesGuardFixtureState();
}

class _UnsavedChangesGuardFixtureState
    extends State<UnsavedChangesGuardFixture> {
  final _changes = UnsavedChangesController();

  @override
  void dispose() {
    _changes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return UnsavedChangesGuard(
      controller: _changes,
      child: ColumnLayout(
        mainAxisAlignment: MainAxisAlignment.center,
        gap: 8,
        children: [
          FilledButton(
            onPressed: () => _changes.hasUnsavedChanges = true,
            child: const Text('Mark unsaved'),
          ),
          FilledButton(
            onPressed: () => _changes.hasUnsavedChanges = false,
            child: const Text('Mark saved'),
          ),
          ListenableBuilder(
            listenable: _changes,
            builder: (context, _) => Text(
              _changes.hasUnsavedChanges
                  ? 'Unsaved changes'
                  : 'Nothing to save',
            ),
          ),
        ],
      ),
    );
  }
}
