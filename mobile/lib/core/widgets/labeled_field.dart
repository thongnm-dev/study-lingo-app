import 'package:flutter/material.dart';

import '../constants/app_icons.dart';

/// A form field with its label above it. Screen readers get the label as the
/// name of the field.
class LabeledField extends StatelessWidget {
  const LabeledField({super.key, required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      ExcludeSemantics(
        child: Text(label, style: Theme.of(context).textTheme.titleSmall),
      ),
      const SizedBox(height: 6),
      Semantics(label: label, child: child),
    ],
  );
}

/// What is wrong with a field, shown under it. Pass to
/// [InputDecoration.error].
class FieldError extends StatelessWidget {
  const FieldError(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.error;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(AppIcons.errorOutline, size: 18, color: color),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            message,
            style: theme.textTheme.bodySmall?.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}

/// Rebuilds [builder] with `true` once focus has left the field inside, so an
/// error does not appear while the user is still typing.
class ErrorAfterLeaving extends StatefulWidget {
  const ErrorAfterLeaving({super.key, required this.builder});

  final Widget Function(BuildContext context, bool hasLeft) builder;

  @override
  State<ErrorAfterLeaving> createState() => _ErrorAfterLeavingState();
}

class _ErrorAfterLeavingState extends State<ErrorAfterLeaving> {
  bool _hasLeft = false;

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    onFocusChange: (focused) {
      if (!focused && !_hasLeft) setState(() => _hasLeft = true);
    },
    child: widget.builder(context, _hasLeft),
  );
}
