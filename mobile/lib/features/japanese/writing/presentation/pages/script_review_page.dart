import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../config/di/service_locator.dart';
import '../../../../../config/router/route_names.dart';
import '../../../../../core/widgets/page_body.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../learning/presentation/widgets/answer_tile.dart';
import '../../../../learning/presentation/widgets/lesson_card.dart';
import '../../../../learning/presentation/widgets/listen_button.dart';
import '../../../../learning/presentation/widgets/player_frame.dart';
import '../../../../learning/presentation/widgets/player_head.dart';
import '../../../../learning/presentation/widgets/review_words.dart';
import '../../../../learning/presentation/widgets/study_view.dart';
import '../../domain/entities/character.dart';
import '../../domain/entities/character_strokes.dart';
import '../bloc/character_cubit.dart';
import '../bloc/script_review_cubit.dart';
import '../bloc/strokes_cubit.dart';
import '../widgets/character_canvas.dart';
import '../widgets/character_painter.dart';
import '../widgets/stroke_order_view.dart';
import '../widgets/writing_result_view.dart';
import 'writing_practice_page.dart';

/// Reviews characters: choose how one is read, or write it from its reading.
class ScriptReviewPage extends StatefulWidget {
  const ScriptReviewPage({super.key});

  @override
  State<ScriptReviewPage> createState() => _ScriptReviewPageState();
}

class _ScriptReviewPageState extends State<ScriptReviewPage> {
  int _round = 0;

  @override
  Widget build(BuildContext context) {
    void leave() => context.canPop()
        ? context.pop()
        : context.go(RouteNames.centerSection('ja', 'writing'));
    return StudyView<ScriptDue>(
      key: ValueKey(_round),
      lang: 'ja',
      path: '/script/reviews/due',
      parse: ScriptDue.fromJson,
      live: false,
      placeholder: (child) => Scaffold(
        appBar: AppBar(leading: PlayerCloseButton(onPressed: leave)),
        body: PageBody(children: [child]),
      ),
      builder: (_, due) => MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => ScriptReviewCubit(getIt(), due.cards)),
          BlocProvider(
            create: (_) => StrokesCubit(getIt())
              ..load({
                for (final card in due.cards)
                  if (card.isWriting) card.symbol,
              }),
          ),
        ],
        child: _Review(
          due: due,
          onLeave: leave,
          onMore: () => setState(() => _round++),
        ),
      ),
    );
  }
}

class _Review extends StatelessWidget {
  const _Review({
    required this.due,
    required this.onLeave,
    required this.onMore,
  });

  final ScriptDue due;
  final VoidCallback onLeave;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<ScriptReviewCubit>();
    final strokes = context.watch<StrokesCubit>().state;
    final card = cubit.card;
    if (card == null) {
      return Scaffold(
        body: SafeArea(
          child: _Done(due: due, onLeave: onLeave, onMore: onMore),
        ),
      );
    }
    final found = strokes.strokes?[card.symbol];
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PlayerHead(
              index: cubit.state.index,
              total: cubit.cards.length,
              onLeave: onLeave,
            ),
            Expanded(
              child: KeyedSubtree(
                key: ValueKey(card.id),
                child: !card.isWriting
                    ? _ReadCard(card, today: due.text)
                    : found != null
                    ? BlocProvider(
                        create: (_) =>
                            CharacterCubit(found, autoCheck: card.kana != null),
                        child: _WriteCard(card, strokes: found),
                      )
                    : strokes.strokes == null && !strokes.failed
                    ? const Center(child: CircularProgressIndicator())
                    : _NoStrokes(card),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReadCard extends StatelessWidget {
  const _ReadCard(this.card, {required this.today});

  final ScriptCard card;
  final String today;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.watch<ScriptReviewCubit>();
    final chosen = cubit.state.chosen;
    void choose(String option) {
      if (chosen != null) return;
      playVerdict(context, right: option == card.answer);
      cubit.choose(option);
    }

    return CallbackShortcuts(
      bindings: {
        for (final (i, option) in card.options.indexed)
          CharacterActivator('${i + 1}'): () => choose(option),
        if (chosen != null)
          const SingleActivator(LogicalKeyboardKey.enter): cubit.next,
      },
      child: Focus(
        autofocus: true,
        child: PlayerFrame(
          verdict: chosen == null
              ? null
              : AnswerVerdict(
                  right: chosen == card.answer,
                  text: chosen == card.answer
                      ? l10n.studyCorrect
                      : l10n.studyKey(card.answer!),
                ),
          actions: FilledButton(
            onPressed: chosen == null ? null : cubit.next,
            child: Text(l10n.studyContinue),
          ),
          children: [
            StepName(card.script.label),
            Text(l10n.jaScriptDue(today)),
            const SizedBox(height: 24),
            ScriptText(card.symbol, size: 96),
            const SizedBox(height: 8),
            Text(
              card.kana == null ? l10n.jaAskKanji : l10n.jaAskKana,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 24),
            for (final option in card.options) ...[
              AnswerTile(
                option,
                inGroup: true,
                selected: option == chosen,
                mark: chosen == null
                    ? null
                    : option == card.answer
                    ? Mark.right
                    : option == chosen
                    ? Mark.wrong
                    : null,
                onTap: chosen == null ? () => choose(option) : null,
              ),
              const SizedBox(height: 8),
            ],
            if (chosen != null)
              Center(
                child: ListenButton(src: card.kana?.audio ?? '', auto: true),
              ),
          ],
        ),
      ),
    );
  }
}

String _ask(AppLocalizations l10n, ScriptCard card) => switch (card.kana) {
  final kana? => l10n.jaWriteScript(card.script.label, kana.romaji),
  null => l10n.jaWriteKanji(card.kanji!.hanViet, card.kanji!.meaning),
};

/// Written from memory. A character that went wrong gets one more try.
class _WriteCard extends StatelessWidget {
  const _WriteCard(this.card, {required this.strokes});

  final ScriptCard card;
  final CharacterStrokes strokes;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final review = context.read<ScriptReviewCubit>();
    final cubit = context.watch<CharacterCubit>();
    final state = cubit.state;
    final ask = Row(
      children: [
        Flexible(
          child: Text(
            _ask(l10n, card),
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        ListenButton(src: card.kana?.audio ?? '', auto: true),
      ],
    );
    return BlocListener<CharacterCubit, CharacterState>(
      listenWhen: (a, b) => a.result == null && b.result != null,
      listener: (context, state) {
        final right = state.result!.accepted;
        playVerdict(context, right: right);
        if (right || state.tries > 1) {
          review.wrote(
            right: right,
            first: state.tries == 1,
            helped: state.helped,
          );
        }
      },
      child: switch (state.result) {
        final result? => PlayerFrame(
          actions: result.accepted || state.tries > 1
              ? FilledButton(
                  onPressed: review.next,
                  child: Text(l10n.studyContinue),
                )
              : FilledButton(
                  onPressed: cubit.clear,
                  child: Text(l10n.jaOneMoreTry),
                ),
          children: [
            ask,
            const SizedBox(height: 12),
            WritingResultView(
              symbol: card.symbol,
              written: state.strokes,
              model: strokes.model,
              result: result,
            ),
          ],
        ),
        null => WritingFrame(
          top: [StepName(card.script.label), ask],
          canvas: CharacterCanvas(
            // The character itself would give the answer away.
            name: card.kana?.romaji ?? card.kanji!.meaning,
            model: strokeOffsets(strokes.model),
          ),
          tools: [
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              children: [
                TextButton(
                  onPressed: state.done == 0 ? null : cubit.clear,
                  child: Text(l10n.writingClear),
                ),
                TextButton(
                  onPressed: state.hint || state.done >= cubit.total
                      ? null
                      : cubit.showHint,
                  child: Text(l10n.jaHintStroke),
                ),
              ],
            ),
          ],
          actions: TwoButtons(
            other: OutlinedButton(
              onPressed: review.next,
              child: Text(l10n.jaCannotWrite, textAlign: TextAlign.center),
            ),
            main: FilledButton(
              onPressed: state.done == 0 ? null : cubit.check,
              child: Text(l10n.writingCheck),
            ),
          ),
        ),
      },
    );
  }
}

class _NoStrokes extends StatelessWidget {
  const _NoStrokes(this.card);

  final ScriptCard card;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PlayerFrame(
      actions: FilledButton(
        onPressed: context.read<ScriptReviewCubit>().next,
        child: Text(l10n.jaNextCharacter),
      ),
      children: [
        Text(_ask(l10n, card), style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        Text(l10n.jaReviewNoStrokes),
      ],
    );
  }
}

class _Done extends StatelessWidget {
  const _Done({required this.due, required this.onLeave, required this.onMore});

  final ScriptDue due;
  final VoidCallback onLeave;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ScriptReviewState(:rated, :remembered, :waiting) = context
        .watch<ScriptReviewCubit>()
        .state;
    final more = due.total > due.cards.length;
    return PlayerFrame(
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
          lang: 'ja',
          title: due.cards.isEmpty
              ? l10n.jaScriptNothing
              : l10n.reviewSessionDone,
          children: [
            if (rated > 0)
              PlayerScore(l10n.reviewRemembered(remembered, rated)),
            if (due.cards.isEmpty)
              if (due.nextAt case final at?)
                Text(l10n.jaScriptNext(l10n.when(at))),
            if (waiting) Text(l10n.studySavedHere, textAlign: TextAlign.center),
          ],
        ),
      ],
    );
  }
}
