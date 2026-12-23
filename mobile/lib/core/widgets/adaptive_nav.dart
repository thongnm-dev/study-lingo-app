import 'package:flutter/material.dart';

/// One destination of [AdaptiveNav].
typedef NavItem = ({IconData icon, IconData selectedIcon, String label});

/// Main navigation: a bottom bar on phones, a side rail when there is width to
/// spare (landscape phones and tablets).
class AdaptiveNav extends StatelessWidget {
  const AdaptiveNav({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    required this.child,
  });

  final List<NavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final landscape = size.width > size.height;
    if (size.width >= 1024 || (landscape && size.width >= 600)) {
      return Scaffold(
        body: SafeArea(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Scrolls on short landscape screens.
              SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 320),
                  child: NavigationRail(
                    labelType: NavigationRailLabelType.all,
                    selectedIndex: selectedIndex,
                    onDestinationSelected: onSelected,
                    destinations: [
                      for (final item in items)
                        NavigationRailDestination(
                          icon: Icon(item.icon),
                          selectedIcon: Icon(item.selectedIcon),
                          label: Text(item.label),
                        ),
                    ],
                  ),
                ),
              ),
              const VerticalDivider(width: 1),
              Expanded(child: child),
            ],
          ),
        ),
      );
    }
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: onSelected,
        destinations: [
          for (final item in items)
            NavigationDestination(
              icon: Icon(item.icon),
              selectedIcon: Icon(item.selectedIcon),
              label: item.label,
            ),
        ],
      ),
    );
  }
}
