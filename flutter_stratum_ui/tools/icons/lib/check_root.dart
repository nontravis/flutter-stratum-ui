import 'dart:io';

/// The folder `--check` writes outputs under, standing in for the package root.
///
/// It sits one level below [temp], so an output path that climbs out of the
/// package (`../apps/...`) lands inside [temp] and goes with it.
Directory checkRoot(Directory temp) {
  return Directory('${temp.path}/package')..createSync();
}
