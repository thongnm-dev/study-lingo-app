import 'package:study_lingo/features/auth/domain/repositories/auth_repository.dart';
import 'package:study_lingo/features/learning/domain/entities/position.dart';
import 'package:study_lingo/features/learning/domain/entities/unit.dart';
import 'package:study_lingo/features/learning/domain/repositories/study_repository.dart';
import 'package:study_lingo/features/learning/domain/services/sound_player.dart';

import 'fake_script.dart';

/// A [StudyRepository] with one short lesson per language. Set [status] to make
/// every call fail; 0 is a lost network.
class FakeStudyRepository implements StudyRepository {
  int? status;
  final sent = <Outgoing>[];
  final positions = <Draft>[];

  /// Ids of finished lessons.
  final done = <String>{};

  final reviews = <Json>[];
  final script = FakeScript();

  /// Ids of words and grammar points in the review schedule.
  final saved = <String>{};

  @override
  Future<Json> fetch(String lang, String path) async {
    _check();
    if (path == '/roadmap') return _roadmap(lang);
    if (lang == 'ja') {
      final lesson = _roadmap(lang)['next'] as Json;
      if (script.fetch(path, lesson) case final found?) return found;
    }
    if (path == '/reviews/summary') {
      final due = _due(lang);
      return {
        'vocab': due.where((c) => c['kind'] == 'vocab').length,
        'grammar': due.where((c) => c['kind'] == 'grammar').length,
        'nextAt': null,
      };
    }
    if (path == '/reviews/due') {
      final due = _due(lang);
      return {
        'total': due.length,
        'nextAt': null,
        'cards': due.take(20).toList(),
      };
    }
    if (path.split('/') case [
      '',
      final kind,
      ...final id,
    ] when kind == 'vocabulary' || kind == 'grammar') {
      final items = _library(lang, kind);
      return id.isEmpty
          ? {'level': 'A1', 'items': items}
          : items.firstWhere((i) => i['id'] == id.single);
    }
    return switch (path.split('/').last) {
      'en-1' => _lesson('en-1', englishLesson),
      'en-2' => throw const AuthException('Bài này còn khóa.', status: 409),
      'ja-1' => _lesson('ja-1', japaneseLesson),
      'zh-text' => {..._text(), 'dialogue': _dialogue},
      'zh-1' => _lesson('zh-1', chineseLesson),
      _ => throw const AuthException('Không có.', status: 404),
    };
  }

  @override
  Future<void> savePosition(String lang, String unitId, Draft draft) async {
    _check();
    positions.add(draft);
  }

  @override
  Future<void> sendAttempt(String lang, Json attempt) async {
    _check();
    sent.add(Outgoing(lang, attempt));
    done.add(attempt['unitId'] as String);
  }

  @override
  Future<void> sendReviews(String lang, List<Json> reviews) async {
    _check();
    this.reviews.addAll(reviews);
  }

  @override
  Future<Json> post(String lang, String path, Json body) async {
    _check();
    return script.post(path, body);
  }

  @override
  Future<void> saveItem(String lang, String itemId) async {
    _check();
    saved.add(itemId);
  }

  List<Json> _library(String lang, String kind) {
    final next = _roadmap(lang)['next'];
    return [
      for (final item in _items[lang]![kind]!)
        {
          ...item,
          'lesson': next,
          'card': saved.contains(item['id'])
              ? {'dueAt': DateTime.now().toIso8601String(), 'strength': 0}
              : null,
        },
    ];
  }

  /// Everything saved and not reviewed yet.
  List<Json> _due(String lang) => [
    for (final (kind, path) in const [
      ('vocab', 'vocabulary'),
      ('grammar', 'grammar'),
    ])
      for (final item in _library(lang, path))
        if (item['card'] != null &&
            !reviews.any((r) => r['cardId'] == 'card-${item['id']}'))
          {
            'cardId': 'card-${item['id']}',
            'kind': kind,
            'days': [1, 2, 3, 45],
            kind: item,
          },
  ];

  void _check() {
    if (status case final status?) {
      throw AuthException(
        'Không kết nối được máy chủ.',
        status: status == 0 ? null : status,
      );
    }
  }

  Json _unit(String id, String title, {String? after, Json extra = const {}}) {
    final locked = after != null && !done.contains(after);
    return {
      'id': id,
      'titleVi': title,
      'introVi': 'Lời dẫn của $title.',
      'minutes': 5,
      'draft': true,
      'state': done.contains(id)
          ? 'completed'
          : locked
          ? 'locked'
          : 'open',
      'requires': [
        if (locked) {'id': after, 'titleVi': 'Bài trước'},
      ],
      ...extra,
    };
  }

  Json _group(String id, String title, int count) => {
    'id': id,
    'titleVi': title,
    'introVi': 'Về $title.',
    'draft': false,
    'progress': {'done': done.length, 'total': count},
  };

  Json _text() => {
    ..._group('zh-text', 'Bạn tên là gì?', 5),
    'minutes': 25,
    'steps': [
      for (final (i, name) in const [
        'Nghe hội thoại',
        'Từ mới',
        'Mẫu câu',
        'Hán tự',
        'Nói lại',
      ].indexed)
        _unit(
          'zh-${i + 1}',
          name,
          after: i == 0 ? null : 'zh-$i',
          extra: {'type': 'listen'},
        ),
    ],
  };

  Json _roadmap(String lang) {
    final progress = {'done': done.length, 'total': 2};
    switch (lang) {
      case 'en':
        final lessons = [
          _unit('en-1', 'Tôi là An', extra: {'type': 'grammar'}),
          _unit(
            'en-2',
            'Nghe lời chào',
            after: 'en-1',
            extra: {'type': 'listening'},
          ),
        ];
        return {
          'level': 'A1',
          'progress': progress,
          'next': {
            ...lessons[done.contains('en-1') ? 1 : 0],
            'chapterTitleVi': 'Chào hỏi',
          },
          'chapters': [
            {..._group('en-c', 'Chào hỏi', 2), 'lessons': lessons},
          ],
        };
      case 'ja':
        final lesson = _unit('ja-1', 'A là B', extra: {'track': 'grammar'});
        return {
          'level': 'N5',
          'progress': progress,
          'next': {...lesson, 'stageTitleVi': 'Chào hỏi'},
          'stages': [
            {..._group('ja-k', 'Kana', 0), 'kana': true, 'lessons': <Json>[]},
            {
              ..._group('ja-s', 'Chào hỏi', 1),
              'kana': false,
              'lessons': [lesson],
            },
          ],
        };
      default:
        final text = _text();
        return {
          'level': 'HSK 1',
          'progress': progress,
          'next': {
            ...(text['steps'] as List<Json>).first,
            'textUnitId': 'zh-text',
            'textUnitTitleVi': 'Bạn tên là gì?',
            'number': 1,
          },
          'units': [text],
        };
    }
  }

  Json _lesson(String id, Json content) => {
    ..._unit(id, content['titleVi'] as String),
    'position': null,
    'savedAt': null,
    'finishedAt': null,
    ...content,
  };
}

Json question(
  String id,
  String type,
  Json prompt,
  Json answer, {
  bool practice = false,
}) => {
  'id': id,
  'stage': practice ? 'practice' : 'quiz',
  'skill': 'grammar',
  'type': type,
  'prompt': {'promptVi': 'Câu $id', ...prompt},
  'answer': answer,
  'explainVi': 'Giải thích $id.',
};

final Json englishLesson = {
  'titleVi': 'Tôi là An',
  'passRatio': 0.8,
  'vocab': [
    {
      'id': 'v1',
      'headword': 'student',
      'pos': 'danh từ',
      'ipaUs': '/ˈstuːdnt/',
      'ipaUk': '/ˈstjuːdnt/',
      'vi': 'học sinh',
      'audio': 'word.mp3',
      'examples': [
        {'text': "I'm a student.", 'vi': 'Tôi là học sinh.', 'audio': ''},
      ],
    },
  ],
  'grammar': <Json>[],
  'questions': [
    question(
      'p1',
      'match',
      {
        'left': ['one', 'two'],
        'right': ['hai', 'một'],
        'hintVi': 'One là một.',
      },
      {
        'pairs': {'one': 'một', 'two': 'hai'},
      },
      practice: true,
    ),
    question(
      'p2',
      'speak',
      {
        'text': "I'm An.",
        'checkVi': ['Đọc rõ âm m.'],
      },
      {},
      practice: true,
    ),
    question(
      'q1',
      'fill',
      {'text': 'I ____ An.'},
      {
        'accept': ['am'],
      },
    ),
    question(
      'q2',
      'order',
      {
        'tokens': ['student', 'a', "I'm"],
      },
      {
        'order': ["I'm", 'a', 'student'],
      },
    ),
  ],
};

final Json japaneseLesson = {
  'titleVi': 'A là B',
  'passRatio': 0.8,
  'kana': <Json>[],
  'kanji': <Json>[],
  'vocab': [
    {
      'id': 'v1',
      'written': '先生',
      'kana': 'せんせい',
      'pos': 'danh từ',
      'pitchAccent': 3,
      'hanViet': 'tiên sinh',
      'vi': 'thầy, cô giáo',
      'audio': '',
      'examples': [
        {'text': '{先生|せんせい}です。', 'vi': 'Là giáo viên.', 'audio': ''},
      ],
    },
  ],
  'grammar': <Json>[],
  'questions': [
    question(
      'q1',
      'choice',
      {
        'text': '私____先生です。',
        'options': ['は', 'を'],
      },
      {'choice': 'は'},
    ),
  ],
};

const _dialogue = [
  {
    'speaker': '王明',
    'text': '你好！',
    'pinyin': 'Nǐ hǎo!',
    'vi': 'Xin chào!',
    'audio': '',
  },
  {
    'speaker': '小兰',
    'text': '你叫什么名字？',
    'pinyin': 'Nǐ jiào shénme míngzi?',
    'vi': 'Bạn tên là gì?',
    'audio': '',
  },
];

final Json chineseLesson = {
  'titleVi': 'Nghe hội thoại',
  'type': 'listen',
  'textUnitId': 'zh-text',
  'textUnitTitleVi': 'Bạn tên là gì?',
  'passRatio': 0,
  'dialogue': _dialogue,
  'vocab': <Json>[],
  'grammar': <Json>[],
  'hanzi': <Json>[],
  'questions': [
    question(
      'q1',
      'tone',
      {
        'audio': {'text': '叫', 'src': ''},
        'options': ['1', '2', '3', '4'],
      },
      {'choice': '4'},
      practice: true,
    ),
    question('q2', 'write_hanzi', {'hanzi': '叫'}, {}, practice: true),
  ],
};

/// Words and grammar points by language, without schedule and lesson.
final Map<String, Map<String, List<Json>>> _items = {
  'en': {
    'vocabulary': [
      {
        ...(englishLesson['vocab'] as List<Json>).single,
        'search': 'student | hoc sinh',
      },
      {
        'id': 'v2',
        'headword': 'teacher',
        'pos': 'danh từ',
        'ipaUs': '/ˈtiːtʃər/',
        'vi': 'giáo viên',
        'examples': <Json>[],
        'search': 'teacher | giao vien',
      },
    ],
    'grammar': [
      {
        'id': 'g1',
        'titleVi': 'Động từ be',
        'usageVi': 'Nói mình là ai.',
        'formula': ['I am'],
        'explanationVi': 'Đi với I.',
        'examples': <Json>[],
        'mistakes': <Json>[],
        'search': 'dong tu be',
        'questions': [
          question(
            'q1',
            'fill',
            {'text': 'I ____ An.'},
            {
              'accept': ['am'],
            },
          ),
        ],
      },
    ],
  },
  'ja': {
    'vocabulary': [
      {
        ...(japaneseLesson['vocab'] as List<Json>).single,
        'search': '先生 | せんせい | sensei | thay, co giao',
        'characters': [
          {
            'id': 'k1',
            'symbol': '先',
            'vi': 'trước',
            'hanViet': 'tiên',
            'radical': '儿',
            'strokeCount': 6,
          },
        ],
        'related': [
          {
            'id': 'v2',
            'written': '学生',
            'kana': 'がくせい',
            'pos': 'danh từ',
            'pitchAccent': 0,
            'vi': 'sinh viên',
          },
        ],
      },
    ],
    'grammar': <Json>[],
  },
  'zh': {
    'vocabulary': [
      {
        'id': 'v1',
        'simplified': '叫',
        'pinyin': 'jiào',
        'hanViet': 'khiếu',
        'pos': 'động từ',
        'vi': 'tên là',
        'audio': 'jiao.mp3',
        'examples': <Json>[],
        'search': '叫 | jiao | ten la',
      },
    ],
    'grammar': <Json>[],
  },
};

class FakeSoundPlayer implements SoundPlayer {
  final played = <String>[];

  @override
  Future<void> play(String src) async => played.add(src);

  @override
  Future<void> stop() async {}

  @override
  Future<void> answered({required bool correct}) async =>
      played.add(correct ? 'right' : 'wrong');
}
