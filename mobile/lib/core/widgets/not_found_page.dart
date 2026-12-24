import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../config/router/route_names.dart';
import '../../l10n/app_localizations.dart';
import 'message_view.dart';
import 'page_body.dart';

/// Shown for a link that leads nowhere.
class NotFoundPage extends StatelessWidget {
  const NotFoundPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(automaticallyImplyLeading: false),
      body: PageBody(
        maxWidth: 480,
        children: [
          MessageView(
            title: l10n.notFoundTitle,
            message: l10n.notFoundBody,
            actionLabel: l10n.notFoundAction,
            onAction: () => context.go(RouteNames.overview),
          ),
        ],
      ),
    );
  }
}
