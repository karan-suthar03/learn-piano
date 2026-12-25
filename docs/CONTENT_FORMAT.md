# Course content format

All lessons are JSON files under `assets/course/`. `assets/course/index.json`
lists the stages and, for each stage, its unit files in order:

```json
{"stages": [
  {"id": "stage1", "title": "First notes", "subtitle": "Find your way around the keys",
   "units": ["stage1/u01_keyboard.json", "stage1/u02_middle_c.json"]}
]}
```

Every file is checked by `test/content_test.dart`.

## Writing style

The app must never overwhelm a beginner (same rules as Learn Chess).

- One idea per lesson. 4-8 exercises, 2-5 minutes.
- `prompt`: one short sentence, at most 110 characters. Say what to do.
- `explain` (after a correct answer): at most 220 characters. Say *why*.
  No jargon before it is taught; explain a new word once.
- Hints are nudges, never the answer.
- Warm, calm tone; at most one exclamation mark per lesson.
- Start guided (`show`, then an easy task), end open.

## Pitches

Pitches are spelled strings: `C4` is middle C, `F#3`, `Bb4`, `Ex5` (double
sharp), `Abb3`. Octaves change at C (B3 is just below C4). The on-screen
keyboard plays C2 to C7.

## Unit file

```json
{
  "id": "s1u01",
  "title": "The keyboard",
  "subtitle": "Black keys in twos and threes",
  "lessons": [ {
    "id": "s1u01-l1",
    "title": "Twos and threes",
    "goal": "Find groups of black keys.",
    "intro": "optional, <= 220 chars",
    "checkpoint": false,
    "exercises": [ ... ]
  } ]
}
```

## Exercises

Every exercise has `id` (lesson id + `-e` + number), `type`, `prompt`.
Optional on all: `hints` (1-3 nudges), `explain`, `pattern` (kebab-case id of
the skill practised, e.g. `find-c`, `treble-line-notes`, `ear-m3`; exercises
sharing a pattern are reused in spaced review, so every task needs one),
`keys` (keyboard range shown, e.g. `"C3-C5"`, default `"C3-C5"`), `labels`
(`true` shows letter names on the keys), `bpm` (tempo of every Listen
button and of rhythm/tempo judging, default 80), `instrument` (timbre of
Listen buttons: `piano` default, `soft`, `organ`, `bell`, `pure` = sine;
use it to compare timbres in listening demos), `marks` (keys to tint:
`{"C4":"focus"}`, kinds `focus`, `good`, `hint`), `staff` (see below).

`staff`: `{"clef": "treble"|"bass"|"grand", "key": "G" (key signature, major key
name, optional), "time": "4/4" (optional), "notes": [ ...events... ]}`.
An event is `"C4/q"` (pitch/duration) or `"C4+E4+G4/h"` (chord) or `"r/q"`
(rest). Durations: `w` whole, `h` half, `q` quarter, `8` eighth, `16`
sixteenth; add `.` for dotted (`h.`). Barlines are drawn from `time`.

Full event syntax: `[~]pitches/duration[t][.][.s][>][~][:dynamic]`.

| Suffix | Meaning | Example |
| --- | --- | --- |
| `t` | triplet: 2/3 of the length (`8t`, `qt`, `ht`, `16t`). Write them in full groups of three (`qt qt qt` or mixed, e.g. `qt 8t 8t`); a bracket with "3" is drawn over each group | `"C4/8t","D4/8t","E4/8t"` |
| `~` | tied to the next event (same pitches). Drawn as a curve; played as one held note; the second note is not tapped or played again (rhythm and sequence steps skip it). `~` may also be a prefix (`~C4/h`) with the same meaning | `"C4/h~","C4/q"` |
| `.s` | staccato: dot on the note, played short | `"C4/q.s"`, dotted: `"C4/q..s"` |
| `>` | accent: wedge on the note, played a little louder | `"C4/q>"` |
| `:pp` `:p` `:mp` `:mf` `:f` `:ff` | dynamic, from this note on (velocity .2 .35 .5 .65 .8 1.0; unmarked = .8). The mark is drawn under the staff where it changes | `"C4/q:f"` |

Rests take only `t`, `.` and a dynamic. Order matters only as listed above
(`"C4/qt.s>~:ff"` is the longest form). With triplets a full bar may add up
to e.g. `3.9999` beats; that is fine.

### show
A card that explains; the learner taps Next. Uses `staff`, `marks`, `play`
(list of events to hear on a Listen button).

```json
{"id":"s1u02-l1-e1","type":"show","prompt":"Middle C sits just left of the two black keys in the middle.","keys":"C3-C5","marks":{"C4":"focus"},"play":["C4/q"]}
```

### key
Tap a key. `answer`: list of acceptable pitches. `anyOctave: true` accepts the
same pitch class anywhere (`"C"` style answers are not allowed; write a pitch,
e.g. `"C4"`, and set `anyOctave`).

```json
{"id":"s1u01-l2-e2","type":"key","prompt":"Tap any C.","answer":["C4"],"anyOctave":true,"pattern":"find-c"}
```

### sequence
Play notes in order on the keyboard. `answer`: list of pitches (or chords
`"C4+E4+G4"`, all keys of a chord must be tapped, any order, before moving
on). `anyOctave` allowed. Usually paired with `staff` showing the same notes,
or `play` to hear it first (echo).

```json
{"id":"s2u01-l3-e4","type":"sequence","prompt":"Play this melody.","staff":{"clef":"treble","notes":["C4/q","D4/q","E4/h"]},"answer":["C4","D4","E4"],"pattern":"read-c-position"}
```

### choice
Multiple choice. `options`: list of strings; `answer`: index of the right one.
Use with `staff` ("Which note is this?"), `play` (ear training: the learner can
replay), or text alone (theory). `optionPlay` (optional, one list of events
per option) puts a speaker button beside each option so the learner can hear
it ("which is louder / brighter / higher?").

```json
{"id":"s1u06-l2-e3","type":"choice","prompt":"Which one is louder?","options":["First","Second"],"optionPlay":[["C4/h:p"],["C4/h:f"]],"answer":1,"pattern":"ear-loud-soft"}
```

```json
{"id":"s2u02-l1-e3","type":"choice","prompt":"Which note is this?","staff":{"clef":"treble","notes":["G4/w"]},"options":["E","F","G","A"],"answer":2,"pattern":"treble-line-notes"}
```

Wait mode is the default: the app waits for each right note, with no timing
pressure (`"mode": "wait"` may be written explicitly). `"tempoMode": true`
(or `"mode": "tempo"`) also scores timing: once the notes are all right,
the gaps between them are compared with the staff rhythm at `bpm` (the first
note sets the start; `tolerance` ms, at least 200). Out of time still
solves the exercise but counts as a mistake. Needs `staff`.

```json
{"id":"s3u02-l4-e5","type":"sequence","prompt":"Play it in time.","staff":{"clef":"treble","time":"4/4","notes":["C4/q","D4/q","E4/h~","E4/w"]},"answer":["C4","D4","E4"],"bpm":72,"tempoMode":true,"pattern":"read-c-position"}
```

### degree
Scale-degree ear training. `key`: major key name (`"G"`). The app plays the
cadence I-IV-V-I in that key, then the events in `play` (the target). The
learner either taps the key (`answer`: pitches, `anyOctave` defaults to
`true` here) or, when `options` is given, picks one (`answer`: index). There
are two Listen buttons: key-and-note and just-the-note. Answers are always a
key tap or a choice.

```json
{"id":"s4u03-l1-e2","type":"degree","prompt":"Find the note you hear.","key":"C","play":["E4/h"],"answer":["E4"],"pattern":"degree-3"}
{"id":"s4u03-l1-e3","type":"degree","prompt":"Which degree is it?","key":"G","play":["D4/h"],"options":["1","3","5"],"answer":2,"pattern":"degree-5"}
```

### rhythm
Tap a rhythm in time. `staff.notes` gives the rhythm (pitches are ignored; use
`B4`), `bpm` (default 80), `countIn` beats (default from the time signature).
A metronome clicks; the learner taps a big pad. Each onset must be within
`tolerance` ms (default 140). Leading rests make a pickup: the first tap
comes after them. Tied notes are held, not tapped; triplets are timed
exactly.

```json
{"id":"s1u04-l2-e3","type":"rhythm","prompt":"Tap this rhythm.","staff":{"clef":"treble","time":"4/4","notes":["B4/q","B4/q","B4/h"]},"bpm":72,"pattern":"rhythm-quarter-half"}
```

### drill
A timed run of auto-generated items (endless practice inside a lesson).
`drill`: `"name-note"` (staff note, pick the letter), `"find-key"` (letter, tap
the key), `"interval-ear"`, `"chord-ear"`. `pool`: list of pitches (name/find)
or interval/chord names (ear). `count`: items (default 10). `clef` for
note drills.

```json
{"id":"s2u05-l1-e2","type":"drill","prompt":"Name 10 notes.","drill":"name-note","clef":"treble","pool":["C4","D4","E4","F4","G4"],"count":10,"pattern":"treble-c-to-g"}
```
