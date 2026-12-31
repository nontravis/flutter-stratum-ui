import 'dart:typed_data';

/// The stand-in on the web, where the browser marks its own downloads.
Future<void> markAsDownloaded(String path) =>
    throw UnsupportedError('There are no local files on the web.');

/// The stand-in on the web, where the browser marks its own downloads.
Future<void> quarantine(String path) =>
    throw UnsupportedError('There are no local files on the web.');

/// The stand-in on the web, which has no local files.
Future<Uint8List> readStart(String path, int length) =>
    throw UnsupportedError('There are no local files on the web.');

/// The stand-in on the web, which has no local files.
Future<bool> isWindowsProgram(String path) =>
    throw UnsupportedError('There are no local files on the web.');

/// The stand-in on the web, which has no local files.
Future<T> withPrivateCopy<T>(
  String path,
  Future<T> Function(String copyPath) use,
) => throw UnsupportedError('There are no local files on the web.');

/// The stand-in on the web, where no copy is ever made.
Future<void> removeOpenedCopies() async {}

/// The stand-in on the web, where no file reaches the clipboard.
Future<void> clipPrivateCopy({
  required String name,
  required String? path,
  required Uint8List? bytes,
  required Future<void> Function(String copyPath) put,
  bool? isAndroid,
  bool? isWindows,
  DateTime? now,
}) => throw UnsupportedError('There are no local files on the web.');

/// The stand-in on the web, which has no local files.
Future<bool> openPrivateCopy({
  required String name,
  required String? path,
  required Uint8List? bytes,
  required Future<bool> Function(String copyPath) open,
}) => throw UnsupportedError('There are no local files on the web.');

/// The stand-in on the web, which has no local files.
Future<T> sharePrivateCopy<T>({
  required String name,
  required String? path,
  required Uint8List? bytes,
  required Future<T> Function(String copyPath) share,
  required bool Function(T answer) isKept,
}) => throw UnsupportedError('There are no local files on the web.');
