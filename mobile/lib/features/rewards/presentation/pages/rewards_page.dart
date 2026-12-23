import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/router/route_names.dart';
import '../../../../core/widgets/message_view.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../l10n/app_localizations.dart';

/// Achievements tab. Fills up once there are lessons to earn XP from.
class RewardsPage extends StatelessWidget {
  const RewardsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.navRewards)),
      body: PageBody(
        children: [
          MessageView(
            title: l10n.buildingTitle,
            message: l10n.rewardsBuilding,
            actionLabel: l10n.navBackToOverview,
            onAction: () => context.go(RouteNames.overview),
          ),
        ],
      ),
    );
  }
}
