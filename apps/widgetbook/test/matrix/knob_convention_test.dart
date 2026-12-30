import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_widgetbook/components.g.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';

import '../support/catalog_pages.dart';
import '../support/knob_convention.dart';

const String _preamble = '''
typedef ItemChanged = void Function(int index);
class Base extends StatelessWidget {
  const Base({super.key, this.onBaseTap});
  final VoidCallback? onBaseTap;
}
''';

List<String> _problems(String body, {String constructor = ''}) {
  final sources = <String>['$_preamble\n$body'];
  final index = classIndexOfSources(sources);
  final typedefs = functionTypedefsOfSources(sources);
  return constructorOrderProblems(
    'Subject',
    constructor,
    constructorParams('Subject', constructor, index, typedefs),
  );
}

String _widget(String parameters, {String fields = ''}) =>
    '''
class Subject extends Base {
  const Subject({$parameters});
  $fields
}
''';

/// The name a page's story file gives its catalog component.
String _catalogNameOf(CatalogPage page) =>
    RegExp(r"ComponentMeta\(\s*name: '([^']+)'")
        .firstMatch(File(page.storyFile).readAsStringSync())!
        .group(1)!;

void main() {
  group('constructor group order', () {
    test('a constructor in group order gives no problem', () {
      final problems = _problems(
        _widget(
          'super.key, this.label, this.itemBuilder, this.style, this.size, '
          'this.disabled, super.themeMode, this.onTap, this.customStyle, '
          'this.metrics, this.tagMetrics',
          fields:
              'final String? label; final Widget Function(int)? itemBuilder; '
              'final VoidCallback? onTap;',
        ),
      );
      expect(problems, isEmpty);
    });

    test('a look param before a content param names the look param', () {
      final problems = _problems(
        _widget(
          'this.style, this.label',
          fields: 'final Object? style; final String? label;',
        ),
      );
      expect(problems, hasLength(1));
      expect(problems.single, contains('Subject.new(style)'));
      expect(problems.single, contains('look before content'));
    });

    test('one misplaced param gives one problem naming it, not the params '
        'after it', () {
      final problems = _problems(
        _widget(
          'this.metrics, this.label, this.style',
          fields: 'final Object? metrics, label, style;',
        ),
      );
      expect(problems, hasLength(1));
      expect(problems.single, contains('Subject.new(metrics)'));
      expect(problems.single, contains('override before content'));
    });

    test('a callback after an override gives one problem', () {
      final cases = <String, String>{
        'VoidCallback': 'final VoidCallback? onTap;',
        'inline function type': 'final void Function(int)? onTap;',
        'local typedef': 'final ItemChanged? onTap;',
      };
      for (final entry in cases.entries) {
        final problems = _problems(
          _widget('this.metrics, this.onTap', fields: entry.value),
        );
        expect(problems, hasLength(1), reason: entry.key);
        expect(problems.single, contains('(metrics)'), reason: entry.key);
        expect(problems.single, contains('override before callback'));
      }
    });

    test('a function-typed field of a local typedef counts as a callback', () {
      final problems = _problems(
        _widget(
          'this.customStyle, this.onChange',
          fields: 'final ItemChanged onChange;',
        ),
      );
      expect(problems, hasLength(1));
      expect(problems.single, contains('(customStyle)'));
    });

    test(
      'an on param of an old-style function typedef counts as a callback',
      () {
        final problems = _problems('''
typedef void OldChanged(int x);
class Subject extends Base {
  const Subject({this.customStyle, this.onChange});
  final Object? customStyle;
  final OldChanged? onChange;
}
''');
        expect(problems, hasLength(1));
        expect(problems.single, contains('(customStyle)'));
        expect(problems.single, contains('override before callback'));
      },
    );

    test('a bool onColor and a builder are content, not callbacks', () {
      final problems = _problems(
        _widget(
          'this.onColor, this.itemBuilder, this.style',
          fields:
              'final bool onColor; final Widget Function(int) itemBuilder; '
              'final Object? style;',
        ),
      );
      expect(problems, isEmpty);
      final late = _problems(
        _widget(
          'this.style, this.onColor, this.itemBuilder',
          fields:
              'final bool onColor; final Widget Function(int) itemBuilder; '
              'final Object? style;',
        ),
      );
      expect(late, hasLength(1));
      expect(late.single, contains('(style)'));
    });

    test('a super callback takes the type its superclass declares', () {
      final problems = _problems('''
class Subject extends Base {
  const Subject({super.onBaseTap, this.label});
  final String? label;
}
''');
      expect(problems, hasLength(1));
      expect(problems.single, contains('(onBaseTap)'));
    });

    test('key not first gives one problem', () {
      final problems = _problems(
        _widget('this.label, super.key', fields: 'final String? label;'),
      );
      expect(problems, hasLength(1));
      expect(problems.single, contains('(label)'));
      expect(problems.single, contains('content before key'));
    });

    test('a positional param is never reported', () {
      final problems = _problems('''
class Subject extends Base {
  const Subject(this.onTap, this.style, {this.label});
  final Object? style;
  final String? label;
  final VoidCallback onTap;
}
''');
      expect(problems, isEmpty);
    });

    test('each fixed order inside a group is checked', () {
      final cases = <String, String>{
        'look': 'this.variant, this.style',
        'size': 'this.customWidth, this.customSize',
        'state': 'this.loading, this.disabled',
        'override': 'this.metrics, this.customStyle',
      };
      for (final entry in cases.entries) {
        final fields = <String>[
          for (final name in entry.value.split(', '))
            'final Object? ${name.substring(5)};',
        ].join();
        final problems = _problems(_widget(entry.value, fields: fields));
        expect(problems, hasLength(1), reason: entry.key);
      }
      final inOrder = _problems(
        _widget(
          'this.style, this.variant, this.color, this.type, this.size, '
          'this.customSize, this.customWidth, this.customHeight, this.state, '
          'this.disabled, this.loading, this.customStyle, this.metrics, '
          'this.tagMetrics, this.barMetrics',
          fields:
              'final Object? style, variant, color, type, size, customSize, '
              'customWidth, customHeight, state, disabled, loading, '
              'customStyle, metrics, tagMetrics, barMetrics;',
        ),
      );
      expect(inOrder, isEmpty);
    });

    test('themeMode sits after state and before callbacks', () {
      final late = _problems(
        _widget(
          'super.themeMode, this.disabled',
          fields: 'final bool disabled = false;',
        ),
      );
      expect(late, hasLength(1));
      expect(late.single, contains('themeMode before state'));
    });

    test('a super param counts by its name', () {
      final problems = _problems('''
class Subject extends Base {
  const Subject({super.themeMode, super.size, this.label});
  final String? label;
}
''');
      expect(problems, hasLength(2));
    });

    test('a second public constructor out of order gives its own problem', () {
      const source = '''
class Subject extends Base {
  const Subject({this.label, this.style});
  const Subject.builder({this.style, this.label});
  const Subject._({this.style, this.label});
  final Object? style;
  final String? label;
}
''';
      final index = classIndexOfSources(['$_preamble\n$source']);
      expect(publicConstructors('Subject', index), ['', 'builder']);
      expect(_problems(source), isEmpty);
      final problems = _problems(source, constructor: 'builder');
      expect(problems, hasLength(1));
      expect(problems.single, contains('Subject.builder(style)'));
    });

    test('a private named initializing formal takes its public name and '
        'counts as a callback', () {
      final sources = [
        'class Subject { const Subject({this._onChanged, this._count = 0}); '
            'final ValueChanged<int>? _onChanged; final int _count; }',
      ];

      final params = constructorParams(
        'Subject',
        '',
        classIndexOfSources(sources),
        const <String>{},
      );

      expect(
        [for (final param in params) (param.name, param.isCallback)],
        [('onChanged', true), ('count', false)],
      );
    });

    test('a const new source parses to its params', () {
      final index = classIndexOfSources([
        '''
class Subject extends StatelessWidget {
  const new({super.key, this.label, super.themeMode});
  final String? label;
}
''',
      ]);
      final params = constructorParams('Subject', '', index, const {});
      expect(params.map((p) => p.name), ['key', 'label', 'themeMode']);
      expect(params.every((p) => p.isNamed), isTrue);
    });

    test('named params sort into group order with the author order kept inside a group', () {
      const source = '''
class Subject extends Base {
  const Subject({
    this.metrics,
    this.onTap,
    this.disabled,
    this.size,
    this.style,
    this.second,
    super.key,
    this.first,
  });
  final Object? metrics, disabled, size, style, second, first;
  final VoidCallback? onTap;
}
''';
      final sources = <String>['$_preamble\n$source'];
      final index = classIndexOfSources(sources);
      final params = constructorParams(
        'Subject',
        '',
        index,
        functionTypedefsOfSources(sources),
      );
      expect(namedParamsInOrder(params), [
        'key',
        'second',
        'first',
        'style',
        'size',
        'disabled',
        'onTap',
        'metrics',
      ]);
    });

    test('an on param whose type is not known as a function or a non-function '
        'fails loudly', () {
      const cases = <String, String>{
        'an SDK callback type outside the set': '''
class Subject extends Base {
  const Subject({this.onTapDown});
  final GestureTapDownCallback? onTapDown;
}
''',
        'a typedef of another typedef': '''
typedef Picked = ItemChanged;
class Subject extends Base {
  const Subject({this.onPick});
  final Picked? onPick;
}
''',
        'a super param whose base is a Flutter class': '''
class Subject extends StatelessWidget {
  const Subject({super.onTap});
}
''',
      };
      for (final entry in cases.entries) {
        expect(
          () => _problems(entry.value),
          throwsA(
            isA<StateError>().having(
              (error) => error.message,
              'message',
              contains('cannot tell whether'),
            ),
          ),
          reason: entry.key,
        );
      }
    });

    test('a class that declares its constructor in the class header fails '
        'loudly naming the class', () {
      expect(
        () => _problems('''
class const Subject({this.label}) extends Base {
  final String? label;
}
'''),
        throwsA(
          isA<StateError>().having(
            (error) => error.message,
            'message',
            contains('Subject'),
          ),
        ),
      );
    });

    test('shared params keep one relative order', () {
      final index = classIndexOfSources([
        '''
class A extends StatelessWidget {
  const A({this.one, this.two, this.three});
  final Object? one, two, three;
}
class B extends StatelessWidget {
  const B({this.two, this.extra, this.one});
  final Object? one, two, extra;
}
''',
      ]);
      expect(sharedOrderProblems('A', 'B', index, const {}), hasLength(1));
      expect(sharedOrderProblems('A', 'A', index, const {}), isEmpty);
    });
  });

  group('component classes', () {
    List<String> classesOf(String source) {
      final sources = <String>['$_preamble\n$source'];
      return componentClassesOfSources(sources, classIndexOfSources(sources));
    }

    test('a class on a widget base counts, whatever the base is named', () {
      final classes = classesOf('''
class ViaStateless extends StatelessWidget {}
class ViaSemantics extends Semantics {}
class ViaIgnorePointer extends IgnorePointer {}
class ViaBase extends Base {}
class _Private extends StatelessWidget {}
''');
      expect(classes, [
        'Base',
        'ViaBase',
        'ViaIgnorePointer',
        'ViaSemantics',
        'ViaStateless',
      ]);
    });

    test('a class on a known non-widget base does not count', () {
      expect(classesOf('class Holder extends ChangeNotifier {}'), ['Base']);
    });

    test('a class on a base that is neither known fails loudly naming the '
        'class', () {
      expect(
        () => classesOf('class Mystery extends SomeNewBase {}'),
        throwsA(
          isA<StateError>().having(
            (error) => error.message,
            'message',
            allOf(contains('Mystery'), contains('SomeNewBase')),
          ),
        ),
      );
    });
  });

  group('component constructors', () {
    final source = Directory('../../flutter_stratum_ui/lib/src');
    final components = Directory('../../flutter_stratum_ui/lib/src/components');
    final index = classIndex([source]);
    final typedefs = functionTypedefs([source]);

    test('every component class name is unique under lib/src', () {
      expect(duplicateClassProblems([source]), isEmpty);
    });

    test('every component constructor keeps the group order', () {
      final problems = <String>[];
      final classes = componentClasses(components, index);
      expect(classes, isNotEmpty);
      for (final className in classes) {
        for (final constructor in publicConstructors(className, index)) {
          problems.addAll(
            constructorOrderProblems(
              className,
              constructor,
              constructorParams(className, constructor, index, typedefs),
            ),
          );
        }
      }
      expect(problems, isEmpty, reason: problems.join('\n'));
    });

    test('shared knob classes keep shared params in one order', () {
      final problems = <String>[
        ...sharedOrderProblems(
          'StratumCircleAvatar',
          'StratumSquaredAvatar',
          index,
          typedefs,
        ),
        ...sharedOrderProblems('ColumnLayout', 'RowLayout', index, typedefs),
      ];
      expect(problems, isEmpty, reason: problems.join('\n'));
    });
  });
  group('helper knob', () {
    CatalogPage page(String component) => CatalogPage(
      storyFile: 'lib/display/subject.stories.dart',
      component: component,
      constructor: '',
      knobsClass: 'SubjectKnobs',
    );

    test('a page holding the helper and not the callback gives no problem', () {
      expect(
        helperKnobProblems(page('StratumTag'), ['label', 'removable']),
        isEmpty,
      );
    });

    test('a page holding the callback own knob gives one problem', () {
      final problems = helperKnobProblems(page('StratumTag'), [
        'label',
        'removable',
        'onRemove',
      ]);
      expect(problems, ['subject: onRemove has a knob of its own']);
    });

    test('a page missing the helper gives one problem', () {
      final problems = helperKnobProblems(page('ModalLayout'), ['style']);
      expect(problems, ['subject: onClose needs the helper knob closable']);
    });

    test('a component outside the map gives no problem', () {
      expect(helperKnobProblems(page('StratumSpinner'), ['onTap']), isEmpty);
    });
  });

  group('a knob per param', () {
    final page = CatalogPage(
      storyFile: 'lib/display/subject.stories.dart',
      component: 'Subject',
      constructor: '',
      knobsClass: 'SubjectKnobs',
    );

    List<String> problems(
      String parameters,
      String fields,
      List<String> knobs, {
      Map<String, String> cannotOffer = const <String, String>{},
    }) {
      final sources = <String>[
        '$_preamble\n${_widget(parameters, fields: fields)}',
      ];
      return knobCoverageProblems(
        page,
        constructorParams(
          'Subject',
          '',
          classIndexOfSources(sources),
          functionTypedefsOfSources(sources),
        ),
        knobs,
        cannotOffer,
      );
    }

    const fields =
        'final String? label; final bool onColor = false; '
        'final Widget Function(int)? itemBuilder; '
        'final VoidCallback? onTap;';
    const parameters =
        'super.key, this.label, this.onColor, this.itemBuilder, this.onTap';

    test('knobs covering every non-key non-callback param give no problem', () {
      expect(
        problems(parameters, fields, ['label', 'onColor', 'itemBuilder']),
        isEmpty,
      );
    });

    test('a param with no knob gives one problem', () {
      expect(problems(parameters, fields, ['onColor', 'itemBuilder']), [
        'subject: label has no knob',
      ]);
    });

    test('a bool named like a callback needs a knob', () {
      expect(problems(parameters, fields, ['label', 'itemBuilder']), [
        'subject: onColor has no knob',
      ]);
    });

    test('a function-typed builder needs a knob', () {
      expect(problems(parameters, fields, ['label', 'onColor']), [
        'subject: itemBuilder has no knob',
      ]);
    });

    test('a knob named as a callback gives one problem', () {
      expect(
        problems(parameters, fields, [
          'label',
          'onColor',
          'itemBuilder',
          'onTap',
        ]),
        ['subject: onTap is a callback but has a knob'],
      );
    });

    test('key needs no knob', () {
      expect(problems('super.key', '', const <String>[]), isEmpty);
    });

    test('an internal param needs no knob', () {
      expect(
        problems('@internal this.label', fields, const <String>[]),
        isEmpty,
      );
    });

    test('a param whose field is internal needs no knob', () {
      expect(
        problems('this.label', '@internal final String? label;', const []),
        isEmpty,
      );
    });

    test('a knob for an internal param gives one problem', () {
      expect(problems('@internal this.label', fields, ['label']), [
        'subject: label is internal but has a knob',
      ]);
    });

    test('a cannotOffer entry silences its param', () {
      expect(
        problems(
          parameters,
          fields,
          ['onColor', 'itemBuilder'],
          cannotOffer: {'Subject.label': 'a controller'},
        ),
        isEmpty,
      );
    });
  });

  group('knob order', () {
    final page = CatalogPage(
      storyFile: 'lib/display/subject.stories.dart',
      component: 'Subject',
      constructor: '',
      knobsClass: 'SubjectKnobs',
    );
    const fields =
        'final String? label; final bool onColor = false; '
        'final int? count;';
    const parameters = 'super.key, this.label, this.onColor, this.count';

    List<String> problems(List<String> knobs) {
      final sources = <String>[
        '$_preamble\n${_widget(parameters, fields: fields)}',
      ];
      return knobOrderProblems(
        page,
        constructorParams(
          'Subject',
          '',
          classIndexOfSources(sources),
          functionTypedefsOfSources(sources),
        ),
        knobs,
      );
    }

    test('param knobs in constructor order then helper knobs give no '
        'problem', () {
      expect(problems(['label', 'onColor', 'count', 'removable']), isEmpty);
    });

    test('two param knobs swapped give one problem naming the later one', () {
      expect(problems(['label', 'count', 'onColor']), [
        'subject: knob onColor is out of constructor order',
      ]);
    });

    test('a helper knob before a param knob gives one problem', () {
      expect(problems(['label', 'removable', 'onColor', 'count']), [
        'subject: helper knob removable comes before a param knob',
      ]);
    });

    test('helper knobs among themselves are free', () {
      expect(
        problems(['label', 'onColor', 'count', 'removable', 'pressable']),
        isEmpty,
      );
      expect(
        problems(['label', 'onColor', 'count', 'pressable', 'removable']),
        isEmpty,
      );
    });
  });

  group('catalog page source', () {
    String sourceOf(String argsType) =>
        'const meta = Meta(StratumSubject.new, argsType: $argsType);';

    test('an unnamed or new knobs constructor reads as the unnamed one', () {
      for (final argsType in <String>['SubjectKnobs', 'SubjectKnobs.new']) {
        final page = catalogPageOfSource('a.stories.dart', sourceOf(argsType))!;
        expect(page.knobsClass, 'SubjectKnobs', reason: argsType);
        expect(page.knobsConstructor, '', reason: argsType);
      }
    });

    test(
      'a named knobs constructor is read, and its params give the knobs',
      () {
        final page = catalogPageOfSource(
          'a.stories.dart',
          sourceOf('SubjectKnobs.compact'),
        )!;
        expect(page.knobsClass, 'SubjectKnobs');
        expect(page.knobsConstructor, 'compact');
        final index = classIndexOfSources(<String>[
          '''
class SubjectKnobs {
  const SubjectKnobs({this.wrong});
  const SubjectKnobs.compact({this.label, this.count});
  final Object? wrong, label, count;
}
''',
        ]);
        expect(
          knobNames(page.knobsClass, index, constructor: page.knobsConstructor),
          ['label', 'count'],
        );
      },
    );
  });

  group('catalog wrappers', () {
    const wrappers = <String, (String, String)>{
      'SubjectPage': ('StratumSubject', 'text'),
    };
    const subject = '''
class StratumSubject {
  const StratumSubject({this.base});
  const StratumSubject.text({this.label, this.count});
  final Object? base, label, count;
}
''';

    List<String> problemsOf(
      String metaClass, {
      Map<String, (String, String)>? map,
    }) {
      final page = catalogPageOfSource(
        'a.stories.dart',
        'const meta = Meta($metaClass.new, argsType: SubjectKnobs.new);',
        wrappers: map ?? wrappers,
      )!;
      return catalogPageClassProblems(
        [page],
        classIndexOfSources(<String>[subject]),
        wrappers: map ?? wrappers,
      );
    }

    test('a mapped wrapper resolves to the component constructor', () {
      final page = catalogPageOfSource(
        'a.stories.dart',
        'const meta = Meta(SubjectPage.new, argsType: SubjectKnobs.new);',
        wrappers: wrappers,
      )!;
      expect(page.component, 'StratumSubject');
      expect(page.constructor, 'text');
      expect(
        constructorParams(
          page.component,
          page.constructor,
          classIndexOfSources(<String>[subject]),
          const <String>{},
        ).map((param) => param.name),
        ['label', 'count'],
      );
      expect(problemsOf('SubjectPage'), isEmpty);
    });

    test('a Meta class that is no component and no mapped wrapper gives one '
        'problem naming its story file', () {
      expect(problemsOf('OnlyInWidgetbook'), [
        'a.stories.dart: OnlyInWidgetbook is neither a component class nor a '
            'mapped catalog wrapper',
        'SubjectPage: no story file names this catalog wrapper',
      ]);
    });

    test('a wrapper entry no story file names gives one problem', () {
      expect(problemsOf('StratumSubject'), [
        'SubjectPage: no story file names this catalog wrapper',
      ]);
    });
  });

  group('class names', () {
    test('a public class name declared in two files is a problem', () {
      final directory = Directory.systemTemp.createTempSync('knob_names');
      addTearDown(() => directory.deleteSync(recursive: true));
      File(
        '${directory.path}/a.dart',
      ).writeAsStringSync('class Twice {}\nclass _Twice2 {}\nclass _Same {}');
      File('${directory.path}/b.dart')
          .writeAsStringSync('class Twice {}\nclass _Same {}');
      expect(duplicateClassProblems([directory]), [
        'Twice: declared more than once',
      ]);
    });

    test('a cannotOffer entry that names no catalog param is a problem', () {
      expect(
        staleCannotOfferProblems(
          const <String, String>{'Subject.gone': 'a controller'},
          const <String>{'Subject.label'},
        ),
        ['Subject.gone: names no param of a catalog page'],
      );
      expect(
        staleCannotOfferProblems(
          const <String, String>{'Subject.label': 'a controller'},
          const <String>{'Subject.label'},
        ),
        isEmpty,
      );
    });
  });

  group('catalog pages', () {
    final widgetbookLib = Directory('lib');
    final pages = catalogPages(widgetbookLib);
    final index = classIndex([widgetbookLib]);

    test('every public class name is unique under the widgetbook lib', () {
      expect(duplicateClassProblems([widgetbookLib]), isEmpty);
    });

    test('catalog pages match the runtime catalog', () {
      final runtime = <String>[
        for (final page in components)
          if (!isFoundation(page) &&
              !isTileGridPage(page) &&
              !functionPages.contains(page.name))
            if (page.stories.any(
              (story) =>
                  story.name == StoryNames.playground &&
                  story.args.safeList.isNotEmpty,
            ))
              page.name,
      ]..sort();
      final scanned = <String>[for (final page in pages) _catalogNameOf(page)]
        ..sort();
      expect(pages, isNotEmpty);
      expect(scanned, runtime);
      expect(
        pages.map((page) => page.component).toSet(),
        containsAll(helperKnobs.keys),
      );
    });

    test('every catalog Playground switches drawing callbacks with a helper '
        'knob', () {
      final problems = <String>[
        for (final page in pages)
          ...helperKnobProblems(
            page,
            knobNames(
              page.knobsClass,
              index,
              constructor: page.knobsConstructor,
            ),
          ),
      ];
      expect(problems, isEmpty, reason: problems.join('\n'));
    });

    test('every catalog page names a component class or a mapped wrapper', () {
      final problems = catalogPageClassProblems(
        pages,
        classIndex([Directory('../../flutter_stratum_ui/lib/src')]),
      );
      expect(problems, isEmpty, reason: problems.join('\n'));
    });

    test('every cannotOffer entry names a param of a catalog page', () {
      final typedefs = functionTypedefs([
        Directory('../../flutter_stratum_ui/lib/src'),
      ]);
      final componentIndex = classIndex([
        Directory('../../flutter_stratum_ui/lib/src'),
      ]);
      final named = <String>{
        for (final page in pages)
          for (final param in constructorParams(
            page.component,
            page.constructor,
            componentIndex,
            typedefs,
          ))
            '${page.component}.${param.name}',
      };
      expect(staleCannotOfferProblems(cannotOffer, named), isEmpty);
    });

    test('every catalog Playground has a knob per constructor param', () {
      final typedefs = functionTypedefs([
        Directory('../../flutter_stratum_ui/lib/src'),
      ]);
      final componentIndex = classIndex([
        Directory('../../flutter_stratum_ui/lib/src'),
      ]);
      final problems = <String>[
        for (final page in pages)
          ...knobCoverageProblems(
            page,
            constructorParams(
              page.component,
              page.constructor,
              componentIndex,
              typedefs,
            ),
            knobNames(
              page.knobsClass,
              index,
              constructor: page.knobsConstructor,
            ),
            cannotOffer,
          ),
      ];
      expect(problems, isEmpty, reason: problems.join('\n'));
    });

    test('every catalog Playground orders its knobs as the constructor', () {
      final typedefs = functionTypedefs([
        Directory('../../flutter_stratum_ui/lib/src'),
      ]);
      final componentIndex = classIndex([
        Directory('../../flutter_stratum_ui/lib/src'),
      ]);
      final problems = <String>[
        for (final page in pages)
          ...knobOrderProblems(
            page,
            constructorParams(
              page.component,
              page.constructor,
              componentIndex,
              typedefs,
            ),
            knobNames(
              page.knobsClass,
              index,
              constructor: page.knobsConstructor,
            ),
          ),
      ];
      expect(problems, isEmpty, reason: problems.join('\n'));
    });
  });
}
