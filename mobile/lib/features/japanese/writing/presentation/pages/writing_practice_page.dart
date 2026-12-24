import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../config/di/service_locator.dart';
import '../../../../../config/router/route_names.dart';
import '../../../../../core/constants/app_icons.dart';
import '../../../../../core/widgets/page_body.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../account/presentation/bloc/account_cubit.dart';
import '../../../../learning/domain/services/sound_player.dart';
import '../../../../learning/presentation/bloc/sync_cubit.dart';
import '../../../../learning/presentation/widgets/listen_button.dart';
import '../../../../learning/presentation/widgets/player_frame.dart';
import '../../../../learning/presentation/widgets/player_head.dart';
import '../../../../learning/presentation/widgets/study_view.dart';
import '../../domain/entities/character.dart';
import '../../domain/entities/character_strokes.dart';
import '../../domain/entities/japanese_script.dart';
import '../../domain/services/stroke_trace.dart';
import '../bloc/character_cubit.dart';
import '../bloc/strokes_cubit.dart';
import '../bloc/writing_session_cubit.dart';
import '../widgets/character_canvas.dart';
import '../widgets/character_painter.dart';
import '../widgets/character_widgets.dart';
import '../widgets/stroke_order_view.dart';
import '../widgets/writing_result_view.dart';

/// Plays the sound for a checked character, unless the learner turned it off.
void playVerdict(BuildContext context, {required bool right}) {
  if (context.read<AccountCubit>().state.settings.soundEffects) {
    getIt<SoundPlayer>().answered(correct: right);
  }
}

/// Practices the characters of [chars]. Without any, the first five.
class WritingPracticePage extends StatelessWidget {
  const WritingPracticePage({
    super.key,
    required this.script,
    required this.chars,
  });

  final JapaneseScript script;
  final String chars;

  @override
  Widget build(BuildContext context) {
    void leave() => context.canPop()
        ? context.pop()
        : context.go(RouteNames.centerSection('ja', script.name));
    return StudyView<List<JapaneseCharacter>>(
      lang: 'ja',
      path: script == JapaneseScript.kanji ? '/kanji' : '/kana',
      parse: (json) => [
        for (final c
            in script == JapaneseScript.kanji
                ? kanjiLevel(json).items
                : KanaEntry.list(json))
          if (c.script == script && isWritable(c.symbol)) c,
      ],
      live: false,
      placeholder: (child) => Scaffold(
        appBar: AppBar(leading: PlayerCloseButton(onPressed: leave)),
        body: PageBody(children: [child]),
      ),
      builder: (_, all) {
        final wanted = [
          for (final rune in chars.runes)
            ...all.where((c) => c.symbol == String.fromCharCode(rune)),
        ];
        final queue = wanted.isEmpty ? all.take(5).toList() : wanted;
        return MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => WritingSessionCubit(getIt(), queue)),
            BlocProvider(
              create: (_) =>
                  StrokesCubit(getIt())..load(queue.map((c) => c.symbol)),
            ),
          ],
          child: _Session(script: script, onLeave: leave),
        );
      },
    );
  }
}

class _Session extends StatelessWidget {
  const _Session({required this.script, required this.onLeave});

  final JapaneseScript script;
  final VoidCallback onLeave;

  @override
  Widget build(BuildContext context) {
    final session = context.watch<WritingSessionCubit>().state;
    final strokes = context.watch<StrokesCubit>().state;
    if (session.done) {
      return Scaffold(
        body: SafeArea(
          child: _Finished(script: script, onLeave: onLeave),
        ),
      );
    }
    final character = session.queue[session.index];
    final found = strokes.strokes?[character.symbol];
    final guided = script == JapaneseScript.kanji;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PlayerHead(
              index: session.index,
              total: session.queue.length,
              onLeave: onLeave,
            ),
            Expanded(
              child: strokes.strokes == null && !strokes.failed
                  ? const Center(child: CircularProgressIndicator())
                  : BlocProvider(
                      key: ValueKey((session.queue, session.index)),
                      create: (_) => CharacterCubit(
                        found,
                        step: guided && found != null
                            ? WritingStep.watch
                            : WritingStep.write,
                        ghost: !guided && found != null,
                        autoCheck: !guided && found != null,
                      ),
                      child: found == null
                          ? _FreeWriter(character, failed: strokes.failed)
                          : _Writer(character, strokes: found, guided: guided),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// What to write, and for a kanji what it is made of.
class _Prompt extends StatelessWidget {
  const _Prompt(this.character);

  final JapaneseCharacter character;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final title = Theme.of(context).textTheme.titleLarge;
    return switch (character) {
      KanaEntry(:final romaji, :final audio) => Row(
        children: [
          Flexible(child: Text(l10n.jaWriteKana(romaji), style: title)),
          ListenButton(src: audio, auto: true),
        ],
      ),
      KanjiEntry(:final kanji) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${kanji.hanViet}: ${kanji.meaning}', style: title),
          Text(
            [
              if (kanji.on.isNotEmpty) '${l10n.jaOn}: ${kanji.on.join('、')}',
              if (kanji.kun.isNotEmpty) '${l10n.jaKun}: ${kanji.kun.join('、')}',
            ].join('. '),
            locale: const Locale('ja'),
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    };
  }
}

/// Kana are written over a faint model and checked at the last stroke. Kanji
/// go through three steps with less and less help.
class _Writer extends StatefulWidget {
  const _Writer(this.character, {required this.strokes, required this.guided});

  final JapaneseCharacter character;
  final CharacterStrokes strokes;
  final bool guided;

  @override
  State<_Writer> createState() => _WriterState();
}

class _WriterState extends State<_Writer> {
  /// After this many tries tracing again is offered.
  static const _tiring = 3;

  late final _model = strokeOffsets(widget.strokes.model);
  bool _grid = true;
  Timer? _advance;

  @override
  void dispose() {
    _advance?.cancel();
    super.dispose();
  }

  void _next() {
    _advance?.cancel();
    final session = context.read<WritingSessionCubit>();
    session.record(
      context.read<CharacterCubit>().state,
      widget.strokes.version,
    );
    session.next();
  }

  void _checked(BuildContext context, CharacterState state) {
    final right = state.result!.accepted;
    playVerdict(context, right: right);
    if (!right) return;
    context.read<WritingSessionCubit>().record(state, widget.strokes.version);
    // Kana go on by themselves. A kanji stays to be looked at.
    if (!widget.guided) {
      _advance = Timer(const Duration(milliseconds: 1400), _next);
    }
  }

  @override
  Widget build(BuildContext context) =>
      BlocListener<CharacterCubit, CharacterState>(
        listenWhen: (a, b) => a.result == null && b.result != null,
        listener: _checked,
        child: _body(context),
      );

  Widget _body(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.watch<CharacterCubit>();
    final state = cubit.state;
    final session = context.watch<WritingSessionCubit>().state;
    final top = [
      if (session.queue.length > 1) ...[
        _Strip(session),
        const SizedBox(height: 8),
      ],
      _Prompt(widget.character),
      if (widget.guided) ...[
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final (i, step) in WritingStep.values.indexed)
              ChoiceChip(
                label: Text(
                  '${i + 1}. ${switch (step) {
                    WritingStep.watch => l10n.jaStepWatch,
                    WritingStep.trace => l10n.jaStepTrace,
                    WritingStep.write => l10n.jaStepWrite,
                  }}',
                ),
                showCheckmark: false,
                selected: state.step == step,
                onSelected: (_) => cubit.go(step),
              ),
          ],
        ),
      ],
    ];
    if (state.step == WritingStep.watch) {
      return PlayerFrame(
        actions: FilledButton(
          onPressed: () => cubit.go(WritingStep.trace),
          child: Text(l10n.jaStepTrace),
        ),
        children: [
          ...top,
          const SizedBox(height: 12),
          StrokeOrderView(
            symbol: widget.character.symbol,
            strokes: widget.strokes.model,
          ),
        ],
      );
    }
    if (state.result case final result?) {
      final right = result.accepted;
      final again = Text(l10n.jaWriteAgain);
      final next = Text(l10n.jaNextCharacter);
      void retry() {
        _advance?.cancel();
        cubit.clear();
      }

      return PlayerFrame(
        actions: TwoButtons(
          other: OutlinedButton(
            onPressed: right ? retry : _next,
            child: right ? again : next,
          ),
          main: FilledButton(
            onPressed: right ? _next : retry,
            child: right ? next : again,
          ),
        ),
        children: [
          ...top,
          const SizedBox(height: 12),
          WritingResultView(
            symbol: widget.character.symbol,
            written: state.strokes,
            model: widget.strokes.model,
            result: result,
          ),
          if (!right && state.tries >= _tiring) ...[
            const SizedBox(height: 12),
            Text(l10n.jaTiring),
            TextButton(
              onPressed: () {
                if (widget.guided) return cubit.go(WritingStep.trace);
                cubit
                  ..showGhost(true)
                  ..clear();
              },
              child: Text(l10n.jaTraceAgain),
            ),
          ],
        ],
      );
    }
    return _canvas(context, cubit, top);
  }

  Widget _canvas(BuildContext context, CharacterCubit cubit, List<Widget> top) {
    final l10n = AppLocalizations.of(context);
    final state = cubit.state;
    final tracing = state.step == WritingStep.trace;
    final empty = state.done == 0;
    return WritingFrame(
      top: [
        ...top,
        const SizedBox(height: 8),
        Semantics(
          liveRegion: true,
          child: Text(
            cubit.traced
                ? l10n.jaTraced
                : l10n.jaStrokeOf(
                    (state.done + 1).clamp(1, cubit.total),
                    cubit.total,
                  ),
          ),
        ),
      ],
      canvas: CharacterCanvas(
        name: widget.character.symbol,
        model: _model,
        grid: _grid,
      ),
      tools: [
        if (state.slip case final slip?)
          Semantics(
            liveRegion: true,
            child: Text(
              _slip(l10n, slip, state.done + 1),
              textAlign: TextAlign.center,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 4,
          children: [
            if (widget.guided && !tracing)
              TextButton.icon(
                onPressed: empty ? null : cubit.undo,
                icon: const Icon(AppIcons.undo, size: 18),
                label: Text(l10n.jaUndo),
              ),
            TextButton.icon(
              onPressed: empty ? null : cubit.clear,
              icon: const Icon(AppIcons.erase, size: 18),
              label: Text(l10n.writingClear),
            ),
            if (!widget.guided)
              FilterChip(
                label: Text(l10n.jaGhost),
                selected: state.ghost,
                onSelected: cubit.showGhost,
              ),
            if (!tracing && !state.ghost)
              TextButton.icon(
                onPressed: state.hint || state.done >= cubit.total
                    ? null
                    : cubit.showHint,
                icon: const Icon(AppIcons.hint, size: 18),
                label: Text(l10n.jaHintStroke),
              ),
            FilterChip(
              label: Text(l10n.jaGrid),
              selected: _grid,
              onSelected: (on) => setState(() => _grid = on),
            ),
          ],
        ),
      ],
      actions: TwoButtons(
        other: OutlinedButton(onPressed: _next, child: Text(l10n.jaSkip)),
        main: tracing
            ? FilledButton(
                onPressed: cubit.traced
                    ? () => cubit.go(WritingStep.write)
                    : null,
                child: Text(l10n.jaStepWrite),
              )
            : FilledButton(
                onPressed: empty ? null : cubit.check,
                child: Text(l10n.writingCheck),
              ),
      ),
    );
  }

  static String _slip(AppLocalizations l10n, StrokeTrace slip, int wanted) =>
      switch (slip.kind) {
        TraceKind.wrongOrder => l10n.jaSlipOrder(slip.template! + 1, wanted),
        TraceKind.reversed => l10n.jaAdviceDirection(wanted),
        _ => l10n.jaSlipFar(wanted),
      };
}

/// The characters of this sitting, with a mark on those already right.
class _Strip extends StatelessWidget {
  const _Strip(this.session);

  final WritingSession session;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final (i, c) in session.queue.indexed)
            DecoratedBox(
              decoration: BoxDecoration(
                color: session.outcomes[c.symbol]?.passed == true
                    ? scheme.primaryContainer
                    : null,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  width: 2,
                  color: i == session.index
                      ? scheme.onPrimaryContainer
                      : scheme.outlineVariant,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                child: ScriptText(c.symbol, size: 18),
              ),
            ),
        ],
      ),
    );
  }
}

/// For a character without model strokes: write it and compare by eye.
class _FreeWriter extends StatelessWidget {
  const _FreeWriter(this.character, {required this.failed});

  final JapaneseCharacter character;
  final bool failed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.watch<CharacterCubit>();
    return WritingFrame(
      top: [
        _Prompt(character),
        const SizedBox(height: 8),
        Text(failed ? l10n.jaStrokesFailed : l10n.jaStrokesMissing),
        ScriptText(character.symbol, size: 72),
      ],
      canvas: CharacterCanvas(name: character.symbol),
      tools: const [],
      actions: TwoButtons(
        other: OutlinedButton(
          onPressed: cubit.state.done == 0 ? null : cubit.clear,
          child: Text(l10n.writingClear),
        ),
        main: FilledButton(
          onPressed: context.read<WritingSessionCubit>().next,
          child: Text(l10n.jaNextCharacter),
        ),
      ),
    );
  }
}

class _Finished extends StatelessWidget {
  const _Finished({required this.script, required this.onLeave});

  final JapaneseScript script;
  final VoidCallback onLeave;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.watch<WritingSessionCubit>();
    final session = cubit.state;
    final weak = session.weak;
    final waiting = context.watch<SyncCubit>().state.waiting > 0;
    return PlayerFrame(
      actions: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (weak.isNotEmpty) ...[
            FilledButton(
              onPressed: cubit.again,
              child: Text(l10n.jaRewrite(weak.length)),
            ),
            TextButton(onPressed: onLeave, child: Text(l10n.reviewFinish)),
          ] else
            FilledButton(onPressed: onLeave, child: Text(l10n.reviewFinish)),
        ],
      ),
      children: [
        const SizedBox(height: 16),
        PlayerCover(
          lang: 'ja',
          title: l10n.jaPracticeDone,
          children: [
            PlayerScore(
              l10n.jaWroteRight(session.passed, session.queue.length),
            ),
            if (session.passed > 0)
              Text(l10n.jaScheduled, textAlign: TextAlign.center),
            if (waiting) Text(l10n.studySavedHere, textAlign: TextAlign.center),
          ],
        ),
        if (weak.isNotEmpty) ...[
          PartTitle(l10n.jaRewriteTitle),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final c in weak)
                CharacterTile(symbol: c.symbol, tracked: false, width: 60),
            ],
          ),
        ],
      ],
    );
  }
}
