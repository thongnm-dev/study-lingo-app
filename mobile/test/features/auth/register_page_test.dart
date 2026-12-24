import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:study_lingo/config/di/service_locator.dart';
import 'package:study_lingo/config/router/route_names.dart';
import 'package:study_lingo/core/session/current_user.dart';
import 'package:study_lingo/features/auth/presentation/pages/register_page.dart';

import '../../helpers/fake_auth_repository.dart';
import '../../helpers/test_di.dart';
import '../../helpers/test_router.dart';

void main() {
  setUp(useTestServiceLocator);

  testWidgets('creates the account only after consent and the right code', (
    tester,
  ) async {
    fakeAccount.languages = [];
    await tester.binding.setSurfaceSize(const Size(800, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      materialAppRouter(
        router: buildTestRouter(
          home: const RegisterPage(),
          extraRoutes: [
            GoRoute(
              path: RouteNames.chooseLanguage,
              builder: (_, _) => const Text('choose'),
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'an@example.com');
    await tester.enterText(fields.at(1), 'mat-khau-1');
    await tester.enterText(fields.at(2), 'mat-khau-1');
    await tester.pump();
    await tester.tap(find.text('Tạo tài khoản'));
    await tester.pumpAndSettle();
    expect(find.text('Xác minh email'), findsNothing);

    await tester.tap(find.byType(CheckboxListTile).at(0));
    await tester.tap(find.byType(CheckboxListTile).at(1));
    await tester.pump();
    await tester.tap(find.text('Tạo tài khoản'));
    await tester.pumpAndSettle();
    expect(find.text('Xác minh email'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '000000');
    await tester.pumpAndSettle();
    expect(find.text('Mã không đúng hoặc đã hết hạn.'), findsOneWidget);
    expect(getIt<CurrentUser>().value, isNull);

    await tester.enterText(find.byType(TextField), '123456');
    await tester.pumpAndSettle();
    expect(getIt<CurrentUser>().value, FakeAuthRepository.user);
    expect(find.text('choose'), findsOneWidget);
    expect(fakeAccount.current.timezone, 'Asia/Tokyo');
  });
}
