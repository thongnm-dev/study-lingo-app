import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../../config/router/route_names.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../center/presentation/widgets/center_tiles.dart';
import '../../../../learning/presentation/widgets/review_words.dart';
import '../../../../learning/presentation/widgets/study_view.dart';
import '../../domain/entities/character.dart';
import '../../domain/entities/japanese_script.dart';
import '../widgets/character_widgets.dart';
import '../widgets/stroke_order_view.dart';

/// The page of the writing house: what to review, then the three scripts.
class WritingHome extends StatelessWidget {
  const WritingHome({super.key});

  @override
  Widget build(BuildContext context) =>
      const Column(children: [ScriptReviewCard(), JapaneseScripts()]);
}

/// Characters to review today. With [onlyDue] hidden while there are none.
class ScriptReviewCard extends StatelessWidget {
  const ScriptReviewCard({super.key, this.onlyDue = false});

  final bool onlyDue;

  @override
  Widget build(BuildContext context) => StudyView<ScriptDue>(
    lang: 'ja',
    path: '/script/reviews/due',
    parse: ScriptDue.fromJson,
    placeholder: (_) => const SizedBox.shrink(),
    builder: (context, due) {
      if (onlyDue && due.total == 0) return const SizedBox.shrink();
      final l10n = AppLocalizations.of(context);
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: SizedBox(
          width: double.infinity,
          child: CenterCard(
            title: l10n.jaScriptReview,
            intro: due.total > 0
                ? l10n.jaScriptDue(due.text)
                : switch (due.nextAt) {
                    final at? => l10n.jaScriptNext(l10n.when(at)),
                    null => l10n.jaScriptReviewIntro,
                  },
            children: [
              if (due.total > 0)
                FilledButton(
                  onPressed: () => context.push(
                    RouteNames.centerSection('ja', 'writing/review'),
                  ),
                  child: Text(l10n.reviewNow),
                ),
            ],
          ),
        ),
      );
    },
  );
}

/// The three scripts with the progress of each.
class JapaneseScripts extends StatelessWidget {
  const JapaneseScripts({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return CenterCard(
      title: l10n.jaScriptHouse,
      children: [
        StudyView<List<KanaEntry>>(
          lang: 'ja',
          path: '/kana',
          parse: KanaEntry.list,
          builder: (context, kana) {
            List<KanaEntry> basic(JapaneseScript script) => [
              for (final k in kana)
                if (k.script == script && k.group == KanaGroup.basic) k,
            ];
            final hiragana = basic(JapaneseScript.hiragana);
            final katakana = basic(JapaneseScript.katakana);
            final known = learnedCount(hiragana) + learnedCount(katakana);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                _ScriptTile(
                  script: JapaneseScript.hiragana,
                  about: l10n.jaHiraganaAbout,
                  characters: hiragana,
                  practice: nextRow(hiragana),
                ),
                _ScriptTile(
                  script: JapaneseScript.katakana,
                  about: l10n.jaKatakanaAbout,
                  characters: katakana,
                  practice: nextRow(katakana),
                ),
                StudyView<KanjiLevel>(
                  lang: 'ja',
                  path: '/kanji',
                  parse: kanjiLevel,
                  placeholder: (_) => const SizedBox.shrink(),
                  builder: (_, level) => _ScriptTile(
                    script: JapaneseScript.kanji,
                    about: l10n.jaKanjiAbout,
                    characters: level.items,
                    practice: level.items.where((k) => k.write == null).take(5),
                  ),
                ),
                if (known < hiragana.length + katakana.length)
                  TextButton(
                    onPressed: () => context.push(
                      RouteNames.centerSection('ja', 'writing/test'),
                    ),
                    child: Text(l10n.jaKnowKana),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _ScriptTile extends StatelessWidget {
  const _ScriptTile({
    required this.script,
    required this.about,
    required this.characters,
    required this.practice,
  });

  final JapaneseScript script;
  final String about;
  final List<JapaneseCharacter> characters;

  /// The characters to write next.
  final Iterable<JapaneseCharacter> practice;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final learned = learnedCount(characters);
    final next = practice.isEmpty ? characters.take(5) : practice;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: scheme.outlineVariant),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ExcludeSemantics(
                  child: MediaQuery.withNoTextScaling(
                    child: ScriptText.sample(
                      script,
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(script.label, style: theme.textTheme.titleMedium),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(about, style: TextStyle(color: scheme.onSurfaceVariant)),
          if (characters.isNotEmpty) ...[
            const SizedBox(height: 8),
            LearnedBar(characters),
          ],
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              OutlinedButton(
                onPressed: () =>
                    context.go(RouteNames.centerSection('ja', script.name)),
                child: Text(
                  script == JapaneseScript.kanji ? l10n.jaList : l10n.jaChart,
                ),
              ),
              if (next.isNotEmpty)
                PracticeButton(
                  script: script,
                  symbols: next.map((c) => c.symbol),
                  outlined: learned == characters.length,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// How many of [characters] were learned.
class LearnedBar extends StatelessWidget {
  const LearnedBar(this.characters, {super.key});

  final List<JapaneseCharacter> characters;

  @override
  Widget build(BuildContext context) {
    final learned = learnedCount(characters);
    return Row(
      children: [
        Expanded(
          child: LinearProgressIndicator(
            value: learned / characters.length,
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
            semanticsLabel: AppLocalizations.of(context).studyProgress,
          ),
        ),
        const SizedBox(width: 12),
        Text('$learned/${characters.length}'),
      ],
    );
  }
}
