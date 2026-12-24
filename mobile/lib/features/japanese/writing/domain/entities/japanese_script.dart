/// The three Japanese scripts. [sample] stands for the script on cards.
enum JapaneseScript {
  hiragana(label: 'Hiragana', sample: 'あ'),
  katakana(label: 'Katakana', sample: 'ア'),
  kanji(label: 'Kanji', sample: '字');

  const JapaneseScript({required this.label, required this.sample});

  final String label;
  final String sample;
}
