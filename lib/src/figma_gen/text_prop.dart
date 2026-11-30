import 'naming.dart';

/// Canonical text-style property names, shared by the classifier and the
/// typography builder so both agree on what counts as a text-style part.
///
/// `textPropOf('font-size') == 'fontSize'`, `textPropOf('body') == null`.
String? textPropOf(String segment) {
  final normalized = _normalizeProp(segment);
  return switch (normalized) {
    'fontsize' || 'size' || 'pixels' => 'fontSize',
    'lineheight' ||
    'leading' ||
    'linespacing' ||
    'linespacingpx' => 'lineHeight',
    'letterspacing' || 'tracking' || 'letterspace' => 'letterSpacing',
    'weight' || 'fontweight' => 'weight',
    'family' || 'fontfamily' || 'typeface' || 'font' => 'family',
    'style' || 'fontstyle' => 'style',
    'decoration' || 'textdecoration' => 'decoration',
    'color' => 'color',
    _ => null,
  };
}

/// `font-size` / `FONT SIZE` / `font_size` -> `fontsize`.
String _normalizeProp(String input) => toSnakeCase(input).replaceAll('_', '');
