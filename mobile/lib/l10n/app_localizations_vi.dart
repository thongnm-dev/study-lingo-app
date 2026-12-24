// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get appTitle => 'LangLoop';

  @override
  String get navLessons => 'Tổng quan';

  @override
  String get navStudy => 'Học';

  @override
  String get navChat => 'Trò chuyện';

  @override
  String get navProfile => 'Hồ sơ';

  @override
  String get studyTitle => 'Học';

  @override
  String get studyPickLanguagePrompt =>
      'Chọn ngôn ngữ bạn muốn học để bắt đầu một chủ đề.';

  @override
  String get studyChooseTopicHint => 'Chọn một kỹ năng để xem các chủ đề.';

  @override
  String get studyChangeLanguage => 'Đổi ngôn ngữ';

  @override
  String get studyTopicsEmpty => 'Chưa có chủ đề nào cho ngôn ngữ này.';

  @override
  String get studyTopicsError => 'Không tải được chủ đề.';

  @override
  String get studyLessonsEmpty => 'Chưa có bài học trong chủ đề này.';

  @override
  String get studyLessonsError => 'Không tải được bài học.';

  @override
  String studyLessonCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bài học',
      one: '1 bài học',
    );
    return '$_temp0';
  }

  @override
  String studyLessonQuestionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count câu hỏi',
      one: '1 câu hỏi',
    );
    return '$_temp0';
  }

  @override
  String get chatTitle => 'Trò chuyện';

  @override
  String get chatComingSoonTitle => 'Sắp ra mắt';

  @override
  String get chatComingSoonSubtitle =>
      'Trò chuyện luyện ngôn ngữ sẽ có mặt trong bản cập nhật tiếp theo.';

  @override
  String get comingSoon => 'Sắp ra mắt';

  @override
  String get settingsTitle => 'Cài đặt';

  @override
  String get settingsPersonal => 'Cá nhân';

  @override
  String get settingsNotifications => 'Thông báo';

  @override
  String get settingsCourses => 'Khóa học';

  @override
  String get settingsLanguage => 'Ngôn ngữ hiển thị';

  @override
  String get settingsPrivacy => 'Quyền riêng tư';

  @override
  String get settingsLogout => 'Đăng xuất';

  @override
  String get settingsSectionAppearanceLanguage => 'Giao diện & ngôn ngữ';

  @override
  String get settingsSectionOther => 'Khác';

  @override
  String get settingsLanguageRow => 'Ngôn ngữ';

  @override
  String get settingsDarkMode => 'Chế độ tối';

  @override
  String get settingsDarkModeSubtitle => 'Sử dụng giao diện tối';

  @override
  String get settingsNotificationSettings => 'Cài đặt thông báo';

  @override
  String get settingsNotificationSettingsSubtitle =>
      'Nhắc nhở học tập hằng ngày';

  @override
  String get settingsEmailSummary => 'Email tổng kết';

  @override
  String get settingsEmailSummarySubtitle => 'Nhận email tổng kết tiến độ học';

  @override
  String get settingsPrivacyPolicy => 'Chính sách bảo mật';

  @override
  String get settingsTermsOfService => 'Điều khoản dịch vụ';

  @override
  String get settingsRateApp => 'Đánh giá ứng dụng';

  @override
  String get languageSettingsDescription =>
      'Chọn ngôn ngữ hiển thị của ứng dụng. Nội dung bài học không bị ảnh hưởng.';

  @override
  String get profileTitle => 'Hồ sơ';

  @override
  String profileSignedInWith(String provider) {
    return 'Đăng nhập bằng $provider';
  }

  @override
  String get vocabularyTitle => 'Từ vựng';

  @override
  String get vocabularyAllLevels => 'Tất cả';

  @override
  String get vocabularyEmpty => 'Chưa có từ nào cho bộ lọc này.';

  @override
  String get vocabularyError => 'Đã xảy ra lỗi';

  @override
  String vocabularyStudyingChip(String language) {
    return 'Đang học: $language';
  }

  @override
  String get learningLanguageEnglish => 'Tiếng Anh';

  @override
  String get learningLanguageJapanese => 'Tiếng Nhật';

  @override
  String get profileStreakLabel => 'Chuỗi ngày';

  @override
  String get profileTotalXpLabel => 'Tổng XP';

  @override
  String get profileLessonsLabel => 'Bài học';

  @override
  String get profileVerified => 'Đã xác minh';

  @override
  String get profileSectionAccount => 'Tài khoản';

  @override
  String get profileSectionOther => 'Khác';

  @override
  String get profileEditProfile => 'Chỉnh sửa hồ sơ';

  @override
  String get profileEditProfileSubtitle => 'Cập nhật thông tin cá nhân của bạn';

  @override
  String get profileChangePassword => 'Đổi mật khẩu';

  @override
  String get profileChangePasswordSubtitle => 'Bảo mật tài khoản của bạn';

  @override
  String get profileCoursesList => 'Danh sách khóa học';

  @override
  String get profileCoursesListSubtitle => 'Quản lý các khóa học của bạn';

  @override
  String get profileHelpSupport => 'Trợ giúp & Hỗ trợ';

  @override
  String get profilePrivacyPolicy => 'Chính sách bảo mật';

  @override
  String get profileLogoutConfirm => 'Bạn có chắc chắn muốn đăng xuất?';

  @override
  String get dialogCancel => 'Hủy';

  @override
  String get retry => 'Thử lại';

  @override
  String get unsavedChangesTitle => 'Bỏ thay đổi?';

  @override
  String get unsavedChangesMessage =>
      'Bạn có thay đổi chưa lưu. Bạn có chắc muốn thoát?';

  @override
  String get unsavedChangesKeepEditing => 'Tiếp tục chỉnh sửa';

  @override
  String get unsavedChangesLeave => 'Thoát';

  @override
  String get editProfileTitle => 'Chỉnh sửa hồ sơ';

  @override
  String get editProfileNameLabel => 'Tên hiển thị';

  @override
  String get editProfileNameHint => 'Nhập tên hiển thị';

  @override
  String get editProfilePhotoLabel => 'Ảnh đại diện (URL)';

  @override
  String get editProfilePhotoHint => 'Dán đường dẫn ảnh';

  @override
  String get editProfileGenderLabel => 'Giới tính';

  @override
  String get editProfileGenderMale => 'Nam';

  @override
  String get editProfileGenderFemale => 'Nữ';

  @override
  String get editProfileGenderOther => 'Khác';

  @override
  String get editProfileSave => 'Lưu thay đổi';

  @override
  String get editProfileSaved => 'Đã lưu hồ sơ';

  @override
  String get writingTitle => 'Luyện viết';

  @override
  String writingProgress(int index, int total) {
    return 'Chữ $index/$total';
  }

  @override
  String get writingStrokeOrder => 'Thứ tự nét';

  @override
  String get writingClear => 'Xóa';

  @override
  String get writingCheck => 'Kiểm tra';

  @override
  String get writingNext => 'Tiếp';

  @override
  String get writingFinish => 'Hoàn thành';

  @override
  String get writingAccepted => 'Viết đúng rồi';

  @override
  String get writingTryAgain => 'Cần sửa một chút';

  @override
  String writingIssueMissing(String strokes) {
    return 'Còn thiếu nét số $strokes';
  }

  @override
  String writingIssueExtra(String strokes) {
    return 'Nét thứ $strokes bị thừa';
  }

  @override
  String writingIssueOrder(String written, String expected) {
    return 'Nét bạn viết thứ $written phải là nét số $expected';
  }

  @override
  String writingIssueReversed(String strokes) {
    return 'Nét thứ $strokes viết ngược hướng';
  }

  @override
  String writingIssueShape(String strokes) {
    return 'Nét thứ $strokes chưa giống mẫu';
  }

  @override
  String writingIssueLookalike(String char) {
    return 'Chữ này giống chữ $char hơn';
  }

  @override
  String writingIssueOffset(String strokes) {
    return 'Nét thứ $strokes hơi lệch vị trí';
  }

  @override
  String get contentComingSoon => 'Phần này chưa có nội dung';

  @override
  String get homeNotifications => 'Thông báo';

  @override
  String get homeNoNotifications => 'Chưa có thông báo mới.';

  @override
  String homeGreeting(String name) {
    return 'Chào $name! Hôm nay bạn muốn học gì?';
  }

  @override
  String get homeGreetingGuest => 'Chào bạn! Hôm nay bạn muốn học gì?';

  @override
  String get homePractise => 'Luyện tập ngay';

  @override
  String get homeChooseLanguage => 'Chọn ngôn ngữ';

  @override
  String get homePath => 'Lộ trình học';

  @override
  String homePathSubtitle(String language) {
    return 'Tiếp tục hành trình $language';
  }

  @override
  String get homeSkills => 'Kỹ năng';

  @override
  String homeSkillsFor(String language) {
    return 'Kỹ năng · $language';
  }

  @override
  String get homeChooseLanguageHint =>
      'Chọn một ngôn ngữ phía trên để bắt đầu học.';

  @override
  String get homeStart => 'Bắt đầu';

  @override
  String get skillGrammarHint => 'Cấu trúc và quy tắc';

  @override
  String get skillVocabularyHint => 'Mở rộng từ vựng';

  @override
  String get skillListeningSpeakingHint => 'Luyện nghe và nói';

  @override
  String get skillReadingHint => 'Đọc hiểu văn bản';

  @override
  String get skillWritingHint => 'Luyện viết và chữ';

  @override
  String get registerAgeConfirm => 'Tôi đủ 16 tuổi';

  @override
  String get registerAcceptTerms =>
      'Tôi đồng ý Điều khoản và Chính sách quyền riêng tư';

  @override
  String get verifyEmailTitle => 'Xác minh email';

  @override
  String verifyEmailBody(String email) {
    return 'Nhập mã 6 số đã gửi tới $email.';
  }

  @override
  String get verifyEmailResend => 'Gửi lại mã';

  @override
  String get verifyEmailChange => 'Đổi email';
}
