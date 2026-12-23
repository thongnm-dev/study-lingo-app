import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../config/provider/bloc_providers.dart';
import '../config/router/app_router.dart';
import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import '../features/account/domain/entities/account.dart';
import '../features/account/presentation/bloc/account_cubit.dart';
import '../features/catalog/domain/entities/app_language.dart';
import '../features/settings/presentation/bloc/locale_cubit.dart';
import '../l10n/app_localizations.dart';

/// Root widget. All cross-cutting dependencies (repositories, data sources)
/// are resolved through GetIt — see `config/di/service_locator.dart`. Only
/// app-wide Blocs are provided in the tree, via [AppBlocProviders].
class StudyLingoApp extends StatelessWidget {
  const StudyLingoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: AppBlocProviders.providers,
      child: BlocBuilder<LocaleCubit, AppLanguage>(
        builder: (context, language) =>
            BlocSelector<AccountCubit, AccountState, AccountSettings>(
              selector: (state) => state.settings,
              builder: (context, settings) => MaterialApp.router(
                title: AppConstants.appName,
                debugShowCheckedModeBanner: false,
                theme: _theme(AppTheme.lightTheme, settings),
                darkTheme: _theme(AppTheme.darkTheme, settings),
                themeMode: settings.theme,
                locale: Locale(language.code),
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                routerConfig: appRouter,
                builder: (context, child) =>
                    _DisplaySettings(settings: settings, child: child!),
              ),
            ),
      ),
    );
  }

  static ThemeData _theme(ThemeData theme, AccountSettings settings) =>
      settings.reduceMotion
      ? theme.copyWith(pageTransitionsTheme: AppTheme.noTransitions)
      : theme;
}

/// Applies the account's text size on top of the one set on the phone, and
/// turns animations off when asked to.
class _DisplaySettings extends StatelessWidget {
  const _DisplaySettings({required this.settings, required this.child});

  final AccountSettings settings;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return MediaQuery(
      data: media.copyWith(
        textScaler: settings.textSize == TextSize.medium
            ? null
            : TextScaler.linear(
                media.textScaler.scale(16) / 16 * settings.textSize.scale,
              ),
        disableAnimations: media.disableAnimations || settings.reduceMotion,
      ),
      child: child,
    );
  }
}
