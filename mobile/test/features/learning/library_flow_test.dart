import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_lingo/app/app.dart';
import 'package:study_lingo/config/router/app_router.dart';
import 'package:study_lingo/config/router/route_names.dart';
import 'package:study_lingo/core/constants/app_icons.dart';

import '../../helpers/test_di.dart';

/// Looks up, practices and reviews in the real app with a fake server.
void main() {
  setUp(useTestServiceLocator);

  Future<void> open(
    WidgetTester tester,
    String path, {
    double textScale = 1,
  }) async {
    tester.view.physicalSize = const Size(400, 850);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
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

  testWidgets('a word can be found, opened and saved for review', (
    tester,
  ) async {
    await open(tester, RouteNames.centerSection('en', 'vocabulary'));
    expect(find.text('student'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Giáo');
    await tester.pumpAndSettle();
    expect(find.text('student'), findsNothing);
    await tap(tester, 'teacher');
    await tap(tester, 'Lưu để ôn');
    expect(find.text('Mới vào lịch ôn. Ôn hôm nay.'), findsOneWidget);
    expect(fakeStudy.saved, {'v2'});

    await tester.ensureVisible(find.byIcon(AppIcons.chevronLeft));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(AppIcons.chevronLeft));
    await tester.pumpAndSettle();
    expect(find.text('Cần ôn hôm nay'), findsOneWidget);
    expect(find.text('1 từ'), findsOneWidget);
    await tap(tester, 'Chưa học');
    expect(find.text('teacher'), findsNothing);
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle();
    await tap(tester, 'Xóa bộ lọc');
    expect(find.text('teacher'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('saving without a network says so', (tester) async {
    await open(tester, RouteNames.centerSection('en', 'vocabulary/v1'));
    fakeStudy.status = 0;
    await tap(tester, 'Lưu để ôn');
    expect(find.text('Không kết nối được máy chủ.'), findsOneWidget);
    expect(find.text('Lưu để ôn'), findsOneWidget);
  });

  testWidgets('passing the practice of a pattern schedules it', (tester) async {
    await open(tester, RouteNames.centerSection('en', 'grammar/g1'));
    await tap(tester, 'Luyện tập');
    expect(find.byType(NavigationBar), findsNothing);
    for (final (answer, result) in [
      ('is', 'Sắp được rồi'),
      ('am', 'Mẫu này đã vào lịch ôn.'),
    ]) {
      await tester.enterText(find.byType(TextField), answer);
      await tester.pumpAndSettle();
      await tap(tester, 'Kiểm tra');
      expect(fakeStudy.saved, isEmpty);
      await tap(tester, 'Tiếp tục');
      expect(find.text(result), findsOneWidget);
      if (answer == 'is') await tap(tester, 'Luyện lại');
    }
    expect(fakeStudy.saved, {'g1'});
    await tap(tester, 'Về mẫu câu');
    expect(find.text('Mới vào lịch ôn. Ôn hôm nay.'), findsOneWidget);
  });

  testWidgets('reviews from the home page, forgotten cards come again', (
    tester,
  ) async {
    fakeStudy.saved.addAll({'v1', 'v2', 'g1'});
    await open(tester, RouteNames.center('en'));
    expect(find.text('2 từ, 1 mẫu câu'), findsOneWidget);
    await tap(tester, 'Ôn ngay');
    expect(find.text('học sinh'), findsNothing);
    await tap(tester, 'Hiện đáp án');
    expect(find.text('học sinh'), findsOneWidget);
    expect(find.text('2 tháng'), findsOneWidget);
    await tap(tester, 'Quên');
    // By keyboard, as on a tablet.
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.digit3, character: '3');
    await tester.pumpAndSettle();
    await tap(tester, 'Hiện đáp án');
    await tap(tester, 'Dễ');
    expect(find.text('Ôn lại thẻ vừa quên'), findsOneWidget);
    expect(fakeStudy.reviews, isEmpty);
    await tap(tester, 'Hiện đáp án');
    await tap(tester, 'Đã nhớ');
    expect(find.text('Hôm nay bạn đã ôn xong.'), findsOneWidget);
    expect(find.text('Nhớ ngay 2/3 thẻ'), findsOneWidget);
    expect([for (final r in fakeStudy.reviews) r['rating']], [1, 3, 4]);

    await tap(tester, 'Xong');
    expect(find.text('Cần ôn hôm nay'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('leaving in the middle keeps what was rated', (tester) async {
    fakeStudy.saved.addAll({'v1', 'v2'});
    await open(tester, RouteNames.center('en'));
    await tap(tester, 'Ôn ngay');
    await tap(tester, 'Hiện đáp án');
    await tap(tester, 'Nhớ');
    await tester.tap(find.byIcon(AppIcons.close));
    await tester.pumpAndSettle();
    expect(fakeStudy.reviews, hasLength(1));
    expect(find.text('1 từ'), findsOneWidget);
  });

  testWidgets('a hint for a Japanese word caps the rating', (tester) async {
    fakeStudy.saved.add('v1');
    await open(tester, RouteNames.centerSection('ja', 'review'));
    expect(find.text('せんせい'), findsNothing);
    await tap(tester, 'Gợi ý: hiện cách đọc');
    expect(find.text('せんせい'), findsOneWidget);
    await tap(tester, 'Hiện đáp án');
    await tap(tester, 'Dễ');
    expect(find.text('Dễ'), findsOneWidget);
    await tap(tester, 'Khó');
    expect(fakeStudy.reviews.single, containsPair('usedHint', true));
    expect(fakeStudy.reviews.single, containsPair('rating', 2));
  });

  testWidgets('a Chinese word with a recording is asked by ear', (
    tester,
  ) async {
    fakeStudy.saved.add('v1');
    await open(tester, RouteNames.centerSection('zh', 'review'));
    expect(fakeSound.played, ['jiao.mp3']);
    expect(find.text('叫'), findsNothing);
    await tap(tester, 'Gợi ý: hiện pinyin');
    expect(find.text('jiào'), findsOneWidget);
    await tap(tester, 'Gợi ý: hiện chữ');
    expect(find.text('叫'), findsOneWidget);
  });

  testWidgets('fits large text', (tester) async {
    fakeStudy.saved.addAll({'v1', 'v2', 'g1'});
    for (final path in [
      'vocabulary',
      'vocabulary/v1',
      'grammar',
      'grammar/g1',
      'review',
    ]) {
      await open(
        tester,
        RouteNames.centerSection(path.startsWith('v') ? 'ja' : 'en', path),
        textScale: 2,
      );
      expect(tester.takeException(), isNull, reason: path);
    }
    await tap(tester, 'Hiện đáp án');
    expect(tester.takeException(), isNull);
  });
}
