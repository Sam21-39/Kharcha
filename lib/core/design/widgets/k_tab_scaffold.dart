import 'dart:async';

import 'package:adaptive_platform_ui/adaptive_platform_ui.dart'
    show
        AdaptiveBottomNavigationBar,
        AdaptiveNavigationDestination,
        AdaptiveScaffold,
        TabBarMinimizeBehavior;
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:kharcha/core/design/glass_mode.dart';
import 'package:kharcha/core/design/k_glass.dart';
import 'package:kharcha/core/design/k_icon.dart';
import 'package:kharcha/core/design/k_icons.g.dart';
import 'package:kharcha/core/design/tokens.g.dart';
import 'package:kharcha/core/design/widgets/k_glass_button.dart';

/// One tab: a Heroicon plus its label.
class KTab {
  /// Creates a tab.
  const new({required this.icon, required this.label});

  /// Glyph.
  final KIcons icon;

  /// Title under the glyph.
  final String label;
}

/// The four destinations, in order: Home, Activity, Insights, Settings.
const kTabs = [
  KTab(icon: KIcons.home, label: 'Home'),
  KTab(icon: KIcons.listBullet, label: 'Activity'),
  KTab(icon: KIcons.chartPie, label: 'Insights'),
  KTab(icon: KIcons.cog6Tooth, label: 'Settings'),
];

/// Floating tab bar with the add button beside it, over [body].
///
/// Native path (iOS 26+, `kNativeGlassEnabled`): `AdaptiveScaffold` with the
/// system tab bar. Fallback: a [KGlass] capsule dock.
class KTabScaffold extends StatelessWidget {
  /// Creates the scaffold.
  const new({
    required this.body,
    required this.currentIndex,
    required this.onTabSelected,
    required this.onAdd,
    super.key,
    this.onAddLongPress,
  });

  /// Current page, drawn under the bar.
  final Widget body;

  /// Selected tab.
  final int currentIndex;

  /// Called with the tapped tab's index.
  final ValueChanged<int> onTabSelected;

  /// Called when the add button is tapped.
  final VoidCallback onAdd;

  /// Called when the add button is long-pressed.
  final VoidCallback? onAddLongPress;

  @override
  Widget build(BuildContext context) {
    final addButton = KGlassButton(
      icon: KIcons.plus,
      tinted: true,
      size: KSize.add,
      semanticLabel: 'Add expense',
      onPressed: onAdd,
      onLongPress: onAddLongPress,
    );
    final safeBottom = MediaQuery.paddingOf(context).bottom;
    // Content scrolls under the bar; padding lets the last row clear it.
    final barSpace = KSize.tabbar + KSpace.s4 + safeBottom;
    final media = MediaQuery.of(context);
    final padded = MediaQuery(
      data: media.copyWith(
        padding: media.padding.copyWith(bottom: barSpace),
        viewPadding: media.viewPadding.copyWith(bottom: barSpace),
      ),
      child: body,
    );

    if (useNativeGlass(context)) {
      return Stack(
        children: [
          AdaptiveScaffold(
            minimizeBehavior: TabBarMinimizeBehavior.never,
            backgroundColor: CupertinoDynamicColor.resolve(KColors.bg, context),
            bottomNavigationBar: AdaptiveBottomNavigationBar(
              // Asset-catalog image names (ios/Runner/Assets.xcassets/TabIcons).
              items: [
                for (final t in kTabs)
                  AdaptiveNavigationDestination(
                    icon: t.icon.file,
                    label: t.label,
                  ),
              ],
              selectedIndex: currentIndex,
              onTap: onTabSelected,
              selectedItemColor: CupertinoDynamicColor.resolve(
                KColors.accent,
                context,
              ),
            ),
            body: body,
          ),
          Positioned(right: KSpace.s4, bottom: safeBottom, child: addButton),
        ],
      );
    }

    return ColoredBox(
      color: CupertinoDynamicColor.resolve(KColors.bg, context),
      child: Stack(
        children: [
          Positioned.fill(child: padded),
          Positioned(
            left: KSpace.s4,
            right: KSpace.s4,
            bottom: safeBottom > 0 ? safeBottom : KSpace.s4,
            child: Row(
              spacing: KSpace.s2,
              children: [
                Expanded(
                  child: SizedBox(
                    height: KSize.tabbar,
                    child: KGlass(
                      radius: KRadius.xl,
                      child: Row(
                        children: [
                          for (var i = 0; i < kTabs.length; i++)
                            Expanded(
                              child: _TabItem(
                                tab: kTabs[i],
                                index: i,
                                selected: i == currentIndex,
                                onTap: () {
                                  unawaited(HapticFeedback.selectionClick());
                                  onTabSelected(i);
                                },
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                addButton,
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// 24 px glyph in the tab bar (GUIDELINES.md, KIcon sizes). `KSize.icon` is the
// 22 px row size, so the tab bar keeps its own literal.
const double _tabIconSize = 24;

class _TabItem extends StatelessWidget {
  const new({
    required this.tab,
    required this.index,
    required this.selected,
    required this.onTap,
  });

  final KTab tab;
  final int index;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? KColors.accent : KColors.ink;
    return Semantics(
      button: true,
      selected: selected,
      label: tab.label,
      hint: 'Tab ${index + 1} of ${kTabs.length}',
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(KSpace.s1),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: selected
                  ? CupertinoDynamicColor.resolve(KColors.accentSoft, context)
                  : null,
              borderRadius: BorderRadius.circular(KRadius.pill),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                KIcon(tab.icon, size: _tabIconSize, color: color),
                // Fixed-height bar: clamp the label at 1.5x so it still fits
                // the 62 pt bar under the icon, but follows Dynamic Type.
                MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    textScaler: MediaQuery.textScalerOf(context)
                        .clamp(maxScaleFactor: 1.5),
                  ),
                  child: Text(
                    tab.label,
                    maxLines: 1,
                    style: KText.caption.copyWith(
                      color: CupertinoDynamicColor.resolve(color, context),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
