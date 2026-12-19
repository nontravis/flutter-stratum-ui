import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_stratum_ui/src/components/form/common/field_target.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

void main() {
  group('fieldBoxHeight', () {
    test('a height under minFieldHeight lays out at minFieldHeight', () {
      expect(fieldBoxHeight(20, 40), minFieldHeight);
    });

    test('a height at or above minFieldHeight lays out as given', () {
      expect(fieldBoxHeight(24, 40), 24);
      expect(fieldBoxHeight(56, 40), 56);
    });

    test('no custom height lays out at the step height', () {
      expect(fieldBoxHeight(null, 40), 40);
    });
  });

  group('fieldTargetExtent', () {
    for (final platform in TargetPlatform.values) {
      for (final step in [WidgetSize.small, WidgetSize.medium]) {
        test('small steps: ${step.name} on ${platform.name} takes 24', () {
          expect(
            fieldTargetExtent(step: step, platform: platform, boxHeight: 48),
            24,
          );
        });
      }
    }

    for (final (platform, extent) in [
      (TargetPlatform.iOS, 44.0),
      (TargetPlatform.android, 48.0),
      (TargetPlatform.macOS, 24.0),
      (TargetPlatform.windows, 24.0),
      (TargetPlatform.linux, 24.0),
    ]) {
      test('large: on ${platform.name} the box takes $extent', () {
        expect(
          fieldTargetExtent(
            step: WidgetSize.large,
            platform: platform,
            boxHeight: 48,
          ),
          extent,
        );
      });
    }

    for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
      test('large: on the web the box takes 24 whatever the user agent '
          '(${platform.name})', () {
        expect(
          fieldTargetExtent(
            step: WidgetSize.large,
            platform: platform,
            boxHeight: 48,
            web: true,
          ),
          24,
        );
      });
    }

    test('custom height: a 40 px box at large on Android gives 40', () {
      expect(
        fieldTargetExtent(
          step: WidgetSize.large,
          platform: TargetPlatform.android,
          boxHeight: 40,
        ),
        40,
      );
    });

    test('custom height: a box shorter than 24 at small gives its height', () {
      expect(
        fieldTargetExtent(
          step: WidgetSize.small,
          platform: TargetPlatform.android,
          boxHeight: 20,
        ),
        20,
      );
    });
  });

  group('FieldTarget semantics', () {
    const label = 'Go';

    /// A 20 px control at the top left of a host [height] high, as a button.
    Widget field({
      required double height,
      double left = 0,
      bool reaches = true,
    }) => Directionality(
      textDirection: TextDirection.ltr,
      child: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: 200,
          height: height,
          child: FieldTargetHost(
            child: Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: EdgeInsets.only(left: left),
                child: FieldTarget(
                  step: WidgetSize.large,
                  boxHeight: height,
                  reaches: reaches,
                  child: Semantics(
                    button: true,
                    label: label,
                    onTap: () {},
                    child: const SizedBox(width: 20, height: 20),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    /// The node's rect in logical pixels of the view.
    Rect rectOf(WidgetTester tester, SemanticsNode node) {
      var rect = node.rect;
      for (SemanticsNode? current = node; current != null;) {
        final transform = current.transform;
        if (transform != null) {
          rect = MatrixUtils.transformRect(transform, rect);
        }
        current = current.parent;
      }
      final ratio = tester.view.devicePixelRatio;
      return Rect.fromLTRB(
        rect.left / ratio,
        rect.top / ratio,
        rect.right / ratio,
        rect.bottom / ratio,
      );
    }

    Rect hitRectOf(WidgetTester tester) {
      final host = tester.renderObject<RenderBox>(find.byType(FieldTargetHost));
      return tester
          .renderObject<RenderFieldTarget>(find.byType(FieldTarget))
          .hitRectIn(host)
          .shift(tester.getTopLeft(find.byType(FieldTargetHost)));
    }

    /// Draws as Android does, whose tap target is the largest.
    void useAndroid() {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
    }

    testWidgets('the control reads as a node as wide as its tap area', (
      tester,
    ) async {
      useAndroid();
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(field(height: 60, left: 40));

      final node = tester.getSemantics(find.bySemanticsLabel(label));
      expect(rectOf(tester, node), hitRectOf(tester));
      expect(rectOf(tester, node).size, const Size(48, 48));
      expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
      handle.dispose();
    });

    testWidgets('a host that grows moves the node to the new tap area', (
      tester,
    ) async {
      useAndroid();
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(field(height: 30));
      expect(
        rectOf(tester, tester.getSemantics(find.bySemanticsLabel(label))),
        hitRectOf(tester),
      );

      await tester.pumpWidget(field(height: 60));

      final node = tester.getSemantics(find.bySemanticsLabel(label));
      expect(rectOf(tester, node), hitRectOf(tester));
      expect(rectOf(tester, node).height, 48);
      handle.dispose();
    });

    testWidgets('a control that stops taking area drops back to the rect it '
        'draws', (tester) async {
      useAndroid();
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(field(height: 60, left: 40));
      expect(
        rectOf(tester, tester.getSemantics(find.bySemanticsLabel(label))).size,
        const Size(48, 48),
      );

      await tester.pumpWidget(field(height: 60, left: 40, reaches: false));

      final node = tester.getSemantics(find.bySemanticsLabel(label));
      expect(rectOf(tester, node).size, const Size(20, 20));
      handle.dispose();
    });

    testWidgets('a control that takes no area outside its own rect keeps the '
        'rect it draws', (tester) async {
      useAndroid();
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(field(height: 60, left: 40, reaches: false));

      final node = tester.getSemantics(find.bySemanticsLabel(label));
      expect(rectOf(tester, node).size, const Size(20, 20));
      handle.dispose();
    });
  });
}
