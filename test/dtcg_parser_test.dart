import 'dart:convert';
import 'dart:io';

import 'package:figma_token/src/figma_gen/classify.dart';
import 'package:figma_token/src/figma_gen/config.dart';
import 'package:figma_token/src/figma_gen/generator.dart';
import 'package:figma_token/src/figma_gen/model/dtcg_parser.dart';
import 'package:figma_token/src/figma_gen/model/raw_models.dart';
import 'package:figma_token/src/figma_gen/model/resolved_value.dart';
import 'package:figma_token/src/figma_gen/resolve/alias_resolver.dart';
import 'package:flutter_test/flutter_test.dart';

const String _samplePath = 'tool/fixtures/variables.sample.json';
const String _tokensDir = 'tool/fixtures/tokens';

Map<String, dynamic> _json(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

DtcgSource _dtcg(String name) =>
    DtcgSource(path: '$_tokensDir/$name', json: _json('$_tokensDir/$name'));

/// All three brand fixtures, sorted like the CLI expands a directory.
List<DtcgSource> _brandFiles() => [
  _dtcg('infiiti.json'),
  _dtcg('nissan.json'),
  _dtcg('tokens.json'),
];

/// The same merge the CLI performs for the configured `source:` list.
RawVariablesDocument _mergedDocument() => RawVariablesDocument.mergeAll([
  RawVariablesDocument.fromJson(_json(_samplePath)),
  parseDtcg(_brandFiles()),
]);

void main() {
  group('format detection', () {
    test('recognizes W3C design tokens vs Figma REST responses', () {
      expect(looksLikeDtcg(_json('$_tokensDir/tokens.json')), isTrue);
      expect(looksLikeDtcg(_json('$_tokensDir/infiiti.json')), isTrue);
      expect(looksLikeDtcg(_json(_samplePath)), isFalse);

      expect(looksLikeFigmaRest(_json(_samplePath)), isTrue);
      expect(looksLikeFigmaRest(_json('$_tokensDir/tokens.json')), isFalse);
    });

    test('rejects an empty source list', () {
      expect(() => parseDtcg(const []), throwsA(isA<DtcgParseException>()));
    });
  });

  group('parseDtcg (single file)', () {
    late RawVariablesDocument document;

    setUpAll(() {
      document = parseDtcg([_dtcg('tokens.json')]);
    });

    test('becomes one single-mode collection named after its mode', () {
      expect(document.collections, hasLength(1));
      final collection = document.collections.values.single;
      expect(collection.name, 'Value');
      expect(collection.modes.map((m) => m.name), ['Value']);
      expect(collection.defaultModeId, 'm0');
      expect(document.parseWarnings, isEmpty);
    });

    test('maps DTCG types onto Figma resolved types', () {
      expect(document.variables, hasLength(30));

      final fontSize = document.variables['dtcg-0:font-size/24']!;
      expect(fontSize.resolvedType, 'FLOAT');
      expect(fontSize.valuesByMode['m0'], 24);

      final weight = document.variables['dtcg-0:font-weight/300']!;
      expect(weight.resolvedType, 'FLOAT');
      expect(weight.valuesByMode['m0'], 300);

      final family = document.variables['dtcg-0:font-family/NI02']!;
      expect(family.resolvedType, 'STRING');
      expect(family.valuesByMode['m0'], 'NI02');
    });
  });

  group('parseDtcg (brand mode merge)', () {
    late RawVariablesDocument document;

    setUpAll(() {
      document = parseDtcg([_dtcg('nissan.json'), _dtcg('infiiti.json')]);
    });

    test('same structure in two files becomes one multi-mode collection', () {
      expect(document.collections, hasLength(1));
      final collection = document.collections.values.single;
      expect(collection.name, 'Infiniti / Nissan');
      expect(collection.modes.map((m) => m.name), ['Infiniti', 'Nissan']);
      expect(collection.defaultModeId, 'm0');
      expect(document.variables, hasLength(150));
    });

    test('every token carries one value per brand mode', () {
      final family = document.variables['dtcg-0:display/lg/font-family']!;
      expect(family.resolvedType, 'STRING');
      expect(family.valuesByMode, hasLength(2));
      expect(family.valuesByMode['m0'], 'II02'); // Infiniti
      expect(family.valuesByMode['m1'], 'NI02'); // Nissan

      final size = document.variables['dtcg-0:display/lg/font-size']!;
      expect(size.valuesByMode['m0'], 120);
      expect(size.valuesByMode['m1'], 120);
    });
  });

  group('parseDtcg (whole fixture directory)', () {
    test('three files yield two collections and 180 variables', () {
      final document = parseDtcg(_brandFiles());
      expect(document.collections, hasLength(2));
      expect(document.variables, hasLength(180));
      expect(document.parseWarnings, isEmpty);
      expect(
        document.collections.values.map((c) => c.name),
        containsAll(['Value', 'Infiniti / Nissan']),
      );
    });
  });

  group('DTCG references', () {
    const fixture = <String, dynamic>{
      r'$extensions': {'com.figma.modeName': 'Value'},
      'palette': {
        'blue': {
          r'$type': 'color',
          r'$value': {
            'colorSpace': 'srgb',
            'components': [0.0, 0.4, 0.9],
            'alpha': 1,
          },
        },
      },
      'semantic': {
        'link': {r'$type': 'color', r'$value': '{palette.blue}'},
      },
    };

    test('{ref} strings become VARIABLE_ALIAS values that resolve', () {
      final document = parseDtcg([
        const DtcgSource(path: 'refs.json', json: fixture),
      ]);
      expect(document.parseWarnings, isEmpty);

      final link = document.variables['dtcg-0:semantic/link']!;
      expect(link.valuesByMode['m0'], {
        'type': 'VARIABLE_ALIAS',
        'id': 'dtcg-0:palette/blue',
      });

      final resolved = AliasResolver(document).resolve(link.id, 'm0');
      expect(resolved, isA<ColorValue>());
      final color = resolved as ColorValue;
      expect(color.r, 0.0);
      expect(color.g, closeTo(0.4, 1e-9));
      expect(color.b, closeTo(0.9, 1e-9));
      expect(color.a, 1.0);
    });

    test('unresolved references warn and drop the token', () {
      final document = parseDtcg([
        const DtcgSource(
          path: 'broken.json',
          json: <String, dynamic>{
            'semantic': {
              'link': {r'$type': 'color', r'$value': '{missing.token}'},
            },
            'ok': {r'$type': 'number', r'$value': 4},
          },
        ),
      ]);
      expect(document.parseWarnings.single, contains('Unresolved reference'));
      expect(document.variables.keys, ['dtcg-0:ok']);
    });

    test('unsupported composite types warn and are skipped', () {
      final document = parseDtcg([
        const DtcgSource(
          path: 'mixed.json',
          json: <String, dynamic>{
            'card': {
              'shadow': {
                r'$type': 'shadow',
                r'$value': {'x': 0, 'y': 2, 'blur': 8},
              },
            },
            'spacing': {
              'small': {r'$type': 'number', r'$value': 8},
            },
          },
        ),
      ]);
      expect(document.parseWarnings.single, contains('Cannot determine'));
      expect(document.variables.keys, ['dtcg-0:spacing/small']);
    });

    test('a source with only unsupported tokens fails loudly', () {
      expect(
        () => parseDtcg([
          const DtcgSource(
            path: 'only-composites.json',
            json: <String, dynamic>{
              'card': {
                'shadow': {
                  r'$type': 'shadow',
                  r'$value': {'x': 0},
                },
              },
            },
          ),
        ]),
        throwsA(isA<DtcgParseException>()),
      );
    });
  });

  group('TokenClassifier (value-named scale leaves)', () {
    late TokenClassifier classifier;

    setUp(() {
      classifier = TokenClassifier(const CategoryKeywords());
    });

    ClassifiedToken classify(String name, String type) => classifier.classify(
      RawVariable(
        id: 'id',
        name: name,
        variableCollectionId: 'c',
        resolvedType: type,
        valuesByMode: const {},
        description: '',
      ),
    )!;

    test('font-size/24-style entries become size constants', () {
      expect(classify('font-size/24', 'FLOAT').category, TokenCategory.size);
      expect(classify('line-height/32', 'FLOAT').category, TokenCategory.size);
      expect(classify('font-weight/300', 'FLOAT').category, TokenCategory.size);
      expect(
        classify('letter-spacing/-0_5', 'FLOAT').category,
        TokenCategory.size,
      );
    });

    test('prop leaves still compose into text styles', () {
      expect(
        classify('display/lg/font-size', 'FLOAT').category,
        TokenCategory.typography,
      );
      expect(
        classify('typography/heading/h1/font-size', 'FLOAT').category,
        TokenCategory.typography,
      );
      expect(
        classify('display/lg/font-family', 'STRING').category,
        TokenCategory.typography,
      );
    });
  });

  group('RawVariablesDocument.mergeAll', () {
    test('combines collections and variables from both formats', () {
      final merged = _mergedDocument();
      expect(merged.collections, hasLength(5)); // 3 REST + 2 DTCG
      expect(merged.variables, hasLength(43 + 180));
      expect(merged.sourceLabel, isNull);
    });

    test('rejects colliding token ids', () {
      final document = RawVariablesDocument.fromJson(_json(_samplePath));
      expect(
        () => RawVariablesDocument.mergeAll([document, document]),
        throwsA(isA<ArgumentError>()),
      );
    });
  });

  group('TokenGenerator (merged REST + brand tokens end to end)', () {
    late GenerationResult result;

    setUpAll(() {
      result = const TokenGenerator().generate(
        _mergedDocument(),
        const FigmaGenConfig(),
      );
    });

    String file(String name) =>
        result.files.firstWhere((f) => f.relativePath == name).content;

    test('produces the merged file set without warnings', () {
      expect(result.warnings, isEmpty);
      expect(result.files.map((f) => f.relativePath), [
        'app_palette.g.dart',
        'app_colors.g.dart',
        'app_spacing.g.dart',
        'app_radius.g.dart',
        'app_sizes.g.dart',
        'app_strings.g.dart',
        'app_booleans.g.dart',
        'app_typography.g.dart',
        'app_typography_variants.g.dart',
        'app_shadows.g.dart',
        'app_theme.g.dart',
        'app_tokens.dart',
      ]);
    });

    test('mode independent styles stay const in AppTypography', () {
      final typography = file('app_typography.g.dart');
      expect(typography, contains('abstract final class AppTypography'));
      expect(typography, contains('static const TextStyle bodyRegular'));
      expect(typography, contains('static const TextStyle headingH1'));
      expect(typography, isNot(contains('ThemeExtension')));
    });

    test('brand styles become a ThemeExtension with one instance per mode', () {
      final variants = file('app_typography_variants.g.dart');
      expect(
        variants,
        contains(
          'class AppTypographyVariants extends ThemeExtension<AppTypographyVariants>',
        ),
      );
      expect(variants, contains('static const AppTypographyVariants infiniti'));
      expect(variants, contains('static const AppTypographyVariants nissan'));
      expect(variants, contains('fontSize: 120.0'));
      expect(variants, contains('height: 1.3')); // line-height 156 / 120
      expect(variants, contains('fontFamily: \'II02\''));
      expect(variants, contains('fontFamily: \'NI02\''));
      expect(variants, contains('static AppTypographyVariants fromMode('));
    });

    test('the theme wires the brand modes and BuildContext accessors', () {
      final theme = file('app_theme.g.dart');
      expect(theme, contains('AppColors.light'));
      expect(theme, contains('AppColors.dark'));
      expect(theme, contains('AppTypographyVariants.infiniti'));
      expect(theme, contains('AppTypographyVariants.nissan'));
      expect(
        theme,
        contains('extension AppTypographyVariantsContext on BuildContext'),
      );
    });

    test('the barrel exports every generated file', () {
      final barrel = file('app_tokens.dart');
      for (final generated in result.files) {
        if (generated.relativePath == barrelFileName) continue;
        expect(barrel, contains("export '${generated.relativePath}';"));
      }
    });

    test('generation is deterministic', () {
      final again = const TokenGenerator().generate(
        _mergedDocument(),
        const FigmaGenConfig(),
      );
      expect(
        again.files.map((f) => f.content).join(),
        result.files.map((f) => f.content).join(),
      );
    });
  });
}
