import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../../config/router/app_router.dart';
import '../../../../../config/router/route_names.dart';
import '../../../../../core/constants/app_icons.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../domain/entities/kanji.dart';
import '../../domain/entities/writing_character.dart';

/// Detail for one [Kanji]: meaning, readings, an example word, and a button to
/// practice writing it (reuses the writing-tracing screen for this one glyph).
class KanjiDetailPage extends StatelessWidget {
  const KanjiDetailPage({super.key, required this.kanji});

  final Kanji kanji;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final meaning = kanji.meaningIn(language);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.kanjiDetailTitle(kanji.glyph))),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: Text(
              kanji.glyph,
              locale: const Locale('ja'),
              style: const TextStyle(fontSize: 120),
            ),
          ),
          Text(
            meaning,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: 24),
          if (language == 'vi')
            _ReadingRow(label: l10n.kanjiHanViet, value: kanji.hanViet),
          _ReadingRow(label: l10n.kanjiOnyomi, value: kanji.onyomi),
          _ReadingRow(label: l10n.kanjiKunyomi, value: kanji.kunyomi),
          const Divider(height: 32),
          Text(l10n.kanjiExample, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              title: Text(
                '${kanji.exampleWord} (${kanji.exampleReading})',
                style: theme.textTheme.titleMedium,
              ),
              subtitle: Text(kanji.exampleMeaningIn(language)),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () => context.push(
              RouteNames.japaneseTracing,
              extra: CharacterTracingArgs(
                title: '${l10n.writingTitle} · ${kanji.glyph}',
                characters: [
                  WritingCharacter(
                    glyph: kanji.glyph,
                    reading: kanji.kunyomi,
                    meaning: language == 'vi'
                        ? '${kanji.hanViet} · $meaning'
                        : meaning,
                  ),
                ],
              ),
            ),
            icon: const Icon(AppIcons.edit),
            label: Text(l10n.kanjiPractice),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReadingRow extends StatelessWidget {
  const _ReadingRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(child: Text(value, style: theme.textTheme.titleMedium)),
        ],
      ),
    );
  }
}
