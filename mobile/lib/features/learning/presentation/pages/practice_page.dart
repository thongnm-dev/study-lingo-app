import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/di/service_locator.dart';
import '../../../../config/router/route_names.dart';
import '../../../../core/widgets/message_view.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/library.dart';
import '../bloc/practice_cubit.dart';
import '../widgets/player_frame.dart';
import '../widgets/player_head.dart';
import '../widgets/question_view.dart';
import '../widgets/study_text.dart';
import '../widgets/study_view.dart';

/// The exercises of one grammar point, on the whole screen.
class PointPracticePage extends StatelessWidget {
  const PointPracticePage({
    super.key,
    required this.lang,
    required this.id,
    required this.spans,
  });

  final String lang;
  final String id;
  final Spans spans;

  @override
  Widget build(BuildContext context) {
    final back = RouteNames.centerSection(lang, 'grammar/$id');
    void leave() => context.canPop() ? context.pop() : context.go(back);
    Widget plain(Widget child) => Scaffold(
      appBar: AppBar(leading: PlayerCloseButton(onPressed: leave)),
      body: PageBody(children: [child]),
    );
    return StudyScript(
      spans: spans,
      child: StudyView<PointPractice>(
        lang: lang,
        path: '/grammar/$id',
        parse: PointPractice.fromJson,
        live: false,
        placeholder: plain,
        builder: (context, practice) {
          final l10n = AppLocalizations.of(context);
          if (practice.questions.isEmpty) {
            return plain(
              MessageView(
                languageCode: lang,
                title: l10n.practiceEmptyTitle,
                message: l10n.practiceEmptyBody,
                actionLabel: l10n.practiceBack,
                onAction: leave,
              ),
            );
          }
          return BlocProvider(
            create: (_) =>
                PracticeCubit(getIt(), getIt(), lang: lang, practice: practice),
            child: _Practice(lang: lang, practice: practice, onLeave: leave),
          );
        },
      ),
    );
  }
}

class _Practice extends StatelessWidget {
  const _Practice({
    required this.lang,
    required this.practice,
    required this.onLeave,
  });

  final String lang;
  final PointPractice practice;
  final VoidCallback onLeave;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.watch<PracticeCubit>();
    final PracticeState(:index, :answers, :score, :scheduling) = cubit.state;
    final questions = practice.questions;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PlayerHead(index: index, total: questions.length, onLeave: onLeave),
            Expanded(
              child: score == null
                  ? QuestionView(
                      key: ValueKey(index),
                      question: questions[index],
                      given: answers[questions[index].id],
                      onAnswer: (given) =>
                          cubit.answer(questions[index], given),
                      onNext: cubit.next,
                    )
                  : PlayerFrame(
                      actions: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          FilledButton(
                            onPressed: onLeave,
                            child: Text(l10n.practiceBack),
                          ),
                          TextButton(
                            onPressed: cubit.restart,
                            child: Text(l10n.practiceAgain),
                          ),
                        ],
                      ),
                      children: [
                        PlayerCover(
                          lang: lang,
                          title: score.passed
                              ? l10n.practicePassed
                              : l10n.studyAlmost,
                          children: [
                            if (score.total > 0)
                              PlayerScore(
                                l10n.studyScore(score.correct, score.total),
                              ),
                            Semantics(
                              liveRegion: true,
                              child: Text(
                                !score.passed
                                    ? l10n.practiceAlmostBody
                                    : switch (scheduling) {
                                        Scheduling.already =>
                                          l10n.practiceScheduled,
                                        Scheduling.adding =>
                                          l10n.practiceAdding,
                                        Scheduling.added => l10n.practiceAdded,
                                        Scheduling.failed =>
                                          l10n.practiceNotAdded,
                                      },
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
