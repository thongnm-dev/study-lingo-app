import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/widgets/ink_canvas.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../learning/presentation/widgets/player_frame.dart';
import '../bloc/character_cubit.dart';
import 'character_painter.dart';

/// Where the character of the [CharacterCubit] above is written.
class CharacterCanvas extends StatelessWidget {
  const CharacterCanvas({
    super.key,
    required this.name,
    this.model = const [],
    this.grid = true,
  });

  /// What is written, for screen readers.
  final String name;
  final List<List<Offset>> model;
  final bool grid;

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<CharacterCubit>();
    final state = cubit.state;
    final ghost = state.step == WritingStep.trace || state.ghost;
    return Semantics(
      image: true,
      label: AppLocalizations.of(context).jaCanvasLabel(name, state.done),
      child: InkCanvas(
        guide: CharacterPainter(
          scheme: Theme.of(context).colorScheme,
          grid: grid,
          ghost: ghost ? model : const [],
          numbered: ghost,
          hint: state.hint ? model.elementAtOrNull(state.done) : null,
        ),
        strokes: state.strokes,
        onStrokeStart: cubit.start,
        onStrokePoint: cubit.extend,
        onStrokeEnd: cubit.end,
      ),
    );
  }
}

/// A canvas between what to write and the tools. Held sideways the canvas
/// takes the left half, so it stays large enough to write on.
class WritingFrame extends StatelessWidget {
  const WritingFrame({
    super.key,
    required this.top,
    required this.canvas,
    required this.tools,
    required this.actions,
  });

  static const _maxCanvas = 480.0;

  final List<Widget> top;
  final Widget canvas;
  final List<Widget> tools;
  final Widget actions;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final size = constraints.biggest;
      final wide = size.width > size.height;
      final side = (wide ? size.height - 12 : size.height * 0.55).clamp(
        200.0,
        _maxCanvas,
      );
      final board = SizedBox(width: side, child: canvas);
      final rest = PlayerFrame(
        actions: actions,
        children: [
          ...top,
          if (!wide) ...[const SizedBox(height: 12), Center(child: board)],
          const SizedBox(height: 12),
          ...tools,
        ],
      );
      if (!wide) return rest;
      return Row(
        children: [
          const SizedBox(width: 24),
          Expanded(child: Center(child: board)),
          Expanded(child: rest),
        ],
      );
    },
  );
}
