import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/session_restore.dart';
import '../../../../config/di/service_locator.dart';
import '../../../../config/router/route_names.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/session/current_user.dart';
import '../../../../core/session/language_names.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../../core/widgets/app_bottom_sheet.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/mascot.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../core/widgets/try_save.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../account/domain/entities/account.dart';
import '../../../account/domain/entities/enrollment.dart';
import '../../../account/presentation/bloc/account_cubit.dart';
import '../../../auth/domain/usecases/sign_out.dart';
import '../../../catalog/domain/entities/app_language.dart';
import '../bloc/locale_cubit.dart';

/// Settings, opened from the profile. Account changes are saved at once; when
/// that fails the old value stays and a message explains why.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.watch<AccountCubit>();
    final account = cubit.state.account;
    final language = context.watch<LocaleCubit>().state;
    // Gone for a moment while signing out.
    if (account == null) return const Scaffold();
    final settings = account.settings;
    final themes = {
      ThemeMode.system: l10n.themeSystem,
      ThemeMode.light: l10n.themeLight,
      ThemeMode.dark: l10n.themeDark,
    };
    final sizes = {
      TextSize.medium: l10n.textMedium,
      TextSize.large: l10n.textLarge,
      TextSize.xlarge: l10n.textXlarge,
    };
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: PageBody(
        children: [
          _Group(
            title: l10n.settingsAccount,
            children: [
              _NavTile(
                icon: AppIcons.lock,
                label: l10n.settingsSecurity,
                note: account.email,
                onTap: () => context.push(RouteNames.security),
              ),
              _TimezoneTile(timezone: account.timezone),
            ],
          ),
          _Group(
            title: l10n.settingsDisplay,
            children: [
              _NavTile(
                icon: AppIcons.darkMode,
                label: l10n.settingsTheme,
                note: themes[settings.theme],
                onTap: () => _choose(
                  context,
                  title: l10n.settingsTheme,
                  options: themes,
                  selected: settings.theme,
                  onSelected: (v) =>
                      trySave(context, () => cubit.update(theme: v)),
                ),
              ),
              _NavTile(
                icon: AppIcons.textSize,
                label: l10n.settingsTextSize,
                note: sizes[settings.textSize],
                onTap: () => _choose(
                  context,
                  title: l10n.settingsTextSize,
                  options: sizes,
                  selected: settings.textSize,
                  onSelected: (v) =>
                      trySave(context, () => cubit.update(textSize: v)),
                ),
              ),
              SwitchListTile(
                secondary: const Icon(AppIcons.motion),
                title: Text(l10n.settingsReduceMotion),
                value: settings.reduceMotion,
                onChanged: (v) =>
                    trySave(context, () => cubit.update(reduceMotion: v)),
              ),
              _NavTile(
                icon: AppIcons.language,
                label: l10n.settingsLanguage,
                note: language.nativeLabel,
                onTap: () => _choose(
                  context,
                  title: l10n.settingsLanguage,
                  options: {
                    for (final l in getIt<List<AppLanguage>>())
                      l: l.nativeLabel,
                  },
                  selected: language,
                  onSelected: context.read<LocaleCubit>().select,
                ),
              ),
            ],
          ),
          _Group(
            title: l10n.settingsStudy,
            children: [
              SwitchListTile(
                secondary: const Icon(AppIcons.notifications),
                title: Text(l10n.settingsSoundEffects),
                subtitle: Text(l10n.settingsSoundEffectsNote),
                value: settings.soundEffects,
                onChanged: (v) =>
                    trySave(context, () => cubit.update(soundEffects: v)),
              ),
              SwitchListTile(
                secondary: const Icon(AppIcons.sound),
                title: Text(l10n.settingsAutoplay),
                subtitle: Text(l10n.settingsAutoplayNote),
                value: settings.autoplayAudio,
                onChanged: (v) =>
                    trySave(context, () => cubit.update(autoplayAudio: v)),
              ),
            ],
          ),
          _Group(
            title: l10n.settingsMyLanguages,
            children: [
              for (final lang in learningLanguages)
                if (cubit.state.enrollment(lang) case final e?)
                  _LanguageTile(enrollment: e),
              if (cubit.state.allEnrollments.length < learningLanguages.length)
                _NavTile(
                  icon: AppIcons.add,
                  label: l10n.addLanguage,
                  onTap: () => context.push(RouteNames.chooseLanguage),
                ),
            ],
          ),
          _Group(
            title: l10n.settingsSectionOther,
            children: [
              for (final (icon, title, path) in [
                (
                  AppIcons.shield,
                  l10n.settingsPrivacyPolicy,
                  RouteNames.privacy,
                ),
                (
                  AppIcons.fileText,
                  l10n.settingsTermsOfService,
                  RouteNames.terms,
                ),
              ])
                _NavTile(
                  icon: icon,
                  label: title,
                  onTap: () => context.push(path),
                ),
            ],
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => _confirmSignOut(context),
            icon: const Icon(AppIcons.logout),
            label: Text(l10n.settingsLogout),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmSignOut(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await confirm(
      context,
      title: l10n.settingsLogout,
      body: l10n.profileLogoutConfirm,
      action: l10n.settingsLogout,
    );
    if (!confirmed || !context.mounted) return;
    getIt<CurrentUser>().value = null;
    context.go(RouteNames.auth);
    await getIt<SignOutUseCase>()(const NoParams());
  }

  static Future<void> _choose<T>(
    BuildContext context, {
    required String title,
    required Map<T, String> options,
    required T selected,
    required ValueChanged<T> onSelected,
  }) => AppBottomSheet.show<void>(
    context: context,
    title: title,
    builder: (sheet) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final MapEntry(key: value, value: label) in options.entries)
          ListTile(
            contentPadding: EdgeInsets.zero,
            selected: value == selected,
            title: Text(label),
            trailing: value == selected ? const Icon(AppIcons.check) : null,
            onTap: () {
              Navigator.of(sheet).pop();
              onSelected(value);
            },
          ),
      ],
    ),
  );
}

/// Offers the device's time zone when it differs from the account's.
class _TimezoneTile extends StatefulWidget {
  const _TimezoneTile({required this.timezone});

  final String timezone;

  @override
  State<_TimezoneTile> createState() => _TimezoneTileState();
}

class _TimezoneTileState extends State<_TimezoneTile> {
  final _device = deviceTimezone();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FutureBuilder(
      future: _device,
      builder: (context, snapshot) {
        final device = snapshot.data;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              leading: const Icon(AppIcons.schedule),
              title: Text(l10n.settingsTimezone),
              subtitle: Text(l10n.settingsTimezoneNote(widget.timezone)),
            ),
            if (device != null && device != widget.timezone)
              Padding(
                padding: const EdgeInsets.only(left: 44, bottom: 8),
                child: TextButton(
                  onPressed: () => trySave(
                    context,
                    () => context.read<AccountCubit>().update(timezone: device),
                  ),
                  child: Text(l10n.settingsTimezoneUse(device)),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _LanguageTile extends StatelessWidget {
  const _LanguageTile({required this.enrollment});

  final Enrollment enrollment;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final e = enrollment;
    final name = l10n.languageName(e.lang);
    return ListTile(
      leading: Mascot(languageCode: e.lang, size: 36),
      title: Text(name),
      subtitle: Text(
        e.hidden
            ? l10n.enrollmentHidden
            : l10n.enrollmentSummary(e.level, e.dailyMinutes),
      ),
      trailing: TextButton(
        onPressed: () => _toggle(context, name),
        child: Text(e.hidden ? l10n.languageShow : l10n.languageHide),
      ),
    );
  }

  Future<void> _toggle(BuildContext context, String name) async {
    final l10n = AppLocalizations.of(context);
    final hide = !enrollment.hidden;
    if (hide &&
        !await confirm(
          context,
          title: l10n.languageHideTitle(name),
          body: l10n.languageHideBody(name),
          action: l10n.languageHide,
          cancel: l10n.languageHideCancel,
        )) {
      return;
    }
    if (!context.mounted) return;
    final cubit = context.read<AccountCubit>();
    await trySave(
      context,
      () => cubit.saveEnrollment(enrollment.lang, hidden: hide),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              title,
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(children: children),
          ),
        ],
      ),
    );
  }
}

class _NavTile extends StatelessWidget {
  const _NavTile({
    required this.icon,
    required this.label,
    this.note,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String? note;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon),
    title: Text(label),
    subtitle: note == null ? null : Text(note!),
    trailing: const Icon(AppIcons.chevronRight, size: 18),
    onTap: onTap,
  );
}
