# Architecture (shared contract between modules)

Flutter app for Android and the web. Sister app of ../learn-chess: same calm
paper-and-walnut look (`lib/app/theme.dart`, `Palette`), same course
structure (stages > units > lessons > exercises), same spaced review (FSRS).
Fonts: Nunito (UI), Fraunces (headings), Bravura (SMuFL music glyphs, OFL).

Desktop / web keyboard support is required everywhere: computer keys play the
piano, Space/Enter = Next/Check, 1-4 pick choices, Space taps rhythms,
Esc goes back.

## Modules and owners

| File | What | API others rely on |
| --- | --- | --- |
| `lib/music/theory.dart` | pitches, intervals, scales, chords | `Pitch.parse`, `Pitch.fromMidi`, `.midi`, `.step`, `.display`, `isBlack`, `frequency`, `transpose`, `scale`, `chord`, `Interval.all` |
| `lib/music/notation.dart` | staff events | `StaffEvent.parse("C4/q")`, `.pitches`, `.beats`, `.isRest`; `Staff.fromJson`, `Clef`, `keySignatureCount`, `keySignatureLetters` |
| `lib/lessons/model.dart` | course JSON | `Course.load(rootBundle)`, `Course.stages/lessons/lessonById/byPattern`, `Stage`, `Unit`, `Lesson`, `Exercise`, `ExerciseType`, `KeyMark` |
| `lib/app/audio.dart` | sound | see below |
| `lib/widgets/piano_keyboard.dart` | on-screen keyboard | see below |
| `lib/widgets/staff_view.dart` | staff painter | see below |
| `lib/progress/progress.dart` | saved progress, FSRS | see below |
| `lib/app/app_scope.dart` | InheritedWidget | `context.app.course / .progress / .audio`; `AppScope.read(context)` |
| `lib/screens/lesson_screen.dart` | plays a lesson | `LessonScreen({required Lesson lesson, List<Exercise>? exercises, String? title, bool isReview = false})` |
| `lib/screens/exercise_view.dart` | one exercise | `ExerciseView({required Exercise exercise, required void Function(bool firstTry) onDone, Key? key})` |

### Audio (`lib/app/audio.dart`)

```dart
enum Sfx { correct, wrong, star, lessonComplete, tick, tock }
class PianoAudio {
  static final PianoAudio instance;
  bool enabled; double volume;
  Future<void> init();                 // safe to call often; web: after first gesture
  void noteOn(int midi, {double velocity = 0.8});
  void noteOff(int midi);              // short release
  Future<void> playEvents(List<StaffEvent> events, {int bpm = 90, void Function(int index)? onEvent});
  void stopPlayback();
  void click({bool accent = false});   // metronome
  void sfx(Sfx s);
}
```
Never throws; silent in tests (`PianoAudio.silent()`).
Samples: `assets/sounds/piano/<midi>.ogg|wav` made by `tool/make_piano.py`.

### PianoKeyboard (`lib/widgets/piano_keyboard.dart`)

```dart
PianoKeyboard({
  required int low, required int high,     // MIDI, inclusive, start/end on white keys
  Map<int, KeyMark> marks = const {},      // tints
  Map<int, Color> flash = const {},        // e.g. green/red after a tap
  bool labels = false,                     // letter names on keys
  Set<int> pressed = const {},             // shown pressed (e.g. MIDI in / playback)
  void Function(int midi)? onDown, void Function(int midi)? onUp,
  bool computerKeys = true,                // A W S E D F T G Y H U J K O L P ; = C..E'
  bool sound = true,                       // plays PianoAudio itself
})
```
Multi-touch, glissando by dragging, scrolls horizontally if too narrow.

### StaffView (`lib/widgets/staff_view.dart`)

```dart
StaffView({
  required Staff staff,
  int? cursor,                     // index of the current event, highlighted
  Map<int, Color> eventColors = const {},
  bool letterNames = false,        // small letter under each note (early lessons)
  double height = 140,
})
```

### Progress (`lib/progress/progress.dart`, ChangeNotifier, shared_preferences)

```dart
enum Recall { again, hard, good, easy }
class Progress extends ChangeNotifier {
  Future<void> load();
  bool onboarded; void finishOnboarding();
  Settings settings;   // sound, volume, showLabels, theme (ThemePref), handedness
  LessonResult? result(String lessonId);    // stars 1-3, accuracy
  bool isUnlocked(Course c, Lesson l);
  void recordLesson(String lessonId, {required int stars, required double accuracy});
  void recordPattern(String pattern, Recall r, {String? exerciseId});
  List<String> duePatterns({DateTime? now});
  int streakDays; int minutesToday; void addPracticeSeconds(int s);
  // Accounts (lib/sync, docs/ACCOUNTS.md): toJson() is what is synced.
  int epoch; DateTime? updatedAt; VoidCallback? onSaved;
  Future<void> applySynced(Map<String, dynamic> j); Future<void> clearLocal();
}
```

Accounts and sync (`lib/sync/`, `lib/screens/account_screen.dart`,
`server/`) are described in `docs/ACCOUNTS.md`. `context.app.sync` is the
`SyncService`, null when the app is built without `SYNC_URL`.
