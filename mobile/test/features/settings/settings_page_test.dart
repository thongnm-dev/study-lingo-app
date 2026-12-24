import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_lingo/app/app.dart';
import 'package:study_lingo/config/di/service_locator.dart';
import 'package:study_lingo/config/router/app_router.dart';
import 'package:study_lingo/config/router/route_names.dart';
import 'package:study_lingo/features/auth/presentation/pages/login_page.dart';
import 'package:study_lingo/features/settings/presentation/bloc/locale_cubit.dart';

import '../../helpers/test_di.dart';

void main() {
  setUp(useTestServiceLocator);

  Future<void> open(WidgetTester tester, String path) async {
    tester.view.physicalSize = const Size(400, 1700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await signInForTest();
    appRouter.go(path);
    await tester.pumpWidget(const StudyLingoApp());
    await tester.pumpAndSettle();
  }

  MaterialApp app(WidgetTester tester) =>
      tester.widget(find.byType(MaterialApp));

  testWidgets('saves the theme and text size to the account', (tester) async {
    await open(tester, RouteNames.settings);
    expect(app(tester).themeMode, ThemeMode.system);

    await tester.tap(find.text('Giao diện'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tối'));
    await tester.pumpAndSettle();
    expect(app(tester).themeMode, ThemeMode.dark);
    expect(fakeAccount.current.settings.theme, ThemeMode.dark);

    await tester.tap(find.text('Cỡ chữ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rất lớn'));
    await tester.pumpAndSettle();
    final text = tester.element(find.text('Cỡ chữ'));
    expect(MediaQuery.textScalerOf(text).scale(16), 20);
  });

  testWidgets('keeps the old value when saving fails', (tester) async {
    await open(tester, RouteNames.settings);
    fakeAccount.offline = true;
    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();
    expect(tester.widget<Switch>(find.byType(Switch).first).value, isFalse);
    expect(find.text('Không kết nối được máy chủ.'), findsOneWidget);
  });

  testWidgets('saves the sound settings to the account', (tester) async {
    await open(tester, RouteNames.settings);
    await tester.tap(find.text('Hiệu ứng âm thanh'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tự phát âm thanh'));
    await tester.pumpAndSettle();
    expect(fakeAccount.current.settings.soundEffects, isFalse);
    expect(fakeAccount.current.settings.autoplayAudio, isFalse);
  });

  testWidgets('hides a language after a confirmation and shows it again', (
    tester,
  ) async {
    await open(tester, RouteNames.settings);
    await tester.tap(find.text('Ẩn').first);
    await tester.pumpAndSettle();
    expect(find.text('Ẩn Tiếng Anh?'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Ẩn').last);
    await tester.pumpAndSettle();
    expect(find.text('Đang ẩn, mục tiêu vẫn được giữ'), findsOneWidget);
    await tester.tap(find.text('Hiện lại'));
    await tester.pumpAndSettle();
    expect(find.text('Đang ẩn, mục tiêu vẫn được giữ'), findsNothing);
  });

  testWidgets('picking a display language re-localizes the app', (
    tester,
  ) async {
    await open(tester, RouteNames.settings);
    await tester.tap(find.text('Ngôn ngữ hiển thị'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(getIt<LocaleCubit>().state.code, 'en');
    expect(find.text('Text size'), findsOneWidget);
  });

  testWidgets('signs out after a confirmation', (tester) async {
    await open(tester, RouteNames.settings);
    await tester.tap(find.text('Đăng xuất'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Đăng xuất'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginPage), findsOneWidget);
  });

  testWidgets('changes the password and signs out other devices', (
    tester,
  ) async {
    await open(tester, RouteNames.security);
    expect(find.text('Trình duyệt Web'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), 'sai');
    await tester.enterText(find.byType(TextField).at(1), 'mat-khau-2');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Đổi mật khẩu'));
    await tester.pumpAndSettle();
    expect(find.text('Mật khẩu hiện tại chưa đúng.'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), 'mat-khau-1');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Đổi mật khẩu'));
    await tester.pumpAndSettle();
    expect(fakeAccount.password, 'mat-khau-2');
    expect(find.text('Trình duyệt Web'), findsNothing);
  });

  testWidgets('signs out one other device', (tester) async {
    await open(tester, RouteNames.security);
    await tester.tap(find.text('Đăng xuất'));
    await tester.pumpAndSettle();
    expect(find.text('Đăng xuất thiết bị này?'), findsOneWidget);
    await tester.tap(find.text('Đăng xuất').last);
    await tester.pumpAndSettle();
    expect(find.text('Trình duyệt Web'), findsNothing);
    expect(find.text('App trên Android'), findsOneWidget);
  });

  testWidgets('renames the user', (tester) async {
    await open(tester, RouteNames.profile);
    await tester.tap(find.byTooltip('Chỉnh sửa hồ sơ'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '  Thu An ');
    await tester.pump();
    await tester.tap(find.text('Lưu thay đổi'));
    await tester.pumpAndSettle();
    expect(find.text('Thu An'), findsOneWidget);
    expect(fakeAccount.current.displayName, 'Thu An');

    await tester.tap(find.text('Tổng quan'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Chào Thu An!'), findsOneWidget);
  });
}
