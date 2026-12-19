import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/slot.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../fakes/assertion_matchers.dart';
import '../fakes/fake_stratum_theme.dart';

int _semanticsNodeCount(WidgetTester tester) {
  var count = 0;
  void visit(SemanticsNode node) {
    count++;
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  final owner = tester.binding.renderViews.first.owner!.semanticsOwner!;
  visit(owner.rootSemanticsNode!);
  return count;
}

void _actAsReleaseBuild({required bool alwaysVisible}) {
  StratumSlot.isReleaseBuild = true;
  StratumSlot.alwaysVisible = alwaysVisible;
  addTearDown(() {
    StratumSlot.isReleaseBuild = false;
    StratumSlot.alwaysVisible = false;
  });
}

void main() {
  group('StratumSlot', () {
    testWidgets('with no name the label reads ❖ Slot', (tester) async {
      await tester.pumpWidget(themedHost(const StratumSlot()));

      expect(find.text('❖ Slot'), findsOneWidget);
    });

    test('the always-visible switch is off until the app turns it on', () {
      expect(StratumSlot.alwaysVisible, isFalse);
    });

    test('an empty name asserts in debug builds', () {
      var name = 'Avatar';
      name = '';
      expect(
        () => StratumSlot(name: name),
        throwsAssertionNaming('StratumSlot.name'),
      );
    });

    testWidgets('draws a 1 px 4-on 2-off dash inside its box, outer corner 6', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(const StratumSlot()));

      final options =
          tester.widget<DottedBorder>(find.byType(DottedBorder)).options
              as RoundedRectDottedBorderOptions;
      final halfStroke = options.strokeWidth / 2;

      expect(options.strokeWidth, 1);
      expect(options.dashPattern, [4, 2]);
      expect(options.borderPadding, EdgeInsets.all(halfStroke));
      expect(options.radius.x + halfStroke, 6);
    });

    testWidgets(
      'a set width and height fix the label box and center the label',
      (tester) async {
        await tester.pumpWidget(
          themedHost(
            const Center(
              child: StratumSlot(name: 'Avatar', width: 120, height: 48),
            ),
          ),
        );

        final border = tester.widget<DottedBorder>(find.byType(DottedBorder));
        final options = border.options as RoundedRectDottedBorderOptions;

        expect(
          tester.getSize(find.byType(DottedBorder)),
          Size(120 + options.padding.horizontal, 48 + options.padding.vertical),
        );
        expect(
          tester.getCenter(find.text('❖ Avatar')),
          tester.getCenter(find.byType(DottedBorder)),
        );
      },
    );

    testWidgets('draws its label at 14 px regular on a 24 px line with -0.6% '
        'spacing', (tester) async {
      await tester.pumpWidget(themedHost(const StratumSlot()));

      final style = tester.widget<Text>(find.text('❖ Slot')).style!;

      expect(style.fontSize, 14);
      expect(style.height, 24 / 14);
      expect(style.letterSpacing, closeTo(-0.084, 1e-9));
      expect(style.fontWeight, FontWeight.w400);
      expect(tester.getSize(find.text('❖ Slot')).height, closeTo(24, 1e-6));
    });

    testWidgets('the outline and the label keep the fixed purple in every '
        'theme', (tester) async {
      final themes = [
        defaultThemeSet.light,
        defaultThemeSet.dark!,
        defaultThemeSet.highContrastLight!,
        defaultThemeSet.highContrastDark!,
      ];

      for (final theme in themes) {
        await tester.pumpWidget(themedHost(const StratumSlot(), theme: theme));

        final text = tester.widget<Text>(find.text('❖ Slot'));
        final border = tester.widget<DottedBorder>(find.byType(DottedBorder));
        expect(text.style?.color, const Color(0xFF9747FF));
        expect(border.options.color, const Color(0xFF9747FF));
      }
    });

    testWidgets("with no size the area fills its parent's width", (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(const SizedBox(width: 200, child: StratumSlot())),
      );

      expect(tester.getSize(find.byType(DottedBorder)).width, 200);
    });

    for (final slot in const [
      StratumSlot(name: 'Avatar', width: 120, height: 48),
      StratumSlot(name: 'Avatar'),
    ]) {
      testWidgets(
        'in a release build keeps its debug size and paints and reads '
        'nothing (${slot.width == null ? 'unsized' : 'sized'})',
        (tester) async {
          final handle = tester.ensureSemantics();
          try {
            await tester.pumpWidget(themedHost(Center(child: slot)));
            final debugSize = tester.getSize(find.byType(StratumSlot));

            // The slot instances are const, so an identical widget would skip
            // `build`; unmount it before mounting it again under the flag.
            await tester.pumpWidget(const SizedBox());
            _actAsReleaseBuild(alwaysVisible: false);
            await tester.pumpWidget(themedHost(Center(child: slot)));

            expect(tester.getSize(find.byType(StratumSlot)), debugSize);
            expect(
              tester.renderObject(find.byType(StratumSlot)),
              paintsNothing,
            );
            expect(find.bySemanticsLabel(RegExp('Avatar')), findsNothing);

            final withSlot = _semanticsNodeCount(tester);
            await tester.pumpWidget(
              themedHost(const Center(child: SizedBox())),
            );
            expect(withSlot, _semanticsNodeCount(tester));
          } finally {
            handle.dispose();
          }
        },
      );
    }

    for (final slot in const [
      StratumSlot(name: 'Avatar', width: 120, height: 48),
      StratumSlot(name: 'Avatar'),
    ]) {
      testWidgets(
        'with the always-visible switch on, a release build draws it as a '
        'debug build does (${slot.width == null ? 'unsized' : 'sized'})',
        (tester) async {
          final handle = tester.ensureSemantics();
          try {
            await tester.pumpWidget(themedHost(Center(child: slot)));
            final debugSize = tester.getSize(find.byType(StratumSlot));

            await tester.pumpWidget(const SizedBox());
            _actAsReleaseBuild(alwaysVisible: true);
            await tester.pumpWidget(themedHost(Center(child: slot)));

            expect(tester.getSize(find.byType(StratumSlot)), debugSize);
            expect(find.text('❖ Avatar'), findsOneWidget);
            expect(
              tester.renderObject(find.byType(StratumSlot)),
              isNot(paintsNothing),
            );
            expect(find.bySemanticsLabel(RegExp('Avatar')), findsOneWidget);
          } finally {
            handle.dispose();
          }
        },
      );
    }

    testWidgets('in a release build its label does not leak into a parent '
        'that merges semantics', (tester) async {
      final handle = tester.ensureSemantics();
      try {
        _actAsReleaseBuild(alwaysVisible: false);
        await tester.pumpWidget(
          themedHost(
            const MergeSemantics(
              child: Column(
                children: [
                  Text('Profile'),
                  StratumSlot(name: 'Avatar'),
                ],
              ),
            ),
          ),
        );

        expect(find.bySemanticsLabel(RegExp('Avatar')), findsNothing);
        expect(find.bySemanticsLabel(RegExp('Profile')), findsOneWidget);
      } finally {
        handle.dispose();
      }
    });

    for (final alwaysVisible in const [false, true]) {
      testWidgets(
        alwaysVisible
            ? 'with the always-visible switch on, a release build lets its '
                  'label be selected under a SelectionArea'
            : 'in a release build its label is not selectable under a '
                  'SelectionArea',
        (tester) async {
          String? selected;
          _actAsReleaseBuild(alwaysVisible: alwaysVisible);
          await tester.pumpWidget(
            themedHost(
              Localizations(
                locale: const Locale('en'),
                delegates: const [
                  DefaultWidgetsLocalizations.delegate,
                  DefaultMaterialLocalizations.delegate,
                ],
                child: Overlay(
                  initialEntries: [
                    OverlayEntry(
                      builder: (_) => SelectionArea(
                        onSelectionChanged: (content) =>
                            selected = content?.plainText,
                        child: const Column(
                          children: [
                            Text('Profile'),
                            StratumSlot(name: 'Avatar'),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );

          tester
              .state<SelectableRegionState>(find.byType(SelectableRegion))
              .selectAll();
          await tester.pump();

          expect(selected, contains('Profile'));
          if (alwaysVisible) {
            expect(selected, contains('Avatar'));
          } else {
            expect(selected, isNot(contains('Avatar')));
          }
        },
      );
    }

    testWidgets('in a release build a tap on its area reaches the widget '
        'beneath it', (tester) async {
      var taps = 0;
      _actAsReleaseBuild(alwaysVisible: false);
      await tester.pumpWidget(
        themedHost(
          Stack(
            alignment: Alignment.center,
            children: [
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => taps++,
                child: const SizedBox.expand(),
              ),
              const StratumSlot(name: 'Avatar', width: 120, height: 48),
            ],
          ),
        ),
      );

      await tester.tapAt(tester.getCenter(find.byType(StratumSlot)));

      expect(taps, 1);
    });

    testWidgets('with the always-visible switch on, a release build takes '
        'taps on its area as a debug build does', (tester) async {
      var taps = 0;
      Widget host() => themedHost(
        Stack(
          alignment: Alignment.center,
          children: [
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => taps++,
              child: const SizedBox.expand(),
            ),
            const StratumSlot(name: 'Avatar', width: 120, height: 48),
          ],
        ),
      );

      Future<(int, int)> tapCenterAndCorner() async {
        final center = tester.getCenter(find.byType(StratumSlot));
        final corner =
            tester.getTopLeft(find.byType(StratumSlot)) + const Offset(2, 2);
        await tester.tapAt(center);
        final afterCenter = taps;
        await tester.tapAt(corner);
        return (afterCenter, taps);
      }

      await tester.pumpWidget(host());
      final (debugTapsAfterCenter, debugTapsAfterCorner) =
          await tapCenterAndCorner();

      await tester.pumpWidget(const SizedBox());
      _actAsReleaseBuild(alwaysVisible: true);
      await tester.pumpWidget(host());
      taps = 0;
      final (releaseTapsAfterCenter, releaseTapsAfterCorner) =
          await tapCenterAndCorner();

      expect(releaseTapsAfterCenter, debugTapsAfterCenter);
      expect(releaseTapsAfterCorner, debugTapsAfterCorner);
    });
  });
}
