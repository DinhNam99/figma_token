import 'package:flutter/material.dart';

import 'package:figma_token/auto_ui.dart';
import 'package:figma_token_demo/screens/entry_screen.dart';

/// Primary demo screen: AppBar + QuickControls + Cards + Menu + List,
/// composed entirely from token-driven components.
///
/// Layout adapts through `LayoutBuilder` (no branching on a specific panel
/// resolution), so the same widget renders on 12.3″, 14.3″, and 14.6″.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _ac = true;
  bool _seatHeat = false;
  int _fan = 3;
  int _volume = 18;
  String _driveMode = 'comfort';

  static const List<String> _destinations = <String>[
    'Home — 12 Maple Avenue',
    'Work — 400 Industrial Park',
    'Charging — Central Station',
    'Coffee — Bridge Roasters',
    'Airport — Terminal 2',
    'Dealership — North Service',
  ];

  void _adjust(String name, int delta, void Function(int) set) {
    setState(() => set(delta));
    debugPrint('$name adjusted: $delta');
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Column(
          children: [
            AutoAppBar(
              title: context.appStrings.appName,
              status: 'Automotive demo — Drive mode: $_driveMode',
              actions: [
                AutoMenu<String>(
                  label: 'Drive mode',
                  items: const [
                    AutoMenuItem(value: 'comfort', label: 'Comfort'),
                    AutoMenuItem(value: 'sport', label: 'Sport'),
                    AutoMenuItem(value: 'eco', label: 'Eco'),
                  ],
                  onSelected: (mode) => setState(() => _driveMode = mode),
                ),
              ],
            ),
            Expanded(child: _buildBody(context, colors)),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, AppColors colors) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Layout-driven adaptivity: wide panels show three cards per row.
        final wide = constraints.maxWidth >= 1000;
        final horizontal = wide ? AppSpacing.spacing24 : AppSpacing.spacing16;
        final cardWidth =
            (constraints.maxWidth - horizontal * 2) / (wide ? 3 : 2) -
            AppSpacing.spacing16;

        return AutoScrollBar(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: horizontal,
              vertical: AppSpacing.spacing16,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _section(
                  context,
                  'Quick controls',
                  Wrap(
                    spacing: AppSpacing.spacing16,
                    runSpacing: AppSpacing.spacing16,
                    children: [
                      SizedBox(
                        width:
                            (constraints.maxWidth - horizontal * 2) / 2 -
                            AppSpacing.spacing8,
                        child: AutoQuickControl.toggle(
                          label: 'A/C',
                          value: _ac,
                          onToggle: (v) => setState(() => _ac = v),
                        ),
                      ),
                      SizedBox(
                        width:
                            (constraints.maxWidth - horizontal * 2) / 2 -
                            AppSpacing.spacing8,
                        child: AutoQuickControl.toggle(
                          label: 'Seat heating',
                          value: _seatHeat,
                          onToggle: (v) => setState(() => _seatHeat = v),
                        ),
                      ),
                      SizedBox(
                        width:
                            (constraints.maxWidth - horizontal * 2) / 2 -
                            AppSpacing.spacing8,
                        child: AutoQuickControl.stepper(
                          label: 'Fan speed',
                          valueLabel: 'Level $_fan',
                          onIncrement: () => _adjust(
                            'fan',
                            1,
                            (d) => _fan = (_fan + d).clamp(1, 5),
                          ),
                          onDecrement: () => _adjust(
                            'fan',
                            -1,
                            (d) => _fan = (_fan + d).clamp(1, 5),
                          ),
                        ),
                      ),
                      SizedBox(
                        width:
                            (constraints.maxWidth - horizontal * 2) / 2 -
                            AppSpacing.spacing8,
                        child: AutoQuickControl.stepper(
                          label: 'Volume',
                          valueLabel: '$_volume',
                          onIncrement: () =>
                              _adjust('volume', 1, (d) => _volume += d),
                          onDecrement: () =>
                              _adjust('volume', -1, (d) => _volume += d),
                        ),
                      ),
                    ],
                  ),
                ),
                _section(
                  context,
                  'Status',
                  Wrap(
                    spacing: AppSpacing.spacing16,
                    runSpacing: AppSpacing.spacing16,
                    children: [
                      SizedBox(
                        width: cardWidth,
                        child: AutoCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Now playing',
                                style: AppTypography.bodyRegular,
                              ),
                              Text(
                                'Playlist — Night Drive',
                                style: AppTypography.bodyRegular.copyWith(
                                  color: TokenFallbacks.mutedForeground(
                                    context,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(
                        width: cardWidth,
                        child: AutoCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Navigation',
                                style: AppTypography.bodyRegular,
                              ),
                              Text(
                                'ETA 18 min — 7.4 km',
                                style: AppTypography.bodyRegular.copyWith(
                                  color: TokenFallbacks.mutedForeground(
                                    context,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(
                        width: cardWidth,
                        child: AutoCard(
                          onTap: () => debugPrint('phone card tapped'),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Phone',
                                style: AppTypography.bodyRegular,
                              ),
                              Text(
                                'Connected — Alex',
                                style: AppTypography.bodyRegular.copyWith(
                                  color: TokenFallbacks.mutedForeground(
                                    context,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                _section(
                  context,
                  'Recent destinations',
                  AutoList(
                    itemCount: _destinations.length,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemBuilder: (context, index) => AutoListTile(
                      title: _destinations[index],
                      subtitle: '${index + 1} stops saved',
                      trailing: const Icon(
                        Icons.chevron_right,
                        size: AppSizes.iconMd,
                      ),
                      onTap: () => debugPrint('destination $index tapped'),
                    ),
                  ),
                ),
                SizedBox(
                  width: double.infinity,
                  child: AutoButton(
                    semanticLabel: 'Enter destination',
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const EntryScreen(),
                      ),
                    ),
                    child: const Text('Enter destination'),
                  ),
                ),
                const SizedBox(height: AppSpacing.spacing24),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _section(BuildContext context, String title, Widget child) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.spacing24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTypography.headingH1),
          const SizedBox(height: AppSpacing.spacing8),
          child,
        ],
      ),
    );
  }
}
