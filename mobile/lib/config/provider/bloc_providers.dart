import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/session/language_cubit.dart';
import '../../features/account/presentation/bloc/account_cubit.dart';
import '../../features/learning/presentation/bloc/sync_cubit.dart';
import '../../features/settings/presentation/bloc/locale_cubit.dart';
import '../di/service_locator.dart';

/// Blocs/Cubits that live for the whole app and are read from anywhere in the
/// widget tree. Page-scoped blocs stay at each page's own `BlocProvider`.
///
/// Listed here:
///   • [LocaleCubit] — drives `MaterialApp.locale`; selecting a display
///     language in Settings re-localizes the whole UI live.
///   • [AccountCubit] — account, display settings and study languages; drives
///     the theme, text size, overview and language centers.
///   • [LanguageCubit] — the *learning-session* language; other features
///     (e.g. the vocabulary deck filter) react to the same session, so the
///     instance must be shared root-down.
///   • [SyncCubit] — sends finished lessons and tells pages that progress
///     changed.
class AppBlocProviders {
  const AppBlocProviders._();

  static List<BlocProvider> get providers => [
    BlocProvider<LocaleCubit>.value(value: getIt<LocaleCubit>()),
    BlocProvider<AccountCubit>.value(value: getIt<AccountCubit>()),
    BlocProvider<LanguageCubit>.value(value: getIt<LanguageCubit>()),
    BlocProvider<SyncCubit>.value(value: getIt<SyncCubit>()),
  ];
}
