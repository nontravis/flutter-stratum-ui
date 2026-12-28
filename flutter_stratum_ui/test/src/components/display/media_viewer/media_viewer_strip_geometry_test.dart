import 'dart:typed_data' show Uint8List;

import 'package:flutter/rendering.dart' show SliverLayoutDimensions;
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/display/file/file_mark.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_strip.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_strip_geometry.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/show_media_viewer.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart'
    show MaterialApp, TextButton, ThemeMode;

import '../../common/fakes/fake_stratum_theme.dart';
import '../media/fake_picture.dart';

const double _viewport = 400;
const double _height = 56;

MediaViewerStripGeometry _geometry(
  int count, {
  double spread = 1,
  double minCell = 44,
}) => MediaViewerStripGeometry(
  count: count,
  aspectOf: (index) => index.isEven ? 2 : 1.3,
  height: _height,
  minCell: minCell,
  spread: spread,
);

void main() {
  group('the strip geometry', () {
    test('draws every thumbnail but the current one 3:4 and the current one '
        'as tall, widened to its picture within one and a quarter to two '
        'times the others', () {
      final geometry = MediaViewerStripGeometry(
        count: 4,
        aspectOf: (index) => const <double>[0.1, 1, 1.3, 4][index],
        height: _height,
        minCell: 44,
      );
      final other = geometry.widthAt(0, 3);

      expect(other, closeTo(_height * 3 / 4, 1e-9));
      expect(geometry.widthAt(0, 0), closeTo(1.25 * other, 1e-9));
      expect(geometry.widthAt(1, 1), closeTo(_height * 1, 1e-9));
      expect(geometry.widthAt(2, 2), closeTo(_height * 1.3, 1e-9));
      expect(geometry.widthAt(3, 3), closeTo(2 * other, 1e-9));
    });

    test('places the current thumbnail in a place as wide as its picture plus '
        'the gap, with no room beside it, and the others in one slot', () {
      final geometry = _geometry(5);

      expect(
        geometry.extentAt(2, 2) - geometry.widthAt(2, 2),
        closeTo(geometry.slot - geometry.thumbnailWidth, 1e-9),
      );
      expect(geometry.extentAt(0, 2), closeTo(geometry.slot, 1e-9));
    });

    test('takes at least the minimum cell for every place, so a tap target '
        'holds it', () {
      final geometry = _geometry(5, minCell: 48);

      expect(geometry.slot, 48);
      expect(geometry.extentAt(0, 2), 48);
      expect(
        geometry.extentAt(2, 2),
        closeTo(geometry.widthAt(2, 2) + (48 - 42), 1e-9),
      );
      expect(_geometry(5).slot, 48);
      expect(_geometry(5, minCell: 60).slot, 60);
    });

    test('leaves 6 px between every pair of neighbor thumbnails at either tap '
        'minimum, the current thumbnail included, at any position', () {
      for (final minCell in [44.0, 48.0]) {
        final geometry = _geometry(5, minCell: minCell);
        for (final position in [0.0, 1.5, 2.0, 2.4, 4.0]) {
          for (var index = 0; index < 4; index++) {
            final gap =
                (geometry.extentAt(index, position) -
                        geometry.widthAt(index, position)) /
                    2 +
                (geometry.extentAt(index + 1, position) -
                        geometry.widthAt(index + 1, position)) /
                    2;

            expect(
              gap,
              closeTo(6, 1e-9),
              reason: 'gap after $index at $position with $minCell',
            );
          }
        }
        expect(geometry.slot, greaterThanOrEqualTo(minCell));
      }
    });

    test('draws every thumbnail at one width with no room while the spread '
        'is 0', () {
      final geometry = _geometry(5, spread: 0);

      for (var index = 0; index < 5; index++) {
        expect(geometry.widthAt(index, 2.4), closeTo(_height * 3 / 4, 1e-9));
        expect(geometry.extentAt(index, 2.4), closeTo(geometry.slot, 1e-9));
      }
    });

    test('places each thumbnail where the sum of the extents before it '
        'lies', () {
      for (final spread in [0.0, 0.5, 1.0]) {
        final geometry = _geometry(30, spread: spread);
        for (var step = 0; step <= 29 * 4; step++) {
          final position = step / 4;
          var sum = geometry.layoutOffsetOf(0, position);
          expect(sum, greaterThanOrEqualTo(0));
          for (var index = 0; index < 30; index++) {
            expect(
              geometry.layoutOffsetOf(index, position),
              closeTo(sum, 1e-9),
              reason: 'index $index at $position',
            );
            sum += geometry.extentAt(index, position);
          }
          expect(geometry.totalAt(position), closeTo(sum, 1e-9));
        }
      }
    });

    test('finds the thumbnail that holds an offset', () {
      final geometry = _geometry(30);
      for (var step = 0; step <= 29 * 4; step++) {
        final position = step / 4;
        for (
          var offset = 0.0;
          offset < geometry.totalAt(position);
          offset += 7
        ) {
          final index = geometry.indexAt(offset, position);
          if (index > 0) {
            expect(
              geometry.layoutOffsetOf(index, position),
              lessThanOrEqualTo(offset),
            );
          }
          if (index + 1 < 30) {
            expect(
              geometry.layoutOffsetOf(index + 1, position),
              greaterThan(offset),
            );
          }
        }
      }
    });

    test('centers every position from the first to the last at one slot of '
        'scroll per item, and reads it back from the offset', () {
      for (final spread in [0.0, 1.0]) {
        final geometry = _geometry(30, spread: spread);
        for (var step = 0; step <= 29 * 8; step++) {
          final position = step / 8;
          final offset = geometry.offsetAt(position, _viewport);
          expect(offset, closeTo(position * geometry.slot, 1e-9));
          expect(
            geometry.positionAt(offset, _viewport),
            closeTo(position, 1e-9),
            reason: 'position $position',
          );
        }
      }
    });

    test('puts the thumbnail of a whole position at the middle of the '
        'viewport, whatever the spread', () {
      for (final spread in [0.0, 0.3, 1.0]) {
        final geometry = _geometry(30, spread: spread);
        for (var index = 0; index < 30; index++) {
          final place = index.toDouble();
          final middle =
              geometry.leadingRoomAt(_viewport) +
              geometry.layoutOffsetOf(index, place) +
              geometry.extentAt(index, place) / 2 -
              geometry.offsetAt(place, _viewport);
          expect(
            middle,
            closeTo(_viewport / 2, 1e-9),
            reason: 'index $index at spread $spread',
          );
        }
      }
    });

    test('leaves room to scroll to the last thumbnail', () {
      final geometry = _geometry(30);
      final end = geometry.offsetAt(29, _viewport);

      expect(
        end,
        lessThanOrEqualTo(
          geometry.totalAt(29) +
              geometry.leadingRoomAt(_viewport) +
              geometry.trailingRoomAt(_viewport) -
              _viewport,
        ),
      );
      expect(end, closeTo(29 * geometry.slot, 1e-9));
    });

    for (final count in [2, 500]) {
      for (final viewport in [320.0, 1440.0]) {
        test('centers every position of $count items in a strip $viewport px '
            'wide, and reads it back from the offset', () {
          final geometry = _geometry(count);
          for (var step = 0; step <= (count - 1) * 4; step++) {
            final position = step / 4;
            final offset = geometry.offsetAt(position, viewport);
            expect(offset, closeTo(position * geometry.slot, 1e-9));
            expect(
              geometry.positionAt(offset, viewport),
              closeTo(position, 1e-9),
              reason: 'position $position',
            );
          }
          expect(geometry.fits(viewport), count == 2);
        });
      }
    }

    test('knows whether every thumbnail shows at once', () {
      expect(_geometry(3).fits(_viewport), isTrue);
      expect(_geometry(30).fits(_viewport), isFalse);
    });
  });

  testWidgets('the strip sliver lays out the same work for twenty thousand '
      'thumbnails as for twenty', (tester) async {
    Future<int> callsFor(int count, {bool isVaried = false}) async {
      var calls = 0;
      final position = count - 3.5;
      final geometry = MediaViewerStripGeometry(
        count: count,
        aspectOf: (index) {
          calls++;
          return 1.3;
        },
        height: _height,
        minCell: 44,
      );
      final controller = ScrollController();
      addTearDown(controller.dispose);
      final delegate = SliverChildBuilderDelegate(
        (context, index) => const SizedBox.expand(),
        childCount: count,
      );
      double extentOf(int index, SliverLayoutDimensions dimensions) =>
          geometry.extentAt(index, position);
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Align(
            child: SizedBox(
              width: _viewport,
              height: 68,
              child: CustomScrollView(
                controller: controller,
                scrollDirection: Axis.horizontal,
                slivers: [
                  if (isVaried)
                    SliverVariedExtentList(
                      delegate: delegate,
                      itemExtentBuilder: extentOf,
                    )
                  else
                    MediaViewerStripSliver(
                      geometry: geometry,
                      position: position,
                      delegate: delegate,
                    ),
                ],
              ),
            ),
          ),
        ),
      );
      controller.jumpTo(geometry.totalAt(position) - _viewport - 5);
      calls = 0;
      await tester.pump();
      controller.jumpTo(geometry.totalAt(position) - _viewport - 90);
      await tester.pump();
      return calls;
    }

    final small = await callsFor(20);
    final large = await callsFor(20000);
    final scanning = await callsFor(20000, isVaried: true);

    expect(large, lessThan(small * 2));
    expect(scanning, greaterThan(large * 100));
  });

  group('the strip of file items', () {
    testWidgets('a file item with no cover and no preview has a file mark '
        'tile in the strip', (tester) async {
      late ReadyPicture cover;
      await tester.runAsync(() async {
        cover = ReadyPicture(await createTestImage(width: 64, height: 48));
      });
      MediaViewerFile file(String name) =>
          MediaViewerFile.bytes(Uint8List(8), name: name);
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => StratumThemeApplication(
            themes: defaultThemeSet,
            themeMode: ThemeMode.light,
            child: child!,
          ),
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => showMediaViewer(
                context,
                items: [
                  MediaViewerItem.image(cover),
                  MediaViewerItem.file(file('report.pdf')),
                  MediaViewerItem.file(file('song.mp3'), cover: cover),
                  MediaViewerItem.file(file('take.ogg'), preview: cover),
                ],
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      final marks = find.descendant(
        of: find.byType(MediaViewerStrip),
        matching: find.byType(FileMark),
      );
      expect(marks, findsOneWidget);
      final strip = tester.getRect(find.byType(MediaViewerStrip));
      for (final element in marks.evaluate()) {
        final box = element.renderObject! as RenderBox;
        final drawn = MatrixUtils.transformRect(
          box.getTransformTo(null),
          Offset.zero & box.size,
        );
        expect(drawn.height, lessThanOrEqualTo(strip.height));
        expect(drawn.width, lessThan(drawn.height));
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('color-only meaning: the current file mark tile is drawn '
        'wider than its neighbor', (tester) async {
      MediaViewerItem item(String name) =>
          MediaViewerItem.file(MediaViewerFile.bytes(Uint8List(8), name: name));
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => StratumThemeApplication(
            themes: defaultThemeSet,
            themeMode: ThemeMode.light,
            child: child!,
          ),
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => showMediaViewer(
                context,
                items: [item('song.mp3'), item('clip.mp4')],
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      // The box the tile paints, which is what an EndUser sees widen.
      double tileWidth(int index) => tester
          .getSize(
            find
                .ancestor(
                  of: find
                      .descendant(
                        of: find.byType(MediaViewerStrip),
                        matching: find.byType(FileMark),
                      )
                      .at(index),
                  matching: find.byType(ContainerLayout),
                )
                .first,
          )
          .width;

      expect(tileWidth(0), greaterThanOrEqualTo(tileWidth(1) * 1.25 - 0.01));
    });
  });
}
