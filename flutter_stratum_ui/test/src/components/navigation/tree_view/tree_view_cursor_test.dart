import 'package:flutter/foundation.dart'
    show TargetPlatform, debugDefaultTargetPlatformOverride;
import 'package:flutter_stratum_ui/src/components/common/model/tree_view/stratum_tree_node.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tree_view/tree_expand_button.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tree_view/tree_view.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tree_view/tree_view_row.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';

Finder _rowOf(String label) =>
    find.ancestor(of: find.text(label), matching: find.byType(TreeViewRow));

Finder _chevronOf(String label) => find
    .descendant(of: _rowOf(label), matching: find.byType(TreeExpandButton))
    .first;

void main() {
  testWidgets('mouse cursor: a mouse on the label or the chevron of an '
      'enabled row shows the enabled tap cursor, and on a disabled row the '
      'forbidden one', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    await tester.pumpWidget(
      withCursorSentinel(
        themedHost(
          Localizations(
            locale: const Locale('en'),
            delegates: const [DefaultWidgetsLocalizations.delegate],
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: SizedBox(
                width: 300,
                height: 640,
                child: StratumTreeView(
                  nodes: const [
                    StratumTreeNode(
                      id: 'on',
                      label: 'On',
                      children: [StratumTreeNode(id: 'kid', label: 'Kid')],
                    ),
                    StratumTreeNode(
                      id: 'off',
                      label: 'Off',
                      disabled: true,
                      children: [StratumTreeNode(id: 'kin', label: 'Kin')],
                    ),
                  ],
                  expandedIds: const {},
                  onSelected: (_) {},
                  onExpandChanged: (_, _) {},
                ),
              ),
            ),
          ),
        ),
      ),
    );

    for (final at in [
      tester.getCenter(find.text('On')),
      tester.getCenter(_chevronOf('On')),
    ]) {
      expect(await cursorAt(tester, at), enabledTapCursor);
    }
    for (final at in [
      tester.getCenter(find.text('Off')),
      tester.getCenter(_chevronOf('Off')),
    ]) {
      expect(await cursorAt(tester, at), SystemMouseCursors.forbidden);
    }
  });
}
