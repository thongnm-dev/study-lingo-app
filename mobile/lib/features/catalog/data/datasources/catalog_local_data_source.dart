import '../../domain/entities/app_language.dart';
import '../../domain/entities/learning_language.dart';
import '../../domain/entities/learning_skill.dart';

/// Mock seed for the app's reference catalogs. The shape mirrors what a
/// backend catalog endpoint would return so swapping in a real one is a
/// one-line change in the service locator (replace [MockCatalogDataSource]
/// with a remote implementation). `iconKey` values match the `AppIcons`
/// fields the presentation layer currently hard-codes for each row, so
/// migrating callers to this catalog won't change how anything looks.
abstract class CatalogLocalDataSource {
  Future<List<AppLanguage>> getAppLanguages();
  Future<List<LearningLanguage>> getLearningLanguages();
  Future<List<LearningSkill>> getLearningSkills();
}

class MockCatalogDataSource implements CatalogLocalDataSource {
  const MockCatalogDataSource();

  @override
  Future<List<AppLanguage>> getAppLanguages() async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
    return _appLanguages;
  }

  @override
  Future<List<LearningLanguage>> getLearningLanguages() async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
    return _learningLanguages;
  }

  @override
  Future<List<LearningSkill>> getLearningSkills() async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
    return _learningSkills;
  }
}

// ────────────────────────────────────────────────────────────────────────────
// App (display/chrome) languages
// ────────────────────────────────────────────────────────────────────────────

const _appLanguages = <AppLanguage>[
  AppLanguage(code: 'vi', nativeLabel: 'Tiếng Việt', iconKey: 'language'),
  AppLanguage(code: 'en', nativeLabel: 'English', iconKey: 'language'),
  AppLanguage(code: 'ja', nativeLabel: '日本語', iconKey: 'language'),
];

// ────────────────────────────────────────────────────────────────────────────
// Learning languages
// ────────────────────────────────────────────────────────────────────────────

const _learningLanguages = <LearningLanguage>[
  LearningLanguage(
    code: 'en',
    labelEn: 'English',
    labelVi: 'Tiếng Anh',
    nativeName: 'English',
    iconKey: 'language',
  ),
  LearningLanguage(
    code: 'ja',
    labelEn: 'Japanese',
    labelVi: 'Tiếng Nhật',
    nativeName: '日本語',
    iconKey: 'vocabulary',
  ),
  LearningLanguage(
    code: 'ja',
    labelEn: 'Chinese',
    labelVi: 'Tiếng Trung',
    nativeName: '中国語',
    iconKey: 'vocabulary',
  ),
];

// ────────────────────────────────────────────────────────────────────────────
// Learning skills
// ────────────────────────────────────────────────────────────────────────────

const _learningSkills = <LearningSkill>[
  LearningSkill(code: 'grammar', label: 'Ngữ pháp', iconKey: 'grammar'),
  LearningSkill(code: 'vocabulary', label: 'Từ vựng', iconKey: 'vocabulary'),
  LearningSkill(
    code: 'listeningSpeaking',
    label: 'Nghe nói',
    iconKey: 'listening',
  ),
  LearningSkill(code: 'reading', label: 'Đọc', iconKey: 'reading'),
  LearningSkill(code: 'writing', label: 'Viết', iconKey: 'writing'),
];
