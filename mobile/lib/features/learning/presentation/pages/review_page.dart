import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/di/service_locator.dart';
import '../../../../config/router/route_names.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/library.dart';
import '../../domain/entities/unit.dart';
import '../bloc/player_cubit.dart' show Saving;
import '../bloc/review_cubit.dart';
import '../bloc/sync_cubit.dart';
import '../widgets/lesson_card.dart';
import '../widgets/player_frame.dart';
import '../widgets/player_head.dart';
import '../widgets/review_words.dart';
import '../widgets/study_text.dart';
import '../widgets/study_view.dart';

/// Both sides of a card, drawn by its language.
typedef ReviewFaces = ({
  Widget front,
  String ask,

  /// Shown one after the other on demand.
  List<({String label, Widget view})> hints,
  Widget back,
});

/// The word or pattern in question, large.
class ReviewPrompt extends StatelessWidget {
  const ReviewPrompt(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => StudyText(
    text,
    textAlign: TextAlign.center,
    style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontSize: 40),
  );
}

/// Reviews what is due, up to 20 cards at a time.
class ReviewPage<W, P> extends StatefulWidget {
  const ReviewPage({
    super.key,
    required this.lang,
    required this.word,
    required this.point,
    required this.spans,
    required this.faces,
  });

  final String lang;
  final W Function(Json json) word;
  final P Function(Json json) point;
  final Spans spans;
  final ReviewFaces Function(AppLocalizations l10n, DueCard<W, P> card) faces;

  @override
  State<ReviewPage<W, P>> createState() => _ReviewPageState();
}

class _ReviewPageState<W, P> extends State<ReviewPage<W, P>> {
  int _round = 0;

  @override
  Widget build(BuildContext context) {
    final lang = widget.lang;
    void leave() =>
        context.canPop() ? context.pop() : context.go(RouteNames.center(lang));
    return StudyScript(
      spans: widget.spans,
      child: StudyView<DueCards<W, P>>(
        key: ValueKey(_round),
        lang: lang,
        path: '/reviews/due',
        parse: (json) =>
            DueCards.fromJson(json, word: widget.word, point: widget.point),
        live: false,
        placeholder: (child) => Scaffold(
          appBar: AppBar(leading: PlayerCloseButton(onPressed: leave)),
          body: PageBody(children: [child]),
        ),
        builder: (context, due) => BlocProvider(
          create: (_) => ReviewCubit(
            getIt(),
            lang: lang,
            cards: [for (final card in due.cards) card.id],
          ),
          child: _Review<W, P>(
            page: widget,
            due: due,
            onLeave: leave,
            onMore: () => setState(() => _round++),
          ),
        ),
      ),
    );
  }
}

class _Review<W, P> extends StatelessWidget {
  const _Review({
    required this.page,
    required this.due,
    required this.onLeave,
    required this.onMore,
  });

  final ReviewPage<W, P> page;
  final DueCards<W, P> due;
  final VoidCallback onLeave;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<ReviewCubit>();
    final state = cubit.state;
    return Scaffold(
      body: SafeArea(
        child: state.done
            ? _Done(lang: page.lang, due: due, onLeave: onLeave, onMore: onMore)
            : CallbackShortcuts(
                bindings: _keys(cubit),
                child: Focus(
                  autofocus: true,
                  child: Column(
                    children: [
                      PlayerHead(
                        index: state.index,
                        total: state.queue.length,
                        onLeave: onLeave,
                      ),
                      Expanded(
                        child: KeyedSubtree(
                          key: ValueKey((state.index, state.open)),
                          child: _card(context, cubit),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  /// For keyboards: space turns the card, 1 to 4 rate it.
  static Map<ShortcutActivator, VoidCallback> _keys(ReviewCubit cubit) {
    final state = cubit.state;
    if (!state.open) {
      return {const SingleActivator(LogicalKeyboardKey.space): cubit.reveal};
    }
    if (state.queue[state.index].repeat) return const {};
    return {
      for (final rating in Rating.values)
        if (cubit.allows(rating))
          CharacterActivator('${rating.value}'): () => cubit.rate(rating),
    };
  }

  Widget _card(BuildContext context, ReviewCubit cubit) {
    final l10n = AppLocalizations.of(context);
    final state = cubit.state;
    final (:id, :repeat) = state.queue[state.index];
    final card = due.cards.firstWhere((c) => c.id == id);
    final (:front, :ask, :hints, :back) = page.faces(l10n, card);
    final name = repeat ? l10n.reviewRepeat : l10n.reviewTitle;
    if (!state.open) {
      return PlayerFrame(
        actions: FilledButton(
          onPressed: cubit.reveal,
          child: Text(l10n.reviewShowAnswer),
        ),
        children: [
          StepName(name),
          const SizedBox(height: 96),
          Center(child: front),
          const SizedBox(height: 16),
          Text(ask, textAlign: TextAlign.center),
          for (final hint in hints.take(state.hints)) ...[
            const SizedBox(height: 16),
            Center(child: hint.view),
          ],
          if (state.hints < hints.length) ...[
            const SizedBox(height: 16),
            Center(
              child: TextButton(
                onPressed: cubit.hint,
                child: Text(hints[state.hints].label),
              ),
            ),
          ],
        ],
      );
    }
    return PlayerFrame(
      actions: repeat
          ? TwoButtons(
              other: OutlinedButton(
                onPressed: () => cubit.rate(Rating.again),
                child: Text(l10n.reviewStillForgot),
              ),
              main: FilledButton(
                onPressed: () => cubit.rate(Rating.hard),
                child: Text(l10n.reviewGotIt),
              ),
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (state.hints > 0)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(l10n.reviewHintUsed),
                  ),
                _Ratings(days: card.days),
              ],
            ),
      children: [StepName(name), const SizedBox(height: 8), back],
    );
  }
}

/// The four ratings with when the card comes back. In two rows when the text
/// is too large for one.
class _Ratings extends StatelessWidget {
  const _Ratings({required this.days});

  final List<int> days;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.watch<ReviewCubit>();
    final buttons = [
      for (final (i, rating) in Rating.values.indexed)
        Expanded(
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
              minimumSize: const Size(0, 60),
            ),
            onPressed: cubit.allows(rating) ? () => cubit.rate(rating) : null,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(switch (rating) {
                  Rating.again => l10n.ratingAgain,
                  Rating.hard => l10n.ratingHard,
                  Rating.good => l10n.ratingGood,
                  Rating.easy => l10n.ratingEasy,
                }),
                Text(
                  l10n.interval(days[i]),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow =
            constraints.maxWidth < MediaQuery.textScalerOf(context).scale(300);
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (narrow) ...[
              Row(spacing: 8, children: buttons.sublist(0, 2)),
              const SizedBox(height: 8),
              Row(spacing: 8, children: buttons.sublist(2)),
            ] else
              Row(spacing: 8, children: buttons),
          ],
        );
      },
    );
  }
}

class _Done extends StatelessWidget {
  const _Done({
    required this.lang,
    required this.due,
    required this.onLeave,
    required this.onMore,
  });

  final String lang;
  final DueCards<Object?, Object?> due;
  final VoidCallback onLeave;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final cubit = context.watch<ReviewCubit>();
    final state = cubit.state;
    final count = due.cards.length;
    final more = due.total > count;
    return BlocListener<SyncCubit, SyncState>(
      // Sent later, when the network came back.
      listenWhen: (a, b) =>
          state.saving == Saving.waiting && a.waiting > 0 && b.waiting == 0,
      listener: (_, _) => cubit.send(),
      child: PlayerFrame(
        actions: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (more) ...[
              FilledButton(onPressed: onMore, child: Text(l10n.reviewMore)),
              TextButton(onPressed: onLeave, child: Text(l10n.reviewFinish)),
            ] else
              FilledButton(onPressed: onLeave, child: Text(l10n.reviewFinish)),
          ],
        ),
        children: [
          const SizedBox(height: 16),
          PlayerCover(
            lang: lang,
            title: more ? l10n.reviewSessionDone : l10n.reviewAllDone,
            children: [
              if (count > 0) ...[
                PlayerScore(l10n.reviewRemembered(state.remembered, count)),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    switch (state.saving) {
                      Saving.sending => l10n.studySaving,
                      Saving.saved => l10n.studySaved,
                      Saving.waiting => l10n.studySavedHere,
                    },
                    textAlign: TextAlign.center,
                    style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ),
              ] else if (due.nextAt case final at?)
                Text(l10n.reviewNext(l10n.when(at))),
            ],
          ),
        ],
      ),
    );
  }
}
