import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_lingo/app/app.dart';
import 'package:study_lingo/config/router/app_router.dart';
import 'package:study_lingo/config/router/route_names.dart';
import 'package:study_lingo/core/constants/app_icons.dart';
import 'package:study_lingo/features/center/presentation/pages/center_home_page.dart';

import '../../helpers/test_di.dart';

/// Studies whole lessons in the real app with a fake server.
void main() {
  setUp(useTestServiceLocator);

  Future<void> open(
    WidgetTester tester,
    String path, {
    Size size = const Size(400, 850),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await fakeAccount.saveEnrollment('zh');
    await signInForTest();
    appRouter.go(path);
    await tester.pumpWidget(const StudyLingoApp());
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String label) async {
    await tester.ensureVisible(find.text(label).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(label).last);
    await tester.pumpAndSettle();
  }

  Future<void> playEnglish(WidgetTester tester, {String fill = 'am'}) async {
    await tap(tester, 'Bắt đầu');
    expect(find.text('học sinh'), findsOneWidget);
    await tap(tester, 'Tiếp tục');
    for (final word in ['one', 'một', 'two', 'hai', 'Kiểm tra', 'Tiếp tục']) {
      await tap(tester, word);
    }
    await tap(tester, 'Tôi nói được');
    await tap(tester, 'Làm bài');
    await tester.enterText(find.byType(TextField), fill);
    await tester.pumpAndSettle();
    await tap(tester, 'Kiểm tra');
    await tap(tester, 'Tiếp tục');
    for (final word in ["I'm", 'a', 'student', 'Kiểm tra', 'Tiếp tục']) {
      await tap(tester, word);
    }
  }

  testWidgets('the home button leads through a lesson to the next one', (
    tester,
  ) async {
    await open(tester, RouteNames.center('en'));
    expect(find.text('Tôi là An'), findsOneWidget);
    await tap(tester, 'Bắt đầu học');
    expect(find.byType(NavigationBar), findsNothing);
    await playEnglish(tester);

    expect(find.text('Hoàn thành bài!'), findsOneWidget);
    expect(find.text('Đúng 2/2'), findsOneWidget);
    expect(find.text('Đã lưu kết quả.'), findsOneWidget);
    expect(find.text('Học tiếp: Nghe lời chào'), findsOneWidget);
    expect(fakeStudy.sent, hasLength(1));
    // The word's recording, then a sound for each of the three answers.
    expect(fakeSound.played, ['word.mp3', 'right', 'right', 'right']);

    await tap(tester, 'Về lộ trình');
    expect(find.textContaining('Đã xong'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Nghe lời chào'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a wrong answer shows the key, and the review lists it', (
    tester,
  ) async {
    await open(tester, RouteNames.centerSection('en', 'lessons/en-1'));
    await playEnglish(tester, fill: 'is');
    expect(find.text('Sắp được rồi'), findsOneWidget);
    await tap(tester, 'Xem lại 1 câu sai');
    expect(find.text('Đáp án: am', findRichText: true), findsOneWidget);
    await tap(tester, 'Làm lại phần kiểm tra');
    expect(find.text('Kiểm tra cuối bài'), findsOneWidget);
  });

  testWidgets('sounds can be turned off', (tester) async {
    await fakeAccount.updateAccount(soundEffects: false, autoplayAudio: false);
    await open(tester, RouteNames.centerSection('en', 'lessons/en-1'));
    await playEnglish(tester);
    expect(fakeSound.played, isEmpty);
  });

  testWidgets('leaving asks first and the lesson goes on from there', (
    tester,
  ) async {
    await open(tester, RouteNames.center('en'));
    await tap(tester, 'Bắt đầu học');
    await tap(tester, 'Bắt đầu');
    await tester.tap(find.byIcon(AppIcons.close));
    await tester.pumpAndSettle();
    await tap(tester, 'Học tiếp');
    expect(find.text('học sinh'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tap(tester, 'Thoát');
    expect(find.byType(CenterHomePage), findsOneWidget);

    await tap(tester, 'Bắt đầu học');
    expect(find.text('Tiếp tục từ chỗ bạn dừng lần trước.'), findsOneWidget);
    expect(find.text('học sinh'), findsOneWidget);
  });

  testWidgets('a lesson finished offline is sent when the network is back', (
    tester,
  ) async {
    await open(tester, RouteNames.centerSection('en', 'lessons/en-1'));
    fakeStudy.status = 0;
    await playEnglish(tester);
    expect(find.textContaining('sẽ được gửi khi có mạng'), findsOneWidget);
    fakeStudy.status = null;
    await tester.pump(const Duration(seconds: 31));
    await tester.pumpAndSettle();
    expect(find.text('Đã lưu kết quả.'), findsOneWidget);
    expect(fakeStudy.sent, hasLength(1));
  });

  testWidgets('furigana can be hidden and stays hidden', (tester) async {
    await open(tester, RouteNames.centerSection('ja', 'lessons/ja-1'));
    await tap(tester, 'Bắt đầu');
    // On the card and above the example.
    expect(find.text('せんせい', findRichText: true), findsNWidgets(2));
    await tap(tester, 'Furigana');
    expect(find.text('せんせい', findRichText: true), findsOneWidget);
    expect(find.text('先生です。', findRichText: true), findsOneWidget);

    appRouter.go(RouteNames.center('ja'));
    await tester.pumpAndSettle();
    await tap(tester, 'Bắt đầu học');
    expect(find.text('せんせい', findRichText: true), findsOneWidget);
  });

  testWidgets('a Chinese text opens its steps and dialogue', (tester) async {
    await open(tester, RouteNames.centerSection('zh', 'roadmap'));
    await tap(tester, 'Bạn tên là gì?');
    expect(find.text('Cần học xong: Bài trước'), findsNothing);
    expect(find.textContaining('Cần học xong'), findsNWidgets(4));
    expect(find.text('Nǐ hǎo!'), findsOneWidget);
    await tap(tester, 'Pinyin');
    expect(find.text('Nǐ hǎo!'), findsNothing);

    await tester.ensureVisible(find.text('Nghe hội thoại'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nghe hội thoại'));
    await tester.pumpAndSettle();
    await tap(tester, 'Bắt đầu');
    expect(find.text('你好！', findRichText: true), findsOneWidget);
    await tap(tester, 'Tiếp tục');
    await tap(tester, 'Thanh 1');
    await tap(tester, 'Kiểm tra');
    expect(find.text('Đáp án: Thanh 4', findRichText: true), findsOneWidget);
    await tap(tester, 'Tiếp tục');
    await tap(tester, 'Xem chữ mẫu');
    await tap(tester, 'Tôi viết đúng');
    expect(find.text('Hoàn thành bài!'), findsOneWidget);
  });

  testWidgets('a skill on the English home opens its lessons', (tester) async {
    await open(tester, RouteNames.center('en'));
    await tap(tester, 'Nghe');
    expect(find.text('Nghe lời chào'), findsOneWidget);
    expect(find.textContaining('đang được soạn'), findsNWidgets(3));
  });

  testWidgets('a locked or missing lesson leads back to the path', (
    tester,
  ) async {
    await open(tester, RouteNames.centerSection('en', 'lessons/en-2'));
    expect(find.text('Bài này còn khóa'), findsOneWidget);
    await tap(tester, 'Về lộ trình');
    expect(find.text('Chương 1'), findsOneWidget);
    appRouter.go(RouteNames.centerSection('en', 'lessons/nope'));
    await tester.pumpAndSettle();
    expect(find.text('Không tìm thấy bài này'), findsOneWidget);
  });

  testWidgets('a path that failed to load can be tried again', (tester) async {
    fakeStudy.status = 0;
    await open(tester, RouteNames.center('ja'));
    expect(find.text('Chưa tải được bài học'), findsOneWidget);
    fakeStudy.status = null;
    // Any retry loads all parts of the page again.
    await tester.tap(find.text('Thử lại').first);
    await tester.pumpAndSettle();
    expect(find.text('A là B'), findsOneWidget);
    expect(find.text('Thử lại'), findsNothing);
  });

  // An overflow fails the test by itself.
  for (final (name, size) in [
    ('small phone', const Size(320, 640)),
    ('landscape phone', const Size(844, 390)),
    ('tablet', const Size(1024, 768)),
  ]) {
    testWidgets('lessons fit a $name with the largest text', (tester) async {
      await fakeAccount.updateAccount(textSize: .xlarge);
      await open(tester, RouteNames.center('en'), size: size);
      for (final path in [
        RouteNames.center('ja'),
        RouteNames.center('zh'),
        RouteNames.centerSection('en', 'roadmap'),
        RouteNames.centerSection('en', 'roadmap/en-c'),
        RouteNames.centerSection('en', 'skills'),
        RouteNames.centerSection('ja', 'roadmap'),
        RouteNames.centerSection('zh', 'roadmap'),
        RouteNames.centerSection('zh', 'roadmap/zh-text'),
        RouteNames.centerSection('ja', 'lessons/ja-1'),
        RouteNames.centerSection('zh', 'units/zh-text/steps/zh-1'),
      ]) {
        appRouter.go(path);
        await tester.pumpAndSettle();
      }
      await tap(tester, 'Bắt đầu');
      appRouter.go(RouteNames.centerSection('en', 'lessons/en-1'));
      await tester.pumpAndSettle();
      await playEnglish(tester, fill: 'is');
      expect(find.text('Sắp được rồi'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Xem lại 1 câu sai'),
        100,
        scrollable: find.byType(Scrollable).last,
      );
      await tap(tester, 'Xem lại 1 câu sai');
    });
  }
}
