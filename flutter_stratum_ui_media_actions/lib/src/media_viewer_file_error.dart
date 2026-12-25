import 'dart:io';

/// What stands in a report for an error of the file system or of a program
/// this package ran, whose own text holds a path and so a private file name.
final class MediaViewerFileError implements Exception {
  /// Creates an error of the [type] and the [code] the system gave, if any.
  const new(this.type, this.code);

  /// The name of the original error's class.
  final String type;

  /// The system's error number, or the program's exit code.
  final int? code;

  @override
  String toString() => code == null ? type : '$type: system error $code';
}

/// The same [error], or its [MediaViewerFileError] when it may hold a path.
Object withoutPath(Object error) => switch (error) {
  PathNotFoundException(:final osError) => MediaViewerFileError(
    'PathNotFoundException',
    osError?.errorCode,
  ),
  PathAccessException(:final osError) => MediaViewerFileError(
    'PathAccessException',
    osError?.errorCode,
  ),
  FileSystemException(:final osError) => MediaViewerFileError(
    'FileSystemException',
    osError?.errorCode,
  ),
  ProcessException(:final errorCode) => MediaViewerFileError(
    'ProcessException',
    errorCode,
  ),
  _ => error,
};
