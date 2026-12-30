import 'package:flutter_stratum_ui/src/components/common/l10n/stratum_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/model/file/stratum_file_kind.dart';
import 'package:flutter_stratum_ui/src/components/common/model/file/stratum_file_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/file_name.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';

/// A file format that has a mark of its own, named by its extension.
///
/// Not exported: the file widgets draw it.
enum FileFormat {
  jpg(StratumFileKind.bitmap, ColorEnum.amber),
  png(StratumFileKind.bitmap, ColorEnum.amber),
  webp(StratumFileKind.bitmap, ColorEnum.amber),
  tiff(StratumFileKind.bitmap, ColorEnum.amber),
  heic(StratumFileKind.bitmap, ColorEnum.amber),
  svg(StratumFileKind.vector, ColorEnum.amber),
  eps(StratumFileKind.vector, ColorEnum.amber),
  avi(StratumFileKind.video, ColorEnum.blue),
  mp4(StratumFileKind.video, ColorEnum.blue),
  mov(StratumFileKind.video, ColorEnum.blue),
  mkv(StratumFileKind.video, ColorEnum.blue),
  mp3(StratumFileKind.music, ColorEnum.violet),
  wav(StratumFileKind.music, ColorEnum.violet),
  m4a(StratumFileKind.music, ColorEnum.violet),
  aiff(StratumFileKind.music, ColorEnum.violet),
  pdf(StratumFileKind.docs, ColorEnum.red),
  docx(StratumFileKind.docs, ColorEnum.blue),
  pptx(StratumFileKind.docs, ColorEnum.red),
  txt(StratumFileKind.docs, ColorEnum.gray),
  xlsx(StratumFileKind.spreadsheet, ColorEnum.green),
  csv(StratumFileKind.spreadsheet, ColorEnum.green),
  html(StratumFileKind.code, ColorEnum.teal),
  css(StratumFileKind.code, ColorEnum.teal),
  js(StratumFileKind.code, ColorEnum.teal),
  json(StratumFileKind.code, ColorEnum.teal),
  rar(StratumFileKind.other, ColorEnum.gray),
  zip(StratumFileKind.other, ColorEnum.gray);

  new(this.kind, this.hue);

  /// The family the format belongs to.
  final StratumFileKind kind;

  /// The theme hue of the format's mark.
  final ColorEnum hue;
}

final Map<String, FileFormat> _formatsByExtension = {
  for (final format in FileFormat.values) format.name: format,
};

/// The format whose extension ends [fileName], compared without case, or
/// null when the name has no dot, ends in a dot, or the extension has no mark.
///
/// Reads the ending of the [cleanFileName] of [fileName], so hidden and
/// text-direction characters cannot change the format.
FileFormat? fileFormatOf(String fileName) {
  final name = cleanFileName(fileName);
  final dot = name.lastIndexOf('.');
  if (dot < 0) return null;
  return fileFormatOfExtension(name.substring(dot + 1));
}

/// The format whose bare [extension], such as `pdf`, compared without case, or
/// null when the extension has no mark.
FileFormat? fileFormatOfExtension(String extension) =>
    _formatsByExtension[extension.toLowerCase()];

/// The built-in word a screen reader reads for a file: the word of [format]
/// when it has one, else the word of [kind], else the plain file word.
///
/// Presentation, text, and archive formats read their own word, since their
/// family is broader than they are.
String fileKindWord(
  FileFormat? format,
  StratumFileKind? kind,
  StratumLabels labels,
) {
  return switch (format) {
    FileFormat.pptx => labels.fileKindPresentation,
    FileFormat.txt => labels.fileKindText,
    FileFormat.rar || FileFormat.zip => labels.fileKindArchive,
    _ => switch (format?.kind ?? kind) {
      StratumFileKind.bitmap => labels.fileKindImage,
      StratumFileKind.vector => labels.fileKindVectorImage,
      StratumFileKind.video => labels.fileKindVideo,
      StratumFileKind.music => labels.fileKindAudio,
      StratumFileKind.docs => labels.fileKindDocument,
      StratumFileKind.spreadsheet => labels.fileKindSpreadsheet,
      StratumFileKind.code => labels.fileKindCode,
      StratumFileKind.other || null => labels.fileKindFile,
    },
  };
}

/// The style a file icon draws for [style]: the accent style, which a file
/// icon has no look for, draws as outline.
///
/// Pure: a release build strips the assert that refuses accent, so this runs
/// under test with asserts on.
StratumFileStyle fileIconStyleOf(StratumFileStyle style) =>
    style == StratumFileStyle.accent ? StratumFileStyle.outline : style;
