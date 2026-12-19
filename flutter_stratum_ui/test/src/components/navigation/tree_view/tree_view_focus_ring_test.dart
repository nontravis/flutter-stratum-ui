import 'dart:ui' show Tristate;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/model/tree_view/stratum_tree_node.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tree_view/tree_view.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tree_view/tree_view_row.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

Widget _tree() => MaterialApp(
  home: Material(
    child: themedHost(
      SizedBox(
        width: 300,
        height: 400,
        child: StratumTreeView(
          nodes: const [
            StratumTreeNode(
              id: 'docs',
              label: 'Documents',
              children: [StratumTreeNode(id: 'a', label: 'Alpha')],
            ),
            StratumTreeNode(id: 'pics', label: 'Pictures'),
          ],
          expandedIds: const {'docs'},
          onSelected: (_) {},
          onExpandChanged: (_, _) {},
        ),
      ),
    ),
  ),
);

bool _ringShows(WidgetTester tester) => tester
    .widgetList<StratumFocusBorder>(
      find.descendant(
        of: find.byType(TreeViewRow),
        matching: find.byType(StratumFocusBorder),
      ),
    )
    .any((border) => border.state == FullWidgetState.focused);

bool _readsFocused(WidgetTester tester, String label) =>
    tester
        .getSemantics(find.text(label))
        .getSemanticsData()
        .flagsCollection
        .isFocused ==
    Tristate.isTrue;

Future<void> _tab(WidgetTester tester) async {
  await tester.sendKeyEvent(LogicalKeyboardKey.tab);
  await tester.pumpAndSettle();
}

Future<void> _mouseTap(WidgetTester tester, Offset at) async {
  await tester.tapAt(at, kind: PointerDeviceKind.mouse);
  await tester.pumpAndSettle();
}

void main() {
  final macOS = TargetPlatformVariant.only(TargetPlatform.macOS);

  group('a tree row focus ring', () {
    testWidgets('shows after the Tab key', (tester) async {
      await tester.pumpWidget(_tree());
      await _tab(tester);

      expect(_ringShows(tester), isTrue);
    }, variant: macOS);

    testWidgets('hides after a mouse press on another row', (tester) async {
      await tester.pumpWidget(_tree());
      await _tab(tester);
      await _mouseTap(tester, tester.getCenter(find.text('Pictures')));

      expect(_ringShows(tester), isFalse);
    }, variant: macOS);

    testWidgets('hides after a mouse press on the same row', (tester) async {
      await tester.pumpWidget(_tree());
      await _tab(tester);
      await _mouseTap(tester, tester.getCenter(find.text('Documents')));

      expect(_ringShows(tester), isFalse);
    }, variant: macOS);

    testWidgets('hides after a mouse press on empty space', (tester) async {
      await tester.pumpWidget(_tree());
      await _tab(tester);
      await _mouseTap(tester, const Offset(2, 2));

      expect(_ringShows(tester), isFalse);
    }, variant: macOS);

    testWidgets('shows again after a key', (tester) async {
      await tester.pumpWidget(_tree());
      await _tab(tester);
      await _mouseTap(tester, const Offset(2, 2));
      await _tab(tester);

      expect(_ringShows(tester), isTrue);
    }, variant: macOS);

    testWidgets(
      'hides after a mouse press while the tracked row still reads focused',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_tree());
        await _tab(tester);
        await _mouseTap(tester, tester.getCenter(find.text('Pictures')));

        expect(_ringShows(tester), isFalse);
        expect(_readsFocused(tester, 'Pictures'), isTrue);
        handle.dispose();
      },
      variant: macOS,
    );

    testWidgets(
      'a tree focused by code reads its tracked row focused with no ring',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_tree());
        await _mouseTap(tester, const Offset(2, 2));
        tester
            .widget<Focus>(
              find.byWidgetPredicate(
                (w) =>
                    w is Focus && w.focusNode?.debugLabel == 'StratumTreeView',
              ),
            )
            .focusNode!
            .requestFocus();
        await tester.pumpAndSettle();

        expect(_ringShows(tester), isFalse);
        expect(_readsFocused(tester, 'Documents'), isTrue);
        handle.dispose();
      },
      variant: macOS,
    );
  });
}
