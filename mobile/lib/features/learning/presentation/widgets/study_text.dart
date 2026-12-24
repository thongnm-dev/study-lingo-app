import 'package:flutter/material.dart';

typedef Spans = List<InlineSpan> Function(BuildContext context, String text);

/// How a language shows its script. Lessons mix Vietnamese with the language
/// being learned, so each center marks its own part of a text.
class StudyScript extends InheritedWidget {
  const StudyScript({super.key, required this.spans, required super.child});

  final Spans spans;

  static List<InlineSpan> of(BuildContext context, String text) =>
      context.dependOnInheritedWidgetOfExactType<StudyScript>()?.spans(
        context,
        text,
      ) ??
      [TextSpan(text: text)];

  @override
  bool updateShouldNotify(StudyScript oldWidget) => spans != oldWidget.spans;
}

/// Text of a lesson, in the script of its language.
class StudyText extends StatelessWidget {
  const StudyText(this.text, {super.key, this.style, this.textAlign});

  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) => DefaultTextStyle.merge(
    // Set around the text, so that readings above a word get it too.
    style: style,
    child: Builder(
      builder: (context) => Text.rich(
        TextSpan(children: StudyScript.of(context, text)),
        textAlign: textAlign,
      ),
    ),
  );
}

final _script = RegExp(
  r'[\p{Script=Han}\p{Script=Hiragana}\p{Script=Katakana}ー々〜、。！？「」…]+',
  unicode: true,
);

/// Marks Chinese or Japanese parts with their [locale], so the right font
/// draws them and screen readers use the right voice.
List<InlineSpan> scriptSpans(String text, Locale locale) {
  final spans = <InlineSpan>[];
  text.splitMapJoin(
    _script,
    onMatch: (m) {
      spans.add(TextSpan(text: m[0], locale: locale));
      return '';
    },
    onNonMatch: (part) {
      if (part.isNotEmpty) spans.add(TextSpan(text: part));
      return '';
    },
  );
  return spans;
}
