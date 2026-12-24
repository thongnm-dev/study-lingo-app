import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_vi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ja'),
    Locale('vi'),
  ];

  /// Application title
  ///
  /// In vi, this message translates to:
  /// **'LangLoop'**
  String get appTitle;

  /// Bottom-nav label for the Overview (lessons) tab
  ///
  /// In vi, this message translates to:
  /// **'Tổng quan'**
  String get navLessons;

  /// Bottom-nav label for the Profile tab
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ'**
  String get navProfile;

  /// Study tab app-bar title
  ///
  /// In vi, this message translates to:
  /// **'Học'**
  String get studyTitle;

  /// Helper text shown above the language picker on the Study tab
  ///
  /// In vi, this message translates to:
  /// **'Chọn ngôn ngữ bạn muốn học để bắt đầu một chủ đề.'**
  String get studyPickLanguagePrompt;

  /// Hint shown above the skills list once a language is picked
  ///
  /// In vi, this message translates to:
  /// **'Chọn một kỹ năng để xem các chủ đề.'**
  String get studyChooseTopicHint;

  /// Button on the Study tab to clear the current language and pick again
  ///
  /// In vi, this message translates to:
  /// **'Đổi ngôn ngữ'**
  String get studyChangeLanguage;

  /// Shown when the Study tab's topic list is empty
  ///
  /// In vi, this message translates to:
  /// **'Chưa có chủ đề nào cho ngôn ngữ này.'**
  String get studyTopicsEmpty;

  /// Shown when fetching study topics fails
  ///
  /// In vi, this message translates to:
  /// **'Không tải được chủ đề.'**
  String get studyTopicsError;

  /// Shown when a study topic has no lessons
  ///
  /// In vi, this message translates to:
  /// **'Chưa có bài học trong chủ đề này.'**
  String get studyLessonsEmpty;

  /// Shown when fetching study lessons fails
  ///
  /// In vi, this message translates to:
  /// **'Không tải được bài học.'**
  String get studyLessonsError;

  /// Lesson count label on a study topic card
  ///
  /// In vi, this message translates to:
  /// **'{count, plural, =1{1 bài học} other{{count} bài học}}'**
  String studyLessonCount(int count);

  /// Question count label on a study lesson tile
  ///
  /// In vi, this message translates to:
  /// **'{count, plural, =1{1 câu hỏi} other{{count} câu hỏi}}'**
  String studyLessonQuestionCount(int count);

  /// Chat tab app-bar title
  ///
  /// In vi, this message translates to:
  /// **'Trò chuyện'**
  String get chatTitle;

  /// Headline on the Chat placeholder page
  ///
  /// In vi, this message translates to:
  /// **'Sắp ra mắt'**
  String get chatComingSoonTitle;

  /// Body text on the Chat placeholder page
  ///
  /// In vi, this message translates to:
  /// **'Trò chuyện luyện ngôn ngữ sẽ có mặt trong bản cập nhật tiếp theo.'**
  String get chatComingSoonSubtitle;

  /// Shown on placeholder pages for features not built yet
  ///
  /// In vi, this message translates to:
  /// **'Sắp ra mắt'**
  String get comingSoon;

  /// Settings screen title and the gear-button tooltip
  ///
  /// In vi, this message translates to:
  /// **'Cài đặt'**
  String get settingsTitle;

  /// Settings category: personal/account
  ///
  /// In vi, this message translates to:
  /// **'Cá nhân'**
  String get settingsPersonal;

  /// Settings category: courses
  ///
  /// In vi, this message translates to:
  /// **'Khóa học'**
  String get settingsCourses;

  /// Settings category + screen title: app display language
  ///
  /// In vi, this message translates to:
  /// **'Ngôn ngữ hiển thị'**
  String get settingsLanguage;

  /// Settings category: privacy
  ///
  /// In vi, this message translates to:
  /// **'Quyền riêng tư'**
  String get settingsPrivacy;

  /// Settings action: sign out
  ///
  /// In vi, this message translates to:
  /// **'Đăng xuất'**
  String get settingsLogout;

  /// Settings section header grouping privacy/terms/rate tiles
  ///
  /// In vi, this message translates to:
  /// **'Khác'**
  String get settingsSectionOther;

  /// Tile that opens the privacy-policy page
  ///
  /// In vi, this message translates to:
  /// **'Chính sách quyền riêng tư'**
  String get settingsPrivacyPolicy;

  /// Tile that opens the terms-of-service page
  ///
  /// In vi, this message translates to:
  /// **'Điều khoản dịch vụ'**
  String get settingsTermsOfService;

  /// Profile screen title
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ'**
  String get profileTitle;

  /// Vocabulary screen title
  ///
  /// In vi, this message translates to:
  /// **'Từ vựng'**
  String get vocabularyTitle;

  /// JLPT filter chip: no level filter
  ///
  /// In vi, this message translates to:
  /// **'Tất cả'**
  String get vocabularyAllLevels;

  /// Shown when the filtered word list is empty
  ///
  /// In vi, this message translates to:
  /// **'Chưa có từ nào cho bộ lọc này.'**
  String get vocabularyEmpty;

  /// Fallback error message on the vocabulary screen
  ///
  /// In vi, this message translates to:
  /// **'Đã xảy ra lỗi'**
  String get vocabularyError;

  /// Chip showing the learning-session language the deck is filtered by
  ///
  /// In vi, this message translates to:
  /// **'Đang học: {language}'**
  String vocabularyStudyingChip(String language);

  /// Display name of the English study language
  ///
  /// In vi, this message translates to:
  /// **'Tiếng Anh'**
  String get learningLanguageEnglish;

  /// Display name of the Japanese study language
  ///
  /// In vi, this message translates to:
  /// **'Tiếng Nhật'**
  String get learningLanguageJapanese;

  /// Verified badge on the profile header card
  ///
  /// In vi, this message translates to:
  /// **'Đã xác minh'**
  String get profileVerified;

  /// Profile option: edit profile
  ///
  /// In vi, this message translates to:
  /// **'Chỉnh sửa hồ sơ'**
  String get profileEditProfile;

  /// Confirmation message in the logout dialog
  ///
  /// In vi, this message translates to:
  /// **'Bạn có chắc chắn muốn đăng xuất?'**
  String get profileLogoutConfirm;

  /// Generic cancel action in dialogs
  ///
  /// In vi, this message translates to:
  /// **'Hủy'**
  String get dialogCancel;

  /// Retry button label used by ErrorRetryView
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get retry;

  /// Title of the unsaved-changes confirmation dialog
  ///
  /// In vi, this message translates to:
  /// **'Bỏ thay đổi?'**
  String get unsavedChangesTitle;

  /// Body of the unsaved-changes confirmation dialog
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thay đổi chưa lưu. Bạn có chắc muốn thoát?'**
  String get unsavedChangesMessage;

  /// Stay-on-screen action in the unsaved-changes dialog
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục chỉnh sửa'**
  String get unsavedChangesKeepEditing;

  /// Discard-and-leave action in the unsaved-changes dialog
  ///
  /// In vi, this message translates to:
  /// **'Thoát'**
  String get unsavedChangesLeave;

  /// Edit-profile screen title
  ///
  /// In vi, this message translates to:
  /// **'Chỉnh sửa hồ sơ'**
  String get editProfileTitle;

  /// Display-name field label on the edit-profile screen
  ///
  /// In vi, this message translates to:
  /// **'Tên hiển thị'**
  String get editProfileNameLabel;

  /// Edit-profile save button
  ///
  /// In vi, this message translates to:
  /// **'Lưu thay đổi'**
  String get editProfileSave;

  /// Snackbar shown after the edit-profile form saves successfully
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu hồ sơ'**
  String get editProfileSaved;

  /// Handwriting page title
  ///
  /// In vi, this message translates to:
  /// **'Luyện viết'**
  String get writingTitle;

  /// Position in the practice set
  ///
  /// In vi, this message translates to:
  /// **'Chữ {index}/{total}'**
  String writingProgress(int index, int total);

  /// Clears the drawing
  ///
  /// In vi, this message translates to:
  /// **'Xóa'**
  String get writingClear;

  /// Scores the drawing
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra'**
  String get writingCheck;

  /// Goes to the next character
  ///
  /// In vi, this message translates to:
  /// **'Tiếp'**
  String get writingNext;

  /// Ends the practice
  ///
  /// In vi, this message translates to:
  /// **'Hoàn thành'**
  String get writingFinish;

  /// Verdict when the character passes
  ///
  /// In vi, this message translates to:
  /// **'Viết đúng rồi'**
  String get writingAccepted;

  /// Verdict when the character does not pass
  ///
  /// In vi, this message translates to:
  /// **'Cần sửa một chút'**
  String get writingTryAgain;

  /// Strokes not written
  ///
  /// In vi, this message translates to:
  /// **'Còn thiếu nét số {strokes}'**
  String writingIssueMissing(String strokes);

  /// Strokes that do not belong
  ///
  /// In vi, this message translates to:
  /// **'Nét thứ {strokes} bị thừa'**
  String writingIssueExtra(String strokes);

  /// Stroke written in the wrong order
  ///
  /// In vi, this message translates to:
  /// **'Nét bạn viết thứ {written} phải là nét số {expected}'**
  String writingIssueOrder(String written, String expected);

  /// Stroke drawn in the opposite direction
  ///
  /// In vi, this message translates to:
  /// **'Nét thứ {strokes} viết ngược hướng'**
  String writingIssueReversed(String strokes);

  /// Stroke shape is off
  ///
  /// In vi, this message translates to:
  /// **'Nét thứ {strokes} chưa giống mẫu'**
  String writingIssueShape(String strokes);

  /// Drawing resembles another character
  ///
  /// In vi, this message translates to:
  /// **'Chữ này giống chữ {char} hơn'**
  String writingIssueLookalike(String char);

  /// Advice about stroke position
  ///
  /// In vi, this message translates to:
  /// **'Nét thứ {strokes} hơi lệch vị trí'**
  String writingIssueOffset(String strokes);

  /// Shown when a track has no content yet
  ///
  /// In vi, this message translates to:
  /// **'Phần này chưa có nội dung'**
  String get contentComingSoon;

  /// No description provided for @registerAgeConfirm.
  ///
  /// In vi, this message translates to:
  /// **'Tôi đủ 16 tuổi'**
  String get registerAgeConfirm;

  /// Consent at sign-up. Both names are links to their page.
  ///
  /// In vi, this message translates to:
  /// **'Tôi đồng ý {terms} và {privacy}'**
  String registerAcceptTerms(String terms, String privacy);

  /// No description provided for @verifyEmailTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xác minh email'**
  String get verifyEmailTitle;

  /// No description provided for @verifyEmailBody.
  ///
  /// In vi, this message translates to:
  /// **'Nhập mã 6 số đã gửi tới {email}.'**
  String verifyEmailBody(String email);

  /// No description provided for @verifyEmailResend.
  ///
  /// In vi, this message translates to:
  /// **'Gửi lại mã'**
  String get verifyEmailResend;

  /// No description provided for @verifyEmailChange.
  ///
  /// In vi, this message translates to:
  /// **'Đổi email'**
  String get verifyEmailChange;

  /// Account tab: achievements
  ///
  /// In vi, this message translates to:
  /// **'Thành tích'**
  String get navRewards;

  /// Language center tab: home
  ///
  /// In vi, this message translates to:
  /// **'Trang chủ'**
  String get navCenterHome;

  /// Language center tab that opens the sheet with the other sections
  ///
  /// In vi, this message translates to:
  /// **'Thêm'**
  String get navMore;

  /// Leaves a language center
  ///
  /// In vi, this message translates to:
  /// **'Về Tổng quan'**
  String get navBackToOverview;

  /// Tooltip of the language switcher
  ///
  /// In vi, this message translates to:
  /// **'Đổi ngôn ngữ đang học'**
  String get navSwitchLanguage;

  /// Name of the Chinese learning language
  ///
  /// In vi, this message translates to:
  /// **'Tiếng Trung'**
  String get learningLanguageChinese;

  /// Title of a section without content yet
  ///
  /// In vi, this message translates to:
  /// **'Phần này đang được xây'**
  String get buildingTitle;

  /// Achievements tab before there are lessons
  ///
  /// In vi, this message translates to:
  /// **'XP, chuỗi ngày và nhiệm vụ sẽ hiện ở đây khi bạn học bài đầu tiên.'**
  String get rewardsBuilding;

  /// Welcome screen headline
  ///
  /// In vi, this message translates to:
  /// **'Học tiếng Anh, Nhật, Trung theo cách của từng ngôn ngữ'**
  String get welcomeTitle;

  /// Welcome point 1
  ///
  /// In vi, this message translates to:
  /// **'Ba ngôn ngữ, ba cách học riêng'**
  String get welcomeStructureTitle;

  /// Welcome point 1 text
  ///
  /// In vi, this message translates to:
  /// **'Tiếng Anh cân bằng bốn kỹ năng, tiếng Nhật bắt đầu từ chữ viết, tiếng Trung bắt đầu từ thanh điệu.'**
  String get welcomeStructureBody;

  /// Welcome point 2
  ///
  /// In vi, this message translates to:
  /// **'Học ngắn, ôn đúng lúc'**
  String get welcomeShortTitle;

  /// Welcome point 2 text
  ///
  /// In vi, this message translates to:
  /// **'Chọn 5, 10 hoặc 20 phút mỗi ngày.'**
  String get welcomeShortBody;

  /// Welcome point 3
  ///
  /// In vi, this message translates to:
  /// **'Giải thích bằng tiếng Việt'**
  String get welcomeVietnameseTitle;

  /// Welcome point 3 text
  ///
  /// In vi, this message translates to:
  /// **'Kanji và Hán tự có âm Hán Việt để dễ nhớ.'**
  String get welcomeVietnameseBody;

  /// Opens sign-up
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu'**
  String get welcomeStart;

  /// Opens the login page
  ///
  /// In vi, this message translates to:
  /// **'Tôi đã có tài khoản'**
  String get welcomeHaveAccount;

  /// Language choice headline
  ///
  /// In vi, this message translates to:
  /// **'Bạn muốn học ngôn ngữ nào?'**
  String get chooseLanguageTitle;

  /// Hint under the language choice
  ///
  /// In vi, this message translates to:
  /// **'Bạn có thể thêm ngôn ngữ khác sau.'**
  String get chooseLanguageLater;

  /// Leaves the language choice
  ///
  /// In vi, this message translates to:
  /// **'Để sau'**
  String get chooseLanguageSkip;

  /// Goes on to the goal screen
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục'**
  String get chooseLanguageContinue;

  /// Tag on a language the user already studies
  ///
  /// In vi, this message translates to:
  /// **'Đang học'**
  String get studyingTag;

  /// One-line description of the English center
  ///
  /// In vi, this message translates to:
  /// **'Từ A1, cân bằng 4 kỹ năng'**
  String get pitchEnglish;

  /// One-line description of the Japanese center
  ///
  /// In vi, this message translates to:
  /// **'Từ bảng chữ, hướng tới JLPT'**
  String get pitchJapanese;

  /// One-line description of the Chinese center
  ///
  /// In vi, this message translates to:
  /// **'Từ thanh điệu, hướng tới HSK'**
  String get pitchChinese;

  /// Goal screen headline
  ///
  /// In vi, this message translates to:
  /// **'Mục tiêu: {language}'**
  String goalTitle(String language);

  /// Goal question 1
  ///
  /// In vi, this message translates to:
  /// **'Vì sao bạn học?'**
  String get goalReason;

  /// Study reason
  ///
  /// In vi, this message translates to:
  /// **'Du lịch'**
  String get reasonTravel;

  /// Study reason
  ///
  /// In vi, this message translates to:
  /// **'Công việc'**
  String get reasonWork;

  /// Study reason
  ///
  /// In vi, this message translates to:
  /// **'Thi'**
  String get reasonExam;

  /// Study reason
  ///
  /// In vi, this message translates to:
  /// **'Sở thích'**
  String get reasonHobby;

  /// Goal question 2
  ///
  /// In vi, this message translates to:
  /// **'Mỗi ngày bạn học bao lâu?'**
  String get goalMinutes;

  /// Daily minutes choice
  ///
  /// In vi, this message translates to:
  /// **'{minutes} phút'**
  String goalMinutesOption(int minutes);

  /// Goal question 3, Japanese only
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã biết gì chưa?'**
  String get goalStart;

  /// Start at Kana
  ///
  /// In vi, this message translates to:
  /// **'Mới bắt đầu, học từ Hiragana'**
  String get goalStartNew;

  /// Skip Kana
  ///
  /// In vi, this message translates to:
  /// **'Tôi đã biết Kana'**
  String get goalStartKana;

  /// Note about the starting level
  ///
  /// In vi, this message translates to:
  /// **'Bạn bắt đầu ở cấp {level}. Các cấp cao hơn sẽ mở khi có bài học.'**
  String goalLevelNote(String level);

  /// Saves an existing goal
  ///
  /// In vi, this message translates to:
  /// **'Lưu mục tiêu'**
  String get goalSave;

  /// Enters a language center
  ///
  /// In vi, this message translates to:
  /// **'Vào học'**
  String get goalEnter;

  /// Opens the goal screen
  ///
  /// In vi, this message translates to:
  /// **'Đổi mục tiêu'**
  String get goalChange;

  /// Overview greeting with the total daily goal
  ///
  /// In vi, this message translates to:
  /// **'Chào {name}! Hôm nay mình học {minutes} phút nhé.'**
  String overviewGreeting(String name, int minutes);

  /// Shown when the user studies several languages
  ///
  /// In vi, this message translates to:
  /// **'Tổng mục tiêu của {count} ngôn ngữ bạn đang học.'**
  String overviewGoalTotal(int count);

  /// Overview without languages
  ///
  /// In vi, this message translates to:
  /// **'Bạn muốn bắt đầu với ngôn ngữ nào?'**
  String get overviewEmptyTitle;

  /// Overview without languages, text
  ///
  /// In vi, this message translates to:
  /// **'Mỗi ngôn ngữ có lộ trình và cách học riêng.'**
  String get overviewEmptyBody;

  /// Opens the language choice
  ///
  /// In vi, this message translates to:
  /// **'Chọn ngôn ngữ'**
  String get overviewChooseLanguage;

  /// Opens the language choice
  ///
  /// In vi, this message translates to:
  /// **'Thêm ngôn ngữ'**
  String get addLanguage;

  /// Level and daily goal of a language
  ///
  /// In vi, this message translates to:
  /// **'Cấp {level}, {minutes} phút mỗi ngày'**
  String enrollmentSummary(String level, int minutes);

  /// A hidden language in Settings
  ///
  /// In vi, this message translates to:
  /// **'Đang ẩn, mục tiêu vẫn được giữ'**
  String get enrollmentHidden;

  /// Language center headline
  ///
  /// In vi, this message translates to:
  /// **'{language}, cấp {level}'**
  String centerHeadline(String language, String level);

  /// The level the user starts at
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu ở đây'**
  String get levelHere;

  /// A stage the user already knows
  ///
  /// In vi, this message translates to:
  /// **'Đã biết'**
  String get levelKnown;

  /// N5 while the user learns Kana
  ///
  /// In vi, this message translates to:
  /// **'Sau Kana'**
  String get levelAfterKana;

  /// A level without lessons yet
  ///
  /// In vi, this message translates to:
  /// **'Sắp có'**
  String get levelSoon;

  /// Section name
  ///
  /// In vi, this message translates to:
  /// **'Lộ trình'**
  String get sectionRoadmap;

  /// Section name
  ///
  /// In vi, this message translates to:
  /// **'Kỹ năng'**
  String get sectionSkills;

  /// Section name
  ///
  /// In vi, this message translates to:
  /// **'Ngữ pháp'**
  String get sectionGrammar;

  /// Section name
  ///
  /// In vi, this message translates to:
  /// **'Từ vựng'**
  String get sectionVocabulary;

  /// Skill
  ///
  /// In vi, this message translates to:
  /// **'Nghe'**
  String get skillListening;

  /// Skill
  ///
  /// In vi, this message translates to:
  /// **'Nói'**
  String get skillSpeaking;

  /// Skill
  ///
  /// In vi, this message translates to:
  /// **'Đọc'**
  String get skillReading;

  /// Skill
  ///
  /// In vi, this message translates to:
  /// **'Viết'**
  String get skillWriting;

  /// English home
  ///
  /// In vi, this message translates to:
  /// **'Bốn kỹ năng'**
  String get enSkillsTitle;

  /// English skill
  ///
  /// In vi, this message translates to:
  /// **'Hội thoại ngắn theo tình huống'**
  String get enListeningAbout;

  /// English skill
  ///
  /// In vi, this message translates to:
  /// **'Nghe mẫu rồi nói theo'**
  String get enSpeakingAbout;

  /// English skill
  ///
  /// In vi, this message translates to:
  /// **'Đoạn ngắn với từ đã học'**
  String get enReadingAbout;

  /// English skill
  ///
  /// In vi, this message translates to:
  /// **'Sắp xếp và dựng câu'**
  String get enWritingAbout;

  /// English level list
  ///
  /// In vi, this message translates to:
  /// **'Lộ trình CEFR'**
  String get enLevels;

  /// English section
  ///
  /// In vi, this message translates to:
  /// **'Lộ trình A1 chia theo chương, mỗi chương là một tình huống thật như chào hỏi hay đi mua sắm.'**
  String get enRoadmapAbout;

  /// English section
  ///
  /// In vi, this message translates to:
  /// **'Luyện riêng nghe, nói, đọc, viết và xem kỹ năng nào đang chậm hơn.'**
  String get enSkillsAbout;

  /// English section
  ///
  /// In vi, this message translates to:
  /// **'Tra và học từng điểm ngữ pháp mà không cần đi theo lộ trình.'**
  String get enGrammarAbout;

  /// English section
  ///
  /// In vi, this message translates to:
  /// **'Từ theo cấp và theo bài, có phiên âm, ví dụ và lịch ôn.'**
  String get enVocabularyAbout;

  /// Japanese section group and tab
  ///
  /// In vi, this message translates to:
  /// **'Chữ viết'**
  String get jaScriptGroup;

  /// Japanese home
  ///
  /// In vi, this message translates to:
  /// **'Nhà chữ viết'**
  String get jaScriptHouse;

  /// Japanese script
  ///
  /// In vi, this message translates to:
  /// **'46 chữ cơ bản, học đầu tiên'**
  String get jaHiraganaAbout;

  /// Japanese script
  ///
  /// In vi, this message translates to:
  /// **'46 chữ, dùng cho từ mượn'**
  String get jaKatakanaAbout;

  /// Japanese script
  ///
  /// In vi, this message translates to:
  /// **'Nghĩa, âm On, âm Kun và luyện viết'**
  String get jaKanjiAbout;

  /// Japanese level list
  ///
  /// In vi, this message translates to:
  /// **'Đường lên JLPT'**
  String get jaLevels;

  /// Japanese section
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu từ chặng Kana, rồi lên N5 theo từng mục tiêu.'**
  String get jaRoadmapAbout;

  /// Japanese section
  ///
  /// In vi, this message translates to:
  /// **'Từng mẫu câu N5, có cách ghép và ví dụ kèm furigana.'**
  String get jaGrammarAbout;

  /// Japanese section
  ///
  /// In vi, this message translates to:
  /// **'Từ N5 theo bài, có cách đọc, ví dụ và lịch ôn.'**
  String get jaVocabularyAbout;

  /// Japanese and Chinese section
  ///
  /// In vi, this message translates to:
  /// **'Luyện nghe, nói, đọc và viết câu.'**
  String get cjkSkillsAbout;

  /// Chinese section group and tab
  ///
  /// In vi, this message translates to:
  /// **'Âm và Chữ'**
  String get zhSoundGroup;

  /// Chinese section
  ///
  /// In vi, this message translates to:
  /// **'Lối vào Pinyin, bốn thanh và Hán tự.'**
  String get zhSoundAbout;

  /// Chinese home
  ///
  /// In vi, this message translates to:
  /// **'Tai nghe thanh điệu'**
  String get zhTonesTitle;

  /// Chinese home
  ///
  /// In vi, this message translates to:
  /// **'Cùng âm “ma”, đổi thanh là đổi nghĩa.'**
  String get zhTonesIntro;

  /// Chinese home link
  ///
  /// In vi, this message translates to:
  /// **'Mở phần 4 thanh'**
  String get zhTonesOpen;

  /// Tone name
  ///
  /// In vi, this message translates to:
  /// **'Thanh {number}'**
  String zhTone(int number);

  /// Shape of tone 1
  ///
  /// In vi, this message translates to:
  /// **'ngang, cao'**
  String get zhTone1;

  /// Shape of tone 2
  ///
  /// In vi, this message translates to:
  /// **'đi lên'**
  String get zhTone2;

  /// Shape of tone 3
  ///
  /// In vi, this message translates to:
  /// **'thấp, xuống rồi lên'**
  String get zhTone3;

  /// Shape of tone 4
  ///
  /// In vi, this message translates to:
  /// **'đi xuống'**
  String get zhTone4;

  /// Chinese level list
  ///
  /// In vi, this message translates to:
  /// **'Lộ trình HSK'**
  String get zhLevels;

  /// Chinese section
  ///
  /// In vi, this message translates to:
  /// **'Lộ trình HSK 1 theo bài khóa. Mỗi bài có 5 bước: nghe, từ mới, mẫu câu, Hán tự, nói lại.'**
  String get zhRoadmapAbout;

  /// Section name
  ///
  /// In vi, this message translates to:
  /// **'Pinyin'**
  String get zhPinyin;

  /// Chinese section
  ///
  /// In vi, this message translates to:
  /// **'Bảng thanh mẫu, vận mẫu và các âm tiết, nghe được đủ các thanh có thật.'**
  String get zhPinyinAbout;

  /// Section name
  ///
  /// In vi, this message translates to:
  /// **'4 thanh'**
  String get zhTones;

  /// Chinese section
  ///
  /// In vi, this message translates to:
  /// **'Luyện tai phân biệt bốn thanh, ưu tiên cặp thanh bạn hay nhầm.'**
  String get zhTonesAbout;

  /// Section name
  ///
  /// In vi, this message translates to:
  /// **'Hán tự'**
  String get zhHanzi;

  /// Chinese section
  ///
  /// In vi, this message translates to:
  /// **'Tập viết 10 chữ đầu tiên theo đúng thứ tự nét.'**
  String get zhHanziAbout;

  /// Chinese section
  ///
  /// In vi, this message translates to:
  /// **'Từ HSK 1 theo bài khóa, có pinyin, ví dụ và lịch ôn.'**
  String get zhVocabularyAbout;

  /// Chinese section
  ///
  /// In vi, this message translates to:
  /// **'Từng mẫu câu HSK 1, so sánh với tiếng Việt.'**
  String get zhGrammarAbout;

  /// Settings section
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản'**
  String get settingsAccount;

  /// Settings row and page title
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu và thiết bị'**
  String get settingsSecurity;

  /// Settings row
  ///
  /// In vi, this message translates to:
  /// **'Múi giờ'**
  String get settingsTimezone;

  /// Settings row note
  ///
  /// In vi, this message translates to:
  /// **'{timezone}, dùng để tính ngày học'**
  String settingsTimezoneNote(String timezone);

  /// Uses the time zone of the device
  ///
  /// In vi, this message translates to:
  /// **'Đổi sang {timezone}'**
  String settingsTimezoneUse(String timezone);

  /// Settings section
  ///
  /// In vi, this message translates to:
  /// **'Hiển thị'**
  String get settingsDisplay;

  /// Settings row
  ///
  /// In vi, this message translates to:
  /// **'Giao diện'**
  String get settingsTheme;

  /// Theme choice
  ///
  /// In vi, this message translates to:
  /// **'Theo thiết bị'**
  String get themeSystem;

  /// Theme choice
  ///
  /// In vi, this message translates to:
  /// **'Sáng'**
  String get themeLight;

  /// Theme choice
  ///
  /// In vi, this message translates to:
  /// **'Tối'**
  String get themeDark;

  /// Settings row
  ///
  /// In vi, this message translates to:
  /// **'Cỡ chữ'**
  String get settingsTextSize;

  /// Text size choice
  ///
  /// In vi, this message translates to:
  /// **'Vừa'**
  String get textMedium;

  /// Text size choice
  ///
  /// In vi, this message translates to:
  /// **'Lớn'**
  String get textLarge;

  /// Text size choice
  ///
  /// In vi, this message translates to:
  /// **'Rất lớn'**
  String get textXlarge;

  /// Settings row
  ///
  /// In vi, this message translates to:
  /// **'Giảm chuyển động'**
  String get settingsReduceMotion;

  /// Settings section
  ///
  /// In vi, this message translates to:
  /// **'Ngôn ngữ của tôi'**
  String get settingsMyLanguages;

  /// Hides a language from the overview
  ///
  /// In vi, this message translates to:
  /// **'Ẩn'**
  String get languageHide;

  /// Shows a hidden language again
  ///
  /// In vi, this message translates to:
  /// **'Hiện lại'**
  String get languageShow;

  /// Confirmation title
  ///
  /// In vi, this message translates to:
  /// **'Ẩn {language}?'**
  String languageHideTitle(String language);

  /// Confirmation text
  ///
  /// In vi, this message translates to:
  /// **'{language} sẽ không hiện ở Tổng quan. Tiến độ và mục tiêu vẫn được giữ.'**
  String languageHideBody(String language);

  /// Keeps the language
  ///
  /// In vi, this message translates to:
  /// **'Giữ lại'**
  String get languageHideCancel;

  /// Password field
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu hiện tại'**
  String get passwordCurrent;

  /// Password field
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu mới (ít nhất 8 ký tự)'**
  String get passwordNew;

  /// Tooltip
  ///
  /// In vi, this message translates to:
  /// **'Hiện mật khẩu'**
  String get passwordShow;

  /// Tooltip
  ///
  /// In vi, this message translates to:
  /// **'Ẩn mật khẩu'**
  String get passwordHide;

  /// After changing the password
  ///
  /// In vi, this message translates to:
  /// **'Đã đổi mật khẩu. Các thiết bị khác đã được đăng xuất.'**
  String get passwordChanged;

  /// Heading of the device list
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị đang đăng nhập'**
  String get devicesTitle;

  /// Device type
  ///
  /// In vi, this message translates to:
  /// **'Trình duyệt Web'**
  String get deviceWeb;

  /// Device type
  ///
  /// In vi, this message translates to:
  /// **'App trên iPhone, iPad'**
  String get deviceIos;

  /// Device type
  ///
  /// In vi, this message translates to:
  /// **'App trên Android'**
  String get deviceAndroid;

  /// The device in use
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị này'**
  String get deviceCurrent;

  /// Dates of a device
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập {created}\nDùng gần nhất {seen}'**
  String deviceDates(String created, String seen);

  /// Saves the new password
  ///
  /// In vi, this message translates to:
  /// **'Đổi mật khẩu'**
  String get passwordSave;

  /// Read aloud while a page loads
  ///
  /// In vi, this message translates to:
  /// **'Đang tải'**
  String get loading;

  /// Number of strokes of a character
  ///
  /// In vi, this message translates to:
  /// **'{count} nét'**
  String writingStrokeCount(int count);

  /// Shown instead of the check button for a character without stroke data
  ///
  /// In vi, this message translates to:
  /// **'Chữ này chưa có chấm nét, bạn tô theo mẫu nhé.'**
  String get writingNotChecked;

  /// Terms and privacy pages before their text is approved
  ///
  /// In vi, this message translates to:
  /// **'Nội dung đang được soạn và sẽ hiện ở đây trước khi LangLoop mở cho người dùng.'**
  String get legalPending;

  /// Email field
  ///
  /// In vi, this message translates to:
  /// **'Email'**
  String get fieldEmail;

  /// Example address in the email field
  ///
  /// In vi, this message translates to:
  /// **'vidu@email.com'**
  String get fieldEmailHint;

  /// Email field error
  ///
  /// In vi, this message translates to:
  /// **'Email chưa đúng, ví dụ: ten@email.com'**
  String get fieldEmailInvalid;

  /// Password field
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu'**
  String get fieldPassword;

  /// Password field hint when signing in
  ///
  /// In vi, this message translates to:
  /// **'Nhập mật khẩu'**
  String get fieldPasswordHint;

  /// Password field hint and error when choosing a password
  ///
  /// In vi, this message translates to:
  /// **'Ít nhất 8 ký tự'**
  String get fieldPasswordRule;

  /// Second password field
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận mật khẩu'**
  String get fieldPasswordConfirm;

  /// Second password field hint
  ///
  /// In vi, this message translates to:
  /// **'Nhập lại mật khẩu'**
  String get fieldPasswordConfirmHint;

  /// Second password field error
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu không khớp'**
  String get fieldPasswordMismatch;

  /// 6-digit code field
  ///
  /// In vi, this message translates to:
  /// **'Mã xác nhận'**
  String get fieldCode;

  /// Signs in or opens the sign-in page
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập'**
  String get authSignIn;

  /// Opens the sign-up page
  ///
  /// In vi, this message translates to:
  /// **'Đăng ký'**
  String get authSignUp;

  /// Submits the sign-up form
  ///
  /// In vi, this message translates to:
  /// **'Tạo tài khoản'**
  String get authCreateAccount;

  /// Before the sign-up link
  ///
  /// In vi, this message translates to:
  /// **'Chưa có tài khoản?'**
  String get authNoAccount;

  /// Before the sign-in link
  ///
  /// In vi, this message translates to:
  /// **'Đã có tài khoản?'**
  String get authHaveAccount;

  /// Error without a message from the server
  ///
  /// In vi, this message translates to:
  /// **'Có lỗi xảy ra, bạn thử lại nhé.'**
  String get authFailed;

  /// Opens password recovery and heads its first step
  ///
  /// In vi, this message translates to:
  /// **'Quên mật khẩu?'**
  String get forgotLink;

  /// Password recovery page title
  ///
  /// In vi, this message translates to:
  /// **'Khôi phục mật khẩu'**
  String get forgotTitle;

  /// Password recovery, step 1
  ///
  /// In vi, this message translates to:
  /// **'Nhập email của bạn. Chúng tôi sẽ gửi một mã gồm 6 chữ số để xác minh đó là bạn.'**
  String get forgotRequestBody;

  /// Password recovery, step 1 button
  ///
  /// In vi, this message translates to:
  /// **'Gửi mã xác nhận'**
  String get forgotSend;

  /// Password recovery, step 2 heading
  ///
  /// In vi, this message translates to:
  /// **'Nhập mã xác nhận'**
  String get forgotCodeTitle;

  /// Password recovery, step 2
  ///
  /// In vi, this message translates to:
  /// **'Nếu {email} có tài khoản, bạn sẽ nhận được thư chứa mã gồm 6 chữ số.'**
  String forgotCodeBody(String email);

  /// Password recovery, step 2 button
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận'**
  String get forgotConfirm;

  /// Password recovery, step 3 heading and button
  ///
  /// In vi, this message translates to:
  /// **'Đặt lại mật khẩu'**
  String get forgotResetTitle;

  /// Password recovery, step 3
  ///
  /// In vi, this message translates to:
  /// **'Tạo mật khẩu mới cho tài khoản của bạn.'**
  String get forgotResetBody;

  /// Password recovery, new password field
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu mới'**
  String get forgotNewPassword;

  /// Password recovery, done
  ///
  /// In vi, this message translates to:
  /// **'Đổi mật khẩu thành công!'**
  String get forgotDoneTitle;

  /// Password recovery, done
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu của bạn đã được cập nhật. Hãy đăng nhập bằng mật khẩu mới.'**
  String get forgotDoneBody;

  /// Leaves password recovery
  ///
  /// In vi, this message translates to:
  /// **'Quay lại đăng nhập'**
  String get forgotBackToSignIn;

  /// Name field, shown until the user has a name
  ///
  /// In vi, this message translates to:
  /// **'Mình gọi bạn là gì? (có thể bỏ qua)'**
  String get goalName;

  /// Overview greeting before the user has given a name
  ///
  /// In vi, this message translates to:
  /// **'Chào bạn! Hôm nay mình học {minutes} phút nhé.'**
  String overviewGreetingNoName(int minutes);

  /// Broken link
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy trang này'**
  String get notFoundTitle;

  /// Broken link
  ///
  /// In vi, this message translates to:
  /// **'Trang có thể đã đổi chỗ hoặc liên kết bị sai.'**
  String get notFoundBody;

  /// Leaves the broken link page
  ///
  /// In vi, this message translates to:
  /// **'Về Tổng quan'**
  String get notFoundAction;

  /// Confirms signing out another device
  ///
  /// In vi, this message translates to:
  /// **'Đăng xuất thiết bị này?'**
  String get deviceSignOutTitle;

  /// Confirms signing out another device
  ///
  /// In vi, this message translates to:
  /// **'{device} sẽ phải đăng nhập lại để học tiếp.'**
  String deviceSignOutBody(String device);

  /// Center home while the path loads
  ///
  /// In vi, this message translates to:
  /// **'Đang tìm bài cho bạn…'**
  String get centerLoading;

  /// Center home when the path fails to load
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được bài học'**
  String get centerLoadFailed;

  /// Center home without a next lesson
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã học hết bài hiện có'**
  String get centerAllDone;

  /// Below centerAllDone
  ///
  /// In vi, this message translates to:
  /// **'Bài mới sẽ hiện ở đây. Trong lúc chờ, bạn mở lộ trình để ôn lại.'**
  String get centerAllDoneBody;

  /// Center home before any lesson exists
  ///
  /// In vi, this message translates to:
  /// **'Bài học đầu tiên đang được soạn'**
  String get centerNoLessons;

  /// Below centerNoLessons
  ///
  /// In vi, this message translates to:
  /// **'Bài sẽ hiện ở đây khi giáo viên duyệt xong.'**
  String get centerNoLessonsBody;

  /// Main button of a center, for a new lesson
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu học'**
  String get centerStart;

  /// Main button of a center, for a started lesson
  ///
  /// In vi, this message translates to:
  /// **'Học tiếp'**
  String get centerContinue;

  /// Opens the path of a center
  ///
  /// In vi, this message translates to:
  /// **'Mở lộ trình'**
  String get centerOpenRoadmap;

  /// Under the current level
  ///
  /// In vi, this message translates to:
  /// **'Xong {percent}%'**
  String levelProgress(int percent);

  /// Next English lesson
  ///
  /// In vi, this message translates to:
  /// **'{chapter}. {kind}, khoảng {minutes} phút.'**
  String enNextDetail(String chapter, String kind, int minutes);

  /// Next Japanese lesson
  ///
  /// In vi, this message translates to:
  /// **'Chặng {stage}. {kind}, khoảng {minutes} phút.'**
  String jaNextDetail(String stage, String kind, int minutes);

  /// Next Chinese step
  ///
  /// In vi, this message translates to:
  /// **'Bước {number}/5: {step}, khoảng {minutes} phút.'**
  String zhNextDetail(int number, String step, int minutes);

  /// Button from the end of a text to the next one
  ///
  /// In vi, this message translates to:
  /// **'Bài kế: {title}'**
  String zhNextText(String title);

  /// Button from the end of a step to the next one
  ///
  /// In vi, this message translates to:
  /// **'Bước {number}: {title}'**
  String zhNextStep(int number, String title);

  /// Above the chapter title
  ///
  /// In vi, this message translates to:
  /// **'Chương {number}'**
  String enChapter(int number);

  /// Skill without lessons
  ///
  /// In vi, this message translates to:
  /// **'Các bài của kỹ năng này đang được soạn.'**
  String get enSkillSoon;

  /// American pronunciation
  ///
  /// In vi, this message translates to:
  /// **'Mỹ'**
  String get enIpaUs;

  /// British pronunciation
  ///
  /// In vi, this message translates to:
  /// **'Anh'**
  String get enIpaUk;

  /// Above the stage title
  ///
  /// In vi, this message translates to:
  /// **'Chặng {number}'**
  String jaStage(int number);

  /// Switch for readings above kanji
  ///
  /// In vi, this message translates to:
  /// **'Furigana'**
  String get jaFurigana;

  /// Reading of a word or kana
  ///
  /// In vi, this message translates to:
  /// **'Cách đọc'**
  String get jaReading;

  /// Kanji reading
  ///
  /// In vi, this message translates to:
  /// **'Âm On'**
  String get jaOn;

  /// Kanji reading
  ///
  /// In vi, this message translates to:
  /// **'Âm Kun'**
  String get jaKun;

  /// Pitch accent number
  ///
  /// In vi, this message translates to:
  /// **'Trọng âm'**
  String get jaPitch;

  /// Politeness of a pattern
  ///
  /// In vi, this message translates to:
  /// **'Sắc thái'**
  String get jaPoliteness;

  /// Politeness
  ///
  /// In vi, this message translates to:
  /// **'Thân mật'**
  String get jaPlain;

  /// Politeness
  ///
  /// In vi, this message translates to:
  /// **'Lịch sự'**
  String get jaPolite;

  /// Politeness
  ///
  /// In vi, this message translates to:
  /// **'Tôn kính'**
  String get jaHonorific;

  /// Politeness
  ///
  /// In vi, this message translates to:
  /// **'Khiêm nhường'**
  String get jaHumble;

  /// Above the text title
  ///
  /// In vi, this message translates to:
  /// **'Bài khóa {number}, {minutes} phút'**
  String zhText(int number, int minutes);

  /// One of the five steps
  ///
  /// In vi, this message translates to:
  /// **'Bước {number}'**
  String zhStep(int number);

  /// Dialogue of a text
  ///
  /// In vi, this message translates to:
  /// **'Hội thoại'**
  String get zhDialogue;

  /// Switch for the translation of a dialogue
  ///
  /// In vi, this message translates to:
  /// **'Nghĩa'**
  String get zhMeaning;

  /// Character on the writing list
  ///
  /// In vi, this message translates to:
  /// **'Hán tự, cần viết'**
  String get zhHanziWrite;

  /// Character not on the writing list
  ///
  /// In vi, this message translates to:
  /// **'Hán tự, chỉ cần đọc'**
  String get zhHanziRead;

  /// Tag of content no teacher has reviewed
  ///
  /// In vi, this message translates to:
  /// **'Bản nháp'**
  String get studyDraft;

  /// Tag inside such a lesson
  ///
  /// In vi, this message translates to:
  /// **'Bản nháp, chưa có giáo viên duyệt'**
  String get studyDraftLesson;

  /// Kind of lesson
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra cuối cấp'**
  String get studyLevelTest;

  /// State of a lesson
  ///
  /// In vi, this message translates to:
  /// **'Còn khóa'**
  String get studyStateLocked;

  /// State of a lesson
  ///
  /// In vi, this message translates to:
  /// **'Chưa học'**
  String get studyStateOpen;

  /// State of a lesson
  ///
  /// In vi, this message translates to:
  /// **'Đang học dở'**
  String get studyStateInProgress;

  /// State of a lesson
  ///
  /// In vi, this message translates to:
  /// **'Đã xong'**
  String get studyStateDone;

  /// Under a lesson title
  ///
  /// In vi, this message translates to:
  /// **'{kind}, {minutes} phút. {state}'**
  String studyUnitNote(String kind, int minutes, String state);

  /// Under a locked lesson
  ///
  /// In vi, this message translates to:
  /// **'Cần học xong: {titles}'**
  String studyRequires(String titles);

  /// Chapter or stage without lessons
  ///
  /// In vi, this message translates to:
  /// **'Các bài của phần này đang được soạn.'**
  String get studySoon;

  /// Path without content
  ///
  /// In vi, this message translates to:
  /// **'Bài học đang được soạn'**
  String get studyEmptyTitle;

  /// Below studyEmptyTitle
  ///
  /// In vi, this message translates to:
  /// **'Các bài sẽ hiện ở đây khi giáo viên duyệt xong.'**
  String get studyEmptyBody;

  /// Lesson that no longer exists
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy bài này'**
  String get studyGoneTitle;

  /// Below studyGoneTitle
  ///
  /// In vi, this message translates to:
  /// **'Bài có thể đã được đổi hoặc gỡ xuống.'**
  String get studyGoneBody;

  /// Locked lesson opened by link
  ///
  /// In vi, this message translates to:
  /// **'Bài này còn khóa'**
  String get studyLockedTitle;

  /// Button
  ///
  /// In vi, this message translates to:
  /// **'Về lộ trình'**
  String get studyToRoadmap;

  /// Screen reader label of a progress bar
  ///
  /// In vi, this message translates to:
  /// **'Tiến độ'**
  String get studyProgress;

  /// Length of a lesson
  ///
  /// In vi, this message translates to:
  /// **'Khoảng {minutes} phút'**
  String studyMinutes(int minutes);

  /// Finished lessons that are only on this device
  ///
  /// In vi, this message translates to:
  /// **'{count} kết quả học đang chờ gửi. LangLoop sẽ gửi khi có mạng.'**
  String studyWaiting(int count);

  /// Starts a lesson
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu'**
  String get studyStart;

  /// Goes to the next step
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục'**
  String get studyContinue;

  /// Checks an answer
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra'**
  String get studyCheck;

  /// Part of a lesson with hints
  ///
  /// In vi, this message translates to:
  /// **'Luyện tập'**
  String get studyPractice;

  /// Part of a lesson that counts
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra'**
  String get studyQuiz;

  /// Before the test
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra cuối bài'**
  String get studyQuizTitle;

  /// Before the test
  ///
  /// In vi, this message translates to:
  /// **'Phần này không có gợi ý. Đúng từ {percent}% là hoàn thành bài.'**
  String studyQuizBody(int percent);

  /// Starts the test
  ///
  /// In vi, this message translates to:
  /// **'Làm bài'**
  String get studyQuizStart;

  /// Shown on the first step after coming back
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục từ chỗ bạn dừng lần trước.'**
  String get studyResumed;

  /// Close button
  ///
  /// In vi, this message translates to:
  /// **'Thoát bài'**
  String get studyLeave;

  /// Dialog title
  ///
  /// In vi, this message translates to:
  /// **'Thoát bài học?'**
  String get studyLeaveTitle;

  /// Dialog text
  ///
  /// In vi, this message translates to:
  /// **'Chỗ đang học đã được lưu. Lần sau bạn học tiếp từ đây.'**
  String get studyLeaveBody;

  /// Dialog action
  ///
  /// In vi, this message translates to:
  /// **'Thoát'**
  String get studyLeaveConfirm;

  /// Dialog cancel
  ///
  /// In vi, this message translates to:
  /// **'Học tiếp'**
  String get studyKeepGoing;

  /// Plays a recording
  ///
  /// In vi, this message translates to:
  /// **'Nghe'**
  String get studyListen;

  /// Plays the model of a speaking exercise
  ///
  /// In vi, this message translates to:
  /// **'Nghe mẫu'**
  String get studyListenModel;

  /// Shown in place of a recording
  ///
  /// In vi, this message translates to:
  /// **'Chưa có bản thu, bạn đọc tạm lời thoại.'**
  String get studyNoRecording;

  /// Speaking exercise without a recording
  ///
  /// In vi, this message translates to:
  /// **'Chưa có bản thu mẫu.'**
  String get studyNoModel;

  /// Empty gap
  ///
  /// In vi, this message translates to:
  /// **'Điền vào đây'**
  String get studyFillHint;

  /// Matching exercise
  ///
  /// In vi, this message translates to:
  /// **'Chọn một ô ở cột bên trái trước.'**
  String get studyMatchLeft;

  /// Matching exercise
  ///
  /// In vi, this message translates to:
  /// **'Giờ chọn nghĩa ở cột bên phải.'**
  String get studyMatchRight;

  /// Screen reader label of the ordered words
  ///
  /// In vi, this message translates to:
  /// **'Câu của bạn'**
  String get studyYourSentence;

  /// Button
  ///
  /// In vi, this message translates to:
  /// **'Xem gợi ý'**
  String get studyShowHint;

  /// Hint of an exercise
  ///
  /// In vi, this message translates to:
  /// **'Gợi ý: {hint}'**
  String studyHint(String hint);

  /// Verdict
  ///
  /// In vi, this message translates to:
  /// **'Đúng rồi'**
  String get studyCorrect;

  /// Verdict
  ///
  /// In vi, this message translates to:
  /// **'Chưa đúng'**
  String get studyIncorrect;

  /// The right answer
  ///
  /// In vi, this message translates to:
  /// **'Đáp án: {answer}'**
  String studyKey(String answer);

  /// In the review of wrong answers
  ///
  /// In vi, this message translates to:
  /// **'Bạn trả lời: {answer}'**
  String studyYourAnswer(String answer);

  /// Speaking exercise
  ///
  /// In vi, this message translates to:
  /// **'Nói to câu trên, rồi tự kiểm tra:'**
  String get studySayAloud;

  /// Handwriting exercise
  ///
  /// In vi, this message translates to:
  /// **'Viết chữ này ra giấy trước, rồi mở mẫu để so.'**
  String get studyWriteFirst;

  /// Handwriting exercise
  ///
  /// In vi, this message translates to:
  /// **'Xem chữ mẫu'**
  String get studyShowModel;

  /// Self-assessment
  ///
  /// In vi, this message translates to:
  /// **'Cần luyện thêm'**
  String get studyAgain;

  /// Self-assessment
  ///
  /// In vi, this message translates to:
  /// **'Tôi nói được'**
  String get studySaidIt;

  /// Self-assessment
  ///
  /// In vi, this message translates to:
  /// **'Tôi viết đúng'**
  String get studyWroteIt;

  /// Result
  ///
  /// In vi, this message translates to:
  /// **'Hoàn thành bài!'**
  String get studyPassed;

  /// Result below the pass mark
  ///
  /// In vi, this message translates to:
  /// **'Sắp được rồi'**
  String get studyAlmost;

  /// Result below the pass mark
  ///
  /// In vi, this message translates to:
  /// **'Bạn cần đúng từ {percent}% để hoàn thành bài. Xem lại câu sai rồi thử lại nhé.'**
  String studyAlmostBody(int percent);

  /// Result
  ///
  /// In vi, this message translates to:
  /// **'Đúng {correct}/{total}'**
  String studyScore(int correct, int total);

  /// Result
  ///
  /// In vi, this message translates to:
  /// **'Đang lưu kết quả…'**
  String get studySaving;

  /// Result
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu kết quả.'**
  String get studySaved;

  /// Result while offline
  ///
  /// In vi, this message translates to:
  /// **'Kết quả đã lưu trên máy này và sẽ được gửi khi có mạng.'**
  String get studySavedHere;

  /// Opens the wrong answers
  ///
  /// In vi, this message translates to:
  /// **'Xem lại {count} câu sai'**
  String studyReview(int count);

  /// Button
  ///
  /// In vi, this message translates to:
  /// **'Làm lại phần kiểm tra'**
  String get studyRetryQuiz;

  /// Button from the end of a lesson to the next one
  ///
  /// In vi, this message translates to:
  /// **'Học tiếp: {title}'**
  String studyNextLesson(String title);

  /// Kind of card
  ///
  /// In vi, this message translates to:
  /// **'Mẫu câu'**
  String get studyPattern;

  /// Noun, verb and so on
  ///
  /// In vi, this message translates to:
  /// **'Loại từ'**
  String get studyWordClass;

  /// Reading that Vietnamese learners know
  ///
  /// In vi, this message translates to:
  /// **'Hán Việt'**
  String get studyHanViet;

  /// Of a character
  ///
  /// In vi, this message translates to:
  /// **'Bộ thủ'**
  String get studyRadical;

  /// Of a character
  ///
  /// In vi, this message translates to:
  /// **'Số nét'**
  String get studyStrokes;

  /// Heading
  ///
  /// In vi, this message translates to:
  /// **'Lỗi hay gặp'**
  String get studyMistakes;

  /// Screen reader label
  ///
  /// In vi, this message translates to:
  /// **'Sai'**
  String get studyWrong;

  /// Screen reader label
  ///
  /// In vi, this message translates to:
  /// **'Đúng'**
  String get studyRight;

  /// Group title
  ///
  /// In vi, this message translates to:
  /// **'Học tập'**
  String get settingsStudy;

  /// Setting
  ///
  /// In vi, this message translates to:
  /// **'Hiệu ứng âm thanh'**
  String get settingsSoundEffects;

  /// Setting
  ///
  /// In vi, this message translates to:
  /// **'Tiếng báo khi trả lời đúng hoặc sai'**
  String get settingsSoundEffectsNote;

  /// Setting
  ///
  /// In vi, this message translates to:
  /// **'Tự phát âm thanh'**
  String get settingsAutoplay;

  /// Setting
  ///
  /// In vi, this message translates to:
  /// **'Phát bản thu ngay khi mở từ mới hoặc câu nghe'**
  String get settingsAutoplayNote;

  /// Card title while something is due
  ///
  /// In vi, this message translates to:
  /// **'Cần ôn hôm nay'**
  String get reviewDueTitle;

  /// Review of words and patterns
  ///
  /// In vi, this message translates to:
  /// **'Ôn tập'**
  String get reviewTitle;

  /// Starts the review
  ///
  /// In vi, this message translates to:
  /// **'Ôn ngay'**
  String get reviewNow;

  /// Due words
  ///
  /// In vi, this message translates to:
  /// **'{count} từ'**
  String reviewWords(int count);

  /// Due patterns
  ///
  /// In vi, this message translates to:
  /// **'{count} mẫu câu'**
  String reviewPatterns(int count);

  /// Nothing is due any more
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay bạn đã ôn xong.'**
  String get reviewAllDone;

  /// After reviewAllDone. when is whenToday, whenTomorrow or whenLater
  ///
  /// In vi, this message translates to:
  /// **'Thẻ kế tiếp {when}.'**
  String reviewNext(String when);

  /// Before anything is scheduled
  ///
  /// In vi, this message translates to:
  /// **'Học xong một bài thì từ và mẫu câu của bài vào lịch ôn.'**
  String get reviewIntro;

  /// Inside reviewNext and libraryNote
  ///
  /// In vi, this message translates to:
  /// **'hôm nay'**
  String get whenToday;

  /// Inside reviewNext and libraryNote
  ///
  /// In vi, this message translates to:
  /// **'ngày mai'**
  String get whenTomorrow;

  /// Inside reviewNext and libraryNote
  ///
  /// In vi, this message translates to:
  /// **'sau {interval}'**
  String whenLater(String interval);

  /// Time until a card comes back
  ///
  /// In vi, this message translates to:
  /// **'{count} ngày'**
  String intervalDays(int count);

  /// Time until a card comes back
  ///
  /// In vi, this message translates to:
  /// **'{count} tháng'**
  String intervalMonths(int count);

  /// Time until a card comes back
  ///
  /// In vi, this message translates to:
  /// **'{count} năm'**
  String intervalYears(int count);

  /// Memory strength 0 of 4
  ///
  /// In vi, this message translates to:
  /// **'Mới vào lịch ôn'**
  String get strengthNew;

  /// Memory strength 1 of 4
  ///
  /// In vi, this message translates to:
  /// **'Mới nhớ'**
  String get strengthLow;

  /// Memory strength 2 of 4
  ///
  /// In vi, this message translates to:
  /// **'Nhớ khá'**
  String get strengthFair;

  /// Memory strength 3 of 4
  ///
  /// In vi, this message translates to:
  /// **'Nhớ tốt'**
  String get strengthGood;

  /// Memory strength 4 of 4
  ///
  /// In vi, this message translates to:
  /// **'Nhớ lâu'**
  String get strengthLong;

  /// Memory strength and when to review
  ///
  /// In vi, this message translates to:
  /// **'{strength}. Ôn {when}.'**
  String libraryNote(String strength, String when);

  /// Search field
  ///
  /// In vi, this message translates to:
  /// **'Tìm từ'**
  String get librarySearchWords;

  /// Search field
  ///
  /// In vi, this message translates to:
  /// **'Tìm mẫu câu'**
  String get librarySearchPatterns;

  /// Button in the search field
  ///
  /// In vi, this message translates to:
  /// **'Xóa chữ đã gõ'**
  String get libraryClearSearch;

  /// Button when nothing is found
  ///
  /// In vi, this message translates to:
  /// **'Xóa bộ lọc'**
  String get libraryClear;

  /// Nothing is found
  ///
  /// In vi, this message translates to:
  /// **'Không thấy từ nào'**
  String get libraryNoWords;

  /// Nothing is found
  ///
  /// In vi, this message translates to:
  /// **'Không thấy mẫu câu nào'**
  String get libraryNoPatterns;

  /// Below libraryNoWords
  ///
  /// In vi, this message translates to:
  /// **'Bạn gõ không cần dấu, bằng tiếng Việt hoặc tiếng Anh đều được.'**
  String get enSearchHelp;

  /// Below libraryNoWords
  ///
  /// In vi, this message translates to:
  /// **'Bạn gõ không cần dấu, bằng tiếng Việt, Kana hoặc romaji đều được.'**
  String get jaSearchHelp;

  /// Below libraryNoWords
  ///
  /// In vi, this message translates to:
  /// **'Bạn gõ không cần dấu, bằng tiếng Việt, chữ Hán hoặc pinyin đều được.'**
  String get zhSearchHelp;

  /// Puts a word or pattern in the review schedule
  ///
  /// In vi, this message translates to:
  /// **'Lưu để ôn'**
  String get librarySave;

  /// Opens the lesson that teaches it
  ///
  /// In vi, this message translates to:
  /// **'Mở bài: {title}'**
  String libraryOpenLesson(String title);

  /// The lesson is still locked
  ///
  /// In vi, this message translates to:
  /// **'Có trong bài “{title}”, sẽ mở khi bạn học tới.'**
  String libraryLessonLocked(String title);

  /// Heading
  ///
  /// In vi, this message translates to:
  /// **'Từ liên quan'**
  String get libraryRelated;

  /// Switch for readings in the word list
  ///
  /// In vi, this message translates to:
  /// **'Phiên âm'**
  String get enIpa;

  /// Heading
  ///
  /// In vi, this message translates to:
  /// **'Kanji trong từ'**
  String get jaKanjiInWord;

  /// Heading
  ///
  /// In vi, this message translates to:
  /// **'Chữ trong từ'**
  String get zhHanziInWord;

  /// Result of practicing one pattern
  ///
  /// In vi, this message translates to:
  /// **'Bạn nắm được mẫu này rồi!'**
  String get practicePassed;

  /// Result below the pass mark
  ///
  /// In vi, this message translates to:
  /// **'Xem lại cách dùng rồi luyện thêm một lượt nhé.'**
  String get practiceAlmostBody;

  /// Result
  ///
  /// In vi, this message translates to:
  /// **'Mẫu này đã có trong lịch ôn.'**
  String get practiceScheduled;

  /// Result
  ///
  /// In vi, this message translates to:
  /// **'Đang đưa vào lịch ôn…'**
  String get practiceAdding;

  /// Result
  ///
  /// In vi, this message translates to:
  /// **'Mẫu này đã vào lịch ôn.'**
  String get practiceAdded;

  /// Result
  ///
  /// In vi, this message translates to:
  /// **'Chưa đưa được vào lịch ôn. Bạn bấm Lưu để ôn ở trang mẫu câu nhé.'**
  String get practiceNotAdded;

  /// Button
  ///
  /// In vi, this message translates to:
  /// **'Luyện lại'**
  String get practiceAgain;

  /// Button
  ///
  /// In vi, this message translates to:
  /// **'Về mẫu câu'**
  String get practiceBack;

  /// Pattern without exercises
  ///
  /// In vi, this message translates to:
  /// **'Chưa có câu luyện tập'**
  String get practiceEmptyTitle;

  /// Pattern without exercises
  ///
  /// In vi, this message translates to:
  /// **'Câu luyện của mẫu này đang được soạn.'**
  String get practiceEmptyBody;

  /// Above a card that is asked a second time
  ///
  /// In vi, this message translates to:
  /// **'Ôn lại thẻ vừa quên'**
  String get reviewRepeat;

  /// Turns the card
  ///
  /// In vi, this message translates to:
  /// **'Hiện đáp án'**
  String get reviewShowAnswer;

  /// Above the ratings
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã mở gợi ý, nên mức cao nhất là Khó.'**
  String get reviewHintUsed;

  /// Rating of a card
  ///
  /// In vi, this message translates to:
  /// **'Quên'**
  String get ratingAgain;

  /// Rating of a card
  ///
  /// In vi, this message translates to:
  /// **'Khó'**
  String get ratingHard;

  /// Rating of a card
  ///
  /// In vi, this message translates to:
  /// **'Nhớ'**
  String get ratingGood;

  /// Rating of a card
  ///
  /// In vi, this message translates to:
  /// **'Dễ'**
  String get ratingEasy;

  /// Rating of a repeated card
  ///
  /// In vi, this message translates to:
  /// **'Vẫn quên'**
  String get reviewStillForgot;

  /// Rating of a repeated card
  ///
  /// In vi, this message translates to:
  /// **'Đã nhớ'**
  String get reviewGotIt;

  /// More cards are due
  ///
  /// In vi, this message translates to:
  /// **'Xong một phiên ôn!'**
  String get reviewSessionDone;

  /// Result
  ///
  /// In vi, this message translates to:
  /// **'Nhớ ngay {count}/{total} thẻ'**
  String reviewRemembered(int count, int total);

  /// Starts the next session
  ///
  /// In vi, this message translates to:
  /// **'Ôn tiếp'**
  String get reviewMore;

  /// Leaves the review
  ///
  /// In vi, this message translates to:
  /// **'Xong'**
  String get reviewFinish;

  /// Question on a card
  ///
  /// In vi, this message translates to:
  /// **'Nghĩa là gì?'**
  String get reviewAskMeaning;

  /// Question on a card
  ///
  /// In vi, this message translates to:
  /// **'Đọc thế nào? Nghĩa là gì?'**
  String get reviewAskReading;

  /// Question on a card
  ///
  /// In vi, this message translates to:
  /// **'Công thức và cách dùng thế nào?'**
  String get enReviewAskPoint;

  /// Question on a card
  ///
  /// In vi, this message translates to:
  /// **'Nghĩa là gì? Ghép thế nào?'**
  String get jaReviewAskPoint;

  /// Button
  ///
  /// In vi, this message translates to:
  /// **'Gợi ý: hiện cách đọc'**
  String get jaReviewHint;

  /// Question on a card
  ///
  /// In vi, this message translates to:
  /// **'Dùng khi nào? Thứ tự từ ra sao?'**
  String get zhReviewAskPoint;

  /// Question on a card that is heard
  ///
  /// In vi, this message translates to:
  /// **'Từ này nghĩa là gì, mang thanh nào?'**
  String get zhReviewAskSound;

  /// Button
  ///
  /// In vi, this message translates to:
  /// **'Gợi ý: hiện pinyin'**
  String get zhReviewHintPinyin;

  /// Button
  ///
  /// In vi, this message translates to:
  /// **'Gợi ý: hiện chữ'**
  String get zhReviewHintHanzi;

  /// Result of handwriting
  ///
  /// In vi, this message translates to:
  /// **'{count}, thiếu nét {strokes}'**
  String jaCountMissing(String count, String strokes);

  /// Result of handwriting
  ///
  /// In vi, this message translates to:
  /// **'{count}, thừa {extra} nét'**
  String jaCountExtra(String count, int extra);

  /// Criterion of handwriting
  ///
  /// In vi, this message translates to:
  /// **'Thứ tự'**
  String get jaOrder;

  /// Result of handwriting
  ///
  /// In vi, this message translates to:
  /// **'Nét {strokes} chưa đúng lượt'**
  String jaOrderWrong(String strokes);

  /// Criterion of handwriting
  ///
  /// In vi, this message translates to:
  /// **'Hướng nét'**
  String get jaDirection;

  /// Result of handwriting
  ///
  /// In vi, this message translates to:
  /// **'Nét {strokes} ngược hướng'**
  String jaDirectionWrong(String strokes);

  /// Criterion of handwriting
  ///
  /// In vi, this message translates to:
  /// **'Hình dạng'**
  String get jaShape;

  /// Result of handwriting
  ///
  /// In vi, this message translates to:
  /// **'Giống mẫu'**
  String get jaShapeRight;

  /// Result of handwriting
  ///
  /// In vi, this message translates to:
  /// **'Nét {strokes} chưa giống'**
  String jaShapeWrong(String strokes);

  /// Result of handwriting
  ///
  /// In vi, this message translates to:
  /// **'Giống chữ {char} hơn'**
  String jaShapeOther(String char);

  /// Advice after writing
  ///
  /// In vi, this message translates to:
  /// **'Xem lại nét {stroke}, rồi viết đủ {total} nét.'**
  String jaAdviceMissing(int stroke, int total);

  /// Advice after writing
  ///
  /// In vi, this message translates to:
  /// **'Chữ này chỉ có {total} nét. Nhấc bút ít hơn nhé.'**
  String jaAdviceExtra(int total);

  /// Advice after writing
  ///
  /// In vi, this message translates to:
  /// **'Viết các nét theo số thứ tự trên chữ mẫu.'**
  String get jaAdviceOrder;

  /// Advice after writing
  ///
  /// In vi, this message translates to:
  /// **'Nét {stroke} bắt đầu từ đầu có đánh số.'**
  String jaAdviceDirection(int stroke);

  /// Advice after writing
  ///
  /// In vi, this message translates to:
  /// **'Đặt cạnh chữ {char} để thấy chỗ khác nhau.'**
  String jaAdviceOther(String char);

  /// Advice after writing
  ///
  /// In vi, this message translates to:
  /// **'Nhìn độ cong và độ dài của nét {stroke} trên chữ mẫu.'**
  String jaAdviceShape(int stroke);

  /// Advice after writing
  ///
  /// In vi, this message translates to:
  /// **'Nét {stroke} đặt hơi lệch. Chữ vẫn đạt.'**
  String jaAdviceOffset(int stroke);

  /// Verdict on handwriting
  ///
  /// In vi, this message translates to:
  /// **'Chưa đúng, thử lại nhé'**
  String get jaNotYet;

  /// Read out for a drawing
  ///
  /// In vi, this message translates to:
  /// **'Chữ {char} bạn viết'**
  String jaYours(String char);

  /// Below a drawing
  ///
  /// In vi, this message translates to:
  /// **'Chữ của bạn'**
  String get jaYourCharacter;

  /// Read out for a drawing
  ///
  /// In vi, this message translates to:
  /// **'Chữ mẫu {char}'**
  String jaModelOf(String char);

  /// Below a drawing
  ///
  /// In vi, this message translates to:
  /// **'Chữ mẫu'**
  String get jaModel;

  /// Below a drawing
  ///
  /// In vi, this message translates to:
  /// **'Chữ mẫu, xem nét {stroke}'**
  String jaModelStroke(int stroke);

  /// Switch
  ///
  /// In vi, this message translates to:
  /// **'Chồng hai chữ lên nhau'**
  String get jaOverlay;

  /// Read out for a drawing
  ///
  /// In vi, this message translates to:
  /// **'Chữ {char}, {count} nét, có số thứ tự nét'**
  String jaGlyphLabel(String char, int count);

  /// Read out for the canvas
  ///
  /// In vi, this message translates to:
  /// **'Ô viết chữ {name}, đã viết {count} nét'**
  String jaCanvasLabel(String name, int count);

  /// Button
  ///
  /// In vi, this message translates to:
  /// **'Phát'**
  String get jaPlay;

  /// Button
  ///
  /// In vi, this message translates to:
  /// **'Dừng'**
  String get jaPause;

  /// Button
  ///
  /// In vi, this message translates to:
  /// **'Từng nét'**
  String get jaStep;

  /// Switch
  ///
  /// In vi, this message translates to:
  /// **'Chậm'**
  String get jaSlow;

  /// State of a character
  ///
  /// In vi, this message translates to:
  /// **'Chưa học. Viết đúng chữ này một lần thì chữ vào lịch ôn.'**
  String get jaNotLearned;

  /// State of a character
  ///
  /// In vi, this message translates to:
  /// **'Đọc: {state}'**
  String jaReadState(String state);

  /// State of a character
  ///
  /// In vi, this message translates to:
  /// **'Viết: {state}'**
  String jaWriteState(String state);

  /// Credit
  ///
  /// In vi, this message translates to:
  /// **'Nét chữ: KanjiVG © Ulrich Apel, CC BY-SA 3.0.'**
  String get jaStrokeSource;

  /// Title
  ///
  /// In vi, this message translates to:
  /// **'Ôn chữ'**
  String get jaScriptReview;

  /// Characters to review by script
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay: {counts}'**
  String jaScriptDue(String counts);

  /// Review schedule
  ///
  /// In vi, this message translates to:
  /// **'Chưa có chữ cần ôn. Chữ kế tiếp {when}.'**
  String jaScriptNext(String when);

  /// Title
  ///
  /// In vi, this message translates to:
  /// **'Chưa có chữ cần ôn'**
  String get jaScriptNothing;

  /// Before the first review
  ///
  /// In vi, this message translates to:
  /// **'Học hoặc viết đúng chữ nào thì chữ đó vào lịch ôn.'**
  String get jaScriptReviewIntro;

  /// Button
  ///
  /// In vi, this message translates to:
  /// **'Tôi đã biết Kana, cho tôi làm bài kiểm tra ngắn'**
  String get jaKnowKana;

  /// Button
  ///
  /// In vi, this message translates to:
  /// **'Bảng chữ'**
  String get jaChart;

  /// Button
  ///
  /// In vi, this message translates to:
  /// **'Danh mục'**
  String get jaList;

  /// Progress
  ///
  /// In vi, this message translates to:
  /// **'Đã học {count}/{total} chữ cơ bản'**
  String jaLearnedBasic(int count, int total);

  /// Part of the chart
  ///
  /// In vi, this message translates to:
  /// **'46 chữ cơ bản'**
  String get jaGroupBasic;

  /// Part of the chart
  ///
  /// In vi, this message translates to:
  /// **'Biến âm'**
  String get jaGroupVoiced;

  /// Part of the chart
  ///
  /// In vi, this message translates to:
  /// **'Âm ghép'**
  String get jaGroupCombo;

  /// Part of the chart
  ///
  /// In vi, this message translates to:
  /// **'Âm từ mượn'**
  String get jaGroupLoanword;

  /// Switch
  ///
  /// In vi, this message translates to:
  /// **'Kèm Hiragana cùng âm'**
  String get jaPairs;

  /// Note on the chart
  ///
  /// In vi, this message translates to:
  /// **'Các âm này chỉ dùng để viết từ mượn. Dấu ー kéo dài nguyên âm đứng trước.'**
  String get jaLoanwordNote;

  /// Note on the chart
  ///
  /// In vi, this message translates to:
  /// **'Âm ghép là một chữ cột i đi với ゃ, ゅ hoặc ょ viết nhỏ, đọc liền một nhịp.'**
  String get jaComboNote;

  /// Above the first row
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu ở đây: {row}'**
  String jaStartHere(String row);

  /// Button
  ///
  /// In vi, this message translates to:
  /// **'Luyện viết hàng {row}'**
  String jaPracticeRow(String row);

  /// Button
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết'**
  String get jaDetail;

  /// Button
  ///
  /// In vi, this message translates to:
  /// **'Bảng {script}'**
  String jaBackToChart(String script);

  /// Button
  ///
  /// In vi, this message translates to:
  /// **'Danh sách Kanji'**
  String get jaBackToKanji;

  /// Heading
  ///
  /// In vi, this message translates to:
  /// **'Mẹo nhớ'**
  String get jaMnemonic;

  /// Heading
  ///
  /// In vi, this message translates to:
  /// **'Ghép từ hai chữ, chữ sau viết nhỏ hơn'**
  String get jaMadeOf;

  /// Heading
  ///
  /// In vi, this message translates to:
  /// **'Dễ nhầm với'**
  String get jaRivals;

  /// Button
  ///
  /// In vi, this message translates to:
  /// **'Luyện viết các chữ này liền nhau'**
  String get jaPracticeRivals;

  /// Heading
  ///
  /// In vi, this message translates to:
  /// **'Từ ví dụ'**
  String get jaExampleWords;

  /// Heading
  ///
  /// In vi, this message translates to:
  /// **'Từ mượn'**
  String get jaLoanwords;

  /// Heading
  ///
  /// In vi, this message translates to:
  /// **'{script} cùng âm'**
  String jaSameSound(String script);

  /// Note on a character
  ///
  /// In vi, this message translates to:
  /// **'Đọc như お (o). Chỉ dùng làm trợ từ, gõ bằng wo.'**
  String get jaNoteWo;

  /// Note on a character
  ///
  /// In vi, this message translates to:
  /// **'Khi làm trợ từ thì đọc là wa.'**
  String get jaNoteHa;

  /// Note on a character
  ///
  /// In vi, this message translates to:
  /// **'Khi làm trợ từ thì đọc là e.'**
  String get jaNoteHe;

  /// Note on a character
  ///
  /// In vi, this message translates to:
  /// **'Đọc như じ. Ít gặp hơn じ nhiều.'**
  String get jaNoteDi;

  /// Note on a character
  ///
  /// In vi, this message translates to:
  /// **'Đọc như ず. Ít gặp hơn ず nhiều.'**
  String get jaNoteDu;

  /// Note on the list
  ///
  /// In vi, this message translates to:
  /// **'Xếp cấp theo LangLoop, JLPT không công bố danh sách Kanji chính thức.'**
  String get jaKanjiLevelNote;

  /// Search field
  ///
  /// In vi, this message translates to:
  /// **'Tìm Kanji'**
  String get jaKanjiSearch;

  /// Empty search
  ///
  /// In vi, this message translates to:
  /// **'Không thấy Kanji nào. Bạn tìm được bằng nghĩa, âm Hán Việt, romaji hoặc chính chữ đó.'**
  String get jaKanjiNone;

  /// Grouping
  ///
  /// In vi, this message translates to:
  /// **'Theo bài'**
  String get jaByLesson;

  /// Grouping
  ///
  /// In vi, this message translates to:
  /// **'Theo bộ thủ'**
  String get jaByRadical;

  /// Heading
  ///
  /// In vi, this message translates to:
  /// **'Bộ {radical}'**
  String jaRadicalGroup(String radical);

  /// Button
  ///
  /// In vi, this message translates to:
  /// **'Luyện viết nhóm này'**
  String get jaPracticeGroup;

  /// A kanji without such a reading
  ///
  /// In vi, this message translates to:
  /// **'Không có'**
  String get jaNone;

  /// Label
  ///
  /// In vi, this message translates to:
  /// **'Cấp'**
  String get jaLevel;

  /// What to write
  ///
  /// In vi, this message translates to:
  /// **'Viết chữ {romaji}'**
  String jaWriteKana(String romaji);

  /// What to write
  ///
  /// In vi, this message translates to:
  /// **'Viết chữ {script} {romaji}'**
  String jaWriteScript(String script, String romaji);

  /// What to write
  ///
  /// In vi, this message translates to:
  /// **'Viết Kanji {hanViet}: {meaning}'**
  String jaWriteKanji(String hanViet, String meaning);

  /// Step of writing
  ///
  /// In vi, this message translates to:
  /// **'Xem nét'**
  String get jaStepWatch;

  /// Step of writing
  ///
  /// In vi, this message translates to:
  /// **'Tô theo'**
  String get jaStepTrace;

  /// Step of writing
  ///
  /// In vi, this message translates to:
  /// **'Tự viết'**
  String get jaStepWrite;

  /// Button
  ///
  /// In vi, this message translates to:
  /// **'Viết lại'**
  String get jaWriteAgain;

  /// Button
  ///
  /// In vi, this message translates to:
  /// **'Viết lại một lần'**
  String get jaOneMoreTry;

  /// Button
  ///
  /// In vi, this message translates to:
  /// **'Chữ kế tiếp'**
  String get jaNextCharacter;

  /// After several tries
  ///
  /// In vi, this message translates to:
  /// **'Chữ này khó đấy. Bạn tô lại theo nét mờ, hoặc sang chữ khác, hôm khác quay lại cũng được.'**
  String get jaTiring;

  /// Button
  ///
  /// In vi, this message translates to:
  /// **'Tô lại theo nét mờ'**
  String get jaTraceAgain;

  /// After tracing
  ///
  /// In vi, this message translates to:
  /// **'Tô xong rồi. Giờ thử viết mà không nhìn nét mờ.'**
  String get jaTraced;

  /// Progress
  ///
  /// In vi, this message translates to:
  /// **'Nét {index}/{total}'**
  String jaStrokeOf(int index, int total);

  /// Button
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tác'**
  String get jaUndo;

  /// Switch
  ///
  /// In vi, this message translates to:
  /// **'Hiện nét mờ'**
  String get jaGhost;

  /// Button
  ///
  /// In vi, this message translates to:
  /// **'Gợi ý nét'**
  String get jaHintStroke;

  /// Switch
  ///
  /// In vi, this message translates to:
  /// **'Lưới'**
  String get jaGrid;

  /// Button
  ///
  /// In vi, this message translates to:
  /// **'Bỏ qua'**
  String get jaSkip;

  /// Button
  ///
  /// In vi, this message translates to:
  /// **'Không viết được lúc này'**
  String get jaCannotWrite;

  /// After tracing
  ///
  /// In vi, this message translates to:
  /// **'Đó là nét {traced}. Tô nét {wanted} trước nhé.'**
  String jaSlipOrder(int traced, int wanted);

  /// After tracing
  ///
  /// In vi, this message translates to:
  /// **'Tô sát nét mờ số {wanted} hơn một chút.'**
  String jaSlipFar(int wanted);

  /// Without stroke data
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được nét mẫu. Bạn cứ viết theo chữ bên dưới rồi tự so, LangLoop không chấm.'**
  String get jaStrokesFailed;

  /// Without stroke data
  ///
  /// In vi, this message translates to:
  /// **'Chữ này chưa có nét mẫu. Bạn cứ viết theo chữ bên dưới rồi tự so, LangLoop không chấm.'**
  String get jaStrokesMissing;

  /// Without stroke data
  ///
  /// In vi, this message translates to:
  /// **'Chưa tải được nét mẫu nên chưa chấm được chữ này. Chữ vẫn nằm trong lịch ôn.'**
  String get jaReviewNoStrokes;

  /// Title
  ///
  /// In vi, this message translates to:
  /// **'Xong lượt luyện viết!'**
  String get jaPracticeDone;

  /// Result
  ///
  /// In vi, this message translates to:
  /// **'Viết đúng {count}/{total} chữ'**
  String jaWroteRight(int count, int total);

  /// Result
  ///
  /// In vi, this message translates to:
  /// **'Các chữ viết đúng đã vào lịch ôn đọc và viết, bắt đầu từ ngày mai.'**
  String get jaScheduled;

  /// Heading
  ///
  /// In vi, this message translates to:
  /// **'Nên viết lại'**
  String get jaRewriteTitle;

  /// Button
  ///
  /// In vi, this message translates to:
  /// **'Viết lại {count} chữ'**
  String jaRewrite(int count);

  /// Button after a lesson
  ///
  /// In vi, this message translates to:
  /// **'Luyện viết {count} chữ vừa học'**
  String jaWriteLearned(int count);

  /// Question
  ///
  /// In vi, this message translates to:
  /// **'Đọc là gì?'**
  String get jaAskKana;

  /// Question
  ///
  /// In vi, this message translates to:
  /// **'Âm Hán Việt và nghĩa là gì?'**
  String get jaAskKanji;

  /// Title
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã biết Kana?'**
  String get jaTestTitle;

  /// Before the test
  ///
  /// In vi, this message translates to:
  /// **'Đọc {count} chữ, nửa Hiragana, nửa Katakana. Đúng từ 18 chữ là bỏ qua được chặng Kana. Chưa đạt cũng không sao, bạn học từ hàng đầu tiên.'**
  String jaTestIntro(int count);

  /// Button
  ///
  /// In vi, this message translates to:
  /// **'Tôi không biết chữ này'**
  String get jaTestUnknown;

  /// Title
  ///
  /// In vi, this message translates to:
  /// **'Bạn đọc tốt Kana rồi!'**
  String get jaTestPassed;

  /// Result
  ///
  /// In vi, this message translates to:
  /// **'Chặng Kana đã được tính là xong. Các chữ cơ bản sẽ vào lịch ôn dần trong bốn tuần để bạn không quên.'**
  String get jaTestPassedBody;

  /// Title
  ///
  /// In vi, this message translates to:
  /// **'Mình học Kana thêm một chút nhé'**
  String get jaTestFailed;

  /// Result
  ///
  /// In vi, this message translates to:
  /// **'Bạn cần đúng từ 18 chữ để bỏ qua chặng Kana. Lần sau đề sẽ khác.'**
  String get jaTestFailedBody;

  /// Button
  ///
  /// In vi, this message translates to:
  /// **'Làm lại với đề khác'**
  String get jaTestAgain;

  /// Button
  ///
  /// In vi, this message translates to:
  /// **'Mở bảng Hiragana'**
  String get jaOpenHiragana;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ja', 'vi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ja':
      return AppLocalizationsJa();
    case 'vi':
      return AppLocalizationsVi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
