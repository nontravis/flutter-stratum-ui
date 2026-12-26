import 'package:flutter/semantics.dart'
    show DebugSemanticsDumpOrder, SemanticsProperties;
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/interaction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_row_split.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

const _rowKey = Key('row');
const _controlKey = Key('control');
const _lineKey = Key('line');
const _contentKey = Key('content');

const double _rowWidth = 200;
const double _controlWidth = 46;
const double _lineWidth = 1;
const double _sideHeight = 20;
const _minimumTarget = Size(48, 48);

/// Where the control stands: first or last, in both directions.
enum _Place {
  first(controlAtEnd: false, textDirection: TextDirection.ltr),
  last(controlAtEnd: true, textDirection: TextDirection.ltr),
  firstRightToLeft(controlAtEnd: false, textDirection: TextDirection.rtl),
  lastRightToLeft(controlAtEnd: true, textDirection: TextDirection.rtl);

  new({required this.controlAtEnd, required this.textDirection});

  final bool controlAtEnd;
  final TextDirection textDirection;

  bool get isControlOnLeft =>
      controlAtEnd == (textDirection == TextDirection.rtl);
}

void main() {
  /// The sides the last tap ran.
  final tapped = <Key>[];

  Widget split({
    _Place place = _Place.first,
    double controlWidth = _controlWidth,
    double controlHeight = _sideHeight,
    Widget content = const SizedBox(height: _sideHeight),
  }) => MenuRowSplit(
    key: _rowKey,
    controlAtEnd: place.controlAtEnd,
    minimumTarget: _minimumTarget,
    control: ContainerLayout(
      key: _controlKey,
      style: WidgetStyle(width: controlWidth, height: controlHeight),
      interaction: Interaction(
        onTap: () => tapped.add(_controlKey),
        tapTargetSize: TapTargetSize.hitOnly,
      ),
      semantics: const SemanticsProperties(label: 'control'),
    ),
    line: const ContainerLayout(
      key: _lineKey,
      style: WidgetStyle(width: _lineWidth, height: double.infinity),
    ),
    content: ContainerLayout(
      key: _contentKey,
      interaction: Interaction(
        onTap: () => tapped.add(_contentKey),
        tapTargetSize: TapTargetSize.shrinkWrap,
      ),
      semantics: const SemanticsProperties(label: 'content'),
      child: content,
    ),
  );

  Future<void> pumpSplit(
    WidgetTester tester, {
    _Place place = _Place.first,
    double width = _rowWidth,
    double controlWidth = _controlWidth,
    double controlHeight = _sideHeight,
    double contentHeight = _sideHeight,
  }) => tester.pumpWidget(
    themedHost(
      SizedBox(
        width: width,
        child: split(
          place: place,
          controlWidth: controlWidth,
          controlHeight: controlHeight,
          content: SizedBox(height: contentHeight),
        ),
      ),
      textDirection: place.textDirection,
    ),
  );

  /// Taps [fromEdge] px in from the row's edge at the control's side, and
  /// returns the sides that ran.
  Future<List<Key>> tapFromEdge(
    WidgetTester tester,
    double fromEdge, {
    _Place place = _Place.first,
    double? y,
  }) async {
    tapped.clear();
    final row = tester.getRect(find.byKey(_rowKey));
    await tester.tapAt(
      Offset(
        place.isControlOnLeft ? row.left + fromEdge : row.right - fromEdge,
        y ?? row.center.dy,
      ),
    );
    await tester.pumpAndSettle();
    return [...tapped];
  }

  const onControl = [_controlKey];
  const onContent = [_contentKey];

  /// The rect a screen reader gets for [label], in the space of the test view.
  Rect semanticRect(WidgetTester tester, String label) {
    var node = tester.getSemantics(find.bySemanticsLabel(label));
    var rect = node.rect;
    while (true) {
      final transform = node.transform;
      if (transform != null) rect = MatrixUtils.transformRect(transform, rect);
      final parent = node.parent;
      if (parent == null) break;
      node = parent;
    }
    final scale = tester.view.devicePixelRatio;
    return Rect.fromLTRB(
      rect.left / scale,
      rect.top / scale,
      rect.right / scale,
      rect.bottom / scale,
    );
  }

  testWidgets('gives both sides and the line the height of the taller side', (
    tester,
  ) async {
    for (final (controlHeight, contentHeight) in [(30.0, 20.0), (20.0, 50.0)]) {
      await pumpSplit(
        tester,
        controlHeight: controlHeight,
        contentHeight: contentHeight,
      );
      final row = tester.getRect(find.byKey(_rowKey));
      expect(
        row.height,
        controlHeight > contentHeight ? controlHeight : contentHeight,
      );
      for (final key in [_controlKey, _lineKey, _contentKey]) {
        final side = tester.getRect(find.byKey(key));
        expect((side.top, side.bottom), (row.top, row.bottom), reason: '$key');
      }
    }
  });

  testWidgets('follows a control that alone changes its size', (tester) async {
    await pumpSplit(tester);
    await pumpSplit(tester, controlWidth: 60, controlHeight: 30);
    // The control's box takes its new style in a later frame, on its own.
    await tester.pumpAndSettle();

    final row = tester.getRect(find.byKey(_rowKey));
    expect(row.height, 30);
    expect(tester.getRect(find.byKey(_lineKey)).left, row.left + 60);
  });

  testWidgets(
    'puts the control first, or last with controlAtEnd, and mirrors both '
    'right to left',
    (tester) async {
      for (final place in _Place.values) {
        await pumpSplit(tester, place: place);
        final row = tester.getRect(find.byKey(_rowKey));
        List<double> edgesOf(Key key) {
          final rect = tester.getRect(find.byKey(key));
          return place.isControlOnLeft
              ? [rect.left - row.left, rect.right - row.left]
              : [row.right - rect.right, row.right - rect.left];
        }

        expect(edgesOf(_controlKey), [0, 46], reason: place.name);
        expect(edgesOf(_lineKey), [46, 47], reason: place.name);
        expect(edgesOf(_contentKey), [47, 200], reason: place.name);
      }
    },
  );

  for (final place in _Place.values) {
    group(place.name, () {
      testWidgets(
        'target size: a control narrower than the minimum takes taps up to '
        'it, inside the row',
        (tester) async {
          await pumpSplit(tester, place: place);
          final row = tester.getRect(find.byKey(_rowKey));

          expect(await tapFromEdge(tester, 47.5, place: place), onControl);
          expect(await tapFromEdge(tester, 48.5, place: place), onContent);
          expect(await tapFromEdge(tester, -1, place: place), isEmpty);
          for (final y in [row.top - 1, row.bottom + 1]) {
            expect(await tapFromEdge(tester, 10, place: place, y: y), isEmpty);
          }
        },
      );

      testWidgets(
        'target size: a screen reader gets the control as wide as its tap '
        'area, while its box keeps its drawn width',
        (tester) async {
          final semantics = tester.ensureSemantics();
          await pumpSplit(tester, place: place);
          final row = tester.getRect(find.byKey(_rowKey));

          expect(
            semanticRect(tester, 'control'),
            Rect.fromLTRB(
              place.isControlOnLeft ? row.left : row.right - 48,
              row.top,
              place.isControlOnLeft ? row.left + 48 : row.right,
              row.bottom,
            ),
          );
          expect(tester.getSize(find.byKey(_controlKey)).width, 46);
          semantics.dispose();
        },
      );
    });
  }

  testWidgets(
    'target size: a control wider than the minimum takes no tap past the line',
    (tester) async {
      await pumpSplit(tester, controlWidth: 60);

      expect(await tapFromEdge(tester, 59.5), onControl);
      expect(await tapFromEdge(tester, 61.5), onContent);
    },
  );

  testWidgets(
    'target size: on a narrow row the control gives up its growth before the '
    'content falls below the minimum',
    (tester) async {
      final semantics = tester.ensureSemantics();
      double controlTarget() => semanticRect(tester, 'control').width;

      await pumpSplit(tester, controlWidth: 20);
      expect(controlTarget(), 48);

      await pumpSplit(tester, controlWidth: 20, width: 80);
      expect(await tapFromEdge(tester, 31.5), onControl);
      expect(await tapFromEdge(tester, 32.5), onContent);
      expect(controlTarget(), 32);

      // Too narrow for the content's minimum beside the control and the line.
      await pumpSplit(tester, controlWidth: 20, width: 60);
      expect(await tapFromEdge(tester, 20.5), onControl);
      expect(await tapFromEdge(tester, 21.5), onContent);
      semantics.dispose();
    },
  );

  testWidgets('gives a press on the line to the control alone', (tester) async {
    await pumpSplit(tester, controlWidth: 60);

    expect(await tapFromEdge(tester, 60.5), onControl);
  });

  testWidgets(
    'answers intrinsic sizes, so a menu that hugs its rows can hold it',
    (tester) async {
      const text = Text('aaa aaa', style: TextStyle(fontSize: 20, height: 1));
      await tester.pumpWidget(
        themedHost(IntrinsicWidth(child: split(content: text))),
      );
      final textWidth = tester.getSize(find.byType(Text)).width;
      expect(
        tester.getSize(find.byKey(_rowKey)),
        Size(_controlWidth + _lineWidth + textWidth, 20),
      );

      // Room for one word a line.
      await tester.pumpWidget(
        themedHost(
          SizedBox(
            width: _controlWidth + _lineWidth + textWidth - 1,
            child: IntrinsicHeight(child: split(content: text)),
          ),
        ),
      );
      expect(tester.getSize(find.byKey(_rowKey)).height, 40);
    },
  );

  testWidgets(
    'gives a screen reader the control where its tap area overlaps the content',
    (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpSplit(tester);
      final control = tester.getSemantics(find.bySemanticsLabel('control'));
      final content = tester.getSemantics(find.bySemanticsLabel('content'));
      expect(
        semanticRect(
          tester,
          'control',
        ).overlaps(semanticRect(tester, 'content')),
        isTrue,
      );

      // The last of the siblings is the first one a touch finds.
      final siblings = control.parent!.debugListChildrenInOrder(
        DebugSemanticsDumpOrder.inverseHitTest,
      );
      expect(siblings, [content, control]);
      semantics.dispose();
    },
  );

  testWidgets('answers the baseline of the content, laid out or dry', (
    tester,
  ) async {
    const baselinePlace = 100.0;
    await tester.pumpWidget(
      themedHost(
        SizedBox(
          width: _rowWidth,
          child: Baseline(
            baseline: baselinePlace,
            baselineType: TextBaseline.alphabetic,
            child: split(
              controlHeight: 60,
              // Centered, so its baseline moves with the height it is given.
              content: const Center(
                heightFactor: 1,
                child: Text('a', style: TextStyle(fontSize: 20, height: 1)),
              ),
            ),
          ),
        ),
      ),
    );
    final row = tester.renderObject<RenderBox>(find.byKey(_rowKey));
    final text = tester.renderObject<RenderBox>(find.byType(RichText));
    final fromRowTop =
        text.localToGlobal(Offset.zero, ancestor: row).dy +
        text.getDryBaseline(text.constraints, TextBaseline.alphabetic)!;

    final rowTop =
        tester.getTopLeft(find.byKey(_rowKey)).dy -
        tester.getTopLeft(find.byType(Baseline)).dy;
    expect(rowTop + fromRowTop, baselinePlace);
    expect(
      row.getDryBaseline(row.constraints, TextBaseline.alphabetic),
      fromRowTop,
    );
  });
}
