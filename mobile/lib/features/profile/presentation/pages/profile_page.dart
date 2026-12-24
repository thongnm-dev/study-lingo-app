import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/router/route_names.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/session/language_names.dart';
import '../../../../core/widgets/brand_theme.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../../../core/widgets/mascot.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/skeleton.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../account/domain/entities/account.dart';
import '../../../account/presentation/bloc/account_cubit.dart';

/// "Hồ sơ" tab: who is signed in, the languages they study and the way to
/// Settings.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.watch<AccountCubit>();
    final state = cubit.state;
    final account = state.account;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.profileTitle)),
      body: switch (state) {
        AccountState(:final errorMessage?) => ErrorRetryView(
          message: errorMessage,
          onRetry: cubit.load,
        ),
        _ when account == null => const PageBody(
          children: [
            SkeletonList(heights: [104, 216, 56]),
          ],
        ),
        _ => PageBody(
          children: [
            _ProfileCard(account: account),
            const SizedBox(height: 12),
            Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (final e in state.enrollments)
                    BrandTheme(
                      languageCode: e.lang,
                      child: ListTile(
                        leading: Mascot(languageCode: e.lang, size: 40),
                        title: Text(l10n.languageName(e.lang)),
                        subtitle: Text(
                          l10n.enrollmentSummary(e.level, e.dailyMinutes),
                        ),
                        trailing: const Icon(AppIcons.chevronRight, size: 18),
                        onTap: () => context.go(RouteNames.center(e.lang)),
                      ),
                    ),
                  if (state.enrollments.length < learningLanguages.length)
                    ListTile(
                      leading: const SizedBox(
                        width: 40,
                        child: Icon(AppIcons.add),
                      ),
                      title: Text(l10n.addLanguage),
                      onTap: () => context.push(RouteNames.chooseLanguage),
                    ),
                ],
              ),
            ),
            Card(
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                leading: const SizedBox(
                  width: 40,
                  child: Icon(AppIcons.settings),
                ),
                title: Text(l10n.settingsTitle),
                trailing: const Icon(AppIcons.chevronRight, size: 18),
                onTap: () => context.push(RouteNames.settings),
              ),
            ),
          ],
        ),
      },
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.account});

  final Account account;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            CircleAvatar(
              radius: 32,
              backgroundColor: scheme.primaryContainer,
              foregroundColor: scheme.onPrimaryContainer,
              child: ExcludeSemantics(
                child: Text(
                  account.displayName.characters.first.toUpperCase(),
                  textScaler: TextScaler.noScaling,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(account.displayName, style: theme.textTheme.titleLarge),
                  Text(
                    account.email,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: AppLocalizations.of(context).profileEditProfile,
              icon: const Icon(AppIcons.edit),
              onPressed: () => context.push(RouteNames.editProfile),
            ),
          ],
        ),
      ),
    );
  }
}
