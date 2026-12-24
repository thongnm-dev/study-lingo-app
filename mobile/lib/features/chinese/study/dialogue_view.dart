import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../config/di/service_locator.dart';
import '../../../l10n/app_localizations.dart';
import '../../learning/presentation/bloc/aid_cubit.dart';
import '../../learning/presentation/widgets/lesson_card.dart';
import '../../learning/presentation/widgets/listen_button.dart';
import '../../learning/presentation/widgets/study_text.dart';
import 'chinese_study.dart';

List<InlineSpan> chineseSpans(BuildContext context, String text) =>
    scriptSpans(text, const Locale('zh'));

class _PinyinCubit extends AidCubit {
  _PinyinCubit() : super(getIt(), 'pinyin');
}

class _MeaningCubit extends AidCubit {
  _MeaningCubit() : super(getIt(), 'meaning');
}

/// The dialogue of a text as a chat. Pinyin and meaning can be hidden.
class DialogueView extends StatelessWidget {
  const DialogueView(this.lines, {super.key});

  final List<DialogueLine> lines;

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => _PinyinCubit()..load()),
      BlocProvider(create: (_) => _MeaningCubit()..load()),
    ],
    child: Builder(builder: _build),
  );

  Widget _build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final pinyin = context.watch<_PinyinCubit>();
    final meaning = context.watch<_MeaningCubit>();
    final speakers = {for (final l in lines) l.speaker}.toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          children: [
            for (final (label, cubit) in [
              (l10n.zhPinyin, pinyin),
              (l10n.zhMeaning, meaning),
            ])
              FilterChip(
                label: Text(label),
                selected: cubit.state,
                onSelected: (_) => cubit.toggle(),
              ),
          ],
        ),
        if (lines.every((l) => l.audio.isEmpty)) ...[
          const SizedBox(height: 8),
          Text(
            l10n.studyNoRecording,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        for (final line in lines)
          _Bubble(
            line: line,
            mine: speakers.indexOf(line.speaker).isOdd,
            pinyin: pinyin.state,
            meaning: meaning.state,
          ),
      ],
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.line,
    required this.mine,
    required this.pinyin,
    required this.meaning,
  });

  final DialogueLine line;

  /// On the right side, for the second speaker.
  final bool mine;
  final bool pinyin;
  final bool meaning;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const round = Radius.circular(20), corner = Radius.circular(4);
    return Padding(
      padding: EdgeInsets.only(
        top: 12,
        left: mine ? 32 : 0,
        right: mine ? 0 : 32,
      ),
      child: Column(
        crossAxisAlignment: mine
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          StudyText(line.speaker, style: theme.textTheme.bodySmall),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: mine
                  ? theme.colorScheme.primaryContainer
                  : theme.colorScheme.surfaceContainer,
              border: mine
                  ? null
                  : Border.all(color: theme.colorScheme.outlineVariant),
              borderRadius: BorderRadius.only(
                topLeft: mine ? round : corner,
                topRight: mine ? corner : round,
                bottomLeft: round,
                bottomRight: round,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: SentenceBody(
                    text: line.text,
                    reading: pinyin ? line.pinyin : '',
                    meaning: meaning ? line.meaning : '',
                  ),
                ),
                ListenButton(src: line.audio),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
