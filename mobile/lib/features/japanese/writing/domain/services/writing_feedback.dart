import '../../../../../core/stroke/writing_result.dart';
import '../../../../../l10n/app_localizations.dart';

typedef Criterion = ({String name, String text, bool ok});

/// What the learner reads after writing a character: four criteria, one piece
/// of advice, and the model stroke to look at again.
class CharacterFeedback {
  CharacterFeedback(
    AppLocalizations l10n,
    WritingResult result, {
    required int written,
    required int model,
  }) {
    Iterable<WritingIssue> of(WritingIssueKind kind) =>
        result.issues.where((i) => i.kind == kind);
    List<int> strokes(WritingIssueKind kind) =>
        [for (final i in of(kind)) ...i.template]..sort();
    String numbers(List<int> list) => list.map((i) => '${i + 1}').join(', ');

    final missing = strokes(WritingIssueKind.missing);
    final extra = of(WritingIssueKind.extra).expand((i) => i.written).length;
    final order = strokes(WritingIssueKind.wrongOrder);
    final reversed = strokes(WritingIssueKind.reversed);
    final shape = strokes(WritingIssueKind.shape);
    final offset = strokes(WritingIssueKind.offset);
    // In the wrong order another character may fit better although the shape
    // is right, so it is not mentioned yet.
    final other = order.isEmpty
        ? of(WritingIssueKind.lookalike).firstOrNull?.char
        : null;
    final count = '$written/$model';

    criteria = [
      (
        name: l10n.studyStrokes,
        text: missing.isNotEmpty
            ? l10n.jaCountMissing(count, numbers(missing))
            : extra > 0
            ? l10n.jaCountExtra(count, extra)
            : count,
        ok: missing.isEmpty && extra == 0,
      ),
      (
        name: l10n.jaOrder,
        text: order.isEmpty
            ? l10n.studyRight
            : l10n.jaOrderWrong(numbers(order)),
        ok: order.isEmpty,
      ),
      (
        name: l10n.jaDirection,
        text: reversed.isEmpty
            ? l10n.studyRight
            : l10n.jaDirectionWrong(numbers(reversed)),
        ok: reversed.isEmpty,
      ),
      (
        name: l10n.jaShape,
        text: other != null
            ? l10n.jaShapeOther(other)
            : shape.isEmpty
            ? l10n.jaShapeRight
            : l10n.jaShapeWrong(numbers(shape)),
        ok: shape.isEmpty && other == null,
      ),
    ];
    stroke = [
      ...missing,
      ...order,
      ...reversed,
      ...shape,
      ...offset,
    ].firstOrNull;
    advice = missing.isNotEmpty
        ? l10n.jaAdviceMissing(missing.first + 1, model)
        : extra > 0
        ? l10n.jaAdviceExtra(model)
        : order.isNotEmpty
        ? l10n.jaAdviceOrder
        : reversed.isNotEmpty
        ? l10n.jaAdviceDirection(reversed.first + 1)
        : other != null
        ? l10n.jaAdviceOther(other)
        : shape.isNotEmpty
        ? l10n.jaAdviceShape(shape.first + 1)
        : offset.isNotEmpty
        ? l10n.jaAdviceOffset(offset.first + 1)
        : null;
  }

  late final List<Criterion> criteria;
  late final String? advice;

  /// Index of the model stroke to look at again.
  late final int? stroke;
}
