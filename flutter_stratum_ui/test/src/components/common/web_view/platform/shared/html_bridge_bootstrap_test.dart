import 'package:flutter_stratum_ui/src/components/common/web_view/platform/shared/html_bridge_bootstrap.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const removal =
      '(function(){var e=document.currentScript;if(e)e.remove();})();\n';
  final oracle = RegExp(
    r'^(?:\s|<!--(?:-?>|(?!-?>)(?:(?!--!?>)[\s\S])*--!?>))*<!doctype[^>]*>',
    caseSensitive: false,
  );

  group('injectBridgeBootstrap', () {
    test('inserts the script after a leading doctype', () {
      final result = injectBridgeBootstrap(
        '<!DOCTYPE html><p>Hi</p>',
        'abc123',
      );
      expect(result, startsWith('<!DOCTYPE html><script>(function(){'));
      expect(result, endsWith('<p>Hi</p>'));
    });

    test('matches the doctype case-insensitively with leading whitespace', () {
      final result = injectBridgeBootstrap(
        '  \n<!doctype HTML>\n<p>Hi</p>',
        'abc123',
      );
      expect(result, startsWith('  \n<!doctype HTML><script>(function(){'));
      expect(result, endsWith('<p>Hi</p>'));
    });

    test('matches the doctype after a leading HTML comment', () {
      final result = injectBridgeBootstrap(
        '<!-- generated -->\n<!DOCTYPE html><p>Hi</p>',
        'abc123',
      );
      expect(
        result,
        startsWith('<!-- generated -->\n<!DOCTYPE html><script>(function(){'),
      );
      expect(result, endsWith('<p>Hi</p>'));
    });

    test('matches the doctype after whitespace and a comment combined', () {
      final result = injectBridgeBootstrap(
        '  <!-- a -->\n  <!doctype html>\n<p>Hi</p>',
        'abc123',
      );
      expect(
        result,
        startsWith('  <!-- a -->\n  <!doctype html><script>(function(){'),
      );
      expect(result, endsWith('<p>Hi</p>'));
    });

    test('reads many leading comments with no doctype once each', () {
      // A pattern that lets one comment end at any later `-->` backtracks
      // exponentially here; 22 comments already take seconds with it.
      final html = '${'<!---->' * 22}<p>Hi</p>';
      final tally = HtmlScanTally();
      expect(leadingDoctypeEnd(html, tally: tally), isNull);
      expect(tally.units, lessThanOrEqualTo(html.length + 16));
      expect(tally.units, greaterThanOrEqualTo(html.length ~/ 2));
      expect(
        injectBridgeBootstrap(html, 'abc123'),
        startsWith('<script>(function(){'),
      );
    });

    test('does not let a comment span markup to reach a later doctype', () {
      final result = injectBridgeBootstrap(
        '<!-- a --><p>x</p><!-- b --><!DOCTYPE html><p>Hi</p>',
        'abc123',
      );
      expect(result, startsWith('<script>(function(){'));
    });

    test('prepends the script when there is no doctype', () {
      final result = injectBridgeBootstrap('<p>Hi</p>', 'abc123');
      expect(result, startsWith('<script>(function(){'));
      expect(result, endsWith('<p>Hi</p>'));
    });

    test('embeds the nonce in the handshake string', () {
      final result = injectBridgeBootstrap('<p>Hi</p>', 'the-nonce');
      expect(result, contains("'stratum-bridge-handshake:the-nonce'"));
    });

    test('preserves the original HTML unchanged aside from the insertion', () {
      const html = '<!DOCTYPE html><p>one</p><p>two</p>';
      final result = injectBridgeBootstrap(html, 'n1');
      expect(
        result.replaceRange(
          '<!DOCTYPE html>'.length,
          result.indexOf('<p>one</p>'),
          '',
        ),
        html,
      );
    });

    test('the web bootstrap removes its own '
        'element before its handshake script runs', () {
      expect(
        injectBridgeBootstrap('<p>Hi</p>', 'n1'),
        startsWith('<script>$removal(function(){var c=new MessageChannel();\n'),
      );
    });
  });

  group('placeBridgeBootstrap', () {
    test('one placement for the web and native scripts', () {
      const html = '<!-- a -->\n<!doctype html><p>Hi</p>';
      expect(
        placeBridgeBootstrap(html, 'x'),
        '<!-- a -->\n<!doctype html><script>${removal}x</script><p>Hi</p>',
      );
      expect(
        placeBridgeBootstrap('<p>Hi</p>', 'x'),
        '<script>${removal}x</script><p>Hi</p>',
      );
    });

    test('a comment the HTML '
        'tokenizer ends early keeps a later doctype from leading, so the '
        'bootstrap goes first', () {
      for (final html in [
        '<!--x--!><script>A</script><!---->\n<!doctype html><p>Hi</p>',
        '<!--><script>A</script><!---->\n<!doctype html><p>Hi</p>',
        '<!---><script>A</script><!---->\n<!doctype html><p>Hi</p>',
      ]) {
        expect(
          placeBridgeBootstrap(html, 'x'),
          '<script>${removal}x</script>$html',
          reason: html,
        );
      }
    });

    test('every comment end the HTML '
        'tokenizer accepts keeps the bootstrap after the doctype', () {
      for (final comment in [
        '<!-- a -->',
        '<!---->',
        '<!-- b --->',
        '<!-->',
        '<!--->',
        '<!-- c --!>',
        '<!-- d --!-->',
      ]) {
        expect(
          placeBridgeBootstrap('$comment\n<!doctype html><p>Hi</p>', 'x'),
          '$comment\n<!doctype html><script>${removal}x</script><p>Hi</p>',
          reason: comment,
        );
      }
    });

    test(
      'reads 20 000 comments of every end form with no doctype once each',
      () {
        final html = '${'<!----><!--><!---><!--a--!>' * 5000}<p>Hi</p>';
        final tally = HtmlScanTally();
        expect(leadingDoctypeEnd(html, tally: tally), isNull);
        expect(tally.units, lessThanOrEqualTo(html.length + 16));
        expect(tally.units, greaterThanOrEqualTo(html.length ~/ 2));
        expect(
          placeBridgeBootstrap(html, 'x'),
          '<script>${removal}x</script>$html',
        );
      },
    );

    test('reads 20 000 comments then a doctype once each', () {
      const tail = '<p>Hi</p>';
      final html =
          '${'<!----><!--><!---><!--a--!>' * 5000}<!doctype html>$tail';
      final tally = HtmlScanTally();
      final end = leadingDoctypeEnd(html, tally: tally);
      expect(end, isNotNull);
      expect(end, oracle.firstMatch(html)?.end);
      expect(tally.units, html.length - tail.length);
    });

    test('wraps the '
        'source in one script element whose first statement removes that '
        'element', () {
      expect(
        placeBridgeBootstrap('<!doctype html><p>Hi</p>', 'x();'),
        '<!doctype html><script>${removal}x();</script><p>Hi</p>',
      );
    });
  });

  group('leadingDoctypeEnd', () {
    const tokens = [
      ' ',
      '\n',
      '\u00A0',
      '\uFEFF',
      '\u2028',
      '<!--',
      '-->',
      '--!>',
      '-',
      '!',
      '>',
      '<!DoCtYpE',
      ' html>',
      '<!-',
      'x',
    ];

    test('equals the oracle match end over every short input', () {
      var cases = 0;
      void visit(String html, int depth) {
        cases++;
        expect(
          leadingDoctypeEnd(html),
          oracle.firstMatch(html)?.end,
          reason: html,
        );
        if (depth == 4) return;
        for (final token in tokens) {
          visit('$html$token', depth + 1);
        }
      }

      visit('', 0);
      expect(cases, 54241);
    });

    test('equals the oracle for every code unit as the one leading '
        'character', () {
      for (var unit = 0; unit <= 0xFFFF; unit++) {
        final html = '${String.fromCharCode(unit)}<!doctype html>';
        final end = leadingDoctypeEnd(html);
        if (end != oracle.firstMatch(html)?.end) {
          fail('U+${unit.toRadixString(16)} differs from the oracle');
        }
      }
    });
  });

  group('injectNativeBridgeBootstrap', () {
    const nonce = '0123456789abcdef0123456789abcdef';
    const token = 'fedcba9876543210fedcba9876543210';

    String inject(String html) =>
        injectNativeBridgeBootstrap(html, nonce: nonce, token: token);

    test('goes right after a leading doctype, or first', () {
      expect(
        inject('<!DOCTYPE html><p>Hi</p>'),
        startsWith("<!DOCTYPE html><script>$removal(function(){'use strict';"),
      );
      expect(
        inject('<p>Hi</p>'),
        startsWith("<script>$removal(function(){'use strict';"),
      );
      expect(inject('<p>Hi</p>'), endsWith('})();</script><p>Hi</p>'));
    });

    test('removes its own script element '
        'before anything else, so no secret stays in the live DOM', () {
      expect(
        inject('<p>Hi</p>'),
        startsWith(
          "<script>$removal(function(){'use strict';\n"
          'var b=window.StratumBridge;\n',
        ),
      );
    });

    test('every bootstrap carries the removal once, '
        'from the placement function', () {
      final native = inject('<p>Hi</p>');
      final web = injectBridgeBootstrap('<p>Hi</p>', nonce);
      for (final html in [native, web]) {
        expect(
          RegExp(r'document\.currentScript').allMatches(html),
          hasLength(1),
        );
        expect(html, startsWith('<script>$removal'));
      }
    });

    test('binds the platform sender and String once, and '
        'sends only through those bindings', () {
      final html = inject('<p>Hi</p>');
      expect(html, contains('var send=b.postMessage.bind(b),S=String;'));
      expect(
        html,
        contains("send('$nativeBridgeEnvelopeTag$nonce:'+k+':'+d);"),
      );
      expect(html, contains("s('message',id+':'+S(d));"));
      expect(html, isNot(contains('.call(')));
      expect(html, isNot(contains('.apply(')));
      expect(RegExp(r'\bString\b').allMatches(html), hasLength(1));
    });

    test("every message envelope carries the sending document's "
        'id before its text', () {
      final html = inject('<p>Hi</p>');
      expect(html, contains("s('message',id+':'+S(d));"));
      expect(html, isNot(contains("s('message',S(d));")));
    });

    test('defines StratumBridge as a frozen envelope sender, '
        'non-writable and non-configurable', () {
      expect(
        inject('<p>Hi</p>'),
        contains(
          "Object.defineProperty(window,'StratumBridge',\n"
          '{value:Object.freeze({postMessage:function(d){\n'
          "s('message',id+':'+S(d));}}),\n"
          'enumerable:true,writable:false,configurable:false});',
        ),
      );
    });

    test('keeps its document id in its own window property '
        'once drawn, before StratumBridge exists', () {
      final html = inject('<p>Hi</p>');
      final afterLoop = html.indexOf(
        'for(var i=0;i<16;i++)id+=(a[i]|256).toString(16).slice(1);',
      );
      final beforeBridge = html.indexOf(
        "Object.defineProperty(window,'StratumBridge',",
      );
      expect(
        html,
        contains(
          "Object.defineProperty(window,'$nativeBridgeDocumentProperty',\n"
          '{value:id});\n',
        ),
      );
      expect(
        html.indexOf(
          "Object.defineProperty(window,'$nativeBridgeDocumentProperty',",
        ),
        allOf(greaterThan(afterLoop), lessThan(beforeBridge)),
      );
    });

    test('draws a 16-byte document id from crypto.getRandomValues '
        'in lowercase hex and posts hello with it last', () {
      final html = inject('<p>Hi</p>');
      expect(
        html,
        contains("var a=crypto.getRandomValues(new Uint8Array(16)),id='';"),
      );
      expect(
        html,
        contains('for(var i=0;i<16;i++)id+=(a[i]|256).toString(16).slice(1);'),
      );
      expect(html, endsWith("s('hello',id);\n})();</script><p>Hi</p>"));
    });

    test('posts bye with its document id on pagehide, in a '
        'capture listener added before any page script', () {
      expect(
        inject('<p>Hi</p>'),
        contains(
          "window.addEventListener('pagehide',function(){\n"
          "s('bye',id);},true);",
        ),
      );
    });

    test('posts bye once a record shows the document '
        'root removed, even if put back, reading records through getters '
        'bound before any page script, and remembers the removal in a '
        'closure flag', () {
      final html = inject('<p>Hi</p>');
      expect(
        html,
        contains(
          'var doc=document,root=doc.documentElement,\n'
          'removedOf=Function.prototype.call.bind(\n'
          'Object.getOwnPropertyDescriptor(\n'
          "MutationRecord.prototype,'removedNodes').get),\n"
          'countOf=Function.prototype.call.bind(\n'
          'Object.getOwnPropertyDescriptor(\n'
          "NodeList.prototype,'length').get);\n"
          'new MutationObserver(function(rs){\n'
          'for(var i=0;i<rs.length;i++){var n=removedOf(rs[i]);\n'
          'for(var j=0;j<countOf(n);j++)\n'
          "if(n[j]===root){gone=true;s('bye',id);return;}}})\n"
          '.observe(doc,{childList:true});\n',
        ),
      );
      expect(html, isNot(contains('parentNode')));
      expect(
        html.indexOf('new MutationObserver('),
        lessThan(html.indexOf("s('hello',id);\n})();")),
      );
    });

    test('posts hello again on a '
        'trusted pageshow that restores the document, but only while the root '
        'it removed never set the "gone" flag; a real trusted pageshow event '
        'cannot be raised outside a browser, so this and the bye-on-removal '
        'test above pin the trusted-restore-closed path at the '
        'generated-source level, not by dispatching one', () {
      expect(
        inject('<p>Hi</p>'),
        contains(
          "window.addEventListener('pageshow',function(v){\n"
          "if(v.isTrusted&&v.persisted&&!gone)s('hello',id);},true);",
        ),
      );
    });

    test('keeps the outbound token in its own window property, '
        'never in an envelope', () {
      final html = inject('<p>Hi</p>');
      expect(
        html,
        contains(
          "Object.defineProperty(window,'$nativeBridgeTokenProperty',\n"
          "{value:'$token'});",
        ),
      );
      expect(token.allMatches(html), hasLength(1));
      expect(nonce.allMatches(html), hasLength(1));
    });

    test('does nothing without a platform bridge', () {
      expect(
        inject('<p>Hi</p>'),
        contains("if(!b||typeof b.postMessage!=='function')return;"),
      );
    });

    test('puts no secret in a URL, storage, a cookie, the '
        'window name, or the history state', () {
      final html = inject('<p>Hi</p>');
      for (final place in [
        'location',
        'window.name',
        'localStorage',
        'sessionStorage',
        'document.cookie',
        'history',
        'console',
      ]) {
        expect(html, isNot(contains(place)), reason: place);
      }
    });
  });
}
