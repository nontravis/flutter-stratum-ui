import 'package:stratum_lint/src/rules/restricted_import.dart';
import 'package:stratum_lint/src/stratum_file.dart';
import 'package:test/test.dart';

const _themes = 'lib/src/themes/a.dart';
const _common = 'lib/src/components/common/a.dart';
const _category = 'lib/src/components/control/a.dart';
const _application = 'lib/src/application/a.dart';

StratumFile _lib(String path) => StratumFile(StratumApp.library, path);

String? _layerProblem(String from, String target) =>
    importProblem(_lib(from), ImportEdge(uri: '../x.dart', targetPath: target));

String? _uriProblem(
  String uri, {
  String from = _category,
  List<String>? shownNames,
  StratumApp app = StratumApp.library,
}) => importProblem(
  StratumFile(app, from),
  ImportEdge(uri: uri, shownNames: shownNames),
);

void main() {
  group('layerOf', () {
    test('maps each folder to its layer and barrels to none', () {
      expect(layerOf('lib/src/themes/a.dart'), StratumLayer.themes);
      expect(layerOf('lib/src/animations/a.dart'), StratumLayer.themes);
      expect(layerOf('lib/src/extensions/a.dart'), StratumLayer.themes);
      expect(layerOf(_common), StratumLayer.common);
      expect(layerOf(_category), StratumLayer.category);
      expect(layerOf(_application), StratumLayer.application);
      expect(layerOf('lib/flutter_stratum_ui.dart'), isNull);
      expect(layerOf('lib/src/src.dart'), isNull);
      expect(layerOf('lib/src/components/components.dart'), isNull);
      expect(layerOf('lib/testing.dart'), isNull);
    });
  });

  group('layer row', () {
    test('a common file importing a category file breaks the layer order', () {
      expect(_layerProblem(_common, _category), contains('Layers build only'));
    });

    test('a category file importing a common file is fine', () {
      expect(_layerProblem(_category, _common), isNull);
    });

    test(
      'a themes file importing a category or application file breaks it',
      () {
        expect(_layerProblem(_themes, _category), isNotNull);
        expect(_layerProblem(_themes, _application), isNotNull);
      },
    );

    test('a category file importing the application layer breaks it', () {
      expect(_layerProblem(_category, _application), isNotNull);
    });

    test('a themes-layer file may import only the named common files', () {
      for (final from in [
        'lib/src/themes/a.dart',
        'lib/src/extensions/a.dart',
        'lib/src/animations/a.dart',
      ]) {
        for (final target in themesMayImportFromCommon) {
          expect(_layerProblem(from, target), isNull, reason: '$from $target');
        }
      }
      expect(
        _layerProblem(
          'lib/src/themes/a.dart',
          'lib/src/components/common/layout/row_layout.dart',
        ),
        isNotNull,
      );
    });

    test('the named common files are exactly the documented ones', () {
      expect(themesMayImportFromCommon, {
        'lib/src/components/common/responsive/window_size_scope.dart',
        'lib/src/components/common/responsive/screen_radius_scope.dart',
        'lib/src/components/common/responsive/keyboard_visibility_scope.dart',
        'lib/src/components/common/model/widget_style.dart',
        'lib/src/components/common/model/image_blur_filter.dart',
        'lib/src/components/common/model/text_style/stratum_text_style.dart',
        'lib/src/components/common/responsive/device_window.dart',
        'lib/src/components/common/layout/scrim.dart',
      });
    });

    test('a common file does not gain the themes exception', () {
      expect(
        _layerProblem(_common, 'lib/src/components/control/chat/x.dart'),
        isNotNull,
      );
    });

    test('animations and extensions sit in the themes layer', () {
      expect(
        _layerProblem('lib/src/animations/a.dart', 'lib/src/themes/b.dart'),
        isNull,
      );
      expect(
        _layerProblem('lib/src/themes/b.dart', 'lib/src/extensions/c.dart'),
        isNull,
      );
    });

    test('category files may import each other', () {
      expect(
        _layerProblem(
          'lib/src/components/control/a.dart',
          'lib/src/components/display/b.dart',
        ),
        isNull,
      );
    });

    test('an unlayered barrel is never checked', () {
      expect(_layerProblem('lib/src/src.dart', _application), isNull);
    });

    test('an unlayered target is never a violation', () {
      expect(_layerProblem(_common, 'lib/src/src.dart'), isNull);
    });

    test('a file under test/ is never layer-checked', () {
      expect(
        importProblem(
          _lib('test/a_test.dart'),
          const ImportEdge(uri: 'x', targetPath: _application),
        ),
        isNull,
      );
    });

    test('an edge without a package target is not layer-checked', () {
      expect(_uriProblem('package:other/o.dart', from: _common), isNull);
    });
  });

  group('material row', () {
    test('the SDK Material library is refused in lib', () {
      expect(
        _uriProblem('package:flutter/material.dart'),
        contains('material_ui'),
      );
    });

    test('a top-level lib file may not import it either', () {
      expect(
        _uriProblem('package:flutter/material.dart', from: 'lib/testing.dart'),
        contains('material_ui'),
      );
    });

    test('a test file and another app may import it', () {
      expect(
        _uriProblem('package:flutter/material.dart', from: 'test/a_test.dart'),
        isNull,
      );
      expect(
        _uriProblem(
          'package:flutter/material.dart',
          from: 'lib/a.dart',
          app: StratumApp.widgetbook,
        ),
        isNull,
      );
    });

    test('the widgets library is fine', () {
      expect(_uriProblem('package:flutter/widgets.dart'), isNull);
    });
  });

  group('octo row', () {
    test('show OctoImage alone is fine', () {
      expect(
        _uriProblem(
          'package:octo_image/octo_image.dart',
          shownNames: ['OctoImage'],
        ),
        isNull,
      );
    });

    test('no show is refused', () {
      expect(_uriProblem('package:octo_image/octo_image.dart'), isNotNull);
    });

    test('show of more names is refused', () {
      expect(
        _uriProblem(
          'package:octo_image/octo_image.dart',
          shownNames: ['OctoImage', 'OctoSet'],
        ),
        isNotNull,
      );
    });
  });

  group('fl_chart row', () {
    test('inside the engine folder is fine', () {
      expect(
        _uriProblem(
          'package:fl_chart/fl_chart.dart',
          from: 'lib/src/components/display/chart_graph/engine/a.dart',
        ),
        isNull,
      );
    });

    test('outside the engine folder is refused', () {
      expect(
        _uriProblem(
          'package:fl_chart/fl_chart.dart',
          from: 'lib/src/components/display/chart_graph/a.dart',
        ),
        contains('engine/'),
      );
    });
  });

  group('gpt_markdown row', () {
    test('inside the markdown folder is fine', () {
      expect(
        _uriProblem(
          'package:gpt_markdown/gpt_markdown.dart',
          from: 'lib/src/components/control/chat/markdown/a.dart',
        ),
        isNull,
      );
    });

    test('outside the markdown folder is refused', () {
      expect(
        _uriProblem('package:gpt_markdown/gpt_markdown.dart'),
        contains('chat/markdown/'),
      );
    });
  });

  group('chat engine row', () {
    const view = 'lib/src/components/control/chat/view/a.dart';

    test('both engine packages are fine inside chat/view', () {
      expect(
        _uriProblem('package:flutter_chat_ui/flutter_chat_ui.dart', from: view),
        isNull,
      );
      expect(
        _uriProblem(
          'package:flutter_chat_core/flutter_chat_core.dart',
          from: view,
        ),
        isNull,
      );
    });

    test('an import outside chat/view is refused', () {
      expect(
        _uriProblem('package:flutter_chat_ui/flutter_chat_ui.dart'),
        contains('chat/view/'),
      );
      expect(
        _uriProblem('package:flutter_chat_core/flutter_chat_core.dart'),
        isNotNull,
      );
    });

    test('a top-level lib file may not export the chat engine', () {
      expect(
        _uriProblem(
          'package:flutter_chat_ui/flutter_chat_ui.dart',
          from: 'lib/flutter_stratum_ui.dart',
        ),
        contains('chat/view/'),
      );
    });
  });

  group('remote io row', () {
    test('dart:io under themes/remote is refused', () {
      expect(
        _uriProblem('dart:io', from: 'lib/src/themes/remote/a.dart'),
        contains('themes/remote/'),
      );
    });

    test('dart:io elsewhere is fine', () {
      expect(_uriProblem('dart:io', from: 'lib/src/themes/a.dart'), isNull);
    });
  });

  group('example barrel row', () {
    const example = StratumApp.example;
    const lib = 'lib/a.dart';

    test('a src import from example lib is refused', () {
      expect(
        _uriProblem(
          'package:flutter_stratum_ui/src/src.dart',
          from: lib,
          app: example,
        ),
        contains('flutter_stratum_ui.dart'),
      );
    });

    test('the public barrel is fine', () {
      expect(
        _uriProblem(
          'package:flutter_stratum_ui/flutter_stratum_ui.dart',
          from: lib,
          app: example,
        ),
        isNull,
      );
    });

    test('the same import from a library file is not this row', () {
      expect(
        _uriProblem('package:flutter_stratum_ui/src/src.dart', from: lib),
        isNull,
      );
    });

    test('the same import from an example test file is fine', () {
      expect(
        _uriProblem(
          'package:flutter_stratum_ui/src/src.dart',
          from: 'test/a_test.dart',
          app: example,
        ),
        isNull,
      );
    });
  });
}
