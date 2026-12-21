import 'dart:typed_data';

import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('each file source keeps its name, type, and size', () {
    final bytes = Uint8List.fromList([1, 2, 3]);
    final fromBytes = MediaViewerFile.bytes(
      bytes,
      name: 'a.png',
      mimeType: 'image/png',
      byteSize: 3,
    );
    const fromPath = MediaViewerFile.path(
      '/files/b.pdf',
      name: 'b.pdf',
      mimeType: 'application/pdf',
      byteSize: 20,
    );
    Future<Uint8List> load(void Function(double) onProgress) async => bytes;
    final fromLoad = MediaViewerFile.load(load, name: 'c.txt');

    expect(fromBytes, isA<MediaViewerBytesFile>());
    expect(fromBytes.name, 'a.png');
    expect(fromBytes.mimeType, 'image/png');
    expect(fromBytes.byteSize, 3);
    expect((fromBytes as MediaViewerBytesFile).bytes, same(bytes));

    expect(fromPath, isA<MediaViewerPathFile>());
    expect(fromPath.name, 'b.pdf');
    expect(fromPath.mimeType, 'application/pdf');
    expect(fromPath.byteSize, 20);
    expect((fromPath as MediaViewerPathFile).path, '/files/b.pdf');

    expect(fromLoad, isA<MediaViewerLoadedFile>());
    expect(fromLoad.name, 'c.txt');
    expect(fromLoad.mimeType, isNull);
    expect(fromLoad.byteSize, isNull);
    expect((fromLoad as MediaViewerLoadedFile).load, same(load));
  });
}
