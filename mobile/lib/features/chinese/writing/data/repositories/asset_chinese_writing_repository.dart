import 'package:flutter/services.dart';

import '../../../../../core/stroke/stroke_templates.dart';
import '../../domain/entities/chinese_character.dart';
import '../../domain/repositories/chinese_writing_repository.dart';

/// Ten characters for the handwriting trial, not reviewed course content.
class AssetChineseWritingRepository implements ChineseWritingRepository {
  const AssetChineseWritingRepository();

  @override
  Future<List<ChineseCharacter>> fetchCharacters() async => const [
    ChineseCharacter(glyph: '人', pinyin: 'rén', meaning: 'người'),
    ChineseCharacter(glyph: '你', pinyin: 'nǐ', meaning: 'bạn'),
    ChineseCharacter(glyph: '好', pinyin: 'hǎo', meaning: 'tốt'),
    ChineseCharacter(glyph: '我', pinyin: 'wǒ', meaning: 'tôi'),
    ChineseCharacter(glyph: '是', pinyin: 'shì', meaning: 'là'),
    ChineseCharacter(glyph: '叫', pinyin: 'jiào', meaning: 'gọi, tên là'),
    ChineseCharacter(glyph: '名', pinyin: 'míng', meaning: 'tên'),
    ChineseCharacter(glyph: '字', pinyin: 'zì', meaning: 'chữ'),
    ChineseCharacter(glyph: '学', pinyin: 'xué', meaning: 'học'),
    ChineseCharacter(glyph: '习', pinyin: 'xí', meaning: 'luyện tập'),
  ];

  @override
  Future<StrokeTemplates> fetchTemplates() async => parseStrokeTemplates(
    await rootBundle.loadString('assets/strokes/zh/trial.json'),
  );
}
