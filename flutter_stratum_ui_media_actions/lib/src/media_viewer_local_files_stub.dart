/// The stand-in on the web, which has no local files.
Future<T> withPrivateCopy<T>(
  String path,
  Future<T> Function(String copyPath) use,
) => throw UnsupportedError('There are no local files on the web.');
