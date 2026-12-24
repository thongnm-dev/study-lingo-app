import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/di/service_locator.dart';
import '../../../../config/router/route_names.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/widgets/message_view.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/domain/repositories/auth_repository.dart';
import '../../domain/entities/library.dart';
import '../../domain/entities/unit.dart';
import '../../domain/repositories/study_repository.dart';
import '../../domain/services/schedule.dart';
import '../bloc/sync_cubit.dart';
import 'lesson_card.dart';
import 'review_card.dart';
import 'review_words.dart';
import 'study_text.dart';
import 'study_view.dart';
import 'unit_widgets.dart';

/// The two lists of a center, named like their part of the path.
enum LibraryKind {
  vocabulary,
  grammar;

  String section(AppLocalizations l10n) => switch (this) {
    vocabulary => l10n.sectionVocabulary,
    grammar => l10n.sectionGrammar,
  };
}

/// One line of the list.
typedef LibraryRow = ({String text, String reading, String meaning});

/// All words or grammar points of the level, in the order of the path. Open
/// from the start, whatever lessons are done.
class LibraryView<T> extends StatelessWidget {
  const LibraryView({
    super.key,
    required this.lang,
    required this.kind,
    required this.parse,
    required this.link,
    required this.row,
    required this.searchHelp,
    this.reading,
  });

  final String lang;
  final LibraryKind kind;
  final T Function(Json json) parse;
  final LessonLink Function(Json json) link;
  final LibraryRow Function(T item) row;

  /// Said when nothing is found: what can be typed.
  final String searchHelp;

  /// Name of the switch that hides readings. Null when there are none.
  final String? reading;

  @override
  Widget build(BuildContext context) => StudyView<List<LibraryEntry<T>>>(
    lang: lang,
    path: '/${kind.name}',
    parse: (json) => listOf(
      json['items'],
      (item) => LibraryEntry.fromJson(item, parse, link),
    ),
    builder: (_, entries) =>
        entries.isEmpty ? StudyEmpty(lang: lang) : _Library(this, entries),
  );
}

class _Library<T> extends StatefulWidget {
  const _Library(this.view, this.entries);

  final LibraryView<T> view;
  final List<LibraryEntry<T>> entries;

  @override
  State<_Library<T>> createState() => _LibraryState();
}

class _LibraryState<T> extends State<_Library<T>> {
  /// Longer lists start with their groups closed, so that they open fast.
  static const _maxOpen = 40;

  final _query = TextEditingController();
  bool _onlyNew = false;
  bool _readings = true;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _clear() => setState(() {
    _query.clear();
    _onlyNew = false;
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final view = widget.view;
    final words = view.kind == LibraryKind.vocabulary;
    final wanted = searchable(_query.text);
    final found = [
      for (final e in widget.entries)
        if ((!_onlyNew || e.review == null) && e.search.contains(wanted)) e,
    ];
    final groups = <List<LibraryEntry<T>>>[];
    for (final e in found) {
      if (groups.lastOrNull?.first.lesson.group.id == e.lesson.group.id) {
        groups.last.add(e);
      } else {
        groups.add([e]);
      }
    }
    final open = found.length <= _maxOpen;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ReviewCard(lang: view.lang),
        TextField(
          controller: _query,
          autocorrect: false,
          textInputAction: TextInputAction.search,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            labelText: words
                ? l10n.librarySearchWords
                : l10n.librarySearchPatterns,
            prefixIcon: const Icon(AppIcons.search),
            suffixIcon: _query.text.isEmpty
                ? null
                : IconButton(
                    tooltip: l10n.libraryClearSearch,
                    icon: const Icon(AppIcons.close),
                    onPressed: () => setState(_query.clear),
                  ),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            FilterChip(
              label: Text(l10n.studyStateOpen),
              selected: _onlyNew,
              onSelected: (on) => setState(() => _onlyNew = on),
            ),
            if (view.reading case final reading?)
              FilterChip(
                label: Text(reading),
                selected: _readings,
                onSelected: (on) => setState(() => _readings = on),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (found.isEmpty)
          MessageView(
            languageCode: view.lang,
            title: words ? l10n.libraryNoWords : l10n.libraryNoPatterns,
            message: view.searchHelp,
            actionLabel: l10n.libraryClear,
            onAction: _clear,
          ),
        for (final group in groups) _group(group, open: open),
      ],
    );
  }

  Widget _group(List<LibraryEntry<T>> entries, {required bool open}) {
    final theme = Theme.of(context);
    final (:id, :title) = entries.first.lesson.group;
    final done = entries.where((e) => e.review != null).length;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        // Starts over when the filter changes how much there is to show.
        key: ValueKey((id, open)),
        initiallyExpanded: open,
        shape: const Border(),
        tilePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
        title: Text(title, style: theme.textTheme.titleMedium),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Row(
            children: [
              Expanded(
                child: LinearProgressIndicator(
                  value: done / entries.length,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                  semanticsLabel: AppLocalizations.of(context).studyProgress,
                ),
              ),
              const SizedBox(width: 12),
              Text('$done/${entries.length}'),
            ],
          ),
        ),
        children: [for (final e in entries) _tile(e)],
      ),
    );
  }

  Widget _tile(LibraryEntry<T> entry) {
    final theme = Theme.of(context);
    final view = widget.view;
    final (:text, :reading, :meaning) = view.row(entry.item);
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
      title: StudyText(text, style: theme.textTheme.titleMedium),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_readings && reading.isNotEmpty)
            StudyText(
              reading,
              style: TextStyle(color: theme.colorScheme.onSurface),
            ),
          StudyText(
            meaning,
            style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
      trailing: StrengthDots(entry.review),
      onTap: () => context.go(
        RouteNames.centerSection(view.lang, '${view.kind.name}/${entry.id}'),
      ),
    );
  }
}

/// Four dots that fill up as something is remembered longer.
class StrengthDots extends StatelessWidget {
  const StrengthDots(this.review, {super.key});

  final ReviewState? review;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: AppLocalizations.of(context).reviewState(review),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 1; i <= 4; i++)
            Container(
              width: 8,
              height: 8,
              margin: const EdgeInsets.only(left: 4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: (review?.strength ?? 0) >= i
                    ? scheme.primary
                    : scheme.outlineVariant,
              ),
            ),
        ],
      ),
    );
  }
}

/// One word or grammar point. [parse] may read more than the entry, such as
/// the characters of a word.
class EntryView<D> extends StatelessWidget {
  const EntryView({
    super.key,
    required this.lang,
    required this.kind,
    required this.id,
    required this.parse,
    required this.entry,
    required this.card,
    this.tools,
  });

  final String lang;
  final LibraryKind kind;
  final String id;
  final D Function(Json json) parse;
  final LibraryEntry<Object?> Function(D detail) entry;
  final Widget Function(D detail) card;

  /// A control of the language, such as the furigana switch.
  final Widget? tools;

  @override
  Widget build(BuildContext context) => StudyView<D>(
    lang: lang,
    path: '/${kind.name}/$id',
    parse: parse,
    builder: (context, detail) {
      final l10n = AppLocalizations.of(context);
      final LibraryEntry(:lesson, :review) = entry(detail);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              TextButton.icon(
                onPressed: () =>
                    context.go(RouteNames.centerSection(lang, kind.name)),
                icon: const Icon(AppIcons.chevronLeft, size: 18),
                label: Text(kind.section(l10n)),
              ),
              ?tools,
            ],
          ),
          const SizedBox(height: 8),
          if (lesson.unit.draft) ...[
            StudyTag(l10n.studyDraft),
            const SizedBox(height: 12),
          ],
          card(detail),
          const SizedBox(height: 16),
          if (review == null)
            _SaveButton(lang: lang, id: id)
          else
            Row(
              children: [
                StrengthDots(review),
                const SizedBox(width: 12),
                Expanded(child: Text(l10n.reviewState(review))),
              ],
            ),
          const SizedBox(height: 16),
          if (kind == LibraryKind.grammar) ...[
            FilledButton(
              onPressed: () => context.push(
                RouteNames.centerSection(lang, 'grammar/$id/practice'),
              ),
              child: Text(l10n.studyPractice),
            ),
            const SizedBox(height: 8),
          ],
          if (lesson.unit.state == UnitState.locked)
            Text(
              l10n.libraryLessonLocked(lesson.title),
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            )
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
}

/// Puts it in the schedule. The page then loads again and shows when it is due.
class _SaveButton extends StatefulWidget {
  const _SaveButton({required this.lang, required this.id});

  final String lang;
  final String id;

  @override
  State<_SaveButton> createState() => _SaveButtonState();
}

class _SaveButtonState extends State<_SaveButton> {
  bool _busy = false;
  String? _error;

  Future<void> _save() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await getIt<StudyRepository>().saveItem(widget.lang, widget.id);
      getIt<SyncCubit>().changed();
    } on AuthException catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = e.message;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      OutlinedButton.icon(
        onPressed: _busy ? null : _save,
        icon: const Icon(AppIcons.add, size: 20),
        label: Text(AppLocalizations.of(context).librarySave),
      ),
      if (_error case final error?)
        Semantics(
          liveRegion: true,
          child: Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              error,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ),
    ],
  );
}

/// The characters a word is made of. Nothing while there is no data.
class WordCharacters extends StatelessWidget {
  const WordCharacters({
    super.key,
    required this.title,
    required this.characters,
  });

  final String title;
  final List<({String symbol, String about, String? path})> characters;

  @override
  Widget build(BuildContext context) => _Part(
    title: title,
    children: [
      for (final c in characters)
        ListTile(
          onTap: c.path == null ? null : () => context.go(c.path!),
          trailing: c.path == null
              ? null
              : const Icon(AppIcons.chevronRight, size: 18),
          leading: StudyText(
            c.symbol,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          title: Text(c.about),
        ),
    ],
  );
}

/// Words of the level that share a character.
class RelatedWords extends StatelessWidget {
  const RelatedWords({super.key, required this.lang, required this.words});

  final String lang;
  final List<({String id, String text, String meaning})> words;

  @override
  Widget build(BuildContext context) => _Part(
    title: AppLocalizations.of(context).libraryRelated,
    children: [
      for (final w in words)
        ListTile(
          title: StudyText(w.text),
          subtitle: Text(w.meaning),
          trailing: const Icon(AppIcons.chevronRight, size: 18),
          onTap: () =>
              context.go(RouteNames.centerSection(lang, 'vocabulary/${w.id}')),
        ),
    ],
  );
}

class _Part extends StatelessWidget {
  const _Part({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => children.isEmpty
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.only(top: 16),
          child: GroupCard(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                child: StepName(title),
              ),
              ...children,
            ],
          ),
        );
}
