import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:flutter/rendering.dart' show RenderParagraph, SemanticsNode;
import 'package:flutter/semantics.dart' show SemanticsRole;
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/model/breadcrumb/stratum_breadcrumb_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/close_drawer_button/stratum_drawer_edge.dart';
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
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_options.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_title_split.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';

const _view = Size(400, 800);
const _desktopView = Size(1400, 800);
const _pageTitle = 'Settings';
const _backSide = 40.0;
const _reportPrefix = 'StratumTopNavigation: ';

void _noop() {}

const _minimize = StratumIconButton(
  icon: Icons.minimize,
  semanticLabel: 'Minimize',
  onPressed: _noop,
);

/// The messages the bar reports while building; any other error still
/// reaches the test.
List<String> _captureReports() {
  final reports = <String>[];
  final previous = FlutterError.onError;
  FlutterError.onError = (details) {
    final message = details.exceptionAsString();
    if (message.startsWith(_reportPrefix)) {
      reports.add(message);
    } else {
      previous?.call(details);
    }
  };
  addTearDown(() => FlutterError.onError = previous);
  return reports;
}

/// The nested controls on their own, with the labels the bar gives them.
Widget _backButton() =>
    const StratumBackButton(semanticLabel: 'Back', onPressed: _noop);

Widget _closeDrawerButton() => const StratumCloseDrawerButton(
  semanticLabel: 'Back',
  edge: StratumDrawerEdge.end,
  onPressed: _noop,
);

Widget _backForwardButton() => const StratumBackForwardButton(
  previousSemanticLabel: 'Back',
  nextSemanticLabel: 'Next',
  onPreviousPressed: _noop,
  onNextPressed: _noop,
);

/// A bar look that draws a Back control, with the control it draws.
class _Look {
  const new({
    required this.name,
    required this.window,
    required this.type,
    required this.position,
    required this.back,
    required this.nested,
    this.drawsCenter = false,
  });

  final String name;
  final WindowSize window;
  final StratumTopNavigationType type;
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
    type: StratumTopNavigationType.title,
    position: StratumTopNavigationPosition.normal,
    back: StratumBackButton,
    nested: _backButton,
  ),
  _Look(
    name: 'mobile search',
    window: WindowSize.mobile,
    type: StratumTopNavigationType.search,
    position: StratumTopNavigationPosition.normal,
    back: StratumBackButton,
    nested: _backButton,
  ),
  _Look(
    name: 'right side',
    window: WindowSize.desktop,
    type: StratumTopNavigationType.title,
    position: StratumTopNavigationPosition.rightSide,
    back: StratumCloseDrawerButton,
    nested: _closeDrawerButton,
  ),
  _Look(
    name: 'desktop title',
    window: WindowSize.desktop,
    type: StratumTopNavigationType.title,
    position: StratumTopNavigationPosition.normal,
    back: StratumBackForwardButton,
    nested: _backForwardButton,
    drawsCenter: true,
  ),
];

StratumTopNavigation _bar({
  required _Look look,
  String? title = _pageTitle,
  String? backLabel,
  String? forwardLabel,
  VoidCallback? onBack = _noop,
  VoidCallback? onForward = _noop,
  Widget? left,
  Widget? center,
  Widget? right,
}) => StratumTopNavigation(
  windowSize: look.window,
  type: look.type,
  position: look.position,
  fullWidth: true,
  title: look.type == StratumTopNavigationType.search ? null : title,
  backLabel: backLabel,
  forwardLabel: forwardLabel,
  onBack: onBack,
  onForward: look.back == StratumBackForwardButton ? onForward : null,
  left: left,
  center: center,
  right: right,
);

Widget _host(
  Widget bar, {
  Locale locale = const Locale('en'),
  TextDirection textDirection = TextDirection.ltr,
}) => themedHost(
  Localizations(
    locale: locale,
    delegates: const [DefaultWidgetsLocalizations.delegate],
    child: Directionality(textDirection: textDirection, child: bar),
  ),
  textDirection: textDirection,
);

/// [bar] under the app's default Tab keys, in a focused scope so the first
/// Tab press reaches the keys.
Widget _keyboardHost(
  Widget bar, {
  TextDirection textDirection = TextDirection.ltr,
}) => themedHost(
  Shortcuts(
    shortcuts: WidgetsApp.defaultShortcuts,
    child: Actions(
      actions: WidgetsApp.defaultActions,
      child: FocusScope(autofocus: true, child: bar),
    ),
  ),
  textDirection: textDirection,
);

/// A focus stop the bar's slot holds, named [node]'s debug label.
Widget _stop(FocusNode node) =>
    Focus(focusNode: node, child: const SizedBox(width: 40, height: 40));

/// Presses Tab [count] times and returns the debug label each press reaches.
Future<List<String?>> _tabLabels(WidgetTester tester, int count) async {
  final labels = <String?>[];
  for (var step = 0; step < count; step++) {
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    labels.add(FocusManager.instance.primaryFocus?.debugLabel);
  }
  return labels;
}

Future<void> _pump(
  WidgetTester tester,
  Widget host, {
  Size view = _view,
}) async {
  tester.view.physicalSize = view;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(host);
}

/// The tap target guideline of [platform].
AccessibilityGuideline _guidelineOf(TargetPlatform platform) =>
    switch (platform) {
      TargetPlatform.android => androidTapTargetGuideline,
      TargetPlatform.iOS => iOSTapTargetGuideline,
      _ => const MinimumTapTargetGuideline(size: Size(24, 24), link: ''),
    };

Size _viewOf(_Look look) =>
    look.window == WindowSize.mobile ? _view : _desktopView;

Finder get _barFinder => find.byType(StratumTopNavigation);

Finder _back(_Look look) =>
    find.descendant(of: _barFinder, matching: find.byType(look.back));

/// The semantics nodes under [node], itself first, in tree order.
List<SemanticsNode> _nodesUnder(SemanticsNode node) {
  final nodes = <SemanticsNode>[];
  void visit(SemanticsNode current) {
    nodes.add(current);
    current.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  visit(node);
  return nodes;
}

SemanticsNode _named(WidgetTester tester, String label) =>
    _nodesUnder(tester.getSemantics(_barFinder))
        .singleWhere((node) => node.label == label);

bool _isButton(SemanticsNode node) =>
    node.getSemanticsData().flagsCollection.isButton;

/// A title long enough to be cut in a narrow row.
const _longTitle = 'A very long page title for the settings area of the app';

/// The number of sections in the trail the split tests use.
const _sections = 6;

/// A desktop title bar at the normal position with a long title and
/// [_sections] sections; each linked section reports its index to [onPressed].
StratumTopNavigation _crumbBar({
  String title = _longTitle,
  Widget? icon,
  StratumBadge? badge,
  Widget? infoButton,
  void Function(int index)? onPressed,
}) => StratumTopNavigation(
  windowSize: WindowSize.desktop,
  type: StratumTopNavigationType.title,
  fullWidth: true,
  title: title,
  icon: icon,
  badge: badge,
  infoButton: infoButton,
  breadcrumbs: StratumBreadcrumb(
    items: [
      for (var index = 0; index < _sections; index++)
        StratumBreadcrumbItem(
          label: 'Section number $index',
          onPressed: () => onPressed?.call(index),
        ),
    ],
  ),
);

/// [host] under a text scale of [scale].
Widget _scaled(Widget host, double scale) => MediaQuery(
  data: MediaQueryData(textScaler: TextScaler.linear(scale)),
  child: host,
);

RenderTopNavigationTitleSplit _split(WidgetTester tester) =>
    tester.renderObject<RenderTopNavigationTitleSplit>(
      find.descendant(
        of: _barFinder,
        matching: find.byType(TopNavigationTitleSplit),
      ),
    );

RenderBreadcrumbFitRow _fitRow(WidgetTester tester) =>
    tester.renderObject<RenderBreadcrumbFitRow>(
      find.descendant(of: _barFinder, matching: find.byType(BreadcrumbFitRow)),
    );

RenderParagraph _titleParagraph(WidgetTester tester) =>
    tester.renderObject<RenderParagraph>(
      find.descendant(of: _barFinder, matching: find.text(_longTitle)),
    );

void main() {
  group('StratumTopNavigation back control', () {
    testWidgets('null onBack renders no back widget', (tester) async {
      for (final look in _looks) {
        await _pump(
          tester,
          _host(_bar(look: look, onBack: null, onForward: null)),
          view: _viewOf(look),
        );
        expect(_back(look), findsNothing, reason: look.name);
      }
    });

    testWidgets('rightSide renders StratumCloseDrawerButton', (tester) async {
      final look = _looks.singleWhere((look) => look.name == 'right side');
      await _pump(tester, _host(_bar(look: look)), view: _viewOf(look));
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
        await _pump(tester, _host(_bar(look: look)), view: _viewOf(look));
        expect(_back(look), findsOneWidget, reason: look.name);
        expect(find.byType(StratumBackForwardButton), findsNothing);
        expect(find.byType(StratumCloseDrawerButton), findsNothing);
      }
    });

    testWidgets('a base or brand bar draws no back control', (tester) async {
      final reports = _captureReports();
      for (final window in [WindowSize.mobile, WindowSize.desktop]) {
        for (final type in [
          StratumTopNavigationType.base,
          StratumTopNavigationType.brand,
        ]) {
          for (final position in StratumTopNavigationPosition.values) {
            await _pump(
              tester,
              _host(
                StratumTopNavigation(
                  windowSize: window,
                  type: type,
                  position: position,
                  onBack: _noop,
                ),
              ),
              view: window == WindowSize.mobile ? _view : _desktopView,
            );
            final reason = '${window.name} ${type.name} ${position.name}';
            expect(reports.join(), contains('onBack'), reason: reason);
            reports.clear();
            expect(
              find.byType(StratumBackButton),
              findsNothing,
              reason: reason,
            );
            expect(
              find.byType(StratumBackForwardButton),
              findsNothing,
              reason: reason,
            );
            expect(
              find.byType(StratumCloseDrawerButton),
              findsNothing,
              reason: reason,
            );
          }
        }
      }
    });

    testWidgets('desktop search renders StratumBackForwardButton', (
      tester,
    ) async {
      _captureReports();
      await _pump(
        tester,
        _host(
          const StratumTopNavigation(
            windowSize: WindowSize.desktop,
            type: StratumTopNavigationType.search,
            onBack: _noop,
          ),
        ),
        view: _desktopView,
      );
      expect(find.byType(StratumBackForwardButton), findsOneWidget);
    });

    testWidgets(
      'desktop title renders StratumBackForwardButton with next disabled when '
      'onForward is null',
      (tester) async {
        final look = _looks.singleWhere((look) => look.name == 'desktop title');
        await _pump(
          tester,
          _host(_bar(look: look, onForward: null)),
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
      await _pump(
        tester,
        _host(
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

  group('StratumTopNavigation accessibility gate', () {
    for (final look in _looks.where(
      (look) => look.type != StratumTopNavigationType.search,
    )) {
      testWidgets(
        'screen reader: the ${look.name} bar reads as one container node '
        'holding the title as a header',
        (tester) async {
          final handle = tester.ensureSemantics();
          await _pump(
            tester,
            _host(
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
          final title = _named(tester, _pageTitle);
          final barSize = tester.getSize(_barFinder);
          var bar = title.parent!;
          while (bar.rect.size != barSize && bar.parent != null) {
            bar = bar.parent!;
          }
          expect(title.getSemanticsData().flagsCollection.isHeader, isTrue);
          expect(bar.rect.size, barSize);
          expect(_nodesUnder(bar), contains(same(_named(tester, 'Back'))));
          expect(bar.label, isEmpty);
          expect(bar.getSemanticsData().flagsCollection.isHeader, isFalse);
          expect(bar.getSemanticsData().flagsCollection.isButton, isFalse);
          expect(
            _nodesUnder(bar).where((node) => node.label == 'After the bar'),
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
          for (final node in _nodesUnder(tester.getSemantics(_barFinder)))
            '${node.label}|${node.getSemanticsData().flagsCollection.isHeader}',
        ];

        await _pump(tester, _host(_bar(look: look, title: null)));
        final none = labels();
        await _pump(tester, _host(_bar(look: look, title: '')));

        expect(labels(), none);
        expect(
          find.descendant(of: _barFinder, matching: find.byType(Text)),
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
        await _pump(
          tester,
          _host(
            const StratumTopNavigation(
              windowSize: WindowSize.mobile,
              type: StratumTopNavigationType.title,
              fullWidth: true,
              title: _pageTitle,
              onBack: _noop,
              sortButton: StratumSortButton(
                semanticLabel: 'Sort',
                onPressed: _noop,
              ),
              filterButton: StratumFilterButton(
                semanticLabel: 'Filter',
                onPressed: _noop,
              ),
              closeButton: StratumCloseButton(
                semanticLabel: 'Close',
                onPressed: _noop,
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
            await _pump(
              tester,
              _host(_bar(look: look), locale: locale),
              view: _viewOf(look),
            );
            expect(_isButton(_named(tester, back)), isTrue);
            if (look.back == StratumBackForwardButton) {
              expect(_isButton(_named(tester, next)), isTrue);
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
          await _pump(
            tester,
            _host(_bar(look: look, backLabel: 'Previous page')),
            view: _viewOf(look),
          );
          expect(_isButton(_named(tester, 'Previous page')), isTrue);
          expect(
            _nodesUnder(tester.getSemantics(_barFinder))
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
        await _pump(
          tester,
          _host(_bar(look: look, forwardLabel: 'Next page')),
          view: _viewOf(look),
        );
        expect(_isButton(_named(tester, 'Next page')), isTrue);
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
          await _pump(
            tester,
            _keyboardHost(
              _bar(
                look: look,
                center: hasCenter ? _stop(nodes.first) : null,
                right: _stop(nodes.last),
              ),
            ),
            view: _viewOf(look),
          );
          final backStops = look.back == StratumBackForwardButton ? 2 : 1;
          final order = await _tabLabels(tester, backStops + names.length);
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
          await _pump(
            tester,
            _host(_bar(look: look), textDirection: direction),
          );
          final isLtr = direction == TextDirection.ltr;
          final back = tester.getRect(_back(look));
          expect(
            isLtr ? back.left : _view.width - back.right,
            lessThan(_view.width / 4),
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
      await _pump(
        tester,
        _keyboardHost(
          _bar(
            look: _looks.last,
            center: _stop(nodes[0]),
            right: _stop(nodes[1]),
          ),
          textDirection: TextDirection.rtl,
        ),
        view: _desktopView,
      );
      expect((await _tabLabels(tester, 4)).skip(2), ['center', 'right']);
    });

    testWidgets(
      'target size: the back control keeps the size of its nested button on '
      'every platform',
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
            await _pump(tester, _host(_bar(look: look)), view: _viewOf(look));
            final size = tester.getSize(_back(look));
            expect(
              size.height,
              greaterThanOrEqualTo(_backSide),
              reason: reason,
            );
            expect(size.width, greaterThanOrEqualTo(_backSide), reason: reason);
            await _pump(tester, _host(look.nested()), view: _viewOf(look));
            expect(
              size,
              tester.getSize(find.byType(look.back)),
              reason: reason,
            );
            await _pump(tester, _host(_bar(look: look)), view: _viewOf(look));
            try {
              await expectLater(tester, meetsGuideline(_guidelineOf(platform)));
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
        final bars = <String, (StratumTopNavigation, Size)>{
          for (final fullWidth in [true, false])
            for (final width in [800.0, 1600.0])
              'desktop title fullWidth $fullWidth at $width': (
                StratumTopNavigation(
                  windowSize: WindowSize.desktop,
                  type: StratumTopNavigationType.title,
                  fullWidth: fullWidth,
                  title: _pageTitle,
                  onBack: _noop,
                  minimizeButton: _minimize,
                ),
                Size(width, 800),
              ),
          'mobile title actions': (
            const StratumTopNavigation(
              windowSize: WindowSize.mobile,
              type: StratumTopNavigationType.title,
              fullWidth: true,
              title: _pageTitle,
              onBack: _noop,
              sortButton: StratumSortButton(
                semanticLabel: 'Sort',
                onPressed: _noop,
              ),
              filterButton: StratumFilterButton(
                semanticLabel: 'Filter',
                onPressed: _noop,
              ),
              closeButton: StratumCloseButton(
                semanticLabel: 'Close',
                onPressed: _noop,
              ),
              moreButton: StratumIconButton(
                icon: Icons.more_horiz,
                semanticLabel: 'More',
                onPressed: _noop,
              ),
            ),
            _view,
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
            await _pump(tester, _host(bar), view: view);
            try {
              await expectLater(tester, meetsGuideline(_guidelineOf(platform)));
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
        await _pump(tester, _host(withCursorSentinel(_bar(look: look))));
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
          await cursorAt(tester, tester.getCenter(find.text(_pageTitle))),
          sentinelCursor,
        );
      },
    );

    testWidgets('title is one line that ends in an ellipsis', (tester) async {
      final look = _looks.first;
      await _pump(
        tester,
        _host(_bar(look: look, title: 'A very long page title ' * 12)),
      );
      final text = tester.widget<Text>(find.byType(Text));
      expect(text.maxLines, 1);
      expect(text.overflow, TextOverflow.ellipsis);
      expect(tester.takeException(), isNull);
    });
  });

  group('StratumTopNavigation title and breadcrumbs gate', () {
    testWidgets(
      'text scale: at 200 percent the breadcrumbs reach their least width '
      'before the title cuts, and the title stays one line',
      (tester) async {
        await _pump(
          tester,
          _scaled(_host(_crumbBar()), 2),
          view: const Size(1600, 800),
        );

        final split = _split(tester);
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
                  of: _barFinder,
                  matching: find.text(_longTitle),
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
        await _pump(
          tester,
          _scaled(_host(_crumbBar()), 1),
          view: const Size(1600, 800),
        );
        final normalHeight = tester.getSize(_barFinder).height;

        // The bar holds a tap-sized floor, so a larger scale pushes it past.
        await _pump(
          tester,
          _scaled(_host(_crumbBar()), 3),
          view: const Size(1600, 800),
        );

        expect(tester.takeException(), isNull);
        expect(tester.getSize(_barFinder).height, greaterThan(normalHeight));
      },
    );

    testWidgets(
      'text scale: at 200 percent an icon, a badge, and an info control '
      'beside a long title and a long trail show no overflow',
      (tester) async {
        await _pump(
          tester,
          _scaled(
            _host(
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

        final group = _split(tester).lastChild!;
        expect(tester.takeException(), isNull);
        expect(
          group.size.width,
          closeTo(group.getMinIntrinsicWidth(double.infinity), 1),
        );
        expect(_fitRow(tester).scrolls, isTrue);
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
        await _pump(
          tester,
          _keyboardHost(
            _crumbBar(infoButton: _stop(info), onPressed: pressed.add),
          ),
          view: const Size(520, 800),
        );
        expect(_fitRow(tester).scrolls, isTrue);

        for (var step = 0; step < _sections; step++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
          await tester.sendKeyEvent(LogicalKeyboardKey.enter);
          await tester.pump();
        }

        expect(pressed, [
          for (var index = 0; index < _sections; index++) index,
        ]);
        expect((await _tabLabels(tester, 1)).single, 'info');
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'screen reader: the bar with breadcrumbs still reads as one container '
      'node, the title a header, each section link named',
      (tester) async {
        final handle = tester.ensureSemantics();
        await _pump(tester, _host(_crumbBar()), view: const Size(900, 800));

        final title = _named(tester, _longTitle);
        final barSize = tester.getSize(_barFinder);
        var bar = title.parent!;
        while (bar.rect.size != barSize && bar.parent != null) {
          bar = bar.parent!;
        }
        expect(title.getSemanticsData().flagsCollection.isHeader, isTrue);
        expect(bar.rect.size, barSize);
        expect(bar.label, isEmpty);
        for (var index = 0; index < _sections; index++) {
          expect(
            _nodesUnder(bar)
                .where((node) => node.label.contains('Section number $index')),
            isNotEmpty,
            reason: 'section $index',
          );
        }
        handle.dispose();
      },
    );
  });

  group('StratumTopNavigation trail ends at a parent', () {
    testWidgets(
      'screen reader: the trail region holds neither the separator nor the '
      'title, and the title is the heading',
      (tester) async {
        final handle = tester.ensureSemantics();
        await _pump(tester, _host(_crumbBar()), view: const Size(1600, 800));

        final nodes = _nodesUnder(tester.getSemantics(_barFinder));
        final region = nodes.singleWhere(
          (node) => node.getSemanticsData().role == SemanticsRole.navigation,
        );
        final title = _named(tester, _longTitle);
        expect(
          _nodesUnder(region).where((node) => node.label == _longTitle),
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
      await _pump(tester, _host(_crumbBar()), view: const Size(1600, 800));

      final nodes = _nodesUnder(tester.getSemantics(_barFinder));
      final links = nodes.where(
        (node) => node.getSemanticsData().flagsCollection.isLink,
      );
      expect(links, hasLength(_sections));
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
        await _pump(
          tester,
          _keyboardHost(
            StratumTopNavigation(
              windowSize: WindowSize.desktop,
              type: StratumTopNavigationType.title,
              fullWidth: true,
              title: _pageTitle,
              infoButton: _stop(info),
              onBack: () => pressed.add('back'),
              onForward: () => pressed.add('forward'),
              breadcrumbs: StratumBreadcrumb(
                items: [
                  for (var index = 0; index < _sections; index++)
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

        for (var step = 0; step < _sections + 2; step++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
          await tester.sendKeyEvent(LogicalKeyboardKey.enter);
          await tester.pump();
        }

        expect(pressed, [
          'back',
          'forward',
          for (var index = 0; index < _sections; index++) 'section $index',
        ]);
        expect((await _tabLabels(tester, 1)).single, 'info');
      },
    );

    testWidgets('screen reader: a one-item trail gives one link and one silent '
        'separator', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        _host(
          const StratumTopNavigation(
            windowSize: WindowSize.desktop,
            type: StratumTopNavigationType.title,
            fullWidth: true,
            title: _pageTitle,
            breadcrumbs: StratumBreadcrumb(
              items: [StratumBreadcrumbItem(label: 'Home', onPressed: _noop)],
            ),
          ),
        ),
        view: _desktopView,
      );

      final nodes = _nodesUnder(tester.getSemantics(_barFinder));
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
      await _pump(tester, _host(_crumbBar()), view: const Size(520, 800));
      expect(_fitRow(tester).scrolls, isTrue);

      final scrollable = find
          .ancestor(
            of: find.byType(BreadcrumbFitRow),
            matching: find.byType(Scrollable),
          )
          .first;
      final titleBefore = tester.getRect(
        find.descendant(of: _barFinder, matching: find.text(_longTitle)),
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
          find.descendant(of: _barFinder, matching: find.text(_longTitle)),
        ),
        titleBefore,
      );
      expect(
        tester.getRect(find.byType(BreadcrumbTrailingSeparator)),
        separatorBefore,
      );
    });
  });
}
