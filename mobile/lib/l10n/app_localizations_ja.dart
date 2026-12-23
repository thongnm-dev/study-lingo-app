// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appTitle => 'LangLoop';

  @override
  String get navLessons => '概要';

  @override
  String get navStudy => '学習';

  @override
  String get navChat => 'チャット';

  @override
  String get navProfile => 'プロフィール';

  @override
  String get studyTitle => '学習';

  @override
  String get studyPickLanguagePrompt => '学びたい言語を選んでトピックを始めましょう。';

  @override
  String get studyChooseTopicHint => 'スキルを選ぶとトピック一覧が表示されます。';

  @override
  String get studyChangeLanguage => '言語を変更';

  @override
  String get studyTopicsEmpty => 'この言語のトピックはまだありません。';

  @override
  String get studyTopicsError => 'トピックを読み込めませんでした。';

  @override
  String get studyLessonsEmpty => 'このトピックにはまだレッスンがありません。';

  @override
  String get studyLessonsError => 'レッスンを読み込めませんでした。';

  @override
  String studyLessonCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count レッスン',
    );
    return '$_temp0';
  }

  @override
  String studyLessonQuestionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 問',
    );
    return '$_temp0';
  }

  @override
  String get chatTitle => 'チャット';

  @override
  String get chatComingSoonTitle => '近日公開';

  @override
  String get chatComingSoonSubtitle => '会話練習機能は今後のアップデートで提供予定です。';

  @override
  String get comingSoon => '近日公開';

  @override
  String get settingsTitle => '設定';

  @override
  String get settingsPersonal => 'アカウント';

  @override
  String get settingsNotifications => '通知';

  @override
  String get settingsCourses => 'コース';

  @override
  String get settingsLanguage => '表示言語';

  @override
  String get settingsPrivacy => 'プライバシー';

  @override
  String get settingsLogout => 'ログアウト';

  @override
  String get settingsSectionAppearanceLanguage => '外観と言語';

  @override
  String get settingsSectionOther => 'その他';

  @override
  String get settingsLanguageRow => '言語';

  @override
  String get settingsDarkMode => 'ダークモード';

  @override
  String get settingsDarkModeSubtitle => 'ダークテーマを使用する';

  @override
  String get settingsNotificationSettings => '通知設定';

  @override
  String get settingsNotificationSettingsSubtitle => '毎日の学習リマインダー';

  @override
  String get settingsEmailSummary => 'メール要約';

  @override
  String get settingsEmailSummarySubtitle => '週次の進捗メールを受け取る';

  @override
  String get settingsPrivacyPolicy => 'プライバシーポリシー';

  @override
  String get settingsTermsOfService => '利用規約';

  @override
  String get settingsRateApp => 'アプリを評価する';

  @override
  String get languageSettingsDescription =>
      'アプリの表示言語を選択してください。学習コンテンツには影響しません。';

  @override
  String get profileTitle => 'プロフィール';

  @override
  String profileSignedInWith(String provider) {
    return '$providerでログイン中';
  }

  @override
  String get vocabularyTitle => '単語';

  @override
  String get vocabularyAllLevels => 'すべて';

  @override
  String get vocabularyEmpty => 'この条件の単語はまだありません。';

  @override
  String get vocabularyError => 'エラーが発生しました';

  @override
  String vocabularyStudyingChip(String language) {
    return '学習中: $language';
  }

  @override
  String get learningLanguageEnglish => '英語';

  @override
  String get learningLanguageJapanese => '日本語';

  @override
  String get profileStreakLabel => '連続日数';

  @override
  String get profileTotalXpLabel => '合計XP';

  @override
  String get profileLessonsLabel => 'レッスン';

  @override
  String get profileVerified => '認証済み';

  @override
  String get profileSectionAccount => 'アカウント';

  @override
  String get profileSectionOther => 'その他';

  @override
  String get profileEditProfile => 'プロフィールを編集';

  @override
  String get profileEditProfileSubtitle => '個人情報を更新する';

  @override
  String get profileChangePassword => 'パスワードを変更';

  @override
  String get profileChangePasswordSubtitle => 'アカウントを安全に保つ';

  @override
  String get profileCoursesList => 'コース一覧';

  @override
  String get profileCoursesListSubtitle => '受講中のコースを管理する';

  @override
  String get profileHelpSupport => 'ヘルプ＆サポート';

  @override
  String get profilePrivacyPolicy => 'プライバシーポリシー';

  @override
  String get profileLogoutConfirm => 'ログアウトしてもよろしいですか？';

  @override
  String get dialogCancel => 'キャンセル';

  @override
  String get retry => '再試行';

  @override
  String get unsavedChangesTitle => '変更を破棄しますか？';

  @override
  String get unsavedChangesMessage => '保存していない変更があります。本当に画面を離れますか？';

  @override
  String get unsavedChangesKeepEditing => '編集を続ける';

  @override
  String get unsavedChangesLeave => '離れる';

  @override
  String get editProfileTitle => 'プロフィールを編集';

  @override
  String get editProfileNameLabel => '表示名';

  @override
  String get editProfileNameHint => '表示名を入力';

  @override
  String get editProfilePhotoLabel => 'アバター（URL）';

  @override
  String get editProfilePhotoHint => '画像URLを貼り付け';

  @override
  String get editProfileGenderLabel => '性別';

  @override
  String get editProfileGenderMale => '男性';

  @override
  String get editProfileGenderFemale => '女性';

  @override
  String get editProfileGenderOther => 'その他';

  @override
  String get editProfileSave => '変更を保存';

  @override
  String get editProfileSaved => 'プロフィールを保存しました';

  @override
  String get writingTitle => '書く練習';

  @override
  String writingProgress(int index, int total) {
    return '$index/$total文字目';
  }

  @override
  String get writingStrokeOrder => '書き順';

  @override
  String get writingClear => '消す';

  @override
  String get writingCheck => 'チェック';

  @override
  String get writingNext => '次へ';

  @override
  String get writingFinish => '完了';

  @override
  String get writingAccepted => 'よく書けました';

  @override
  String get writingTryAgain => 'もう少しです';

  @override
  String writingIssueMissing(String strokes) {
    return '$strokes画目が足りません';
  }

  @override
  String writingIssueExtra(String strokes) {
    return '$strokes画目が余分です';
  }

  @override
  String writingIssueOrder(String written, String expected) {
    return '$written番目に書いた線は$expected画目です';
  }

  @override
  String writingIssueReversed(String strokes) {
    return '$strokes画目の向きが逆です';
  }

  @override
  String writingIssueShape(String strokes) {
    return '$strokes画目の形が手本と違います';
  }

  @override
  String writingIssueLookalike(String char) {
    return '「$char」に見えます';
  }

  @override
  String writingIssueOffset(String strokes) {
    return '$strokes画目の位置が少しずれています';
  }

  @override
  String get contentComingSoon => 'まだ内容がありません';

  @override
  String get homeNotifications => 'お知らせ';

  @override
  String get homeNoNotifications => '新しいお知らせはありません。';

  @override
  String homeGreeting(String name) {
    return '$nameさん、今日は何を学びますか？';
  }

  @override
  String get homeGreetingGuest => 'こんにちは！今日は何を学びますか？';

  @override
  String get homePractise => '今すぐ練習';

  @override
  String get homeChooseLanguage => '言語を選ぶ';

  @override
  String get homePath => '学習コース';

  @override
  String homePathSubtitle(String language) {
    return '$languageの学習を続ける';
  }

  @override
  String get homeSkills => 'スキル';

  @override
  String homeSkillsFor(String language) {
    return 'スキル · $language';
  }

  @override
  String get homeChooseLanguageHint => '上の言語を選んで学習を始めましょう。';

  @override
  String get homeStart => '始める';

  @override
  String get skillGrammarHint => '文型とルール';

  @override
  String get skillVocabularyHint => '語彙を増やす';

  @override
  String get skillListeningSpeakingHint => '聞く・話す練習';

  @override
  String get skillReadingHint => '文章の読解';

  @override
  String get skillWritingHint => '書く練習と文字';

  @override
  String get registerAgeConfirm => '16歳以上です';

  @override
  String get registerAcceptTerms => '利用規約とプライバシーポリシーに同意します';

  @override
  String get verifyEmailTitle => 'メールアドレスの確認';

  @override
  String verifyEmailBody(String email) {
    return '$email に送信した6桁のコードを入力してください。';
  }

  @override
  String get verifyEmailResend => 'コードを再送信';

  @override
  String get verifyEmailChange => 'メールアドレスを変更';
}
