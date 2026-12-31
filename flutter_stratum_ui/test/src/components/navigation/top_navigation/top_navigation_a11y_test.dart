import 'package:flutter_stratum_ui/src/components/common/model/breadcrumb/stratum_breadcrumb_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/control/back_button/back_button.dart';
import 'package:flutter_stratum_ui/src/components/control/back_forward_button/back_forward_button.dart';
import 'package:flutter_stratum_ui/src/components/control/close_drawer_button/close_drawer_button.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/navigation/breadcrumb/breadcrumb.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_clip_focus.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_end.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_options.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_slots.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

const _view = Size(400, 800);
const _desktopView = Size(1400, 800);
const _reportPrefix = 'StratumTopNavigation: ';

void _noop() {}

const _minimize = StratumIconButton(
  icon: Icons.minimize,
  semanticLabel: 'Minimize',
  style: StratumButtonStyle.ghost,
  size: WidgetSize.large,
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

Widget _host(Widget bar, {TextDirection textDirection = TextDirection.ltr}) =>
    themedHost(
      Localizations(
        locale: const Locale('en'),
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

Finder get _barFinder => find.byType(StratumTopNavigation);

/// A title long enough to be cut in a narrow row.
const _longTitle = 'A very long page title for the settings area of the app';

/// The number of sections in the trail the split tests use.
const _sections = 6;

/// How far two widths may differ and still count as equal.
const _tol = 0.5;

Finder _inBar(Finder finder) =>
    find.descendant(of: _barFinder, matching: finder);

StratumBreadcrumb _sweepTrail() => StratumBreadcrumb(
  items: [
    for (var index = 0; index < _sections; index++)
      StratumBreadcrumbItem(label: 'Section number $index', onPressed: _noop),
  ],
);

/// [bar] in a row [width] px wide at the start of a wide view.
Widget _inRow(Widget bar, double width) => Align(
  alignment: AlignmentDirectional.topStart,
  child: SizedBox(width: width, child: bar),
);

/// A box's rect on screen.
Rect _boxRect(RenderBox box) => box.localToGlobal(Offset.zero) & box.size;

/// A plain focus stop the bar holds as a part, keyed [name].
Widget _focusPart(String name) => Focus(
  key: Key(name),
  debugLabel: name,
  child: const SizedBox(width: 40, height: 40),
);

/// A slot keyed [name]: a 16 px gap, then three focus stops, so a cell that
/// shows the slot's start can show some of it and none of its stops.
Widget _stopRow(String name) => Row(
  key: Key(name),
  mainAxisSize: MainAxisSize.min,
  children: [
    const SizedBox(width: 16, height: 40),
    for (var index = 0; index < 3; index++) _focusPart('$name$index'),
  ],
);

/// A bar with a focus stop in every start-side slot its look draws, and
/// where each of those parts is.
class _StartFocusLook {
  const new({
    required this.name,
    required this.bar,
    required this.parts,
    this.gapped = const {},
  });

  final String name;
  final StratumTopNavigation bar;
  final Map<String, Finder> parts;

  /// The parts that open with a gap holding no stop.
  final Set<String> gapped;
}

/// The looks whose start side clips below its floor, desktop title first.
List<_StartFocusLook> _startFocusLooks() => [
  _StartFocusLook(
    name: 'desktop title',
    bar: StratumTopNavigation(
      windowSize: WindowSize.desktop,
      type: StratumTopNavigationType.title,
      fullWidth: true,
      title: _longTitle,
      onBack: _noop,
      onForward: _noop,
      minimizeButton: _minimize,
      icon: _focusPart('icon'),
      breadcrumbs: _sweepTrail(),
      infoButton: _focusPart('info'),
    ),
    parts: {
      'minimize': _inBar(find.byWidget(_minimize)),
      'pair': _inBar(find.byType(StratumBackForwardButton)),
      'icon': _inBar(find.byKey(const Key('icon'))),
      'trail': _inBar(find.byType(StratumBreadcrumb)),
      'info': _inBar(find.byKey(const Key('info'))),
    },
  ),
  _StartFocusLook(
    name: 'mobile title',
    bar: StratumTopNavigation(
      windowSize: WindowSize.mobile,
      type: StratumTopNavigationType.title,
      fullWidth: true,
      title: _longTitle,
      onBack: _noop,
      icon: _focusPart('icon'),
      infoButton: _focusPart('info'),
    ),
    parts: {
      'back': _inBar(find.byType(StratumBackButton)),
      'icon': _inBar(find.byKey(const Key('icon'))),
      'info': _inBar(find.byKey(const Key('info'))),
    },
  ),
  _StartFocusLook(
    name: 'mobile brand',
    bar: StratumTopNavigation(
      windowSize: WindowSize.mobile,
      type: StratumTopNavigationType.brand,
      fullWidth: true,
      title: _longTitle,
      brand: _focusPart('brand'),
      infoButton: _focusPart('info'),
    ),
    parts: {
      'brand': _inBar(find.byKey(const Key('brand'))),
      'info': _inBar(find.byKey(const Key('info'))),
    },
  ),
  _StartFocusLook(
    name: 'desktop brand',
    bar: StratumTopNavigation(
      windowSize: WindowSize.desktop,
      type: StratumTopNavigationType.brand,
      fullWidth: true,
      minimizeButton: _minimize,
      brand: _focusPart('brand'),
    ),
    parts: {
      'minimize': _inBar(find.byWidget(_minimize)),
      'brand': _inBar(find.byKey(const Key('brand'))),
    },
  ),
  _StartFocusLook(
    name: 'desktop base',
    bar: StratumTopNavigation(
      windowSize: WindowSize.desktop,
      type: StratumTopNavigationType.base,
      fullWidth: true,
      minimizeButton: _minimize,
      left: _stopRow('left'),
      right: _stopRow('right'),
    ),
    parts: {
      'minimize': _inBar(find.byWidget(_minimize)),
      'left': _inBar(find.byKey(const Key('left'))),
      'right': _inBar(find.byKey(const Key('right'))),
    },
    gapped: const {'left', 'right'},
  ),
];

/// Pumps [bar] in a row [width] px wide under the app's keys, then the frame
/// in which the bar settles which parts take focus.
Future<void> _pumpStartFocus(
  WidgetTester tester,
  StratumTopNavigation bar,
  double width,
  TextDirection direction,
) async {
  await _pump(
    tester,
    _keyboardHost(_inRow(bar, width), textDirection: direction),
    view: const Size(4000, 800),
  );
  await tester.pump();
}

/// The row of the bar's start, center, and end cells.
RenderTopNavigationSlots _titleRow(WidgetTester tester) =>
    tester.renderObject(_inBar(find.byType(TopNavigationSlots)));

/// The focus nodes under [part] that take focus now.
List<FocusNode> _focusableIn(WidgetTester tester, Finder part) {
  final element = tester.element(part);
  return [
    for (final node in FocusManager.instance.rootScope.descendants)
      if (node.canRequestFocus &&
          node.context is Element &&
          _isWithin(node.context! as Element, element))
        node,
  ];
}

bool _isWithin(Element element, Element ancestor) {
  var isWithin = identical(element, ancestor);
  if (isWithin) return true;
  element.visitAncestorElements((parent) {
    isWithin = identical(parent, ancestor);
    return !isWithin;
  });
  return isWithin;
}

/// The room on screen the bar's layout gives [part].
Rect _roomOf(WidgetTester tester, Finder part) {
  final guard = find.ancestor(
    of: part,
    matching: find.byType(TopNavigationClipFocus),
  );
  return _boxRect(
    tester.renderObject(guard.evaluate().isEmpty ? part : guard.first),
  );
}

/// The rect [box] paints in: its layout rect cut by every clip of an
/// end cell above it, since `getRect` knows no clip.
Rect _paintedRect(RenderBox box) {
  var rect = _boxRect(box);
  RenderObject child = box;
  for (var node = box.parent; node != null; node = node.parent) {
    if (node is RenderTopNavigationSlots && node.clipsOverflow) {
      rect = rect.intersect(_boxRect(node));
    }
    if (node is RenderTopNavigationEnd && child is RenderBox) {
      final clip = node.clipRectOf(child);
      if (clip != null) {
        rect = rect.intersect(clip.shift(node.localToGlobal(Offset.zero)));
      }
    }
    child = node;
  }
  return rect;
}

void main() {
  group('StratumTopNavigation back control', () {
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
  });

  group('StratumTopNavigation give-way order of a title row', () {
    testWidgets(
      'keyboard and focus: a start part the row clips or squeezes to nothing '
      'takes no focus, and one that shows any of itself takes it, in both '
      'directions',
      (tester) async {
        for (final look in _startFocusLooks()) {
          for (final direction in TextDirection.values) {
            await tester.pumpWidget(const SizedBox());
            await _pumpStartFocus(tester, look.bar, 1400, direction);
            final nodes = {
              for (final MapEntry(:key, :value) in look.parts.entries)
                key: _focusableIn(tester, value),
            };
            final hidden = <String>{};
            final showsNoStop = <String>{};
            for (var width = 600.0; width >= 0; width -= 4) {
              await _pumpStartFocus(tester, look.bar, width, direction);
              final row = _titleRow(tester);
              for (final MapEntry(key: name, value: partNodes)
                  in nodes.entries) {
                expect(partNodes, isNotEmpty, reason: '${look.name} $name');
                final part = look.parts[name]!;
                final shows = _paintedRect(tester.renderObject(part))
                    .intersect(_roomOf(tester, part));
                final isShown = partNodes.any(
                  (node) => node.rect.intersect(shows).width > _tol,
                );
                if (!isShown) hidden.add(name);
                if (!isShown && shows.width > _tol) showsNoStop.add(name);
                for (final node in partNodes) {
                  expect(
                    node.canRequestFocus,
                    isShown,
                    reason:
                        '${look.name} ${direction.name} $name at $width: '
                        '${node.rect} vs ${_boxRect(row)}',
                  );
                }
              }
            }
            expect(
              hidden,
              look.parts.keys.toSet(),
              reason: '${look.name} ${direction.name}: every part clips away',
            );
            expect(
              showsNoStop,
              containsAll(look.gapped),
              reason: '${look.name} ${direction.name}: a cell shows a gap only',
            );
          }
        }
      },
    );
  });
}
