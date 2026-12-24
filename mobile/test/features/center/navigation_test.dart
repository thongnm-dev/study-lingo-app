import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_lingo/app/app.dart';
import 'package:study_lingo/config/router/app_router.dart';
import 'package:study_lingo/config/router/route_names.dart';
import 'package:study_lingo/core/constants/app_icons.dart';
import 'package:study_lingo/features/center/presentation/pages/center_home_page.dart';
import 'package:study_lingo/features/chinese/writing/presentation/pages/chinese_tracing_page.dart';
import 'package:study_lingo/features/japanese/writing/presentation/pages/kana_pages.dart';

import '../../helpers/test_di.dart';

/// Runs the whole app with its real router and a fake account that studies
/// Japanese and English.
void main() {
  setUp(useTestServiceLocator);

  Future<void> start(
    WidgetTester tester, {
    Size size = const Size(400, 850),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await signInForTest();
    appRouter.go(RouteNames.overview);
    await tester.pumpWidget(const StudyLingoApp());
    await tester.pumpAndSettle();
  }

  Finder bar(String label) => find.descendant(
    of: find.byType(NavigationBar).last,
    matching: find.text(label),
  );

  testWidgets('the overview sums the goals and opens a center', (tester) async {
    await start(tester);
    expect(
      find.text('Chào bạn! Hôm nay mình học 30 phút nhé.'),
      findsOneWidget,
    );
    expect(find.text('Thêm ngôn ngữ'), findsOneWidget);

    await tester.tap(find.text('Vào học').first);
    await tester.pumpAndSettle();
    expect(find.text('Tiếng Nhật, cấp N5'), findsOneWidget);
    expect(bar('Tổng quan'), findsNothing);
  });

  testWidgets('each center has its own third tab', (tester) async {
    await start(tester);
    fakeAccount.languages = [];
    for (final (lang, third) in [
      ('en', 'Kỹ năng'),
      ('ja', 'Chữ viết'),
      ('zh', 'Âm và Chữ'),
    ]) {
      await fakeAccount.saveEnrollment(lang);
      await signInForTest();
      appRouter.go(RouteNames.center(lang));
      await tester.pumpAndSettle();
      expect(find.byType(CenterHomePage), findsOneWidget);
      for (final label in ['Trang chủ', 'Lộ trình', third, 'Thêm']) {
        expect(bar(label), findsOneWidget, reason: '$lang $label');
      }
    }
  });

  testWidgets('a section says it is being built and back leads home', (
    tester,
  ) async {
    await start(tester);
    appRouter.go(RouteNames.center('ja'));
    await tester.pumpAndSettle();

    await tester.tap(bar('Thêm'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kỹ năng'));
    await tester.pumpAndSettle();
    expect(find.text('Phần này đang được xây'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Tiếng Nhật, cấp N5'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.textContaining('Hôm nay mình học'), findsOneWidget);
  });

  testWidgets('scripts and characters open the writing practice', (
    tester,
  ) async {
    await start(tester);
    appRouter.go(RouteNames.centerSection('ja', 'writing'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bảng chữ').first);
    await tester.pumpAndSettle();
    expect(find.byType(KanaChart), findsOneWidget);

    await fakeAccount.saveEnrollment('zh');
    await signInForTest();
    appRouter.go(RouteNames.centerSection('zh', 'sound-script'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hán tự'));
    await tester.pumpAndSettle();
    expect(find.byType(ChineseTracingPage), findsOneWidget);
  });

  testWidgets('the switcher moves to another language', (tester) async {
    await start(tester);
    appRouter.go(RouteNames.center('ja'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(AppIcons.chevronDown));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tiếng Anh'));
    await tester.pumpAndSettle();
    expect(find.text('Tiếng Anh, cấp A1'), findsOneWidget);
    expect(fakeAccount.languages.first.lang, 'en');
  });

  testWidgets('a center that is not added leads to its goal', (tester) async {
    await start(tester);
    appRouter.go(RouteNames.center('zh'));
    await tester.pumpAndSettle();
    expect(find.text('Bạn muốn học ngôn ngữ nào?'), findsOneWidget);

    await tester.tap(find.text('Tiếp tục'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Du lịch'));
    await tester.tap(find.text('5 phút'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vào học'));
    await tester.pumpAndSettle();
    expect(find.text('Tiếng Trung, cấp HSK 1'), findsOneWidget);
    expect(
      fakeAccount.languages.singleWhere((e) => e.lang == 'zh').dailyMinutes,
      5,
    );
  });

  testWidgets('the goal screen keeps the input when saving fails', (
    tester,
  ) async {
    await start(tester);
    appRouter.push(RouteNames.goal('ja'));
    await tester.pumpAndSettle();
    fakeAccount.offline = true;
    await tester.tap(find.text('Tôi đã biết Kana'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lưu mục tiêu'));
    await tester.pumpAndSettle();
    expect(find.text('Không kết nối được máy chủ.'), findsOneWidget);

    fakeAccount.offline = false;
    await tester.ensureVisible(find.text('Lưu mục tiêu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lưu mục tiêu'));
    await tester.pumpAndSettle();
    expect(find.byType(CenterHomePage), findsOneWidget);
    expect(fakeAccount.languages.first.knowsKana, isTrue);
    await tester.drag(find.byType(ListView).first, const Offset(0, -2000));
    await tester.pumpAndSettle();
    expect(find.text('Đã biết'), findsOneWidget);
  });

  testWidgets('the overview can be retried when the network is back', (
    tester,
  ) async {
    fakeAccount.offline = true;
    await start(tester);
    expect(find.text('Không kết nối được máy chủ.'), findsOneWidget);
    fakeAccount.offline = false;
    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Hôm nay mình học'), findsOneWidget);
  });

  // An overflow fails the test by itself.
  for (final (name, size) in [
    ('small phone', const Size(320, 640)),
    ('landscape phone', const Size(844, 390)),
    ('tablet', const Size(1024, 768)),
  ]) {
    testWidgets('every page fits a $name with the largest text', (
      tester,
    ) async {
      fakeAccount.current = await fakeAccount.updateAccount(
        textSize: .xlarge,
        displayName: 'Nguyễn Thị Minh Khai',
      );
      await fakeAccount.saveEnrollment('zh');
      fakeStudy.script.due.addAll([('さ', 'read'), ('日', 'write')]);
      await start(tester, size: size);
      for (final path in [
        RouteNames.overview,
        RouteNames.rewards,
        RouteNames.profile,
        RouteNames.settings,
        RouteNames.security,
        RouteNames.editProfile,
        RouteNames.chooseLanguage,
        RouteNames.goal('ja'),
        for (final lang in ['en', 'ja', 'zh']) ...[
          RouteNames.center(lang),
          RouteNames.centerSection(lang, 'roadmap'),
        ],
        for (final page in [
          'writing',
          'writing/review',
          'writing/test',
          'hiragana',
          'hiragana/%E3%81%95',
          'hiragana/practice',
          'kanji',
          'kanji/%E6%97%A5',
          'kanji/practice',
        ])
          RouteNames.centerSection('ja', page),
        RouteNames.centerSection('zh', 'sound-script'),
      ]) {
        appRouter.go(path);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: path);
        final list = find.byType(ListView);
        if (list.evaluate().isNotEmpty) {
          await tester.drag(list.first, const Offset(0, -2000));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: '$path scrolled');
        }
      }
    });
  }
}
