import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:study_lingo/core/session/current_user.dart';
import 'package:study_lingo/features/auth/domain/repositories/auth_repository.dart';
import 'package:study_lingo/features/learning/data/prefs_study_store.dart';
import 'package:study_lingo/features/learning/domain/entities/position.dart';
import 'package:study_lingo/features/learning/domain/entities/unit.dart';
import 'package:study_lingo/features/learning/presentation/bloc/sync_cubit.dart';

import '../../helpers/fake_auth_repository.dart';
import '../../helpers/fake_study.dart';

class _PickyServer extends FakeStudyRepository {
  /// Status by attempt id.
  final refuse = <String, int?>{};
  void Function()? onSend;

  @override
  Future<void> sendAttempt(String lang, Json attempt) async {
    onSend?.call();
    if (refuse.containsKey(attempt['id'])) {
      throw AuthException('Lỗi', status: refuse[attempt['id']]);
    }
    await super.sendAttempt(lang, attempt);
  }

  final batches = <String>[];

  @override
  Future<void> sendReviews(String lang, List<Json> reviews) async {
    batches.add('$lang ${reviews.map((r) => r['id']).join('+')}');
    await super.sendReviews(lang, reviews);
  }
}

void main() {
  const store = PrefsStudyStore();
  final user = FakeAuthRepository.user.id;
  late _PickyServer server;
  late SyncCubit sync;

  Outgoing attempt(String id, [String lang = 'en']) =>
      Outgoing(lang, {'id': id, 'unitId': 'u-$id'});
  Future<List<String>> waiting() async => [
    for (final o in await store.outbox(user)) o.id,
  ];

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    server = _PickyServer();
    sync = SyncCubit(
      server,
      store,
      CurrentUser()..value = FakeAuthRepository.user,
    );
    addTearDown(sync.close);
  });

  test('sends in order and tells that progress changed', () async {
    await sync.add(attempt('a'));
    await sync.add(attempt('b'));
    await sync.flush();
    expect([for (final o in server.sent) o.id], ['a', 'b']);
    expect(await waiting(), isEmpty);
    expect(sync.state, const SyncState(revision: 1));
  });

  test('keeps everything while the network is down, then sends it', () async {
    await sync.add(attempt('a'));
    await sync.add(attempt('b'));
    server.status = 0;
    await sync.flush();
    expect(sync.state, const SyncState(waiting: 2));

    server.status = null;
    await sync.flush();
    expect(await waiting(), isEmpty);
    expect(sync.state.waiting, 0);
  });

  test('stops at a server error so the order is kept', () async {
    server.refuse['a'] = 503;
    await sync.add(attempt('a'));
    await sync.add(attempt('b'));
    await sync.flush();
    expect(server.sent, isEmpty);
    expect(await waiting(), ['a', 'b']);
  });

  test('drops what the server refuses forever', () async {
    server.refuse.addAll({'a': 404, 'b': 409, 'c': 400});
    for (final id in ['a', 'b', 'c', 'd']) {
      await sync.add(attempt(id));
    }
    await sync.flush();
    expect(server.sent.single.id, 'd');
    expect(await waiting(), isEmpty);
  });

  test('sends reviews of one language together, up to 50', () async {
    for (var i = 0; i < 51; i++) {
      await sync.add(Outgoing.review('en', {'id': '$i'}));
    }
    await sync.add(const Outgoing.review('ja', {'id': 'x'}));
    await sync.add(attempt('a'));
    await sync.flush();
    expect(server.batches, [
      'en ${[for (var i = 0; i < 50; i++) i].join('+')}',
      'en 50',
      'ja x',
    ]);
    expect(server.sent.single.id, 'a');
    expect(await waiting(), isEmpty);
  });

  test('a hidden language waits without holding up the others', () async {
    server.refuse['a'] = 403;
    await sync.add(attempt('a', 'zh'));
    await sync.add(attempt('b'));
    await sync.flush();
    expect(server.sent.single.id, 'b');
    expect(await waiting(), ['a']);
  });

  test('also sends a lesson finished while it runs', () async {
    await sync.add(attempt('a'));
    server.onSend = () {
      server.onSend = null;
      sync.add(attempt('b'));
    };
    await sync.flush();
    expect([for (final o in server.sent) o.id], ['a', 'b']);
  });
}
