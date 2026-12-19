// A glyph reads its caller's label; an unlabeled glyph adds no semantics
// node, and inside a labeled control it reads the control's label alone.
import 'package:flutter/semantics.dart';
import 'package:flutter_stratum_ui/src/application/stratum_application.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../theme_runtime_fakes.dart';

const _glyphLabel = 'Back';
const _controlLabel = 'Go to previous page';

Future<void> _pumpApp(WidgetTester tester, Widget body) async {
  final controller = await StratumThemeController.preload(
    bundle: FakeThemeBundle(),
  );
  addTearDown(controller.dispose);
  await tester.pumpWidget(
    StratumApplication(
      controller: controller,
      appBuilder: (context, stratum) => MaterialApp(
        theme: stratum.theme,
        darkTheme: stratum.darkTheme,
        builder: stratum.builder,
        home: Scaffold(body: Center(child: body)),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// Every node in the subtree of [node], [node] included.
List<SemanticsNode> _subtree(SemanticsNode node) {
  final nodes = <SemanticsNode>[node];
  node.visitChildren((child) {
    nodes.addAll(_subtree(child));
    return true;
  });
  return nodes;
}

int _nodeCount(WidgetTester tester) =>
    tester.semantics.simulatedAccessibilityTraversal().length;

/// A widget test with semantics on; the handle is disposed even when an
/// expectation fails.
void semanticsTest(
  String description,
  Future<void> Function(WidgetTester) body,
) {
  testWidgets(description, (tester) async {
    final handle = tester.ensureSemantics();
    try {
      await body(tester);
    } finally {
      handle.dispose();
    }
  });
}

void main() {
  group('screen reader label: a glyph', () {
    semanticsTest('a labeled glyph reads its label', (tester) async {
      await _pumpApp(
        tester,
        const Icon(PhosphorIconsRegular.arrowLeft, semanticLabel: _glyphLabel),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel(_glyphLabel)),
        matchesSemantics(label: _glyphLabel),
      );
    });

    semanticsTest('an unlabeled glyph adds no semantics node', (tester) async {
      await _pumpApp(tester, const SizedBox.shrink());
      final without = _nodeCount(tester);
      await _pumpApp(tester, const Icon(PhosphorIconsRegular.arrowLeft));
      expect(_nodeCount(tester), without);
    });

    semanticsTest('an unlabeled glyph in a labeled control reads the '
        "control's label alone", (tester) async {
      await _pumpApp(
        tester,
        StratumInkWell(
          onTap: () {},
          semantics: const SemanticsProperties(label: _controlLabel),
          child: const Icon(PhosphorIconsRegular.arrowLeft),
        ),
      );
      final control = tester.getSemantics(find.byType(StratumInkWell));
      final labels = _subtree(control)
          .map((node) => node.label)
          .where((label) => label.isNotEmpty);
      expect(labels, [_controlLabel]);
      expect(control.flagsCollection.isButton, isTrue);
    });
  });
}
