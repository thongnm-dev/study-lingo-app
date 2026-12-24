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
  String get settingsCourses => 'Khóa học';

  @override
  String get settingsLanguage => 'Ngôn ngữ hiển thị';

  @override
  String get settingsPrivacy => 'Quyền riêng tư';

  @override
  String get settingsLogout => 'Đăng xuất';

  @override
  String get settingsSectionOther => 'Khác';

  @override
  String get settingsPrivacyPolicy => 'Chính sách quyền riêng tư';

  @override
  String get settingsTermsOfService => 'Điều khoản dịch vụ';

  @override
  String get profileTitle => 'Hồ sơ';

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
  String get profileVerified => 'Đã xác minh';

  @override
  String get profileEditProfile => 'Chỉnh sửa hồ sơ';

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
  String get registerAgeConfirm => 'Tôi đủ 16 tuổi';

  @override
  String registerAcceptTerms(String terms, String privacy) {
    return 'Tôi đồng ý $terms và $privacy';
  }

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

  @override
  String get navRewards => 'Thành tích';

  @override
  String get navCenterHome => 'Trang chủ';

  @override
  String get navMore => 'Thêm';

  @override
  String get navBackToOverview => 'Về Tổng quan';

  @override
  String get navSwitchLanguage => 'Đổi ngôn ngữ đang học';

  @override
  String get learningLanguageChinese => 'Tiếng Trung';

  @override
  String get buildingTitle => 'Phần này đang được xây';

  @override
  String get rewardsBuilding =>
      'XP, chuỗi ngày và nhiệm vụ sẽ hiện ở đây khi bạn học bài đầu tiên.';

  @override
  String get welcomeTitle =>
      'Học tiếng Anh, Nhật, Trung theo cách của từng ngôn ngữ';

  @override
  String get welcomeStructureTitle => 'Ba ngôn ngữ, ba cách học riêng';

  @override
  String get welcomeStructureBody =>
      'Tiếng Anh cân bằng bốn kỹ năng, tiếng Nhật bắt đầu từ chữ viết, tiếng Trung bắt đầu từ thanh điệu.';

  @override
  String get welcomeShortTitle => 'Học ngắn, ôn đúng lúc';

  @override
  String get welcomeShortBody => 'Chọn 5, 10 hoặc 20 phút mỗi ngày.';

  @override
  String get welcomeVietnameseTitle => 'Giải thích bằng tiếng Việt';

  @override
  String get welcomeVietnameseBody =>
      'Kanji và Hán tự có âm Hán Việt để dễ nhớ.';

  @override
  String get welcomeStart => 'Bắt đầu';

  @override
  String get welcomeHaveAccount => 'Tôi đã có tài khoản';

  @override
  String get chooseLanguageTitle => 'Bạn muốn học ngôn ngữ nào?';

  @override
  String get chooseLanguageLater => 'Bạn có thể thêm ngôn ngữ khác sau.';

  @override
  String get chooseLanguageSkip => 'Để sau';

  @override
  String get chooseLanguageContinue => 'Tiếp tục';

  @override
  String get studyingTag => 'Đang học';

  @override
  String get pitchEnglish => 'Từ A1, cân bằng 4 kỹ năng';

  @override
  String get pitchJapanese => 'Từ bảng chữ, hướng tới JLPT';

  @override
  String get pitchChinese => 'Từ thanh điệu, hướng tới HSK';

  @override
  String goalTitle(String language) {
    return 'Mục tiêu: $language';
  }

  @override
  String get goalReason => 'Vì sao bạn học?';

  @override
  String get reasonTravel => 'Du lịch';

  @override
  String get reasonWork => 'Công việc';

  @override
  String get reasonExam => 'Thi';

  @override
  String get reasonHobby => 'Sở thích';

  @override
  String get goalMinutes => 'Mỗi ngày bạn học bao lâu?';

  @override
  String goalMinutesOption(int minutes) {
    return '$minutes phút';
  }

  @override
  String get goalStart => 'Bạn đã biết gì chưa?';

  @override
  String get goalStartNew => 'Mới bắt đầu, học từ Hiragana';

  @override
  String get goalStartKana => 'Tôi đã biết Kana';

  @override
  String goalLevelNote(String level) {
    return 'Bạn bắt đầu ở cấp $level. Các cấp cao hơn sẽ mở khi có bài học.';
  }

  @override
  String get goalSave => 'Lưu mục tiêu';

  @override
  String get goalEnter => 'Vào học';

  @override
  String get goalChange => 'Đổi mục tiêu';

  @override
  String overviewGreeting(String name, int minutes) {
    return 'Chào $name! Hôm nay mình học $minutes phút nhé.';
  }

  @override
  String overviewGoalTotal(int count) {
    return 'Tổng mục tiêu của $count ngôn ngữ bạn đang học.';
  }

  @override
  String get overviewEmptyTitle => 'Bạn muốn bắt đầu với ngôn ngữ nào?';

  @override
  String get overviewEmptyBody => 'Mỗi ngôn ngữ có lộ trình và cách học riêng.';

  @override
  String get overviewChooseLanguage => 'Chọn ngôn ngữ';

  @override
  String get addLanguage => 'Thêm ngôn ngữ';

  @override
  String enrollmentSummary(String level, int minutes) {
    return 'Cấp $level, $minutes phút mỗi ngày';
  }

  @override
  String get enrollmentHidden => 'Đang ẩn, mục tiêu vẫn được giữ';

  @override
  String centerHeadline(String language, String level) {
    return '$language, cấp $level';
  }

  @override
  String centerFirstLesson(int minutes) {
    return 'Mục tiêu $minutes phút mỗi ngày. Bài học đầu tiên đang được soạn và sẽ hiện ở đây.';
  }

  @override
  String get levelHere => 'Bắt đầu ở đây';

  @override
  String get levelKnown => 'Đã biết';

  @override
  String get levelAfterKana => 'Sau Kana';

  @override
  String get levelSoon => 'Sắp có';

  @override
  String get sectionRoadmap => 'Lộ trình';

  @override
  String get sectionSkills => 'Kỹ năng';

  @override
  String get sectionGrammar => 'Ngữ pháp';

  @override
  String get sectionVocabulary => 'Từ vựng';

  @override
  String get skillListening => 'Nghe';

  @override
  String get skillSpeaking => 'Nói';

  @override
  String get skillReading => 'Đọc';

  @override
  String get skillWriting => 'Viết';

  @override
  String get enSkillsTitle => 'Bốn kỹ năng';

  @override
  String get enSkillsOpen => 'Mở kỹ năng';

  @override
  String get enListeningAbout => 'Hội thoại ngắn, nghe lại và đổi tốc độ';

  @override
  String get enSpeakingAbout => 'Ghi âm rồi so với giọng mẫu';

  @override
  String get enReadingAbout => 'Chạm vào từ để tra nghĩa';

  @override
  String get enWritingAbout => 'Sắp xếp và dựng câu';

  @override
  String get enLevels => 'Lộ trình CEFR';

  @override
  String get enRoadmapAbout =>
      'Lộ trình A1 chia theo chương, mỗi chương là một tình huống thật như chào hỏi hay đi mua sắm.';

  @override
  String get enSkillsAbout =>
      'Luyện riêng nghe, nói, đọc, viết và xem kỹ năng nào đang chậm hơn.';

  @override
  String get enGrammarAbout =>
      'Tra và học từng điểm ngữ pháp mà không cần đi theo lộ trình.';

  @override
  String get enVocabularyAbout =>
      'Từ theo cấp và theo bài, có phiên âm, ví dụ và lịch ôn.';

  @override
  String get jaScriptGroup => 'Chữ viết';

  @override
  String get jaScriptHouse => 'Nhà chữ viết';

  @override
  String get jaHiraganaAbout => '46 chữ cơ bản, học đầu tiên';

  @override
  String get jaKatakanaAbout => '46 chữ, dùng cho từ mượn';

  @override
  String get jaKanjiAbout => 'Nghĩa, âm On, âm Kun và luyện viết';

  @override
  String get jaLevels => 'Đường lên JLPT';

  @override
  String get jaRoadmapAbout =>
      'Bắt đầu từ chặng Kana, rồi lên N5 theo từng mục tiêu.';

  @override
  String get jaGrammarAbout =>
      'Từng mẫu câu N5, có cách ghép và ví dụ kèm furigana.';

  @override
  String get jaVocabularyAbout =>
      'Từ N5 theo bài, có cách đọc, ví dụ và lịch ôn.';

  @override
  String get cjkSkillsAbout => 'Luyện nghe, nói, đọc và viết câu.';

  @override
  String get zhSoundGroup => 'Âm và Chữ';

  @override
  String get zhSoundAbout => 'Lối vào Pinyin, bốn thanh và Hán tự.';

  @override
  String get zhTonesTitle => 'Tai nghe thanh điệu';

  @override
  String get zhTonesIntro => 'Cùng âm “ma”, đổi thanh là đổi nghĩa.';

  @override
  String get zhTonesOpen => 'Mở phần 4 thanh';

  @override
  String zhTone(int number) {
    return 'Thanh $number';
  }

  @override
  String get zhTone1 => 'ngang, cao';

  @override
  String get zhTone2 => 'đi lên';

  @override
  String get zhTone3 => 'thấp, xuống rồi lên';

  @override
  String get zhTone4 => 'đi xuống';

  @override
  String get zhLevels => 'Lộ trình HSK';

  @override
  String get zhRoadmapAbout =>
      'Lộ trình HSK 1 theo bài khóa. Mỗi bài có 5 bước: nghe, từ mới, mẫu câu, Hán tự, nói lại.';

  @override
  String get zhPinyin => 'Pinyin';

  @override
  String get zhPinyinAbout =>
      'Bảng thanh mẫu, vận mẫu và các âm tiết, nghe được đủ các thanh có thật.';

  @override
  String get zhTones => '4 thanh';

  @override
  String get zhTonesAbout =>
      'Luyện tai phân biệt bốn thanh, ưu tiên cặp thanh bạn hay nhầm.';

  @override
  String get zhHanzi => 'Hán tự';

  @override
  String get zhHanziAbout => 'Tập viết 10 chữ đầu tiên theo đúng thứ tự nét.';

  @override
  String get zhVocabularyAbout =>
      'Từ HSK 1 theo bài khóa, có pinyin, ví dụ và lịch ôn.';

  @override
  String get zhGrammarAbout => 'Từng mẫu câu HSK 1, so sánh với tiếng Việt.';

  @override
  String get settingsAccount => 'Tài khoản';

  @override
  String get settingsSecurity => 'Mật khẩu và thiết bị';

  @override
  String get settingsTimezone => 'Múi giờ';

  @override
  String settingsTimezoneNote(String timezone) {
    return '$timezone, dùng để tính ngày học';
  }

  @override
  String settingsTimezoneUse(String timezone) {
    return 'Đổi sang $timezone';
  }

  @override
  String get settingsDisplay => 'Hiển thị';

  @override
  String get settingsTheme => 'Giao diện';

  @override
  String get themeSystem => 'Theo thiết bị';

  @override
  String get themeLight => 'Sáng';

  @override
  String get themeDark => 'Tối';

  @override
  String get settingsTextSize => 'Cỡ chữ';

  @override
  String get textMedium => 'Vừa';

  @override
  String get textLarge => 'Lớn';

  @override
  String get textXlarge => 'Rất lớn';

  @override
  String get settingsReduceMotion => 'Giảm chuyển động';

  @override
  String get settingsMyLanguages => 'Ngôn ngữ của tôi';

  @override
  String get languageHide => 'Ẩn';

  @override
  String get languageShow => 'Hiện lại';

  @override
  String languageHideTitle(String language) {
    return 'Ẩn $language?';
  }

  @override
  String languageHideBody(String language) {
    return '$language sẽ không hiện ở Tổng quan. Tiến độ và mục tiêu vẫn được giữ.';
  }

  @override
  String get languageHideCancel => 'Giữ lại';

  @override
  String get passwordCurrent => 'Mật khẩu hiện tại';

  @override
  String get passwordNew => 'Mật khẩu mới (ít nhất 8 ký tự)';

  @override
  String get passwordShow => 'Hiện mật khẩu';

  @override
  String get passwordHide => 'Ẩn mật khẩu';

  @override
  String get passwordChanged =>
      'Đã đổi mật khẩu. Các thiết bị khác đã được đăng xuất.';

  @override
  String get devicesTitle => 'Thiết bị đang đăng nhập';

  @override
  String get deviceWeb => 'Trình duyệt Web';

  @override
  String get deviceIos => 'App trên iPhone, iPad';

  @override
  String get deviceAndroid => 'App trên Android';

  @override
  String get deviceCurrent => 'Thiết bị này';

  @override
  String deviceDates(String created, String seen) {
    return 'Đăng nhập $created\nDùng gần nhất $seen';
  }

  @override
  String get passwordSave => 'Đổi mật khẩu';

  @override
  String get loading => 'Đang tải';

  @override
  String writingStrokeCount(int count) {
    return '$count nét';
  }

  @override
  String get writingReplay => 'Xem lại';

  @override
  String get writingNotChecked =>
      'Chữ này chưa có chấm nét, bạn tô theo mẫu nhé.';

  @override
  String get legalPending =>
      'Nội dung đang được soạn và sẽ hiện ở đây trước khi LangLoop mở cho người dùng.';

  @override
  String get fieldEmail => 'Email';

  @override
  String get fieldEmailHint => 'vidu@email.com';

  @override
  String get fieldEmailInvalid => 'Email chưa đúng, ví dụ: ten@email.com';

  @override
  String get fieldPassword => 'Mật khẩu';

  @override
  String get fieldPasswordHint => 'Nhập mật khẩu';

  @override
  String get fieldPasswordRule => 'Ít nhất 8 ký tự';

  @override
  String get fieldPasswordConfirm => 'Xác nhận mật khẩu';

  @override
  String get fieldPasswordConfirmHint => 'Nhập lại mật khẩu';

  @override
  String get fieldPasswordMismatch => 'Mật khẩu không khớp';

  @override
  String get fieldCode => 'Mã xác nhận';

  @override
  String get authSignIn => 'Đăng nhập';

  @override
  String get authSignUp => 'Đăng ký';

  @override
  String get authCreateAccount => 'Tạo tài khoản';

  @override
  String get authNoAccount => 'Chưa có tài khoản?';

  @override
  String get authHaveAccount => 'Đã có tài khoản?';

  @override
  String get authFailed => 'Có lỗi xảy ra, bạn thử lại nhé.';

  @override
  String get forgotLink => 'Quên mật khẩu?';

  @override
  String get forgotTitle => 'Khôi phục mật khẩu';

  @override
  String get forgotRequestBody =>
      'Nhập email của bạn. Chúng tôi sẽ gửi một mã gồm 6 chữ số để xác minh đó là bạn.';

  @override
  String get forgotSend => 'Gửi mã xác nhận';

  @override
  String get forgotCodeTitle => 'Nhập mã xác nhận';

  @override
  String forgotCodeBody(String email) {
    return 'Nếu $email có tài khoản, bạn sẽ nhận được thư chứa mã gồm 6 chữ số.';
  }

  @override
  String get forgotConfirm => 'Xác nhận';

  @override
  String get forgotResetTitle => 'Đặt lại mật khẩu';

  @override
  String get forgotResetBody => 'Tạo mật khẩu mới cho tài khoản của bạn.';

  @override
  String get forgotNewPassword => 'Mật khẩu mới';

  @override
  String get forgotDoneTitle => 'Đổi mật khẩu thành công!';

  @override
  String get forgotDoneBody =>
      'Mật khẩu của bạn đã được cập nhật. Hãy đăng nhập bằng mật khẩu mới.';

  @override
  String get forgotBackToSignIn => 'Quay lại đăng nhập';

  @override
  String get goalName => 'Mình gọi bạn là gì? (có thể bỏ qua)';

  @override
  String overviewGreetingNoName(int minutes) {
    return 'Chào bạn! Hôm nay mình học $minutes phút nhé.';
  }

  @override
  String get kanjiTitle => 'Học Hán tự';

  @override
  String kanjiDetailTitle(String glyph) {
    return 'Hán tự · $glyph';
  }

  @override
  String get kanjiLoadError => 'Không tải được Hán tự.';

  @override
  String get kanjiHanViet => 'Âm Hán Việt';

  @override
  String get kanjiOnyomi => 'Âm On (音読み)';

  @override
  String get kanjiKunyomi => 'Âm Kun (訓読み)';

  @override
  String get kanjiExample => 'Ví dụ';

  @override
  String get kanjiPractice => 'Luyện viết chữ này';

  @override
  String get notFoundTitle => 'Không tìm thấy trang này';

  @override
  String get notFoundBody => 'Trang có thể đã đổi chỗ hoặc liên kết bị sai.';

  @override
  String get notFoundAction => 'Về Tổng quan';

  @override
  String get deviceSignOutTitle => 'Đăng xuất thiết bị này?';

  @override
  String deviceSignOutBody(String device) {
    return '$device sẽ phải đăng nhập lại để học tiếp.';
  }
}
