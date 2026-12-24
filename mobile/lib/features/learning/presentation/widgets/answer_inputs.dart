import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/question.dart';
import 'answer_tile.dart';
import 'study_text.dart';

/// Where a fill-in question has its gap.
const gapMark = '____';

/// The part of a question to answer. [onChanged] gets null while the answer is
/// not complete. A null [onChanged] locks the input after the check.
class AnswerInput extends StatelessWidget {
  const AnswerInput({
    super.key,
    required this.question,
    required this.value,
    required this.onChanged,
    required this.onSubmitted,
  });

  final Question question;
  final Answer? value;
  final ValueChanged<Answer?>? onChanged;

  /// The keyboard's "done" key.
  final VoidCallback onSubmitted;

  @override
  Widget build(BuildContext context) => switch (question.type) {
    QuestionType.choice || QuestionType.tone => _Choice(this),
    QuestionType.fill => _Fill(this),
    QuestionType.match => _Match(this),
    QuestionType.order => _Order(this),
    QuestionType.speak || QuestionType.writeHanzi => const SizedBox.shrink(),
  };
}

class _Choice extends StatelessWidget {
  const _Choice(this.input);

  final AnswerInput input;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final AnswerInput(:question, :value, :onChanged) = input;
    final tone = question.type == QuestionType.tone;
    final tiles = [
      for (final option in question.options)
        AnswerTile(
          tone ? l10n.zhTone(int.parse(option)) : option,
          inGroup: true,
          selected: value?['choice'] == option,
          mark: onChanged != null
              ? null
              : option == question.key['choice']
              ? Mark.right
              : option == value?['choice']
              ? Mark.wrong
              : null,
          onTap: onChanged == null ? null : () => onChanged({'choice': option}),
        ),
    ];
    return Column(
      children: [
        // Tones are short and fit two in a row.
        for (var i = 0; i < tiles.length; i += tone ? 2 : 1)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: tone
                ? Row(
                    children: [
                      Expanded(child: tiles[i]),
                      const SizedBox(width: 12),
                      Expanded(
                        child: i + 1 < tiles.length
                            ? tiles[i + 1]
                            : const SizedBox.shrink(),
                      ),
                    ],
                  )
                : tiles[i],
          ),
      ],
    );
  }
}

class _Fill extends StatefulWidget {
  const _Fill(this.input);

  final AnswerInput input;

  @override
  State<_Fill> createState() => _FillState();
}

class _FillState extends State<_Fill> {
  late final _controller = TextEditingController(
    text: widget.input.value?['text'] as String?,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AnswerInput(:question, :onChanged, :onSubmitted) = widget.input;
    final style = Theme.of(context).textTheme.titleMedium;
    final parts = (question.text ?? '').split(gapMark);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (parts.first.trim() case final before when before.isNotEmpty)
          StudyText(before, style: style),
        SizedBox(
          width: 180,
          child: TextField(
            controller: _controller,
            autofocus: true,
            readOnly: onChanged == null,
            autocorrect: false,
            enableSuggestions: false,
            textInputAction: TextInputAction.done,
            style: style,
            decoration: InputDecoration(
              hintText: AppLocalizations.of(context).studyFillHint,
            ),
            onChanged: (text) =>
                onChanged?.call(text.trim().isEmpty ? null : {'text': text}),
            onSubmitted: (_) => onSubmitted(),
          ),
        ),
        if (parts.last.trim() case final after
            when parts.length > 1 && after.isNotEmpty)
          StudyText(after, style: style),
      ],
    );
  }
}

/// Tap one on the left, then its partner on the right. Tap a pair to undo it.
class _Match extends StatefulWidget {
  const _Match(this.input);

  final AnswerInput input;

  @override
  State<_Match> createState() => _MatchState();
}

class _MatchState extends State<_Match> {
  late Map<String, String> _pairs = {
    ...?(widget.input.value?['pairs'] as Map?)?.cast<String, String>(),
  };
  String? _active;

  void _update(Map<String, String> pairs) {
    setState(() {
      _pairs = pairs;
      _active = null;
    });
    widget.input.onChanged!(
      pairs.length == widget.input.question.left.length
          ? {'pairs': pairs}
          : null,
    );
  }

  void _undo(String left) => _update({..._pairs}..remove(left));

  @override
  Widget build(BuildContext context) {
    final question = widget.input.question;
    final open = widget.input.onChanged != null;
    final l10n = AppLocalizations.of(context);
    final left = question.left, right = question.right;
    int? number(String? l) =>
        _pairs.containsKey(l) ? left.indexOf(l!) + 1 : null;
    Mark? mark(String? l) => open || l == null
        ? null
        : (question.key['pairs'] as Map)[l] == _pairs[l]
        ? Mark.right
        : Mark.wrong;

    Widget leftTile(String l) => AnswerTile(
      l,
      selected: _active == l,
      number: number(l),
      mark: mark(l),
      onTap: !open
          ? null
          : () => _pairs.containsKey(l)
                ? _undo(l)
                : setState(() => _active = _active == l ? null : l),
    );
    Widget rightTile(String r) {
      final owner = left.where((l) => _pairs[l] == r).firstOrNull;
      return AnswerTile(
        r,
        number: number(owner),
        mark: mark(owner),
        onTap: !open || (owner == null && _active == null)
            ? null
            : () => owner != null
                  ? _undo(owner)
                  : _update({..._pairs, _active!: r}),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < left.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: leftTile(left[i])),
                  const SizedBox(width: 12),
                  Expanded(child: rightTile(right[i])),
                ],
              ),
            ),
          ),
        if (open)
          Text(
            _active == null ? l10n.studyMatchLeft : l10n.studyMatchRight,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}

/// Tap a word to add it to the sentence, tap it there to take it back. Words
/// can repeat, so they are told apart by their place.
class _Order extends StatefulWidget {
  const _Order(this.input);

  final AnswerInput input;

  @override
  State<_Order> createState() => _OrderState();
}

class _OrderState extends State<_Order> {
  late List<int> _picked = _restore();

  List<String> get _tokens => widget.input.question.tokens;

  List<int> _restore() {
    final picked = <int>[];
    for (final word in widget.input.value?['order'] as List? ?? const []) {
      picked.add(
        _tokens.indexed
            .firstWhere((t) => t.$2 == word && !picked.contains(t.$1))
            .$1,
      );
    }
    return picked;
  }

  void _update(List<int> picked) {
    setState(() => _picked = picked);
    widget.input.onChanged!(
      picked.length == _tokens.length
          ? {
              'order': [for (final i in picked) _tokens[i]],
            }
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final open = widget.input.onChanged != null;
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          container: true,
          label: l10n.studyYourSentence,
          child: Container(
            constraints: const BoxConstraints(minHeight: 64),
            padding: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: Theme.of(context).colorScheme.outline,
                ),
              ),
            ),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final i in _picked)
                  AnswerTile(
                    _tokens[i],
                    fill: false,
                    onTap: !open
                        ? null
                        : () => _update([..._picked]..remove(i)),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (open)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (i, token) in _tokens.indexed)
                // Keeps its place, so the other words don't move.
                Visibility.maintain(
                  visible: !_picked.contains(i),
                  child: ExcludeSemantics(
                    excluding: _picked.contains(i),
                    child: AnswerTile(
                      token,
                      fill: false,
                      onTap: _picked.contains(i)
                          ? null
                          : () => _update([..._picked, i]),
                    ),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}
