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
  String get enListeningAbout => 'Hội thoại ngắn theo tình huống';

  @override
  String get enSpeakingAbout => 'Nghe mẫu rồi nói theo';

  @override
  String get enReadingAbout => 'Đoạn ngắn với từ đã học';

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

  @override
  String get centerLoading => 'Đang tìm bài cho bạn…';

  @override
  String get centerLoadFailed => 'Chưa tải được bài học';

  @override
  String get centerAllDone => 'Bạn đã học hết bài hiện có';

  @override
  String get centerAllDoneBody =>
      'Bài mới sẽ hiện ở đây. Trong lúc chờ, bạn mở lộ trình để ôn lại.';

  @override
  String get centerNoLessons => 'Bài học đầu tiên đang được soạn';

  @override
  String get centerNoLessonsBody =>
      'Bài sẽ hiện ở đây khi giáo viên duyệt xong.';

  @override
  String get centerStart => 'Bắt đầu học';

  @override
  String get centerContinue => 'Học tiếp';

  @override
  String get centerOpenRoadmap => 'Mở lộ trình';

  @override
  String levelProgress(int percent) {
    return 'Xong $percent%';
  }

  @override
  String enNextDetail(String chapter, String kind, int minutes) {
    return '$chapter. $kind, khoảng $minutes phút.';
  }

  @override
  String jaNextDetail(String stage, String kind, int minutes) {
    return 'Chặng $stage. $kind, khoảng $minutes phút.';
  }

  @override
  String zhNextDetail(int number, String step, int minutes) {
    return 'Bước $number/5: $step, khoảng $minutes phút.';
  }

  @override
  String zhNextText(String title) {
    return 'Bài kế: $title';
  }

  @override
  String zhNextStep(int number, String title) {
    return 'Bước $number: $title';
  }

  @override
  String enChapter(int number) {
    return 'Chương $number';
  }

  @override
  String get enSkillSoon => 'Các bài của kỹ năng này đang được soạn.';

  @override
  String get enIpaUs => 'Mỹ';

  @override
  String get enIpaUk => 'Anh';

  @override
  String jaStage(int number) {
    return 'Chặng $number';
  }

  @override
  String get jaFurigana => 'Furigana';

  @override
  String get jaReading => 'Cách đọc';

  @override
  String get jaOn => 'Âm On';

  @override
  String get jaKun => 'Âm Kun';

  @override
  String get jaPitch => 'Trọng âm';

  @override
  String get jaPoliteness => 'Sắc thái';

  @override
  String get jaPlain => 'Thân mật';

  @override
  String get jaPolite => 'Lịch sự';

  @override
  String get jaHonorific => 'Tôn kính';

  @override
  String get jaHumble => 'Khiêm nhường';

  @override
  String zhText(int number, int minutes) {
    return 'Bài khóa $number, $minutes phút';
  }

  @override
  String zhStep(int number) {
    return 'Bước $number';
  }

  @override
  String get zhDialogue => 'Hội thoại';

  @override
  String get zhMeaning => 'Nghĩa';

  @override
  String get zhHanziWrite => 'Hán tự, cần viết';

  @override
  String get zhHanziRead => 'Hán tự, chỉ cần đọc';

  @override
  String get studyDraft => 'Bản nháp';

  @override
  String get studyDraftLesson => 'Bản nháp, chưa có giáo viên duyệt';

  @override
  String get studyLevelTest => 'Kiểm tra cuối cấp';

  @override
  String get studyStateLocked => 'Còn khóa';

  @override
  String get studyStateOpen => 'Chưa học';

  @override
  String get studyStateInProgress => 'Đang học dở';

  @override
  String get studyStateDone => 'Đã xong';

  @override
  String studyUnitNote(String kind, int minutes, String state) {
    return '$kind, $minutes phút. $state';
  }

  @override
  String studyRequires(String titles) {
    return 'Cần học xong: $titles';
  }

  @override
  String get studySoon => 'Các bài của phần này đang được soạn.';

  @override
  String get studyEmptyTitle => 'Bài học đang được soạn';

  @override
  String get studyEmptyBody =>
      'Các bài sẽ hiện ở đây khi giáo viên duyệt xong.';

  @override
  String get studyGoneTitle => 'Không tìm thấy bài này';

  @override
  String get studyGoneBody => 'Bài có thể đã được đổi hoặc gỡ xuống.';

  @override
  String get studyLockedTitle => 'Bài này còn khóa';

  @override
  String get studyToRoadmap => 'Về lộ trình';

  @override
  String get studyProgress => 'Tiến độ';

  @override
  String studyMinutes(int minutes) {
    return 'Khoảng $minutes phút';
  }

  @override
  String studyWaiting(int count) {
    return '$count kết quả học đang chờ gửi. LangLoop sẽ gửi khi có mạng.';
  }

  @override
  String get studyStart => 'Bắt đầu';

  @override
  String get studyContinue => 'Tiếp tục';

  @override
  String get studyCheck => 'Kiểm tra';

  @override
  String get studyPractice => 'Luyện tập';

  @override
  String get studyQuiz => 'Kiểm tra';

  @override
  String get studyQuizTitle => 'Kiểm tra cuối bài';

  @override
  String studyQuizBody(int percent) {
    return 'Phần này không có gợi ý. Đúng từ $percent% là hoàn thành bài.';
  }

  @override
  String get studyQuizStart => 'Làm bài';

  @override
  String get studyResumed => 'Tiếp tục từ chỗ bạn dừng lần trước.';

  @override
  String get studyLeave => 'Thoát bài';

  @override
  String get studyLeaveTitle => 'Thoát bài học?';

  @override
  String get studyLeaveBody =>
      'Chỗ đang học đã được lưu. Lần sau bạn học tiếp từ đây.';

  @override
  String get studyLeaveConfirm => 'Thoát';

  @override
  String get studyKeepGoing => 'Học tiếp';

  @override
  String get studyListen => 'Nghe';

  @override
  String get studyListenModel => 'Nghe mẫu';

  @override
  String get studyNoRecording => 'Chưa có bản thu, bạn đọc tạm lời thoại.';

  @override
  String get studyNoModel => 'Chưa có bản thu mẫu.';

  @override
  String get studyFillHint => 'Điền vào đây';

  @override
  String get studyMatchLeft => 'Chọn một ô ở cột bên trái trước.';

  @override
  String get studyMatchRight => 'Giờ chọn nghĩa ở cột bên phải.';

  @override
  String get studyYourSentence => 'Câu của bạn';

  @override
  String get studyShowHint => 'Xem gợi ý';

  @override
  String studyHint(String hint) {
    return 'Gợi ý: $hint';
  }

  @override
  String get studyCorrect => 'Đúng rồi';

  @override
  String get studyIncorrect => 'Chưa đúng';

  @override
  String studyKey(String answer) {
    return 'Đáp án: $answer';
  }

  @override
  String studyYourAnswer(String answer) {
    return 'Bạn trả lời: $answer';
  }

  @override
  String get studySayAloud => 'Nói to câu trên, rồi tự kiểm tra:';

  @override
  String get studyWriteFirst => 'Viết chữ này ra giấy trước, rồi mở mẫu để so.';

  @override
  String get studyShowModel => 'Xem chữ mẫu';

  @override
  String get studyAgain => 'Cần luyện thêm';

  @override
  String get studySaidIt => 'Tôi nói được';

  @override
  String get studyWroteIt => 'Tôi viết đúng';

  @override
  String get studyPassed => 'Hoàn thành bài!';

  @override
  String get studyAlmost => 'Sắp được rồi';

  @override
  String studyAlmostBody(int percent) {
    return 'Bạn cần đúng từ $percent% để hoàn thành bài. Xem lại câu sai rồi thử lại nhé.';
  }

  @override
  String studyScore(int correct, int total) {
    return 'Đúng $correct/$total';
  }

  @override
  String get studySaving => 'Đang lưu kết quả…';

  @override
  String get studySaved => 'Đã lưu kết quả.';

  @override
  String get studySavedHere =>
      'Kết quả đã lưu trên máy này và sẽ được gửi khi có mạng.';

  @override
  String studyReview(int count) {
    return 'Xem lại $count câu sai';
  }

  @override
  String get studyRetryQuiz => 'Làm lại phần kiểm tra';

  @override
  String studyNextLesson(String title) {
    return 'Học tiếp: $title';
  }

  @override
  String get studyPattern => 'Mẫu câu';

  @override
  String get studyWordClass => 'Loại từ';

  @override
  String get studyHanViet => 'Hán Việt';

  @override
  String get studyRadical => 'Bộ thủ';

  @override
  String get studyStrokes => 'Số nét';

  @override
  String get studyMistakes => 'Lỗi hay gặp';

  @override
  String get studyWrong => 'Sai';

  @override
  String get studyRight => 'Đúng';

  @override
  String get settingsStudy => 'Học tập';

  @override
  String get settingsSoundEffects => 'Hiệu ứng âm thanh';

  @override
  String get settingsSoundEffectsNote => 'Tiếng báo khi trả lời đúng hoặc sai';

  @override
  String get settingsAutoplay => 'Tự phát âm thanh';

  @override
  String get settingsAutoplayNote =>
      'Phát bản thu ngay khi mở từ mới hoặc câu nghe';

  @override
  String get reviewDueTitle => 'Cần ôn hôm nay';

  @override
  String get reviewTitle => 'Ôn tập';

  @override
  String get reviewNow => 'Ôn ngay';

  @override
  String reviewWords(int count) {
    return '$count từ';
  }

  @override
  String reviewPatterns(int count) {
    return '$count mẫu câu';
  }

  @override
  String get reviewAllDone => 'Hôm nay bạn đã ôn xong.';

  @override
  String reviewNext(String when) {
    return 'Thẻ kế tiếp $when.';
  }

  @override
  String get reviewIntro =>
      'Học xong một bài thì từ và mẫu câu của bài vào lịch ôn.';

  @override
  String get whenToday => 'hôm nay';

  @override
  String get whenTomorrow => 'ngày mai';

  @override
  String whenLater(String interval) {
    return 'sau $interval';
  }

  @override
  String intervalDays(int count) {
    return '$count ngày';
  }

  @override
  String intervalMonths(int count) {
    return '$count tháng';
  }

  @override
  String intervalYears(int count) {
    return '$count năm';
  }

  @override
  String get strengthNew => 'Mới vào lịch ôn';

  @override
  String get strengthLow => 'Mới nhớ';

  @override
  String get strengthFair => 'Nhớ khá';

  @override
  String get strengthGood => 'Nhớ tốt';

  @override
  String get strengthLong => 'Nhớ lâu';

  @override
  String libraryNote(String strength, String when) {
    return '$strength. Ôn $when.';
  }

  @override
  String get librarySearchWords => 'Tìm từ';

  @override
  String get librarySearchPatterns => 'Tìm mẫu câu';

  @override
  String get libraryClearSearch => 'Xóa chữ đã gõ';

  @override
  String get libraryClear => 'Xóa bộ lọc';

  @override
  String get libraryNoWords => 'Không thấy từ nào';

  @override
  String get libraryNoPatterns => 'Không thấy mẫu câu nào';

  @override
  String get enSearchHelp =>
      'Bạn gõ không cần dấu, bằng tiếng Việt hoặc tiếng Anh đều được.';

  @override
  String get jaSearchHelp =>
      'Bạn gõ không cần dấu, bằng tiếng Việt, Kana hoặc romaji đều được.';

  @override
  String get zhSearchHelp =>
      'Bạn gõ không cần dấu, bằng tiếng Việt, chữ Hán hoặc pinyin đều được.';

  @override
  String get librarySave => 'Lưu để ôn';

  @override
  String libraryOpenLesson(String title) {
    return 'Mở bài: $title';
  }

  @override
  String libraryLessonLocked(String title) {
    return 'Có trong bài “$title”, sẽ mở khi bạn học tới.';
  }

  @override
  String get libraryRelated => 'Từ liên quan';

  @override
  String get enIpa => 'Phiên âm';

  @override
  String get jaKanjiInWord => 'Kanji trong từ';

  @override
  String get zhHanziInWord => 'Chữ trong từ';

  @override
  String get practicePassed => 'Bạn nắm được mẫu này rồi!';

  @override
  String get practiceAlmostBody =>
      'Xem lại cách dùng rồi luyện thêm một lượt nhé.';

  @override
  String get practiceScheduled => 'Mẫu này đã có trong lịch ôn.';

  @override
  String get practiceAdding => 'Đang đưa vào lịch ôn…';

  @override
  String get practiceAdded => 'Mẫu này đã vào lịch ôn.';

  @override
  String get practiceNotAdded =>
      'Chưa đưa được vào lịch ôn. Bạn bấm Lưu để ôn ở trang mẫu câu nhé.';

  @override
  String get practiceAgain => 'Luyện lại';

  @override
  String get practiceBack => 'Về mẫu câu';

  @override
  String get practiceEmptyTitle => 'Chưa có câu luyện tập';

  @override
  String get practiceEmptyBody => 'Câu luyện của mẫu này đang được soạn.';

  @override
  String get reviewRepeat => 'Ôn lại thẻ vừa quên';

  @override
  String get reviewShowAnswer => 'Hiện đáp án';

  @override
  String get reviewHintUsed => 'Bạn đã mở gợi ý, nên mức cao nhất là Khó.';

  @override
  String get ratingAgain => 'Quên';

  @override
  String get ratingHard => 'Khó';

  @override
  String get ratingGood => 'Nhớ';

  @override
  String get ratingEasy => 'Dễ';

  @override
  String get reviewStillForgot => 'Vẫn quên';

  @override
  String get reviewGotIt => 'Đã nhớ';

  @override
  String get reviewSessionDone => 'Xong một phiên ôn!';

  @override
  String reviewRemembered(int count, int total) {
    return 'Nhớ ngay $count/$total thẻ';
  }

  @override
  String get reviewMore => 'Ôn tiếp';

  @override
  String get reviewFinish => 'Xong';

  @override
  String get reviewAskMeaning => 'Nghĩa là gì?';

  @override
  String get reviewAskReading => 'Đọc thế nào? Nghĩa là gì?';

  @override
  String get enReviewAskPoint => 'Công thức và cách dùng thế nào?';

  @override
  String get jaReviewAskPoint => 'Nghĩa là gì? Ghép thế nào?';

  @override
  String get jaReviewHint => 'Gợi ý: hiện cách đọc';

  @override
  String get zhReviewAskPoint => 'Dùng khi nào? Thứ tự từ ra sao?';

  @override
  String get zhReviewAskSound => 'Từ này nghĩa là gì, mang thanh nào?';

  @override
  String get zhReviewHintPinyin => 'Gợi ý: hiện pinyin';

  @override
  String get zhReviewHintHanzi => 'Gợi ý: hiện chữ';

  @override
  String jaCountMissing(String count, String strokes) {
    return '$count, thiếu nét $strokes';
  }

  @override
  String jaCountExtra(String count, int extra) {
    return '$count, thừa $extra nét';
  }

  @override
  String get jaOrder => 'Thứ tự';

  @override
  String jaOrderWrong(String strokes) {
    return 'Nét $strokes chưa đúng lượt';
  }

  @override
  String get jaDirection => 'Hướng nét';

  @override
  String jaDirectionWrong(String strokes) {
    return 'Nét $strokes ngược hướng';
  }

  @override
  String get jaShape => 'Hình dạng';

  @override
  String get jaShapeRight => 'Giống mẫu';

  @override
  String jaShapeWrong(String strokes) {
    return 'Nét $strokes chưa giống';
  }

  @override
  String jaShapeOther(String char) {
    return 'Giống chữ $char hơn';
  }

  @override
  String jaAdviceMissing(int stroke, int total) {
    return 'Xem lại nét $stroke, rồi viết đủ $total nét.';
  }

  @override
  String jaAdviceExtra(int total) {
    return 'Chữ này chỉ có $total nét. Nhấc bút ít hơn nhé.';
  }

  @override
  String get jaAdviceOrder => 'Viết các nét theo số thứ tự trên chữ mẫu.';

  @override
  String jaAdviceDirection(int stroke) {
    return 'Nét $stroke bắt đầu từ đầu có đánh số.';
  }

  @override
  String jaAdviceOther(String char) {
    return 'Đặt cạnh chữ $char để thấy chỗ khác nhau.';
  }

  @override
  String jaAdviceShape(int stroke) {
    return 'Nhìn độ cong và độ dài của nét $stroke trên chữ mẫu.';
  }

  @override
  String jaAdviceOffset(int stroke) {
    return 'Nét $stroke đặt hơi lệch. Chữ vẫn đạt.';
  }

  @override
  String get jaNotYet => 'Chưa đúng, thử lại nhé';

  @override
  String jaYours(String char) {
    return 'Chữ $char bạn viết';
  }

  @override
  String get jaYourCharacter => 'Chữ của bạn';

  @override
  String jaModelOf(String char) {
    return 'Chữ mẫu $char';
  }

  @override
  String get jaModel => 'Chữ mẫu';

  @override
  String jaModelStroke(int stroke) {
    return 'Chữ mẫu, xem nét $stroke';
  }

  @override
  String get jaOverlay => 'Chồng hai chữ lên nhau';

  @override
  String jaGlyphLabel(String char, int count) {
    return 'Chữ $char, $count nét, có số thứ tự nét';
  }

  @override
  String jaCanvasLabel(String name, int count) {
    return 'Ô viết chữ $name, đã viết $count nét';
  }

  @override
  String get jaPlay => 'Phát';

  @override
  String get jaPause => 'Dừng';

  @override
  String get jaStep => 'Từng nét';

  @override
  String get jaSlow => 'Chậm';

  @override
  String get jaNotLearned =>
      'Chưa học. Viết đúng chữ này một lần thì chữ vào lịch ôn.';

  @override
  String jaReadState(String state) {
    return 'Đọc: $state';
  }

  @override
  String jaWriteState(String state) {
    return 'Viết: $state';
  }

  @override
  String get jaStrokeSource => 'Nét chữ: KanjiVG © Ulrich Apel, CC BY-SA 3.0.';

  @override
  String get jaScriptReview => 'Ôn chữ';

  @override
  String jaScriptDue(String counts) {
    return 'Hôm nay: $counts';
  }

  @override
  String jaScriptNext(String when) {
    return 'Chưa có chữ cần ôn. Chữ kế tiếp $when.';
  }

  @override
  String get jaScriptNothing => 'Chưa có chữ cần ôn';

  @override
  String get jaScriptReviewIntro =>
      'Học hoặc viết đúng chữ nào thì chữ đó vào lịch ôn.';

  @override
  String get jaKnowKana => 'Tôi đã biết Kana, cho tôi làm bài kiểm tra ngắn';

  @override
  String get jaChart => 'Bảng chữ';

  @override
  String get jaList => 'Danh mục';

  @override
  String jaLearnedBasic(int count, int total) {
    return 'Đã học $count/$total chữ cơ bản';
  }

  @override
  String get jaGroupBasic => '46 chữ cơ bản';

  @override
  String get jaGroupVoiced => 'Biến âm';

  @override
  String get jaGroupCombo => 'Âm ghép';

  @override
  String get jaGroupLoanword => 'Âm từ mượn';

  @override
  String get jaPairs => 'Kèm Hiragana cùng âm';

  @override
  String get jaLoanwordNote =>
      'Các âm này chỉ dùng để viết từ mượn. Dấu ー kéo dài nguyên âm đứng trước.';

  @override
  String get jaComboNote =>
      'Âm ghép là một chữ cột i đi với ゃ, ゅ hoặc ょ viết nhỏ, đọc liền một nhịp.';

  @override
  String jaStartHere(String row) {
    return 'Bắt đầu ở đây: $row';
  }

  @override
  String jaPracticeRow(String row) {
    return 'Luyện viết hàng $row';
  }

  @override
  String get jaDetail => 'Chi tiết';

  @override
  String jaBackToChart(String script) {
    return 'Bảng $script';
  }

  @override
  String get jaBackToKanji => 'Danh sách Kanji';

  @override
  String get jaMnemonic => 'Mẹo nhớ';

  @override
  String get jaMadeOf => 'Ghép từ hai chữ, chữ sau viết nhỏ hơn';

  @override
  String get jaRivals => 'Dễ nhầm với';

  @override
  String get jaPracticeRivals => 'Luyện viết các chữ này liền nhau';

  @override
  String get jaExampleWords => 'Từ ví dụ';

  @override
  String get jaLoanwords => 'Từ mượn';

  @override
  String jaSameSound(String script) {
    return '$script cùng âm';
  }

  @override
  String get jaNoteWo => 'Đọc như お (o). Chỉ dùng làm trợ từ, gõ bằng wo.';

  @override
  String get jaNoteHa => 'Khi làm trợ từ thì đọc là wa.';

  @override
  String get jaNoteHe => 'Khi làm trợ từ thì đọc là e.';

  @override
  String get jaNoteDi => 'Đọc như じ. Ít gặp hơn じ nhiều.';

  @override
  String get jaNoteDu => 'Đọc như ず. Ít gặp hơn ず nhiều.';

  @override
  String get jaKanjiLevelNote =>
      'Xếp cấp theo LangLoop, JLPT không công bố danh sách Kanji chính thức.';

  @override
  String get jaKanjiSearch => 'Tìm Kanji';

  @override
  String get jaKanjiNone =>
      'Không thấy Kanji nào. Bạn tìm được bằng nghĩa, âm Hán Việt, romaji hoặc chính chữ đó.';

  @override
  String get jaByLesson => 'Theo bài';

  @override
  String get jaByRadical => 'Theo bộ thủ';

  @override
  String jaRadicalGroup(String radical) {
    return 'Bộ $radical';
  }

  @override
  String get jaPracticeGroup => 'Luyện viết nhóm này';

  @override
  String get jaNone => 'Không có';

  @override
  String get jaLevel => 'Cấp';

  @override
  String jaWriteKana(String romaji) {
    return 'Viết chữ $romaji';
  }

  @override
  String jaWriteScript(String script, String romaji) {
    return 'Viết chữ $script $romaji';
  }

  @override
  String jaWriteKanji(String hanViet, String meaning) {
    return 'Viết Kanji $hanViet: $meaning';
  }

  @override
  String get jaStepWatch => 'Xem nét';

  @override
  String get jaStepTrace => 'Tô theo';

  @override
  String get jaStepWrite => 'Tự viết';

  @override
  String get jaWriteAgain => 'Viết lại';

  @override
  String get jaOneMoreTry => 'Viết lại một lần';

  @override
  String get jaNextCharacter => 'Chữ kế tiếp';

  @override
  String get jaTiring =>
      'Chữ này khó đấy. Bạn tô lại theo nét mờ, hoặc sang chữ khác, hôm khác quay lại cũng được.';

  @override
  String get jaTraceAgain => 'Tô lại theo nét mờ';

  @override
  String get jaTraced => 'Tô xong rồi. Giờ thử viết mà không nhìn nét mờ.';

  @override
  String jaStrokeOf(int index, int total) {
    return 'Nét $index/$total';
  }

  @override
  String get jaUndo => 'Hoàn tác';

  @override
  String get jaGhost => 'Hiện nét mờ';

  @override
  String get jaHintStroke => 'Gợi ý nét';

  @override
  String get jaGrid => 'Lưới';

  @override
  String get jaSkip => 'Bỏ qua';

  @override
  String get jaCannotWrite => 'Không viết được lúc này';

  @override
  String jaSlipOrder(int traced, int wanted) {
    return 'Đó là nét $traced. Tô nét $wanted trước nhé.';
  }

  @override
  String jaSlipFar(int wanted) {
    return 'Tô sát nét mờ số $wanted hơn một chút.';
  }

  @override
  String get jaStrokesFailed =>
      'Chưa tải được nét mẫu. Bạn cứ viết theo chữ bên dưới rồi tự so, LangLoop không chấm.';

  @override
  String get jaStrokesMissing =>
      'Chữ này chưa có nét mẫu. Bạn cứ viết theo chữ bên dưới rồi tự so, LangLoop không chấm.';

  @override
  String get jaReviewNoStrokes =>
      'Chưa tải được nét mẫu nên chưa chấm được chữ này. Chữ vẫn nằm trong lịch ôn.';

  @override
  String get jaPracticeDone => 'Xong lượt luyện viết!';

  @override
  String jaWroteRight(int count, int total) {
    return 'Viết đúng $count/$total chữ';
  }

  @override
  String get jaScheduled =>
      'Các chữ viết đúng đã vào lịch ôn đọc và viết, bắt đầu từ ngày mai.';

  @override
  String get jaRewriteTitle => 'Nên viết lại';

  @override
  String jaRewrite(int count) {
    return 'Viết lại $count chữ';
  }

  @override
  String jaWriteLearned(int count) {
    return 'Luyện viết $count chữ vừa học';
  }

  @override
  String get jaAskKana => 'Đọc là gì?';

  @override
  String get jaAskKanji => 'Âm Hán Việt và nghĩa là gì?';

  @override
  String get jaTestTitle => 'Bạn đã biết Kana?';

  @override
  String jaTestIntro(int count) {
    return 'Đọc $count chữ, nửa Hiragana, nửa Katakana. Đúng từ 18 chữ là bỏ qua được chặng Kana. Chưa đạt cũng không sao, bạn học từ hàng đầu tiên.';
  }

  @override
  String get jaTestUnknown => 'Tôi không biết chữ này';

  @override
  String get jaTestPassed => 'Bạn đọc tốt Kana rồi!';

  @override
  String get jaTestPassedBody =>
      'Chặng Kana đã được tính là xong. Các chữ cơ bản sẽ vào lịch ôn dần trong bốn tuần để bạn không quên.';

  @override
  String get jaTestFailed => 'Mình học Kana thêm một chút nhé';

  @override
  String get jaTestFailedBody =>
      'Bạn cần đúng từ 18 chữ để bỏ qua chặng Kana. Lần sau đề sẽ khác.';

  @override
  String get jaTestAgain => 'Làm lại với đề khác';

  @override
  String get jaOpenHiragana => 'Mở bảng Hiragana';
}
