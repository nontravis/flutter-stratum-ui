import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/source/line_info.dart';

/// One comment as a reader sees it: a run of `//` or of `///` lines that are
/// adjacent, or one block comment.
final class CommentBlock {
  /// Creates the block spanning [offset] to [end] that reads as [text].
  const CommentBlock({
    required this.offset,
    required this.end,
    required this.text,
  });

  /// Where the first comment marker starts.
  final int offset;

  /// Where the last comment ends, exclusive.
  final int end;

  /// The words, with markers stripped and each whitespace run as one space.
  final String text;
}

/// Every comment block of [unit], in source order.
List<CommentBlock> commentBlocks(CompilationUnit unit, LineInfo lineInfo) {
  final blocks = <CommentBlock>[];
  var token = unit.beginToken;
  while (true) {
    var run = <Token>[];
    for (
      Token? comment = token.precedingComments;
      comment != null;
      comment = comment.next
    ) {
      if (run.isNotEmpty && !_continues(run.last, comment, lineInfo)) {
        blocks.add(_blockOf(run));
        run = [];
      }
      run.add(comment);
    }
    if (run.isNotEmpty) blocks.add(_blockOf(run));
    if (token.isEof) return blocks;
    token = token.next!;
  }
}

bool _continues(Token previous, Token next, LineInfo lineInfo) =>
    _isLineComment(previous) &&
    _isLineComment(next) &&
    _isDocComment(previous) == _isDocComment(next) &&
    lineInfo.getLocation(next.offset).lineNumber ==
        lineInfo.getLocation(previous.offset).lineNumber + 1;

bool _isLineComment(Token comment) => comment.lexeme.startsWith('//');

bool _isDocComment(Token comment) => comment.lexeme.startsWith('///');

CommentBlock _blockOf(List<Token> comments) => CommentBlock(
  offset: comments.first.offset,
  end: comments.last.end,
  text: comments.map(_wordsOf).join(' ').replaceAll(_whitespace, ' ').trim(),
);

final RegExp _whitespace = RegExp(r'\s+');
final RegExp _lineMarker = RegExp('^///?');
final RegExp _blockEnds = RegExp(r'^/\*+|\*+/$');
final RegExp _starMargin = RegExp(r'^\s*\*', multiLine: true);

String _wordsOf(Token comment) => _isLineComment(comment)
    ? comment.lexeme.replaceFirst(_lineMarker, '')
    : comment.lexeme.replaceAll(_blockEnds, '').replaceAll(_starMargin, '');
