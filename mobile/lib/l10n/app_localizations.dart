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

  /// Bottom-nav label for the Study tab (pick language → topics)
  ///
  /// In vi, this message translates to:
  /// **'Học'**
  String get navStudy;

  /// Bottom-nav label for the Chat tab
  ///
  /// In vi, this message translates to:
  /// **'Trò chuyện'**
  String get navChat;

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

  /// Settings category: notifications (study reminders)
  ///
  /// In vi, this message translates to:
  /// **'Thông báo'**
  String get settingsNotifications;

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

  /// Settings section header grouping language + theme tiles
  ///
  /// In vi, this message translates to:
  /// **'Giao diện & ngôn ngữ'**
  String get settingsSectionAppearanceLanguage;

  /// Settings section header grouping privacy/terms/rate tiles
  ///
  /// In vi, this message translates to:
  /// **'Khác'**
  String get settingsSectionOther;

  /// Language row label inside the settings list (the dedicated screen still uses settingsLanguage as its title)
  ///
  /// In vi, this message translates to:
  /// **'Ngôn ngữ'**
  String get settingsLanguageRow;

  /// Dark-mode switch label
  ///
  /// In vi, this message translates to:
  /// **'Chế độ tối'**
  String get settingsDarkMode;

  /// Dark-mode switch helper text
  ///
  /// In vi, this message translates to:
  /// **'Sử dụng giao diện tối'**
  String get settingsDarkModeSubtitle;

  /// Tile that opens the reminders screen
  ///
  /// In vi, this message translates to:
  /// **'Cài đặt thông báo'**
  String get settingsNotificationSettings;

  /// Subtitle for the notification-settings tile
  ///
  /// In vi, this message translates to:
  /// **'Nhắc nhở học tập hằng ngày'**
  String get settingsNotificationSettingsSubtitle;

  /// Email-summary switch label
  ///
  /// In vi, this message translates to:
  /// **'Email tổng kết'**
  String get settingsEmailSummary;

  /// Email-summary switch helper text
  ///
  /// In vi, this message translates to:
  /// **'Nhận email tổng kết tiến độ học'**
  String get settingsEmailSummarySubtitle;

  /// Tile that opens the privacy-policy page
  ///
  /// In vi, this message translates to:
  /// **'Chính sách bảo mật'**
  String get settingsPrivacyPolicy;

  /// Tile that opens the terms-of-service page
  ///
  /// In vi, this message translates to:
  /// **'Điều khoản dịch vụ'**
  String get settingsTermsOfService;

  /// Tile that prompts the user to rate the app
  ///
  /// In vi, this message translates to:
  /// **'Đánh giá ứng dụng'**
  String get settingsRateApp;

  /// Explanatory text on the display-language screen
  ///
  /// In vi, this message translates to:
  /// **'Chọn ngôn ngữ hiển thị của ứng dụng. Nội dung bài học không bị ảnh hưởng.'**
  String get languageSettingsDescription;

  /// Profile screen title
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ'**
  String get profileTitle;

  /// Chip on the profile screen showing the auth provider
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập bằng {provider}'**
  String profileSignedInWith(String provider);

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

  /// Profile stat label: daily streak
  ///
  /// In vi, this message translates to:
  /// **'Chuỗi ngày'**
  String get profileStreakLabel;

  /// Profile stat label: lifetime XP
  ///
  /// In vi, this message translates to:
  /// **'Tổng XP'**
  String get profileTotalXpLabel;

  /// Profile stat label: lessons completed
  ///
  /// In vi, this message translates to:
  /// **'Bài học'**
  String get profileLessonsLabel;

  /// Verified badge on the profile header card
  ///
  /// In vi, this message translates to:
  /// **'Đã xác minh'**
  String get profileVerified;

  /// Profile section title: account options
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản'**
  String get profileSectionAccount;

  /// Profile section title: other options (help, privacy)
  ///
  /// In vi, this message translates to:
  /// **'Khác'**
  String get profileSectionOther;

  /// Profile option: edit profile
  ///
  /// In vi, this message translates to:
  /// **'Chỉnh sửa hồ sơ'**
  String get profileEditProfile;

  /// Subtitle for the edit-profile option
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật thông tin cá nhân của bạn'**
  String get profileEditProfileSubtitle;

  /// Profile option: change password
  ///
  /// In vi, this message translates to:
  /// **'Đổi mật khẩu'**
  String get profileChangePassword;

  /// Subtitle for the change-password option
  ///
  /// In vi, this message translates to:
  /// **'Bảo mật tài khoản của bạn'**
  String get profileChangePasswordSubtitle;

  /// Profile option: courses list
  ///
  /// In vi, this message translates to:
  /// **'Danh sách khóa học'**
  String get profileCoursesList;

  /// Subtitle for the courses-list option
  ///
  /// In vi, this message translates to:
  /// **'Quản lý các khóa học của bạn'**
  String get profileCoursesListSubtitle;

  /// Profile option: help and support
  ///
  /// In vi, this message translates to:
  /// **'Trợ giúp & Hỗ trợ'**
  String get profileHelpSupport;

  /// Profile option: privacy policy
  ///
  /// In vi, this message translates to:
  /// **'Chính sách bảo mật'**
  String get profilePrivacyPolicy;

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

  /// Display-name field placeholder
  ///
  /// In vi, this message translates to:
  /// **'Nhập tên hiển thị'**
  String get editProfileNameHint;

  /// Avatar-URL field label on the edit-profile screen
  ///
  /// In vi, this message translates to:
  /// **'Ảnh đại diện (URL)'**
  String get editProfilePhotoLabel;

  /// Avatar-URL field placeholder
  ///
  /// In vi, this message translates to:
  /// **'Dán đường dẫn ảnh'**
  String get editProfilePhotoHint;

  /// Gender field label on the edit-profile screen
  ///
  /// In vi, this message translates to:
  /// **'Giới tính'**
  String get editProfileGenderLabel;

  /// Gender choice: male
  ///
  /// In vi, this message translates to:
  /// **'Nam'**
  String get editProfileGenderMale;

  /// Gender choice: female
  ///
  /// In vi, this message translates to:
  /// **'Nữ'**
  String get editProfileGenderFemale;

  /// Gender choice: other / prefer not to say
  ///
  /// In vi, this message translates to:
  /// **'Khác'**
  String get editProfileGenderOther;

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

  /// Tooltip of the bell
  ///
  /// In vi, this message translates to:
  /// **'Thông báo'**
  String get homeNotifications;

  /// Shown when the bell is tapped
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thông báo mới.'**
  String get homeNoNotifications;

  /// Home greeting for a signed-in user
  ///
  /// In vi, this message translates to:
  /// **'Chào {name}! Hôm nay bạn muốn học gì?'**
  String homeGreeting(String name);

  /// Home greeting without a name
  ///
  /// In vi, this message translates to:
  /// **'Chào bạn! Hôm nay bạn muốn học gì?'**
  String get homeGreetingGuest;

  /// Hero button
  ///
  /// In vi, this message translates to:
  /// **'Luyện tập ngay'**
  String get homePractise;

  /// Language section title
  ///
  /// In vi, this message translates to:
  /// **'Chọn ngôn ngữ'**
  String get homeChooseLanguage;

  /// Learning path card title
  ///
  /// In vi, this message translates to:
  /// **'Lộ trình học'**
  String get homePath;

  /// Learning path card subtitle
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục hành trình {language}'**
  String homePathSubtitle(String language);

  /// Skills section title
  ///
  /// In vi, this message translates to:
  /// **'Kỹ năng'**
  String get homeSkills;

  /// Skills section title with the language
  ///
  /// In vi, this message translates to:
  /// **'Kỹ năng · {language}'**
  String homeSkillsFor(String language);

  /// Shown before a language is chosen
  ///
  /// In vi, this message translates to:
  /// **'Chọn một ngôn ngữ phía trên để bắt đầu học.'**
  String get homeChooseLanguageHint;

  /// Skill card action
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu'**
  String get homeStart;

  /// Skill description
  ///
  /// In vi, this message translates to:
  /// **'Cấu trúc và quy tắc'**
  String get skillGrammarHint;

  /// Skill description
  ///
  /// In vi, this message translates to:
  /// **'Mở rộng từ vựng'**
  String get skillVocabularyHint;

  /// Skill description
  ///
  /// In vi, this message translates to:
  /// **'Luyện nghe và nói'**
  String get skillListeningSpeakingHint;

  /// Skill description
  ///
  /// In vi, this message translates to:
  /// **'Đọc hiểu văn bản'**
  String get skillReadingHint;

  /// Skill description
  ///
  /// In vi, this message translates to:
  /// **'Luyện viết và chữ'**
  String get skillWritingHint;

  /// No description provided for @registerAgeConfirm.
  ///
  /// In vi, this message translates to:
  /// **'Tôi đủ 16 tuổi'**
  String get registerAgeConfirm;

  /// No description provided for @registerAcceptTerms.
  ///
  /// In vi, this message translates to:
  /// **'Tôi đồng ý Điều khoản và Chính sách quyền riêng tư'**
  String get registerAcceptTerms;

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
