import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_lingo/app/app.dart';
import 'package:study_lingo/config/router/app_router.dart';
import 'package:study_lingo/config/router/route_names.dart';
import 'package:study_lingo/core/constants/app_icons.dart';
import 'package:study_lingo/features/japanese/writing/presentation/widgets/character_widgets.dart';
import 'package:study_lingo/features/learning/domain/repositories/study_store.dart';
import 'package:study_lingo/config/di/service_locator.dart';
import 'package:study_lingo/core/session/current_user.dart';

import '../../../helpers/draw.dart';
import '../../../helpers/fake_script.dart';
import '../../../helpers/test_di.dart';

/// Looks up, writes and reviews characters in the real app with a fake server.
void main() {
  setUp(useTestServiceLocator);

  Future<void> open(WidgetTester tester, String page) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await signInForTest();
    appRouter.go(RouteNames.centerSection('ja', page));
    await tester.pumpWidget(const StudyLingoApp());
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String label) async {
    await tester.ensureVisible(find.text(label).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(label).last);
    await tester.pumpAndSettle();
  }

  Finder tile(String symbol) =>
      find.byWidgetPredicate((w) => w is CharacterTile && w.symbol == symbol);

  testWidgets('the chart leads to a character and back', (tester) async {
    await open(tester, 'hiragana');
    expect(find.text('Bắt đầu ở đây: a'), findsOneWidget);
    expect(tile('シ'), findsNothing);
    await tap(tester, 'Âm ghép');
    expect(tile('きゃ'), findsOneWidget);
    expect(tile('あ'), findsNothing);
    await tap(tester, '46 chữ cơ bản');
    await tester.tap(tile('さ'));
    await tester.pumpAndSettle();
    await tap(tester, 'Chi tiết');
    expect(find.text('Hiragana: sa'), findsOneWidget);
    expect(find.text('Dễ nhầm với'), findsOneWidget);
    expect(find.text('3 nét'), findsOneWidget);
    await tester.ensureVisible(tile('き'));
    await tester.pumpAndSettle();
    await tester.tap(tile('き'));
    await tester.pumpAndSettle();
    expect(find.text('Hiragana: ki'), findsOneWidget);
    await tap(tester, 'Bảng Hiragana');
    expect(tile('あ'), findsOneWidget);
  });

  testWidgets('kana are checked at the last stroke and go on by themselves', (
    tester,
  ) async {
    await open(tester, 'hiragana/practice?chars=%E3%81%82%E3%81%8D');
    expect(find.text('Viết chữ a'), findsOneWidget);
    await drawStrokes(tester, strokesOf('あ'));
    expect(find.text('Viết đúng rồi'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Viết chữ ki'), findsOneWidget);

    // The first two strokes swapped.
    final [a, b, ...rest] = strokesOf('き');
    await drawStrokes(tester, [b, a, ...rest]);
    expect(find.text('Chưa đúng, thử lại nhé'), findsOneWidget);
    await tap(tester, 'Viết lại');
    await drawStrokes(tester, strokesOf('き'));
    await tap(tester, 'Chữ kế tiếp');
    expect(find.text('Viết đúng 2/2 chữ'), findsOneWidget);
    expect(tile('き'), findsOneWidget);
    expect(tile('あ'), findsNothing);

    final sent = [for (final (_, body) in fakeStudy.script.posted) body];
    expect([for (final s in sent) s['itemId']], ['kana-あ', 'kana-き']);
    expect([for (final s in sent) s['tries']], [1, 2]);
    expect(sent.first['issues'], isEmpty);
    expect(sent.first['strokeDataVersion'], 'ja-1');
    await tap(tester, 'Viết lại 1 chữ');
    expect(find.text('Viết chữ ki'), findsOneWidget);
  });

  testWidgets('a kanji is watched, traced and then written', (tester) async {
    await open(tester, 'kanji/practice?chars=%E6%97%A5');
    expect(find.text('nhật: mặt trời, ngày'), findsOneWidget);
    await tap(tester, 'Từng nét');
    await tester.tap(find.widgetWithText(FilledButton, 'Tô theo'));
    await tester.pumpAndSettle();
    final model = strokesOf('日');
    await drawStrokes(tester, [model[2]]);
    expect(find.text('Đó là nét 3. Tô nét 1 trước nhé.'), findsOneWidget);
    await drawStrokes(tester, [model[0].reversed.toList()]);
    expect(find.text('Nét 1 bắt đầu từ đầu có đánh số.'), findsOneWidget);
    await drawStrokes(tester, model);
    await tester.tap(find.widgetWithText(FilledButton, 'Tự viết'));
    await tester.pumpAndSettle();
    await tap(tester, 'Gợi ý nét');
    await drawStrokes(tester, model.sublist(0, 3));
    await tap(tester, 'Kiểm tra');
    expect(find.text('3/4, thiếu nét 4'), findsOneWidget);
    await tap(tester, 'Chữ kế tiếp');
    final (path, body) = fakeStudy.script.posted.single;
    expect(path, '/handwriting');
    expect(body, containsPair('passed', false));
    expect(body, containsPair('usedHint', true));
    expect(body, containsPair('issues', ['thieu-net']));
  });

  testWidgets('without a network the result waits on the device', (
    tester,
  ) async {
    await open(tester, 'hiragana/practice?chars=%E3%81%82');
    fakeStudy.status = 0;
    await drawStrokes(tester, strokesOf('あ'));
    await tap(tester, 'Chữ kế tiếp');
    expect(find.textContaining('sẽ được gửi khi có mạng'), findsOneWidget);
    final waiting = await getIt<StudyStore>().outbox(
      getIt<CurrentUser>().value!.id,
    );
    expect(waiting.single.handwriting, containsPair('itemId', 'kana-あ'));
    // Leaves no timer behind.
    fakeStudy.status = null;
    await tester.pump(const Duration(seconds: 31));
    await tester.pumpAndSettle();
    expect(fakeStudy.script.posted, hasLength(1));
  });

  testWidgets('reviews by reading and writing', (tester) async {
    fakeStudy.script.due.addAll([
      ('あ', 'read'),
      ('日', 'read'),
      ('き', 'write'),
      ('さ', 'write'),
      ('日', 'write'),
    ]);
    await open(tester, 'writing');
    expect(find.text('Hôm nay: 3 Hiragana, 2 Kanji'), findsOneWidget);
    await tap(tester, 'Ôn ngay');
    // By keyboard, as on a tablet.
    await tester.sendKeyEvent(LogicalKeyboardKey.digit2, character: '2');
    await tester.pumpAndSettle();
    expect(find.text('Đúng rồi'), findsOneWidget);
    await tap(tester, 'Tiếp tục');
    await tap(tester, 'khác');
    expect(find.text('Đáp án: nhật: mặt trời, ngày'), findsOneWidget);
    await tap(tester, 'Tiếp tục');

    await drawStrokes(tester, strokesOf('き'));
    await tap(tester, 'Tiếp tục');
    // One more try after a mistake, then it counts as hard.
    await drawStrokes(tester, [
      for (final s in strokesOf('さ')) s.reversed.toList(),
    ]);
    await tap(tester, 'Viết lại một lần');
    await drawStrokes(tester, strokesOf('さ'));
    await tap(tester, 'Tiếp tục');
    await tap(tester, 'Không viết được lúc này');
    expect(find.text('Nhớ ngay 3/4 thẻ'), findsOneWidget);
    expect([for (final r in fakeStudy.reviews) r['rating']], [3, 1, 3, 2]);
  });

  testWidgets('passing the Kana test leads on', (tester) async {
    await open(tester, 'writing/test');
    await tap(tester, 'Làm bài');
    await tap(tester, 'a');
    fakeStudy.status = 0;
    await tap(tester, 'Tôi không biết chữ này');
    expect(find.text('Không kết nối được máy chủ.'), findsOneWidget);
    fakeStudy.status = null;
    await tap(tester, 'Thử lại');
    expect(find.text('Bạn đọc tốt Kana rồi!'), findsOneWidget);
    final (_, body) = fakeStudy.script.posted.single;
    expect(
      [for (final a in body['answers'] as List) (a as Map)['romaji']],
      ['a', ''],
    );
  });

  testWidgets('kanji are found and grouped', (tester) async {
    await open(tester, 'kanji');
    await tester.enterText(find.byType(TextField), 'Nhật');
    await tester.pumpAndSettle();
    expect(tile('日'), findsOneWidget);
    expect(tile('本'), findsNothing);
    await tester.tap(tile('日'));
    await tester.pumpAndSettle();
    expect(find.text('nhật'), findsOneWidget);
    await tester.tap(find.byIcon(AppIcons.chevronLeft));
    await tester.pumpAndSettle();
    // The search is still there.
    await tap(tester, 'Số nét');
    expect(find.text('4 nét'), findsOneWidget);
    expect(find.text('5 nét'), findsNothing);
  });
}
