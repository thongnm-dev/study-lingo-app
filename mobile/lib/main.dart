import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'app/app.dart';
import 'app/session_restore.dart';
import 'config/di/service_locator.dart';
import 'core/bloc/app_bloc_observer.dart';
import 'features/account/presentation/bloc/account_cubit.dart';
import 'features/learning/presentation/bloc/sync_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Bloc.observer = const AppBlocObserver();
  setupServiceLocator();
  await loadCatalog();
  await restoreSession();
  runApp(const StudyLingoApp());
  await signOutIfRevoked();
  await getIt<AccountCubit>().load();
  final sync = getIt<SyncCubit>();
  // Results that waited for the network go out when the app opens again.
  AppLifecycleListener(onResume: sync.flush);
  await sync.flush();
}
