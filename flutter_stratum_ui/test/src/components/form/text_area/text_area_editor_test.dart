import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/form/text_area/text_area_editor.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/rendered_pixels.dart';

const _width = 200.0;
const _height = 100.0;
const _padLeft = 16.0;
const _padTop = 10.0;
const _padRight = 16.0;
const _padBottom = 14.0;

final String _manyLines = List.generate(40, (i) => 'line $i').join('\n');

const _background = Color(0xFFFFFFFF);

/// A pixel darker than this red level is ink; lighter is the background or the
/// anti-aliased fringe of a glyph edge.
const _inkLevel = 127;

final GlobalKey _boundaryKey = GlobalKey();

Finder get _editable => find.byType(EditableText);

Widget _editor(TextEditingController controller, FocusNode focusNode) =>
    themedHost(
      Overlay.wrap(
        child: Center(
          child: RepaintBoundary(
            key: _boundaryKey,
            child: SizedBox(
              width: _width,
              height: _height,
              child: ColoredBox(
                color: _background,
                child: StratumTextAreaEditor(
                  controller: controller,
                  focusNode: focusNode,
                  textStyle: StratumTextStyle.paragraph.s16,
                  expands: true,
                  textPadding: const EdgeInsetsDirectional.fromSTEB(
                    _padLeft,
                    _padTop,
                    _padRight,
                    _padBottom,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

/// Mounts the editor with many lines and returns its scroll position.
Future<ScrollPosition> _pumpOverflowing(WidgetTester tester) async {
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetDevicePixelRatio);
  final controller = TextEditingController(text: _manyLines);
  final focusNode = FocusNode();
  addTearDown(controller.dispose);
  addTearDown(focusNode.dispose);
  await tester.pumpWidget(_editor(controller, focusNode));
  await tester.pump();
  return tester
      .state<ScrollableState>(
        find.descendant(of: _editable, matching: find.byType(Scrollable)),
      )
      .position;
}

Future<RenderedPixels> _pixels(WidgetTester tester) =>
    pixelsOf(tester, find.byKey(_boundaryKey));

/// How many rows in [fromRow] up to [toRow] paint any ink between the columns
/// [fromColumn] and [toColumn].
int _inkRows(
  RenderedPixels pixels, {
  required int fromRow,
  required int toRow,
  int fromColumn = 0,
  int? toColumn,
}) {
  final end = toColumn ?? pixels.width;
  var rows = 0;
  for (var y = fromRow; y < toRow; y++) {
    for (var x = fromColumn; x < end; x++) {
      final at = (y * pixels.width + x) * 4;
      final pixel = pixels.rgba;
      final isBackground = pixel[at] > _inkLevel;
      if (!isBackground) {
        rows++;
        break;
      }
    }
  }
  return rows;
}

/// Puts the caret at [offset] as a key press would, and lets the editor scroll.
Future<void> _moveCaret(WidgetTester tester, int offset) async {
  tester
      .state<EditableTextState>(_editable)
      .userUpdateTextEditingValue(
        TextEditingValue(
          text: _manyLines,
          selection: TextSelection.collapsed(offset: offset),
        ),
        SelectionChangedCause.keyboard,
      );
  await tester.pumpAndSettle();
}

void main() {
  group('StratumTextAreaEditor', () {
    testWidgets('scrolling: at rest the first line starts below the top '
        'padding', (tester) async {
      final position = await _pumpOverflowing(tester);
      final pixels = await _pixels(tester);

      expect(position.pixels, 0);
      expect(_inkRows(pixels, fromRow: 0, toRow: _padTop.toInt()), 0);
      expect(
        _inkRows(pixels, fromRow: _padTop.toInt(), toRow: _padTop.toInt() + 24),
        greaterThan(0),
      );
    });

    testWidgets('scrolling: scrolled text reaches the box edge at the top '
        'instead of stopping at the padding', (tester) async {
      final position = await _pumpOverflowing(tester);
      position.jumpTo(position.maxScrollExtent);
      await tester.pump();
      final pixels = await _pixels(tester);

      expect(
        _inkRows(pixels, fromRow: 0, toRow: _padTop.toInt()),
        greaterThan(0),
      );
    });

    testWidgets('scrolling: scrolled text reaches the box edge at the bottom '
        'instead of stopping at the padding', (tester) async {
      final position = await _pumpOverflowing(tester);
      position.jumpTo(position.maxScrollExtent / 2);
      await tester.pump();
      final pixels = await _pixels(tester);

      expect(
        _inkRows(
          pixels,
          fromRow: _height.toInt() - _padBottom.toInt(),
          toRow: _height.toInt(),
        ),
        greaterThan(0),
      );
    });

    testWidgets('scrolling: at the end of the text the bottom padding stays '
        'below the last line', (tester) async {
      final position = await _pumpOverflowing(tester);
      position.jumpTo(position.maxScrollExtent);
      await tester.pump();
      final pixels = await _pixels(tester);

      expect(
        _inkRows(
          pixels,
          fromRow: _height.toInt() - _padBottom.toInt(),
          toRow: _height.toInt(),
        ),
        0,
      );
    });

    testWidgets('scrolling: the side padding stays empty while the text '
        'scrolls', (tester) async {
      final position = await _pumpOverflowing(tester);
      position.jumpTo(position.maxScrollExtent / 2);
      await tester.pump();
      final pixels = await _pixels(tester);

      expect(
        _inkRows(
          pixels,
          fromRow: 0,
          toRow: _height.toInt(),
          toColumn: _padLeft.toInt(),
        ),
        0,
      );
      expect(
        _inkRows(
          pixels,
          fromRow: 0,
          toRow: _height.toInt(),
          fromColumn: _width.toInt() - _padRight.toInt(),
        ),
        0,
      );
    });

    testWidgets('scrolling: the caret moved to the first or last line scrolls '
        'it into view', (tester) async {
      final position = await _pumpOverflowing(tester);
      await tester.showKeyboard(_editable);

      await _moveCaret(tester, _manyLines.length);
      expect(position.pixels, position.maxScrollExtent);

      await _moveCaret(tester, 0);
      expect(position.pixels, 0);
    });
  });
}
