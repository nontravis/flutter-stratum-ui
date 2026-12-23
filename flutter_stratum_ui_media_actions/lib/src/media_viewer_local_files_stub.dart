/// The stand-in on the web, where the browser marks its own downloads.
Future<void> markAsDownloaded(String path) =>
    throw UnsupportedError('There are no local files on the web.');

/// The stand-in on the web, which has no local files.
Future<T> withPrivateCopy<T>(
  String path,
  Future<T> Function(String copyPath) use,
) => throw UnsupportedError('There are no local files on the web.');
