/// W3C Design Tokens (DTCG) JSON -> [RawVariablesDocument].
///
/// Figma can export variables as design-token JSON (nested groups, `$type`,
/// `$value`, `$description`, `$extensions` with `com.figma.*` metadata).
/// This parser folds such files into the same document shape the REST API
/// produces, so classification, alias resolution and code emission are
/// shared between both source formats.
///
/// Multi-file merging: files whose token structure (the set of token paths)
/// is identical become **one collection with one mode per file** — e.g.
/// `infiiti.json` (mode `Infiniti`) and `nissan.json` (mode `Nissan`) merge
/// into a multi-mode collection, which later emits a `ThemeExtension`.
/// Files with a different structure become separate collections.
///
/// Pipeline: walk -> group -> resolve ids/types/values -> build document.
/// Values are converted to the raw shapes [AliasResolver] understands:
/// `num`, `String`, `bool`, `{r, g, b, a}` and
/// `{type: VARIABLE_ALIAS, id}` — so alias chains, cycles and cross-
/// collection mode fallback work exactly like for REST-sourced documents.
library;

import 'raw_models.dart';

/// One decoded W3C design-token (DTCG) file.
class DtcgSource {
  const DtcgSource({required this.path, required this.json});

  /// File path (used for messages and default mode/collection names).
  final String path;

  /// The decoded JSON root.
  final Map<String, dynamic> json;
}

/// Thrown when a source file is neither a Figma REST response nor a
/// recognizable design-token document.
class DtcgParseException implements Exception {
  const DtcgParseException(this.message);

  final String message;

  @override
  String toString() => 'DtcgParseException: $message';
}

/// Whether [json] looks like W3C design-token JSON (`$`-prefixed keys
/// anywhere in the tree).
bool looksLikeDtcg(Map<String, dynamic> json) {
  for (final key in json.keys) {
    if (key.startsWith(r'$')) return true;
    final value = json[key];
    if (value is Map<String, dynamic> && looksLikeDtcg(value)) return true;
  }
  return false;
}

/// Whether [json] looks like the Figma `GET .../variables/local` response
/// (or a fixture wrapping it under `meta`).
bool looksLikeFigmaRest(Map<String, dynamic> json) =>
    json.containsKey('meta') ||
    json.containsKey('variableCollections') ||
    json.containsKey('variables');

final _refPattern = RegExp(r'^\{[^{}]+\}$');
final _hexColorPattern = RegExp(
  r'^#([0-9a-fA-F]{3}|[0-9a-fA-F]{6}|[0-9a-fA-F]{8})$',
);

/// Parses [sources] into a [RawVariablesDocument].
///
/// [sourceLabel] is a human readable provenance line for generated file
/// headers (e.g. ``design tokens from `tool/fixtures/tokens` ``).
RawVariablesDocument parseDtcg(
  List<DtcgSource> sources, {
  String? sourceLabel,
}) {
  if (sources.isEmpty) {
    throw const DtcgParseException('No design token files to parse.');
  }
  final warnings = <String>[];

  // Deterministic input order regardless of how the files were collected.
  final files = [...sources]..sort((a, b) => a.path.compareTo(b.path));

  // 1. Walk: one raw record per (file, token path).
  final tokens = <_DtcgToken>[];
  for (var fileIndex = 0; fileIndex < files.length; fileIndex++) {
    _walk(
      files[fileIndex],
      files[fileIndex].json,
      fileIndex,
      const <String>[],
      null,
      null,
      tokens,
      warnings,
    );
  }

  // 2. Group files by identical token-path sets. Every token id is derived
  //    from its group, so `{refs}` can point at the final variable id.
  final pathsByFile = <int, Set<String>>{};
  for (final token in tokens) {
    pathsByFile.putIfAbsent(token.fileIndex, () => <String>{}).add(token.path);
  }
  final signatureOf = <int, String>{};
  for (final fileIndex in pathsByFile.keys) {
    signatureOf[fileIndex] = (pathsByFile[fileIndex]!.toList()..sort()).join(
      '\n',
    );
  }
  final filesBySignature = <String, List<int>>{};
  for (final fileIndex in signatureOf.keys.toList()..sort()) {
    final signature = signatureOf[fileIndex]!;
    (filesBySignature[signature] ??= <int>[]).add(fileIndex);
  }
  final signatures = filesBySignature.keys.toList()..sort();

  final groupIndexOfFile = <int, int>{};
  for (var i = 0; i < signatures.length; i++) {
    for (final fileIndex in filesBySignature[signatures[i]]!) {
      groupIndexOfFile[fileIndex] = i;
    }
  }

  String idOf(_DtcgToken token) =>
      'dtcg-${groupIndexOfFile[token.fileIndex]}:${token.path}';

  // 3. Resolve type + value for every token (dropping the unusable ones).
  final usable = <_DtcgToken>[];
  for (final token in tokens) {
    final resolved = _resolveToken(token, tokens, idOf, warnings);
    if (resolved != null) usable.add(resolved);
  }

  // 4. Build the document.
  final collections = <String, RawCollection>{};
  final variables = <String, RawVariable>{};

  for (var groupIndex = 0; groupIndex < signatures.length; groupIndex++) {
    final group = filesBySignature[signatures[groupIndex]]!;
    final collectionId = 'dtcg-$groupIndex';

    final modeIds = <String>[];
    final modeNames = <String>[];
    final usedNames = <String>{};
    for (var slot = 0; slot < group.length; slot++) {
      final base = _modeNameOf(files[group[slot]]);
      var name = base;
      var dedupe = 2;
      while (!usedNames.add(name)) {
        name = '$base ${dedupe++}';
      }
      modeIds.add('m$slot');
      modeNames.add(name);
    }

    collections[collectionId] = RawCollection(
      id: collectionId,
      // One file: the mode name (`Value`); several: the modes side by side
      // (`Infiniti / Nissan`).
      name: group.length == 1 ? modeNames.first : modeNames.join(' / '),
      modes: [
        for (var slot = 0; slot < modeIds.length; slot++)
          RawMode(modeId: modeIds[slot], name: modeNames[slot]),
      ],
      defaultModeId: modeIds.first,
      variableIds: const [],
    );

    // Union of paths surviving in this group (files share the structure).
    final paths = <String>{};
    for (final token in usable) {
      if (group.contains(token.fileIndex)) paths.add(token.path);
    }

    final variableIds = <String>[];
    for (final path in paths) {
      final valuesByMode = <String, dynamic>{};
      String type = '';
      String description = '';
      for (var slot = 0; slot < group.length; slot++) {
        final token = _tokenAt(usable, group[slot], path);
        if (token == null) continue;
        valuesByMode[modeIds[slot]] = token.value;
        if (type.isEmpty) type = token.type;
        if (description.isEmpty) description = token.description;
      }
      if (valuesByMode.isEmpty || type.isEmpty) continue;
      final id = '$collectionId:$path';
      variableIds.add(id);
      variables[id] = RawVariable(
        id: id,
        name: path,
        variableCollectionId: collectionId,
        resolvedType: type,
        valuesByMode: valuesByMode,
        description: description,
      );
    }
    collections[collectionId] = RawCollection(
      id: collectionId,
      name: collections[collectionId]!.name,
      modes: collections[collectionId]!.modes,
      defaultModeId: collections[collectionId]!.defaultModeId,
      variableIds: variableIds,
    );
  }

  if (variables.isEmpty) {
    throw const DtcgParseException(
      'No usable design tokens found (unsupported `\$type` values?).',
    );
  }

  return RawVariablesDocument(
    collections: collections,
    variables: variables,
    sourceLabel: sourceLabel,
    parseWarnings: warnings,
  );
}

_DtcgToken? _tokenAt(List<_DtcgToken> tokens, int fileIndex, String path) {
  for (final token in tokens) {
    if (token.fileIndex == fileIndex && token.path == path) return token;
  }
  return null;
}

// -----------------------------------------------------------------------------
// Walking
// -----------------------------------------------------------------------------

class _DtcgToken {
  _DtcgToken({
    required this.fileIndex,
    required this.segments,
    required this.raw,
    required this.figmaType,
    required this.dtcgType,
    required this.description,
  });

  final int fileIndex;
  final List<String> segments;
  final dynamic raw;
  final String? figmaType; // com.figma.type (Figma naming, uppercased)
  final String? dtcgType; // DTCG $type
  final String description;

  String get path => segments.join('/');

  /// Set by [_resolveToken].
  String type = '';

  /// Set by [_resolveToken]: literal raw value or `VARIABLE_ALIAS` map.
  dynamic value;
}

void _walk(
  DtcgSource file,
  Map<String, dynamic> json,
  int fileIndex,
  List<String> path,
  String? inheritedDtcgType,
  String? inheritedFigmaType,
  List<_DtcgToken> out,
  List<String> warnings,
) {
  final extensions = json[r'$extensions'];
  final figmaType = extensions is Map
      ? (extensions['com.figma.type'] as String?)?.toUpperCase()
      : null;
  final dtcgType = json[r'$type'] as String? ?? inheritedDtcgType;
  final effectiveFigmaType =
      _normalizeFigmaType(figmaType) ?? inheritedFigmaType;

  if (json.containsKey(r'$value')) {
    if (path.isEmpty) {
      warnings.add('${file.path}: token at the root has no name; skipped.');
      return;
    }
    final description = json[r'$description'];
    out.add(
      _DtcgToken(
        fileIndex: fileIndex,
        segments: List.of(path),
        raw: json[r'$value'],
        figmaType: effectiveFigmaType,
        dtcgType: dtcgType,
        description: description is String ? description : '',
      ),
    );
    return;
  }

  for (final entry in json.entries) {
    if (entry.key.startsWith(r'$')) continue;
    final child = entry.value;
    if (child is! Map) {
      warnings.add(
        '${file.path}: "${[...path, entry.key].join('/')}" is not a token '
        'group; skipped.',
      );
      continue;
    }
    _walk(
      file,
      child.cast<String, dynamic>(),
      fileIndex,
      [...path, entry.key],
      dtcgType,
      effectiveFigmaType,
      out,
      warnings,
    );
  }
}

String? _normalizeFigmaType(String? figmaType) => switch (figmaType) {
  'STRING' || 'FLOAT' || 'COLOR' || 'BOOLEAN' => figmaType,
  _ => null,
};

// -----------------------------------------------------------------------------
// Type + value resolution
// -----------------------------------------------------------------------------

_DtcgToken? _resolveToken(
  _DtcgToken token,
  List<_DtcgToken> all,
  String Function(_DtcgToken) idOf,
  List<String> warnings,
) {
  final raw = token.raw;
  final where = token.path;

  // `{a.b.c}` reference -> Figma `VARIABLE_ALIAS` value.
  Map<String, dynamic>? alias;
  String? refTargetType;
  if (raw is String && _refPattern.hasMatch(raw)) {
    final target = _lookupRef(token, all);
    if (target == null) {
      warnings.add('Unresolved reference $raw in "$where"; skipped.');
      return null;
    }
    refTargetType = _effectiveType(target, all, <_DtcgToken>{});
    alias = {'type': 'VARIABLE_ALIAS', 'id': idOf(target)};
  }

  final type =
      token.figmaType ??
      _figmaTypeFromDtcg(token.dtcgType, raw, refTargetType) ??
      (alias != null ? refTargetType : _inferType(raw));
  if (type == null) {
    warnings.add('Cannot determine the type of "$where"; skipped.');
    return null;
  }

  final value = alias ?? _convert(raw, type, where, warnings);
  if (value == null) return null;

  token.type = type;
  token.value = value;
  return token;
}

/// The reference target of [token] (same file first, then any file), or
/// `null` when the reference cannot be resolved.
_DtcgToken? _lookupRef(_DtcgToken token, List<_DtcgToken> all) {
  final raw = token.raw;
  if (raw is! String || !_refPattern.hasMatch(raw)) return null;
  final refPath = raw.substring(1, raw.length - 1).split('.').join('/');
  _DtcgToken? match;
  for (final candidate in all) {
    if (candidate.path != refPath &&
        candidate.path.toLowerCase() != refPath.toLowerCase()) {
      continue;
    }
    if (candidate.fileIndex == token.fileIndex) return candidate;
    match ??= candidate;
  }
  return match;
}

/// The type of [token], following references when it carries no type of its
/// own (bounded to avoid loops on reference cycles).
String? _effectiveType(
  _DtcgToken token,
  List<_DtcgToken> all,
  Set<_DtcgToken> seen,
) {
  if (!seen.add(token)) return null;
  final own =
      token.figmaType ?? _figmaTypeFromDtcg(token.dtcgType, token.raw, null);
  if (own != null) return own;
  final raw = token.raw;
  if (raw is String && _refPattern.hasMatch(raw)) {
    final target = _lookupRef(token, all);
    if (target != null) return _effectiveType(target, all, seen);
    return null;
  }
  return _inferType(raw);
}

String? _figmaTypeFromDtcg(
  String? dtcgType,
  dynamic value,
  String? refTargetType,
) {
  if (dtcgType == null) return refTargetType;
  return switch (dtcgType) {
    'color' => 'COLOR',
    'number' || 'dimension' => 'FLOAT',
    'string' || 'fontFamily' => 'STRING',
    'boolean' => 'BOOLEAN',
    'fontWeight' => value is num ? 'FLOAT' : 'STRING',
    _ => refTargetType, // composites: fall back to the reference target
  };
}

String? _inferType(dynamic value) => switch (value) {
  num _ => 'FLOAT',
  bool _ => 'BOOLEAN',
  Map _ =>
    _looksLikeColor(value)
        ? 'COLOR'
        : (value.containsKey('value') ? 'FLOAT' : null),
  String _ => _hexColorPattern.hasMatch(value) ? 'COLOR' : 'STRING',
  _ => null,
};

bool _looksLikeColor(Map value) =>
    value.containsKey('colorSpace') || value.containsKey('components');

dynamic _convert(
  dynamic raw,
  String type,
  String where,
  List<String> warnings,
) {
  switch (type) {
    case 'COLOR':
      return _convertColor(raw, where, warnings);
    case 'FLOAT':
      if (raw is num) return raw;
      if (raw is String) {
        final text = raw.trim();
        final parsed =
            double.tryParse(text) ??
            (text.endsWith('px')
                ? double.tryParse(text.substring(0, text.length - 2))
                : null);
        if (parsed != null) return parsed;
      }
      if (raw is Map && raw['value'] is num) {
        final unit = (raw['unit'] as String?) ?? 'px';
        if (unit == 'px' || unit.isEmpty) return raw['value'] as num;
        warnings.add(
          '"$where": unit "$unit" cannot be converted to px; skipped.',
        );
        return null;
      }
      warnings.add('"$where": expected a number, got $raw; skipped.');
      return null;
    case 'STRING':
      if (raw is String) return raw;
      if (raw is num) return raw.toString();
      warnings.add('"$where": expected a string, got $raw; skipped.');
      return null;
    case 'BOOLEAN':
      if (raw is bool) return raw;
      if (raw is String && (raw == 'true' || raw == 'false')) {
        return raw == 'true';
      }
      warnings.add('"$where": expected a boolean, got $raw; skipped.');
      return null;
  }
  warnings.add('"$where": unsupported type "$type"; skipped.');
  return null;
}

dynamic _convertColor(dynamic raw, String where, List<String> warnings) {
  if (raw is Map) {
    // Already Figma-shaped {r, g, b, a}.
    if (raw.containsKey('r') || raw.containsKey('g') || raw.containsKey('b')) {
      return {
        'r': (raw['r'] as num? ?? 0).toDouble(),
        'g': (raw['g'] as num? ?? 0).toDouble(),
        'b': (raw['b'] as num? ?? 0).toDouble(),
        'a': (raw['a'] as num? ?? 1).toDouble(),
      };
    }
    // DTCG color: {colorSpace, components: [r, g, b], alpha}.
    final colorSpace = raw['colorSpace'];
    final components = raw['components'];
    if (colorSpace is String && components is List && components.length >= 3) {
      if (colorSpace == 'srgb' || colorSpace == 'display-p3') {
        return {
          'r': (components[0] as num).toDouble(),
          'g': (components[1] as num).toDouble(),
          'b': (components[2] as num).toDouble(),
          'a': ((raw['alpha'] as num?) ?? 1).toDouble(),
        };
      }
      warnings.add(
        '"$where": color space "$colorSpace" is not supported; skipped.',
      );
      return null;
    }
    warnings.add('"$where": unrecognized color object; skipped.');
    return null;
  }
  if (raw is String && _hexColorPattern.hasMatch(raw)) {
    var hex = raw.substring(1);
    if (hex.length == 3) {
      hex = hex.split('').map((c) => '$c$c').join();
    }
    final r = int.parse(hex.substring(0, 2), radix: 16) / 255;
    final g = int.parse(hex.substring(2, 4), radix: 16) / 255;
    final b = int.parse(hex.substring(4, 6), radix: 16) / 255;
    final a = hex.length == 8
        ? int.parse(hex.substring(6, 8), radix: 16) / 255
        : 1.0;
    return {'r': r, 'g': g, 'b': b, 'a': a};
  }
  warnings.add('"$where": expected a color, got $raw; skipped.');
  return null;
}

// -----------------------------------------------------------------------------
// File metadata
// -----------------------------------------------------------------------------

String _modeNameOf(DtcgSource file) {
  final extensions = file.json[r'$extensions'];
  final modeName = extensions is Map
      ? (extensions['com.figma.modeName'] as String?)?.trim()
      : null;
  if (modeName != null && modeName.isNotEmpty) return modeName;
  final base = file.path.split(RegExp(r'[/\\]')).last;
  return base.endsWith('.json') ? base.substring(0, base.length - 5) : base;
}
