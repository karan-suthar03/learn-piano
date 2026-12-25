// Runs the app's sync code against a real server. Skipped unless
// LEARN_PIANO_SERVER is set, for example:
//
//   (cd server && go build -o /tmp/lcs . && /tmp/lcs serve --http 127.0.0.1:8091 --dir /tmp/lcs-data) &
//   LEARN_PIANO_SERVER=http://127.0.0.1:8091 flutter test test/sync/server_integration_test.dart
//
// Logins are rate limited on the server (2 every 3 seconds), so the test
// waits between them.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:learn_piano/progress/progress.dart';
import 'package:learn_piano/sync/api.dart';
import 'package:learn_piano/sync/sync_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

final url = Platform.environment['LEARN_PIANO_SERVER'];

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('two devices share one account through the real server', () async {
    final email = 'it-${DateTime.now().microsecondsSinceEpoch}@example.test';
    const password = 'a good password';

    Future<(Progress, SyncService)> device() async {
      final p = Progress();
      await p.load();
      final s = SyncService(
          api: PianoApi(url!, client: http.Client()),
          progress: p,
          debounce: Duration.zero,
          interval: Duration.zero);
      await s.start();
      return (p, s);
    }

    final (phone, phoneSync) = await device();
    phone.onboarded = true;
    phone.recordLesson('u01-l1', stars: 2, accuracy: 0.75);
    phone.recordPattern('middle-c', Recall.good);
    await phone.save();
    await phoneSync.signUp(email, password);
    expect(phoneSync.state, SyncState.idle, reason: phoneSync.message);

    await Future<void>.delayed(const Duration(milliseconds: 3200));
    SharedPreferences.setMockInitialValues({});
    final (web, webSync) = await device();
    await webSync.logIn(email, password);
    expect(webSync.state, SyncState.idle, reason: webSync.message);
    expect(web.lessons['u01-l1']?.stars, 2);
    expect(web.cards['middle-c']?.reviews, 1);

    web.recordLesson('u01-l2', stars: 3, accuracy: 1);
    await web.save();
    await webSync.syncNow();
    await phoneSync.syncNow();
    expect(phone.isDone('u01-l2'), isTrue, reason: phoneSync.message);

    await Future<void>.delayed(const Duration(milliseconds: 3200));
    await expectLater(
        PianoApi(url!).logIn(email, 'wrong password'),
        throwsA(isA<ApiException>().having((e) => e.kind, 'kind', ApiError.badLogin)));

    await phoneSync.deleteAccount();
    expect(phoneSync.signedIn, isFalse);
  }, skip: url == null ? 'Set LEARN_PIANO_SERVER to run against a server' : null,
      timeout: const Timeout(Duration(minutes: 1)));
}
