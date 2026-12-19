import 'package:flutter_stratum_ui/src/components/common/model/linkified_text/link_run.dart';
import 'package:flutter_stratum_ui/src/components/control/link/link_parser.dart';
import 'package:flutter_test/flutter_test.dart';

LinkRun _link(String label, String uri) =>
    LinkRun.link(label: label, uri: Uri.parse(uri));

void main() {
  group('a link in running text', () {
    final cases = <String, (String, List<LinkRun>)>{
      'a bracketed label with an address becomes a link labelled by the label':
          (
            'I agree to [terms & conditions](https://stratumkit.com/terms).',
            [
              const LinkRun.text('I agree to '),
              _link('terms & conditions', 'https://stratumkit.com/terms'),
              const LinkRun.text('.'),
            ],
          ),
      'a bare https address becomes a link labelled by the address': (
        'Go to https://example.com now',
        [
          const LinkRun.text('Go to '),
          _link('https://example.com', 'https://example.com'),
          const LinkRun.text(' now'),
        ],
      ),
      'a bare http address becomes a link labelled by the address': (
        'Go to http://example.com now',
        [
          const LinkRun.text('Go to '),
          _link('http://example.com', 'http://example.com'),
          const LinkRun.text(' now'),
        ],
      ),
      'a www address opens as http and is labelled as written': (
        'Visit www.example.com now',
        [
          const LinkRun.text('Visit '),
          _link('www.example.com', 'http://www.example.com'),
          const LinkRun.text(' now'),
        ],
      ),
      'an email address opens as mailto and is labelled as written': (
        'Mail a@b.com here.',
        [
          const LinkRun.text('Mail '),
          _link('a@b.com', 'mailto:a@b.com'),
          const LinkRun.text(' here.'),
        ],
      ),
      'two links keep the text between them': (
        '[one](https://a.com) and [two](https://b.com)',
        [
          _link('one', 'https://a.com'),
          const LinkRun.text(' and '),
          _link('two', 'https://b.com'),
        ],
      ),
      'an empty label becomes a link labelled by its address': (
        '[](https://example.com)',
        [_link('https://example.com', 'https://example.com')],
      ),
      'a trailing period stays text after a bare address': (
        'see https://example.com.',
        [
          const LinkRun.text('see '),
          _link('https://example.com', 'https://example.com'),
          const LinkRun.text('.'),
        ],
      ),
      'parentheses around a www address stay text': (
        '(www.example.com)',
        [
          const LinkRun.text('('),
          _link('www.example.com', 'http://www.example.com'),
          const LinkRun.text(')'),
        ],
      ),
    };
    for (final entry in cases.entries) {
      test(
        entry.key,
        () => expect(parseLinkRuns(entry.value.$1), entry.value.$2),
      );
    }
  });

  group('text touching a bare address', () {
    final cases = <String, (String, List<LinkRun>)>{
      'letters before https stay text with no link': (
        'abchttps://example.com',
        [const LinkRun.text('abchttps://example.com')],
      ),
      'Thai letters before https stay text with no link': (
        'ดูที่https://example.com',
        [const LinkRun.text('ดูที่https://example.com')],
      ),
      'Thai letters after an address join its label': (
        'https://example.comต่อ',
        [_link('https://example.comต่อ', 'https://example.comต่อ')],
      ),
      'a semicolon after an address joins its label': (
        'https://example.com;',
        [_link('https://example.com;', 'https://example.com;')],
      ),
    };
    for (final entry in cases.entries) {
      test(
        entry.key,
        () => expect(parseLinkRuns(entry.value.$1), entry.value.$2),
      );
    }
  });

  group('text that is not a link', () {
    const literals = <String, String>{
      'emphasis, backslash, and code marks show as written':
          r'Keep *stars* _under_ \backslash `ticks` literal.',
      'an unclosed bracket pair shows as written':
          'Broken [text]( and [text] stay.',
      'a string with no link is one text run equal to the input':
          'Plain words & more.',
    };
    for (final entry in literals.entries) {
      test(
        entry.key,
        () => expect(parseLinkRuns(entry.value), [LinkRun.text(entry.value)]),
      );
    }
  });

  group('a link address Uri cannot parse', () {
    const inputs = <String, String>{
      'a bracketed link with a non-numeric port stays text':
          '[x](http://host:abc)',
      'a bracketed link with an empty scheme stays text': '[x](:)',
      'a bracketed link with an empty address stays text': '[a]()',
    };
    for (final entry in inputs.entries) {
      test(entry.key, () {
        final runs = parseLinkRuns(entry.value);
        expect(runs, hasLength(1));
        expect(runs.single, isA<LinkTextRun>());
        expect(runs.single, LinkRun.text(entry.value));
      });
    }
  });

  group('a malformed link address between words', () {
    test('a non-numeric port merges into the surrounding text', () {
      expect(parseLinkRuns('see [a](http://h:x) now'), [
        const LinkRun.text('see [a](http://h:x) now'),
      ]);
    });
    test('an unclosed host bracket never throws', () {
      expect(() => parseLinkRuns('see [a](http://[x) now'), returnsNormally);
    });
  });
}
