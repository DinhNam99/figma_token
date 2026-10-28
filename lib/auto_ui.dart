/// Automotive UI component library built on the generated Figma design
/// tokens.
///
/// ```dart
/// import 'package:figma_token/auto_ui.dart';
///
/// MaterialApp(
///   theme: AppThemeData.light(),
///   darkTheme: AppThemeData.dark(),
/// );
/// ```
library;

// Generated design tokens (source of truth for every visual decision).
export 'generated/app_tokens.dart';

// Components.
export 'src/components/auto_app_bar.dart';
export 'src/components/auto_button.dart';
export 'src/components/auto_card.dart';
export 'src/components/auto_checkbox.dart';
export 'src/components/auto_keyboard.dart';
export 'src/components/auto_list.dart';
export 'src/components/auto_list_tile.dart';
export 'src/components/auto_menu.dart';
export 'src/components/auto_quick_control.dart';
export 'src/components/auto_scroll_bar.dart';
export 'src/components/auto_text_field.dart';

// Token gap fallbacks (single place for missing Figma variables).
export 'src/tokens/token_fallbacks.dart';
