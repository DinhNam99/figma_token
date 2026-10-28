import 'package:flutter/material.dart';

import 'package:figma_token/auto_ui.dart';

/// Keyboard-entry demo screen: token-styled [AutoTextField] with a docked
/// [AutoKeyboard] (the on-screen input path for touch panels).
///
/// Adapts to every [PanelResolution] through `LayoutBuilder`-free column
/// layout: the suggestions area expands and scrolls, the keyboard docks at
/// the bottom.
class EntryScreen extends StatefulWidget {
  const EntryScreen({super.key});

  @override
  State<EntryScreen> createState() => _EntryScreenState();
}

class _EntryScreenState extends State<EntryScreen> {
  final TextEditingController _controller = TextEditingController();
  bool _showKeyboard = true;

  static const List<String> _suggestions = <String>[
    'Home — 12 Maple Avenue',
    'Work — 400 Industrial Park',
    'Charging — Central Station',
    'Coffee — Bridge Roasters',
    'Airport — Terminal 2',
    'Dealership — North Service',
  ];

  List<String> get _filtered {
    final query = _controller.text.trim().toLowerCase();
    if (query.isEmpty) return _suggestions;
    return _suggestions
        .where((s) => s.toLowerCase().contains(query))
        .toList(growable: false);
  }

  void _setQuery(void Function() update) {
    // Manual controller edits do not fire TextField.onChanged.
    setState(update);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final matches = _filtered;

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Column(
          children: [
            AutoAppBar(
              title: 'Destination',
              status: _controller.text.isEmpty
                  ? 'Enter a place'
                  : '${matches.length} match(es)',
              leading: AutoButton(
                variant: AutoButtonVariant.ghost,
                semanticLabel: 'Back',
                onPressed: () => Navigator.of(context).pop(),
                child: const Icon(Icons.arrow_back, size: AppSizes.iconMd),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.spacing16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AutoTextField(
                      controller: _controller,
                      label: 'Search address',
                      hint: 'e.g. 123 Main St',
                      semanticLabel: 'Destination search',
                      useOnScreenKeyboard: true,
                      onKeyboardRequested: () =>
                          setState(() => _showKeyboard = true),
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: AppSpacing.spacing16),
                    AutoList(
                      itemCount: matches.length,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemBuilder: (context, index) => AutoListTile(
                        title: matches[index],
                        selected: matches[index] == _controller.text,
                        onTap: () =>
                            _setQuery(() => _controller.text = matches[index]),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (_showKeyboard)
              AutoKeyboard(
                onKey: (char) => _setQuery(() {
                  _controller.text += char;
                  _controller.selection = TextSelection.collapsed(
                    offset: _controller.text.length,
                  );
                }),
                onBackspace: () => _setQuery(() {
                  final text = _controller.text;
                  if (text.isEmpty) return;
                  _controller.text = text.substring(0, text.length - 1);
                  _controller.selection = TextSelection.collapsed(
                    offset: _controller.text.length,
                  );
                }),
                onConfirm: () => setState(() => _showKeyboard = false),
              ),
          ],
        ),
      ),
    );
  }
}
