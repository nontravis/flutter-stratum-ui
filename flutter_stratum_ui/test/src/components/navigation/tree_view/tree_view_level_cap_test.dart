import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tree_view/stratum_tree_expand_button_mode.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tree_view/stratum_tree_node.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tree_view/tree_level_space.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tree_view/tree_view.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tree_view/tree_view_row.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/typography/typography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:yaml/yaml.dart';

import '../../common/fakes/fake_stratum_theme.dart';

const _desktop = TargetPlatformVariant(<TargetPlatform>{TargetPlatform.macOS});

/// The text the level cap measures to keep some of a label in view.
const _capText = 'mmm';

const _deepest = 7;

StratumTreeNode _folder(int level) => StratumTreeNode(
  id: 'n$level',
  label: 'Level $level',
  icon: const SizedBox.expand(),
  trailingCaption: '12',
  children: level == _deepest ? const [] : [_folder(level + 1)],
);

/// The fake theme with every type drawn in one family at weight 400, and
/// [letterSpacing] on the 16 px body size.
StratumThemeData _spacedTheme(double letterSpacing) {
  const type = '{ weight: 400, sizes: { s12: { spaceHeight: 4 } } }';
  final document = loadYaml('''
typography:
  fonts:
    plain: { family: Plain }
  families:
    default:
      header: plain
      paragraph: plain
      body: plain
      table: plain
      number: plain
      code: plain
      mono: plain
  types:
    header: $type
    paragraph: $type
    number: $type
    code: $type
    body: { weight: 400, sizes: { s14: { spaceHeight: 4 }, s16: { spaceHeight: 4, letterSpacing: $letterSpacing } } }
''') as YamlMap;
  return fakeStratumTheme(
    typography: StratumTypography.fromYaml(document['typography'] as YamlMap),
  );
}

Widget _tree({
  StratumThemeData? theme,
  double textScale = 1,
  double width = 360,
  StratumTreeExpandButtonMode mode = StratumTreeExpandButtonMode.onHover,
}) => themedHost(
  Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(textScale)),
      child: SizedBox(
        width: width,
        height: 640,
        child: StratumTreeView(
          nodes: [_folder(0)],
          expandedIds: {
            for (var level = 0; level < _deepest; level++) 'n$level',
          },
          size: WidgetSize.large,
          showExpandButton: mode,
        ),
      ),
    ),
  ),
  theme: theme ?? fakeTheme,
);

double _indent(WidgetTester tester) => tester
    .getSize(
      find.descendant(
        of: find.ancestor(
          of: find.text('Level $_deepest'),
          matching: find.byType(TreeViewRow),
        ),
        matching: find.byType(TreeLevelSpace),
      ),
    )
    .width;

/// Counts the measures of the level cap, seen through the painters the
/// framework reports as it creates them.
int Function() _countMeasures() {
  var measures = 0;
  void count(ObjectEvent event) {
    final object = event.object;
    if (event is ObjectCreated &&
        object is TextPainter &&
        object.text?.toPlainText() == _capText) {
      measures++;
    }
  }

  FlutterMemoryAllocations.instance.addListener(count);
  addTearDown(() => FlutterMemoryAllocations.instance.removeListener(count));
  return () => measures;
}

Future<void> _loadFont(WidgetTester tester) async {
  await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
    SystemChannels.system.name,
    SystemChannels.system.codec.encodeMessage({'type': 'fontsChange'}),
    null,
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a rebuild with nothing changed measures no level cap', (
    tester,
  ) async {
    final measures = _countMeasures();
    await tester.pumpWidget(_tree());
    expect(measures(), 1);

    await tester.pumpWidget(_tree());

    expect(measures(), 1);
  }, variant: _desktop);

  testWidgets('a font that finishes loading measures the level cap again', (
    tester,
  ) async {
    final measures = _countMeasures();
    await tester.pumpWidget(_tree());

    await _loadFont(tester);

    expect(measures(), 2);
  }, variant: _desktop);

  testWidgets('a font that loads after the tree is gone reaches nothing', (
    tester,
  ) async {
    await tester.pumpWidget(_tree());
    await tester.pumpWidget(const SizedBox.shrink());

    await _loadFont(tester);

    expect(tester.takeException(), isNull);
  }, variant: _desktop);

  for (final (change, before, after)
      in <(String, ValueGetter<Widget>, ValueGetter<Widget>)>[
        (
          'the text style of the theme',
          () => _tree(theme: _spacedTheme(0)),
          () => _tree(theme: _spacedTheme(40)),
        ),
        ('the text scale', _tree, () => _tree(textScale: 2)),
        ('the row width', _tree, () => _tree(width: 280)),
        (
          'the expand button mode',
          _tree,
          () => _tree(mode: StratumTreeExpandButtonMode.always),
        ),
      ]) {
    testWidgets('a change of $change gives the level cap of a fresh tree', (
      tester,
    ) async {
      await tester.pumpWidget(after());
      await tester.pumpAndSettle();
      final fresh = _indent(tester);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(before());
      await tester.pumpAndSettle();
      expect(_indent(tester), isNot(fresh));

      await tester.pumpWidget(after());
      await tester.pumpAndSettle();

      expect(_indent(tester), fresh);
    }, variant: _desktop);
  }
}
