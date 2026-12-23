import 'package:meta/meta.dart';

final _notDigits = RegExp('[^0-9]');

/// The ASCII digits of [text], cut to [length].
@internal
String codeOf(String text, int length) {
  final digits = text.replaceAll(_notDigits, '');
  return digits.length > length ? digits.substring(0, length) : digits;
}

/// The code after an edit of the platform turns [before] into [after].
///
/// An insert at the end of at least [length] digits is a whole code, which
/// replaces [before]; any other edit keeps the first digits of [after].
@internal
String codeAfterEdit(String before, String after, int length) {
  if (after.startsWith(before)) {
    final inserted = codeOf(after.substring(before.length), length);
    if (inserted.length == length) return inserted;
  }
  return codeOf(after, length);
}
