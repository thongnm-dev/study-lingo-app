import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_lingo/app/app.dart';
import 'package:study_lingo/config/router/app_router.dart';
import 'package:study_lingo/config/router/route_names.dart';
import 'package:study_lingo/core/widgets/inline_error.dart';
import 'package:study_lingo/features/auth/presentation/pages/register_page.dart';
import 'package:study_lingo/features/auth/presentation/pages/welcome_page.dart';

import '../../helpers/test_di.dart';

void main() {
  setUp(useTestServiceLocator);

  Future<void> open(WidgetTester tester, String path) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    appRouter.go(path);
    await tester.pumpWidget(const StudyLingoApp());
    await tester.pumpAndSettle();
  }

  testWidgets('goes back to the welcome page when nothing is under sign-in', (
    tester,
  ) async {
    await open(tester, RouteNames.auth);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(WelcomePage), findsOneWidget);
  });

  testWidgets('waits until the user leaves the field to show an error', (
    tester,
  ) async {
    await open(tester, RouteNames.register);
    const error = 'Email chưa đúng, ví dụ: ten@email.com';
    await tester.enterText(find.byType(TextFormField).at(0), 'abc');
    await tester.pumpAndSettle();
    expect(find.text(error), findsNothing);

    await tester.tap(find.byType(TextFormField).at(1));
    await tester.pumpAndSettle();
    expect(find.text(error), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'an@example.com');
    await tester.pumpAndSettle();
    expect(find.text(error), findsNothing);
  });

  testWidgets('opens the terms from sign-up without ticking the box', (
    tester,
  ) async {
    await open(tester, RouteNames.register);
    final consent = find.textContaining('Tôi đồng ý');
    await tester.tapOnText(
      find.textRange.ofSubstring('Chính sách quyền riêng tư'),
    );
    await tester.pumpAndSettle();
    expect(
      find.widgetWithText(AppBar, 'Chính sách quyền riêng tư'),
      findsOneWidget,
    );
    await tester.tap(find.byType(BackButton).last);
    await tester.pumpAndSettle();
    expect(find.byType(RegisterPage), findsOneWidget);
    Checkbox box() => tester.widget(find.byType(Checkbox).at(1));
    expect(box().value, isFalse);

    await tester.tapAt(tester.getTopLeft(consent) + const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(box().value, isTrue);
  });

  testWidgets('keeps a wrong code error on the page until it is corrected', (
    tester,
  ) async {
    await open(tester, RouteNames.register);
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'an@example.com');
    await tester.enterText(fields.at(1), 'mat-khau-1');
    await tester.enterText(fields.at(2), 'mat-khau-1');
    await tester.tap(find.byType(Checkbox).at(0));
    await tester.tap(find.byType(Checkbox).at(1));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tạo tài khoản'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), '000000');
    await tester.pumpAndSettle(const Duration(seconds: 6));
    expect(find.byType(InlineError), findsOneWidget);
    await tester.enterText(find.byType(TextField), '12345');
    await tester.pumpAndSettle();
    expect(find.byType(InlineError), findsNothing);
  });

  testWidgets('names the fields for screen readers', (tester) async {
    final semantics = tester.ensureSemantics();
    await open(tester, RouteNames.auth);
    expect(find.bySemanticsLabel(RegExp('^Email')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('^Mật khẩu')), findsOneWidget);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    semantics.dispose();
  });
}
