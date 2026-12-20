import 'dart:ui' as ui;

import 'package:cross_file_io/cross_file_io.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/file_drop/file_drop_adapter.dart';
import 'package:flutter_stratum_ui/src/components/common/file_drop/file_drop_dim.dart';
import 'package:flutter_stratum_ui/src/components/common/file_drop/file_drop_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/file_drop/file_drop_target.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/list_view_layout.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

import '../fakes/fake_stratum_theme.dart';
import 'fake_file_drop_adapter.dart';

void main() {
  late FakeFileDropAdapter adapter;

  setUp(() {
    CrossFileIO.registerWith();
    adapter = FakeFileDropAdapter();
  });

  // The scope's own wrapper mounts first, then each target in tree order.
  const secondary = 2;

  // On the default 800 x 600 view the column centers each 100 x 50 target.
  const primaryCenter = Offset(400, 25);
  const secondaryCenter = Offset(400, 75);
  const disabledCenter = Offset(400, 125);
  const pageCenter = Offset(100, 400);

  FileDropTarget target({
    bool primary = false,
    bool disabled = false,
    BorderRadius borderRadius = BorderRadius.zero,
  }) => FileDropTarget(
    primary: primary,
    disabled: disabled,
    borderRadius: borderRadius,
    onFilesDropped: (_) {},
    builder: (context, dragged) => const SizedBox(width: 100, height: 50),
  );

  Widget host(Widget child, {bool highContrast = false}) =>
      StratumThemeApplication(
        themes: defaultThemeSet,
        themeMode: ThemeMode.light,
        highContrast: highContrast
            ? StratumHighContrastMode.on
            : StratumHighContrastMode.system,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: FileDropAdapterScope(
            adapter: adapter,
            child: FileDropScope(child: child),
          ),
        ),
      );

  Widget page({bool withSecondary = true, bool highContrast = false}) => host(
    highContrast: highContrast,
    Column(
      children: [
        target(primary: true),
        if (withSecondary) target(),
        target(disabled: true),
      ],
    ),
  );

  Finder dimPaint() => find.descendant(
    of: find.byType(FileDropDim),
    matching: find.byType(CustomPaint),
  );

  Duration fastOf(WidgetTester tester) =>
      tester.element(find.byType(FileDropScope)).theme.animation.fast.duration!;

  // A drag opens, then the dim fades in over the fast duration.
  Future<void> open(WidgetTester tester, int target) async {
    adapter.enter(target);
    await tester.pump();
    await tester.pump(fastOf(tester));
  }

  Color scrimColor(WidgetTester tester) {
    final theme = tester.element(find.byType(FileDropScope)).theme;
    final base = theme.color.background.defaults.normalInverse;
    return base.withValues(alpha: base.a * theme.data.opacity.scrim);
  }

  FileDropDimPainter painterOf(WidgetTester tester) =>
      tester.widget<CustomPaint>(dimPaint()).painter! as FileDropDimPainter;

  Path dimPath(WidgetTester tester) =>
      painterOf(tester).dimPath(tester.getSize(find.byType(FileDropDim)));

  testWidgets('a drag over the page dims it around each enabled target and '
      'leaves a disabled target dimmed', (tester) async {
    await tester.pumpWidget(page());
    expect(dimPaint(), findsNothing);

    await open(tester, adapter.scopeTarget);

    expect(find.byType(FileDropDim), paints..path());
    final path = dimPath(tester);
    expect(path.contains(primaryCenter), isFalse);
    expect(path.contains(secondaryCenter), isFalse);
    expect(path.contains(disabledCenter), isTrue);
    expect(path.contains(pageCenter), isTrue);
  });

  testWidgets('a secondary unmounted mid-drag drops its cutout without an '
      'exception', (tester) async {
    await tester.pumpWidget(page());
    await open(tester, adapter.scopeTarget);
    expect(dimPath(tester).contains(secondaryCenter), isFalse);

    await tester.pumpWidget(page(withSecondary: false));

    expect(tester.takeException(), isNull);
    expect(dimPath(tester).contains(secondaryCenter), isTrue);
    expect(dimPath(tester).contains(primaryCenter), isFalse);
  });

  testWidgets('a drag over a secondary keeps every enabled target cut out', (
    tester,
  ) async {
    await tester.pumpWidget(page());

    await open(tester, secondary);

    final path = dimPath(tester);
    expect(path.contains(primaryCenter), isFalse);
    expect(path.contains(secondaryCenter), isFalse);
  });

  testWidgets('the dim fill alpha equals the theme scrim opacity, in the '
      'default theme and in high contrast', (tester) async {
    final opacities = <double>[];
    for (final highContrast in [false, true]) {
      await tester.pumpWidget(page(highContrast: highContrast));
      await open(tester, adapter.scopeTarget);

      final color = scrimColor(tester);
      expect(find.byType(FileDropDim), paints..path(color: color));
      opacities.add(color.a);
      adapter.leave(adapter.scopeTarget);
      await tester.pump();
      await tester.pump();
    }
    expect(opacities.first, isNot(opacities.last));
  });

  testWidgets('a target with a corner radius leaves its corners dimmed', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        Align(
          alignment: Alignment.topLeft,
          child: target(primary: true, borderRadius: BorderRadius.circular(20)),
        ),
      ),
    );
    await open(tester, adapter.scopeTarget);

    final path = dimPath(tester);
    expect(path.contains(const Offset(50, 25)), isFalse);
    expect(path.contains(const Offset(1, 1)), isTrue);
  });

  testWidgets('scrolling the page mid-drag moves the cutout with the target', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        ListViewLayout.builder(
          itemCount: 3,
          itemBuilder: (context, index) => switch (index) {
            1 => target(primary: true),
            0 => const SizedBox(height: 300),
            _ => const SizedBox(height: 600),
          },
        ),
      ),
    );
    await open(tester, adapter.scopeTarget);
    final before = tester.getCenter(find.byType(FileDropTarget));

    await tester.drag(find.byType(ListViewLayout), const Offset(0, -100));
    // The dim reads the targets as the frame starts, so it follows a scroll
    // one frame after the layout moves them.
    await tester.pump();
    await tester.pump();
    final after = tester.getCenter(find.byType(FileDropTarget));

    expect(after, isNot(before));
    expect(
      find.byType(FileDropDim),
      paints..path(includes: [before], excludes: [after]),
    );
    final image = await tester.runAsync(
      () => (tester.renderObject(
        find.byType(FileDropDim),
      ) as RenderRepaintBoundary).toImage(),
    );
    final bytes = await tester.runAsync(
      () => image!.toByteData(format: ui.ImageByteFormat.rawRgba),
    );
    int alphaAt(Offset point) => bytes!.getUint8(
      ((point.dy.toInt() * image!.width) + point.dx.toInt()) * 4 + 3,
    );
    expect(alphaAt(after), 0);
    expect(alphaAt(before), greaterThan(0));
  });

  int paintCount(WidgetTester tester) {
    final boundary =
        tester.renderObject(find.byType(FileDropDim)) as RenderRepaintBoundary;
    return boundary.debugSymmetricPaintCount +
        boundary.debugAsymmetricPaintCount;
  }

  testWidgets('a drag that hovers still repaints the dim no more', (
    tester,
  ) async {
    await tester.pumpWidget(page());
    await open(tester, adapter.scopeTarget);
    // The fade ends on the tick after its duration.
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump(const Duration(milliseconds: 16));
    final before = paintCount(tester);

    for (var frame = 0; frame < 5; frame++) {
      await tester.pump(const Duration(milliseconds: 16));
    }

    expect(paintCount(tester), before);
  });

  testWidgets('the dim stops asking for frames once the drag ends and the '
      'fade finishes', (tester) async {
    await tester.pumpWidget(page());
    await open(tester, adapter.scopeTarget);

    adapter.leave(adapter.scopeTarget);
    await tester.pump();
    await tester.pump();
    await tester.pump(fastOf(tester));
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump();

    expect(dimPaint(), findsNothing);
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('with no theme above, a drag starts no frame ticker', (
    tester,
  ) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: FileDropAdapterScope(
          adapter: adapter,
          child: FileDropScope(child: target(primary: true)),
        ),
      ),
    );

    adapter.enter(adapter.scopeTarget);
    await tester.pump();
    await tester.pump();

    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('the dim passes a tap through to the page under it', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      host(
        Align(
          alignment: Alignment.bottomCenter,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => taps++,
            child: const SizedBox(width: 100, height: 100),
          ),
        ),
      ),
    );
    await open(tester, adapter.scopeTarget);

    await tester.tapAt(const Offset(400, 550));

    expect(taps, 1);
  });

  group('motion', () {
    double fullAlpha(WidgetTester tester) => scrimColor(tester).a;

    testWidgets('the dim fades in over the fast duration', (tester) async {
      await tester.pumpWidget(page());

      adapter.enter(adapter.scopeTarget);
      await tester.pump();
      expect(painterOf(tester).fillAlpha, lessThan(fullAlpha(tester)));

      await tester.pump(fastOf(tester));
      expect(painterOf(tester).fillAlpha, closeTo(fullAlpha(tester), 1e-6));
    });

    testWidgets('the dim reaches the eased alpha half way through the fast '
        'duration', (tester) async {
      await tester.pumpWidget(page());

      adapter.enter(adapter.scopeTarget);
      await tester.pump();
      await tester.pump(fastOf(tester) ~/ 2);

      expect(
        painterOf(tester).fillAlpha,
        closeTo(fullAlpha(tester) * Curves.easeInOutSine.transform(0.5), 1e-6),
      );
    });

    testWidgets('the dim fades out when the drag ends', (tester) async {
      await tester.pumpWidget(page());
      await open(tester, adapter.scopeTarget);

      adapter.leave(adapter.scopeTarget);
      await tester.pump();
      await tester.pump();
      await tester.pump(fastOf(tester) ~/ 2);
      expect(
        painterOf(tester).fillAlpha,
        closeTo(fullAlpha(tester) * Curves.easeInOutSine.transform(0.5), 1e-6),
      );

      await tester.pump(fastOf(tester) ~/ 2);
      expect(painterOf(tester).fillAlpha, 0);

      await tester.pump(const Duration(milliseconds: 1));
      expect(dimPaint(), findsNothing);
    });

    testWidgets('the dim switches at once when the app disables animations', (
      tester,
    ) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: page(),
        ),
      );

      adapter.enter(adapter.scopeTarget);
      await tester.pump();
      expect(painterOf(tester).fillAlpha, closeTo(fullAlpha(tester), 1e-6));

      adapter.leave(adapter.scopeTarget);
      await tester.pump();
      await tester.pump();
      expect(dimPaint(), findsNothing);
    });

    testWidgets('the dim switches at once when the platform asks for reduced '
        'motion', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(reduceMotion: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await tester.pumpWidget(page());

      adapter.enter(adapter.scopeTarget);
      await tester.pump();

      expect(painterOf(tester).fillAlpha, closeTo(fullAlpha(tester), 1e-6));
    });
  });
}
