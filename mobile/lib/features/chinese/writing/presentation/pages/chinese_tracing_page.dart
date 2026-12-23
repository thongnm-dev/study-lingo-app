import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../config/di/service_locator.dart';
import '../../../../../core/constants/app_icons.dart';
import '../../../../../core/widgets/writing_check_area.dart';
import '../../../../../l10n/app_localizations.dart';
import '../bloc/chinese_writing_check_cubit.dart';
import '../bloc/chinese_writing_cubit.dart';
import '../widgets/chinese_tracing_canvas.dart';

/// Chinese handwriting practice: pinyin and meaning on top, a 米 grid to write
/// on, and a check of stroke count, order, direction and shape.
class ChineseTracingPage extends StatelessWidget {
  const ChineseTracingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<ChineseWritingCubit>()..load()),
        BlocProvider(create: (_) => getIt<ChineseWritingCheckCubit>()..load()),
      ],
      child: const _TracingView(),
    );
  }
}

class _TracingView extends StatefulWidget {
  const _TracingView();

  @override
  State<_TracingView> createState() => _TracingViewState();
}

class _TracingViewState extends State<_TracingView> {
  // Transient drawing state: completed strokes + the one in progress.
  final List<List<Offset>> _strokes = [];

  void _startStroke(Offset p) {
    context.read<ChineseWritingCheckCubit>().reset();
    setState(() => _strokes.add([p]));
  }

  void _appendPoint(Offset p) => setState(() => _strokes.last.add(p));

  void _clear() {
    context.read<ChineseWritingCheckCubit>().reset();
    setState(_strokes.clear);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final check = context.watch<ChineseWritingCheckCubit>().state;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.writingTitle)),
      body: BlocConsumer<ChineseWritingCubit, ChineseWritingState>(
        listenWhen: (a, b) => a.index != b.index,
        listener: (_, _) => _clear(),
        builder: (context, state) {
          final character = state.current;
          final template = check.templates[character?.glyph];
          if (character == null || template == null) {
            return const Center(child: CircularProgressIndicator());
          }
          final total = state.characters.length;
          return Column(
            children: [
              LinearProgressIndicator(value: (state.index + 1) / total),
              const SizedBox(height: 16),
              Text(
                l10n.writingProgress(state.index + 1, total),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              Text(character.pinyin, style: theme.textTheme.headlineSmall),
              Text(
                character.meaning,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Center(
                    child: ChineseTracingCanvas(
                      template: template,
                      strokes: _strokes,
                      onStrokeStart: _startStroke,
                      onStrokePoint: _appendPoint,
                    ),
                  ),
                ),
              ),
              WritingCheckArea(
                state: check,
                onCheck: _strokes.isEmpty
                    ? null
                    : () => context.read<ChineseWritingCheckCubit>().check(
                        character.glyph,
                        _strokes,
                      ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _clear,
                          icon: const Icon(AppIcons.refresh),
                          label: Text(l10n.writingClear),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(52),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: state.isLast
                              ? () => context.pop()
                              : context.read<ChineseWritingCubit>().next,
                          icon: Icon(
                            state.isLast
                                ? AppIcons.check
                                : AppIcons.arrowForward,
                          ),
                          label: Text(
                            state.isLast
                                ? l10n.writingFinish
                                : l10n.writingNext,
                          ),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(52),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
