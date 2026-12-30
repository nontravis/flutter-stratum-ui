export 'package:flutter_stratum_ui/src/themes/config/escape_text.dart'
    show escapeZipText;

/// Why an install from a theme zip failed: the `code` of
/// `StratumRemoteThemeException`, one value per row of the error
/// catalog.
enum StratumRemoteThemeErrorCode {
  /// The id breaks the remote id rule: only `a-z`, `0-9`, `-`, `_`, and
  /// never `default`.
  invalidId,

  /// The checksum text is not `sha256:` and 64 hex digits.
  invalidChecksum,

  /// The SHA-256 of the bytes differs from the checksum.
  checksumMismatch,

  /// The bytes are not a zip the package reads.
  invalidArchive,

  /// The zip passes `maxEntries` or `maxBytes`.
  archiveTooLarge,

  /// An entry path is not a canonical relative path, or an entry is
  /// neither a file nor a folder, such as a symbolic link.
  unsafeEntryPath,

  /// No `theme.yaml` at a theme root.
  missingThemeFile,

  /// The theme file has problems; wraps `StratumThemeFormatException`.
  themeFormat,

  /// A font file, asset file, or illustration file the theme file names is
  /// not in the zip.
  missingEntry,

  /// An SVG file the theme file names, as an illustration file or an SVG
  /// asset slot, breaks an install rule.
  unsafeSvg,

  /// A Lottie asset slot holds pictures over the decode budget, alone or
  /// together, or a file that is no picture the install reads, a sound
  /// included; or its file is not plain JSON, nests too deep, or is a
  /// `.lottie` zip the install cannot read.
  unsafeLottie;

  static final _capital = RegExp('[A-Z]');

  /// The catalog code, the name in snake_case, such as `invalid_id`.
  String get key =>
      name.replaceAllMapped(_capital, (match) => '_${match[0]!.toLowerCase()}');
}

/// A failed install step, thrown by the pure-Dart steps of
/// `lib/src/themes/remote/` and turned into `StratumRemoteThemeException`
/// by the installer. Internal: not exported.
final class RemoteThemeFailure implements Exception {
  const new(this.code, this.message, {this.path, this.measured});

  /// The failed step's code.
  final StratumRemoteThemeErrorCode code;

  /// What failed, for a person reading the log.
  final String message;

  /// The entry path as the zip holds it, for `unsafeEntryPath`,
  /// `missingEntry`, `unsafeSvg`, `unsafeLottie`, and a path held twice:
  /// untrusted text, escaped before it is logged or shown.
  final String? path;

  /// The measured count or size, for `archiveTooLarge` and for an
  /// `unsafeLottie` zip past the same caps, or the file's byte size, for an
  /// `unsafeSvg` size failure.
  final int? measured;

  @override
  String toString() => 'RemoteThemeFailure(${code.key}): $message';
}
