import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../config/router/route_names.dart';
import '../../../core/constants/app_icons.dart';
import '../../../core/session/language_names.dart';
import '../../../core/widgets/adaptive_nav.dart';
import '../../../core/widgets/app_bottom_sheet.dart';
import '../../../core/widgets/brand_theme.dart';
import '../../../core/widgets/mascot.dart';
import '../../../l10n/app_localizations.dart';
import '../../account/presentation/bloc/account_cubit.dart';
import 'center_menu.dart';

/// Navigation of one language center, in its colors.
class CenterShell extends StatefulWidget {
  const CenterShell({
    super.key,
    required this.menu,
    required this.location,
    required this.child,
  });

  final CenterMenu menu;

  /// Current path, which decides the selected tab.
  final String location;
  final Widget child;

  @override
  State<CenterShell> createState() => _CenterShellState();
}

class _CenterShellState extends State<CenterShell> {
  @override
  void initState() {
    super.initState();
    context.read<AccountCubit>().openCenter(widget.menu.lang);
  }

  @override
  Widget build(BuildContext context) {
    final menu = widget.menu;
    final l10n = AppLocalizations.of(context);
    final tab = menu.tabs.indexWhere(
      (t) => '${widget.location}/'.startsWith('${menu.path}/${t.slug}/'),
    );
    final more = menu.tabs.length + 1;
    return BrandTheme(
      languageCode: menu.lang,
      // Needs a context below the brand theme for the sheet.
      child: Builder(
        builder: (context) => AdaptiveNav(
          selectedIndex: widget.location == menu.path
              ? 0
              : tab < 0
              ? more
              : tab + 1,
          onSelected: (i) {
            if (i == 0) {
              context.go(menu.path);
            } else if (i == more) {
              _showMore(context);
            } else {
              menu.openSection(context, menu.tabs[i - 1]);
            }
          },
          items: [
            (
              icon: AppIcons.homeOutlined,
              selectedIcon: AppIcons.homeFilled,
              label: l10n.navCenterHome,
            ),
            for (final section in menu.tabs)
              (
                icon: section.icon!,
                selectedIcon: section.selectedIcon!,
                label: section.label(l10n),
              ),
            (
              icon: AppIcons.more,
              selectedIcon: AppIcons.moreFilled,
              label: l10n.navMore,
            ),
          ],
          child: widget.child,
        ),
      ),
    );
  }

  Future<void> _showMore(BuildContext context) {
    final menu = widget.menu;
    final l10n = AppLocalizations.of(context);
    return AppBottomSheet.show<void>(
      context: context,
      title: l10n.languageName(menu.lang),
      builder: (sheet) => BrandTheme(
        languageCode: menu.lang,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, section) in menu.more.indexed) ...[
              if (section.group != null &&
                  (i == 0 || menu.more[i - 1].group == null))
                _GroupTitle(section.group!(l10n)),
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                selected: widget.location == '${menu.path}/${section.slug}',
                leading: SectionIcon(section: section, lang: menu.lang),
                title: Text(section.label(l10n)),
                onTap: () {
                  Navigator.of(sheet).pop();
                  menu.openSection(context, section);
                },
              ),
            ],
            const Divider(),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 8),
              leading: const SizedBox(
                width: 28,
                child: Icon(AppIcons.arrowBack),
              ),
              title: Text(l10n.navBackToOverview),
              onTap: () {
                Navigator.of(sheet).pop();
                context.go(RouteNames.overview);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _GroupTitle extends StatelessWidget {
  const _GroupTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
      child: Text(
        title,
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

/// The icon or glyph of a section, in the center's text color.
class SectionIcon extends StatelessWidget {
  const SectionIcon({super.key, required this.section, required this.lang});

  final CenterSection section;
  final String lang;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onPrimaryContainer;
    return SizedBox(
      width: 28,
      child: section.glyph == null
          ? Icon(section.icon, color: color)
          : ExcludeSemantics(
              child: Text(
                section.glyph!,
                locale: Locale(lang),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: color,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
    );
  }
}

/// App bar of every center page: language switcher and profile.
class CenterAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CenterAppBar({super.key, required this.lang});

  final String lang;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final state = context.watch<AccountCubit>().state;
    return AppBar(
      automaticallyImplyLeading: false,
      title: PopupMenuButton<String>(
        tooltip: l10n.navSwitchLanguage,
        position: PopupMenuPosition.under,
        onSelected: (code) {
          if (code != lang) context.go(RouteNames.center(code));
        },
        itemBuilder: (_) => [
          for (final e in state.enrollments)
            PopupMenuItem(
              value: e.lang,
              child: Row(
                children: [
                  Mascot(languageCode: e.lang, size: 36),
                  const SizedBox(width: 12),
                  Expanded(child: Text(l10n.languageName(e.lang))),
                  const SizedBox(width: 16),
                  Text(e.level),
                  const SizedBox(width: 8),
                  Icon(
                    AppIcons.check,
                    size: 18,
                    color: e.lang == lang ? null : Colors.transparent,
                  ),
                ],
              ),
            ),
        ],
        child: Semantics(
          button: true,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Mascot(languageCode: lang, size: 36),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    l10n.languageName(lang),
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  AppIcons.chevronDown,
                  size: 18,
                  color: theme.colorScheme.onPrimaryContainer,
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        IconButton(
          tooltip: l10n.navProfile,
          icon: const Icon(AppIcons.person),
          onPressed: () => context.go(RouteNames.profile),
        ),
        const SizedBox(width: 8),
      ],
    );
  }
}
