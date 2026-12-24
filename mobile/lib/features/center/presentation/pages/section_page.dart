import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/message_view.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../l10n/app_localizations.dart';
import '../center_menu.dart';
import '../center_shell.dart';

/// Page of one section. Sections without content yet say so.
class SectionPage extends StatelessWidget {
  const SectionPage({super.key, required this.menu, required this.section});

  final CenterMenu menu;
  final CenterSection section;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: CenterAppBar(lang: menu.lang),
      body: PageBody(
        children: [
          Text(
            section.label(l10n),
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 12),
          section.body?.call(context) ??
              MessageView(
                languageCode: menu.lang,
                title: l10n.buildingTitle,
                message: section.about(l10n),
                actionLabel: l10n.navCenterHome,
                onAction: () => context.go(menu.path),
              ),
        ],
      ),
    );
  }
}

/// Page of one chapter, stage or text below a section.
class SectionDetailPage extends StatelessWidget {
  const SectionDetailPage({super.key, required this.menu, required this.child});

  final CenterMenu menu;
  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: CenterAppBar(lang: menu.lang),
    body: PageBody(children: [child]),
  );
}
