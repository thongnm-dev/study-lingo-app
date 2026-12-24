import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../config/di/service_locator.dart';
import '../../../../../core/constants/app_icons.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../learning/domain/entities/unit.dart';
import '../../../../learning/domain/services/schedule.dart';
import '../../../../learning/presentation/widgets/lesson_card.dart';
import '../../../../learning/presentation/widgets/study_view.dart';
import '../../../../learning/presentation/widgets/unit_widgets.dart';
import '../../domain/entities/character.dart';
import '../../domain/entities/japanese_script.dart';
import '../bloc/strokes_cubit.dart';
import '../widgets/character_widgets.dart';
import 'writing_home.dart';

enum _Grouping { lesson, radical, strokes }

/// The kanji of the level.
class KanjiList extends StatelessWidget {
  const KanjiList({super.key});

  @override
  Widget build(BuildContext context) => StudyView<KanjiLevel>(
    lang: 'ja',
    path: '/kanji',
    parse: kanjiLevel,
    builder: (_, level) => level.items.isEmpty
        ? const StudyEmpty(lang: 'ja')
        : _List(items: level.items),
  );
}

class _List extends StatefulWidget {
  const _List({required this.items});

  final List<KanjiEntry> items;

  @override
  State<_List> createState() => _ListState();
}

class _ListState extends State<_List> {
  _Grouping _by = _Grouping.lesson;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = TextStyle(color: theme.colorScheme.onSurfaceVariant);
    final query = searchable(_query);
    final found = [
      for (final k in widget.items)
        if (k.search.contains(query)) k,
    ];
    final groups = <String, List<KanjiEntry>>{};
    for (final k in found) {
      final name = switch (_by) {
        _Grouping.lesson => k.lesson.title,
        _Grouping.radical => l10n.jaRadicalGroup(k.kanji.radical),
        _Grouping.strokes => l10n.writingStrokeCount(k.kanji.strokes),
      };
      (groups[name] ??= []).add(k);
    }
    final shown = groups.entries.toList();
    if (_by == _Grouping.strokes) {
      shown.sort(
        (a, b) => a.value.first.kanji.strokes - b.value.first.kanji.strokes,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.jaKanjiLevelNote, style: muted),
        const SizedBox(height: 12),
        TextField(
          decoration: InputDecoration(
            hintText: l10n.jaKanjiSearch,
            prefixIcon: const Icon(AppIcons.search),
          ),
          autocorrect: false,
          onChanged: (text) => setState(() => _query = text),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final by in _Grouping.values)
              ChoiceChip(
                label: Text(switch (by) {
                  _Grouping.lesson => l10n.jaByLesson,
                  _Grouping.radical => l10n.jaByRadical,
                  _Grouping.strokes => l10n.studyStrokes,
                }),
                selected: _by == by,
                onSelected: (_) => setState(() => _by = by),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (shown.isEmpty) Text(l10n.jaKanjiNone),
        for (final MapEntry(key: name, value: list) in shown)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  LearnedBar(list),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final k in list)
                        CharacterTile(
                          symbol: k.symbol,
                          about: k.kanji.hanViet,
                          review: k.read,
                          width: 64,
                          onTap: () => context.go(
                            characterPath(JapaneseScript.kanji, k.symbol),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  PracticeButton(
                    script: JapaneseScript.kanji,
                    symbols: list.map((k) => k.symbol),
                    label: l10n.jaPracticeGroup,
                    outlined: true,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// One kanji.
class KanjiDetail extends StatelessWidget {
  const KanjiDetail({super.key, required this.symbol});

  final String symbol;

  @override
  Widget build(BuildContext context) => StudyView<KanjiLevel>(
    lang: 'ja',
    path: '/kanji',
    parse: kanjiLevel,
    builder: (context, level) {
      final entry = level.items.where((k) => k.symbol == symbol).firstOrNull;
      if (entry == null) return const StudyEmpty(lang: 'ja', gone: true);
      final l10n = AppLocalizations.of(context);
      final KanjiEntry(:kanji, :lesson) = entry;
      String readings(List<String> list) =>
          list.isEmpty ? l10n.jaNone : list.join('、');
      return CharacterLayout(
        key: ValueKey(symbol),
        symbol: symbol,
        script: JapaneseScript.kanji,
        back: l10n.jaBackToKanji,
        children: [
          if (lesson.draft) ...[
            StudyTag(l10n.studyDraft),
            const SizedBox(height: 8),
          ],
          Text(kanji.hanViet, style: Theme.of(context).textTheme.headlineSmall),
          Meaning(kanji.meaning),
          const SizedBox(height: 12),
          Facts([
            (l10n.jaOn, readings(kanji.on)),
            (l10n.jaKun, readings(kanji.kun)),
            (l10n.studyRadical, kanji.radical),
            (l10n.studyStrokes, '${kanji.strokes}'),
            (l10n.jaLevel, level.level),
          ]),
          const SizedBox(height: 12),
          CharacterReviews(entry),
          BlocProvider(
            create: (_) => StrokesCubit(getIt())..load([symbol]),
            child: BlocBuilder<StrokesCubit, StrokesState>(
              builder: (context, state) {
                final rivals = state.strokes?[symbol]?.rivals.keys ?? const [];
                if (rivals.isEmpty) return const SizedBox.shrink();
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PartTitle(l10n.jaRivals),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final r in rivals)
                          _rival(
                            context,
                            r,
                            level.items.where((k) => k.symbol == r).firstOrNull,
                          ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
          CharacterWords(title: l10n.jaExampleWords, words: entry.words),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: PracticeButton(
              script: JapaneseScript.kanji,
              symbols: [symbol],
            ),
          ),
          const SizedBox(height: 8),
          if (lesson.state == UnitState.locked)
            Text(l10n.libraryLessonLocked(lesson.title))
          else
            OutlinedButton(
              onPressed: () => context.push(lesson.path),
              child: Text(
                l10n.libraryOpenLesson(lesson.title),
                textAlign: TextAlign.center,
              ),
            ),
        ],
      );
    },
  );

  /// Opens only what the level has.
  static Widget _rival(
    BuildContext context,
    String symbol,
    KanjiEntry? known,
  ) => CharacterTile(
    symbol: symbol,
    about: known?.kanji.hanViet ?? '',
    tracked: false,
    width: 64,
    onTap: known == null
        ? null
        : () => context.go(characterPath(JapaneseScript.kanji, symbol)),
  );
}
