import 'dart:io';

import 'package:stratum_icons_tool/duotone.dart';
import 'package:test/test.dart';

const _root =
    '<svg width="24" height="24" viewBox="0 0 24 24" fill="none" '
    'xmlns="http://www.w3.org/2000/svg">';

String _svg(String body) => '$_root\n$body\n</svg>';

const _back =
    '<path opacity="0.2" d="M0 0h24v24H0z" fill="black" fill-opacity="0.8"/>';
const _front =
    '<path d="M4 4h4v4H4z" fill-rule="evenodd" fill="black" fill-opacity="0.8"/>';

void main() {
  group('splitDuotone', () {
    test('gives the back layer and the front layer of one file', () {
      final (:back, :front) = splitDuotone(_svg('$_back\n$_front'));

      expect(back, _svg('<path d="M0 0h24v24H0z" fill="black"/>'));
      expect(
        front,
        _svg('<path d="M4 4h4v4H4z" fill-rule="evenodd" fill="black"/>'),
      );
    });

    test('merges every element at opacity 0.2 into one back layer', () {
      final (:back, :front) = splitDuotone(
        _svg(
          '<path opacity="0.2" d="M0 0z" fill="black"/>\n'
          '$_front\n'
          '<path opacity="0.2" d="M1 1z" fill="black"/>',
        ),
      );

      expect(back, contains('d="M0 0z"'));
      expect(back, contains('d="M1 1z"'));
      expect(back, isNot(contains('M4 4h4v4H4z')));
      expect(front, contains('M4 4h4v4H4z'));
      expect(front, isNot(contains('M0 0z')));
    });

    test('takes a group at opacity 0.2 whole into the back layer', () {
      final (:back, :front) = splitDuotone(
        _svg(
          '<g opacity="0.2">\n'
          '<path d="M0 0z" fill="black"/>\n'
          '<path d="M1 1z" fill="black"/>\n'
          '</g>\n'
          '$_front',
        ),
      );

      expect(back, contains('d="M0 0z"'));
      expect(back, contains('d="M1 1z"'));
      expect(front, isNot(contains('<g')));
      expect(front, isNot(contains('M1 1z')));
      expect(front, contains('M4 4h4v4H4z'));
    });

    test('strips the opacity marker from the back layer', () {
      final (:back, :front) = splitDuotone(
        _svg('<g opacity="0.2"><path d="M0 0z" fill="black"/></g>\n$_front'),
      );

      expect(RegExp(r'(?<![\w-])opacity').hasMatch(back), isFalse);
      expect(RegExp(r'(?<![\w-])opacity').hasMatch(front), isFalse);
    });

    test('strips fill-opacity everywhere and never keys on it', () {
      final (:back, :front) = splitDuotone(
        _svg(
          '<path d="M0 0z" fill="black" fill-opacity="0.2"/>\n'
          '<path opacity="0.2" d="M1 1z" fill="black" fill-opacity="0.8"/>',
        ),
      );

      expect(back, isNot(contains('fill-opacity')));
      expect(front, isNot(contains('fill-opacity')));
      expect(back, contains('M1 1z'));
      expect(back, isNot(contains('M0 0z')));
      expect(front, contains('M0 0z'));
    });

    test('keeps the frame of the file on both layers', () {
      final (:back, :front) = splitDuotone(_svg('$_back\n$_front'));

      expect(back, startsWith(_root));
      expect(front, startsWith(_root));
      expect(back, endsWith('</svg>'));
      expect(front, endsWith('</svg>'));
    });

    test('gives an empty back layer for a file with no element at 0.2', () {
      final (:back, :front) = splitDuotone(_svg(_front));

      expect(back, _svg(''));
      expect(front, contains('M4 4h4v4H4z'));
    });

    test('splits a real Figma export of Bell', () {
      final svg = File('svg/bell-duotone.svg').readAsStringSync();
      final (:back, :front) = splitDuotone(svg);

      expect('<path'.allMatches(back), hasLength(1));
      expect('<path'.allMatches(front), hasLength(1));
      expect(back, isNot(contains('opacity')));
      expect(front, isNot(contains('opacity')));
    });
  });

  group('hasBackLayer', () {
    test('is true for an element at opacity 0.2, a path or a group', () {
      expect(hasBackLayer(_svg('$_back\n$_front')), isTrue);
      expect(
        hasBackLayer(_svg('<g opacity="0.2"><path d="M0 0z"/></g>')),
        isTrue,
      );
    });

    test('is false for another opacity, fill-opacity, or none', () {
      expect(hasBackLayer(_svg('<path opacity="0.3" d="M0 0z"/>')), isFalse);
      expect(
        hasBackLayer(_svg('<path fill-opacity="0.2" d="M0 0z"/>')),
        isFalse,
      );
      expect(hasBackLayer(_svg(_front)), isFalse);
    });
  });
}
