import '../../l10n/app_localizations.dart';

/// Codes of the three learning languages, in display order.
const learningLanguages = ['en', 'ja', 'zh'];

extension LanguageNames on AppLocalizations {
  String languageName(String code) => switch (code) {
    'ja' => learningLanguageJapanese,
    'zh' => learningLanguageChinese,
    _ => learningLanguageEnglish,
  };

  String languagePitch(String code) => switch (code) {
    'ja' => pitchJapanese,
    'zh' => pitchChinese,
    _ => pitchEnglish,
  };
}
