import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/di/service_locator.dart';
import '../../../../config/router/route_names.dart';
import '../../../../core/widgets/error_retry_view.dart';
import '../../../../core/widgets/message_view.dart';
import '../../../../core/widgets/skeleton.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/domain/repositories/auth_repository.dart';
import '../../domain/entities/unit.dart';
import '../bloc/study_cubit.dart';
import '../bloc/sync_cubit.dart';

/// Loads [path] of a center and shows it with [builder]. Covers loading,
/// errors, and lessons that are locked or gone.
class StudyView<T> extends StatelessWidget {
  const StudyView({
    super.key,
    required this.lang,
    required this.path,
    required this.parse,
    required this.builder,
    this.live = true,
    this.placeholder,
  });

  final String lang;
  final String path;
  final T Function(Json json) parse;
  final Widget Function(BuildContext context, T data) builder;

  /// Whether to load again when progress changes.
  final bool live;

  /// Wraps what is shown until there is data.
  final Widget Function(Widget child)? placeholder;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) =>
        StudyCubit<T>(getIt(), getIt(), lang: lang, path: path, parse: parse)
          ..load(),
    child: BlocListener<SyncCubit, SyncState>(
      listenWhen: (a, b) => live && a.revision != b.revision,
      listener: (context, _) => context.read<StudyCubit<T>>().load(),
      child: BlocBuilder<StudyCubit<T>, StudyState<T>>(
        builder: (context, state) {
          if (state.data case final data?) return builder(context, data);
          final child = switch (state.error) {
            final error? => _failed(context, error),
            null => const SkeletonList(heights: [160, 160]),
          };
          return placeholder?.call(child) ?? child;
        },
      ),
    ),
  );

  Widget _failed(BuildContext context, AuthException error) {
    final l10n = AppLocalizations.of(context);
    final gone = error.status == 404;
    if (gone || error.status == 409) {
      return MessageView(
        languageCode: lang,
        title: gone ? l10n.studyGoneTitle : l10n.studyLockedTitle,
        message: gone ? l10n.studyGoneBody : error.message,
        actionLabel: l10n.studyToRoadmap,
        onAction: () => context.go(RouteNames.centerSection(lang, 'roadmap')),
      );
    }
    return ErrorRetryView(
      languageCode: lang,
      message: error.message,
      // Other parts of the page failed for the same reason.
      onRetry: live
          ? context.read<SyncCubit>().changed
          : context.read<StudyCubit<T>>().load,
    );
  }
}
