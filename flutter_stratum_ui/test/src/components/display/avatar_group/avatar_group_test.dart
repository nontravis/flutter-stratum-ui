import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:flutter/semantics.dart';
import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/wrap_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/avatar/stratum_avatar_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/avatar/stratum_avatar_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/avatar_group/stratum_avatar_group_member.dart';
import 'package:flutter_stratum_ui/src/components/common/model/avatar_group/stratum_avatar_group_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/avatar_group/stratum_avatar_group_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/tap_target_padding.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/display/avatar/circle_avatar.dart';
import 'package:flutter_stratum_ui/src/components/display/avatar_group/avatar_overflow_button.dart';
import 'package:flutter_stratum_ui/src/components/display/avatar_group/stratum_avatar_group.dart';
import 'package:flutter_stratum_ui/src/themes/component_defaults.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';

StratumThemeData get _light => defaultThemeSet.light;
StratumColorTokens get _tokens => _light.color;

const WidgetSize _size = WidgetSize.medium;

Finder get _avatars => find.byType(StratumCircleAvatar);
Finder get _overflowButton => find.byType(StratumAvatarOverflowButton);

/// The side of one ringed box at [_size]: the avatar plus its ring.
double get _ringedSide {
  final ring = StratumAvatarGroupMetrics.of(_size).ringWidth;
  return StratumAvatarMetrics.of(_size).side + 2 * ring;
}

/// How far each ringed box after the first moves the row's end.
double get _step => _ringedSide + StratumAvatarGroupMetrics.of(_size).gap;

Widget _host(Widget child) => themedHost(child, theme: _light);

/// [child] under the package default's high-contrast light theme.
Widget _highContrastHost(Widget child) => StratumThemeApplication(
  themes: defaultThemeSet,
  themeMode: ThemeMode.light,
  highContrast: StratumHighContrastMode.on,
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: Center(child: child),
  ),
);

/// [count] members, each with its own name.
List<StratumAvatarGroupMember> _members(int count) => [
  for (var i = 0; i < count; i++) StratumAvatarGroupMember(name: 'Person $i'),
];

/// A group of [members]; [maxAvatars] defaults to 5, and an explicit null
/// leaves it unset, so the row fills its parent.
Widget _group(
  List<StratumAvatarGroupMember> members, {
  int? maxAvatars = 5,
  int? total,
  bool showOverflow = true,
  String? overflowLabel,
  VoidCallback? onPressed,
  bool disabled = false,
  WidgetSize size = _size,
  double? customWidth,
  double? customHeight,
  StratumAvatarGroupMetrics? metrics,
  StratumAvatarGroupStyle? customStyle,
}) => StratumAvatarGroup(
  members: members,
  maxAvatars: maxAvatars,
  total: total,
  showOverflow: showOverflow,
  overflowLabel: overflowLabel,
  onPressed: onPressed,
  disabled: disabled,
  size: size,
  customWidth: customWidth,
  customHeight: customHeight,
  metrics: metrics,
  customStyle: customStyle,
);

/// [child] on the page background of [theme], else the light theme: text
/// contrast reads against the surface an app paints behind the group.
Widget _pageHost(Widget child, {StratumThemeData? theme}) {
  final data = theme ?? _light;
  return themedHost(
    ColoredBox(color: data.color.background.defaults.normal, child: child),
    theme: data,
  );
}

Iterable<StratumThemeData> get _bundledThemes => [
  defaultThemeSet.light,
  defaultThemeSet.dark,
  defaultThemeSet.highContrastLight,
  defaultThemeSet.highContrastDark,
].nonNulls;

/// A text color that passes contrast on every bundled surface.
const _accessible = Color(0xFF102030);
const _own = Color(0xFF304050);

TextStyle _textStyle(WidgetTester tester, String shown) =>
    tester.widget<Text>(find.text(shown)).style!;

/// What a screen reader gets from every node of the tree, in tree order.
List<(String, String, Object)> _readings(WidgetTester tester) => [
  for (final node in _semanticsNodes(tester))
    (
      node.label,
      node.value,
      node.getSemanticsData().flagsCollection.toString(),
    ),
];

Widget _sized(double width, Widget child) =>
    _host(SizedBox(width: width, child: child));

/// Every avatar the row mounts, the ones its cut hides included.
Finder get _mounted => find.byType(StratumCircleAvatar, skipOffstage: false);

/// [child] in a window [width] wide.
Widget _inWindow(double width, Widget child) => Builder(
  builder: (context) => MediaQuery(
    data: MediaQuery.of(context).copyWith(size: Size(width, 600)),
    child: child,
  ),
);

/// The nearest ringed box around [part].
Finder _ringOf(Finder part) =>
    find.ancestor(of: part, matching: find.byType(ContainerLayout)).first;

/// The colors [finder]'s render object fills as whole areas, in paint order.
List<Color> _fills(WidgetTester tester, Finder finder) {
  final fills = <Color>[];
  expect(
    tester.renderObject(finder),
    paints..everything((method, arguments) {
      final paint = arguments.whereType<Paint>().firstOrNull;
      if (paint != null && paint.style == PaintingStyle.fill) {
        fills.add(paint.color);
      }
      return true;
    }),
  );
  return fills;
}

/// How many semantics nodes the whole tree holds.
int _semanticsNodeCount(WidgetTester tester) {
  var count = 0;
  void visit(SemanticsNode node) {
    count++;
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  final root =
      tester.binding.renderViews.first.owner?.semanticsOwner?.rootSemanticsNode;
  if (root != null) visit(root);
  return count;
}

/// Every semantics node of the tree, root first.
List<SemanticsNode> _semanticsNodes(WidgetTester tester) {
  final nodes = <SemanticsNode>[];
  void visit(SemanticsNode node) {
    nodes.add(node);
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  final root =
      tester.binding.renderViews.first.owner?.semanticsOwner?.rootSemanticsNode;
  if (root != null) visit(root);
  return nodes;
}

/// The labels of [node]'s children, in reading order.
List<String> _childLabels(SemanticsNode node) => [
  for (final child in node.debugListChildrenInOrder(
    DebugSemanticsDumpOrder.traversalOrder,
  ))
    child.label,
];

Widget _localized(Widget child, Locale locale) => Localizations(
  locale: locale,
  delegates: const [DefaultWidgetsLocalizations.delegate],
  child: child,
);

/// [child] under the app's default Tab and activation keys, in a focused
/// scope so the first Tab press reaches the keys.
Widget _keyboardHost(
  Widget child, {
  TextDirection textDirection = TextDirection.ltr,
}) => themedHost(
  Shortcuts(
    shortcuts: WidgetsApp.defaultShortcuts,
    child: Actions(
      actions: WidgetsApp.defaultActions,
      child: FocusScope(autofocus: true, child: child),
    ),
  ),
  theme: _light,
  textDirection: textDirection,
);

/// Three pressable members and a pressable overflow button counting two,
/// each calling [log] with its own name.
Widget _pressableGroup(List<String> log) => _group(
  [
    for (var i = 0; i < 5; i++)
      StratumAvatarGroupMember(
        name: 'Person $i',
        onPressed: () => log.add('member $i'),
      ),
  ],
  maxAvatars: 3,
  onPressed: () => log.add('overflow'),
);

/// The target the primary focus sits in: a member's index, `overflow`, or
/// null.
String? _focusedTarget() {
  final focused = FocusManager.instance.primaryFocus?.context;
  if (focused == null) return null;
  bool holds(Finder part) => find
      .descendant(
        of: part,
        matching: find.byElementPredicate((e) => e == focused),
      )
      .evaluate()
      .isNotEmpty;
  if (holds(_overflowButton)) return 'overflow';
  for (var i = 0; i < _avatars.evaluate().length; i++) {
    if (holds(_avatars.at(i))) return 'member $i';
  }
  return null;
}

/// The color of the ring [part] paints under its focus border, or null when
/// it paints none.
Color? _focusRingOf(WidgetTester tester, Finder part) {
  Color? color;
  expect(
    tester.renderObject(
      find.descendant(of: part, matching: find.byType(StratumFocusBorder)),
    ),
    paints..everything((method, arguments) {
      if (method == #drawDRRect) {
        color = arguments.whereType<Paint>().single.color;
      }
      return true;
    }),
  );
  return color;
}

/// A mouse pointer moved over [at].
Future<TestGesture> _hoverAt(WidgetTester tester, Offset at) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: Offset.zero);
  await mouse.moveTo(at);
  return mouse;
}

/// The fills of every shown avatar and the overflow button, one list each, in
/// row order.
List<List<Color>> _partFills(WidgetTester tester) => [
  for (var i = 0; i < _avatars.evaluate().length; i++)
    _fills(tester, _avatars.at(i)),
  _fills(tester, _overflowButton),
];

Future<void> _tab(WidgetTester tester) async {
  await tester.sendKeyEvent(LogicalKeyboardKey.tab);
  await tester.pumpAndSettle();
}

void main() {
  group('StratumAvatarGroup', () {
    testWidgets('shows maxAvatars members and counts the rest', (tester) async {
      await tester.pumpWidget(_host(_group(_members(8))));

      expect(_avatars, findsNWidgets(5));
      expect(find.text('+3'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('mounts no avatar past maxAvatars and counts every member '
        'past it', (tester) async {
      await tester.pumpWidget(_host(_group(_members(50), maxAvatars: 5)));

      expect(
        find.byType(StratumCircleAvatar, skipOffstage: false),
        findsNWidgets(5),
      );
      expect(find.text('+45'), findsOneWidget);
    });

    testWidgets('unset maxAvatars fills a parent that fits four boxes with '
        'three members and the rest counted', (tester) async {
      final fourBoxes = _ringedSide + 3 * _step;
      await tester.pumpWidget(
        _sized(fourBoxes, _group(_members(10), maxAvatars: null)),
      );

      // The 800 px window holds all ten, so all ten mount.
      expect(_mounted, findsNWidgets(10));
      expect(_avatars, findsNWidgets(3));
      expect(find.text('+7'), findsOneWidget);
      expect(tester.takeException(), isNull);
      final parent = tester.getRect(find.byType(SizedBox).last);
      final row = tester.getRect(_ringOf(_overflowButton));
      expect(row.right, lessThanOrEqualTo(parent.right));
    });

    testWidgets('unset maxAvatars shows every member a wide parent holds '
        'without an overflow button', (tester) async {
      final fourBoxes = _ringedSide + 3 * _step;
      await tester.pumpWidget(
        _sized(fourBoxes, _group(_members(4), maxAvatars: null)),
      );

      expect(_avatars, findsNWidgets(4));
      expect(_overflowButton, findsNothing);
    });

    testWidgets('unset maxAvatars mounts only the members the window holds '
        'beside the overflow button', (tester) async {
      final fourBoxes = _ringedSide + 3 * _step;
      await tester.pumpWidget(
        _host(_inWindow(fourBoxes, _group(_members(300), maxAvatars: null))),
      );

      expect(_mounted, findsNWidgets(3));
      expect(_avatars, findsNWidgets(3));
      expect(find.text('99+'), findsOneWidget);
    });

    testWidgets('unset maxAvatars in a parent narrower than the window mounts '
        'what the window holds and shows what the parent holds', (
      tester,
    ) async {
      final fourBoxes = _ringedSide + 3 * _step;
      await tester.pumpWidget(
        _sized(fourBoxes, _group(_members(300), maxAvatars: null)),
      );

      expect(_mounted, findsNWidgets(29));
      expect(_avatars, findsNWidgets(3));
      expect(find.text('99+'), findsOneWidget);
    });

    testWidgets('unset maxAvatars mounts more or fewer members as the window '
        'widens or narrows', (tester) async {
      final fourBoxes = _ringedSide + 3 * _step;
      final tenBoxes = _ringedSide + 9 * _step;
      Widget at(double width) =>
          _host(_inWindow(width, _group(_members(300), maxAvatars: null)));

      await tester.pumpWidget(at(fourBoxes));
      expect(_mounted, findsNWidgets(3));
      await tester.pumpWidget(at(tenBoxes));
      expect(_mounted, findsNWidgets(9));
      await tester.pumpWidget(at(fourBoxes));

      expect(_mounted, findsNWidgets(3));
    });

    testWidgets('unset maxAvatars under IntrinsicWidth takes the width of the '
        'members it mounts', (tester) async {
      await tester.pumpWidget(
        _host(IntrinsicWidth(child: _group(_members(10), maxAvatars: null))),
      );

      expect(tester.takeException(), isNull);
      expect(_avatars, findsNWidgets(10));
      expect(_overflowButton, findsNothing);
    });

    testWidgets('unset maxAvatars with showOverflow false mounts every '
        'member the window holds, holding no room back', (tester) async {
      final fourBoxes = _ringedSide + 3 * _step;
      await tester.pumpWidget(
        _host(
          _inWindow(
            fourBoxes,
            _group(_members(10), maxAvatars: null, showOverflow: false),
          ),
        ),
      );

      expect(_mounted, findsNWidgets(4));
      expect(_avatars, findsNWidgets(4));
    });

    testWidgets('unset maxAvatars in a row as wide as the window mounts '
        'exactly the members it shows', (tester) async {
      await tester.pumpWidget(_host(_group(_members(300), maxAvatars: null)));

      expect(_mounted, findsNWidgets(29));
      expect(_avatars, findsNWidgets(29));
      expect(find.text('99+'), findsOneWidget);
    });

    testWidgets('unset maxAvatars counts a window exactly three boxes wide as '
        'holding three members, whatever the rounding', (tester) async {
      const metrics = StratumAvatarGroupMetrics(ringWidth: 2, gap: -8);
      const box = 20.2;
      const threeBoxes = box + 2 * (box - 8);
      await tester.pumpWidget(
        _host(
          _inWindow(
            threeBoxes,
            _group(
              _members(3),
              maxAvatars: null,
              customHeight: box,
              metrics: metrics,
            ),
          ),
        ),
      );

      expect(_mounted, findsNWidgets(3));
      expect(_overflowButton, findsNothing);
    });

    testWidgets('unset maxAvatars in a parent of unbounded width fails an '
        'assertion naming maxAvatars and shows five members', (tester) async {
      await tester.pumpWidget(
        _host(
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: _group(_members(8), maxAvatars: null),
          ),
        ),
      );

      expect(
        tester.takeException(),
        isA<AssertionError>().having(
          (error) => error.message,
          'message',
          contains('maxAvatars'),
        ),
      );
      expect(_avatars, findsNWidgets(5));
      expect(find.text('+3'), findsOneWidget);
    });

    // Six members and five beside the button take the same width, so the
    // release row in an unbounded parent shows all six.
    testWidgets('unset maxAvatars with exactly six members in a parent of '
        'unbounded width shows all six and no overflow button', (tester) async {
      await tester.pumpWidget(
        _host(
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: _group(_members(6), maxAvatars: null),
          ),
        ),
      );

      expect(tester.takeException(), isA<AssertionError>());
      expect(_avatars, findsNWidgets(6));
      expect(_overflowButton, findsNothing);
    });

    // At large the overflow count sits higher than the initials, so the
    // baseline tells the fallback's row from a row of every member.
    testWidgets('unset maxAvatars in a parent of unbounded width reports the '
        'dry baseline of the row it lays out', (tester) async {
      await tester.pumpWidget(
        _host(
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: _group(
              _members(8),
              maxAvatars: null,
              size: WidgetSize.large,
            ),
          ),
        ),
      );
      expect(tester.takeException(), isA<AssertionError>());
      final row =
          tester.renderObject<RenderBox>(find.byType(WrapLayout)).parent!
              as RenderBox;

      final dry = row.getDryBaseline(row.constraints, TextBaseline.alphabetic);
      RenderObject.debugCheckingIntrinsics = true;
      final double? real;
      try {
        real = row.getDistanceToBaseline(TextBaseline.alphabetic);
      } finally {
        RenderObject.debugCheckingIntrinsics = false;
      }

      expect(real, isNotNull);
      expect(dry, real);
    });

    testWidgets('unset maxAvatars with showOverflow false in a parent of '
        'unbounded width shows five members', (tester) async {
      await tester.pumpWidget(
        _host(
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: _group(_members(8), maxAvatars: null, showOverflow: false),
          ),
        ),
      );

      expect(tester.takeException(), isA<AssertionError>());
      expect(_avatars, findsNWidgets(5));
    });

    for (final maxAvatars in const [null, 5]) {
      testWidgets('answers the intrinsic height of an IntrinsicHeight row: '
          'maxAvatars $maxAvatars', (tester) async {
        await tester.pumpWidget(
          _sized(
            300,
            IntrinsicHeight(
              child: Row(
                children: [
                  Expanded(child: _group(_members(20), maxAvatars: maxAvatars)),
                ],
              ),
            ),
          ),
        );

        expect(tester.takeException(), isNull);
        expect(
          tester.getSize(find.byType(StratumAvatarGroup)).height,
          _ringedSide,
        );
        expect(_overflowButton, findsOneWidget);
      });

      testWidgets('answers the intrinsic height a row layout sizing its '
          'height asks: maxAvatars $maxAvatars', (tester) async {
        await tester.pumpWidget(
          _sized(
            300,
            RowLayout(
              crossAxisIntrinsic: true,
              children: [
                Expanded(child: _group(_members(10), maxAvatars: maxAvatars)),
              ],
            ),
          ),
        );

        expect(tester.takeException(), isNull);
        expect(
          tester.getSize(find.byType(StratumAvatarGroup)).height,
          _ringedSide,
        );
      });

      testWidgets('a parent that narrows, then widens shows fewer, then more '
          'members: maxAvatars $maxAvatars', (tester) async {
        final fourBoxes = _ringedSide + 3 * _step;
        final wide = _ringedSide + 12 * _step;
        Widget at(double width) =>
            _sized(width, _group(_members(10), maxAvatars: maxAvatars));

        await tester.pumpWidget(at(wide));
        expect(_avatars, findsNWidgets(maxAvatars ?? 10));
        await tester.pumpWidget(at(fourBoxes));
        await tester.pumpAndSettle();
        expect(_avatars, findsNWidgets(3));
        expect(find.text('+7'), findsOneWidget);
        await tester.pumpWidget(at(wide));
        await tester.pumpAndSettle();

        expect(_avatars, findsNWidgets(maxAvatars ?? 10));
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('shows only the members that fit a narrow parent', (
      tester,
    ) async {
      final twoAndButton = _ringedSide + 2 * _step;
      await tester.pumpWidget(_sized(twoAndButton, _group(_members(8))));

      expect(_avatars, findsNWidgets(2));
      expect(find.text('+6'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('never overflows a parent as narrow as the overflow button', (
      tester,
    ) async {
      for (final width in [
        _ringedSide,
        _ringedSide + _step / 2,
        _ringedSide + _step,
        _ringedSide + _step * 1.5,
      ]) {
        await tester.pumpWidget(_sized(width, _group(_members(8))));

        expect(tester.takeException(), isNull, reason: '$width');
        final parent = tester.getRect(find.byType(SizedBox).last);
        final row = tester.getRect(_ringOf(_overflowButton));
        expect(row.right, lessThanOrEqualTo(parent.right), reason: '$width');
        expect(row.left, greaterThanOrEqualTo(parent.left), reason: '$width');
      }
    });

    testWidgets('shows the new count in the frame the members change', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_group(_members(8))));
      expect(find.text('+3'), findsOneWidget);

      await tester.pumpWidget(_host(_group(_members(6))));

      expect(find.text('+1'), findsOneWidget);
      expect(find.text('+3'), findsNothing);
      expect(_avatars, findsNWidgets(5));
    });

    testWidgets('paints later members over earlier ones, and the overflow '
        'button last', (tester) async {
      const hues = [
        StratumBadgeColor.red,
        StratumBadgeColor.green,
        StratumBadgeColor.blue,
      ];
      await tester.pumpWidget(
        _host(
          _group([
            for (final hue in hues)
              StratumAvatarGroupMember(
                name: 'Person ${hue.name}',
                style: StratumAvatarStyle.filled,
                color: hue,
              ),
            const StratumAvatarGroupMember(name: 'Hidden'),
          ], maxAvatars: 3),
        ),
      );

      final fills = [
        for (final fill in _fills(tester, find.byType(StratumAvatarGroup)))
          fill.toARGB32(),
      ];
      final order = [
        for (final hue in hues)
          fills.indexOf(_tokens.background.color[hue.hue!]!.toARGB32()),
        fills.lastIndexOf(_tokens.background.defaults.surface.toARGB32()),
      ];
      expect(order, everyElement(isNonNegative));
      expect(order, orderedEquals([...order]..sort()));
    });

    testWidgets('the overflow button sits in the same ring as the members', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_group(_members(8))));

      final pageColor = _tokens.background.defaults.normal;
      final memberRing = _ringOf(_avatars.first);
      final overflowRing = _ringOf(_overflowButton);
      expect(tester.getSize(overflowRing), Size.square(_ringedSide));
      expect(tester.getSize(memberRing), Size.square(_ringedSide));
      expect(_fills(tester, overflowRing).first, isSameColorAs(pageColor));
      expect(_fills(tester, memberRing).first, isSameColorAs(pageColor));
    });

    test('a maxAvatars below 1 fails a debug assertion naming it', () {
      expect(
        () => StratumAvatarGroup(members: _members(2), maxAvatars: 0),
        throwsA(
          isA<AssertionError>().having(
            (error) => error.message,
            'message',
            contains('maxAvatars'),
          ),
        ),
      );
    });

    testWidgets('counts members the app did not pass when total is set', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_group(_members(3), total: 14)));

      expect(_avatars, findsNWidgets(3));
      expect(find.text('+11'), findsOneWidget);
    });

    testWidgets("adds total's remainder to the members the cut hides", (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(_group(_members(8), maxAvatars: 5, total: 20)),
      );

      expect(_avatars, findsNWidgets(5));
      expect(find.text('+15'), findsOneWidget);
    });

    test('a total below the members passed fails a debug assertion naming '
        'total', () {
      expect(
        () => StratumAvatarGroup(members: _members(3), total: 2),
        throwsA(
          isA<AssertionError>().having(
            (error) => error.message,
            'message',
            contains('total'),
          ),
        ),
      );
    });

    test('a total below the members counts the members, so a release '
        'build shows no negative count', () {
      expect(avatarGroupHeadcount(total: 3, memberCount: 8), 8);
      expect(avatarGroupHeadcount(total: 14, memberCount: 3), 14);
      expect(avatarGroupHeadcount(total: null, memberCount: 5), 5);
    });

    testWidgets('draws nothing and adds no semantics node with no members and '
        'no total', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(const Center()));
      final emptyHostNodes = _semanticsNodeCount(tester);
      await tester.pumpWidget(_host(Center(child: _group(const []))));

      expect(tester.getSize(find.byType(StratumAvatarGroup)), Size.zero);
      expect(_semanticsNodeCount(tester), emptyHostNodes);
      handle.dispose();
    });

    testWidgets('draws nothing and adds no semantics node when disabled and '
        'empty', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(const Center()));
      final emptyHostNodes = _semanticsNodeCount(tester);
      await tester.pumpWidget(
        _host(Center(child: _group(const [], disabled: true))),
      );

      expect(tester.getSize(find.byType(StratumAvatarGroup)), Size.zero);
      expect(_semanticsNodeCount(tester), emptyHostNodes);
      handle.dispose();
    });

    testWidgets('still draws the overflow button when members is empty and '
        'total is above 0', (tester) async {
      await tester.pumpWidget(_host(_group(const [], total: 4)));

      expect(_avatars, findsNothing);
      expect(find.text('+4'), findsOneWidget);
    });

    testWidgets('a total far above the members keeps 99+ on screen and the '
        "full hidden count in the button's name", (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_group(_members(3), total: 500)));

      expect(find.text('99+'), findsOneWidget);
      expect(find.bySemanticsLabel('Show 497 more people'), findsOneWidget);
      handle.dispose();
    });

    testWidgets("pressing the overflow button calls the group's onPressed", (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      var pressed = 0;
      await tester.pumpWidget(
        _host(_group(_members(8), onPressed: () => pressed++)),
      );

      await tester.tap(find.text('+3'));

      expect(pressed, 1);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Show 3 more people')),
        isSemantics(
          label: 'Show 3 more people',
          isButton: true,
          hasTapAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('with no onPressed the overflow button takes no press and no '
        'focus', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_group(_members(8))));

      await tester.tap(find.text('+3'));
      for (var i = 0; i < 3; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
      }

      final focused = FocusManager.instance.primaryFocus?.context;
      expect(
        find
            .descendant(
              of: _overflowButton,
              matching: find.byElementPredicate((e) => e == focused),
            )
            .evaluate(),
        isEmpty,
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Show 3 more people')),
        isSemantics(label: 'Show 3 more people', isButton: false),
      );
      handle.dispose();
    });

    for (final size in const [WidgetSize.medium, WidgetSize.huge]) {
      testWidgets('pressing a member calls its own onPressed from the medium '
          'size up: ${size.name}', (tester) async {
        final pressed = <int>[];
        var groupPressed = 0;
        await tester.pumpWidget(
          _host(
            _group(
              [
                for (var i = 0; i < 3; i++)
                  StratumAvatarGroupMember(
                    name: 'Person $i',
                    onPressed: () => pressed.add(i),
                  ),
              ],
              size: size,
              onPressed: () => groupPressed++,
            ),
          ),
        );

        await tester.tap(_avatars.at(1));
        await tester.tap(_avatars.at(0));

        expect(pressed, [1, 0]);
        expect(groupPressed, 0);
      });
    }

    for (final size in const [
      WidgetSize.medium,
      WidgetSize.large,
      WidgetSize.huge,
      WidgetSize.extraHuge,
    ]) {
      testWidgets('target size: each overlapped member keeps its own tap '
          'strip from the medium size up: ${size.name}', (tester) async {
        final pressed = <int>[];
        await tester.pumpWidget(
          _host(
            _group([
              for (var i = 0; i < 3; i++)
                StratumAvatarGroupMember(
                  name: 'Person $i',
                  onPressed: () => pressed.add(i),
                ),
            ], size: size),
          ),
        );

        for (final i in [0, 1]) {
          final avatar = tester.getRect(_avatars.at(i));
          final next = tester.getRect(_ringOf(_avatars.at(i + 1)));
          expect(next.left - avatar.left, greaterThanOrEqualTo(24));
          for (final x in [avatar.left + 0.5, next.left - 0.5]) {
            pressed.clear();
            await tester.tapAt(Offset(x, avatar.center.dy));
            expect(pressed, [i], reason: 'member $i at x $x');
          }
        }
      });
    }

    testWidgets('a member with no onPressed takes no press and no focus', (
      tester,
    ) async {
      await tester.pumpWidget(_keyboardHost(_group(_members(3))));
      await tester.pumpAndSettle();

      for (var i = 0; i < 4; i++) {
        await _tab(tester);
        expect(_focusedTarget(), isNull);
      }

      expect(
        find.descendant(
          of: _avatars.first,
          matching: find.byType(StratumInkWell),
        ),
        findsNothing,
      );
    });

    testWidgets('keyboard and focus: Tab reaches the pressable members in '
        'reading order, then the overflow button', (tester) async {
      await tester.pumpWidget(_keyboardHost(_pressableGroup([])));
      await tester.pumpAndSettle();

      final order = <String?>[];
      for (var i = 0; i < 4; i++) {
        await _tab(tester);
        order.add(_focusedTarget());
      }

      expect(order, ['member 0', 'member 1', 'member 2', 'overflow']);
    });

    testWidgets('keyboard and focus: under right-to-left text Tab reaches '
        'the members right to left, then the overflow button at the left '
        'end', (tester) async {
      await tester.pumpWidget(
        _keyboardHost(_pressableGroup([]), textDirection: TextDirection.rtl),
      );
      await tester.pumpAndSettle();

      final order = <String?>[];
      for (var i = 0; i < 4; i++) {
        await _tab(tester);
        order.add(_focusedTarget());
      }

      expect(order, ['member 0', 'member 1', 'member 2', 'overflow']);
      expect(
        tester.getCenter(_overflowButton).dx,
        lessThan(tester.getCenter(_avatars.at(2)).dx),
      );
      expect(
        tester.getCenter(_avatars.at(0)).dx,
        greaterThan(tester.getCenter(_avatars.at(1)).dx),
      );
    });

    testWidgets('keyboard and focus: Enter and Space press the focused '
        'target', (tester) async {
      final log = <String>[];
      await tester.pumpWidget(_keyboardHost(_pressableGroup(log)));
      await tester.pumpAndSettle();

      await _tab(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      for (var i = 0; i < 3; i++) {
        await _tab(tester);
      }
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();

      expect(log, ['member 0', 'member 0', 'overflow', 'overflow']);
    });

    testWidgets('keyboard and focus: the ring shows for keyboard focus only', (
      tester,
    ) async {
      await tester.pumpWidget(_keyboardHost(_pressableGroup([])));
      await tester.pumpAndSettle();
      final idle = _focusRingOf(tester, _avatars.at(0));

      await _tab(tester);
      final focused = _focusRingOf(tester, _avatars.at(0));
      expect(_focusedTarget(), 'member 0');
      expect(focused, isNotNull);
      expect(focused, isNot(isSameColorAs(idle ?? const Color(0x00000000))));

      await tester.tap(_avatars.at(1));
      await tester.pumpAndSettle();
      for (final i in [0, 1]) {
        final afterTap = _focusRingOf(tester, _avatars.at(i));
        expect(
          afterTap == null ||
              isSameColorAs(idle ?? const Color(0x00000000))
                  .matches(afterTap, <Object?, Object?>{}),
          isTrue,
          reason: 'after a pointer tap member $i shows no ring',
        );
      }
      expect(_focusedTarget(), 'member 0');

      final overflowIdle = _focusRingOf(tester, _overflowButton);
      for (var i = 0; i < 3; i++) {
        await _tab(tester);
      }
      final overflowFocused = _focusRingOf(tester, _overflowButton);
      expect(_focusedTarget(), 'overflow');
      expect(overflowFocused, isNotNull);
      expect(
        overflowFocused,
        isNot(isSameColorAs(overflowIdle ?? const Color(0x00000000))),
      );
    });

    for (final size in const [
      WidgetSize.extraTiny,
      WidgetSize.tiny,
      WidgetSize.small,
    ]) {
      for (final maxAvatars in const [null, 5]) {
        testWidgets('at small sizes the whole row is one target that calls '
            'onPressed: ${size.name}, maxAvatars $maxAvatars', (tester) async {
          var pressed = 0;
          await tester.pumpWidget(
            _sized(
              100,
              _group(
                _members(8),
                maxAvatars: maxAvatars,
                size: size,
                onPressed: () => pressed++,
              ),
            ),
          );

          await tester.tap(_avatars.at(1));
          expect(pressed, 1);
          await tester.tap(_overflowButton);
          expect(pressed, 2);
        });
      }

      testWidgets("at small sizes a member's own onPressed is never called: "
          '${size.name}', (tester) async {
        var memberPressed = 0;
        var pressed = 0;
        await tester.pumpWidget(
          _host(
            _group(
              [
                for (var i = 0; i < 3; i++)
                  StratumAvatarGroupMember(
                    name: 'Person $i',
                    onPressed: () => memberPressed++,
                  ),
              ],
              size: size,
              onPressed: () => pressed++,
            ),
          ),
        );

        await tester.tap(_avatars.at(0));
        await tester.tap(_avatars.at(2));

        expect(memberPressed, 0);
        expect(pressed, 2);
      });

      testWidgets('at small sizes with no onPressed the row takes no press '
          'and no focus: ${size.name}', (tester) async {
        await tester.pumpWidget(
          _keyboardHost(
            _group([
              for (var i = 0; i < 3; i++)
                StratumAvatarGroupMember(name: 'Person $i', onPressed: () {}),
            ], size: size),
          ),
        );
        await tester.pumpAndSettle();

        for (var i = 0; i < 4; i++) {
          await _tab(tester);
          expect(_focusedTarget(), isNull);
        }

        expect(find.byType(StratumInkWell), findsNothing);
      });

      testWidgets('at small sizes one Tab lands on the row, a second leaves '
          'it, and Enter and Space each press it once: ${size.name}', (
        tester,
      ) async {
        var pressed = 0;
        final next = FocusNode();
        addTearDown(next.dispose);
        await tester.pumpWidget(
          _keyboardHost(
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _group(_members(3), size: size, onPressed: () => pressed++),
                Focus(focusNode: next, child: const SizedBox(width: 10)),
              ],
            ),
          ),
        );
        await tester.pumpAndSettle();
        bool rowHoldsFocus() {
          final focused = FocusManager.instance.primaryFocus?.context;
          return find
              .descendant(
                of: find.byType(StratumInkWell),
                matching: find.byElementPredicate((e) => e == focused),
              )
              .evaluate()
              .isNotEmpty;
        }

        await _tab(tester);
        expect(rowHoldsFocus(), isTrue);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump();
        expect(pressed, 1);
        await tester.sendKeyEvent(LogicalKeyboardKey.space);
        await tester.pump();
        expect(pressed, 2);

        await _tab(tester);
        expect(rowHoldsFocus(), isFalse);
        expect(next.hasPrimaryFocus, isTrue);
      });
    }

    testWidgets('hovering a one-target row darkens every avatar and the '
        'overflow button', (tester) async {
      await tester.pumpWidget(
        _host(_group(_members(8), size: WidgetSize.small, onPressed: () {})),
      );
      final idle = _partFills(tester);

      final mouse = await _hoverAt(tester, tester.getCenter(_avatars.at(1)));
      await tester.pumpAndSettle();
      final hovered = _partFills(tester);
      await mouse.removePointer();

      expect(hovered.length, idle.length);
      for (var i = 0; i < idle.length; i++) {
        expect(hovered[i], isNot(idle[i]), reason: 'part $i');
      }
    });

    testWidgets("pressing a one-target row shows every part's press look", (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(_group(_members(8), size: WidgetSize.small, onPressed: () {})),
      );
      final idle = _partFills(tester);
      final at = tester.getCenter(_avatars.at(1));
      final mouse = await _hoverAt(tester, at);
      await tester.pumpAndSettle();
      final hovered = _partFills(tester);

      await mouse.down(at);
      await tester.pumpAndSettle();
      final pressed = _partFills(tester);
      await mouse.up();
      await mouse.removePointer();

      for (var i = 0; i < idle.length; i++) {
        expect(pressed[i], isNot(idle[i]), reason: 'part $i against idle');
        expect(pressed[i], isNot(hovered[i]), reason: 'part $i against hover');
      }
    });

    for (final (source, app, platform) in [
      ('app', true, false),
      ('platform', false, true),
    ]) {
      testWidgets('reduced motion: hover changes the state color at once '
          'under $source reduced motion', (tester) async {
        if (platform) {
          tester.platformDispatcher.accessibilityFeaturesTestValue =
              const FakeAccessibilityFeatures(reduceMotion: true);
          addTearDown(
            tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
          );
        }
        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(disableAnimations: app),
            child: _host(
              _group(_members(8), size: WidgetSize.small, onPressed: () {}),
            ),
          ),
        );
        final idle = _partFills(tester);
        final mouse = await _hoverAt(tester, tester.getCenter(_avatars.at(1)));
        addTearDown(mouse.removePointer);

        await tester.pump();
        final first = _partFills(tester);
        await tester.pumpAndSettle();
        final settled = _partFills(tester);

        expect(settled, isNot(idle));
        expect(first, settled);
      });
    }

    testWidgets("hover fades the state color over the theme's fast duration", (
      tester,
    ) async {
      final fast = _light.animation.fast.duration!;
      await tester.pumpWidget(
        _host(_group(_members(8), size: WidgetSize.small, onPressed: () {})),
      );
      final idle = _partFills(tester);
      final mouse = await _hoverAt(tester, tester.getCenter(_avatars.at(1)));
      addTearDown(mouse.removePointer);

      await tester.pump();
      await tester.pump(fast - const Duration(milliseconds: 1));
      final before = _partFills(tester);
      await tester.pump(const Duration(milliseconds: 1));
      final atFast = _partFills(tester);
      await tester.pumpAndSettle();
      final settled = _partFills(tester);

      expect(idle.length, settled.length);
      for (var i = 0; i < settled.length; i++) {
        expect(before[i], isNot(idle[i]), reason: 'part $i against idle');
        expect(before[i], isNot(settled[i]), reason: 'part $i before fast');
      }
      expect(atFast, settled);
    });

    testWidgets('nothing moves or resizes on hover or press', (tester) async {
      await tester.pumpWidget(
        _host(_group(_members(8), size: WidgetSize.small, onPressed: () {})),
      );
      List<Rect> rects() => [
        tester.getRect(find.byType(StratumAvatarGroup)),
        for (var i = 0; i < _avatars.evaluate().length; i++)
          tester.getRect(_avatars.at(i)),
        tester.getRect(_overflowButton),
      ];
      final idle = rects();

      final at = tester.getCenter(_avatars.at(1));
      final mouse = await _hoverAt(tester, at);
      addTearDown(mouse.removePointer);
      await tester.pumpAndSettle();
      expect(rects(), idle);

      await mouse.down(at);
      await tester.pumpAndSettle();
      expect(rects(), idle);
      await mouse.up();
    });

    for (final size in const [
      WidgetSize.extraTiny,
      WidgetSize.tiny,
      WidgetSize.small,
    ]) {
      for (final (count, maxAvatars) in const [
        (1, null),
        (1, 5),
        (8, null),
        (8, 5),
      ]) {
        testWidgets('target size: a one-target row meets the minimum target at '
            'the small sizes: ${size.name} with $count, maxAvatars '
            '$maxAvatars', (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(
            _host(
              _group(
                _members(count),
                maxAvatars: maxAvatars,
                size: size,
                onPressed: () {},
              ),
            ),
          );

          await expectLater(
            tester,
            meetsGuideline(
              const MinimumTapTargetGuideline(size: Size(24, 24), link: ''),
            ),
          );
          handle.dispose();
        });
      }

      testWidgets('a tap just above the painted row presses a one-target '
          'row: ${size.name}', (tester) async {
        var pressed = 0;
        await tester.pumpWidget(
          _host(_group(_members(3), size: size, onPressed: () => pressed++)),
        );
        final row = tester.getRect(find.byType(StratumAvatarGroup));
        final painted = tester.getRect(_ringOf(_avatars.at(0)));

        await tester.tapAt(Offset(row.center.dx, row.top + 0.5));

        expect(
          painted.top,
          size == WidgetSize.small ? row.top : greaterThan(row.top),
        );
        expect(pressed, 1);
      });
    }

    for (final size in const [
      WidgetSize.extraTiny,
      WidgetSize.tiny,
      WidgetSize.small,
    ]) {
      testWidgets('keyboard focus draws one capsule ring around the whole '
          'row: ${size.name}', (tester) async {
        await tester.pumpWidget(
          _keyboardHost(_group(_members(8), size: size, onPressed: () {})),
        );
        await tester.pumpAndSettle();
        await _tab(tester);

        final rings = find.descendant(
          of: find.byType(StratumAvatarGroup),
          matching: find.byType(StratumFocusBorder),
        );
        expect(rings, findsOneWidget);
        expect(
          tester.widget<StratumFocusBorder>(rings).borderRadius,
          BorderRadius.circular(
            StratumTheme.of(tester.element(rings)).radius.full,
          ),
        );
        expect(tester.getRect(rings), tester.getRect(find.byType(WrapLayout)));
        expect(
          _focusRingOf(tester, find.byType(StratumAvatarGroup)),
          isNotNull,
        );
      });

      for (final direction in TextDirection.values) {
        testWidgets('a one-target row in a wider parent sits at the leading '
            'edge: ${size.name} ${direction.name}', (tester) async {
          await tester.pumpWidget(
            themedHost(
              SizedBox(
                width: 300,
                child: _group(_members(3), size: size, onPressed: () {}),
              ),
              theme: _light,
              textDirection: direction,
            ),
          );
          final parent = tester.getRect(
            find.ancestor(
              of: find.byType(StratumAvatarGroup),
              matching: find.byType(SizedBox),
            ),
          );
          final row = tester.getRect(find.byType(WrapLayout));

          expect(
            direction == TextDirection.ltr
                ? row.left - parent.left
                : parent.right - row.right,
            0,
          );
        });
      }
    }

    for (final direction in TextDirection.values) {
      testWidgets("keyboard and focus: a one-target row's ring shows for "
          'keyboard focus only: ${direction.name}', (tester) async {
        var pressed = 0;
        await tester.pumpWidget(
          _keyboardHost(
            _group(
              _members(8),
              size: WidgetSize.small,
              onPressed: () => pressed++,
            ),
            textDirection: direction,
          ),
        );
        await tester.pumpAndSettle();
        final group = find.byType(StratumAvatarGroup);
        final idle = _focusRingOf(tester, group);

        await _tab(tester);
        final focused = _focusRingOf(tester, group);
        expect(focused, isNotNull);
        expect(focused, isNot(isSameColorAs(idle ?? const Color(0x00000000))));

        await tester.tap(_avatars.at(1));
        await tester.pumpAndSettle();
        final afterTap = _focusRingOf(tester, group);
        expect(pressed, 1);
        expect(
          afterTap == null ||
              isSameColorAs(idle ?? const Color(0x00000000))
                  .matches(afterTap, <Object?, Object?>{}),
          isTrue,
          reason: 'a pointer tap shows no ring',
        );
      });
    }

    for (final total in const [null, 14]) {
      testWidgets('a one-target row with showOverflow false reads as one '
          'button whose name carries the total: $total', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _host(
            _group(
              _members(8),
              total: total,
              size: WidgetSize.small,
              showOverflow: false,
              onPressed: () {},
            ),
          ),
        );

        final buttons = [
          for (final node in _semanticsNodes(tester))
            if (node.getSemanticsData().flagsCollection.isButton) node,
        ];
        expect(
          [for (final node in buttons) node.label],
          ['${total ?? 8} people'],
        );
        expect(buttons.single.hasChildren, isFalse);
        expect(find.bySemanticsLabel(RegExp('more people')), findsNothing);
        handle.dispose();
      });
    }

    testWidgets("a one-target row reads as one button named by the group's "
        'name', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(_group(_members(8), size: WidgetSize.small, onPressed: () {})),
      );

      expect(
        tester.getSemantics(find.bySemanticsLabel('8 people')),
        isSemantics(
          label: '8 people',
          isButton: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasEnabledState: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('a disabled one-target row reads as one disabled button and '
        'takes no press', (tester) async {
      final handle = tester.ensureSemantics();
      var pressed = 0;
      await tester.pumpWidget(
        _host(
          _group(
            _members(8),
            size: WidgetSize.small,
            disabled: true,
            onPressed: () => pressed++,
          ),
        ),
      );

      final buttons = [
        for (final node in _semanticsNodes(tester))
          if (node.getSemanticsData().flagsCollection.isButton) node,
      ];
      expect(buttons, hasLength(1));
      expect(buttons.single.label, '8 people');
      expect(
        buttons.single.getSemanticsData().flagsCollection.isEnabled,
        Tristate.isFalse,
      );
      await tester.tap(_avatars.at(1), warnIfMissed: false);
      expect(pressed, 0);
      handle.dispose();
    });

    testWidgets("a one-target row's button node covers only its padded "
        'target in a tight wide parent', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _sized(
          300,
          _group(_members(8), size: WidgetSize.small, onPressed: () {}),
        ),
      );

      final node = tester.getSemantics(find.bySemanticsLabel('8 people'));
      final target = tester.getRect(
        find.descendant(
          of: find.byType(StratumAvatarGroup),
          matching: find.byType(TapTargetPadding),
        ),
      );
      expect(node.rect.width, target.width);
      expect(node.rect.width, lessThan(300));
      handle.dispose();
    });

    testWidgets('a one-target row exposes no inner button nodes', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(_group(_members(8), size: WidgetSize.small, onPressed: () {})),
      );

      final buttons = [
        for (final node in _semanticsNodes(tester))
          if (node.getSemanticsData().flagsCollection.isButton) node,
      ];
      expect(buttons, hasLength(1));
      expect(buttons.single.label, '8 people');
      expect(buttons.single.hasChildren, isFalse);
      handle.dispose();
    });

    testWidgets('screen reader: the group is one node named by label', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          StratumAvatarGroup(
            members: _members(3),
            label: '3 assignees',
            size: _size,
          ),
        ),
      );

      expect(find.bySemanticsLabel('3 assignees'), findsOneWidget);
      expect(
        tester.getSemantics(find.bySemanticsLabel('3 assignees')),
        matchesSemantics(label: '3 assignees'),
      );
      handle.dispose();
    });

    testWidgets("screen reader: with no label and no total the group's "
        'built-in name counts the members passed', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_group(_members(5))));

      expect(find.bySemanticsLabel('5 people'), findsOneWidget);
      handle.dispose();
    });

    testWidgets("screen reader: with total set the group's built-in name "
        'counts total', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_group(_members(3), total: 14)));

      expect(find.bySemanticsLabel('14 people'), findsOneWidget);
      expect(find.bySemanticsLabel('3 people'), findsNothing);
      handle.dispose();
    });

    testWidgets('screen reader: each member reads its name', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_group(_members(3))));

      for (var i = 0; i < 3; i++) {
        expect(
          tester.getSemantics(find.bySemanticsLabel('Person $i')),
          isSemantics(label: 'Person $i', isImage: true),
        );
      }
      handle.dispose();
    });

    testWidgets('screen reader: the overflow count reads as its own node '
        'beside the members', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_group(_members(8))));

      final overflow = tester.getSemantics(
        find.bySemanticsLabel('Show 3 more people'),
      );
      expect(overflow, isSemantics(label: 'Show 3 more people'));
      expect(
        _childLabels(tester.getSemantics(find.bySemanticsLabel('8 people'))),
        [for (var i = 0; i < 5; i++) 'Person $i', 'Show 3 more people'],
      );
      handle.dispose();
    });

    for (final (locale, group, overflow) in [
      (const Locale('en'), '8 people', 'Show 3 more people'),
      (const Locale('th'), '8 คน', 'แสดงอีก 3 คน'),
    ]) {
      testWidgets('built-in labels read in ${locale.languageCode} under the '
          'matching locale', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_localized(_host(_group(_members(8))), locale));

        expect(find.bySemanticsLabel(group), findsOneWidget);
        expect(find.bySemanticsLabel(overflow), findsOneWidget);
        handle.dispose();
      });
    }

    testWidgets('a label prop overrides each built-in string', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          StratumAvatarGroup(
            members: _members(8),
            maxAvatars: 5,
            label: 'Assignees',
            overflowLabel: 'Open the list',
            size: _size,
          ),
        ),
      );

      expect(find.bySemanticsLabel('Assignees'), findsOneWidget);
      expect(find.bySemanticsLabel('Open the list'), findsOneWidget);
      expect(find.bySemanticsLabel('8 people'), findsNothing);
      expect(find.bySemanticsLabel('Show 3 more people'), findsNothing);
      handle.dispose();
    });

    testWidgets(
      'a disabled group reads as one disabled node named by label, with each '
      'member a disabled child',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _host(
            StratumAvatarGroup(
              members: _members(3),
              label: 'Assignees',
              disabled: true,
              size: _size,
            ),
          ),
        );

        expect(find.bySemanticsLabel('Assignees'), findsOneWidget);
        expect(
          tester.getSemantics(find.bySemanticsLabel('Assignees')),
          isSemantics(
            label: 'Assignees',
            hasEnabledState: true,
            isEnabled: false,
          ),
        );
        final disabledNodes = [
          for (final node in _semanticsNodes(tester))
            if (node.flagsCollection.isEnabled == Tristate.isFalse) node,
        ];
        final named = [
          for (final node in _semanticsNodes(tester))
            if (node.label.contains('Assignees')) node,
        ];
        expect(named, hasLength(1));
        expect(named.single.flagsCollection.isEnabled, Tristate.isFalse);
        final members = named.single.debugListChildrenInOrder(
          DebugSemanticsDumpOrder.traversalOrder,
        );
        expect(
          [for (final node in members) _childLabels(node).join()],
          ['Person 0', 'Person 1', 'Person 2'],
        );
        for (final node in members) {
          expect(node.flagsCollection.isEnabled, Tristate.isFalse);
        }
        expect(disabledNodes, hasLength(1 + 3));
        handle.dispose();
      },
    );

    testWidgets('screen reader: a disabled group with showOverflow false reads '
        'the hidden count after its disabled members', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          _group(
            _members(8),
            maxAvatars: 3,
            showOverflow: false,
            disabled: true,
          ),
        ),
      );

      final named = [
        for (final node in _semanticsNodes(tester))
          if (node.label == '8 people') node,
      ];
      expect(named, hasLength(1));
      expect(named.single.flagsCollection.isEnabled, Tristate.isFalse);
      final children = named.single.debugListChildrenInOrder(
        DebugSemanticsDumpOrder.traversalOrder,
      );
      expect(
        [for (final node in children) node.label + _childLabels(node).join()],
        ['Person 0', 'Person 1', 'Person 2', 'Show 5 more people'],
      );
      for (final node in children.take(3)) {
        expect(node.flagsCollection.isEnabled, Tristate.isFalse);
      }
      handle.dispose();
    });

    testWidgets('hides the overflow button when showOverflow is false', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_group(_members(8), showOverflow: false)));

      expect(_overflowButton, findsNothing);
      expect(find.text('+3'), findsNothing);
      expect(_avatars, findsNWidgets(5));
    });

    testWidgets("with showOverflow false the row's width equals the shown "
        "members' overlapped extent", (tester) async {
      await tester.pumpWidget(_host(_group(_members(8), showOverflow: false)));

      final group = tester.getRect(find.byType(StratumAvatarGroup));
      expect(group.width, _ringedSide + 4 * _step);
      expect(group.height, _ringedSide);
      expect(
        tester.getRect(_ringOf(_avatars.last)).right,
        lessThanOrEqualTo(group.right),
      );
    });

    testWidgets("with showOverflow false a screen reader reads the cut's "
        'hidden count after the shown members', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _sized(
          _ringedSide + 2 * _step,
          _group(_members(8), showOverflow: false),
        ),
      );

      expect(_avatars, findsNWidgets(3));
      expect(
        _childLabels(tester.getSemantics(find.bySemanticsLabel('8 people'))),
        ['Person 0', 'Person 1', 'Person 2', 'Show 5 more people'],
      );
      handle.dispose();
    });

    testWidgets('with showOverflow false a screen reader reads the hidden '
        'count last in a right-to-left row too', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          _group(_members(8), showOverflow: false),
          theme: _light,
          textDirection: TextDirection.rtl,
        ),
      );

      expect(
        _childLabels(tester.getSemantics(find.bySemanticsLabel('8 people'))),
        [
          'Person 0',
          'Person 1',
          'Person 2',
          'Person 3',
          'Person 4',
          'Show 3 more people',
        ],
      );
      handle.dispose();
    });

    testWidgets('with showOverflow false the hidden count reads as '
        'overflowLabel when set', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(_group(_members(8), showOverflow: false, overflowLabel: 'More')),
      );

      expect(
        _childLabels(tester.getSemantics(find.bySemanticsLabel('8 people')))
            .last,
        'More',
      );
      handle.dispose();
    });

    testWidgets('with showOverflow false the group node keeps its own name', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_group(_members(8), showOverflow: false)));

      expect(find.bySemanticsLabel('8 people'), findsOneWidget);
      expect(find.bySemanticsLabel('Show 3 more people'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('with no members, total set, and showOverflow false, a screen '
        'reader still reads the hidden count inside the group node', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(_group(const [], total: 4, showOverflow: false)),
      );

      expect(
        _childLabels(tester.getSemantics(find.bySemanticsLabel('4 people'))),
        ['Show 4 more people'],
      );
      handle.dispose();
    });

    testWidgets('hiding the overflow button shows at least as many members '
        'and never paints past the parent', (tester) async {
      final width = _ringedSide + 2.5 * _step;
      var shownWith = 0;
      for (final showOverflow in [true, false]) {
        await tester.pumpWidget(
          _sized(width, _group(_members(8), showOverflow: showOverflow)),
        );
        final count = _avatars.evaluate().length;
        if (showOverflow) shownWith = count;
        expect(count, greaterThanOrEqualTo(shownWith));
        expect(tester.takeException(), isNull);
        final parent = tester.getRect(
          find
              .ancestor(
                of: find.byType(StratumAvatarGroup),
                matching: find.byType(SizedBox),
              )
              .first,
        );
        final row = tester.getRect(find.byType(StratumAvatarGroup));
        expect(row.right, lessThanOrEqualTo(parent.right));
        expect(
          tester.getRect(_ringOf(_avatars.last)).right,
          lessThanOrEqualTo(parent.right),
        );
      }
    });

    testWidgets('draws no overflow button and no +0 when nothing is hidden', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      for (final showOverflow in [true, false]) {
        await tester.pumpWidget(
          _host(_group(_members(3), showOverflow: showOverflow)),
        );

        expect(_overflowButton, findsNothing);
        expect(find.text('+0'), findsNothing);
        expect(find.bySemanticsLabel(RegExp('Show')), findsNothing);
      }
      handle.dispose();
    });

    for (final prop in ['label', 'overflowLabel']) {
      test('an empty $prop fails a debug assertion naming it', () {
        expect(
          () => StratumAvatarGroup(
            members: _members(2),
            label: prop == 'label' ? '' : null,
            overflowLabel: prop == 'overflowLabel' ? '' : null,
          ),
          throwsA(
            isA<AssertionError>().having(
              (error) => error.message,
              'message',
              startsWith(prop),
            ),
          ),
        );
      });
    }

    for (final (size, ring, gap, height) in const [
      (WidgetSize.extraTiny, 2.0, -6.0, 20.0),
      (WidgetSize.tiny, 2.0, -6.0, 20.0),
      (WidgetSize.small, 2.0, -8.0, 28.0),
      (WidgetSize.medium, 2.0, -10.0, 36.0),
      (WidgetSize.large, 2.0, -14.0, 52.0),
      (WidgetSize.huge, 3.0, -18.0, 70.0),
      (WidgetSize.extraHuge, 3.0, -26.0, 102.0),
    ]) {
      testWidgets('each size draws its Figma height and overlap: '
          '${size.name}', (tester) async {
        await tester.pumpWidget(
          _host(_group(_members(3), maxAvatars: 2, size: size)),
        );

        final firstRing = _ringOf(_avatars.at(0));
        final secondRing = _ringOf(_avatars.at(1));
        expect(tester.getSize(find.byType(StratumAvatarGroup)).height, height);
        expect(
          tester.getTopLeft(secondRing).dx - tester.getTopLeft(firstRing).dx,
          height + gap,
        );
        final overflowRing = _ringOf(_overflowButton);
        expect(
          (tester.getSize(overflowRing).width -
                  tester.getSize(_overflowButton).width) /
              2,
          ring,
        );
        expect(
          _fills(tester, overflowRing).first,
          isSameColorAs(_tokens.background.defaults.normal),
        );
      });
    }

    // No RED, proof only: the avatar and the button already fix their text.
    testWidgets('a disabled group dims each member exactly as a lone disabled '
        'avatar', (tester) async {
      await tester.pumpWidget(
        _host(
          const StratumCircleAvatar(
            name: 'Person 0',
            size: _size,
            disabled: true,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final lone = _opacityOf(tester, find.byType(StratumCircleAvatar));

      await tester.pumpWidget(_host(_group(_members(3), disabled: true)));
      await tester.pumpAndSettle();

      expect(lone, lessThan(1));
      for (var i = 0; i < 3; i++) {
        expect(_opacityOf(tester, _avatars.at(i)), lone);
      }
    });

    testWidgets('a disabled group dims the overflow button exactly as a lone '
        'disabled avatar, once', (tester) async {
      await tester.pumpWidget(
        _host(
          const StratumCircleAvatar(
            name: 'Person 0',
            size: _size,
            disabled: true,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final lone = _opacityOf(tester, find.byType(StratumCircleAvatar));

      await tester.pumpWidget(
        _host(_group(_members(8), onPressed: () {}, disabled: true)),
      );
      await tester.pumpAndSettle();

      expect(lone, lessThan(1));
      expect(_opacityOf(tester, _overflowButton), lone);
    });

    testWidgets('a disabled one-target row dims its overflow button exactly as '
        'a lone disabled avatar, once', (tester) async {
      await tester.pumpWidget(
        _host(
          const StratumCircleAvatar(
            name: 'Person 0',
            size: WidgetSize.small,
            disabled: true,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final lone = _opacityOf(tester, find.byType(StratumCircleAvatar));

      await tester.pumpWidget(
        _host(
          _group(
            _members(8),
            size: WidgetSize.small,
            onPressed: () {},
            disabled: true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(_opacityOf(tester, _overflowButton), lone);
      expect(_opacityOf(tester, _avatars.at(0)), lone);
    });

    testWidgets('a disabled group fades each avatar and the overflow button '
        'once at the theme opacity, and its own box not at all', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(_group(_members(8), onPressed: () {}, disabled: true)),
      );
      await tester.pumpAndSettle();

      final dim = _light.opacity.disabled;
      expect(dim, lessThan(1));
      for (var i = 0; i < _avatars.evaluate().length; i++) {
        expect(_fadesAround(_avatars.at(i)), [dim]);
      }
      expect(_fadesAround(_overflowButton), [dim]);
      final groupBox = find.byType(StratumAvatarGroup);
      final aboveMembers = find
          .descendant(of: groupBox, matching: find.byType(AnimatedOpacity))
          .evaluate()
          .map((element) => (element.widget as AnimatedOpacity).opacity)
          .where((opacity) => opacity < 1);
      expect(aboveMembers, everyElement(dim));
      expect(_fadesAbove(groupBox), isEmpty);
    });

    testWidgets('a group inside a disabled fading wrapper shows that opacity '
        'once on each member', (tester) async {
      await tester.pumpWidget(
        _host(
          StratumDisabled(
            disabled: true,
            child: _group(_members(8), onPressed: () {}),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final dim = _light.opacity.disabled;
      for (var i = 0; i < _avatars.evaluate().length; i++) {
        expect(_fadesAround(_avatars.at(i)), [dim]);
      }
      expect(_fadesAround(_overflowButton), [dim]);
    });

    testWidgets('a disabled group takes no press and no focus', (tester) async {
      final log = <String>[];
      await tester.pumpWidget(
        _keyboardHost(
          _group(
            [
              for (var i = 0; i < 5; i++)
                StratumAvatarGroupMember(
                  name: 'Person $i',
                  onPressed: () => log.add('member $i'),
                ),
            ],
            maxAvatars: 3,
            onPressed: () => log.add('overflow'),
            disabled: true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(_avatars.at(1), warnIfMissed: false);
      await tester.tap(_overflowButton, warnIfMissed: false);
      for (var i = 0; i < 5; i++) {
        await _tab(tester);
        expect(_focusedTarget(), isNull);
      }

      expect(log, isEmpty);
    });

    testWidgets('a disabled one-target row takes no press and no focus, and '
        'its one button reports disabled', (tester) async {
      final handle = tester.ensureSemantics();
      var pressed = 0;
      await tester.pumpWidget(
        _keyboardHost(
          _group(
            _members(8),
            size: WidgetSize.small,
            disabled: true,
            onPressed: () => pressed++,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(_avatars.first, warnIfMissed: false);
      for (var i = 0; i < 3; i++) {
        await _tab(tester);
        final focused = FocusManager.instance.primaryFocus?.context;
        expect(
          find
              .descendant(
                of: find.byType(StratumAvatarGroup),
                matching: find.byElementPredicate((e) => e == focused),
              )
              .evaluate(),
          isEmpty,
        );
      }

      final buttons = [
        for (final node in _semanticsNodes(tester))
          if (node.getSemanticsData().flagsCollection.isButton) node,
      ];
      expect(pressed, 0);
      expect(buttons, hasLength(1));
      expect(
        buttons.single.getSemanticsData().flagsCollection.isEnabled,
        Tristate.isFalse,
      );
      handle.dispose();
    });

    testWidgets('screen reader: a disabled group reports disabled on each '
        'target', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          _group(
            [
              for (var i = 0; i < 5; i++)
                StratumAvatarGroupMember(name: 'Person $i', onPressed: () {}),
            ],
            maxAvatars: 3,
            onPressed: () {},
            disabled: true,
          ),
        ),
      );

      final targets = [
        for (final node in _semanticsNodes(tester))
          if (node.getSemanticsData().flagsCollection.isButton) node,
      ];
      expect(targets, hasLength(4));
      for (final node in targets) {
        expect(
          node.getSemanticsData().flagsCollection.isEnabled,
          Tristate.isFalse,
          reason: node.label,
        );
      }
      handle.dispose();
    });

    // No RED, proof only: the wrap already reads the ambient direction.
    for (final maxAvatars in const [null, 3]) {
      testWidgets('under right-to-left text the row runs right to left and '
          'the overflow button sits at the left end: maxAvatars $maxAvatars', (
        tester,
      ) async {
        await tester.pumpWidget(
          themedHost(
            SizedBox(
              width: _ringedSide + 3 * _step,
              child: _group(_members(8), maxAvatars: maxAvatars),
            ),
            theme: _light,
            textDirection: TextDirection.rtl,
          ),
        );

        final first = tester.getRect(_avatars.at(0));
        final second = tester.getRect(_avatars.at(1));
        final third = tester.getRect(_avatars.at(2));
        final button = tester.getRect(_overflowButton);
        expect(first.left, greaterThan(second.left));
        expect(second.left, greaterThan(third.left));
        expect(button.right, lessThan(third.right));
        expect(button.left, lessThan(third.left));
      });
    }

    testWidgets('text scale: the group renders at twice the text size with no '
        'overflow', (tester) async {
      await tester.pumpWidget(
        _host(_textScaled(2, _group(_members(8), maxAvatars: 3))),
      );

      expect(tester.takeException(), isNull);
    });

    for (final (name, customWidth, customHeight) in [
      ('a custom height between two steps', null, 38.0),
      ('a custom width that cuts members', 90.0, null),
    ]) {
      testWidgets('text scale: $name at twice the text size throws nothing '
          'and keeps the count size', (tester) async {
        Future<Size> countAt(double scale) async {
          await tester.pumpWidget(
            _host(
              _textScaled(
                scale,
                Align(
                  alignment: Alignment.topLeft,
                  child: _group(
                    _members(8),
                    maxAvatars: 3,
                    customWidth: customWidth,
                    customHeight: customHeight,
                  ),
                ),
              ),
            ),
          );
          return tester.getSize(find.textContaining('+'));
        }

        final plain = await countAt(1);
        final doubled = await countAt(2);

        expect(tester.takeException(), isNull);
        expect(doubled, plain);
        expect(find.textContaining('+'), findsOneWidget);
      });
    }

    testWidgets('the overflow count and the initials keep their size at twice '
        'the text size', (tester) async {
      Future<List<Size>> sizesAt(double scale) async {
        await tester.pumpWidget(
          _host(_textScaled(scale, _group(_members(8), maxAvatars: 3))),
        );
        return [
          tester.getSize(find.text('+5')),
          tester.getSize(
            find.descendant(of: _avatars.first, matching: find.byType(Text)),
          ),
          tester.getSize(_overflowButton),
        ];
      }

      final plain = await sizesAt(1);
      final doubled = await sizesAt(2);

      expect(doubled, plain);
    });

    testWidgets("contrast and labels: the members' labels and tap targets "
        'pass', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _pageHost(
          _group(
            [
              for (var i = 0; i < 8; i++)
                StratumAvatarGroupMember(name: 'Person $i', onPressed: () {}),
            ],
            maxAvatars: 3,
            onPressed: () {},
          ),
        ),
      );

      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    testWidgets("contrast and labels: exception, customStyle's overflow text "
        'color replaces the listed gap and then passes', (tester) async {
      Widget host({StratumAvatarGroupStyle? style}) =>
          _pageHost(_group(_members(8), maxAvatars: 3, customStyle: style));
      await tester.pumpWidget(host());
      expect(
        _textStyle(tester, '+5').color,
        isSameColorAs(_tokens.text.defaults.secondary),
      );

      await tester.pumpWidget(
        host(
          style: const StratumAvatarGroupStyle(overflowTextColor: _accessible),
        ),
      );
      await tester.pumpAndSettle();

      expect(_textStyle(tester, '+5').color, isSameColorAs(_accessible));
    });

    testWidgets('contrast in every theme: the exception takes the escape '
        'hatch in each bundled theme', (tester) async {
      for (final theme in _bundledThemes) {
        await tester.pumpWidget(
          _pageHost(
            _group(
              _members(8),
              maxAvatars: 3,
              customStyle: StratumAvatarGroupStyle(
                overflowTextColor: theme.color.text.defaults.primary,
              ),
            ),
            theme: theme,
          ),
        );
        await tester.pumpAndSettle();

        expect(
          _textStyle(tester, '+5').color,
          isSameColorAs(theme.color.text.defaults.primary),
          reason: theme.themeMode.name,
        );
      }
    });

    testWidgets('color-only meaning: under high contrast hover and press '
        'change no flag, label, or value', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _highContrastHost(_group(_members(8), maxAvatars: 3, onPressed: () {})),
      );
      final idle = _readings(tester);
      final idleFill = _fills(tester, _overflowButton);
      final at = tester.getCenter(_overflowButton);

      final mouse = await _hoverAt(tester, at);
      await tester.pumpAndSettle();
      final hovered = _readings(tester);
      final hoveredFill = _fills(tester, _overflowButton);
      await mouse.down(at);
      await tester.pumpAndSettle();
      final pressed = _readings(tester);
      final pressedFill = _fills(tester, _overflowButton);
      await mouse.up();
      await mouse.removePointer();

      expect(hoveredFill, isNot(idleFill));
      expect(pressedFill, isNot(hoveredFill));
      expect(hovered, idle);
      expect(pressed, idle);
      handle.dispose();
    });

    testWidgets('color-only meaning: under high contrast a disabled group '
        'carries the disabled flag and the dim, not a color alone', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _highContrastHost(
          _group(_members(8), maxAvatars: 3, onPressed: () {}, disabled: true),
        ),
      );
      await tester.pumpAndSettle();

      final group = _semanticsNodes(tester)
          .singleWhere((node) => node.label == '8 people');
      expect(group.flagsCollection.isEnabled, Tristate.isFalse);
      final members = group
          .debugListChildrenInOrder(DebugSemanticsDumpOrder.traversalOrder)
          .take(3);
      for (final node in members) {
        expect(node.flagsCollection.isEnabled, Tristate.isFalse);
      }
      for (var i = 0; i < 3; i++) {
        expect(_opacityOf(tester, _avatars.at(i)), lessThan(1));
      }
      handle.dispose();
    });

    testWidgets('color-only meaning: under high contrast a group with the '
        'overflow hidden still reads its count', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _highContrastHost(
          _group(_members(8), maxAvatars: 3, showOverflow: false),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('+5'), findsNothing);
      expect(find.bySemanticsLabel('Show 5 more people'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('the overflow text and border paint their tokens with no '
        'extra opacity', (tester) async {
      await tester.pumpWidget(_host(_group(_members(8), maxAvatars: 3)));
      await tester.pumpAndSettle();

      expect(
        _textStyle(tester, '+5').color,
        isSameColorAs(_tokens.text.defaults.secondary),
      );
      expect(
        tester.renderObject(_overflowButton),
        paints..drrect(color: _tokens.border.defaults.normal),
      );
      expect(_opacityOf(tester, _overflowButton), 1);
    });

    testWidgets('theme look: the ring and overflow fill follow the theme', (
      tester,
    ) async {
      final dark = defaultThemeSet.dark!;
      Future<(Color, Color)> looksIn(StratumThemeData theme) async {
        await tester.pumpWidget(
          themedHost(_group(_members(8), maxAvatars: 3), theme: theme),
        );
        await tester.pumpAndSettle();
        return (
          _fills(tester, _ringOf(_overflowButton)).first,
          _fills(tester, _overflowButton).first,
        );
      }

      final (lightRing, lightFill) = await looksIn(_light);
      final (darkRing, darkFill) = await looksIn(dark);

      expect(lightRing, isSameColorAs(_tokens.background.defaults.normal));
      expect(darkRing, isSameColorAs(dark.color.background.defaults.normal));
      expect(lightFill, isSameColorAs(_tokens.background.defaults.surface));
      expect(darkFill, isSameColorAs(dark.color.background.defaults.surface));
      expect(darkRing, isNot(isSameColorAs(lightRing)));
      expect(darkFill, isNot(isSameColorAs(lightFill)));
    });

    for (final maxAvatars in const [null, 3]) {
      testWidgets("custom size: the group's box equals a custom height "
          'between two steps: maxAvatars $maxAvatars', (tester) async {
        const between = 60.0;
        final lower = StratumAvatarGroupMetrics.of(WidgetSize.large);
        await tester.pumpWidget(
          _host(
            _group(_members(30), maxAvatars: maxAvatars, customHeight: between),
          ),
        );

        // The window holds 16 boxes of the custom height beside the button.
        expect(_mounted, findsNWidgets(maxAvatars ?? 16));

        expect(tester.getSize(find.byType(StratumAvatarGroup)).height, between);
        expect(
          tester.getSize(_ringOf(_avatars.first)),
          const Size.square(between),
        );
        expect(
          tester.getSize(_ringOf(_overflowButton)),
          const Size.square(between),
        );
        expect(
          tester.getSize(_avatars.first),
          Size.square(between - 2 * lower.ringWidth),
        );
        expect(
          tester.getSize(_overflowButton),
          Size.square(between - 2 * lower.ringWidth),
        );
      });
    }

    for (final maxAvatars in const [null, 5]) {
      testWidgets("custom size: the group's box equals a custom width, and the "
          'row mounts and shows only the members that fit it: maxAvatars '
          '$maxAvatars', (tester) async {
        final twoAndButton = _ringedSide + 2 * _step;
        await tester.pumpWidget(
          _host(
            Center(
              child: _group(
                _members(8),
                maxAvatars: maxAvatars,
                customWidth: twoAndButton,
              ),
            ),
          ),
        );

        expect(
          tester.getSize(find.byType(StratumAvatarGroup)).width,
          twoAndButton,
        );
        expect(_mounted, findsNWidgets(maxAvatars ?? 2));
        expect(_avatars, findsNWidgets(2));
        expect(find.text('+6'), findsOneWidget);
      });

      testWidgets('custom size: a custom width bounds the row in a parent of '
          'unbounded width: maxAvatars $maxAvatars', (tester) async {
        final twoAndButton = _ringedSide + 2 * _step;
        await tester.pumpWidget(
          _host(
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: _group(
                _members(8),
                maxAvatars: maxAvatars,
                customWidth: twoAndButton,
              ),
            ),
          ),
        );

        expect(tester.takeException(), isNull);
        expect(_avatars, findsNWidgets(2));
        expect(find.text('+6'), findsOneWidget);
      });

      testWidgets("custom size: a one-target row's box equals a custom width, "
          'its button at the leading edge: maxAvatars $maxAvatars', (
        tester,
      ) async {
        var pressed = 0;
        await tester.pumpWidget(
          _host(
            Center(
              child: _group(
                _members(3),
                maxAvatars: maxAvatars,
                size: WidgetSize.small,
                customWidth: 200,
                onPressed: () => pressed++,
              ),
            ),
          ),
        );
        final group = tester.getRect(find.byType(StratumAvatarGroup));
        final target = tester.getRect(find.byType(TapTargetPadding));

        expect(group.width, 200);
        expect(target.left, group.left);
        expect(target.width, lessThan(200));
        await tester.tap(_avatars.at(1));
        expect(pressed, 1);
      });

      testWidgets("custom size: a tight parent's width overrides a custom "
          'width: maxAvatars $maxAvatars', (tester) async {
        await tester.pumpWidget(
          _sized(
            300,
            _group(_members(3), maxAvatars: maxAvatars, customWidth: 100),
          ),
        );

        expect(tester.getSize(find.byType(StratumAvatarGroup)).width, 300);
        expect(_avatars, findsNWidgets(3));
      });
    }

    testWidgets('custom style: overflowTextColor shows', (tester) async {
      await tester.pumpWidget(
        _host(
          _group(
            _members(8),
            maxAvatars: 3,
            customStyle: const StratumAvatarGroupStyle(
              overflowTextColor: _accessible,
            ),
          ),
        ),
      );

      expect(_textStyle(tester, '+5').color, isSameColorAs(_accessible));
    });

    testWidgets('custom style: the app-wide style wins over the theme and '
        "the group's own customStyle wins over it", (tester) async {
      const appWide = StratumAvatarGroupStyle(overflowTextColor: _accessible);
      Widget host(StratumAvatarGroupStyle? style) => themedHost(
        StratumComponentDefaults(
          styles: const {},
          parts: const {StratumAvatarGroup: appWide},
          child: _group(_members(8), maxAvatars: 3, customStyle: style),
        ),
      );

      await tester.pumpWidget(host(null));
      expect(_textStyle(tester, '+5').color, isSameColorAs(_accessible));

      await tester.pumpWidget(
        host(const StratumAvatarGroupStyle(overflowTextColor: _own)),
      );
      expect(_textStyle(tester, '+5').color, isSameColorAs(_own));
    });

    testWidgets('custom style: a WidgetStyle registered under the group in '
        'the styles map throws', (tester) async {
      await tester.pumpWidget(
        themedHost(
          StratumComponentDefaults(
            styles: const {
              StratumAvatarGroup: WidgetStyle(backgroundColor: _accessible),
            },
            child: _group(_members(8), maxAvatars: 3),
          ),
        ),
      );

      expect(tester.takeException(), isA<FlutterError>());
    });

    for (final (customHeight, metrics) in [
      (4.0, null),
      (8.0, StratumAvatarGroupMetrics.of(_size).copyWith(ringWidth: 4)),
    ]) {
      testWidgets('a customHeight at or under twice its ring width fails a '
          'debug assertion naming it: $customHeight', (tester) async {
        await tester.pumpWidget(
          _host(
            _group(_members(2), customHeight: customHeight, metrics: metrics),
          ),
        );

        expect(
          tester.takeException(),
          isA<AssertionError>().having(
            (error) => '${error.message}',
            'message',
            allOf(contains('customHeight'), contains('ring width')),
          ),
        );
      });
    }

    testWidgets('a ring override that leaves each part under the minimum '
        'target makes the row one target', (tester) async {
      final handle = tester.ensureSemantics();
      var memberPressed = 0;
      var pressed = 0;
      await tester.pumpWidget(
        _host(
          _group(
            [
              for (var i = 0; i < 3; i++)
                StratumAvatarGroupMember(
                  name: 'Person $i',
                  onPressed: () => memberPressed++,
                ),
            ],
            customHeight: 36,
            metrics: StratumAvatarGroupMetrics.of(WidgetSize.medium)
                .copyWith(ringWidth: 8),
            onPressed: () => pressed++,
          ),
        ),
      );

      expect(tester.getSize(_avatars.first), const Size.square(20));
      await tester.tap(_avatars.at(1));
      expect(memberPressed, 0);
      expect(pressed, 1);
      final buttons = [
        for (final node in _semanticsNodes(tester))
          if (node.getSemanticsData().flagsCollection.isButton) node,
      ];
      expect([for (final node in buttons) node.label], ['3 people']);
      handle.dispose();
    });

    testWidgets('an overlap override that leaves each member a strip under '
        'the minimum target makes the row one target', (tester) async {
      var memberPressed = 0;
      var pressed = 0;
      await tester.pumpWidget(
        _host(
          _group(
            [
              for (var i = 0; i < 8; i++)
                StratumAvatarGroupMember(
                  name: 'Person $i',
                  onPressed: () => memberPressed++,
                ),
            ],
            metrics: StratumAvatarGroupMetrics.of(WidgetSize.medium)
                .copyWith(gap: -20),
            onPressed: () => pressed++,
          ),
        ),
      );

      // The visible strip of the second member, left of the next ring.
      await tester.tapAt(
        tester.getTopLeft(_avatars.at(1)) + const Offset(6, 16),
      );
      await tester.tap(_overflowButton);
      expect(memberPressed, 0);
      expect(pressed, 2);
      expect(
        tester.widget<StratumAvatarOverflowButton>(_overflowButton).onPressed,
        isNull,
      );
    });

    testWidgets('a small row stays one target when an overlap override leaves '
        'each strip above the minimum target', (tester) async {
      var memberPressed = 0;
      var pressed = 0;
      await tester.pumpWidget(
        _host(
          _group(
            [
              for (var i = 0; i < 3; i++)
                StratumAvatarGroupMember(
                  name: 'Person $i',
                  onPressed: () => memberPressed++,
                ),
            ],
            size: WidgetSize.small,
            metrics: StratumAvatarGroupMetrics.of(WidgetSize.small)
                .copyWith(gap: -1),
            onPressed: () => pressed++,
          ),
        ),
      );

      await tester.tap(_avatars.at(1));
      expect(memberPressed, 0);
      expect(pressed, 1);
    });

    for (final (name, metrics, customHeight) in [
      ('step', null, null),
      (
        'ring override',
        StratumAvatarGroupMetrics.of(_size).copyWith(ringWidth: 8),
        36.0,
      ),
      (
        'overlap override',
        StratumAvatarGroupMetrics.of(_size).copyWith(gap: -20),
        null,
      ),
    ]) {
      testWidgets('the group never makes the overflow button pressable under '
          'the minimum target: $name', (tester) async {
        for (final size in WidgetSize.values) {
          await tester.pumpWidget(
            _host(
              _group(
                _members(8),
                size: size,
                metrics: metrics,
                customHeight: customHeight,
                onPressed: () {},
              ),
            ),
          );
          final button = tester.widget<StratumAvatarOverflowButton>(
            _overflowButton,
          );

          expect(
            button.onPressed == null ||
                tester.getSize(_overflowButton).shortestSide >= 24,
            isTrue,
            reason: size.name,
          );
        }
      });
    }

    testWidgets('mouse cursor: a mouse on a pressable member and on the '
        'overflow button shows the enabled tap cursor, the '
        'forbidden cursor while the group is disabled', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      Widget group({required bool disabled}) => _host(
        withCursorSentinel(
          _group(
            [
              for (var i = 0; i < 8; i++)
                StratumAvatarGroupMember(name: 'Person $i', onPressed: () {}),
            ],
            maxAvatars: 3,
            onPressed: () {},
            disabled: disabled,
          ),
        ),
      );
      final targets = {
        'member': () => tester.getCenter(_avatars.last),
        'overflow button': () => tester.getCenter(_overflowButton),
      };

      await tester.pumpWidget(group(disabled: false));
      for (final MapEntry(:key, :value) in targets.entries) {
        expect(await cursorAt(tester, value()), enabledTapCursor, reason: key);
      }

      await tester.pumpWidget(group(disabled: true));
      await tester.pumpAndSettle();
      for (final MapEntry(:key, :value) in targets.entries) {
        expect(
          await cursorAt(tester, value()),
          SystemMouseCursors.forbidden,
          reason: key,
        );
      }
    });

    testWidgets('mouse cursor: a mouse on a one-target row shows the enabled '
        'tap cursor, the forbidden cursor while the group is '
        'disabled', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      for (final (disabled, cursor) in [
        (false, enabledTapCursor),
        (true, SystemMouseCursors.forbidden),
      ]) {
        await tester.pumpWidget(
          _host(
            withCursorSentinel(
              _group(
                _members(8),
                size: WidgetSize.small,
                onPressed: () {},
                disabled: disabled,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          await cursorAt(tester, tester.getCenter(_avatars.first)),
          cursor,
          reason: 'disabled: $disabled',
        );
      }
    });
  });
}

/// [child] under a text scale of [factor].
Widget _textScaled(double factor, Widget child) => Builder(
  builder: (context) => MediaQuery(
    data: MediaQuery.of(context)
        .copyWith(textScaler: TextScaler.linear(factor)),
    child: child,
  ),
);

/// The opacity [part] paints at: its own fade, which the component builds
/// inside itself, times every fade above it.
double _opacityOf(WidgetTester tester, Finder part) {
  final own = find.descendant(of: part, matching: find.byType(AnimatedOpacity));
  var opacity = (own.evaluate().first.widget as AnimatedOpacity).opacity;
  for (final element
      in find
          .ancestor(of: part, matching: find.byType(AnimatedOpacity))
          .evaluate()) {
    opacity *= (element.widget as AnimatedOpacity).opacity;
  }
  return opacity;
}

/// Every opacity below 1 that [part] paints under: its own fades and every
/// fade above it.
List<double> _fadesAround(Finder part) => [
  ..._fadesAbove(part),
  for (final element
      in find
          .descendant(of: part, matching: find.byType(AnimatedOpacity))
          .evaluate())
    (element.widget as AnimatedOpacity).opacity,
].where((opacity) => opacity < 1).toList();

/// Every opacity below 1 among the fades above [part].
List<double> _fadesAbove(Finder part) => [
  for (final element
      in find
          .ancestor(of: part, matching: find.byType(AnimatedOpacity))
          .evaluate())
    (element.widget as AnimatedOpacity).opacity,
].where((opacity) => opacity < 1).toList();
