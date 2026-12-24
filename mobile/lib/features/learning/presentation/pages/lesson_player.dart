import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/di/service_locator.dart';
import '../../../../core/session/current_user.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/lesson.dart';
import '../../domain/entities/position.dart';
import '../../domain/entities/question.dart';
import '../../domain/entities/unit.dart';
import '../../domain/repositories/study_store.dart';
import '../bloc/player_cubit.dart';
import '../bloc/sync_cubit.dart';
import '../widgets/lesson_card.dart';
import '../widgets/player_frame.dart';
import '../widgets/player_head.dart';
import '../widgets/question_view.dart';
import '../widgets/study_text.dart';
import '../widgets/study_view.dart';
import '../widgets/unit_widgets.dart';

/// Loads a lesson and plays it. The languages give the cards; the way through
/// the lesson is the same for all.
class LessonPlayerPage<T extends Lesson> extends StatelessWidget {
  const LessonPlayerPage({
    super.key,
    required this.lang,
    required this.unitId,
    required this.parse,
    required this.parseRoadmap,
    required this.cards,
    required this.spans,
    required this.backPath,
    this.tools,
    this.more,
  });

  final String lang;
  final String unitId;
  final T Function(Json json) parse;
  final Roadmap Function(Json json) parseRoadmap;
  final List<LessonCard> Function(AppLocalizations l10n, T lesson) cards;
  final Spans spans;

  /// Where "back to the path" leads.
  final String backPath;

  /// A control of the language, such as the furigana switch.
  final Widget? tools;

  /// What else to do once the lesson is passed, such as writing its
  /// characters.
  final Widget? Function(T lesson)? more;

  @override
  Widget build(BuildContext context) => StudyScript(
    spans: spans,
    child: StudyView<T>(
      lang: lang,
      path: '/units/$unitId',
      parse: parse,
      live: false,
      // A lesson has its own frame; loading and errors get a plain page.
      placeholder: (child) => Scaffold(
        appBar: AppBar(
          leading: PlayerCloseButton(onPressed: () => _leave(context)),
        ),
        body: PageBody(children: [child]),
      ),
      builder: (context, lesson) {
        final cards = this.cards(AppLocalizations.of(context), lesson);
        return _Resume(
          lesson: lesson,
          builder: (local) => BlocProvider(
            create: (_) => PlayerCubit(
              getIt(),
              getIt(),
              getIt(),
              user: getIt<CurrentUser>().value!.id,
              lang: lang,
              lesson: lesson,
              cards: [for (final card in cards) card.id],
              parseRoadmap: parseRoadmap,
              local: local,
            ),
            child: _Player(
              lang: lang,
              lesson: lesson,
              cards: cards,
              backPath: backPath,
              tools: tools,
              more: more?.call(lesson),
              onLeave: () => _leave(context),
            ),
          ),
        );
      },
    ),
  );

  void _leave(BuildContext context) =>
      context.canPop() ? context.pop() : context.go(backPath);
}

/// Reads where the learner stopped on this device.
class _Resume extends StatefulWidget {
  const _Resume({required this.lesson, required this.builder});

  final Lesson lesson;
  final Widget Function(Draft? local) builder;

  @override
  State<_Resume> createState() => _ResumeState();
}

class _ResumeState extends State<_Resume> {
  late final Future<Draft?> _draft = getIt<StudyStore>().draft(
    getIt<CurrentUser>().value!.id,
    widget.lesson.id,
  );

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _draft,
    builder: (_, snapshot) => snapshot.connectionState == ConnectionState.done
        ? widget.builder(snapshot.data)
        : const Scaffold(),
  );
}

class _Player extends StatelessWidget {
  const _Player({
    required this.lang,
    required this.lesson,
    required this.cards,
    required this.backPath,
    required this.tools,
    required this.more,
    required this.onLeave,
  });

  final String lang;
  final Lesson lesson;
  final List<LessonCard> cards;
  final String backPath;
  final Widget? tools;
  final Widget? more;
  final VoidCallback onLeave;

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<PlayerCubit>();
    final state = cubit.state;
    final step = state.position.step;
    final score = state.score;
    final free = step == Position.intro || score != null;
    Future<void> leave() async {
      final l10n = AppLocalizations.of(context);
      final agreed =
          free ||
          await confirm(
            context,
            title: l10n.studyLeaveTitle,
            body: l10n.studyLeaveBody,
            action: l10n.studyLeaveConfirm,
            cancel: l10n.studyKeepGoing,
          );
      if (!agreed || !context.mounted) return;
      // The path shows the lesson as started.
      if (score == null) context.read<SyncCubit>().changed();
      onLeave();
    }

    return PopScope(
      canPop: free,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) leave();
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              if (score == null)
                PlayerHead(
                  index: cubit.index,
                  total: cubit.steps.length,
                  onLeave: leave,
                ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 200),
                  child: KeyedSubtree(
                    key: ValueKey(score == null ? step : 'result'),
                    child: score == null
                        ? _step(context, cubit)
                        : _Summary(
                            lang: lang,
                            lesson: lesson,
                            backPath: backPath,
                            more: more,
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _step(BuildContext context, PlayerCubit cubit) {
    final l10n = AppLocalizations.of(context);
    final position = cubit.state.position;
    final step = position.step;
    final header = [
      if (lesson.draft || tools != null)
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (lesson.draft) StudyTag(l10n.studyDraftLesson),
              ?tools,
            ],
          ),
        ),
      if (cubit.state.resumed)
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Text(
            l10n.studyResumed,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
    ];
    if (lesson.questions.where((q) => q.id == step).firstOrNull
        case final question?) {
      return QuestionView(
        question: question,
        given: position.answers[step]?.answer,
        onAnswer: (Answer answer) => cubit.answer(question, answer),
        onNext: cubit.next,
        header: header,
      );
    }
    if (cards.where((c) => c.id == step).firstOrNull case final card?) {
      return PlayerFrame(
        actions: FilledButton(
          onPressed: cubit.next,
          child: Text(l10n.studyContinue),
        ),
        children: [...header, card.builder(context)],
      );
    }
    final quiz = step == Position.quiz;
    return PlayerFrame(
      actions: FilledButton(
        onPressed: cubit.next,
        child: Text(quiz ? l10n.studyQuizStart : l10n.studyStart),
      ),
      children: [
        ...header,
        PlayerCover(
          lang: lang,
          title: quiz ? l10n.studyQuizTitle : lesson.title,
          children: [
            StudyText(
              quiz
                  ? l10n.studyQuizBody((lesson.passRatio * 100).round())
                  : lesson.intro,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            if (!quiz) Text(l10n.studyMinutes(lesson.minutes)),
          ],
        ),
      ],
    );
  }
}

/// The result. Shows only what is real; points and streaks come with rewards.
class _Summary extends StatefulWidget {
  const _Summary({
    required this.lang,
    required this.lesson,
    required this.backPath,
    required this.more,
  });

  final String lang;
  final Lesson lesson;
  final String backPath;
  final Widget? more;

  @override
  State<_Summary> createState() => _SummaryState();
}

class _SummaryState extends State<_Summary> {
  bool _review = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final cubit = context.watch<PlayerCubit>();
    final state = cubit.state;
    final score = state.score;
    // Gone for a moment while the test starts again.
    if (score == null) return const SizedBox.shrink();
    final next = score.passed ? state.roadmap?.next(l10n) : null;
    final back = TextButton(
      onPressed: () => context.go(widget.backPath),
      child: Text(l10n.studyToRoadmap),
    );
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
            if (!score.passed)
              FilledButton(
                onPressed: cubit.retry,
                child: Text(l10n.studyRetryQuiz),
              )
            else if (next != null)
              FilledButton(
                onPressed: () => context.pushReplacement(next.path),
                child: Text(next.action, textAlign: TextAlign.center),
              )
            else
              FilledButton(
                onPressed: () => context.go(widget.backPath),
                child: Text(l10n.studyToRoadmap),
              ),
            if (widget.more case final more? when score.passed) ...[
              const SizedBox(height: 8),
              more,
            ],
            if (!score.passed || next != null) back,
          ],
        ),
        children: [
          const SizedBox(height: 16),
          PlayerCover(
            lang: widget.lang,
            title: score.passed ? l10n.studyPassed : l10n.studyAlmost,
            children: [
              if (score.total > 0)
                PlayerScore(l10n.studyScore(score.correct, score.total)),
              if (!score.passed)
                Text(
                  l10n.studyAlmostBody((widget.lesson.passRatio * 100).round()),
                  textAlign: TextAlign.center,
                ),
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
            ],
          ),
          const SizedBox(height: 16),
          if (score.wrong.isNotEmpty && !_review)
            TextButton(
              onPressed: () => setState(() => _review = true),
              child: Text(l10n.studyReview(score.wrong.length)),
            ),
          if (_review)
            for (final q in score.wrong)
              _WrongAnswer(
                question: q,
                given: state.position.answers[q.id]?.answer,
              ),
        ],
      ),
    );
  }
}

class _WrongAnswer extends StatelessWidget {
  const _WrongAnswer({required this.question, required this.given});

  final Question question;
  final Answer? given;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StudyText(question.ask, style: theme.textTheme.titleMedium),
            if (question.text case final text?) StudyText(text),
            if (given case final given?) ...[
              const SizedBox(height: 8),
              StudyText(
                l10n.studyYourAnswer(answerText(l10n, question, given)),
                style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
              ),
            ],
            const SizedBox(height: 8),
            Verdict(question: question, correct: false),
          ],
        ),
      ),
    );
  }
}
