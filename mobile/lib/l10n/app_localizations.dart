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

  /// Opens the stroke order animation
  ///
  /// In vi, this message translates to:
  /// **'Thứ tự nét'**
  String get writingStrokeOrder;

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

  /// Language center before there are lessons
  ///
  /// In vi, this message translates to:
  /// **'Mục tiêu {minutes} phút mỗi ngày. Bài học đầu tiên đang được soạn và sẽ hiện ở đây.'**
  String centerFirstLesson(int minutes);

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

  /// English home link
  ///
  /// In vi, this message translates to:
  /// **'Mở kỹ năng'**
  String get enSkillsOpen;

  /// English skill
  ///
  /// In vi, this message translates to:
  /// **'Hội thoại ngắn, nghe lại và đổi tốc độ'**
  String get enListeningAbout;

  /// English skill
  ///
  /// In vi, this message translates to:
  /// **'Ghi âm rồi so với giọng mẫu'**
  String get enSpeakingAbout;

  /// English skill
  ///
  /// In vi, this message translates to:
  /// **'Chạm vào từ để tra nghĩa'**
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

  /// Replays the stroke order
  ///
  /// In vi, this message translates to:
  /// **'Xem lại'**
  String get writingReplay;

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

  /// Kanji list title
  ///
  /// In vi, this message translates to:
  /// **'Học Hán tự'**
  String get kanjiTitle;

  /// Title of one kanji
  ///
  /// In vi, this message translates to:
  /// **'Hán tự · {glyph}'**
  String kanjiDetailTitle(String glyph);

  /// Kanji list error
  ///
  /// In vi, this message translates to:
  /// **'Không tải được Hán tự.'**
  String get kanjiLoadError;

  /// Reading label
  ///
  /// In vi, this message translates to:
  /// **'Âm Hán Việt'**
  String get kanjiHanViet;

  /// Reading label
  ///
  /// In vi, this message translates to:
  /// **'Âm On (音読み)'**
  String get kanjiOnyomi;

  /// Reading label
  ///
  /// In vi, this message translates to:
  /// **'Âm Kun (訓読み)'**
  String get kanjiKunyomi;

  /// Heading of the example word
  ///
  /// In vi, this message translates to:
  /// **'Ví dụ'**
  String get kanjiExample;

  /// Opens the writing practice
  ///
  /// In vi, this message translates to:
  /// **'Luyện viết chữ này'**
  String get kanjiPractice;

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
