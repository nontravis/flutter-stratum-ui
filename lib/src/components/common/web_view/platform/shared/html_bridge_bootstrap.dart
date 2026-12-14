import 'package:flutter/foundation.dart';

/// Prefix of every native bridge envelope: the version tag.
///
/// An envelope reads `<tag><inbound nonce>:<kind>:<data>`, where the nonce is
/// 32 lowercase hex characters and the kind is `hello` or `bye` (data: the
/// document id) or `message` (data: the sending document's id, a colon, and
/// the text). A page message that starts with this tag is judged only by
/// its nonce.
const String nativeBridgeEnvelopeTag = 'stratum-bridge-envelope:1:';

/// Name of the window property where the native bootstrap keeps the
/// outbound token; the dispatch script compares it with `===` against the
/// literal it carries.
const String nativeBridgeTokenProperty = '__stratumBridgeToken';

/// Name of the window property where the native bootstrap keeps its
/// document id, non-writable and non-configurable; a reply's dispatch
/// script compares it.
const String nativeBridgeDocumentProperty = '__stratumBridgeDocument';

/// The first statement of every bootstrap element: it removes that element,
/// so no page script finds the bootstrap or a secret in the live DOM.
const String _selfRemoval =
    '(function(){var e=document.currentScript;if(e)e.remove();})();\n';

/// Builds the bootstrap script injected into HTML content rendered on web.
///
/// The web implementation renders HTML in a `srcdoc` iframe with an opaque
/// (`"null"`) origin, so a plain `window.postMessage` bridge cannot tell our
/// HTML apart from a page reached by navigating away from it: both report
/// the same origin. This bootstrap closes that gap with a private channel.
/// It creates a `MessageChannel`, keeps `port1`, exposes
/// `window.StratumBridge.postMessage` bound to it, forwards messages
/// received on `port1` as `window` `message` events (matching the page-side
/// contract used on every platform), and hands `port2` to the parent window
/// together with a handshake string that carries [nonce]. The parent adopts
/// `port2` only when the handshake's nonce matches the one it generated for
/// this render, so a page reached by navigation — which cannot know that
/// nonce — never obtains a working bridge, even if it forges the
/// `stratum-bridge-handshake:` prefix.
///
/// The placement function removes the element before the handshake script
/// runs. Returns [html] with the source placed by [placeBridgeBootstrap].
String injectBridgeBootstrap(String html, String nonce) {
  // Each piece below ends with an explicit `\n`. A blank line between
  // statements is valid, whitespace-insensitive JavaScript, and it gives
  // every adjacent string literal a real separator instead of an implicit
  // (and lint-flagged) concatenation boundary.
  final source =
      '(function(){var c=new MessageChannel();\n'
      'var p=c.port1;\n'
      'window.StratumBridge={postMessage:function(d){\n'
      'p.postMessage(String(d));}};\n'
      'p.onmessage=function(e){window.dispatchEvent(\n'
      "new MessageEvent('message',\n"
      '{data:e.data}));};\n'
      "parent.postMessage('stratum-bridge-handshake:$nonce',\n"
      "'*',[c.port2]);\n"
      '})();';
  return placeBridgeBootstrap(html, source);
}

/// Builds the bootstrap script injected into HTML that a native adapter loads.
///
/// Its element is gone before any page script runs (the placement function
/// removes it); the script binds the platform sender and `String` once,
/// keeps [token] in the [nativeBridgeTokenProperty] window property, and
/// defines `window.StratumBridge` as a frozen, non-writable,
/// non-configurable wrapper that sends each message as an envelope carrying
/// [nonce] (see [nativeBridgeEnvelopeTag]). It draws a document id of 16
/// random bytes in lowercase hex, posts `hello` with it to prove [nonce] for
/// this document, `bye` on `pagehide` or once a page script removes the
/// document root, even if it puts the same root back, remembering a root
/// removal so no later `pageshow` reopens that bridge, and `hello` again on
/// a trusted `pageshow` that restores a document whose root it never
/// removed. Every `message` envelope
/// carries the document id before the text. No envelope carries [token].
/// Without the platform object the bridge stays closed. It keeps the
/// document id in [nativeBridgeDocumentProperty] too, for a reply's dispatch
/// script to compare.
///
/// Returns [html] with the source placed by [placeBridgeBootstrap].
String injectNativeBridgeBootstrap(
  String html, {
  required String nonce,
  required String token,
}) {
  final source =
      "(function(){'use strict';\n"
      'var b=window.StratumBridge;\n'
      "if(!b||typeof b.postMessage!=='function')return;\n"
      'var send=b.postMessage.bind(b),S=String;\n'
      'function s(k,d){\n'
      "send('$nativeBridgeEnvelopeTag$nonce:'+k+':'+d);}\n"
      "var a=crypto.getRandomValues(new Uint8Array(16)),id='';\n"
      'for(var i=0;i<16;i++)id+=(a[i]|256).toString(16).slice(1);\n'
      "Object.defineProperty(window,'$nativeBridgeDocumentProperty',\n"
      '{value:id});\n'
      "Object.defineProperty(window,'$nativeBridgeTokenProperty',\n"
      "{value:'$token'});\n"
      "Object.defineProperty(window,'StratumBridge',\n"
      '{value:Object.freeze({postMessage:function(d){\n'
      "s('message',id+':'+S(d));}}),\n"
      'enumerable:true,writable:false,configurable:false});\n'
      'var gone=false;\n'
      "window.addEventListener('pagehide',function(){\n"
      "s('bye',id);},true);\n"
      "window.addEventListener('pageshow',function(v){\n"
      "if(v.isTrusted&&v.persisted&&!gone)s('hello',id);},true);\n"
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
      '.observe(doc,{childList:true});\n'
      "s('hello',id);\n"
      '})();';
  return placeBridgeBootstrap(html, source);
}

/// Places the bootstrap [source], the bootstrap's JavaScript, before any
/// page script of [html]: in one `<script>` element right after a leading
/// `<!DOCTYPE ...>` declaration (matched case-insensitively, allowing
/// leading whitespace and HTML comments before it), or first when [html]
/// has none. The element's first statement removes the element itself, for
/// every bootstrap, web and native; the web frame's `srcdoc` attribute in
/// the app window keeps the render's nonce, so a re-insertion reloads the
/// document and its handshake.
///
/// One placement serves the web and native bootstraps: a
/// script before the doctype would put a top-level native document in
/// quirks mode. Each comment ends where the HTML tokenizer ends it, so
/// markup after an early end keeps a later doctype from leading.
String placeBridgeBootstrap(String html, String source) {
  final script = '<script>$_selfRemoval$source</script>';
  final end = leadingDoctypeEnd(html);
  if (end == null) return '$script$html';
  return html.replaceRange(end, end, script);
}

/// Counts the code units [leadingDoctypeEnd] reads.
@visibleForTesting
final class HtmlScanTally {
  /// Code units read, over every scan given this tally.
  int units = 0;
}

/// Returns the index just past the `>` of the leading doctype of [html], or
/// null when none leads.
///
/// Whitespace and comments may come first. A comment ends at once as `<!-->`
/// or `<!--->`, else at its first `-->` or `--!>`, as in the HTML tokenizer.
/// An end one later lets a comment swallow a page script that runs before the
/// bootstrap, and a search that runs on to a later end backtracks
/// exponentially with no doctype, so one forward pass reads each code unit
/// once. A [tally] counts the code units each step reads.
@visibleForTesting
int? leadingDoctypeEnd(String html, {HtmlScanTally? tally}) {
  const doctype = '<!doctype';
  const opener = '<!--';
  var cursor = 0;
  while (cursor < html.length) {
    final start = cursor;
    while (cursor < html.length && _isRegExpSpace(html.codeUnitAt(cursor))) {
      cursor++;
    }
    tally?.units += cursor - start;
    if (cursor == html.length) return null;
    if (html.startsWith(opener, cursor)) {
      tally?.units += opener.length;
      final end = _commentEnd(html, cursor + opener.length, tally);
      if (end == null) return null;
      cursor = end;
      continue;
    }
    if (!_startsWithIgnoreCase(html, cursor, doctype)) return null;
    tally?.units += doctype.length;
    final close = html.indexOf('>', cursor + doctype.length);
    tally?.units +=
        (close < 0 ? html.length : close + 1) - cursor - doctype.length;
    return close < 0 ? null : close + 1;
  }
  return null;
}

/// Returns the index just past the end of the comment whose body starts at
/// [from], or null when it has none.
int? _commentEnd(String html, int from, HtmlScanTally? tally) {
  final end = _findCommentEnd(html, from);
  tally?.units += (end ?? html.length) - from;
  return end;
}

int? _findCommentEnd(String html, int from) {
  if (html.startsWith('>', from)) return from + 1;
  if (html.startsWith('->', from)) return from + 2;
  for (var i = from; i + 2 < html.length; i++) {
    if (html.codeUnitAt(i) != _dash || html.codeUnitAt(i + 1) != _dash) {
      continue;
    }
    final third = html.codeUnitAt(i + 2);
    if (third == _greaterThan) return i + 3;
    if (third == _bang &&
        i + 3 < html.length &&
        html.codeUnitAt(i + 3) == _greaterThan) {
      return i + 4;
    }
  }
  return null;
}

const int _dash = 0x2D;
const int _bang = 0x21;
const int _greaterThan = 0x3E;

/// Matches the code units `\s` matches in a Dart `RegExp`.
bool _isRegExpSpace(int unit) =>
    (unit >= 0x09 && unit <= 0x0D) ||
    unit == 0x20 ||
    unit == 0xA0 ||
    unit == 0x1680 ||
    (unit >= 0x2000 && unit <= 0x200A) ||
    unit == 0x2028 ||
    unit == 0x2029 ||
    unit == 0x202F ||
    unit == 0x205F ||
    unit == 0x3000 ||
    unit == 0xFEFF;

/// Whether [html] holds the ASCII lowercase [word] at [at], in any case.
bool _startsWithIgnoreCase(String html, int at, String word) {
  if (at + word.length > html.length) return false;
  for (var i = 0; i < word.length; i++) {
    final unit = html.codeUnitAt(at + i);
    final lower = unit >= 0x41 && unit <= 0x5A ? unit + 0x20 : unit;
    if (lower != word.codeUnitAt(i)) return false;
  }
  return true;
}
