import 'dart:typed_data';

import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_source.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a printed source names its origin and headers, and no secret of '
      'either, nor a byte', () {
    final network = MediaSource.network(
      Uri.parse('https://ann:pass@example.com/clip.mp4?token=signed'),
      headers: const {'Authorization': 'Bearer secret', 'X-Team': 'blue'},
    );
    final bytes = MediaSource.bytes(
      Uint8List.fromList([77, 88, 99]),
      mimeType: 'video/mp4',
    );

    expect(
      '$network',
      'MediaSource.network(https://example.com/…, '
          'headers: Authorization, X-Team)',
    );
    expect('$bytes', 'MediaSource.bytes(3 bytes, video/mp4)');
    expect('${const MediaSource.file('/a.mp3')}', 'MediaSource.file(/a.mp3)');
    expect(
      '${const MediaSource.asset('a.mp3', package: 'kit')}',
      'MediaSource.asset(a.mp3, package: kit)',
    );
  });
}
