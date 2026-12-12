import 'package:flutter/rendering.dart' show SemanticsNode;
import 'package:flutter_stratum_ui/src/components/feedback/callout/callout.dart';
import 'package:flutter_stratum_ui/src/components/feedback/callout/inline_callout.dart';
import 'package:flutter_stratum_ui/src/components/feedback/state/empty_state_section.dart';
import 'package:flutter_stratum_ui/src/components/feedback/state/state_section.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import 'message_announce_helpers.dart';

const _title = 'Nothing here yet';
const _description = 'Add one to get started.';

final Map<String, Widget> _constructors = {
  'callout': const StratumCallout(title: _title, description: _description),
  'inline callout': const StratumInlineCallout(
    title: _title,
    description: _description,
  ),
  'empty state section': const StratumEmptyStateSection(
    title: _title,
    description: _description,
  ),
  'state section': const StratumStateSection(
    title: _title,
    description: _description,
  ),
};

bool _hasLiveRegion(SemanticsNode node) {
  var found = node.getSemanticsData().flagsCollection.isLiveRegion;
  node.visitChildren((child) {
    found = found || _hasLiveRegion(child);
    return true;
  });
  return found;
}

void main() {
  for (final MapEntry(key: name, value: widget) in _constructors.entries) {
    testWidgets(
      'sends no announcement when a $name appears after its route opened',
      (tester) async {
        final handle = tester.ensureSemantics();
        final rig = AnnounceRig(tester);
        await rig.start();
        await rig.pushSecondScreen();

        await rig.showOnSecondScreen(widget);

        expect(rig.announced, isEmpty);
        expect(
          _hasLiveRegion(
            tester
                .binding
                .renderViews
                .single
                .owner!
                .semanticsOwner!
                .rootSemanticsNode!,
          ),
          isFalse,
        );
        handle.dispose();
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.android,
        TargetPlatform.iOS,
      }),
    );
  }
}
