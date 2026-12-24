import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../config/di/service_locator.dart';
import '../../../../../core/constants/app_icons.dart';
import '../../../../../core/stroke/geometry.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../domain/entities/japanese_script.dart';
import '../bloc/strokes_cubit.dart';
import 'character_painter.dart';

/// A character with numbered strokes that can be played at once or one by one.
class StrokeOrderView extends StatefulWidget {
  const StrokeOrderView({
    super.key,
    required this.symbol,
    required this.strokes,
    this.compact = false,
  });

  final String symbol;
  final List<Stroke> strokes;

  /// Smaller, with only the play button.
  final bool compact;

  @override
  State<StrokeOrderView> createState() => _StrokeOrderViewState();
}

class _StrokeOrderViewState extends State<StrokeOrderView>
    with SingleTickerProviderStateMixin {
  late final _strokes = strokeOffsets(widget.strokes);

  /// Counts the strokes shown.
  late final _controller = AnimationController(
    vsync: this,
    upperBound: _strokes.length.toDouble(),
    value: _strokes.length.toDouble(),
  );
  bool _slow = false;
  bool _playing = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _run(double from, double to) async {
    _controller.value = from;
    setState(() => _playing = true);
    try {
      await _controller
          .animateTo(
            to,
            duration: Duration(milliseconds: _slow ? 1400 : 700) * (to - from),
          )
          .orCancel;
    } on TickerCanceled {
      return;
    }
    if (mounted) setState(() => _playing = false);
  }

  void _play() {
    if (!_playing) {
      _run(0, _controller.upperBound);
      return;
    }
    _controller.stop();
    setState(() => _playing = false);
  }

  void _step() {
    final shown = _controller.value.floorToDouble();
    final from = shown >= _controller.upperBound ? 0.0 : shown;
    _run(from, from + 1);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: widget.compact ? 160 : 320),
          child: AnimatedBuilder(
            animation: _controller,
            builder: (_, _) => CharacterBox(
              label: l10n.jaGlyphLabel(widget.symbol, _strokes.length),
              painter: CharacterPainter(
                scheme: scheme,
                ghost: _strokes,
                numbered: true,
                ink: _strokes,
                shown: _controller.value,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: _play,
              icon: Icon(_playing ? AppIcons.pause : AppIcons.play, size: 18),
              label: Text(_playing ? l10n.jaPause : l10n.jaPlay),
            ),
            if (!widget.compact) ...[
              OutlinedButton.icon(
                onPressed: _step,
                icon: const Icon(AppIcons.stepForward, size: 18),
                label: Text(l10n.jaStep),
              ),
              FilterChip(
                label: Text(l10n.jaSlow),
                selected: _slow,
                onSelected: (on) => setState(() => _slow = on),
              ),
            ],
          ],
        ),
        const SizedBox(height: 4),
        Text(
          l10n.writingStrokeCount(_strokes.length),
          style: TextStyle(color: scheme.onSurfaceVariant),
        ),
      ],
    );
  }
}

/// A large character with its strokes, or in the font while there are none.
class CharacterGlyph extends StatelessWidget {
  const CharacterGlyph(this.symbol, {super.key, this.compact = false});

  final String symbol;
  final bool compact;

  @override
  Widget build(BuildContext context) => BlocProvider(
    key: ValueKey(symbol),
    create: (_) => StrokesCubit(getIt())..load([symbol]),
    child: BlocBuilder<StrokesCubit, StrokesState>(
      builder: (_, state) => switch (state.strokes?[symbol]) {
        final found? => StrokeOrderView(
          symbol: symbol,
          strokes: found.model,
          compact: compact,
        ),
        null => ScriptText(symbol, size: compact ? 72 : 112),
      },
    ),
  );
}

/// Characters in the Japanese font, whatever the language of the app.
class ScriptText extends StatelessWidget {
  const ScriptText(
    this.text, {
    super.key,
    required this.size,
    this.color,
    this.weight,
  });

  ScriptText.sample(JapaneseScript script, {super.key, this.color})
    : text = script.sample,
      size = 24,
      weight = FontWeight.w700;

  final String text;
  final double size;
  final Color? color;
  final FontWeight? weight;

  @override
  Widget build(BuildContext context) => Text(
    text,
    locale: const Locale('ja'),
    textAlign: TextAlign.center,
    style: TextStyle(
      fontSize: size,
      height: 1.25,
      color: color,
      fontWeight: weight,
    ),
  );
}
