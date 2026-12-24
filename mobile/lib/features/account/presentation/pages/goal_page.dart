import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/router/route_names.dart';
import '../../../../core/session/language_names.dart';
import '../../../../core/widgets/inline_error.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../../core/widgets/mascot.dart';
import '../../../../core/widgets/page_body.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/domain/repositories/auth_repository.dart';
import '../../domain/entities/enrollment.dart';
import '../bloc/account_cubit.dart';

/// Sets the goal of a language, which adds the language when it is new. Every
/// question has a default or can be skipped.
class GoalPage extends StatefulWidget {
  const GoalPage({super.key, required this.lang});

  final String lang;

  @override
  State<GoalPage> createState() => _GoalPageState();
}

class _GoalPageState extends State<GoalPage> {
  static const _firstLevel = {'en': 'A1', 'ja': 'N5', 'zh': 'HSK 1'};

  late final Enrollment? _before = context
      .read<AccountCubit>()
      .state
      .enrollment(widget.lang);
  late StudyReason? _reason = _before?.reason;
  late int _minutes = _before?.dailyMinutes ?? 10;
  late bool _knowsKana = _before?.knowsKana ?? false;
  // Only on the way in, not when an existing goal is changed.
  late final bool _askName =
      _before == null &&
      context.read<AccountCubit>().state.account?.hasName == false;
  final _name = TextEditingController();
  bool _saving = false;

  // Shown above the button: a snack bar would cover it.
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    final cubit = context.read<AccountCubit>();
    final name = _name.text.trim();
    try {
      if (name.isNotEmpty) await cubit.update(displayName: name);
      await cubit.saveEnrollment(
        widget.lang,
        reason: _reason,
        dailyMinutes: _minutes,
        knowsKana: widget.lang == 'ja' ? _knowsKana : null,
        hidden: false,
      );
      if (mounted) context.go(RouteNames.center(widget.lang));
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = e.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final editing = _before?.hidden == false;
    return Scaffold(
      appBar: AppBar(),
      body: PageBody(
        maxWidth: 480,
        children: [
          Row(
            children: [
              Mascot(languageCode: widget.lang, size: 80),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  l10n.goalTitle(l10n.languageName(widget.lang)),
                  style: theme.textTheme.headlineSmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          if (_askName) ...[
            LabeledField(
              label: l10n.goalName,
              child: TextField(
                controller: _name,
                maxLength: 50,
                textCapitalization: TextCapitalization.words,
                autofillHints: const [AutofillHints.givenName],
                decoration: const InputDecoration(counterText: ''),
              ),
            ),
            const SizedBox(height: 24),
          ],
          _Question<StudyReason>(
            title: l10n.goalReason,
            selected: _reason,
            options: {
              StudyReason.travel: l10n.reasonTravel,
              StudyReason.work: l10n.reasonWork,
              StudyReason.exam: l10n.reasonExam,
              StudyReason.hobby: l10n.reasonHobby,
            },
            onSelected: (v) => setState(() => _reason = v),
          ),
          _Question<int>(
            title: l10n.goalMinutes,
            selected: _minutes,
            options: {
              for (final m in const [5, 10, 20]) m: l10n.goalMinutesOption(m),
            },
            onSelected: (v) => setState(() => _minutes = v),
          ),
          if (widget.lang == 'ja')
            _Question<bool>(
              title: l10n.goalStart,
              selected: _knowsKana,
              options: {false: l10n.goalStartNew, true: l10n.goalStartKana},
              onSelected: (v) => setState(() => _knowsKana = v),
            ),
          Text(
            l10n.goalLevelNote(_before?.level ?? _firstLevel[widget.lang]!),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          if (_error case final error?) InlineError(error),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: Text(editing ? l10n.goalSave : l10n.goalEnter),
          ),
        ],
      ),
    );
  }
}

class _Question<T> extends StatelessWidget {
  const _Question({
    required this.title,
    required this.selected,
    required this.options,
    required this.onSelected,
  });

  final String title;
  final T? selected;
  final Map<T, String> options;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final MapEntry(key: value, value: label) in options.entries)
              ChoiceChip(
                label: Text(label),
                padding: const EdgeInsets.all(12),
                selected: selected == value,
                onSelected: (_) => onSelected(value),
              ),
          ],
        ),
      ],
    ),
  );
}
