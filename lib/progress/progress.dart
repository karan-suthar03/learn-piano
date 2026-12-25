import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:fsrs/fsrs.dart' as fsrs;
import 'package:shared_preferences/shared_preferences.dart';

import '../lessons/model.dart';

/// How well the learner did on one review or practice item.
enum Recall { again, hard, good, easy }

enum ThemePref { system, light, dark }

enum Handedness { right, left }

/// What the learner plays on at home (asked once, in onboarding).
enum Instrument { none, digital, acoustic }

class LessonResult {
  LessonResult({required this.stars, required this.accuracy, required this.at});
  final int stars; // 1-3
  final double accuracy; // 0-1, first-try correct share
  final DateTime at;

  Map<String, dynamic> toJson() => {'s': stars, 'a': accuracy, 't': at.toIso8601String()};
  factory LessonResult.fromJson(Map<String, dynamic> j) => LessonResult(
        stars: (j['s'] as num).toInt(),
        accuracy: (j['a'] as num).toDouble(),
        at: DateTime.parse(j['t'] as String),
      );
}

/// A spaced-repetition card for one pattern (an idea, not one exercise).
class PatternCard {
  PatternCard({required this.pattern, required this.card, this.lastExercise, this.reviews = 0, this.lapses = 0});

  final String pattern;
  fsrs.Card card;
  String? lastExercise;
  int reviews;
  int lapses;

  Map<String, dynamic> toJson() =>
      {'p': pattern, 'c': card.toMap(), 'l': lastExercise, 'r': reviews, 'x': lapses};

  factory PatternCard.fromJson(Map<String, dynamic> j) {
    final c = Map<String, dynamic>.from(j['c'] as Map);
    // JSON on the web may turn doubles into ints.
    for (final k in ['stability', 'difficulty']) {
      if (c[k] is num) c[k] = (c[k] as num).toDouble();
    }
    return PatternCard(
      pattern: j['p'] as String,
      card: fsrs.Card.fromMap(c),
      lastExercise: j['l'] as String?,
      reviews: (j['r'] as num?)?.toInt() ?? 0,
      lapses: (j['x'] as num?)?.toInt() ?? 0,
    );
  }
}

class Settings {
  bool sound = true;
  double volume = 0.8;
  bool showLabels = false;
  ThemePref theme = ThemePref.system;
  Handedness handedness = Handedness.right;
  Instrument instrument = Instrument.none;
  int dailyMinutes = 10;

  Map<String, dynamic> toJson() => {
        'sound': sound,
        'volume': volume,
        'labels': showLabels,
        'theme': theme.name,
        'hand': handedness.name,
        'instrument': instrument.name,
        'daily': dailyMinutes,
      };

  void load(Map<String, dynamic> j) {
    sound = (j['sound'] as bool?) ?? sound;
    volume = (j['volume'] as num?)?.toDouble() ?? volume;
    showLabels = (j['labels'] as bool?) ?? showLabels;
    theme = ThemePref.values.asNameMap()[j['theme']] ?? theme;
    handedness = Handedness.values.asNameMap()[j['hand']] ?? handedness;
    instrument = Instrument.values.asNameMap()[j['instrument']] ?? instrument;
    dailyMinutes = (j['daily'] as num?)?.toInt() ?? dailyMinutes;
  }

  void reset() => load(Settings().toJson());
}

/// Everything the learner has done, saved on the device.
class Progress extends ChangeNotifier {
  Progress({DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  static const _key = 'piano_progress_v1';
  final DateTime Function() _clock;
  final _scheduler = fsrs.Scheduler(
    desiredRetention: 0.9,
    learningSteps: const [Duration(minutes: 10)],
    relearningSteps: const [Duration(minutes: 10)],
    enableFuzzing: false,
  );

  SharedPreferences? _prefs;

  /// Called after each [save], so an account can upload the change.
  VoidCallback? onSaved;

  /// Raised by [reset] and [import]: when two copies are merged, the one with
  /// the higher epoch replaces the other instead of being merged into it.
  int epoch = 0;

  /// When this copy was last saved.
  DateTime? updatedAt;

  bool onboarded = false;
  final Settings settings = Settings();
  final Map<String, LessonResult> lessons = {};
  final Map<String, PatternCard> cards = {};

  /// Stages the learner tested out of: everything up to and including them
  /// is open.
  final Set<String> testedOut = {};

  /// Days with practice (yyyy-mm-dd).
  final Set<String> activeDays = {};

  /// Seconds practised per day.
  final Map<String, int> secondsByDay = {};

  DateTime get now => _clock();

  static String dayKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    final raw = _prefs!.getString(_key);
    if (raw != null) {
      try {
        _fromJson(jsonDecode(raw) as Map<String, dynamic>);
      } catch (e) {
        debugPrint('Could not read saved progress: $e');
      }
    }
    notifyListeners();
  }

  void _fromJson(Map<String, dynamic> j) {
    _clear();
    epoch = (j['ep'] as num?)?.toInt() ?? 0;
    updatedAt = j['ua'] is String ? DateTime.tryParse(j['ua'] as String) : null;
    onboarded = (j['onboarded'] as bool?) ?? false;
    settings.load(Map<String, dynamic>.from((j['settings'] as Map?) ?? {}));
    lessons.addAll(((j['lessons'] as Map?) ?? {}).map(
        (k, v) => MapEntry(k as String, LessonResult.fromJson(Map<String, dynamic>.from(v as Map)))));
    cards.addAll(((j['cards'] as Map?) ?? {}).map(
        (k, v) => MapEntry(k as String, PatternCard.fromJson(Map<String, dynamic>.from(v as Map)))));
    testedOut.addAll(((j['out'] as List?) ?? const []).cast<String>());
    activeDays.addAll(((j['days'] as List?) ?? const []).cast<String>());
    secondsByDay.addAll(((j['secs'] as Map?) ?? {})
        .map((k, v) => MapEntry(k as String, (v as num).toInt())));
  }

  Map<String, dynamic> toJson() => {
        'v': 1,
        'ep': epoch,
        'ua': updatedAt?.toUtc().toIso8601String(),
        'onboarded': onboarded,
        'settings': settings.toJson(),
        'lessons': lessons.map((k, v) => MapEntry(k, v.toJson())),
        'cards': cards.map((k, v) => MapEntry(k, v.toJson())),
        'out': testedOut.toList(),
        'days': activeDays.toList(),
        'secs': secondsByDay,
      };

  Future<void> save() async {
    updatedAt = now;
    notifyListeners();
    await _prefs?.setString(_key, jsonEncode(toJson()));
    onSaved?.call();
  }

  /// Replaces this copy with [j] (merged with the account's copy) without
  /// counting it as a new change.
  Future<void> applySynced(Map<String, dynamic> j) async {
    _fromJson(j);
    notifyListeners();
    await _prefs?.setString(_key, jsonEncode(toJson()));
  }

  /// Clears this device after logging out. The account keeps its copy.
  Future<void> clearLocal() async {
    _clear();
    epoch = 0;
    updatedAt = null;
    notifyListeners();
    await _prefs?.setString(_key, jsonEncode(toJson()));
  }

  /// Progress as pretty JSON, for a backup.
  String export() => const JsonEncoder.withIndent(' ').convert(toJson());

  /// Replaces progress with an [export]ed copy. False if it can't be read.
  Future<bool> import(String text) async {
    final backup = toJson();
    try {
      final before = epoch;
      _fromJson(jsonDecode(text) as Map<String, dynamic>);
      // A restored backup replaces what the account holds.
      epoch = math.max(before, epoch) + 1;
      await save();
      return true;
    } catch (_) {
      _fromJson(backup);
      return false;
    }
  }

  /// Forgets all progress (settings stay, onboarding shows again).
  Future<void> reset() async {
    final keep = settings.toJson();
    _clear();
    settings.load(keep);
    // Starting over replaces what the account holds too.
    epoch++;
    await save();
  }

  void _clear() {
    onboarded = false;
    settings.reset();
    lessons.clear();
    cards.clear();
    testedOut.clear();
    activeDays.clear();
    secondsByDay.clear();
  }

  void finishOnboarding() {
    onboarded = true;
    save();
  }

  /// Changes settings and saves.
  void updateSettings(void Function(Settings s) change) {
    change(settings);
    save();
  }

  // Practice time and streak -------------------------------------------------

  void addPracticeSeconds(int s) {
    if (s <= 0) return;
    final k = dayKey(now);
    activeDays.add(k);
    secondsByDay[k] = (secondsByDay[k] ?? 0) + s;
    save();
  }

  int get minutesToday => (secondsByDay[dayKey(now)] ?? 0) ~/ 60;

  int get totalMinutes => secondsByDay.values.fold(0, (a, b) => a + b) ~/ 60;

  bool get practisedToday => activeDays.contains(dayKey(now));

  /// Consecutive days of practice ending today or yesterday.
  int get streakDays {
    var d = DateTime(now.year, now.month, now.day);
    if (!activeDays.contains(dayKey(d))) d = d.subtract(const Duration(days: 1));
    var count = 0;
    while (activeDays.contains(dayKey(d)) && count < 10000) {
      count++;
      d = DateTime(d.year, d.month, d.day - 1);
    }
    return count;
  }

  // Lessons ------------------------------------------------------------------

  LessonResult? result(String lessonId) => lessons[lessonId];

  bool isDone(String lessonId) => lessons.containsKey(lessonId);

  /// Keeps the best stars and accuracy; marks today as practised.
  void recordLesson(String lessonId, {required int stars, required double accuracy}) {
    final prev = lessons[lessonId];
    lessons[lessonId] = LessonResult(
      stars: math.max(stars.clamp(1, 3), prev?.stars ?? 0),
      accuracy: math.max(accuracy.clamp(0.0, 1.0), prev?.accuracy ?? 0),
      at: now,
    );
    activeDays.add(dayKey(now));
    save();
  }

  /// The first lesson not finished yet (that is open), or null when all done.
  Lesson? nextLesson(Course course) {
    for (final l in course.lessons) {
      if (!isDone(l.id) && isUnlocked(course, l)) return l;
    }
    return null;
  }

  /// Lessons open in order: the first one, then each after the previous is
  /// finished. Stages tested out of (and all before them) are open too.
  bool isUnlocked(Course course, Lesson lesson) {
    if (isDone(lesson.id)) return true;
    if (testedOut.isNotEmpty) {
      var lastOut = -1;
      for (var i = 0; i < course.stages.length; i++) {
        if (testedOut.contains(course.stages[i].id)) lastOut = i;
      }
      for (var i = 0; i <= lastOut; i++) {
        if (course.stages[i].units.any((u) => u.lessons.contains(lesson))) return true;
      }
    }
    Lesson? prev;
    for (final l in course.lessons) {
      if (identical(l, lesson) || l.id == lesson.id) {
        if (prev == null) return true;
        if (isDone(prev.id)) return true;
        // The first lesson of a stage opens after testing out of the one before.
        return testedOut.isNotEmpty && _stageStartAfterTestOut(course, l);
      }
      prev = l;
    }
    return false;
  }

  bool _stageStartAfterTestOut(Course course, Lesson l) {
    for (var i = 1; i < course.stages.length; i++) {
      final s = course.stages[i];
      final first = s.units.isEmpty || s.units.first.lessons.isEmpty ? null : s.units.first.lessons.first;
      if (first?.id == l.id) return testedOut.contains(course.stages[i - 1].id);
    }
    return false;
  }

  /// Opens a stage (and those before it) after passing its checkpoint early.
  void testOut(Stage stage) {
    testedOut.add(stage.id);
    save();
  }

  /// Finished lessons and total lessons in a stage.
  (int done, int total) stageCount(Stage s) {
    var done = 0, total = 0;
    for (final u in s.units) {
      for (final l in u.lessons) {
        total++;
        if (isDone(l.id)) done++;
      }
    }
    return (done, total);
  }

  int get totalStars => lessons.values.fold(0, (a, r) => a + r.stars);

  // Spaced review ------------------------------------------------------------

  fsrs.Rating _rating(Recall r) => switch (r) {
        Recall.again => fsrs.Rating.again,
        Recall.hard => fsrs.Rating.hard,
        Recall.good => fsrs.Rating.good,
        Recall.easy => fsrs.Rating.easy,
      };

  /// Records practice of a pattern (from a lesson, review or drill).
  void recordPattern(String pattern, Recall r, {String? exerciseId}) {
    final when = now.toUtc();
    final pc = cards[pattern] ??=
        PatternCard(pattern: pattern, card: fsrs.Card(cardId: pattern.hashCode, due: when));
    pc.card = _scheduler.reviewCard(pc.card, _rating(r), reviewDateTime: when).card;
    pc.reviews++;
    if (r == Recall.again) pc.lapses++;
    if (exerciseId != null) pc.lastExercise = exerciseId;
    save();
  }

  /// Patterns due for review now, most overdue first.
  List<String> duePatterns({DateTime? now}) {
    final t = (now ?? this.now).toUtc();
    final due = cards.values.where((c) => !c.card.due.isAfter(t)).toList()
      ..sort((a, b) => a.card.due.compareTo(b.card.due));
    return [for (final c in due) c.pattern];
  }

  /// When the next review falls due (null if nothing is scheduled).
  DateTime? get nextDue {
    DateTime? best;
    for (final c in cards.values) {
      if (best == null || c.card.due.isBefore(best)) best = c.card.due;
    }
    return best?.toLocal();
  }

  /// Chance the learner still remembers a pattern right now (0-1).
  double retrievability(PatternCard c) =>
      _scheduler.getCardRetrievability(c.card, currentDateTime: now.toUtc());

  /// Patterns remembered well with a stable memory.
  int get strongPatterns =>
      cards.values.where((c) => (c.card.stability ?? 0) >= 7 && retrievability(c) >= 0.85).length;
}
