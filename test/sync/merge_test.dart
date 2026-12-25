import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:learn_piano/progress/progress.dart';
import 'package:learn_piano/sync/merge.dart';

/// A round trip through JSON text, like the server does (3.0 becomes 3).
Map<String, dynamic> viaServer(Map<String, dynamic> j) =>
    jsonDecode(jsonEncode(j).replaceAllMapped(RegExp(r'(\d)\.0([,}\]])'), (m) => '${m[1]}${m[2]}'))
        as Map<String, dynamic>;

void main() {
  var t = DateTime.utc(2026, 12, 23, 10);
  Progress device() => Progress(clock: () => t);

  setUp(() => t = DateTime.utc(2026, 12, 23, 10));

  /// Phone: onboarded, two lessons, review cards, practice time.
  Progress phone() {
    final p = device()..onboarded = true;
    p.recordLesson('s1-u1-l1', stars: 2, accuracy: 0.7);
    p.recordLesson('s1-u1-l2', stars: 3, accuracy: 1);
    p.recordPattern('middle-c', Recall.good);
    p.recordPattern('treble-g', Recall.again);
    p.addPracticeSeconds(360);
    p.testedOut.add('stage1');
    p.updatedAt = t;
    return p;
  }

  /// Web: same account, the next day, a different lesson, the middle-c card
  /// reviewed more, darker theme.
  Progress web() {
    t = DateTime.utc(2026, 12, 24, 18);
    final p = device()..onboarded = true;
    p.recordLesson('s1-u1-l1', stars: 3, accuracy: 0.6);
    p.recordLesson('s1-u2-l1', stars: 1, accuracy: 0.5);
    p.recordPattern('middle-c', Recall.good);
    p.recordPattern('middle-c', Recall.good);
    p.addPracticeSeconds(540);
    p.settings.theme = ThemePref.dark;
    p.settings.dailyMinutes = 20;
    p.updatedAt = t;
    return p;
  }

  test('keeps everything either device learned', () {
    final m = mergeProgress(phone().toJson(), web().toJson());
    final p = device()..applyJsonForTest(m);

    expect(p.onboarded, isTrue);
    expect(p.lessons.keys, containsAll(['s1-u1-l1', 's1-u1-l2', 's1-u2-l1']));
    // Best of both: stars from the web, accuracy from the phone.
    expect(p.lessons['s1-u1-l1']!.stars, 3);
    expect(p.lessons['s1-u1-l1']!.accuracy, 0.7);
    expect(p.cards.keys, containsAll(['middle-c', 'treble-g']));
    expect(p.cards['middle-c']!.reviews, 2, reason: 'the copy with more reviews');
    expect(p.activeDays, containsAll(['2026-12-23', '2026-12-24']));
    expect(p.secondsByDay['2026-12-23'], 360);
    expect(p.secondsByDay['2026-12-24'], 540);
    expect(p.totalMinutes, 15);
    expect(p.testedOut, {'stage1'});
    expect(p.settings.theme, ThemePref.dark, reason: 'settings from the later save');
    expect(p.settings.dailyMinutes, 20);
    expect(p.updatedAt, DateTime.utc(2026, 12, 24, 18));
  });

  test('gives the same answer in either order', () {
    final a = phone().toJson();
    final b = web().toJson();
    expect(canonical(mergeProgress(a, b)), canonical(mergeProgress(b, a)));
  });

  test('merging again changes nothing', () {
    final a = phone().toJson();
    final b = web().toJson();
    final m = mergeProgress(a, b);
    expect(sameProgress(mergeProgress(m, a), m), isTrue);
    expect(sameProgress(mergeProgress(m, b), m), isTrue);
    expect(sameProgress(mergeProgress(m, m), m), isTrue);
  });

  test('the same day practised on two devices keeps the larger time', () {
    final a = phone().toJson();
    final b = phone().toJson();
    (b['secs'] as Map)['2026-12-23'] = 900;
    expect((mergeProgress(a, b)['secs'] as Map)['2026-12-23'], 900);
    expect((mergeProgress(b, a)['secs'] as Map)['2026-12-23'], 900);
  });

  test('survives the server turning 3.0 into 3', () {
    final a = phone().toJson();
    final b = viaServer(web().toJson());
    final m = mergeProgress(a, b);
    expect(sameProgress(m, viaServer(m)), isTrue);
    final p = device()..applyJsonForTest(viaServer(m));
    expect(p.lessons['s1-u1-l2']!.accuracy, 1.0);
    expect(p.cards['middle-c']!.card.stability, isNotNull);
  });

  test('a copy that started over replaces the other, in either order', () async {
    final a = phone();
    await a.reset();
    final b = web().toJson();
    for (final m in [mergeProgress(a.toJson(), b), mergeProgress(b, a.toJson())]) {
      expect(m['ep'], 1);
      expect(m['lessons'], isEmpty);
      expect(m['cards'], isEmpty);
      expect(m['onboarded'], isFalse);
    }
  });

  test('a restored backup raises the epoch and wins', () async {
    final a = phone();
    final backup = web().export();
    expect(await a.import(backup), isTrue);
    expect(a.epoch, 1);
    final m = mergeProgress(phone().toJson(), a.toJson());
    expect((m['lessons'] as Map).keys, isNot(contains('s1-u1-l2')));
  });

  test('reads progress saved before accounts existed', () {
    final old = phone().toJson()
      ..remove('ep')
      ..remove('ua');
    final p = device()..applyJsonForTest(old);
    expect(p.epoch, 0);
    expect(p.updatedAt, isNull);
    expect(p.lessons, hasLength(2));
    final m = mergeProgress(old, web().toJson());
    expect((m['lessons'] as Map), hasLength(3));
  });

  test('keeps fields it does not know about', () {
    final a = {...phone().toJson(), 'future': 1};
    final m = mergeProgress(a, web().toJson());
    expect(m['future'], 1);
  });
}

extension on Progress {
  void applyJsonForTest(Map<String, dynamic> j) {
    // applySynced also writes to storage; without load() there is none.
    applySynced(j);
  }
}
