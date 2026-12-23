import 'dart:convert';
import 'dart:io';

/// Thrown when the analyzer cannot resolve the package of a lint root, so the
/// rules would pass what they cannot see.
final class UnresolvedRootException implements Exception {
  /// Creates the exception for [root].
  const UnresolvedRootException(
    this.root, {
    required this.command,
    required this.packageFolder,
  });

  /// The lint root that stayed unresolved.
  final String root;

  /// The command that resolves it, `flutter pub get` or `dart pub get`.
  final String command;

  /// The folder to run [command] in.
  final String packageFolder;

  @override
  String toString() =>
      'the root $root is not resolved: its package config is missing or '
      'belongs to another checkout; run `$command` in $packageFolder';
}

const _packageConfig = '.dart_tool/package_config.json';
final _flutterSdk = RegExp(r'sdk:\s*flutter\b');

/// Throws [UnresolvedRootException] unless the package config that the
/// analyzer reads for [root], the nearest one above it, lists the package that
/// holds [root].
void checkResolved(String root) {
  final package = _nearest(root, 'pubspec.yaml') ?? root;
  final folder = _nearest(package, _packageConfig);
  if (folder != null && _lists(File('$folder/$_packageConfig'), package))
    return;
  final pubspec = File('$package/pubspec.yaml');
  final flutter =
      pubspec.existsSync() && _flutterSdk.hasMatch(pubspec.readAsStringSync());
  throw UnresolvedRootException(
    root,
    command: flutter ? 'flutter pub get' : 'dart pub get',
    packageFolder: package,
  );
}

/// The closest of [from] and its ancestors that holds [file].
String? _nearest(String from, String file) {
  var folder = Directory(from).absolute;
  while (true) {
    if (File('${folder.path}/$file').existsSync()) return folder.path;
    if (folder.parent.path == folder.path) return null;
    folder = folder.parent;
  }
}

/// Whether the package config [config] places a package in [folder].
bool _lists(File config, String folder) {
  final Object? json;
  try {
    json = jsonDecode(config.readAsStringSync());
  } on FormatException {
    return false;
  }
  if (json case {'packages': final List<Object?> packages}) {
    final base = config.absolute.uri;
    final wanted = _folderUri(Directory(folder).absolute.uri);
    return packages.any(
      (package) => switch (package) {
        {'rootUri': final String uri} =>
          _folderUri(base.resolve(uri)) == wanted,
        _ => false,
      },
    );
  }
  return false;
}

Uri _folderUri(Uri uri) {
  final path = uri.normalizePath();
  return path.path.endsWith('/') ? path : path.replace(path: '${path.path}/');
}
