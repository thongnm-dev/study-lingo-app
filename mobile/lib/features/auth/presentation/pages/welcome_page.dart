import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/router/route_names.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../l10n/app_localizations.dart';
import '../widgets/auth_form_widgets.dart';

/// First screen when signed out: what LangLoop is, then sign up or sign in.
class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      // Always in sight, however small the phone is.
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FilledButton(
                  onPressed: () => context.push(RouteNames.register),
                  child: Text(l10n.welcomeStart),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: () => context.push(RouteNames.auth),
                  child: Text(l10n.welcomeHaveAccount),
                ),
              ],
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          AuthBannerHeader(
            topInset: MediaQuery.paddingOf(context).top,
            showName: true,
          ),
          Expanded(
            child: PageBody(
              maxWidth: 480,
              children: [
                const SizedBox(height: 12),
                Text(l10n.welcomeTitle, style: theme.textTheme.headlineSmall),
                const SizedBox(height: 20),
                for (final (title, body) in [
                  (l10n.welcomeStructureTitle, l10n.welcomeStructureBody),
                  (l10n.welcomeShortTitle, l10n.welcomeShortBody),
                  (l10n.welcomeVietnameseTitle, l10n.welcomeVietnameseBody),
                ])
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          AppIcons.checkCircle,
                          color: theme.colorScheme.onPrimaryContainer,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(title, style: theme.textTheme.titleMedium),
                              Text(
                                body,
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
