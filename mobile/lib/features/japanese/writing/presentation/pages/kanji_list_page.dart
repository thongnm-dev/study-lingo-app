import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../config/di/service_locator.dart';
import '../../../../../config/router/route_names.dart';
import '../../../../../core/widgets/error_retry_view.dart';
import '../../../../../core/widgets/skeleton.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../domain/entities/kanji.dart';
import '../bloc/kanji_list_cubit.dart';

/// "Học Hán tự" — a grid of kanji to browse. Tapping one opens its detail.
class KanjiListPage extends StatelessWidget {
  const KanjiListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<KanjiListCubit>()..load(),
      child: const _KanjiListView(),
    );
  }
}

class _KanjiListView extends StatelessWidget {
  const _KanjiListView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Room for the character and three lines of text at any text size.
    final scaler = MediaQuery.textScalerOf(context);
    final grid = SliverGridDelegateWithMaxCrossAxisExtent(
      maxCrossAxisExtent: max(140, scaler.scale(100)),
      mainAxisExtent: 84 + scaler.scale(52),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
    );
    const padding = EdgeInsets.all(16);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.kanjiTitle)),
      body: BlocBuilder<KanjiListCubit, KanjiListState>(
        builder: (context, state) => switch (state.status) {
          KanjiListStatus.loading => Loading(
            child: GridView.builder(
              padding: padding,
              gridDelegate: grid,
              itemCount: 12,
              itemBuilder: (_, _) => const SkeletonBox(),
            ),
          ),
          KanjiListStatus.failure => ErrorRetryView(
            languageCode: 'ja',
            message: l10n.kanjiLoadError,
            onRetry: context.read<KanjiListCubit>().load,
          ),
          KanjiListStatus.success => GridView.builder(
            padding: padding,
            gridDelegate: grid,
            itemCount: state.kanji.length,
            itemBuilder: (context, i) => _KanjiCard(kanji: state.kanji[i]),
          ),
        },
      ),
    );
  }
}

class _KanjiCard extends StatelessWidget {
  const _KanjiCard({required this.kanji});

  final Kanji kanji;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final meaning = kanji.meaningIn(language);
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(RouteNames.japaneseKanjiDetail, extra: kanji),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                kanji.glyph,
                locale: const Locale('ja'),
                textScaler: TextScaler.noScaling,
                style: const TextStyle(fontSize: 40, height: 1.3),
              ),
              const SizedBox(height: 4),
              Text(
                language == 'vi' ? '${kanji.hanViet}\n$meaning' : meaning,
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
