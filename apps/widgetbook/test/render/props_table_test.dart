// ignore: deprecated_member_use
import 'package:flutter/material.dart' as sdk;
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/kit/docs/props_doc_block.dart';
import 'package:stratum_ui_widgetbook/kit/preset.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/knob_probe.dart';

// 22 characters leave the Description column of a `DataTable` narrower than
// its heading at 390 px in the catalog's fonts.
final _longValue = 'x' * 22;
const _longDescription =
    'Describes what this prop does, in a sentence long enough that it has '
    'to wrap onto several lines on a narrow screen.';

/// A string arg that carries the description Widgetbook reads from it.
class _DescribedArg extends StringArg {
  _DescribedArg(super.value, {super.name, required this.text});

  final String text;

  @override
  String? get description => text;
}

Widget _pane(
  List<Arg<dynamic>> args, {
  required double width,
  Locale locale = const Locale('en'),
  Widget? block,
}) => probeApp(
  locale: locale,
  child: sdk.Theme(
    data: sdk.ThemeData(),
    child: Align(
      alignment: AlignmentDirectional.topStart,
      child: SizedBox(
        width: width,
        child: SingleChildScrollView(child: block ?? PropsDocBlock(args: args)),
      ),
    ),
  ),
);

void main() {
  testWidgets('a long value and description wrap at 390 px, with no overflow', (
    tester,
  ) async {
    await tester.pumpWidget(
      _pane([
        _DescribedArg(_longValue, name: 'label', text: _longDescription),
      ], width: 390),
    );

    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.text(_longDescription)).width, lessThan(390));
    expect(tester.getSize(find.text(_longValue)).width, lessThan(390));
  });

  testWidgets('the columns sit where the upstream table puts them at 800 px', (
    tester,
  ) async {
    final args = <Arg<dynamic>>[
      _DescribedArg('true', name: 'enabled', text: 'Whether it reacts.'),
    ];
    Future<List<double>> offsets(Widget block) async {
      await tester.pumpWidget(_pane(args, width: 800, block: block));
      return [
        for (final heading in ['Name', 'Value', 'Description'])
          tester.getTopLeft(find.text(heading)).dx,
      ];
    }

    final upstream = await offsets(ArgsDocBlock(args: args));
    final catalog = await offsets(PropsDocBlock(args: args));

    for (var i = 0; i < upstream.length; i++) {
      expect(catalog[i], closeTo(upstream[i], 0.5), reason: 'column $i');
    }
  });

  testWidgets('the headings read in the toolbar language', (tester) async {
    await tester.pumpWidget(
      _pane(
        [_DescribedArg('v', name: 'n', text: 'd')],
        width: 800,
        locale: const Locale('th'),
      ),
    );

    expect(find.text('ชื่อ'), findsOneWidget);
    expect(find.text('ค่า'), findsOneWidget);
    expect(find.text('คำอธิบาย'), findsOneWidget);
  });

  testWidgets('each column heading reads as a header to a screen reader', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _pane([_DescribedArg('v', name: 'n', text: 'd')], width: 800),
    );

    for (final heading in ['Name', 'Value', 'Description']) {
      expect(
        tester.getSemantics(find.text(heading)),
        matchesSemantics(label: heading, isHeader: true),
      );
    }
    handle.dispose();
  });

  testWidgets('a preset prop shows its name in the Value column', (
    tester,
  ) async {
    final knob = presetKnob<String>('style', [
      Preset('Filled', (_) => 'filled'),
    ]);

    await tester.pumpWidget(_pane([knob], width: 800));

    expect(find.text('Filled'), findsOneWidget);
  });
}
