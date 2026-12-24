import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../config/di/service_locator.dart';
import '../../../../../config/router/route_names.dart';
import '../../../../../core/widgets/error_retry_view.dart';
import '../../../../../core/widgets/page_body.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../account/presentation/bloc/account_cubit.dart';
import '../../../../learning/presentation/widgets/answer_tile.dart';
import '../../../../learning/presentation/widgets/lesson_card.dart';
import '../../../../learning/presentation/widgets/player_frame.dart';
import '../../../../learning/presentation/widgets/player_head.dart';
import '../../../../learning/presentation/widgets/study_view.dart';
import '../../domain/entities/japanese_script.dart';
import '../bloc/kana_test_cubit.dart';
import '../widgets/stroke_order_view.dart';

/// A short reading test. Passing it skips the Kana stage.
class KanaTestPage extends StatefulWidget {
  const KanaTestPage({super.key});

  @override
  State<KanaTestPage> createState() => _KanaTestPageState();
}

class _KanaTestPageState extends State<KanaTestPage> {
  int _round = 0;

  @override
  Widget build(BuildContext context) {
    void leave() => context.canPop()
        ? context.pop()
        : context.go(RouteNames.centerSection('ja', 'writing'));
    return StudyView<List<KanaQuestion>>(
      key: ValueKey(_round),
      lang: 'ja',
      path: '/kana-test',
      parse: kanaQuestions,
      live: false,
      placeholder: (child) => Scaffold(
        appBar: AppBar(leading: PlayerCloseButton(onPressed: leave)),
        body: PageBody(children: [child]),
      ),
      builder: (_, questions) => BlocProvider(
        create: (_) => KanaTestCubit(getIt(), getIt(), questions),
        child: BlocListener<KanaTestCubit, KanaTestState>(
          listenWhen: (_, b) => b.result?.passed == true,
          // The server noted that the learner knows Kana.
          listener: (context, _) => context.read<AccountCubit>().load(),
          child: _Test(onLeave: leave, onAgain: () => setState(() => _round++)),
        ),
      ),
    );
  }
}

class _Test extends StatelessWidget {
  const _Test({required this.onLeave, required this.onAgain});

  final VoidCallback onLeave;
  final VoidCallback onAgain;

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<KanaTestCubit>();
    final KanaTestState(:started, :answers, :result, :error) = cubit.state;
    final question = cubit.questions.elementAtOrNull(answers.length);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            if (result == null)
              PlayerHead(
                index: answers.length,
                total: cubit.questions.length,
                onLeave: onLeave,
              ),
            Expanded(
              child: KeyedSubtree(
                key: ValueKey((started, answers.length, result)),
                child: !started
                    ? _intro(context, cubit)
                    : question != null
                    ? _question(context, cubit, question)
                    : result != null
                    ? _result(context, result)
                    : error != null
                    ? ErrorRetryView(
                        languageCode: 'ja',
                        message: error,
                        onRetry: cubit.send,
                      )
                    : const Center(child: CircularProgressIndicator()),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _intro(BuildContext context, KanaTestCubit cubit) {
    final l10n = AppLocalizations.of(context);
    return PlayerFrame(
      actions: FilledButton(
        onPressed: cubit.start,
        child: Text(l10n.studyQuizStart),
      ),
      children: [
        const SizedBox(height: 16),
        PlayerCover(
          lang: 'ja',
          title: l10n.jaTestTitle,
          children: [
            Text(
              l10n.jaTestIntro(cubit.questions.length),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ],
    );
  }

  Widget _question(BuildContext context, KanaTestCubit cubit, KanaQuestion q) {
    final l10n = AppLocalizations.of(context);
    return PlayerFrame(
      actions: TextButton(
        onPressed: () => cubit.answer(''),
        child: Text(l10n.jaTestUnknown),
      ),
      children: [
        StepName(q.script.label),
        const SizedBox(height: 24),
        ScriptText(q.symbol, size: 96),
        const SizedBox(height: 8),
        Text(
          l10n.jaAskKana,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 24),
        for (final option in q.options) ...[
          AnswerTile(option, onTap: () => cubit.answer(option)),
          const SizedBox(height: 8),
        ],
      ],
    );
  }

  Widget _result(
    BuildContext context,
    ({bool passed, int correct, int total}) result,
  ) {
    final l10n = AppLocalizations.of(context);
    final (:passed, :correct, :total) = result;
    return PlayerFrame(
      actions: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FilledButton(
            onPressed: () => context.go(
              passed
                  ? RouteNames.center('ja')
                  : RouteNames.centerSection(
                      'ja',
                      JapaneseScript.hiragana.name,
                    ),
            ),
            child: Text(passed ? l10n.centerContinue : l10n.jaOpenHiragana),
          ),
          if (!passed)
            TextButton(onPressed: onAgain, child: Text(l10n.jaTestAgain)),
        ],
      ),
      children: [
        const SizedBox(height: 16),
        PlayerCover(
          lang: 'ja',
          title: passed ? l10n.jaTestPassed : l10n.jaTestFailed,
          children: [
            PlayerScore(l10n.studyScore(correct, total)),
            Text(
              passed ? l10n.jaTestPassedBody : l10n.jaTestFailedBody,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ],
    );
  }
}
