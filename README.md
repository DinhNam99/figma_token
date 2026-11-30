# figma_token

Design-token pipeline for Flutter: fetches **Figma Variables** over the REST
API and/or reads **W3C design-token (DTCG) JSON files**, then generates
type-safe Dart/Flutter code — colors, spacing, radius, sizes, typography,
shadows, and a `ThemeExtension`-based theme with Light/Dark and brand mode
(Infiniti/Nissan) support.

> Full guide: **[docs/figma_codegen.md](docs/figma_codegen.md)**
> (pipeline, API setup, config reference, sample JSON, CI/CD).

## Features

- **Live fetch or offline sources** — `GET /v1/files/:key/variables/local`
  (`file_variables:read` scope), or a `source:` list in `figma_config.yaml`
  mixing a cached REST response with design-token files/directories
  (`--source <path>` overrides ad hoc).
- **Design-token (DTCG) support** — nested groups, `$type`/`$value`,
  `{a.b.c}` references, `com.figma.*` metadata; files with identical
  structure merge into one collection with one mode per file.
- **Alias-aware** — resolves reference chains across collections and modes;
  circular references and runaway depths are detected, never looped on.
- **Mode-safe codegen** — single-mode collections become `abstract final
  class` constants; multi-mode collections become `ThemeExtension`s with a
  `static const` instance per Figma mode. No mode-dependent value is ever
  hardcoded in widget code: read colors through `context.appColors` /
  `Theme.of(context)` and Light/Dark switching just works; brand typography
  through `context.appTypographyVariants`.
- **Type safe & deterministic** — `Color`/`double`/`String`/`bool`/`TextStyle`/
  `BoxShadow` are preserved; identifiers are sanitized (snake/camel, keyword
  escaping, collision-free); same input ⇒ byte-identical output.
- **Formatted output** — every run finishes with `dart format`.

## Getting started

```sh
flutter pub get

# Offline (source list from figma_config.yaml — REST sample + design
# tokens in tool/fixtures/tokens/; no token needed):
dart run bin/figma_gen.dart

# Ad-hoc override (single file or directory):
dart run bin/figma_gen.dart --source tool/fixtures/tokens

# Live (put FIGMA_TOKEN + FILE_KEY in .env first, empty the source list):
dart run bin/figma_gen.dart
```

Options: `--check` (CI drift gate, exit 2), `--clean` (remove stale files),
`--out <dir>`, `--config <path>`, `--no-format`, `--verbose`, `--help`.

## Usage

```dart
import 'package:figma_token/generated/app_tokens.dart';

MaterialApp(
  theme: AppThemeData.light(),
  darkTheme: AppThemeData.dark(),
  themeMode: ThemeMode.system,
);

// Mode-independent tokens are plain constants:
Padding(padding: EdgeInsets.all(AppSpacing.spacing16))
AppTypography.bodyRegular   // const TextStyle

// Mode-dependent tokens come from the context (never a static field):
Container(color: context.appColors.background)

// Brand typography modes (one ThemeExtension instance per mode):
DefaultTextStyle(
  style: context.appTypographyVariants.displayLg,
)
// or pick a mode explicitly:
AppTypographyVariants.fromMode('Nissan').displayLg
```

## Automotive UI library & demo

`package:figma_token/auto_ui.dart` exports a component library built strictly
on the generated tokens — `AutoAppBar`, `AutoButton`, `AutoKeyboard`,
`AutoCheckbox`, `AutoScrollBar`, `AutoList`/`AutoListTile`, `AutoTextField`,
`AutoCard`, `AutoMenu`, `AutoQuickControl` — plus token-gap fallbacks
(`TokenFallbacks`: one documented default per missing Figma variable, reported
loudly in debug). The companion Flutter app lives in
[`figma_token_demo/`](figma_token_demo/):

```sh
cd figma_token_demo && flutter run   # demo screens
cd figma_token_demo && flutter test  # panel-resolution tests
flutter test                         # component tests
```

Demo screens render on the three target panels defined in
`PanelResolution` (12.3″ 1920×720, 14.3″ 2240×820, 14.6″ 1920×1080) and
adapt through `LayoutBuilder` — never per-resolution forks.

## Configuration

`figma_config.yaml` controls the merged offline `source:` list, output dir,
excluded/included collections, alias depth, theme mode names, category
keywords, and more — see the
[config reference](docs/figma_codegen.md#configuration).

## CI/CD

- **GitHub Actions**: [`.github/workflows/figma-tokens.yml`](.github/workflows/figma-tokens.yml)
  runs the generator with `--check` (fails on drift), plus analyze/test/format.
- **Pre-commit hook**: `git config core.hooksPath tool/hooks && chmod +x tool/hooks/pre-commit`
  blocks commits with stale generated files.

## Development

```sh
dart analyze   # lint gate
dart format .  # formatter
flutter test   # alias resolver, naming, generator, DTCG parser tests
```

## Additional information

- Pipeline docs: [docs/figma_codegen.md](docs/figma_codegen.md)
- Generator source: `lib/src/figma_gen/`, CLI: `bin/figma_gen.dart`
- Generated output: `lib/generated/` (`app_tokens.dart` is the barrel import)
- Never commit `.env` or print token values.
