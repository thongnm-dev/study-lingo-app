import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/router/route_names.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/widgets/message_view.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/unit.dart';

/// A short outlined label.
class StudyTag extends StatelessWidget {
  const StudyTag(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.outline),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        label,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

/// A title, followed by a tag while no teacher has reviewed it.
class DraftTitle extends StatelessWidget {
  const DraftTitle(this.title, {super.key, required this.draft, this.style});

  final String title;
  final bool draft;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 4,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      Text(title, style: style),
      if (draft) StudyTag(AppLocalizations.of(context).studyDraft),
    ],
  );
}

/// Name, purpose and progress of a chapter, stage or text.
class GroupHead extends StatelessWidget {
  const GroupHead({
    super.key,
    required this.group,
    required this.eyebrow,
    this.onOpen,
  });

  final StudyGroup group;
  final String eyebrow;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final progress = group.progress;
    return InkWell(
      onTap: onOpen,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text(eyebrow, style: muted)),
                if (onOpen != null) const Icon(AppIcons.chevronRight, size: 18),
              ],
            ),
            DraftTitle(
              group.title,
              draft: group.draft,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 4),
            Text(group.intro),
            if (progress.total > 0) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: LinearProgressIndicator(
                      value: progress.ratio,
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(4),
                      semanticsLabel: AppLocalizations.of(
                        context,
                      ).studyProgress,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text('${progress.done}/${progress.total}', style: muted),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The colored circle that tells the state of a lesson.
class UnitStateBadge extends StatelessWidget {
  const UnitStateBadge(this.state, {super.key, this.label});

  final UnitState state;

  /// Shown in place of the icon, for example the number of a step.
  final String? label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (background, foreground, icon) = switch (state) {
      UnitState.locked => (
        scheme.outlineVariant,
        scheme.onSurfaceVariant,
        AppIcons.lock,
      ),
      UnitState.open => (
        scheme.primaryContainer,
        scheme.onPrimaryContainer,
        AppIcons.play,
      ),
      UnitState.inProgress => (scheme.primary, scheme.onPrimary, AppIcons.play),
      UnitState.completed => (scheme.primary, scheme.onPrimary, AppIcons.check),
    };
    return CircleAvatar(
      radius: 20,
      backgroundColor: background,
      foregroundColor: foreground,
      child: label == null
          ? Icon(icon, size: 18)
          : Text(
              label!,
              textScaler: TextScaler.noScaling,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
    );
  }
}

extension UnitStateNames on AppLocalizations {
  String unitState(UnitState state) => switch (state) {
    UnitState.locked => studyStateLocked,
    UnitState.open => studyStateOpen,
    UnitState.inProgress => studyStateInProgress,
    UnitState.completed => studyStateDone,
  };
}

/// One lesson in a list. A locked one tells what to study first.
class UnitTile extends StatelessWidget {
  const UnitTile({
    super.key,
    required this.unit,
    required this.kind,
    required this.path,
  });

  final StudyUnit unit;
  final String kind;
  final String path;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final locked = unit.state == UnitState.locked;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      leading: UnitStateBadge(unit.state),
      title: DraftTitle(
        unit.title,
        draft: unit.draft,
        style: theme.textTheme.titleSmall?.copyWith(
          fontSize: 16,
          height: 22 / 16,
        ),
      ),
      subtitle: Text(
        [
          l10n.studyUnitNote(kind, unit.minutes, l10n.unitState(unit.state)),
          if (locked) l10n.studyRequires(unit.requires.join(', ')),
        ].join('\n'),
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      trailing: locked ? null : const Icon(AppIcons.chevronRight, size: 18),
      onTap: locked ? null : () => context.push(path),
    );
  }
}

/// Said in place of lessons that are still being written.
class StudySoon extends StatelessWidget {
  const StudySoon(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
    child: Text(
      message,
      style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
    ),
  );
}

/// The card around a chapter, stage or text.
class GroupCard extends StatelessWidget {
  const GroupCard({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [...children, const SizedBox(height: 8)],
    ),
  );
}

/// Shown when there is nothing to study yet, or the chapter is [gone].
class StudyEmpty extends StatelessWidget {
  const StudyEmpty({super.key, required this.lang, this.gone = false});

  final String lang;
  final bool gone;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return MessageView(
      languageCode: lang,
      title: gone ? l10n.studyGoneTitle : l10n.studyEmptyTitle,
      message: gone ? l10n.studyGoneBody : l10n.studyEmptyBody,
      actionLabel: gone ? l10n.studyToRoadmap : l10n.navCenterHome,
      onAction: () => context.go(
        gone
            ? RouteNames.centerSection(lang, 'roadmap')
            : RouteNames.center(lang),
      ),
    );
  }
}
