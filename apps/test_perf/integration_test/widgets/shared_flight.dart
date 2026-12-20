// ignore_for_file: implementation_imports
import 'dart:ui' as ui;

import 'package:flutter_stratum_ui/src/src.dart';

import '../perf/perf_kit.dart';

/// S10-flight: a grid of tagged pictures; a tap flies one to a detail page.
class SharedFlight extends StatelessWidget {
  const new({super.key, required this.kit});

  /// The layouts the detail page draws with.
  final PerfKit kit;

  /// The key of the thumbnail the drive taps.
  static const firstThumbnail = ValueKey('shared-flight-thumbnail-0');

  /// The key of the navigator the pages push on: it sits inside the theme
  /// the host places, which a page pushed on the host's own navigator misses.
  static const navigatorKey = ValueKey('shared-flight-navigator');

  /// The key of the detail page.
  static const detailPage = ValueKey('shared-flight-detail');

  static const _count = 12;
  static const _radius = BorderRadius.all(Radius.circular(12));
  static const _detailSide = 300.0;

  static const _detailCard = WidgetStyle(
    padding: EdgeInsets.all(16),
    backgroundColor: Color(0xFFF5F5F5),
    borderRadius: _radius,
  );

  void _open(BuildContext context, int index) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => Scaffold(
          key: detailPage,
          body: Center(
            child: kit.container(
              style: _detailCard,
              child: SizedBox.square(
                dimension: _detailSide,
                child: SharedElement(
                  tag: index,
                  borderRadius: _radius,
                  pictureSize: const Size.square(_detailSide),
                  child: const StratumImage.decorative(image: _FlightPicture()),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Navigator(
      key: navigatorKey,
      onGenerateRoute: (_) => MaterialPageRoute<void>(builder: _grid),
    );
  }

  Widget _grid(BuildContext context) {
    return GridView.count(
      crossAxisCount: 3,
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      padding: const EdgeInsets.all(8),
      children: [
        for (var index = 0; index < _count; index++)
          GestureDetector(
            key: index == 0 ? firstThumbnail : null,
            onTap: () => _open(context, index),
            child: SharedElement(
              tag: index,
              borderRadius: _radius,
              child: const StratumImage.decorative(image: _FlightPicture()),
            ),
          ),
      ],
    );
  }
}

/// A picture drawn in memory, so the flight clones a real decode with no
/// network or asset.
class _FlightPicture extends ImageProvider<_FlightPicture> {
  const new();

  static const _side = 256;

  static final Future<ui.Image> _decoded = _draw();

  static Future<ui.Image> _draw() {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    const rect = Rect.fromLTWH(0, 0, 256, 256);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF1E88E5), Color(0xFFE53935)],
        ).createShader(rect),
    );
    return recorder.endRecording().toImage(_side, _side);
  }

  @override
  Future<_FlightPicture> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture<_FlightPicture>(this);

  @override
  ImageStreamCompleter loadImage(
    _FlightPicture key,
    ImageDecoderCallback decode,
  ) => OneFrameImageStreamCompleter(
    _decoded.then((image) => ImageInfo(image: image.clone())),
  );

  @override
  bool operator ==(Object other) => other is _FlightPicture;

  @override
  int get hashCode => 0;
}
