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
  String get settingsCourses => 'コース';

  @override
  String get settingsLanguage => '表示言語';

  @override
  String get settingsPrivacy => 'プライバシー';

  @override
  String get settingsLogout => 'ログアウト';

  @override
  String get settingsSectionOther => 'その他';

  @override
  String get settingsPrivacyPolicy => 'プライバシーポリシー';

  @override
  String get settingsTermsOfService => '利用規約';

  @override
  String get profileTitle => 'プロフィール';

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
  String get profileVerified => '認証済み';

  @override
  String get profileEditProfile => 'プロフィールを編集';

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
  String get registerAgeConfirm => '16歳以上です';

  @override
  String registerAcceptTerms(String terms, String privacy) {
    return '$termsと$privacyに同意します';
  }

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

  @override
  String get navRewards => '実績';

  @override
  String get navCenterHome => 'ホーム';

  @override
  String get navMore => 'その他';

  @override
  String get navBackToOverview => '概要に戻る';

  @override
  String get navSwitchLanguage => '学習言語を切り替える';

  @override
  String get learningLanguageChinese => '中国語';

  @override
  String get buildingTitle => 'この部分は準備中です';

  @override
  String get rewardsBuilding => '最初のレッスンを学ぶと、XP、連続日数、クエストがここに表示されます。';

  @override
  String get welcomeTitle => '英語、日本語、中国語を、それぞれに合った方法で';

  @override
  String get welcomeStructureTitle => '三つの言語、三つの学び方';

  @override
  String get welcomeStructureBody => '英語は四技能をバランスよく、日本語は文字から、中国語は声調から始めます。';

  @override
  String get welcomeShortTitle => '短く学び、ちょうどよく復習';

  @override
  String get welcomeShortBody => '1日5分、10分、20分から選べます。';

  @override
  String get welcomeVietnameseTitle => 'ベトナム語で解説';

  @override
  String get welcomeVietnameseBody => '漢字には覚えやすいように漢越音が付きます。';

  @override
  String get welcomeStart => 'はじめる';

  @override
  String get welcomeHaveAccount => 'アカウントを持っています';

  @override
  String get chooseLanguageTitle => 'どの言語を学びますか？';

  @override
  String get chooseLanguageLater => '他の言語は後から追加できます。';

  @override
  String get chooseLanguageSkip => 'あとで';

  @override
  String get chooseLanguageContinue => '続ける';

  @override
  String get studyingTag => '学習中';

  @override
  String get pitchEnglish => 'A1から、四技能をバランスよく';

  @override
  String get pitchJapanese => '文字から、JLPTを目指して';

  @override
  String get pitchChinese => '声調から、HSKを目指して';

  @override
  String goalTitle(String language) {
    return '目標：$language';
  }

  @override
  String get goalReason => '学ぶ理由は？';

  @override
  String get reasonTravel => '旅行';

  @override
  String get reasonWork => '仕事';

  @override
  String get reasonExam => '試験';

  @override
  String get reasonHobby => '趣味';

  @override
  String get goalMinutes => '1日にどのくらい学びますか？';

  @override
  String goalMinutesOption(int minutes) {
    return '$minutes分';
  }

  @override
  String get goalStart => 'もう知っていますか？';

  @override
  String get goalStartNew => '初めてなので、ひらがなから';

  @override
  String get goalStartKana => 'かなはもう知っています';

  @override
  String goalLevelNote(String level) {
    return 'レベル$levelから始めます。上のレベルはレッスンが整うと開きます。';
  }

  @override
  String get goalSave => '目標を保存';

  @override
  String get goalEnter => '学習を始める';

  @override
  String get goalChange => '目標を変更';

  @override
  String overviewGreeting(String name, int minutes) {
    return '$nameさん、こんにちは！今日は$minutes分学びましょう。';
  }

  @override
  String overviewGoalTotal(int count) {
    return '学習中の$count言語の合計目標です。';
  }

  @override
  String get overviewEmptyTitle => 'どの言語から始めますか？';

  @override
  String get overviewEmptyBody => '言語ごとに学習の流れが違います。';

  @override
  String get overviewChooseLanguage => '言語を選ぶ';

  @override
  String get addLanguage => '言語を追加';

  @override
  String enrollmentSummary(String level, int minutes) {
    return 'レベル$level、1日$minutes分';
  }

  @override
  String get enrollmentHidden => '非表示中、目標は残っています';

  @override
  String centerHeadline(String language, String level) {
    return '$language、レベル$level';
  }

  @override
  String get levelHere => 'ここから';

  @override
  String get levelKnown => '習得済み';

  @override
  String get levelAfterKana => 'かなの後';

  @override
  String get levelSoon => '近日公開';

  @override
  String get sectionRoadmap => '学習の流れ';

  @override
  String get sectionSkills => '技能';

  @override
  String get sectionGrammar => '文法';

  @override
  String get sectionVocabulary => '語彙';

  @override
  String get skillListening => '聞く';

  @override
  String get skillSpeaking => '話す';

  @override
  String get skillReading => '読む';

  @override
  String get skillWriting => '書く';

  @override
  String get enSkillsTitle => '四技能';

  @override
  String get enListeningAbout => '場面ごとの短い会話';

  @override
  String get enSpeakingAbout => 'お手本を聞いて話す';

  @override
  String get enReadingAbout => '習った単語の短い文章';

  @override
  String get enWritingAbout => '並べ替えて文を作る';

  @override
  String get enLevels => 'CEFRレベル';

  @override
  String get enRoadmapAbout => 'A1は章に分かれ、挨拶や買い物など実際の場面を扱います。';

  @override
  String get enSkillsAbout => '四技能を個別に練習し、遅れている技能を確認できます。';

  @override
  String get enGrammarAbout => '学習の流れと別に、文法を一つずつ学べます。';

  @override
  String get enVocabularyAbout => 'レベルやレッスンごとの単語。発音、例文、復習付き。';

  @override
  String get jaScriptGroup => '文字';

  @override
  String get jaScriptHouse => '文字の家';

  @override
  String get jaHiraganaAbout => '基本の46文字、最初に学びます';

  @override
  String get jaKatakanaAbout => '46文字、外来語に使います';

  @override
  String get jaKanjiAbout => '意味、音読み、訓読み、書く練習';

  @override
  String get jaLevels => 'JLPTへの道';

  @override
  String get jaRoadmapAbout => 'かなから始め、目標ごとにN5へ進みます。';

  @override
  String get jaGrammarAbout => 'N5の文型を、作り方とふりがな付きの例文で。';

  @override
  String get jaVocabularyAbout => 'レッスンごとのN5単語。読み方、例文、復習付き。';

  @override
  String get cjkSkillsAbout => '聞く、話す、読む、文を書く練習。';

  @override
  String get zhSoundGroup => '音と文字';

  @override
  String get zhSoundAbout => 'ピンイン、四声、漢字への入り口。';

  @override
  String get zhTonesTitle => '声調を聞き分ける';

  @override
  String get zhTonesIntro => '同じ「ma」でも声調で意味が変わります。';

  @override
  String get zhTonesOpen => '四声を開く';

  @override
  String zhTone(int number) {
    return '第$number声';
  }

  @override
  String get zhTone1 => '高く平ら';

  @override
  String get zhTone2 => '上がる';

  @override
  String get zhTone3 => '低く、下がって上がる';

  @override
  String get zhTone4 => '下がる';

  @override
  String get zhLevels => 'HSKレベル';

  @override
  String get zhRoadmapAbout => 'HSK1は本文に沿って進みます。各課は、聞く、新出単語、文型、漢字、言い直しの5段階。';

  @override
  String get zhPinyin => 'ピンイン';

  @override
  String get zhPinyinAbout => '声母、韻母、音節の表。実在する声調をすべて聞けます。';

  @override
  String get zhTones => '四声';

  @override
  String get zhTonesAbout => '四声を聞き分ける練習。間違えやすい組を優先します。';

  @override
  String get zhHanzi => '漢字';

  @override
  String get zhHanziAbout => '最初の10字を正しい筆順で書く練習。';

  @override
  String get zhVocabularyAbout => '課ごとのHSK1単語。ピンイン、例文、復習付き。';

  @override
  String get zhGrammarAbout => 'HSK1の文型を、ベトナム語と比べながら。';

  @override
  String get settingsAccount => 'アカウント';

  @override
  String get settingsSecurity => 'パスワードと端末';

  @override
  String get settingsTimezone => 'タイムゾーン';

  @override
  String settingsTimezoneNote(String timezone) {
    return '$timezone、学習日の計算に使います';
  }

  @override
  String settingsTimezoneUse(String timezone) {
    return '$timezoneに変更';
  }

  @override
  String get settingsDisplay => '表示';

  @override
  String get settingsTheme => 'テーマ';

  @override
  String get themeSystem => '端末に合わせる';

  @override
  String get themeLight => 'ライト';

  @override
  String get themeDark => 'ダーク';

  @override
  String get settingsTextSize => '文字サイズ';

  @override
  String get textMedium => '標準';

  @override
  String get textLarge => '大';

  @override
  String get textXlarge => '特大';

  @override
  String get settingsReduceMotion => '動きを減らす';

  @override
  String get settingsMyLanguages => '学習中の言語';

  @override
  String get languageHide => '非表示';

  @override
  String get languageShow => '再表示';

  @override
  String languageHideTitle(String language) {
    return '$languageを非表示にしますか？';
  }

  @override
  String languageHideBody(String language) {
    return '$languageは概要に表示されなくなります。進捗と目標は残ります。';
  }

  @override
  String get languageHideCancel => '残す';

  @override
  String get passwordCurrent => '現在のパスワード';

  @override
  String get passwordNew => '新しいパスワード（8文字以上）';

  @override
  String get passwordShow => 'パスワードを表示';

  @override
  String get passwordHide => 'パスワードを隠す';

  @override
  String get passwordChanged => 'パスワードを変更しました。他の端末はログアウトされました。';

  @override
  String get devicesTitle => 'ログイン中の端末';

  @override
  String get deviceWeb => 'ウェブブラウザ';

  @override
  String get deviceIos => 'iPhone・iPadのアプリ';

  @override
  String get deviceAndroid => 'Androidのアプリ';

  @override
  String get deviceCurrent => 'この端末';

  @override
  String deviceDates(String created, String seen) {
    return 'ログイン：$created\n最終利用：$seen';
  }

  @override
  String get passwordSave => 'パスワードを変更';

  @override
  String get loading => '読み込み中';

  @override
  String writingStrokeCount(int count) {
    return '$count画';
  }

  @override
  String get writingNotChecked => 'この文字はまだ採点できません。お手本をなぞってください。';

  @override
  String get legalPending => '本文は準備中です。LangLoopの公開前にここに掲載します。';

  @override
  String get fieldEmail => 'メールアドレス';

  @override
  String get fieldEmailHint => 'name@email.com';

  @override
  String get fieldEmailInvalid => 'メールアドレスを確認してください（例：name@email.com）';

  @override
  String get fieldPassword => 'パスワード';

  @override
  String get fieldPasswordHint => 'パスワードを入力';

  @override
  String get fieldPasswordRule => '8文字以上';

  @override
  String get fieldPasswordConfirm => 'パスワードの確認';

  @override
  String get fieldPasswordConfirmHint => 'もう一度入力';

  @override
  String get fieldPasswordMismatch => 'パスワードが一致しません';

  @override
  String get fieldCode => '確認コード';

  @override
  String get authSignIn => 'ログイン';

  @override
  String get authSignUp => '登録';

  @override
  String get authCreateAccount => 'アカウントを作成';

  @override
  String get authNoAccount => 'アカウントをお持ちでないですか？';

  @override
  String get authHaveAccount => 'アカウントをお持ちですか？';

  @override
  String get authFailed => 'エラーが発生しました。もう一度お試しください。';

  @override
  String get forgotLink => 'パスワードをお忘れですか？';

  @override
  String get forgotTitle => 'パスワードの再設定';

  @override
  String get forgotRequestBody => 'メールアドレスを入力してください。本人確認のため6桁のコードを送信します。';

  @override
  String get forgotSend => 'コードを送信';

  @override
  String get forgotCodeTitle => 'コードを入力';

  @override
  String forgotCodeBody(String email) {
    return '$email のアカウントがある場合、6桁のコードが届きます。';
  }

  @override
  String get forgotConfirm => '確認';

  @override
  String get forgotResetTitle => '新しいパスワードを設定';

  @override
  String get forgotResetBody => 'アカウントの新しいパスワードを決めてください。';

  @override
  String get forgotNewPassword => '新しいパスワード';

  @override
  String get forgotDoneTitle => 'パスワードを変更しました！';

  @override
  String get forgotDoneBody => '新しいパスワードでログインしてください。';

  @override
  String get forgotBackToSignIn => 'ログインに戻る';

  @override
  String get goalName => 'お名前（任意）';

  @override
  String overviewGreetingNoName(int minutes) {
    return 'こんにちは！今日は$minutes分学びましょう。';
  }

  @override
  String get notFoundTitle => 'ページが見つかりません';

  @override
  String get notFoundBody => 'ページが移動したか、リンクが間違っています。';

  @override
  String get notFoundAction => 'ホームへ戻る';

  @override
  String get deviceSignOutTitle => 'この端末をログアウトしますか？';

  @override
  String deviceSignOutBody(String device) {
    return '$deviceで続けるには、もう一度ログインが必要です。';
  }

  @override
  String get centerLoading => 'レッスンを探しています…';

  @override
  String get centerLoadFailed => 'レッスンを読み込めませんでした';

  @override
  String get centerAllDone => '今あるレッスンはすべて完了です';

  @override
  String get centerAllDoneBody => '新しいレッスンはここに表示されます。それまではコースで復習しましょう。';

  @override
  String get centerNoLessons => '最初のレッスンを作成中です';

  @override
  String get centerNoLessonsBody => '先生の確認が終わると、ここに表示されます。';

  @override
  String get centerStart => '学習を始める';

  @override
  String get centerContinue => '続きを学ぶ';

  @override
  String get centerOpenRoadmap => 'コースを開く';

  @override
  String levelProgress(int percent) {
    return '$percent%完了';
  }

  @override
  String enNextDetail(String chapter, String kind, int minutes) {
    return '$chapter・$kind・約$minutes分';
  }

  @override
  String jaNextDetail(String stage, String kind, int minutes) {
    return 'ステージ「$stage」・$kind・約$minutes分';
  }

  @override
  String zhNextDetail(int number, String step, int minutes) {
    return 'ステップ$number/5：$step・約$minutes分';
  }

  @override
  String zhNextText(String title) {
    return '次の課：$title';
  }

  @override
  String zhNextStep(int number, String title) {
    return 'ステップ$number：$title';
  }

  @override
  String enChapter(int number) {
    return '第$number章';
  }

  @override
  String get enSkillSoon => 'この技能のレッスンは作成中です。';

  @override
  String get enIpaUs => '米';

  @override
  String get enIpaUk => '英';

  @override
  String jaStage(int number) {
    return 'ステージ$number';
  }

  @override
  String get jaFurigana => 'ふりがな';

  @override
  String get jaReading => '読み';

  @override
  String get jaOn => '音読み';

  @override
  String get jaKun => '訓読み';

  @override
  String get jaPitch => 'アクセント';

  @override
  String get jaPoliteness => '文体';

  @override
  String get jaPlain => '普通体';

  @override
  String get jaPolite => '丁寧';

  @override
  String get jaHonorific => '尊敬';

  @override
  String get jaHumble => '謙譲';

  @override
  String zhText(int number, int minutes) {
    return '第$number課・$minutes分';
  }

  @override
  String zhStep(int number) {
    return 'ステップ$number';
  }

  @override
  String get zhDialogue => '会話';

  @override
  String get zhMeaning => '意味';

  @override
  String get zhHanziWrite => '漢字（書く）';

  @override
  String get zhHanziRead => '漢字（読むだけ）';

  @override
  String get studyDraft => '下書き';

  @override
  String get studyDraftLesson => '下書き（先生の確認前）';

  @override
  String get studyLevelTest => 'レベルテスト';

  @override
  String get studyStateLocked => 'ロック中';

  @override
  String get studyStateOpen => '未学習';

  @override
  String get studyStateInProgress => '学習中';

  @override
  String get studyStateDone => '完了';

  @override
  String studyUnitNote(String kind, int minutes, String state) {
    return '$kind・$minutes分・$state';
  }

  @override
  String studyRequires(String titles) {
    return '先に完了：$titles';
  }

  @override
  String get studySoon => 'この部分のレッスンは作成中です。';

  @override
  String get studyEmptyTitle => 'レッスンを作成中です';

  @override
  String get studyEmptyBody => '先生の確認が終わると、ここに表示されます。';

  @override
  String get studyGoneTitle => 'レッスンが見つかりません';

  @override
  String get studyGoneBody => '変更または削除された可能性があります。';

  @override
  String get studyLockedTitle => 'このレッスンはロック中です';

  @override
  String get studyToRoadmap => 'コースに戻る';

  @override
  String get studyProgress => '進み具合';

  @override
  String studyMinutes(int minutes) {
    return '約$minutes分';
  }

  @override
  String studyWaiting(int count) {
    return '$count件の結果が送信待ちです。オンラインになると送信します。';
  }

  @override
  String get studyStart => '始める';

  @override
  String get studyContinue => '次へ';

  @override
  String get studyCheck => '答え合わせ';

  @override
  String get studyPractice => '練習';

  @override
  String get studyQuiz => 'テスト';

  @override
  String get studyQuizTitle => 'レッスンのまとめテスト';

  @override
  String studyQuizBody(int percent) {
    return 'ここではヒントが出ません。$percent%以上正解でレッスン完了です。';
  }

  @override
  String get studyQuizStart => 'テストを始める';

  @override
  String get studyResumed => '前回の続きから始めます。';

  @override
  String get studyLeave => 'レッスンを終了';

  @override
  String get studyLeaveTitle => 'レッスンを中断しますか？';

  @override
  String get studyLeaveBody => '今の場所は保存されています。次回はここから続けられます。';

  @override
  String get studyLeaveConfirm => '中断する';

  @override
  String get studyKeepGoing => '続ける';

  @override
  String get studyListen => '聞く';

  @override
  String get studyListenModel => 'お手本を聞く';

  @override
  String get studyNoRecording => '音声はまだありません。今は文章を読んでください。';

  @override
  String get studyNoModel => 'お手本の音声はまだありません。';

  @override
  String get studyFillHint => 'ここに入力';

  @override
  String get studyMatchLeft => 'まず左の列から選んでください。';

  @override
  String get studyMatchRight => '次に右の列から意味を選んでください。';

  @override
  String get studyYourSentence => 'あなたの文';

  @override
  String get studyShowHint => 'ヒントを見る';

  @override
  String studyHint(String hint) {
    return 'ヒント：$hint';
  }

  @override
  String get studyCorrect => '正解';

  @override
  String get studyIncorrect => '惜しい';

  @override
  String studyKey(String answer) {
    return '答え：$answer';
  }

  @override
  String studyYourAnswer(String answer) {
    return 'あなたの答え：$answer';
  }

  @override
  String get studySayAloud => '声に出して言って、自分で確認しましょう：';

  @override
  String get studyWriteFirst => 'まず紙に書いてから、お手本と比べましょう。';

  @override
  String get studyShowModel => 'お手本を見る';

  @override
  String get studyAgain => 'もっと練習';

  @override
  String get studySaidIt => '言えました';

  @override
  String get studyWroteIt => '書けました';

  @override
  String get studyPassed => 'レッスン完了！';

  @override
  String get studyAlmost => 'あと少しです';

  @override
  String studyAlmostBody(int percent) {
    return '完了には$percent%以上の正解が必要です。間違いを見直して、もう一度挑戦しましょう。';
  }

  @override
  String studyScore(int correct, int total) {
    return '$total問中$correct問正解';
  }

  @override
  String get studySaving => '結果を保存しています…';

  @override
  String get studySaved => '結果を保存しました。';

  @override
  String get studySavedHere => '結果はこの端末に保存されました。オンラインになると送信します。';

  @override
  String studyReview(int count) {
    return '間違えた$count問を見直す';
  }

  @override
  String get studyRetryQuiz => 'テストをやり直す';

  @override
  String studyNextLesson(String title) {
    return '次へ：$title';
  }

  @override
  String get studyPattern => '文型';

  @override
  String get studyWordClass => '品詞';

  @override
  String get studyHanViet => '漢越音';

  @override
  String get studyRadical => '部首';

  @override
  String get studyStrokes => '画数';

  @override
  String get studyMistakes => 'よくある間違い';

  @override
  String get studyWrong => '誤り';

  @override
  String get studyRight => '正しい';

  @override
  String get settingsStudy => '学習';

  @override
  String get settingsSoundEffects => '効果音';

  @override
  String get settingsSoundEffectsNote => '正解・不正解のときに鳴る音';

  @override
  String get settingsAutoplay => '音声の自動再生';

  @override
  String get settingsAutoplayNote => '新しい単語やリスニング問題を開くとすぐに再生します';

  @override
  String get reviewDueTitle => '今日の復習';

  @override
  String get reviewTitle => '復習';

  @override
  String get reviewNow => '復習する';

  @override
  String reviewWords(int count) {
    return '単語$count個';
  }

  @override
  String reviewPatterns(int count) {
    return '文型$count個';
  }

  @override
  String get reviewAllDone => '今日の復習は終わりです。';

  @override
  String reviewNext(String when) {
    return '次のカード：$when';
  }

  @override
  String get reviewIntro => 'レッスンを終えると、単語と文型が復習に加わります。';

  @override
  String get whenToday => '今日';

  @override
  String get whenTomorrow => '明日';

  @override
  String whenLater(String interval) {
    return '$interval後';
  }

  @override
  String intervalDays(int count) {
    return '$count日';
  }

  @override
  String intervalMonths(int count) {
    return '$countか月';
  }

  @override
  String intervalYears(int count) {
    return '$count年';
  }

  @override
  String get strengthNew => '復習に追加済み';

  @override
  String get strengthLow => '覚えはじめ';

  @override
  String get strengthFair => 'まあまあ';

  @override
  String get strengthGood => 'よく覚えている';

  @override
  String get strengthLong => 'しっかり定着';

  @override
  String libraryNote(String strength, String when) {
    return '$strength・復習：$when';
  }

  @override
  String get librarySearchWords => '単語を検索';

  @override
  String get librarySearchPatterns => '文型を検索';

  @override
  String get libraryClearSearch => '検索をクリア';

  @override
  String get libraryClear => '絞り込みを解除';

  @override
  String get libraryNoWords => '単語が見つかりません';

  @override
  String get libraryNoPatterns => '文型が見つかりません';

  @override
  String get enSearchHelp => 'ベトナム語か英語で入力できます。声調記号はなくても大丈夫です。';

  @override
  String get jaSearchHelp => 'ベトナム語、かな、ローマ字で入力できます。声調記号はなくても大丈夫です。';

  @override
  String get zhSearchHelp => 'ベトナム語、漢字、ピンインで入力できます。声調記号はなくても大丈夫です。';

  @override
  String get librarySave => '復習に追加';

  @override
  String libraryOpenLesson(String title) {
    return 'レッスンを開く：$title';
  }

  @override
  String libraryLessonLocked(String title) {
    return '「$title」で学びます。そこまで進むと開きます。';
  }

  @override
  String get libraryRelated => '関連する単語';

  @override
  String get enIpa => '発音記号';

  @override
  String get jaKanjiInWord => 'この単語の漢字';

  @override
  String get zhHanziInWord => 'この単語の漢字';

  @override
  String get practicePassed => 'この文型はもう大丈夫！';

  @override
  String get practiceAlmostBody => '使い方を見直して、もう一度練習しましょう。';

  @override
  String get practiceScheduled => 'この文型はすでに復習に入っています。';

  @override
  String get practiceAdding => '復習に追加しています…';

  @override
  String get practiceAdded => '復習に追加しました。';

  @override
  String get practiceNotAdded => '復習に追加できませんでした。文型のページで「復習に追加」を押してください。';

  @override
  String get practiceAgain => 'もう一度練習';

  @override
  String get practiceBack => '文型に戻る';

  @override
  String get practiceEmptyTitle => '練習問題はまだありません';

  @override
  String get practiceEmptyBody => 'この文型の練習問題は作成中です。';

  @override
  String get reviewRepeat => '忘れたカードをもう一度';

  @override
  String get reviewShowAnswer => '答えを見る';

  @override
  String get reviewHintUsed => 'ヒントを見たので、最高評価は「難しい」です。';

  @override
  String get ratingAgain => '忘れた';

  @override
  String get ratingHard => '難しい';

  @override
  String get ratingGood => '覚えた';

  @override
  String get ratingEasy => '簡単';

  @override
  String get reviewStillForgot => 'まだ忘れる';

  @override
  String get reviewGotIt => '覚えました';

  @override
  String get reviewSessionDone => '復習が1回終わりました！';

  @override
  String reviewRemembered(int count, int total) {
    return '$total枚中$count枚を覚えていました';
  }

  @override
  String get reviewMore => '続けて復習';

  @override
  String get reviewFinish => '完了';

  @override
  String get reviewAskMeaning => '意味は何ですか？';

  @override
  String get reviewAskReading => '読み方は？意味は？';

  @override
  String get enReviewAskPoint => '形と使い方は？';

  @override
  String get jaReviewAskPoint => '意味は？接続は？';

  @override
  String get jaReviewHint => 'ヒント：読みを表示';

  @override
  String get zhReviewAskPoint => 'いつ使う？語順は？';

  @override
  String get zhReviewAskSound => '意味は？声調は？';

  @override
  String get zhReviewHintPinyin => 'ヒント：ピンインを表示';

  @override
  String get zhReviewHintHanzi => 'ヒント：漢字を表示';

  @override
  String jaCountMissing(String count, String strokes) {
    return '$count、$strokes画目が足りません';
  }

  @override
  String jaCountExtra(String count, int extra) {
    return '$count、$extra画多いです';
  }

  @override
  String get jaOrder => '筆順';

  @override
  String jaOrderWrong(String strokes) {
    return '$strokes画目の順番が違います';
  }

  @override
  String get jaDirection => '方向';

  @override
  String jaDirectionWrong(String strokes) {
    return '$strokes画目の向きが逆です';
  }

  @override
  String get jaShape => '形';

  @override
  String get jaShapeRight => 'お手本どおり';

  @override
  String jaShapeWrong(String strokes) {
    return '$strokes画目が違います';
  }

  @override
  String jaShapeOther(String char) {
    return '$charに近いです';
  }

  @override
  String jaAdviceMissing(int stroke, int total) {
    return '$stroke画目を確認して、$total画すべて書きましょう。';
  }

  @override
  String jaAdviceExtra(int total) {
    return 'この字は$total画です。ペンを離す回数を減らしましょう。';
  }

  @override
  String get jaAdviceOrder => 'お手本の番号順に書きましょう。';

  @override
  String jaAdviceDirection(int stroke) {
    return '$stroke画目は番号のある側から書きます。';
  }

  @override
  String jaAdviceOther(String char) {
    return '$charと比べて違いを見ましょう。';
  }

  @override
  String jaAdviceShape(int stroke) {
    return 'お手本で$stroke画目の曲がり方と長さを見ましょう。';
  }

  @override
  String jaAdviceOffset(int stroke) {
    return '$stroke画目の位置が少しずれています。字は合格です。';
  }

  @override
  String get jaNotYet => 'もう一度書いてみましょう';

  @override
  String jaYours(String char) {
    return 'あなたが書いた$char';
  }

  @override
  String get jaYourCharacter => 'あなたの字';

  @override
  String jaModelOf(String char) {
    return '$charのお手本';
  }

  @override
  String get jaModel => 'お手本';

  @override
  String jaModelStroke(int stroke) {
    return 'お手本、$stroke画目';
  }

  @override
  String get jaOverlay => '重ねて見る';

  @override
  String jaGlyphLabel(String char, int count) {
    return '$char、$count画、筆順の番号つき';
  }

  @override
  String jaCanvasLabel(String name, int count) {
    return '$nameを書く場所、$count画書きました';
  }

  @override
  String get jaPlay => '再生';

  @override
  String get jaPause => '停止';

  @override
  String get jaStep => '一画ずつ';

  @override
  String get jaSlow => 'ゆっくり';

  @override
  String get jaNotLearned => 'まだ学んでいません。一度正しく書くと復習に入ります。';

  @override
  String jaReadState(String state) {
    return '読み：$state';
  }

  @override
  String jaWriteState(String state) {
    return '書き：$state';
  }

  @override
  String get jaStrokeSource => '筆順データ：KanjiVG © Ulrich Apel、CC BY-SA 3.0。';

  @override
  String get jaScriptReview => '文字の復習';

  @override
  String jaScriptDue(String counts) {
    return '今日：$counts';
  }

  @override
  String jaScriptNext(String when) {
    return '今は復習する文字がありません。次は$whenです。';
  }

  @override
  String get jaScriptNothing => '今は復習する文字がありません';

  @override
  String get jaScriptReviewIntro => '学んだ文字や正しく書いた文字が復習に入ります。';

  @override
  String get jaKnowKana => 'かなはもう知っているので、短いテストを受ける';

  @override
  String get jaChart => '文字表';

  @override
  String get jaList => '一覧';

  @override
  String jaLearnedBasic(int count, int total) {
    return '基本の文字 $count/$total';
  }

  @override
  String get jaGroupBasic => '基本の46字';

  @override
  String get jaGroupVoiced => '濁音・半濁音';

  @override
  String get jaGroupCombo => '拗音';

  @override
  String get jaGroupLoanword => '外来語の音';

  @override
  String get jaPairs => 'ひらがなも表示';

  @override
  String get jaLoanwordNote => '外来語だけに使う音です。「ー」は前の母音を伸ばします。';

  @override
  String get jaComboNote => 'イ段の字に小さい「ゃ・ゅ・ょ」をつけて、一拍で読みます。';

  @override
  String jaStartHere(String row) {
    return 'ここから始めましょう：$row';
  }

  @override
  String jaPracticeRow(String row) {
    return '$row行を書く';
  }

  @override
  String get jaDetail => '詳しく';

  @override
  String jaBackToChart(String script) {
    return '$script表';
  }

  @override
  String get jaBackToKanji => '漢字一覧';

  @override
  String get jaMnemonic => '覚え方';

  @override
  String get jaMadeOf => '二つの字の組み合わせ。後ろの字は小さく書きます';

  @override
  String get jaRivals => '間違えやすい字';

  @override
  String get jaPracticeRivals => '続けて書いて練習';

  @override
  String get jaExampleWords => '例の言葉';

  @override
  String get jaLoanwords => '外来語';

  @override
  String jaSameSound(String script) {
    return '同じ音の$script';
  }

  @override
  String get jaNoteWo => '「お」と同じ音です。助詞として使い、wo と入力します。';

  @override
  String get jaNoteHa => '助詞のときは「わ」と読みます。';

  @override
  String get jaNoteHe => '助詞のときは「え」と読みます。';

  @override
  String get jaNoteDi => '「じ」と同じ音ですが、あまり使いません。';

  @override
  String get jaNoteDu => '「ず」と同じ音ですが、あまり使いません。';

  @override
  String get jaKanjiLevelNote => '級はLangLoop独自の分類です。JLPTは公式の漢字リストを公開していません。';

  @override
  String get jaKanjiSearch => '漢字を探す';

  @override
  String get jaKanjiNone => '見つかりません。意味、漢越音、ローマ字、または漢字そのもので探せます。';

  @override
  String get jaByLesson => '課ごと';

  @override
  String get jaByRadical => '部首ごと';

  @override
  String jaRadicalGroup(String radical) {
    return '部首 $radical';
  }

  @override
  String get jaPracticeGroup => 'このグループを書く';

  @override
  String get jaNone => 'なし';

  @override
  String get jaLevel => '級';

  @override
  String jaWriteKana(String romaji) {
    return '$romaji を書きましょう';
  }

  @override
  String jaWriteScript(String script, String romaji) {
    return '$scriptで $romaji を書きましょう';
  }

  @override
  String jaWriteKanji(String hanViet, String meaning) {
    return '漢字を書きましょう：$hanViet（$meaning）';
  }

  @override
  String get jaStepWatch => '筆順';

  @override
  String get jaStepTrace => 'なぞる';

  @override
  String get jaStepWrite => '書く';

  @override
  String get jaWriteAgain => 'もう一度';

  @override
  String get jaOneMoreTry => 'もう一度だけ書く';

  @override
  String get jaNextCharacter => '次の字';

  @override
  String get jaTiring => '難しい字ですね。もう一度なぞるか、次の字に進んで別の日に戻りましょう。';

  @override
  String get jaTraceAgain => 'もう一度なぞる';

  @override
  String get jaTraced => 'なぞれました。次は薄い字なしで書いてみましょう。';

  @override
  String jaStrokeOf(int index, int total) {
    return '$index/$total画目';
  }

  @override
  String get jaUndo => '元に戻す';

  @override
  String get jaGhost => '薄い字';

  @override
  String get jaHintStroke => '次の画のヒント';

  @override
  String get jaGrid => 'グリッド';

  @override
  String get jaSkip => 'スキップ';

  @override
  String get jaCannotWrite => '今は書けません';

  @override
  String jaSlipOrder(int traced, int wanted) {
    return 'それは$traced画目です。先に$wanted画目をなぞりましょう。';
  }

  @override
  String jaSlipFar(int wanted) {
    return '$wanted画目の薄い線にもう少し近づけましょう。';
  }

  @override
  String get jaStrokesFailed => 'お手本を読み込めませんでした。下の字を見て書き、自分で比べてください。';

  @override
  String get jaStrokesMissing => 'この字のお手本はまだありません。下の字を見て書き、自分で比べてください。';

  @override
  String get jaReviewNoStrokes => 'お手本がないため採点できません。この字は復習に残ります。';

  @override
  String get jaPracticeDone => '書く練習が終わりました！';

  @override
  String jaWroteRight(int count, int total) {
    return '$total字中$count字正しく書けました';
  }

  @override
  String get jaScheduled => '正しく書けた字は、明日から読みと書きの復習に入ります。';

  @override
  String get jaRewriteTitle => 'もう一度書きたい字';

  @override
  String jaRewrite(int count) {
    return '$count字をもう一度書く';
  }

  @override
  String jaWriteLearned(int count) {
    return '学んだ$count字を書く';
  }

  @override
  String get jaAskKana => '何と読みますか。';

  @override
  String get jaAskKanji => '漢越音と意味はどれですか。';

  @override
  String get jaTestTitle => 'かなを知っていますか。';

  @override
  String jaTestIntro(int count) {
    return 'ひらがなとカタカナを半分ずつ、$count字読みます。18字以上正解で、かなの段階を飛ばせます。';
  }

  @override
  String get jaTestUnknown => 'この字は分かりません';

  @override
  String get jaTestPassed => 'かなはばっちりです！';

  @override
  String get jaTestPassedBody => 'かなの段階は完了です。基本の字は4週間かけて少しずつ復習に出ます。';

  @override
  String get jaTestFailed => 'もう少しかなを学びましょう';

  @override
  String get jaTestFailedBody => 'かなの段階を飛ばすには18字以上の正解が必要です。次は別の問題が出ます。';

  @override
  String get jaTestAgain => '別の問題でもう一度';

  @override
  String get jaOpenHiragana => 'ひらがな表を開く';
}
