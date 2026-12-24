import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../config/di/service_locator.dart';
import '../../../l10n/app_localizations.dart';
import '../../learning/presentation/bloc/aid_cubit.dart';
import '../../learning/presentation/widgets/study_text.dart';

const _locale = Locale('ja');
final _markup = RegExp(r'\{([^{}|]+)\|([^{}|]+)\}');

/// Turns `{学生|がくせい}` into 学生 with its reading above, or into plain 学生
/// when [readings] is false.
Spans furiganaSpans({required bool readings}) => (context, text) {
  final spans = <InlineSpan>[];
  text.splitMapJoin(
    _markup,
    onMatch: (m) {
      spans.add(
        readings
            ? WidgetSpan(
                alignment: PlaceholderAlignment.baseline,
                baseline: TextBaseline.alphabetic,
                child: _Ruby(base: m[1]!, reading: m[2]!),
              )
            : TextSpan(text: m[1], locale: _locale),
      );
      return '';
    },
    onNonMatch: (part) {
      spans.addAll(scriptSpans(part, _locale));
      return '';
    },
  );
  return spans;
};

class _Ruby extends StatelessWidget {
  const _Ruby({required this.base, required this.reading});

  final String base;
  final String reading;

  @override
  Widget build(BuildContext context) {
    final size = DefaultTextStyle.of(context).style.fontSize ?? 16;
    // The text around it already scales what is inside a span.
    return MediaQuery.withNoTextScaling(
      // The base comes first so that it sets the baseline of the pair.
      child: Column(
        verticalDirection: VerticalDirection.up,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(base, locale: _locale),
          ExcludeSemantics(
            child: Text(
              reading,
              locale: _locale,
              style: TextStyle(
                fontSize: size * 0.55,
                height: 1.1,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Gives [builder] the spans the learner chose, with the switch to change them.
class Furigana extends StatelessWidget {
  const Furigana({super.key, required this.builder});

  final Widget Function(Spans spans, Widget toggle) builder;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => AidCubit(getIt(), 'furigana')..load(),
    child: BlocBuilder<AidCubit, bool>(
      builder: (context, readings) => builder(
        furiganaSpans(readings: readings),
        FilterChip(
          label: Text(AppLocalizations.of(context).jaFurigana),
          selected: readings,
          onSelected: (_) => context.read<AidCubit>().toggle(),
        ),
      ),
    ),
  );
}
