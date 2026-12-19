import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import 'fake_stratum_theme.dart';

/// The product of the opacity layers above [at] in the render tree.
double paintedOpacity(WidgetTester tester, Finder at) {
  var product = 1.0;
  RenderObject? node = tester.renderObject(at);
  while (node != null) {
    if (node is RenderOpacity) product *= node.opacity;
    node = node.parent;
  }
  return product;
}

/// The color the glyph under [at] paints with.
Color? glyphColor(WidgetTester tester, Finder at) => tester
    .widget<RichText>(find.descendant(of: at, matching: find.byType(RichText)))
    .text
    .style
    ?.color;

/// Every `export` line under `lib/` that matches [part].
Iterable<String> exportLinesMatching(RegExp part) =>
    Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'))
        .expand((file) => file.readAsLinesSync())
        .where((line) => line.startsWith('export '))
        .where(part.hasMatch);

/// The fill the face of [part] paints this frame, or null while it paints
/// none: the second box under the part, below the tap surface's own.
Color? paintedFill(WidgetTester tester, Finder part) {
  final face = find.descendant(
    of: part,
    matching: find.byType(ContainerLayout),
  );
  final boxes = find.descendant(
    of: face.at(1),
    matching: find.byWidgetPredicate(
      (widget) =>
          widget is DecoratedBox && widget.decoration is StyleDecoration,
    ),
  );
  if (boxes.evaluate().isEmpty) return null;
  final decoration =
      tester.widget<DecoratedBox>(boxes.first).decoration as StyleDecoration;
  return decoration.color;
}

/// Moves a mouse pointer onto the middle of [target] and pumps one frame.
Future<void> hoverOver(WidgetTester tester, Finder target) async {
  final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await gesture.addPointer(location: Offset.zero);
  addTearDown(gesture.removePointer);
  await gesture.moveTo(tester.getCenter(target));
  await tester.pump();
}

/// How a part's fill moves on hover, for the part that [build] draws.
///
/// [hoverFill] reads the hover color from the part's theme; [build] draws the
/// public widget in a host of the theme it gets, whose `fast` level lasts 77
/// ms by default. [part] finds the one part that is hovered.
///
/// With [pressFill], the same checks run for a press held on [part], which
/// must then have an activation callback.
void fillMotionTests({
  required String subject,
  required Widget Function(StratumThemeData theme) build,
  required Finder part,
  required Color Function(WidgetTester tester) hoverFill,
  Color Function(WidgetTester tester)? pressFill,
}) {
  final theme = motionTheme();

  Widget host({bool disableAnimations = false, StratumThemeData? themeData}) =>
      MediaQuery(
        data: MediaQueryData(disableAnimations: disableAnimations),
        child: build(themeData ?? theme),
      );

  for (final fast in [
    const Duration(milliseconds: 77),
    const Duration(milliseconds: 200),
  ]) {
    testWidgets('$subject fill eases to its hover color over the theme fast '
        'duration of ${fast.inMilliseconds} ms', (tester) async {
      await tester.pumpWidget(host(themeData: motionTheme(fast: fast)));
      await hoverOver(tester, part);

      expect(paintedFill(tester, part), isNot(hoverFill(tester)));

      await tester.pump(fast ~/ 2);
      final middle = paintedFill(tester, part);

      expect(middle, isNotNull);
      expect(middle, isNot(hoverFill(tester)));

      await tester.pump(fast ~/ 2);

      expect(paintedFill(tester, part), hoverFill(tester));
    });
  }

  testWidgets('reduced motion: $subject fill still eases to its hover color '
      'over the theme fast duration under disableAnimations', (tester) async {
    await tester.pumpWidget(host(disableAnimations: true));
    await hoverOver(tester, part);

    await expectEasedFill(tester, part, hoverFill(tester));
  });

  testWidgets('reduced motion: $subject fill still eases to its hover color '
      'over the theme fast duration under the platform reduce motion '
      'feature', (tester) async {
    tester.binding.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(reduceMotion: true);
    addTearDown(
      tester.binding.platformDispatcher.clearAccessibilityFeaturesTestValue,
    );
    await tester.pumpWidget(host());
    await hoverOver(tester, part);

    await expectEasedFill(tester, part, hoverFill(tester));
  });

  if (pressFill == null) return;

  for (final fast in [
    const Duration(milliseconds: 77),
    const Duration(milliseconds: 200),
  ]) {
    testWidgets('$subject fill eases to its press color over the theme fast '
        'duration of ${fast.inMilliseconds} ms', (tester) async {
      await tester.pumpWidget(host(themeData: motionTheme(fast: fast)));
      final gesture = await pressPart(tester, part);

      expect(paintedFill(tester, part), isNot(pressFill(tester)));

      await tester.pump(fast ~/ 2);
      final middle = paintedFill(tester, part);

      expect(middle, isNotNull);
      expect(middle, isNot(pressFill(tester)));

      await tester.pump(fast ~/ 2);

      expect(paintedFill(tester, part), pressFill(tester));
      await gesture.up();
    });
  }

  testWidgets('reduced motion: $subject fill still eases to its press color '
      'over the theme fast duration under disableAnimations', (tester) async {
    await tester.pumpWidget(host(disableAnimations: true));
    final gesture = await pressPart(tester, part);

    await expectEasedFill(tester, part, pressFill(tester));
    await gesture.up();
  });
}

/// Checks the fill of [part], one frame into a change toward [target], is not
/// yet [target], is between the two colors at half of the theme `fast`
/// duration, and is [target] at the full duration.
Future<void> expectEasedFill(
  WidgetTester tester,
  Finder part,
  Color target,
) async {
  final fast = StratumTheme.of(tester.element(part)).animation.fast.duration!;

  expect(paintedFill(tester, part), isNot(target));

  await tester.pump(fast ~/ 2);
  final middle = paintedFill(tester, part);

  expect(middle, isNotNull);
  expect(middle, isNot(target));

  await tester.pump(fast ~/ 2);

  expect(paintedFill(tester, part), target);
}

/// Holds a pointer down on the middle of [target] until its press shows.
///
/// A part inside a scroll view that can drag waits `kPressTimeout` for the
/// drag to claim the pointer before it reads as pressed, as a list item does;
/// a part outside one, or inside one that fits its content, presses at once.
/// Release the returned gesture with `up()`.
Future<TestGesture> pressPart(WidgetTester tester, Finder target) async {
  final dragCompetes = tester
      .stateList<ScrollableState>(
        find.ancestor(of: target, matching: find.byType(Scrollable)),
      )
      .any(
        (scrollable) => scrollable.position.physics.shouldAcceptUserOffset(
          scrollable.position,
        ),
      );
  final gesture = await tester.startGesture(tester.getCenter(target));
  if (dragCompetes) await tester.pump(kPressTimeout);
  await tester.pump();
  return gesture;
}

/// The number of nodes in the semantics tree, the root included.
int semanticsNodeCount(WidgetTester tester) {
  var count = 0;
  void visit(SemanticsNode node) {
    count++;
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  visit(
    tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!,
  );
  return count;
}

/// Registers the test that [part] keeps its label merging into a semantics
/// node above it, as a bare [Text] of [label] does.
void labelMergesIntoParentTest({
  required String subject,
  required Widget part,
  required String label,
}) {
  testWidgets('$subject lets an enclosing merge take its label', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(themedHost(MergeSemantics(child: Text(label))));
    final bare = semanticsNodeCount(tester);

    await tester.pumpWidget(themedHost(MergeSemantics(child: part)));

    expect(semanticsNodeCount(tester), bare);
    handle.dispose();
  });
}
