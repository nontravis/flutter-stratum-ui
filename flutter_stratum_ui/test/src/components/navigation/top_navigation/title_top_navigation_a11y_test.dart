import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/breadcrumb/stratum_breadcrumb_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/close_drawer_button/stratum_drawer_edge.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/control/back_button/back_button.dart';
import 'package:flutter_stratum_ui/src/components/control/back_forward_button/back_forward_button.dart';
import 'package:flutter_stratum_ui/src/components/control/close_button/close_button.dart';
import 'package:flutter_stratum_ui/src/components/control/close_drawer_button/close_drawer_button.dart';
import 'package:flutter_stratum_ui/src/components/control/filter_button/filter_button.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/control/sort_button/sort_button.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge.dart';
import 'package:flutter_stratum_ui/src/components/navigation/breadcrumb/breadcrumb.dart';
import 'package:flutter_stratum_ui/src/components/navigation/breadcrumb/breadcrumb_fit.dart';
import 'package:flutter_stratum_ui/src/components/navigation/breadcrumb/breadcrumb_trailing_separator.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/title_top_navigation.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_actions.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_options.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_bars.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../../themes/system/system_style_fakes.dart';
import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';
import 'top_navigation_harness.dart';

const _desktopView = Size(1400, 800);

const _backSide = 40.0;

/// The nested controls on their own, with the labels the bar gives them.
Widget _backButton() =>
    const StratumBackButton(semanticLabel: 'Back', onPressed: noop);

Widget _closeDrawerButton() => const StratumCloseDrawerButton(
  semanticLabel: 'Back',
  edge: StratumDrawerEdge.end,
  onPressed: noop,
);

Widget _backForwardButton() => const StratumBackForwardButton(
  previousSemanticLabel: 'Back',
  nextSemanticLabel: 'Next',
  onPreviousPressed: noop,
  onNextPressed: noop,
);

Size _viewOf(_Look look) =>
    look.window == WindowSize.mobile ? phoneView : _desktopView;

Finder _back(_Look look) =>
    find.descendant(of: barFinder, matching: find.byType(look.back));

SemanticsNode _named(WidgetTester tester, String label) =>
    nodesUnder(tester.getSemantics(barFinder))
        .singleWhere((node) => node.label == label);

/// A desktop title bar at the normal position with a long title and
/// [sectionCount] sections; each linked section reports its index to
/// [onPressed].
StratumTitleTopNavigation _crumbBar({
  String title = longPageTitle,
  Widget? icon,
  StratumBadge? badge,
  Widget? infoButton,
  void Function(int index)? onPressed,
}) => StratumTitleTopNavigation(
  windowSize: WindowSize.desktop,
  fullWidth: true,
  title: title,
  icon: icon,
  badge: badge,
  infoButton: infoButton,
  breadcrumbs: StratumBreadcrumb(
    items: [
      for (var index = 0; index < sectionCount; index++)
        StratumBreadcrumbItem(
          label: 'Section number $index',
          onPressed: () => onPressed?.call(index),
        ),
    ],
  ),
);

RenderParagraph _titleParagraph(WidgetTester tester) =>
    tester.renderObject<RenderParagraph>(
      find.descendant(of: barFinder, matching: find.text(longPageTitle)),
    );

/// A title bar look that draws a Back control, with the control it draws.
class _Look {
  const new({
    required this.name,
    required this.window,
    required this.position,
    required this.back,
    required this.nested,
    this.drawsCenter = false,
  });

  final String name;
  final WindowSize window;
  final StratumTopNavigationPosition position;
  final Type back;
  final Widget Function() nested;

  /// Whether the look draws the center slot.
  final bool drawsCenter;
}

const List<_Look> _looks = [
  _Look(
    name: 'mobile title',
    window: WindowSize.mobile,
    position: StratumTopNavigationPosition.normal,
    back: StratumBackButton,
    nested: _backButton,
  ),
  _Look(
    name: 'right side',
    window: WindowSize.desktop,
    position: StratumTopNavigationPosition.rightSide,
    back: StratumCloseDrawerButton,
    nested: _closeDrawerButton,
  ),
  _Look(
    name: 'desktop title',
    window: WindowSize.desktop,
    position: StratumTopNavigationPosition.normal,
    back: StratumBackForwardButton,
    nested: _backForwardButton,
    drawsCenter: true,
  ),
];

StratumTitleTopNavigation _bar({
  required _Look look,
  String? title = pageTitle,
  String? backLabel,
  String? forwardLabel,
  VoidCallback? onBack = noop,
  VoidCallback? onForward = noop,
  Widget? center,
  Widget? right,
}) => StratumTitleTopNavigation(
  windowSize: look.window,
  position: look.position,
  fullWidth: true,
  title: title,
  backLabel: backLabel,
  forwardLabel: forwardLabel,
  onBack: onBack,
  onForward: look.back == StratumBackForwardButton ? onForward : null,
  center: center,
  actions: right == null ? null : StratumTopNavigationActions(right: right),
);

/// The color of the box the bar paints.
Color _paintedFill(WidgetTester tester) => tester
    .widgetList<DecoratedBox>(
      find.descendant(of: barFinder, matching: find.byType(DecoratedBox)),
    )
    .map((box) => box.decoration)
    .whereType<StyleDecoration>()
    .map((decoration) => decoration.color)
    .whereType<Color>()
    .first;

void main() {
  group('StratumTitleTopNavigation back control', () {
    testWidgets('null onBack renders no back widget', (tester) async {
      for (final look in _looks) {
        await pumpHost(
          tester,
          localizedHost(_bar(look: look, onBack: null, onForward: null)),
          view: _viewOf(look),
        );
        expect(_back(look), findsNothing, reason: look.name);
      }
    });

    testWidgets('rightSide renders StratumCloseDrawerButton', (tester) async {
      final look = _looks.singleWhere((look) => look.name == 'right side');
      await pumpHost(
        tester,
        localizedHost(_bar(look: look)),
        view: _viewOf(look),
      );
      final button = tester.widget<StratumCloseDrawerButton>(_back(look));
      expect(button.edge, StratumDrawerEdge.end);
      expect(find.byType(StratumBackButton), findsNothing);
      expect(find.byType(StratumBackForwardButton), findsNothing);
    });

    testWidgets('a mobile or normal look renders StratumBackButton alone', (
      tester,
    ) async {
      for (final look in _looks.where(
        (look) => look.back == StratumBackButton,
      )) {
        await pumpHost(
          tester,
          localizedHost(_bar(look: look)),
          view: _viewOf(look),
        );
        expect(_back(look), findsOneWidget, reason: look.name);
        expect(find.byType(StratumBackForwardButton), findsNothing);
        expect(find.byType(StratumCloseDrawerButton), findsNothing);
      }
    });

    testWidgets(
      'desktop title renders StratumBackForwardButton with next disabled when '
      'onForward is null',
      (tester) async {
        final look = _looks.singleWhere((look) => look.name == 'desktop title');
        await pumpHost(
          tester,
          localizedHost(_bar(look: look, onForward: null)),
          view: _viewOf(look),
        );
        final pair = tester.widget<StratumBackForwardButton>(_back(look));
        expect(pair.onPreviousPressed, isNotNull);
        expect(pair.onNextPressed, isNull);
      },
    );

    testWidgets('onBack and onForward reach the back and next parts', (
      tester,
    ) async {
      final look = _looks.singleWhere((look) => look.name == 'desktop title');
      var back = 0;
      var forward = 0;
      await pumpHost(
        tester,
        localizedHost(
          _bar(look: look, onBack: () => back++, onForward: () => forward++),
        ),
        view: _viewOf(look),
      );
      final pair = tester.widget<StratumBackForwardButton>(_back(look));
      pair.onPreviousPressed!();
      pair.onNextPressed!();
      expect((back, forward), (1, 1));
    });
  });

  group('StratumTitleTopNavigation accessibility gate', () {
    for (final look in _looks) {
      testWidgets(
        'screen reader: the ${look.name} bar reads as one container node '
        'holding the title as a header',
        (tester) async {
          final handle = tester.ensureSemantics();
          await pumpHost(
            tester,
            localizedHost(
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _bar(look: look),
                  const Text('After the bar'),
                ],
              ),
            ),
            view: _viewOf(look),
          );
          final title = _named(tester, pageTitle);
          final barSize = tester.getSize(barFinder);
          var bar = title.parent!;
          while (bar.rect.size != barSize && bar.parent != null) {
            bar = bar.parent!;
          }
          expect(title.getSemanticsData().flagsCollection.isHeader, isTrue);
          expect(bar.rect.size, barSize);
          expect(nodesUnder(bar), contains(same(_named(tester, 'Back'))));
          expect(bar.label, isEmpty);
          expect(bar.getSemanticsData().flagsCollection.isHeader, isFalse);
          expect(bar.getSemanticsData().flagsCollection.isButton, isFalse);
          expect(
            nodesUnder(bar).where((node) => node.label == 'After the bar'),
            isEmpty,
          );
          handle.dispose();
        },
      );
    }

    testWidgets(
      'screen reader: an empty title builds the same tree as no title',
      (tester) async {
        final handle = tester.ensureSemantics();
        final look = _looks.first;
        List<String> labels() => [
          for (final node in nodesUnder(tester.getSemantics(barFinder)))
            '${node.label}|${node.getSemanticsData().flagsCollection.isHeader}',
        ];

        await pumpHost(tester, localizedHost(_bar(look: look, title: null)));
        final none = labels();
        await pumpHost(tester, localizedHost(_bar(look: look, title: '')));

        expect(labels(), none);
        expect(
          find.descendant(of: barFinder, matching: find.byType(Text)),
          findsNothing,
        );
        handle.dispose();
      },
    );

    testWidgets(
      'contrast and labels: a bar with back, title, and actions passes text '
      'contrast and names every tap target',
      (tester) async {
        final handle = tester.ensureSemantics();
        await pumpHost(
          tester,
          localizedHost(
            const StratumTitleTopNavigation(
              windowSize: WindowSize.mobile,
              fullWidth: true,
              title: pageTitle,
              onBack: noop,
              actions: StratumTopNavigationActions(
                sortButton: StratumSortButton(
                  semanticLabel: 'Sort',
                  onPressed: noop,
                ),
                filterButton: StratumFilterButton(
                  semanticLabel: 'Filter',
                  onPressed: noop,
                ),
                closeButton: StratumCloseButton(
                  semanticLabel: 'Close',
                  onPressed: noop,
                ),
              ),
            ),
          ),
        );
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
      },
    );

    for (final look in _looks) {
      for (final (locale, back, next) in const [
        (Locale('en'), 'Back', 'Next'),
        (Locale('th'), 'ย้อนกลับ', 'ถัดไป'),
      ]) {
        testWidgets(
          'screen reader: the ${look.name} back control is named by the '
          '${locale.languageCode} built-in Back label',
          (tester) async {
            final handle = tester.ensureSemantics();
            await pumpHost(
              tester,
              localizedHost(_bar(look: look), locale: locale),
              view: _viewOf(look),
            );
            expect(isButtonNode(_named(tester, back)), isTrue);
            if (look.back == StratumBackForwardButton) {
              expect(isButtonNode(_named(tester, next)), isTrue);
            }
            handle.dispose();
          },
        );
      }

      testWidgets(
        'screen reader: backLabel names the ${look.name} back control in '
        'place of the built-in label',
        (tester) async {
          final handle = tester.ensureSemantics();
          await pumpHost(
            tester,
            localizedHost(_bar(look: look, backLabel: 'Previous page')),
            view: _viewOf(look),
          );
          expect(isButtonNode(_named(tester, 'Previous page')), isTrue);
          expect(
            nodesUnder(tester.getSemantics(barFinder))
                .where((node) => node.label == 'Back'),
            isEmpty,
          );
          handle.dispose();
        },
      );
    }

    testWidgets(
      'screen reader: forwardLabel names the next half of the pair in place '
      'of the built-in label',
      (tester) async {
        final handle = tester.ensureSemantics();
        final look = _looks.singleWhere((look) => look.name == 'desktop title');
        await pumpHost(
          tester,
          localizedHost(_bar(look: look, forwardLabel: 'Next page')),
          view: _viewOf(look),
        );
        expect(isButtonNode(_named(tester, 'Next page')), isTrue);
        handle.dispose();
      },
    );

    testWidgets(
      'keyboard and focus: Tab reaches the back control, then the slot '
      'controls, then the trailing parts, with no focus node of the bar',
      (tester) async {
        for (final look in _looks) {
          final hasCenter = look.drawsCenter;
          final names = [if (hasCenter) 'center', 'right'];
          final nodes = [for (final name in names) FocusNode(debugLabel: name)];
          addTearDown(() {
            for (final node in nodes) {
              node.dispose();
            }
          });
          await tester.pumpWidget(const SizedBox.shrink());
          await pumpHost(
            tester,
            keyboardHost(
              _bar(
                look: look,
                center: hasCenter ? focusStop(nodes.first) : null,
                right: focusStop(nodes.last),
              ),
            ),
            view: _viewOf(look),
          );
          final backStops = look.back == StratumBackForwardButton ? 2 : 1;
          final order = await tabLabels(tester, backStops + names.length);
          expect(
            order.take(backStops),
            everyElement(isNot(anyOf('center', 'right'))),
            reason: look.name,
          );
          expect(order.skip(backStops), names, reason: look.name);
        }
      },
    );

    for (final direction in TextDirection.values) {
      testWidgets(
        'right to left: with ${direction.name} text the back control sits at '
        'the start edge and its arrow '
        '${direction == TextDirection.rtl ? 'mirrors' : 'keeps its direction'}',
        (tester) async {
          final look = _looks.first;
          await pumpHost(
            tester,
            localizedHost(_bar(look: look), textDirection: direction),
          );
          final isLtr = direction == TextDirection.ltr;
          final back = tester.getRect(_back(look));
          expect(
            isLtr ? back.left : phoneView.width - back.right,
            lessThan(phoneView.width / 4),
          );
          final mirrored = find
              .descendant(
                of: _back(look),
                matching: find.byWidgetPredicate(
                  (widget) =>
                      widget is Transform && widget.transform.storage[0] == -1,
                ),
              )
              .evaluate()
              .isNotEmpty;
          expect(mirrored, !isLtr);
        },
      );
    }

    testWidgets('right to left: Tab still runs from the start to the end', (
      tester,
    ) async {
      final nodes = [
        for (final name in ['center', 'right']) FocusNode(debugLabel: name),
      ];
      addTearDown(() {
        for (final node in nodes) {
          node.dispose();
        }
      });
      await pumpHost(
        tester,
        keyboardHost(
          _bar(
            look: _looks.last,
            center: focusStop(nodes[0]),
            right: focusStop(nodes[1]),
          ),
          textDirection: TextDirection.rtl,
        ),
        view: _desktopView,
      );
      expect((await tabLabels(tester, 4)).skip(2), ['center', 'right']);
    });

    testWidgets(
      'target size: the back control draws its own box on every platform, '
      'never larger than its nested button, and its hit area meets the '
      'guideline',
      (tester) async {
        final handle = tester.ensureSemantics();
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        for (final platform in [
          TargetPlatform.android,
          TargetPlatform.iOS,
          TargetPlatform.macOS,
          TargetPlatform.windows,
        ]) {
          debugDefaultTargetPlatformOverride = platform;
          for (final look in _looks) {
            final reason = '${look.name} $platform';
            await pumpHost(
              tester,
              localizedHost(_bar(look: look)),
              view: _viewOf(look),
            );
            final size = tester.getSize(_back(look));
            expect(size.height, _backSide, reason: reason);
            expect(size.width, greaterThanOrEqualTo(_backSide), reason: reason);
            await pumpHost(
              tester,
              localizedHost(look.nested()),
              view: _viewOf(look),
            );
            final nested = tester.getSize(find.byType(look.back));
            expect(
              nested.height,
              greaterThanOrEqualTo(size.height),
              reason: reason,
            );
            expect(
              nested.width,
              greaterThanOrEqualTo(size.width),
              reason: reason,
            );
            await pumpHost(
              tester,
              localizedHost(_bar(look: look)),
              view: _viewOf(look),
            );
            try {
              await expectLater(tester, meetsGuideline(guidelineOf(platform)));
            } on TestFailure catch (failure) {
              fail('$reason: ${failure.message}');
            }
          }
        }
        handle.dispose();
      },
    );

    testWidgets(
      'target size: the minimize button and the trailing actions meet the '
      'platform size inside the bar',
      (tester) async {
        final handle = tester.ensureSemantics();
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        final bars = <String, (StratumTitleTopNavigation, Size)>{
          for (final fullWidth in [true, false])
            for (final width in [800.0, 1600.0])
              'desktop title fullWidth $fullWidth at $width': (
                StratumTitleTopNavigation(
                  windowSize: WindowSize.desktop,
                  fullWidth: fullWidth,
                  title: pageTitle,
                  onBack: noop,
                  minimizeButton: barMinimizeButton,
                ),
                Size(width, 800),
              ),
          'mobile title actions': (
            const StratumTitleTopNavigation(
              windowSize: WindowSize.mobile,
              fullWidth: true,
              title: pageTitle,
              onBack: noop,
              actions: StratumTopNavigationActions(
                sortButton: StratumSortButton(
                  semanticLabel: 'Sort',
                  onPressed: noop,
                ),
                filterButton: StratumFilterButton(
                  semanticLabel: 'Filter',
                  onPressed: noop,
                ),
                closeButton: StratumCloseButton(
                  semanticLabel: 'Close',
                  onPressed: noop,
                ),
                moreButton: StratumIconButton(
                  icon: Icons.more_horiz,
                  semanticLabel: 'More',
                  onPressed: noop,
                ),
              ),
            ),
            phoneView,
          ),
        };
        for (final platform in [
          TargetPlatform.android,
          TargetPlatform.iOS,
          TargetPlatform.macOS,
          TargetPlatform.windows,
        ]) {
          debugDefaultTargetPlatformOverride = platform;
          for (final MapEntry(key: name, value: (bar, view)) in bars.entries) {
            await pumpHost(tester, localizedHost(bar), view: view);
            try {
              await expectLater(tester, meetsGuideline(guidelineOf(platform)));
            } on TestFailure catch (failure) {
              fail('$name $platform: ${failure.message}');
            }
          }
        }
        handle.dispose();
      },
    );

    testWidgets(
      'mouse cursor: the nested back surface shows the adaptive clickable '
      'cursor and the title shows none',
      (tester) async {
        final look = _looks.first;
        final tapSurface = await plainInkWellCursor(tester, themedHost);
        await pumpHost(
          tester,
          localizedHost(withCursorSentinel(_bar(look: look))),
        );
        expect(
          await cursorAt(
            tester,
            tester.getCenter(
              find
                  .descendant(
                    of: _back(look),
                    matching: find.byType(StratumInkWell),
                  )
                  .first,
            ),
          ),
          tapSurface,
        );
        expect(
          await cursorAt(tester, tester.getCenter(find.text(pageTitle))),
          sentinelCursor,
        );
      },
    );

    testWidgets('title is one line that ends in an ellipsis', (tester) async {
      final look = _looks.first;
      await pumpHost(
        tester,
        localizedHost(_bar(look: look, title: 'A very long page title ' * 12)),
      );
      final text = tester.widget<Text>(find.byType(Text));
      expect(text.maxLines, 1);
      expect(text.overflow, TextOverflow.ellipsis);
      expect(tester.takeException(), isNull);
    });
  });

  group('StratumTitleTopNavigation title and breadcrumbs gate', () {
    testWidgets(
      'text scale: at 200 percent the breadcrumbs reach their least width '
      'before the title cuts, and the title stays one line',
      (tester) async {
        await pumpHost(
          tester,
          scaledBy(localizedHost(_crumbBar()), 2),
          view: const Size(1600, 800),
        );

        final split = titleSplit(tester);
        final trail = split.firstChild!;
        expect(tester.takeException(), isNull);
        expect(
          trail.size.width,
          closeTo(trail.getMinIntrinsicWidth(double.infinity), 0.01),
        );
        expect(_titleParagraph(tester).didExceedMaxLines, isTrue);
        expect(
          tester
              .widget<Text>(
                find.descendant(
                  of: barFinder,
                  matching: find.text(longPageTitle),
                ),
              )
              .maxLines,
          1,
        );
      },
    );

    testWidgets(
      'text scale: at 300 percent the bar with breadcrumbs grows past its '
      'floor with no overflow',
      (tester) async {
        await pumpHost(
          tester,
          scaledBy(localizedHost(_crumbBar()), 1),
          view: const Size(1600, 800),
        );
        final normalHeight = tester.getSize(barFinder).height;

        // The bar holds a tap-sized floor, so a larger scale pushes it past.
        await pumpHost(
          tester,
          scaledBy(localizedHost(_crumbBar()), 3),
          view: const Size(1600, 800),
        );

        expect(tester.takeException(), isNull);
        expect(tester.getSize(barFinder).height, greaterThan(normalHeight));
      },
    );

    testWidgets(
      'text scale: at 200 percent an icon, a badge, and an info control '
      'beside a long title and a long trail show no overflow',
      (tester) async {
        await pumpHost(
          tester,
          scaledBy(
            localizedHost(
              _crumbBar(
                icon: const Icon(Icons.home),
                badge: const StratumBadge(label: 'Beta'),
                infoButton: const SizedBox(width: 40, height: 40),
              ),
            ),
            2,
          ),
          view: const Size(640, 800),
        );

        final group = titleSplit(tester).lastChild!;
        expect(tester.takeException(), isNull);
        expect(
          group.size.width,
          closeTo(group.getMinIntrinsicWidth(double.infinity), 1),
        );
        expect(breadcrumbFitRow(tester).scrolls, isTrue);
      },
    );

    testWidgets(
      'keyboard and focus: with the trail cut and scrolling, Tab still '
      'reaches each section link from start to end, before the title '
      "group's controls",
      (tester) async {
        final info = FocusNode(debugLabel: 'info');
        addTearDown(info.dispose);
        final pressed = <int>[];
        await pumpHost(
          tester,
          keyboardHost(
            _crumbBar(infoButton: focusStop(info), onPressed: pressed.add),
          ),
          view: const Size(520, 800),
        );
        expect(breadcrumbFitRow(tester).scrolls, isTrue);

        for (var step = 0; step < sectionCount; step++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
          await tester.sendKeyEvent(LogicalKeyboardKey.enter);
          await tester.pump();
        }

        expect(pressed, [
          for (var index = 0; index < sectionCount; index++) index,
        ]);
        expect((await tabLabels(tester, 1)).single, 'info');
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'screen reader: the bar with breadcrumbs still reads as one container '
      'node, the title a header, each section link named',
      (tester) async {
        final handle = tester.ensureSemantics();
        await pumpHost(
          tester,
          localizedHost(_crumbBar()),
          view: const Size(900, 800),
        );

        final title = _named(tester, longPageTitle);
        final barSize = tester.getSize(barFinder);
        var bar = title.parent!;
        while (bar.rect.size != barSize && bar.parent != null) {
          bar = bar.parent!;
        }
        expect(title.getSemanticsData().flagsCollection.isHeader, isTrue);
        expect(bar.rect.size, barSize);
        expect(bar.label, isEmpty);
        for (var index = 0; index < sectionCount; index++) {
          expect(
            nodesUnder(bar)
                .where((node) => node.label.contains('Section number $index')),
            isNotEmpty,
            reason: 'section $index',
          );
        }
        handle.dispose();
      },
    );
  });

  group('StratumTitleTopNavigation trail ends at a parent', () {
    testWidgets(
      'screen reader: the trail region holds neither the separator nor the '
      'title, and the title is the heading',
      (tester) async {
        final handle = tester.ensureSemantics();
        await pumpHost(
          tester,
          localizedHost(_crumbBar()),
          view: const Size(1600, 800),
        );

        final nodes = nodesUnder(tester.getSemantics(barFinder));
        final region = nodes.singleWhere(
          (node) => node.getSemanticsData().role == SemanticsRole.navigation,
        );
        final title = _named(tester, longPageTitle);
        expect(
          nodesUnder(region).where((node) => node.label == longPageTitle),
          isEmpty,
        );
        expect(title.getSemanticsData().flagsCollection.isHeader, isTrue);
        expect(
          find.descendant(
            of: find.byType(SingleChildScrollView),
            matching: find.byType(BreadcrumbTrailingSeparator),
          ),
          findsNothing,
        );
        expect(
          find.descendant(
            of: find.byType(BreadcrumbTrailingSeparator),
            matching: find.byType(ExcludeSemantics),
          ),
          findsWidgets,
        );
        handle.dispose();
      },
    );

    testWidgets('screen reader: every section is a link and no node reads the '
        'current page marker', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpHost(
        tester,
        localizedHost(_crumbBar()),
        view: const Size(1600, 800),
      );

      final nodes = nodesUnder(tester.getSemantics(barFinder));
      final links = nodes.where(
        (node) => node.getSemanticsData().flagsCollection.isLink,
      );
      expect(links, hasLength(sectionCount));
      expect(
        nodes.where((node) => node.label.contains('current page')),
        isEmpty,
      );
      handle.dispose();
    });

    testWidgets(
      'keyboard and focus: Tab runs back, forward, every trail link, then '
      "the title group's controls",
      (tester) async {
        final info = FocusNode(debugLabel: 'info');
        addTearDown(info.dispose);
        final pressed = <String>[];
        await pumpHost(
          tester,
          keyboardHost(
            StratumTitleTopNavigation(
              windowSize: WindowSize.desktop,
              fullWidth: true,
              title: pageTitle,
              infoButton: focusStop(info),
              onBack: () => pressed.add('back'),
              onForward: () => pressed.add('forward'),
              breadcrumbs: StratumBreadcrumb(
                items: [
                  for (var index = 0; index < sectionCount; index++)
                    StratumBreadcrumbItem(
                      label: 'Section number $index',
                      onPressed: () => pressed.add('section $index'),
                    ),
                ],
              ),
            ),
          ),
          view: _desktopView,
        );

        for (var step = 0; step < sectionCount + 2; step++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
          await tester.sendKeyEvent(LogicalKeyboardKey.enter);
          await tester.pump();
        }

        expect(pressed, [
          'back',
          'forward',
          for (var index = 0; index < sectionCount; index++) 'section $index',
        ]);
        expect((await tabLabels(tester, 1)).single, 'info');
      },
    );

    testWidgets('screen reader: a one-item trail gives one link and one silent '
        'separator', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpHost(
        tester,
        localizedHost(
          const StratumTitleTopNavigation(
            windowSize: WindowSize.desktop,
            fullWidth: true,
            title: pageTitle,
            breadcrumbs: StratumBreadcrumb(
              items: [StratumBreadcrumbItem(label: 'Home', onPressed: noop)],
            ),
          ),
        ),
        view: _desktopView,
      );

      final nodes = nodesUnder(tester.getSemantics(barFinder));
      final links = nodes.where(
        (node) => node.getSemanticsData().flagsCollection.isLink,
      );
      expect(links.map((node) => node.label), ['Home']);
      expect(find.byType(BreadcrumbTrailingSeparator), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(BreadcrumbTrailingSeparator),
          matching: find.byType(ExcludeSemantics),
        ),
        findsWidgets,
      );
      handle.dispose();
    });

    testWidgets('the trail scrolls while the title stays put', (tester) async {
      await pumpHost(
        tester,
        localizedHost(_crumbBar()),
        view: const Size(520, 800),
      );
      expect(breadcrumbFitRow(tester).scrolls, isTrue);

      final scrollable = find
          .ancestor(
            of: find.byType(BreadcrumbFitRow),
            matching: find.byType(Scrollable),
          )
          .first;
      final titleBefore = tester.getRect(
        find.descendant(of: barFinder, matching: find.text(longPageTitle)),
      );
      final separatorBefore = tester.getRect(
        find.byType(BreadcrumbTrailingSeparator),
      );

      await tester.drag(scrollable, const Offset(-200, 0));
      await tester.pump();

      expect(
        tester.state<ScrollableState>(scrollable).position.pixels,
        greaterThan(0),
      );
      expect(
        tester.getRect(
          find.descendant(of: barFinder, matching: find.text(longPageTitle)),
        ),
        titleBefore,
      );
      expect(
        tester.getRect(find.byType(BreadcrumbTrailingSeparator)),
        separatorBefore,
      );
    });
  });

  group('StratumTitleTopNavigation accessibility gate', () {
    testWidgets(
      'text scale: at 200 percent the title keeps one ellipsized line, the '
      'bar grows, and nothing overflows',
      (tester) async {
        const look = StratumTitleTopNavigation(
          windowSize: WindowSize.mobile,
          fullWidth: true,
          title: 'A very long page title A very long page title A very long',
          actions: StratumTopNavigationActions(
            sortButton: barSortButton,
            filterButton: barFilterButton,
            closeButton: barCloseButton,
          ),
        );
        const titleOnly = StratumTitleTopNavigation(
          windowSize: WindowSize.mobile,
          fullWidth: true,
          title: pageTitle,
        );
        await pumpWide(tester, titleOnly, view: phoneView);
        final normalHeight = tester.getSize(barFinder).height;
        // The row holds the platform's tap line, so a title below it fits
        // the floor; a larger scale pushes the bar past it.
        await pumpWide(tester, titleOnly, view: phoneView, textScale: 3);
        expect(tester.getSize(barFinder).height, greaterThan(normalHeight));

        await pumpWide(tester, look, view: phoneView, textScale: 2);
        final text = tester.widget<Text>(inBar(find.byType(Text)).first);
        expect(text.maxLines, 1);
        expect(text.overflow, TextOverflow.ellipsis);
        expect(tester.takeException(), isNull);
        final actions = {
          find.byType(StratumSortButton): barSortButton,
          find.byType(StratumFilterButton): barFilterButton,
          find.byType(StratumCloseButton): barCloseButton,
        };
        final sizes = {
          for (final entry in actions.entries)
            entry.value: tester.getSize(inBar(entry.key)),
        };
        for (final size in sizes.values) {
          expect(size, const Size.square(actionSide));
        }
      },
    );

    testWidgets(
      'text scale: at 200 percent a desktop title with a long breadcrumb trail '
      'shows no overflow',
      (tester) async {
        await pumpWide(
          tester,
          StratumTitleTopNavigation(
            windowSize: WindowSize.desktop,
            fullWidth: true,
            title: 'A very long page title',
            breadcrumbs: StratumBreadcrumb(
              items: [
                for (var index = 0; index < 8; index++)
                  StratumBreadcrumbItem(
                    label: 'Section number $index',
                    onPressed: noop,
                  ),
              ],
            ),
          ),
          view: const Size(900, 800),
          textScale: 2,
        );
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'contrast: a dark bar in a light app draws its title in the dark '
      "theme's text.default.primary",
      (tester) async {
        final handle = tester.ensureSemantics();
        tester.view.physicalSize = phoneView;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          StratumThemeApplication(
            themes: defaultThemeSet,
            themeMode: ThemeMode.light,
            child: const Directionality(
              textDirection: TextDirection.ltr,
              child: Center(
                child: StratumTitleTopNavigation(
                  windowSize: WindowSize.mobile,
                  themeMode: ThemeMode.dark,
                  title: pageTitle,
                ),
              ),
            ),
          ),
        );
        expect(
          tester.widget<Text>(inBar(find.text(pageTitle))).style?.color,
          defaultThemeSet.dark!.color.text.defaults.primary,
        );
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        handle.dispose();
      },
    );
  });

  testWidgets(
    'contrast in every theme: the title draws text.default.primary, the icon '
    'icon.default.primary, and the desktop hairline border.default.normal',
    (tester) async {
      final handle = tester.ensureSemantics();
      final themes = [
        defaultThemeSet.light,
        defaultThemeSet.dark,
        defaultThemeSet.highContrastLight,
        defaultThemeSet.highContrastDark,
      ].nonNulls;
      for (final theme in themes) {
        await pumpWide(
          tester,
          ColoredBox(
            color: theme.color.background.defaults.normal,
            child: const StratumTitleTopNavigation(
              windowSize: WindowSize.mobile,
              fullWidth: true,
              title: pageTitle,
              icon: Icon(Icons.home, key: Key('icon')),
            ),
          ),
          view: phoneView,
          theme: theme,
        );
        expect(
          tester.widget<Text>(inBar(find.text(pageTitle))).style?.color,
          theme.color.text.defaults.primary,
        );
        expect(
          IconTheme.of(tester.element(byKeyInBar('icon'))).color,
          theme.color.icon.defaults.primary,
        );
        expect(tester.getSize(byKeyInBar('icon')), const Size(24, 24));
        await expectLater(tester, meetsGuideline(textContrastGuideline));

        await pumpWide(
          tester,
          const StratumTitleTopNavigation(windowSize: WindowSize.desktop),
          theme: theme,
        );
        expect(
          tester
              .widget<ContainerLayout>(
                inBar(find.byType(ContainerLayout)).first,
              )
              .style!
              .border,
          Border(
            bottom: BorderSide(
              color: theme.color.border.defaults.normal,
              width: 0.5,
            ),
          ),
        );
      }
      handle.dispose();
    },
  );

  testWidgets(
    'system bar icons: on a phone page the status bar icons hold 3:1 on the '
    'bar in light and dark mode',
    (tester) async {
      systemBarsView(tester);
      for (final mode in [ThemeMode.light, ThemeMode.dark]) {
        await tester.pumpWidget(
          systemStyleApp(
            themeMode: mode,
            home: const Align(
              alignment: Alignment.topCenter,
              child: StratumTitleTopNavigation(
                windowSize: WindowSize.mobile,
                title: pageTitle,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          contrastRatio(latestStatusIconColor(), _paintedFill(tester)),
          greaterThanOrEqualTo(3),
          reason: mode.name,
        );
      }
    },
  );

  testWidgets('theme look: the bar background follows the theme', (
    tester,
  ) async {
    const bar = StratumTitleTopNavigation(windowSize: WindowSize.desktop);
    await pumpBar(tester, bar, theme: defaultThemeSet.light);
    final light = _paintedFill(tester);
    await pumpBar(tester, bar, theme: defaultThemeSet.dark);
    await tester.pumpAndSettle();

    expect(_paintedFill(tester), isNot(isSameColorAs(light)));
  });
}
