import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/constants/app_icons.dart';
import '../core/widgets/adaptive_nav.dart';
import '../l10n/app_localizations.dart';

/// Account-level navigation. Wraps a [StatefulNavigationShell] (GoRouter's
/// `StatefulShellRoute.indexedStack`) so each tab keeps its own navigation
/// stack and scroll position across tab switches. Each language center has its
/// own navigation, see `CenterShell`.
class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AdaptiveNav(
      selectedIndex: navigationShell.currentIndex,
      onSelected: (i) => navigationShell.goBranch(
        i,
        initialLocation: i == navigationShell.currentIndex,
      ),
      items: [
        (
          icon: AppIcons.homeOutlined,
          selectedIcon: AppIcons.homeFilled,
          label: l10n.navLessons,
        ),
        (
          icon: AppIcons.trophyOutlined,
          selectedIcon: AppIcons.trophy,
          label: l10n.navRewards,
        ),
        (
          icon: AppIcons.person,
          selectedIcon: AppIcons.personFilled,
          label: l10n.navProfile,
        ),
      ],
      child: navigationShell,
    );
  }
}
