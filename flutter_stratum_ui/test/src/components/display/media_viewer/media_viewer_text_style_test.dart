import 'dart:convert' show utf8;

import 'package:flutter/rendering.dart' show RenderEditable, RenderParagraph;
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import 'media_viewer_clip_host.dart';

/// The color Flutter gives a text with no default text style above it, whose
/// monospace family and double underline come with it.
const _noStyleColor = Color(0xD0FF0000);

/// The texts on screen that draw a decoration, color, or font nothing chose.
List<String> _foreignTexts(List<InlineSpan> texts) {
  final found = <String>[];
  void look(InlineSpan span, TextStyle around) {
    final style = around.merge(span.style);
    if (span is! TextSpan) return;
    final text = span.text;
    final decoration = style.decoration ?? TextDecoration.none;
    final isForeign =
        decoration != TextDecoration.none ||
        style.color == _noStyleColor ||
        style.fontFamily == 'monospace';
    if (text != null && isForeign) {
      found.add('"$text": $decoration, ${style.color}, ${style.fontFamily}');
    }
    for (final child in span.children ?? const <InlineSpan>[]) {
      look(child, style);
    }
  }

  for (final text in texts) {
    look(text, const TextStyle());
  }
  return found;
}

/// Every text laid out in the view.
List<InlineSpan> _textsOf(WidgetTester tester) {
  final texts = <InlineSpan>[];
  void visit(RenderObject node) {
    if (node case RenderParagraph(:final text)) texts.add(text);
    if (node case RenderEditable(:final text?)) texts.add(text);
    node.visitChildren(visit);
  }

  visit(tester.binding.renderViews.single);
  return texts;
}

void main() {
  testWidgets('every text of the viewer takes a style of its own where no '
      'page gives one', (tester) async {
    final picture = await readyPicture(tester);
    final factory = FakePlaybackFactory();
    MediaViewerItem file(String name, [String content = 'first line']) =>
        MediaViewerItem.file(
          MediaViewerFile.bytes(utf8.encode(content), name: name),
          caption: 'A caption',
        );
    // Each case names a text only its own page draws.
    final cases = {
      'a picture': (
        MediaViewerItem.image(picture, caption: 'A caption'),
        '1 of 2',
      ),
      'a clip': (
        MediaViewerItem.video(
          picture,
          source: clipSource,
          caption: 'A caption',
        ),
        '00:01',
      ),
      'a sound': (
        const MediaViewerItem.file(
          MediaViewerFile.path('/files/a.mp3', name: 'a.mp3'),
          caption: 'A caption',
        ),
        '00:00',
      ),
      'a PDF card': (file('report.pdf'), 'report.pdf'),
      'a text file': (file('notes.txt'), 'first line'),
    };

    final foreign = <String, List<String>>{};
    for (final MapEntry(key: name, value: (item, own)) in cases.entries) {
      await openClips(tester, [
        item,
        MediaViewerItem.image(picture),
      ], factory: factory);
      if (name == 'a clip') {
        await pressBadge(tester);
        await moveOn(tester, factory.videos.single);
      }

      final texts = _textsOf(tester);
      expect(
        texts.map((text) => text.toPlainText()),
        containsAll(['A caption', contains(own)]),
        reason: name,
      );
      final found = _foreignTexts(texts);
      if (found.isNotEmpty) foreign[name] = found;

      await tester.pumpWidget(const SizedBox());
    }
    expect(foreign, isEmpty);
  });
}
