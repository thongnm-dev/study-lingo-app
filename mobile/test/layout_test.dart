import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_lingo/app/app.dart';
import 'package:study_lingo/config/router/app_router.dart';
import 'package:study_lingo/config/router/route_names.dart';
import 'package:study_lingo/core/widgets/ink_canvas.dart';
import 'package:study_lingo/core/widgets/mascot.dart';
import 'package:study_lingo/features/japanese/writing/domain/entities/japanese_script.dart';
import 'package:study_lingo/features/japanese/writing/presentation/widgets/stroke_order_view.dart';

import 'helpers/test_di.dart';

const _small = Size(360, 640);
const _landscape = Size(844, 390);
const _tablet = Size(768, 1024);

/// Pages at the edges of what the design supports. An overflow fails a test by
/// itself, so most of these only have to open the page.
void main() {
  setUpAll(() async {
    // The test font is wider than the real one and would overflow on its own.
    final font = FontLoader('Be Vietnam Pro');
    for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
      final file = File('assets/fonts/BeVietnamPro-$weight.ttf');
      font.addFont(file.readAsBytes().then(ByteData.sublistView));
    }
    await font.load();
  });
  setUp(useTestServiceLocator);

  Future<void> open(
    WidgetTester tester,
    String path, {
    required Size size,
    Object? extra,
    double textScale = 1,
    bool signedIn = true,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.view.viewPadding = const FakeViewPadding(top: 24);
    tester.view.padding = const FakeViewPadding(top: 24);
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.runAsync(() async {
      if (signedIn) await signInForTest();
      appRouter.go(path, extra: extra);
      await tester.pumpWidget(const StudyLingoApp());
      // The writing pages read their strokes from a real asset.
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pumpAndSettle();
  }

  final sun = CharacterTracingArgs(script: JapaneseScript.hiragana);

  for (final (name, size, scale) in [
    ('small phone', _small, 1.0),
    ('small phone, 200% text', _small, 2.0),
    ('phone held sideways', _landscape, 1.0),
    ('tablet', _tablet, 1.0),
  ]) {
    testWidgets('signed-out pages fit a $name', (tester) async {
      for (final path in [
        RouteNames.welcome,
        RouteNames.auth,
        RouteNames.register,
        RouteNames.forgotPassword,
        RouteNames.terms,
      ]) {
        await open(tester, path, size: size, textScale: scale, signedIn: false);
      }
    });

    testWidgets('signed-in pages fit a $name', (tester) async {
      for (final path in [
        RouteNames.overview,
        RouteNames.profile,
        RouteNames.editProfile,
        RouteNames.security,
        RouteNames.goal('ja'),
        RouteNames.center('ja'),
        RouteNames.center('en'),
        RouteNames.japaneseKanjiList,
        RouteNames.chineseTracing,
      ]) {
        await open(tester, path, size: size, textScale: scale);
      }
    });

    testWidgets('the stroke order fits a $name', (tester) async {
      await open(
        tester,
        RouteNames.japaneseTracing,
        size: size,
        textScale: scale,
        extra: sun,
      );
      await tester.ensureVisible(find.text('Thứ tự nét'));
      await tester.tap(find.text('Thứ tự nét'));
      await tester.pumpAndSettle();
      expect(find.byType(StrokeOrderView), findsOneWidget);
      if (scale == 1) {
        expect(find.text('3 nét').hitTestable(), findsOneWidget);
        expect(find.text('Xem lại').hitTestable(), findsOneWidget);
      }
    });
  }

  testWidgets('the welcome buttons are in sight on a small phone', (
    tester,
  ) async {
    await open(tester, RouteNames.welcome, size: _small, signedIn: false);
    expect(find.text('Bắt đầu').hitTestable(), findsOneWidget);
    expect(find.text('Tôi đã có tài khoản').hitTestable(), findsOneWidget);
  });

  testWidgets('the sign-in banner starts below the status bar', (tester) async {
    await open(tester, RouteNames.auth, size: _small, signedIn: false);
    expect(
      tester.getTopLeft(find.byType(Mascot).first).dy,
      greaterThanOrEqualTo(24),
    );
  });

  testWidgets('the canvas stays large when the phone is held sideways', (
    tester,
  ) async {
    await open(tester, RouteNames.chineseTracing, size: _landscape);
    expect(tester.getSize(find.byType(InkCanvas)).width, greaterThan(280));
    await open(
      tester,
      RouteNames.japaneseTracing,
      size: _landscape,
      extra: sun,
    );
    expect(tester.getSize(find.byType(InkCanvas)).width, greaterThan(280));
  });

  testWidgets('the canvas is at most 560 wide on a tablet', (tester) async {
    await open(tester, RouteNames.chineseTracing, size: _tablet);
    expect(tester.getSize(find.byType(InkCanvas)).width, 560);
  });

  testWidgets('the canvas stays put from one character to the next', (
    tester,
  ) async {
    await open(
      tester,
      RouteNames.japaneseTracing,
      size: const Size(390, 844),
      extra: sun,
    );
    final first = tester.getRect(find.byType(InkCanvas));
    for (var i = 0; i < 4; i++) {
      await tester.tap(find.text('Tiếp'));
      await tester.pumpAndSettle();
      expect(tester.getRect(find.byType(InkCanvas)), first);
    }
  });
}
