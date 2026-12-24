import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/di/service_locator.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../account/presentation/bloc/account_cubit.dart';
import '../../domain/entities/question.dart';
import '../../domain/services/grade.dart';
import '../../domain/services/sound_player.dart';
import 'answer_inputs.dart';
import 'lesson_card.dart';
import 'listen_button.dart';
import 'player_frame.dart';
import 'study_text.dart';

/// One question: answer it, see the verdict and why, go on.
class QuestionView extends StatefulWidget {
  const QuestionView({
    super.key,
    required this.question,
    required this.given,
    required this.onAnswer,
    required this.onNext,
    this.header = const [],
  });

  final Question question;

  /// The checked answer. Null until there is one.
  final Answer? given;
  final ValueChanged<Answer> onAnswer;
  final VoidCallback onNext;
  final List<Widget> header;

  @override
  State<QuestionView> createState() => _QuestionViewState();
}

class _QuestionViewState extends State<QuestionView> {
  late Answer? _answer = widget.given;
  bool _hint = false;

  Question get _question => widget.question;

  void _check() {
    final answer = _answer;
    if (answer == null || widget.given != null) return;
    if (context.read<AccountCubit>().state.settings.soundEffects) {
      getIt<SoundPlayer>().answered(
        correct: grade(_question.type, _question.key, answer) == true,
      );
    }
    FocusScope.of(context).unfocus();
    widget.onAnswer(answer);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final q = _question;
    final given = widget.given;
    final head = [
      ...widget.header,
      StepName(q.practice ? l10n.studyPractice : l10n.studyQuiz),
      const SizedBox(height: 8),
      StudyText(q.ask, style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 16),
    ];
    if (q.type.selfAssessed) return _selfAssessed(l10n, head);
    return PlayerFrame(
      verdict: given == null
          ? null
          : Semantics(
              liveRegion: true,
              child: Verdict(
                question: q,
                correct: grade(q.type, q.key, given) == true,
              ),
            ),
      actions: FilledButton(
        onPressed: given != null
            ? widget.onNext
            : _answer == null
            ? null
            : _check,
        child: Text(given == null ? l10n.studyCheck : l10n.studyContinue),
      ),
      children: [
        ...head,
        ..._prompt(l10n),
        AnswerInput(
          question: q,
          value: _answer,
          onChanged: given != null
              ? null
              : (answer) => setState(() => _answer = answer),
          onSubmitted: _check,
        ),
        if (q.hint case final hint? when given == null)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: _hint
                ? Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Semantics(
                      liveRegion: true,
                      child: StudyText(l10n.studyHint(hint)),
                    ),
                  )
                : TextButton(
                    style: TextButton.styleFrom(padding: EdgeInsets.zero),
                    onPressed: () => setState(() => _hint = true),
                    child: Text(l10n.studyShowHint),
                  ),
          ),
      ],
    );
  }

  /// The recording and the sentence. Without a recording the words are shown
  /// instead, so the question can still be answered.
  List<Widget> _prompt(AppLocalizations l10n) {
    final theme = Theme.of(context);
    final q = _question;
    final audio = q.audio;
    return [
      if (audio != null) ...[
        if (audio.src.isEmpty)
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  StudyText(audio.text, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    l10n.studyNoRecording,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: ListenButton(
              src: audio.src,
              auto: true,
              label: l10n.studyListen,
            ),
          ),
        const SizedBox(height: 16),
      ],
      if (q.text case final text?
          when q.type != QuestionType.fill && text != audio?.text) ...[
        StudyText(
          text.replaceAll(gapMark, '＿＿＿'),
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 16),
      ],
    ];
  }

  /// Speaking and handwriting: the learner compares with the model.
  Widget _selfAssessed(AppLocalizations l10n, List<Widget> head) {
    final theme = Theme.of(context);
    final q = _question;
    final writing = q.type == QuestionType.writeHanzi;
    void done(bool ok) {
      widget.onAnswer(
        writing ? {'passed': ok} : {'selfRating': ok ? 'ok' : 'again'},
      );
      widget.onNext();
    }

    return PlayerFrame(
      actions: writing && !_hint
          ? FilledButton(
              onPressed: () => setState(() => _hint = true),
              child: Text(l10n.studyShowModel),
            )
          : TwoButtons(
              other: OutlinedButton(
                onPressed: () => done(false),
                child: Text(l10n.studyAgain),
              ),
              main: FilledButton(
                onPressed: () => done(true),
                child: Text(writing ? l10n.studyWroteIt : l10n.studySaidIt),
              ),
            ),
      children: [
        ...head,
        if (writing)
          _hint
              ? StudyText(
                  q.hanzi ?? '',
                  style: const TextStyle(
                    fontSize: 120,
                    height: 1.2,
                    fontWeight: FontWeight.w700,
                  ),
                )
              : Text(l10n.studyWriteFirst, style: theme.textTheme.bodyLarge)
        else ...[
          if (q.text case final text?)
            StudyText(text, style: theme.textTheme.titleLarge),
          const SizedBox(height: 12),
          if (q.audio case final audio?)
            audio.src.isEmpty
                ? Text(
                    l10n.studyNoModel,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  )
                : Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: ListenButton(
                      src: audio.src,
                      auto: true,
                      label: l10n.studyListenModel,
                    ),
                  ),
          if (q.checks.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(l10n.studySayAloud, style: theme.textTheme.titleSmall),
            for (final check in q.checks)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const ExcludeSemantics(child: Text('•  ')),
                    Expanded(child: StudyText(check)),
                  ],
                ),
              ),
          ],
        ],
      ],
    );
  }
}

/// Whether the answer was right, the right one if not, and why.
class Verdict extends StatelessWidget {
  const Verdict({super.key, required this.question, required this.correct});

  final Question question;
  final bool correct;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final color = correct ? context.palette.success : theme.colorScheme.error;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(correct ? AppIcons.check : AppIcons.close, color: color),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                correct ? l10n.studyCorrect : l10n.studyIncorrect,
                style: theme.textTheme.titleMedium?.copyWith(color: color),
              ),
            ),
          ],
        ),
        if (!correct) ...[
          const SizedBox(height: 4),
          StudyText(l10n.studyKey(answerText(l10n, question, question.key))),
        ],
        const SizedBox(height: 4),
        StudyText(question.explain),
      ],
    );
  }
}

final _latin = RegExp('[a-z]', caseSensitive: false);

/// An answer or key as readable text.
String answerText(AppLocalizations l10n, Question question, Answer answer) {
  if (answer['choice'] case final String choice) {
    return question.type == QuestionType.tone
        ? l10n.zhTone(int.parse(choice))
        : choice;
  }
  if (answer['text'] case final String text) return text;
  if (answer['accept'] case [final String first, ...]) return first;
  if (answer['order'] case final List<dynamic> words) {
    return words.join(words.any((w) => _latin.hasMatch('$w')) ? ' ' : '');
  }
  if (answer['pairs'] case final Map<String, dynamic> pairs) {
    return [for (final e in pairs.entries) '\n${e.key} = ${e.value}'].join();
  }
  return '';
}
