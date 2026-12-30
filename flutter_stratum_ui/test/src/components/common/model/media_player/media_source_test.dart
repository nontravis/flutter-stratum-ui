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

  test('a web address marked live differs from the same address unmarked, '
      'and prints the mark only then', () {
    final address = Uri.parse('https://example.com/live.m3u8');
    final live = MediaSource.network(address, isLive: true);
    final clip = MediaSource.network(address);

    expect(live, MediaSource.network(address, isLive: true));
    expect(live, isNot(clip));
    expect(clip, MediaSource.network(address, isLive: false));
    expect(
      '$live',
      'MediaSource.network(https://example.com/…, headers: , isLive: true)',
    );
    expect('$clip', 'MediaSource.network(https://example.com/…, headers: )');
  });
}
