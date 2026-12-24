// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'LangLoop';

  @override
  String get navLessons => 'Overview';

  @override
  String get navProfile => 'Profile';

  @override
  String get studyTitle => 'Study';

  @override
  String get studyPickLanguagePrompt =>
      'Pick the language you want to study to start a topic.';

  @override
  String get studyChooseTopicHint => 'Choose a skill to see its topics.';

  @override
  String get studyChangeLanguage => 'Change language';

  @override
  String get studyTopicsEmpty => 'No topics for this language yet.';

  @override
  String get studyTopicsError => 'Couldn\'t load topics.';

  @override
  String get studyLessonsEmpty => 'No lessons in this topic yet.';

  @override
  String get studyLessonsError => 'Couldn\'t load lessons.';

  @override
  String studyLessonCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lessons',
      one: '1 lesson',
    );
    return '$_temp0';
  }

  @override
  String studyLessonQuestionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count questions',
      one: '1 question',
    );
    return '$_temp0';
  }

  @override
  String get chatTitle => 'Chat';

  @override
  String get chatComingSoonTitle => 'Coming soon';

  @override
  String get chatComingSoonSubtitle =>
      'Conversational practice is on the way in a future update.';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsPersonal => 'Personal';

  @override
  String get settingsCourses => 'Courses';

  @override
  String get settingsLanguage => 'Display language';

  @override
  String get settingsPrivacy => 'Privacy';

  @override
  String get settingsLogout => 'Sign out';

  @override
  String get settingsSectionOther => 'Other';

  @override
  String get settingsPrivacyPolicy => 'Privacy policy';

  @override
  String get settingsTermsOfService => 'Terms of service';

  @override
  String get profileTitle => 'Profile';

  @override
  String get vocabularyTitle => 'Vocabulary';

  @override
  String get vocabularyAllLevels => 'All';

  @override
  String get vocabularyEmpty => 'No words for this filter yet.';

  @override
  String get vocabularyError => 'Something went wrong';

  @override
  String vocabularyStudyingChip(String language) {
    return 'Studying: $language';
  }

  @override
  String get learningLanguageEnglish => 'English';

  @override
  String get learningLanguageJapanese => 'Japanese';

  @override
  String get profileVerified => 'Verified';

  @override
  String get profileEditProfile => 'Edit profile';

  @override
  String get profileLogoutConfirm => 'Are you sure you want to sign out?';

  @override
  String get dialogCancel => 'Cancel';

  @override
  String get retry => 'Retry';

  @override
  String get unsavedChangesTitle => 'Discard changes?';

  @override
  String get unsavedChangesMessage =>
      'You have unsaved changes. Are you sure you want to leave?';

  @override
  String get unsavedChangesKeepEditing => 'Keep editing';

  @override
  String get unsavedChangesLeave => 'Leave';

  @override
  String get editProfileTitle => 'Edit profile';

  @override
  String get editProfileNameLabel => 'Display name';

  @override
  String get editProfileSave => 'Save changes';

  @override
  String get editProfileSaved => 'Profile saved';

  @override
  String get writingTitle => 'Writing practice';

  @override
  String writingProgress(int index, int total) {
    return 'Character $index/$total';
  }

  @override
  String get writingClear => 'Clear';

  @override
  String get writingCheck => 'Check';

  @override
  String get writingNext => 'Next';

  @override
  String get writingFinish => 'Finish';

  @override
  String get writingAccepted => 'Well written';

  @override
  String get writingTryAgain => 'Needs a small fix';

  @override
  String writingIssueMissing(String strokes) {
    return 'Missing stroke $strokes';
  }

  @override
  String writingIssueExtra(String strokes) {
    return 'Stroke $strokes is extra';
  }

  @override
  String writingIssueOrder(String written, String expected) {
    return 'Your stroke $written should be stroke $expected';
  }

  @override
  String writingIssueReversed(String strokes) {
    return 'Stroke $strokes goes the wrong way';
  }

  @override
  String writingIssueShape(String strokes) {
    return 'Stroke $strokes does not match the model';
  }

  @override
  String writingIssueLookalike(String char) {
    return 'This looks more like $char';
  }

  @override
  String writingIssueOffset(String strokes) {
    return 'Stroke $strokes is slightly out of place';
  }

  @override
  String get contentComingSoon => 'No content here yet';

  @override
  String get registerAgeConfirm => 'I am at least 16 years old';

  @override
  String registerAcceptTerms(String terms, String privacy) {
    return 'I agree to the $terms and the $privacy';
  }

  @override
  String get verifyEmailTitle => 'Verify your email';

  @override
  String verifyEmailBody(String email) {
    return 'Enter the 6-digit code sent to $email.';
  }

  @override
  String get verifyEmailResend => 'Send a new code';

  @override
  String get verifyEmailChange => 'Change email';

  @override
  String get navRewards => 'Achievements';

  @override
  String get navCenterHome => 'Home';

  @override
  String get navMore => 'More';

  @override
  String get navBackToOverview => 'Back to overview';

  @override
  String get navSwitchLanguage => 'Switch language';

  @override
  String get learningLanguageChinese => 'Chinese';

  @override
  String get buildingTitle => 'This part is being built';

  @override
  String get rewardsBuilding =>
      'XP, streaks and quests will appear here once you study your first lesson.';

  @override
  String get welcomeTitle =>
      'Learn English, Japanese and Chinese, each in its own way';

  @override
  String get welcomeStructureTitle => 'Three languages, three ways to learn';

  @override
  String get welcomeStructureBody =>
      'English balances four skills, Japanese starts from its scripts, Chinese starts from its tones.';

  @override
  String get welcomeShortTitle => 'Short lessons, timely review';

  @override
  String get welcomeShortBody => 'Pick 5, 10 or 20 minutes a day.';

  @override
  String get welcomeVietnameseTitle => 'Explained in Vietnamese';

  @override
  String get welcomeVietnameseBody =>
      'Kanji and Hanzi come with Sino-Vietnamese readings to help you remember.';

  @override
  String get welcomeStart => 'Get started';

  @override
  String get welcomeHaveAccount => 'I already have an account';

  @override
  String get chooseLanguageTitle => 'Which language do you want to learn?';

  @override
  String get chooseLanguageLater => 'You can add another language later.';

  @override
  String get chooseLanguageSkip => 'Not now';

  @override
  String get chooseLanguageContinue => 'Continue';

  @override
  String get studyingTag => 'Learning';

  @override
  String get pitchEnglish => 'From A1, four balanced skills';

  @override
  String get pitchJapanese => 'From the scripts, towards JLPT';

  @override
  String get pitchChinese => 'From the tones, towards HSK';

  @override
  String goalTitle(String language) {
    return 'Goal: $language';
  }

  @override
  String get goalReason => 'Why are you learning?';

  @override
  String get reasonTravel => 'Travel';

  @override
  String get reasonWork => 'Work';

  @override
  String get reasonExam => 'Exam';

  @override
  String get reasonHobby => 'Hobby';

  @override
  String get goalMinutes => 'How long will you study each day?';

  @override
  String goalMinutesOption(int minutes) {
    return '$minutes minutes';
  }

  @override
  String get goalStart => 'Do you know any yet?';

  @override
  String get goalStartNew => 'I\'m new, start with Hiragana';

  @override
  String get goalStartKana => 'I already know Kana';

  @override
  String goalLevelNote(String level) {
    return 'You start at level $level. Higher levels open when their lessons are ready.';
  }

  @override
  String get goalSave => 'Save goal';

  @override
  String get goalEnter => 'Start learning';

  @override
  String get goalChange => 'Change goal';

  @override
  String overviewGreeting(String name, int minutes) {
    return 'Hi $name! Let\'s study $minutes minutes today.';
  }

  @override
  String overviewGoalTotal(int count) {
    return 'The total goal of the $count languages you study.';
  }

  @override
  String get overviewEmptyTitle => 'Which language do you want to start with?';

  @override
  String get overviewEmptyBody =>
      'Each language has its own path and way of learning.';

  @override
  String get overviewChooseLanguage => 'Choose a language';

  @override
  String get addLanguage => 'Add a language';

  @override
  String enrollmentSummary(String level, int minutes) {
    return 'Level $level, $minutes minutes a day';
  }

  @override
  String get enrollmentHidden => 'Hidden, your goal is kept';

  @override
  String centerHeadline(String language, String level) {
    return '$language, level $level';
  }

  @override
  String get levelHere => 'Start here';

  @override
  String get levelKnown => 'Known';

  @override
  String get levelAfterKana => 'After Kana';

  @override
  String get levelSoon => 'Coming soon';

  @override
  String get sectionRoadmap => 'Path';

  @override
  String get sectionSkills => 'Skills';

  @override
  String get sectionGrammar => 'Grammar';

  @override
  String get sectionVocabulary => 'Vocabulary';

  @override
  String get skillListening => 'Listening';

  @override
  String get skillSpeaking => 'Speaking';

  @override
  String get skillReading => 'Reading';

  @override
  String get skillWriting => 'Writing';

  @override
  String get enSkillsTitle => 'Four skills';

  @override
  String get enListeningAbout => 'Short dialogues by situation';

  @override
  String get enSpeakingAbout => 'Listen to a model and say it';

  @override
  String get enReadingAbout => 'Short texts with words you know';

  @override
  String get enWritingAbout => 'Order words and build sentences';

  @override
  String get enLevels => 'CEFR levels';

  @override
  String get enRoadmapAbout =>
      'The A1 path is split into chapters, each a real situation such as greetings or shopping.';

  @override
  String get enSkillsAbout =>
      'Practise listening, speaking, reading and writing separately and see which one lags behind.';

  @override
  String get enGrammarAbout =>
      'Look up and learn single grammar points outside the path.';

  @override
  String get enVocabularyAbout =>
      'Words by level and lesson, with pronunciation, examples and reviews.';

  @override
  String get jaScriptGroup => 'Scripts';

  @override
  String get jaScriptHouse => 'House of scripts';

  @override
  String get jaHiraganaAbout => '46 basic characters, learned first';

  @override
  String get jaKatakanaAbout => '46 characters, for loanwords';

  @override
  String get jaKanjiAbout => 'Meaning, On and Kun readings, writing';

  @override
  String get jaLevels => 'The way to JLPT';

  @override
  String get jaRoadmapAbout => 'Start with Kana, then reach N5 goal by goal.';

  @override
  String get jaGrammarAbout =>
      'N5 patterns one by one, with how to form them and examples with furigana.';

  @override
  String get jaVocabularyAbout =>
      'N5 words by lesson, with readings, examples and reviews.';

  @override
  String get cjkSkillsAbout =>
      'Practise listening, speaking, reading and writing sentences.';

  @override
  String get zhSoundGroup => 'Sounds and characters';

  @override
  String get zhSoundAbout => 'The way into Pinyin, the four tones and Hanzi.';

  @override
  String get zhTonesTitle => 'An ear for tones';

  @override
  String get zhTonesIntro => 'The same “ma” changes meaning with its tone.';

  @override
  String get zhTonesOpen => 'Open the four tones';

  @override
  String zhTone(int number) {
    return 'Tone $number';
  }

  @override
  String get zhTone1 => 'high and level';

  @override
  String get zhTone2 => 'rising';

  @override
  String get zhTone3 => 'low, falling then rising';

  @override
  String get zhTone4 => 'falling';

  @override
  String get zhLevels => 'HSK levels';

  @override
  String get zhRoadmapAbout =>
      'The HSK 1 path follows texts. Each lesson has 5 steps: listen, new words, patterns, Hanzi, retell.';

  @override
  String get zhPinyin => 'Pinyin';

  @override
  String get zhPinyinAbout =>
      'Initials, finals and syllables, with every tone that really exists.';

  @override
  String get zhTones => '4 tones';

  @override
  String get zhTonesAbout =>
      'Train your ear on the four tones, starting with the pairs you mix up.';

  @override
  String get zhHanzi => 'Hanzi';

  @override
  String get zhHanziAbout =>
      'Practise writing the first 10 characters in stroke order.';

  @override
  String get zhVocabularyAbout =>
      'HSK 1 words by lesson, with pinyin, examples and reviews.';

  @override
  String get zhGrammarAbout =>
      'HSK 1 patterns one by one, compared with Vietnamese.';

  @override
  String get settingsAccount => 'Account';

  @override
  String get settingsSecurity => 'Password and devices';

  @override
  String get settingsTimezone => 'Time zone';

  @override
  String settingsTimezoneNote(String timezone) {
    return '$timezone, used to count study days';
  }

  @override
  String settingsTimezoneUse(String timezone) {
    return 'Change to $timezone';
  }

  @override
  String get settingsDisplay => 'Display';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get themeSystem => 'Same as device';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get settingsTextSize => 'Text size';

  @override
  String get textMedium => 'Medium';

  @override
  String get textLarge => 'Large';

  @override
  String get textXlarge => 'Extra large';

  @override
  String get settingsReduceMotion => 'Reduce motion';

  @override
  String get settingsMyLanguages => 'My languages';

  @override
  String get languageHide => 'Hide';

  @override
  String get languageShow => 'Show again';

  @override
  String languageHideTitle(String language) {
    return 'Hide $language?';
  }

  @override
  String languageHideBody(String language) {
    return '$language will not show on the overview. Your progress and goal are kept.';
  }

  @override
  String get languageHideCancel => 'Keep';

  @override
  String get passwordCurrent => 'Current password';

  @override
  String get passwordNew => 'New password (at least 8 characters)';

  @override
  String get passwordShow => 'Show password';

  @override
  String get passwordHide => 'Hide password';

  @override
  String get passwordChanged =>
      'Password changed. Your other devices were signed out.';

  @override
  String get devicesTitle => 'Signed-in devices';

  @override
  String get deviceWeb => 'Web browser';

  @override
  String get deviceIos => 'App on iPhone or iPad';

  @override
  String get deviceAndroid => 'App on Android';

  @override
  String get deviceCurrent => 'This device';

  @override
  String deviceDates(String created, String seen) {
    return 'Signed in $created\nLast used $seen';
  }

  @override
  String get passwordSave => 'Change password';

  @override
  String get loading => 'Loading';

  @override
  String writingStrokeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count strokes',
      one: '1 stroke',
    );
    return '$_temp0';
  }

  @override
  String get writingNotChecked =>
      'This character can\'t be checked yet, so just trace the model.';

  @override
  String get legalPending =>
      'This text is being written and will appear here before LangLoop opens to users.';

  @override
  String get fieldEmail => 'Email';

  @override
  String get fieldEmailHint => 'name@email.com';

  @override
  String get fieldEmailInvalid =>
      'Check the address, for example name@email.com';

  @override
  String get fieldPassword => 'Password';

  @override
  String get fieldPasswordHint => 'Enter your password';

  @override
  String get fieldPasswordRule => 'At least 8 characters';

  @override
  String get fieldPasswordConfirm => 'Confirm password';

  @override
  String get fieldPasswordConfirmHint => 'Enter the password again';

  @override
  String get fieldPasswordMismatch => 'The passwords don\'t match';

  @override
  String get fieldCode => 'Verification code';

  @override
  String get authSignIn => 'Sign in';

  @override
  String get authSignUp => 'Sign up';

  @override
  String get authCreateAccount => 'Create account';

  @override
  String get authNoAccount => 'No account yet?';

  @override
  String get authHaveAccount => 'Already have an account?';

  @override
  String get authFailed => 'Something went wrong, please try again.';

  @override
  String get forgotLink => 'Forgot your password?';

  @override
  String get forgotTitle => 'Recover password';

  @override
  String get forgotRequestBody =>
      'Enter your email. We\'ll send a 6-digit code to check it\'s you.';

  @override
  String get forgotSend => 'Send code';

  @override
  String get forgotCodeTitle => 'Enter the code';

  @override
  String forgotCodeBody(String email) {
    return 'If $email has an account, you\'ll get an email with a 6-digit code.';
  }

  @override
  String get forgotConfirm => 'Confirm';

  @override
  String get forgotResetTitle => 'Set a new password';

  @override
  String get forgotResetBody => 'Choose a new password for your account.';

  @override
  String get forgotNewPassword => 'New password';

  @override
  String get forgotDoneTitle => 'Password changed!';

  @override
  String get forgotDoneBody =>
      'Your password was updated. Sign in with the new one.';

  @override
  String get forgotBackToSignIn => 'Back to sign in';

  @override
  String get goalName => 'What should we call you? (optional)';

  @override
  String overviewGreetingNoName(int minutes) {
    return 'Hi there! Let\'s study $minutes minutes today.';
  }

  @override
  String get notFoundTitle => 'Page not found';

  @override
  String get notFoundBody => 'The page may have moved or the link is wrong.';

  @override
  String get notFoundAction => 'Go to the overview';

  @override
  String get deviceSignOutTitle => 'Sign out this device?';

  @override
  String deviceSignOutBody(String device) {
    return '$device will have to sign in again to keep learning.';
  }

  @override
  String get centerLoading => 'Finding your lesson…';

  @override
  String get centerLoadFailed => 'Couldn\'t load your lesson';

  @override
  String get centerAllDone => 'You\'ve finished every lesson so far';

  @override
  String get centerAllDoneBody =>
      'New lessons will appear here. Until then, open the path to review.';

  @override
  String get centerNoLessons => 'The first lesson is being written';

  @override
  String get centerNoLessonsBody =>
      'It will appear here once a teacher has reviewed it.';

  @override
  String get centerStart => 'Start learning';

  @override
  String get centerContinue => 'Continue';

  @override
  String get centerOpenRoadmap => 'Open the path';

  @override
  String levelProgress(int percent) {
    return '$percent% done';
  }

  @override
  String enNextDetail(String chapter, String kind, int minutes) {
    return '$chapter. $kind, about $minutes min.';
  }

  @override
  String jaNextDetail(String stage, String kind, int minutes) {
    return 'Stage $stage. $kind, about $minutes min.';
  }

  @override
  String zhNextDetail(int number, String step, int minutes) {
    return 'Step $number/5: $step, about $minutes min.';
  }

  @override
  String zhNextText(String title) {
    return 'Next: $title';
  }

  @override
  String zhNextStep(int number, String title) {
    return 'Step $number: $title';
  }

  @override
  String enChapter(int number) {
    return 'Chapter $number';
  }

  @override
  String get enSkillSoon => 'Lessons for this skill are being written.';

  @override
  String get enIpaUs => 'US';

  @override
  String get enIpaUk => 'UK';

  @override
  String jaStage(int number) {
    return 'Stage $number';
  }

  @override
  String get jaFurigana => 'Furigana';

  @override
  String get jaReading => 'Reading';

  @override
  String get jaOn => 'On reading';

  @override
  String get jaKun => 'Kun reading';

  @override
  String get jaPitch => 'Pitch accent';

  @override
  String get jaPoliteness => 'Tone';

  @override
  String get jaPlain => 'Casual';

  @override
  String get jaPolite => 'Polite';

  @override
  String get jaHonorific => 'Honorific';

  @override
  String get jaHumble => 'Humble';

  @override
  String zhText(int number, int minutes) {
    return 'Text $number, $minutes min';
  }

  @override
  String zhStep(int number) {
    return 'Step $number';
  }

  @override
  String get zhDialogue => 'Dialogue';

  @override
  String get zhMeaning => 'Meaning';

  @override
  String get zhHanziWrite => 'Character to write';

  @override
  String get zhHanziRead => 'Character to read';

  @override
  String get studyDraft => 'Draft';

  @override
  String get studyDraftLesson => 'Draft, not reviewed by a teacher';

  @override
  String get studyLevelTest => 'Level test';

  @override
  String get studyStateLocked => 'Locked';

  @override
  String get studyStateOpen => 'Not started';

  @override
  String get studyStateInProgress => 'In progress';

  @override
  String get studyStateDone => 'Done';

  @override
  String studyUnitNote(String kind, int minutes, String state) {
    return '$kind, $minutes min. $state';
  }

  @override
  String studyRequires(String titles) {
    return 'Finish first: $titles';
  }

  @override
  String get studySoon => 'Lessons for this part are being written.';

  @override
  String get studyEmptyTitle => 'Lessons are being written';

  @override
  String get studyEmptyBody =>
      'They will appear here once a teacher has reviewed them.';

  @override
  String get studyGoneTitle => 'Lesson not found';

  @override
  String get studyGoneBody => 'It may have been changed or removed.';

  @override
  String get studyLockedTitle => 'This lesson is locked';

  @override
  String get studyToRoadmap => 'Back to the path';

  @override
  String get studyProgress => 'Progress';

  @override
  String studyMinutes(int minutes) {
    return 'About $minutes min';
  }

  @override
  String studyWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count results are waiting',
      one: '1 result is waiting',
    );
    return '$_temp0 to be sent. LangLoop will send when you\'re online.';
  }

  @override
  String get studyStart => 'Start';

  @override
  String get studyContinue => 'Continue';

  @override
  String get studyCheck => 'Check';

  @override
  String get studyPractice => 'Practice';

  @override
  String get studyQuiz => 'Test';

  @override
  String get studyQuizTitle => 'End-of-lesson test';

  @override
  String studyQuizBody(int percent) {
    return 'No hints in this part. Get $percent% right to finish the lesson.';
  }

  @override
  String get studyQuizStart => 'Take the test';

  @override
  String get studyResumed => 'Continuing from where you stopped.';

  @override
  String get studyLeave => 'Leave the lesson';

  @override
  String get studyLeaveTitle => 'Leave the lesson?';

  @override
  String get studyLeaveBody =>
      'Your place is saved. You\'ll continue from here next time.';

  @override
  String get studyLeaveConfirm => 'Leave';

  @override
  String get studyKeepGoing => 'Keep going';

  @override
  String get studyListen => 'Listen';

  @override
  String get studyListenModel => 'Listen to the model';

  @override
  String get studyNoRecording => 'No recording yet, so read the text for now.';

  @override
  String get studyNoModel => 'No model recording yet.';

  @override
  String get studyFillHint => 'Type here';

  @override
  String get studyMatchLeft => 'First pick one on the left.';

  @override
  String get studyMatchRight => 'Now pick its meaning on the right.';

  @override
  String get studyYourSentence => 'Your sentence';

  @override
  String get studyShowHint => 'Show hint';

  @override
  String studyHint(String hint) {
    return 'Hint: $hint';
  }

  @override
  String get studyCorrect => 'Correct';

  @override
  String get studyIncorrect => 'Not quite';

  @override
  String studyKey(String answer) {
    return 'Answer: $answer';
  }

  @override
  String studyYourAnswer(String answer) {
    return 'You answered: $answer';
  }

  @override
  String get studySayAloud => 'Say it aloud, then check yourself:';

  @override
  String get studyWriteFirst =>
      'Write it on paper first, then open the model to compare.';

  @override
  String get studyShowModel => 'Show the model';

  @override
  String get studyAgain => 'Needs practice';

  @override
  String get studySaidIt => 'I can say it';

  @override
  String get studyWroteIt => 'I wrote it right';

  @override
  String get studyPassed => 'Lesson complete!';

  @override
  String get studyAlmost => 'Almost there';

  @override
  String studyAlmostBody(int percent) {
    return 'You need $percent% to finish. Review your mistakes, then try again.';
  }

  @override
  String studyScore(int correct, int total) {
    return '$correct/$total correct';
  }

  @override
  String get studySaving => 'Saving your result…';

  @override
  String get studySaved => 'Result saved.';

  @override
  String get studySavedHere =>
      'Your result is saved on this device and will be sent when you\'re online.';

  @override
  String studyReview(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Review $count mistakes',
      one: 'Review 1 mistake',
    );
    return '$_temp0';
  }

  @override
  String get studyRetryQuiz => 'Retake the test';

  @override
  String studyNextLesson(String title) {
    return 'Next: $title';
  }

  @override
  String get studyPattern => 'Sentence pattern';

  @override
  String get studyWordClass => 'Word class';

  @override
  String get studyHanViet => 'Sino-Vietnamese';

  @override
  String get studyRadical => 'Radical';

  @override
  String get studyStrokes => 'Strokes';

  @override
  String get studyMistakes => 'Common mistakes';

  @override
  String get studyWrong => 'Wrong';

  @override
  String get studyRight => 'Right';

  @override
  String get settingsStudy => 'Learning';

  @override
  String get settingsSoundEffects => 'Sound effects';

  @override
  String get settingsSoundEffectsNote => 'A sound for right and wrong answers';

  @override
  String get settingsAutoplay => 'Autoplay audio';

  @override
  String get settingsAutoplayNote =>
      'Plays the recording as a new word or listening question opens';

  @override
  String get reviewDueTitle => 'Due for review today';

  @override
  String get reviewTitle => 'Review';

  @override
  String get reviewNow => 'Review now';

  @override
  String reviewWords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count words',
      one: '1 word',
    );
    return '$_temp0';
  }

  @override
  String reviewPatterns(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count patterns',
      one: '1 pattern',
    );
    return '$_temp0';
  }

  @override
  String get reviewAllDone => 'You\'re done reviewing for today.';

  @override
  String reviewNext(String when) {
    return 'Next card $when.';
  }

  @override
  String get reviewIntro =>
      'Finish a lesson and its words and patterns join your review schedule.';

  @override
  String get whenToday => 'today';

  @override
  String get whenTomorrow => 'tomorrow';

  @override
  String whenLater(String interval) {
    return 'in $interval';
  }

  @override
  String intervalDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String intervalMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months',
      one: '1 month',
    );
    return '$_temp0';
  }

  @override
  String intervalYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years',
      one: '1 year',
    );
    return '$_temp0';
  }

  @override
  String get strengthNew => 'New in your schedule';

  @override
  String get strengthLow => 'Just learned';

  @override
  String get strengthFair => 'Fairly well known';

  @override
  String get strengthGood => 'Well known';

  @override
  String get strengthLong => 'Known for good';

  @override
  String libraryNote(String strength, String when) {
    return '$strength. Review $when.';
  }

  @override
  String get librarySearchWords => 'Search words';

  @override
  String get librarySearchPatterns => 'Search patterns';

  @override
  String get libraryClearSearch => 'Clear the search';

  @override
  String get libraryClear => 'Clear filters';

  @override
  String get libraryNoWords => 'No words found';

  @override
  String get libraryNoPatterns => 'No patterns found';

  @override
  String get enSearchHelp =>
      'Type in Vietnamese or English. Accents don\'t matter.';

  @override
  String get jaSearchHelp =>
      'Type in Vietnamese, kana or romaji. Accents don\'t matter.';

  @override
  String get zhSearchHelp =>
      'Type in Vietnamese, Chinese or pinyin. Accents don\'t matter.';

  @override
  String get librarySave => 'Save for review';

  @override
  String libraryOpenLesson(String title) {
    return 'Open lesson: $title';
  }

  @override
  String libraryLessonLocked(String title) {
    return 'Taught in “$title”, which opens when you get there.';
  }

  @override
  String get libraryRelated => 'Related words';

  @override
  String get enIpa => 'Phonetics';

  @override
  String get jaKanjiInWord => 'Kanji in this word';

  @override
  String get zhHanziInWord => 'Characters in this word';

  @override
  String get practicePassed => 'You\'ve got this pattern!';

  @override
  String get practiceAlmostBody =>
      'Look at how it is used again, then practice once more.';

  @override
  String get practiceScheduled =>
      'This pattern is already in your review schedule.';

  @override
  String get practiceAdding => 'Adding it to your review schedule…';

  @override
  String get practiceAdded => 'Added to your review schedule.';

  @override
  String get practiceNotAdded =>
      'Couldn\'t add it to your review schedule. Tap Save for review on the pattern page.';

  @override
  String get practiceAgain => 'Practice again';

  @override
  String get practiceBack => 'Back to the pattern';

  @override
  String get practiceEmptyTitle => 'No exercises yet';

  @override
  String get practiceEmptyBody =>
      'Exercises for this pattern are being written.';

  @override
  String get reviewRepeat => 'Forgotten card, once more';

  @override
  String get reviewShowAnswer => 'Show answer';

  @override
  String get reviewHintUsed =>
      'You used a hint, so Hard is the highest rating.';

  @override
  String get ratingAgain => 'Forgot';

  @override
  String get ratingHard => 'Hard';

  @override
  String get ratingGood => 'Good';

  @override
  String get ratingEasy => 'Easy';

  @override
  String get reviewStillForgot => 'Still forgot';

  @override
  String get reviewGotIt => 'Got it now';

  @override
  String get reviewSessionDone => 'One session done!';

  @override
  String reviewRemembered(int count, int total) {
    return '$count/$total cards remembered';
  }

  @override
  String get reviewMore => 'Keep reviewing';

  @override
  String get reviewFinish => 'Done';

  @override
  String get reviewAskMeaning => 'What does it mean?';

  @override
  String get reviewAskReading => 'How is it read? What does it mean?';

  @override
  String get enReviewAskPoint => 'What is the form, and when is it used?';

  @override
  String get jaReviewAskPoint => 'What does it mean? How is it formed?';

  @override
  String get jaReviewHint => 'Hint: show the reading';

  @override
  String get zhReviewAskPoint => 'When is it used? What is the word order?';

  @override
  String get zhReviewAskSound => 'What does it mean, and which tone is it?';

  @override
  String get zhReviewHintPinyin => 'Hint: show pinyin';

  @override
  String get zhReviewHintHanzi => 'Hint: show the characters';

  @override
  String jaCountMissing(String count, String strokes) {
    return '$count, missing stroke $strokes';
  }

  @override
  String jaCountExtra(String count, int extra) {
    return '$count, $extra too many';
  }

  @override
  String get jaOrder => 'Order';

  @override
  String jaOrderWrong(String strokes) {
    return 'Stroke $strokes out of turn';
  }

  @override
  String get jaDirection => 'Direction';

  @override
  String jaDirectionWrong(String strokes) {
    return 'Stroke $strokes backwards';
  }

  @override
  String get jaShape => 'Shape';

  @override
  String get jaShapeRight => 'Like the model';

  @override
  String jaShapeWrong(String strokes) {
    return 'Stroke $strokes differs';
  }

  @override
  String jaShapeOther(String char) {
    return 'Looks more like $char';
  }

  @override
  String jaAdviceMissing(int stroke, int total) {
    return 'Look at stroke $stroke again, then write all $total strokes.';
  }

  @override
  String jaAdviceExtra(int total) {
    return 'This character has only $total strokes. Lift the pen less often.';
  }

  @override
  String get jaAdviceOrder => 'Follow the numbers on the model.';

  @override
  String jaAdviceDirection(int stroke) {
    return 'Stroke $stroke starts at the numbered end.';
  }

  @override
  String jaAdviceOther(String char) {
    return 'Compare with $char to see the difference.';
  }

  @override
  String jaAdviceShape(int stroke) {
    return 'Look at the curve and length of stroke $stroke in the model.';
  }

  @override
  String jaAdviceOffset(int stroke) {
    return 'Stroke $stroke is slightly off. The character still passes.';
  }

  @override
  String get jaNotYet => 'Not yet, try again';

  @override
  String jaYours(String char) {
    return 'The $char you wrote';
  }

  @override
  String get jaYourCharacter => 'Yours';

  @override
  String jaModelOf(String char) {
    return 'Model of $char';
  }

  @override
  String get jaModel => 'Model';

  @override
  String jaModelStroke(int stroke) {
    return 'Model, see stroke $stroke';
  }

  @override
  String get jaOverlay => 'Lay them over each other';

  @override
  String jaGlyphLabel(String char, int count) {
    return '$char, $count strokes, numbered';
  }

  @override
  String jaCanvasLabel(String name, int count) {
    return 'Canvas for $name, $count strokes written';
  }

  @override
  String get jaPlay => 'Play';

  @override
  String get jaPause => 'Pause';

  @override
  String get jaStep => 'One stroke';

  @override
  String get jaSlow => 'Slow';

  @override
  String get jaNotLearned =>
      'Not learned yet. Write it right once and it enters your reviews.';

  @override
  String jaReadState(String state) {
    return 'Reading: $state';
  }

  @override
  String jaWriteState(String state) {
    return 'Writing: $state';
  }

  @override
  String get jaStrokeSource => 'Strokes: KanjiVG © Ulrich Apel, CC BY-SA 3.0.';

  @override
  String get jaScriptReview => 'Character reviews';

  @override
  String jaScriptDue(String counts) {
    return 'Today: $counts';
  }

  @override
  String jaScriptNext(String when) {
    return 'No characters to review right now. The next is due $when.';
  }

  @override
  String get jaScriptNothing => 'No characters to review right now';

  @override
  String get jaScriptReviewIntro =>
      'Characters you learn or write right enter your reviews.';

  @override
  String get jaKnowKana => 'I know Kana, give me a short test';

  @override
  String get jaChart => 'Chart';

  @override
  String get jaList => 'List';

  @override
  String jaLearnedBasic(int count, int total) {
    return '$count of $total basic characters learned';
  }

  @override
  String get jaGroupBasic => '46 basic';

  @override
  String get jaGroupVoiced => 'Voiced';

  @override
  String get jaGroupCombo => 'Combined';

  @override
  String get jaGroupLoanword => 'Loanword sounds';

  @override
  String get jaPairs => 'With the Hiragana';

  @override
  String get jaLoanwordNote =>
      'These sounds are only for loanwords. The mark ー makes the vowel before it long.';

  @override
  String get jaComboNote =>
      'A character of the i column with a small ゃ, ゅ or ょ, read as one beat.';

  @override
  String jaStartHere(String row) {
    return 'Start here: $row';
  }

  @override
  String jaPracticeRow(String row) {
    return 'Write the $row row';
  }

  @override
  String get jaDetail => 'Details';

  @override
  String jaBackToChart(String script) {
    return '$script chart';
  }

  @override
  String get jaBackToKanji => 'Kanji list';

  @override
  String get jaMnemonic => 'Memory aid';

  @override
  String get jaMadeOf => 'Made of two characters, the second written smaller';

  @override
  String get jaRivals => 'Easily confused with';

  @override
  String get jaPracticeRivals => 'Write these one after the other';

  @override
  String get jaExampleWords => 'Example words';

  @override
  String get jaLoanwords => 'Loanwords';

  @override
  String jaSameSound(String script) {
    return 'Same sound in $script';
  }

  @override
  String get jaNoteWo => 'Read like お (o). Only used as a particle, typed wo.';

  @override
  String get jaNoteHa => 'Read wa as a particle.';

  @override
  String get jaNoteHe => 'Read e as a particle.';

  @override
  String get jaNoteDi => 'Read like じ, but much rarer.';

  @override
  String get jaNoteDu => 'Read like ず, but much rarer.';

  @override
  String get jaKanjiLevelNote =>
      'Levels are LangLoop\'s own. JLPT publishes no official kanji list.';

  @override
  String get jaKanjiSearch => 'Search kanji';

  @override
  String get jaKanjiNone =>
      'No kanji found. Search by meaning, Sino-Vietnamese reading, romaji or the character itself.';

  @override
  String get jaByLesson => 'By lesson';

  @override
  String get jaByRadical => 'By radical';

  @override
  String jaRadicalGroup(String radical) {
    return 'Radical $radical';
  }

  @override
  String get jaPracticeGroup => 'Write this group';

  @override
  String get jaNone => 'None';

  @override
  String get jaLevel => 'Level';

  @override
  String jaWriteKana(String romaji) {
    return 'Write $romaji';
  }

  @override
  String jaWriteScript(String script, String romaji) {
    return 'Write $romaji in $script';
  }

  @override
  String jaWriteKanji(String hanViet, String meaning) {
    return 'Write the kanji $hanViet: $meaning';
  }

  @override
  String get jaStepWatch => 'Watch';

  @override
  String get jaStepTrace => 'Trace';

  @override
  String get jaStepWrite => 'Write';

  @override
  String get jaWriteAgain => 'Write again';

  @override
  String get jaOneMoreTry => 'One more try';

  @override
  String get jaNextCharacter => 'Next character';

  @override
  String get jaTiring =>
      'This one is hard. Trace it again, or go on and come back another day.';

  @override
  String get jaTraceAgain => 'Trace it again';

  @override
  String get jaTraced => 'Traced. Now try without the faint model.';

  @override
  String jaStrokeOf(int index, int total) {
    return 'Stroke $index/$total';
  }

  @override
  String get jaUndo => 'Undo';

  @override
  String get jaGhost => 'Faint model';

  @override
  String get jaHintStroke => 'Show next stroke';

  @override
  String get jaGrid => 'Grid';

  @override
  String get jaSkip => 'Skip';

  @override
  String get jaCannotWrite => 'Can\'t write now';

  @override
  String jaSlipOrder(int traced, int wanted) {
    return 'That is stroke $traced. Trace stroke $wanted first.';
  }

  @override
  String jaSlipFar(int wanted) {
    return 'Stay closer to the faint stroke $wanted.';
  }

  @override
  String get jaStrokesFailed =>
      'The model strokes could not be loaded. Write like the character below and compare by eye.';

  @override
  String get jaStrokesMissing =>
      'There are no model strokes yet. Write like the character below and compare by eye.';

  @override
  String get jaReviewNoStrokes =>
      'Without the model strokes this character can\'t be checked. It stays in your reviews.';

  @override
  String get jaPracticeDone => 'Writing practice done!';

  @override
  String jaWroteRight(int count, int total) {
    return '$count of $total written right';
  }

  @override
  String get jaScheduled =>
      'Characters you wrote right enter your reading and writing reviews from tomorrow.';

  @override
  String get jaRewriteTitle => 'Write again';

  @override
  String jaRewrite(int count) {
    return 'Write $count again';
  }

  @override
  String jaWriteLearned(int count) {
    return 'Write the $count new characters';
  }

  @override
  String get jaAskKana => 'How is it read?';

  @override
  String get jaAskKanji => 'Which Sino-Vietnamese reading and meaning?';

  @override
  String get jaTestTitle => 'Do you know Kana?';

  @override
  String jaTestIntro(int count) {
    return 'Read $count characters, half Hiragana, half Katakana. With 18 right you skip the Kana stage. If not, you start from the first row.';
  }

  @override
  String get jaTestUnknown => 'I don\'t know this one';

  @override
  String get jaTestPassed => 'You read Kana well!';

  @override
  String get jaTestPassedBody =>
      'The Kana stage counts as done. The basic characters come up for review over four weeks.';

  @override
  String get jaTestFailed => 'Let\'s study Kana a little more';

  @override
  String get jaTestFailedBody =>
      'You need 18 right to skip the Kana stage. The next test will be different.';

  @override
  String get jaTestAgain => 'Try another test';

  @override
  String get jaOpenHiragana => 'Open the Hiragana chart';
}
