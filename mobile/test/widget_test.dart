import 'package:flutter_test/flutter_test.dart';
import 'package:study_lingo/app/app.dart';
import 'package:study_lingo/features/auth/presentation/pages/login_page.dart';

import 'helpers/test_di.dart';

void main() {
  setUp(useTestServiceLocator);

  testWidgets('opens on the login page when signed out', (tester) async {
    await tester.pumpWidget(const StudyLingoApp());
    await tester.pumpAndSettle();

    expect(find.byType(LoginPage), findsOneWidget);
  });
}
