import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/kit/variants_grid.dart';

import '../support/catalog_theme.dart';

const _window = Size(390, 844);

Future<void> _pump(
  WidgetTester tester,
  List<VariantSection> sections,
  void Function(BuildContext context)? onBuild,
) async {
  tester.view.physicalSize = _window;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final themes = await loadDefaultThemeSet();
  await tester.pumpWidget(
    MaterialApp(
      home: StratumThemeApplication(
        themes: themes,
        themeMode: ThemeMode.light,
        child: Builder(
          builder: (context) {
            onBuild?.call(context);
            return Scaffold(body: VariantsGrid(sections: sections));
          },
        ),
      ),
    ),
  );
}

VariantCell _cell(String caption, {bool onColor = false}) => VariantCell(
  caption: caption,
  onColor: onColor,
  child: SizedBox(key: Key('cell-$caption'), width: 20, height: 24),
);

void main() {
  testWidgets('each section shows its title above its cells, each cell '
      'captioned under it', (tester) async {
    await _pump(tester, [
      VariantSection(title: 'Variant', cells: [_cell('filled'), _cell('soft')]),
      VariantSection(title: 'Size', cells: [_cell('small')]),
    ], null);

    final title = tester.getTopLeft(find.text('Variant')).dy;
    expect(
      title,
      lessThan(tester.getTopLeft(find.byKey(const Key('cell-filled'))).dy),
    );
    expect(find.text('Size'), findsOneWidget);
    for (final caption in ['filled', 'soft', 'small']) {
      expect(
        tester.getTopLeft(find.text(caption)).dy,
        greaterThanOrEqualTo(
          tester.getBottomLeft(find.byKey(Key('cell-$caption'))).dy,
        ),
      );
    }
  });

  testWidgets('cells that pass the window width wrap onto the next line with '
      'no overflow', (tester) async {
    await _pump(tester, [
      VariantSection(
        title: 'Many',
        cells: [for (var i = 0; i < 15; i++) _cell('value $i')],
      ),
    ], null);

    expect(tester.takeException(), isNull);
    expect(
      tester.getTopLeft(find.byKey(const Key('cell-value 14'))).dy,
      greaterThan(
        tester.getBottomLeft(find.byKey(const Key('cell-value 0'))).dy,
      ),
    );
  });

  testWidgets('a cell flagged on-color paints the brand surface behind it and '
      'a plain cell does not', (tester) async {
    late StratumTheme theme;
    await _pump(tester, [
      VariantSection(
        title: 'Look',
        cells: [_cell('plain'), _cell('white', onColor: true)],
      ),
    ], (context) => theme = context.theme);

    Color? surfaceOf(String caption) => tester
        .widget<ContainerLayout>(
          find
              .ancestor(
                of: find.byKey(Key('cell-$caption')),
                matching: find.byType(ContainerLayout),
              )
              .first,
        )
        .style
        ?.backgroundColor;

    expect(surfaceOf('white'), theme.color.brand.normal);
    expect(
      find.ancestor(
        of: find.byKey(const Key('cell-plain')),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is ContainerLayout &&
              widget.style?.backgroundColor == theme.color.brand.normal,
        ),
      ),
      findsNothing,
    );
  });

  testWidgets('onBrandSurface wraps a child in the brand surface', (
    tester,
  ) async {
    late StratumTheme theme;
    final themes = await loadDefaultThemeSet();
    await tester.pumpWidget(
      MaterialApp(
        home: StratumThemeApplication(
          themes: themes,
          themeMode: ThemeMode.light,
          child: Builder(
            builder: (context) {
              theme = context.theme;
              return onBrandSurface(context, const SizedBox(key: Key('kid')));
            },
          ),
        ),
      ),
    );

    final surface = tester.widget<ContainerLayout>(
      find.ancestor(
        of: find.byKey(const Key('kid')),
        matching: find.byType(ContainerLayout),
      ),
    );
    expect(surface.style?.backgroundColor, theme.color.brand.normal);
  });

  testWidgets('a section flagged on-color paints the brand surface behind '
      'every cell', (tester) async {
    late StratumTheme theme;
    await _pump(tester, [
      VariantSection(
        title: 'Look',
        onColor: true,
        cells: [_cell('a'), _cell('b')],
      ),
    ], (context) => theme = context.theme);

    for (final caption in ['a', 'b']) {
      expect(
        find.ancestor(
          of: find.byKey(Key('cell-$caption')),
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is ContainerLayout &&
                widget.style?.backgroundColor == theme.color.brand.normal,
          ),
        ),
        findsOneWidget,
      );
    }
  });

  testWidgets('the heading and caption use their theme text styles', (
    tester,
  ) async {
    late TextStyle heading;
    late TextStyle caption;
    await _pump(
      tester,
      [
        VariantSection(title: 'Variant', cells: [_cell('filled')]),
      ],
      (context) {
        heading = StratumTextStyle.header.s20.build(context);
        caption = StratumTextStyle.body.s12.colorTertiary.build(context);
      },
    );

    expect(tester.widget<Text>(find.text('Variant')).style, heading);
    expect(tester.widget<Text>(find.text('filled')).style, caption);
  });

  testWidgets('the sections scroll when they pass the window height', (
    tester,
  ) async {
    await _pump(tester, [
      VariantSection(title: 'Variant', cells: [_cell('filled')]),
    ], null);

    expect(
      find.ancestor(
        of: find.byKey(const Key('cell-filled')),
        matching: find.byType(Scrollable),
      ),
      findsOneWidget,
    );
  });

  testWidgets('a section title is a heading for a screen reader', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    try {
      await _pump(tester, [
        VariantSection(title: 'Variant', cells: [_cell('filled')]),
      ], null);

      expect(
        tester.getSemantics(find.text('Variant')),
        isSemantics(isHeader: true),
      );
    } finally {
      handle.dispose();
    }
  });
}
