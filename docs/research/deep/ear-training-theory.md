# Ear Training and Music Theory: Deep Research for a Self-Paced Piano App

Scope: how to teach aural skills and theory from beginner to advanced in a self-paced app. This covers the evidence on interval learning, functional (scale-degree) hearing, absolute versus relative pitch, dictation, and how existing apps structure their drills. It also covers adaptive selection, interleaving and feedback timing, plus a concrete curriculum, drill specs and algorithm for this app.

Evidence labels used below:
- **[R]** peer-reviewed experimental research.
- **[P]** established pedagogy from textbooks, method authors or dissertations, with little controlled evidence.
- **[A]** observed app design.
- **[D]** my design recommendation, inferred from the above.

---

## 1. Key findings (executive summary)

1. **Train scale degrees in a key before intervals in isolation.** The main pedagogical traditions all treat tonal function as the target skill: Karpinski's college aural-skills model, movable-do and Kodály, Gordon's audiation, and Benbassat's Functional Ear Training. Intervals are a secondary, derived skill [P]. Even a JMTP commentator who downplays the fixed-versus-movable syllable debate argues that "the entire job of sightsinging is context sensitivity" and that what matters is teaching tendencies [P] ([JMTP](https://journals.ou.edu/jmtp/article/download/742/1583/1573)). The app should establish the key with a cadence first, then ask about notes.
2. **Reference songs help early on but may hide weaker learning.** Wong, Chen and Lim (2021) taught novices six interval types. With reference songs and singing allowed, interleaved and blocked schedules came out the same. Without those aids, interleaving clearly beat blocking [R] ([Psychology of Music 49(4)](https://ink.library.smu.edu.sg/soss_research/4316); [SAGE](https://sage.cnpereading.com/doi/10.1177/0305735620922595)). Treat songs as an optional, listen-only scaffold (the learner hears the song clip and never sings it) and remove it later. Do not make songs the core method. Secondary summaries also note that song associations are "quite limited in scope" ([Wikipedia: Interval recognition](https://en.wikipedia.org/wiki/Interval_recognition)).
3. **Interleave confusable categories, and expect learners to dislike it.** In the Wong studies most participants wrongly judged blocking to be more effective [R]. The discriminative-contrast account holds that interleaving helps most when categories are highly similar, while blocking helps dissimilar categories ([Carvalho and Goldstone 2014, Mem Cogn](https://link.springer.com/article/10.3758/s13421-013-0371-0); [Brunmair and Richter-style review, PBR 2020](https://link.springer.com/content/pdf/10.3758/s13423-020-01838-0.pdf)) [R]. Design rule: introduce a new item blocked for a few trials, then interleave it with its nearest confusers, such as M3 with m3, 4 with b6, or V with V7.
4. **Feedback should be immediate, and should show the correct answer.** Delays of 2.5 s or more strongly impair implicit (information-integration) category learning, while rule-based learning tolerates delays of up to 10 s ([Maddox, Ashby and Bohil 2003](https://link.springer.com/article/10.3758/BF03200461); [review, PMC3560315](https://pmc.ncbi.nlm.nih.gov/articles/PMC3560315)) [R]. Fully informative feedback, which shows the correct category after an error, reduces the penalty ([Dunn, Newell and Kalish 2012](https://cogsci.syr.edu/wp-content/uploads/2021/03/DunnNK2012.pdf)) [R]. Hearing chord quality and scale degree is mostly implicit category learning, so feedback should arrive within about 500 ms, with replay of the correct answer next to the learner's answer.
5. **Absolute pitch is not a realistic goal for most adults. Do not market it.** Van Hedger, Heald and Nusbaum (2019) trained adults with high auditory working memory for 8 weeks. Some reached AP-level performance and kept it for months, but most improved only modestly [R] ([PLOS ONE](https://pubmed.ncbi.nlm.nih.gov/31550277/); [PMC](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC6759182/)). Wong et al. (2020) trained adults for 12 to 40 hours and found classic perceptual-learning signatures. Learners averaged about 7 to 9 of 12 pitches, with learning that depended on the training stimuli and lasted 1 to 3 months [R] ([APP 2020](https://link.springer.com/article/10.3758%2Fs13414-019-01869-3); [Psychonomic featured](https://featuredcontent.psychonomic.org/from-pitchy-to-pitch-perfect-training-absolute-pitch-in-adults/)). A 2025 PBR study reported about 7 pitches at 90% or better after roughly 25 hours ([PBR](https://link.springer.com/article/10.3758/s13423-024-02620-2)). Relative and functional pitch is learnable by nearly everyone and is what music-making needs. AP-style pitch naming can be an optional advanced side-track.
6. **Dictation is a memory task, not just a perception task.** Karpinski's dictation model runs in order: hearing, short-term melodic memory, musical understanding, then notation. The memory stage relies on *extractive listening* and *chunking* [P] ([Karpinski, OUP](https://academic.oup.com/book/48998); [Chenette 2018, JMTP](https://journals.ou.edu/jmtp/article/download/543/1229/1221); [open textbook chapter](https://uen.pressbooks.pub/auralskills/chapter/chunking-and-extractive-listening/)). Chenette argues that working memory underlies all four stages. So dictation should grow in length in small steps (2, 3, 4, 6, 8 notes, then 2 bars, then 4 bars), with limited replays, and should teach chunking explicitly.
7. **Sound before symbol.** Gordon's Music Learning Theory puts aural/oral imitation first, then verbal association (syllables), then symbolic association (notation), then synthesis. Tonal and rhythm patterns are taught separately at first, and notation is delayed until an audiation vocabulary exists [P] ([Wikipedia: Gordon MLT](https://en.wikipedia.org/wiki/Gordon_music_learning_theory); [MSU dissertation](https://d.lib.msu.edu/etd/31042/FULL_TEXT/view)). For this piano app, which has no singing, the "oral" imitation step becomes keyboard echo: each pattern is heard and played back on the keyboard before it is read or named.

---

## 2. What the research says, topic by topic

### 2.1 Reference songs vs functional/scale-degree approach

- **Reference songs** (for example, "Here Comes the Bride" for P4) are near-universal in blogs and apps ([Musical U](https://www.musical-u.com/learn/interval-reference-songs-that-youve-actually-heard-of/); [Musicca chart](https://www.musicca.com/interval-song-chart)). They work as a mnemonic retrieval cue, but they are slow, often taking more than 1 s to recall the song and sing it internally. They also depend on direction (ascending versus descending songs) and on culture, and they hurt fluent recognition inside a melody.
- **Wong, Chen and Lim 2021** [R] is the only controlled study I found that bears directly on songs. Songs plus singing removed the measurable interleaving advantage, which suggests the songs carried performance during training. Without songs, learners had to build direct perceptual categories, and those benefited from interleaving. The authors conclude that context decides whether interleaving helps.
- **The functional approach** (Benbassat's Functional Ear Training, at [miles.be](https://www.miles.be/software/functional-ear-trainer-v2/)) plays a cadence to set the key, plays one note, and asks for its scale degree. After the answer, it plays the note resolving stepwise to the nearest tonic (for example 2-1, 4-3-2-1, 6-7-8). The publisher describes "a complete e-learning course that will teach you how to recognize tones in a major and minor context" and claims the method has "proven to be very effective", though I found no published study [A/P]. The idea has spread to other apps: the open-source NaturalEar ([posmlabs](https://posmlabs.github.io/NaturalEarTrainer/)) and courses at [Advancing Musician](https://advancingmusician.com/functional-ear-training) both build on it [A].
- **Why functional first** [D]: the skills that serve playing by ear, transcription and improvisation are "which degree is this" and "which chord function is this". An interval then becomes the distance between two known degrees. Karpinski lists *tonic inference* as a core component skill [P].
- **The fixed-do versus movable-do evidence is mixed.** One dissertation with 85 music majors found that fixed-do students sang more accurately at sight ([Hung 2012, USF](https://repository.usfca.edu/diss/38)). Taggart (JMTP) notes that movable do forces a tonic decision when the melody is unaccompanied [P]. For an app, the cleanest choice is **scale-degree numbers, with optional movable-do syllables as display labels only (never sung), and do-based minor**. FSU's handout recommends do-based minor for common-practice tonal music ([FSU handout](https://myweb.fsu.edu/nrogers/Handouts/Pitch_Solmization_Handout.pdf)). Letter names should appear alongside on the keyboard, so that fixed pitch names are learned too.

### 2.2 Absolute vs relative pitch learnability

- Adult AP learning is possible for a subset of people. It is predicted by auditory working memory ([Van Hedger et al. 2015/2019](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC6759182/)) and takes tens of hours ([Wong et al. 2020](https://rd.springer.com/content/pdf/10.3758/s13414-019-01869-3.pdf)). Whether it truly generalises across timbre and octave is still being studied, and a 2024/25 PBR paper questions some earlier interpretations ([PBR](https://link.springer.com/article/10.3758/s13423-024-02620-2)).
- [D] The app can offer an optional "Pitch Memory" side-track with single notes and no context, starting with 3 pitch classes (C, F#, A), using piano and multiple octaves. It should show honest expectations: "most adults reach 3–7 notes reliably after many hours". It must never block core progression.

### 2.3 Chord quality and cadence recognition

- [P/A] The common order is: major versus minor triad, then add diminished and augmented, then root-position versus inversions. After that come seventh chords (maj7, dom7, m7, then m7b5 and dim7) and finally extended chords. EarMaster's Beginner's Course runs pitch, rhythm, intervals, triads, then harmonic progressions ([EarMaster Wikipedia](https://en.wikipedia.org/wiki/EarMaster)) [A].
- Cadences (PAC, IAC, HC, plagal, deceptive) are best taught as *bass line plus soprano degree* problems in context, not as abstract chord labels [P]. Karpinski and most college curricula treat harmonic dictation as hearing the bass line (outer voices) plus Roman numeral function.
- [D] Confusers to interleave: maj versus min; dim versus min; aug versus maj; dom7 versus maj7; m7 versus dom7; HC versus PAC (does it end on 5 or 1 in the bass?); deceptive versus PAC (6 versus 1 in the bass); plagal versus authentic (4 versus 5 before 1).

### 2.4 Melodic and rhythmic dictation progressions

- EarMaster's Beginner's Course is a good model [A] ([EarMaster training modes](https://www.earmaster.com/24-support/cloud-student-support.html)). It moves through pitch dictation with 2, 3 and 4 notes, then melodic dictation. Each rhythm topic gets four drills in a row: **clapback, error detection, sight-reading, dictation** (for example lessons 7.6 to 7.9, "Two Beat Measures"). It also uses real-time pitch detection for sing-back and shows tuning lines.
- Karpinski [P]: shorten the stimulus to fit memory, teach "extract first and last notes, then contour, then fill in", and give the tonic and meter beforehand. Gordon [P]: rhythm patterns are learned in meter (duple, then triple) by chanting before notation.

### 2.5 How existing apps structure drills [A]

| App | Structure | Notable mechanics |
|---|---|---|
| musictheory.net / Tenuto | Lessons (theory explainers) plus about 24 customizable exercises, such as note, key signature, interval, scale and chord ID, and interval, scale and chord ear training ([Tenuto App Store](https://apps.apple.com/us/app/tenuto/id459313476)) | Free-config drills, no curriculum gating. Chord ear training asks for quality only; users request inversions and named chords. |
| Teoria.com | Tutorials plus configurable exercises (intervals, chords, scales, melodic and rhythmic dictation) | Tutorial/exercise pairing, configuration-heavy. |
| EarMaster | Courses broken into modules, then lessons. Beginner's Course, plus a Jazz course and workshops | Mic and MIDI input, sing-back with pitch tracking, rhythm tap with timing markers ([App Store](https://apps.apple.com/app/earmaster-music-theory/id1105030163)). |
| Functional Ear Trainer (Benbassat) | Learning mode and practice mode; major and minor context course | Cadence, then degree, then audible resolution to tonic. |
| Complete Ear Trainer | 150+ drills over 4 levels and 28 chapters, plus an easy mode with 50+ drills in 12 chapters. Unlock by earning 3 stars in each drill of a chapter, with 5 stars optional ([App Store](https://apps.apple.com/app/id1012455471)) | Gamified mastery gate, arcade mode of 21 random drills. |

Lessons for this app: (a) curriculum gating with stars works for motivation (Complete Ear Trainer). EarMaster's sing-back and mic features are out of scope, because this app has no singing. (b) Pair a theory explainer with each drill (musictheory.net). (c) Accept answers on the instrument, not just buttons (EarMaster). (d) Use resolution feedback (Benbassat).

### 2.6 Adaptive difficulty and spaced repetition

- **Elo / Rasch adaptive practice** (Pelánek 2016, [CAE-elo.pdf](https://www.fi.muni.cz/~xpelanek/publications/CAE-elo.pdf); [adaptive practice, UMUAI](https://www.fi.muni.cz/~xpelanek/publications/umuai-adaptive-practice.pdf); [EDM 2015](https://www.educationaldatamining.org/EDM2015/proceedings/full109-116.pdf)) [R]. Each answer is treated as a match between the learner and an item. Pelánek's adaptive-practice work targets a success rate of about 75% and varies the item mix. Caveats: Elo ratings are biased and their variance depends on context ([Bolsinova et al. 2025](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC12784335/)), so use them for item selection, not for grading claims.
- **Spacing** [R, general]: spaced retrieval beats massed practice for retention. Perceptual categories decay more slowly than facts, but they do drift. Hence the review queue in Section 5.

---

## 3. Theory teaching order and common misconceptions

### 3.1 Recommended theory order [P/D]

1. Pitch, the keyboard map, octaves, half and whole steps (heard, then seen).
2. Pulse, meter and basic durations (Gordon: rhythm separate from pitch).
3. The major scale as a set of **scale degrees** (1 to 7), with tendencies (7 to 1, 4 to 3, 2 to 1, 6 to 5).
4. The tonic triad (1-3-5) and the **I, IV and V chords as degree sets**. Roman numerals are introduced here, before intervals as named categories.
5. Intervals named as degree distances (1 to 3 is M3, 1 to b3 is m3). Generic interval number comes first, then quality.
6. Triad qualities and how they come out of the scale (diatonic triads ii, iii, vi, vii°). Key signatures and the circle of fifths.
7. Minor keys (natural, harmonic, melodic) and the leading tone.
8. Cadences, inversions and figured bass basics.
9. Seventh chords and V7 resolution, plus secondary dominants.
10. Modulation, borrowed chords, modes, then jazz extensions (ii-V-I, 9/11/13).

Answering "intervals before chords?": teach **scale degrees and I/IV/V before named intervals and chord qualities**. Interval naming, with its quality vocabulary, comes once degrees exist. Chord quality is easier to *hear* than many intervals: maj versus min triads are learned faster than m6 versus M6. That is why simple maj/min chord recognition can start early (Level 2 below), while full interval naming waits until Level 4.

### 3.2 Common misconceptions to address explicitly [P/D]

- "Sharp means black key." This fails for E#, B#, Cb and Fb. Drill white-key enharmonics.
- Interval size is counted by letter names, not semitones (C-E is a third, C-Fb is a diminished fourth). Learners confuse augmented fourths with diminished fifths.
- Treating "minor = sad" as the definition of chord quality. Quality is defined by its intervals, and mood depends on context.
- Thinking a key signature is the key. The same signature serves the relative major and minor, and the tonic must be inferred (Karpinski's tonic inference).
- Spelling Roman numerals from the bass note rather than the chord root when chords are in inversion.
- Hearing the melody note as the chord root. Teach the bass line explicitly.
- Expecting ascending and descending intervals to sound alike. Descending intervals are learned separately and are slower.
- "I don't have a good ear." Relative-pitch training reliably produces gains. Say so in onboarding.

---

## 4. Recommended progression (levels with exact item sets)

Each level contains several **drill families**. Unless noted otherwise, a drill's items are introduced 1 to 2 at a time in the order listed. The **mastery gate** for moving up a level is: 85% or higher accuracy over the last 40 trials of each drill family, a median response time under the level's target RT, and the item Elo condition from Section 5. Key centres rotate among C, G, F, D, Bb, A and Eb from Level 2 onwards, so that nothing gets anchored to absolute pitch.

### Level 0: Orientation (sound before symbol)
- **Higher/lower**: two notes 12, 7, 4, 2, then 1 semitone apart (staircase down to 1 semitone).
- **Same/different**: pairs of 2-note patterns.
- **Pulse tap**: tap along to music at 70, 90 and 110 bpm. Pass if inter-tap error is 60 ms or less.
- **Echo**: hear a 2-note pattern, then play it back on the keyboard. The notes are within 1-2-3 of C, and the keys are highlighted at first.

### Level 1: Tonic and the tonic triad (major)
- Context: I-IV-V-I cadence (block chords, about 2 s, 80 bpm).
- **Scale-degree ID, set A = {1, 3, 5}**: 1 and 5 first, then add 3. Note in the octave above the tonic, then across 2 octaves.
- **Resolution feedback**: after each answer, play the degree resolving to 1 (5-1 by leap, 3-2-1 stepwise).
- **Echo**: 3-note patterns from {1, 3, 5}, played back on the keyboard.
- **Rhythm**: quarter and half notes in 4/4. Do clapback, then error detection, then dictation of 1 bar (the EarMaster quartet).
- **Theory**: keyboard names, whole and half steps, the C major scale.

### Level 2: Full diatonic degrees (major)
- **Degree ID, set B = A ∪ {2, 7}** (neighbours of 1), then **set C = B ∪ {4, 6}**, which gives all 7.
- Confuser interleaves: (2, 3), (6, 7), (4, 5), (7, 1 an octave up).
- **Chord quality v1**: major versus minor triads in root position, isolated.
- **Echo/dictation**: 3 to 4 note diatonic stepwise melodies starting on 1, 3 or 5. Contour first (up/down/same), then degrees.
- **Rhythm**: add eighth pairs and the dotted half; 2/4 and 3/4.
- **Theory**: scale degrees, I/IV/V as degree sets, Roman numerals I, IV and V.

### Level 3: Functional harmony basics
- **Chord function ID in key**: I, IV and V after a cadence. Then add vi, then ii (I, ii, IV, V, vi). Block chords at first, then in close voice-leading.
- **Bass-line degree ID**: the 1-4-5-1 bass under chords.
- **Cadence ID v1**: authentic (V-I) versus half (ends on V), then add plagal (IV-I).
- **Two-note degree pairs**: hear two degrees in a row, name both. This is the bridge to intervals.
- **Melodic dictation on keyboard**: 4 to 6 notes, stepwise plus leaps within the tonic triad, 4/4, 2 bars.
- **Rhythm**: eighths, dotted quarter-eighth, quarter rests; 6/8 introduced as a feel (Gordon: triple meter).

### Level 4: Intervals as named categories
Teach melodic ascending first, then descending, then harmonic. Groups are chosen to separate confusers at first and then interleave them.
- **Set I1**: P8, P5, M3 (anchored as 1 to 8, 1 to 5 and 1 to 3).
- **Set I2**: add P4 and M2.
- **Set I3**: add m3. Interleave M3 and m3 intensively.
- **Set I4**: add M6 and m6. Interleave m6 with P5 and with M6.
- **Set I5**: add m2 and M7. Interleave M7 with P8.
- **Set I6**: add m7 and tritone (TT). Interleave m7 with M6, and TT with P4 and P5.
- Each set runs melodic up, then melodic down, then harmonic.
- **Reference songs**: offered as an optional hint button in I1 to I3 only. The hint is not available on gate tests (following Wong et al. 2021).
- **Chord quality v2**: maj, min, dim, aug, root position.
- **Theory**: interval quality spelling, key signatures up to 3 sharps and 3 flats.

### Level 5: Minor mode and chromatic degrees
- **Context**: minor cadence i-iv-V-i (harmonic minor V).
- **Degree ID in minor, do-based**: 1, b3, 5, then 2, 4, then b6, 7 (raised), then b7.
- **Chromatic degrees in major**: #4, b7, b3, b6, b2. Resolve them chromatically (#4 to 5, b7 to 6).
- **Chord function in minor**: i, iv, V, VI, III, ii°.
- **Inversions**: triads in root position, first inversion and second inversion (ask "which note is in the bass: 1, 3 or 5 of the chord").
- **Cadences v2**: add deceptive (V-vi) and the imperfect authentic cadence (soprano not on 1).
- **Melodic dictation**: 2 to 4 bars in minor and major, leaps of a 4th or 5th.
- **Rhythm**: sixteenths, syncopation, ties; 6/8 dictation.

### Level 6: Seventh chords and progressions
- **Seventh chord quality**: dom7 versus maj7 first, then add m7, then m7b5 and dim7.
- **Progression dictation**: 4-chord progressions from the set {I, ii, iii, IV, V, V7, vi} with inversions (I6, V6, I6/4 cadential). Answer bass degrees plus Roman numerals.
- **Secondary dominants**: V/V, V/vi and V/ii.
- **Two-voice dictation**: soprano and bass, 2 bars.
- **Theory**: figured bass basics, voice-leading rules, secondary dominants.

### Level 7: Advanced
- Modulation to closely related keys (identify the new key's function). Modes as scale-degree colour (Dorian 6, Mixolydian b7, Lydian #4, Phrygian b2).
- Jazz: ii-V-I in major and minor, extensions (9, b9, #11, 13), and tritone substitution.
- Four-part harmonic dictation and 8-bar melodic dictation with chromaticism.
- Recognising chords in real recordings (timbre variety).
- Optional AP side-track (see 2.2).

---

## 5. Adaptive algorithm recommendation

### 5.1 Model
Each **item** *i* is a fully specified prompt type, for example "degree 6, major, octave 4, piano timbre" or "m6 ascending melodic". Items have a difficulty *d_i*. Each learner has a skill θ_s per **drill family** *s* (degree ID, interval ID, and so on). Use the Rasch/Elo formulation (Pelánek 2016):

```
P(correct) = c + (1 - c) * σ(θ_s - d_i)        σ(x) = 1/(1+e^-x)
c = 1/k  (guess rate, k = number of answer choices on screen)
```

Update after each trial (correct = 1/0):
```
Δ = correct - P(correct)
θ_s ← θ_s + K_θ(n_s) * Δ
d_i ← d_i - K_d(n_i) * Δ
K(n) = a / (1 + b*n)   with a = 0.8, b = 0.05   (Pelánek's uncertainty function; n = attempts so far)
```

Also track a **per-learner per-item mastery** *m_si* separately, because confusers are personal:
```
m_si ← m_si + K_m * (correct - P_si)      K_m = 0.4
P_si = c + (1-c) σ(θ_s - d_i + m_si)
```

**Response-time adjustment** for fluency: a correct answer counts as 1 if RT ≤ T_target, and as `max(0.5, 1 - (RT - T_target)/ (2*T_target))` otherwise. Suggested T_target values: 2.0 s for degrees and chords, 2.5 s for intervals, and 1.5 s at Level 6 and above for familiar items. This pushes learners from slow song lookup toward direct recognition.

Initial difficulties come from priors (for example P8 at -1.0, P5 at -0.5, M3 at 0, m6 at +0.8, TT at +0.6, m7 at +0.9). They are then fitted globally from all users' data.

### 5.2 Item selection (each trial)

Score each item that is unlocked and eligible:
```
score_i = w1 * (1 - |P_si - 0.75| / 0.75)           # target ~75% success (Pelánek adaptive practice)
        + w2 * min(1, t_since_last_i / interval_i)  # spacing due-ness
        + w3 * confuser_bonus_i                      # item confused with the last item / recent errors
        - w4 * recency_penalty                       # don't repeat same item twice in a row
w1=1.0, w2=0.8, w3=0.6, w4=2.0
```
Sample proportionally to `exp(score/τ)`, with τ = 0.3, rather than always taking the top score. This keeps variety.

**The confuser matrix.** Keep a per-learner confusion count C[true][answered] with exponential decay (half-life 200 trials). Set `confuser_bonus_i` to the normalised C mass between *i* and the previous stimulus or recent errors. After an error on X answered as Y, schedule within the next 3 trials a **contrast pair**: play X, then Y, labelled and back-to-back (the discriminative contrast hypothesis). Then test either X or Y.

**Introducing a new item.** Add the item, play 3 labelled examples, then run 4 blocked trials with the item plus one dissimilar known item. Then move it into the interleaved pool alongside its nearest confusers. This is blocked first and interleaved after, matching the similarity-dependent findings. The next new item unlocks when every active item has P_si ≥ 0.8 and the session-level accuracy is 80% or higher.

### 5.3 Spaced review across sessions
For each item keep an interval value, `interval_i` (in days):
- Start at 1 day once the item is mastered (P_si ≥ 0.85 over at least 10 trials).
- After a correct review on a later day, multiply the interval by 2.2, or by 1.5 if the answer was correct but slow.
- After a lapse, set the interval to max(1, interval × 0.3) and set m_si -= 0.5.
- Each session opens with about 20% review items whose due date has passed (warm-up), and review items are mixed in throughout.

Simpler alternative: FSRS-lite with the same states. Do not try to be precise here, because perceptual skills drift slowly.

### 5.4 Session shape
- 5 to 10 minute sessions of about 40 to 60 trials. The context cadence is replayed every 8 to 10 trials, or whenever the key changes. A key change happens every 15 to 20 trials, so that degrees are learned relative to the key, not by absolute pitch.
- Metacognitive nudge: because learners believe blocking works better (Wong 2021), show a short note: "Mixing feels harder; it's working."

### 5.5 Mastery gates and stars
- 1 star: 70% accuracy. 2 stars: 80%. 3 stars: 90%, with median RT at or below T_target. This mirrors Complete Ear Trainer's 3-star chapter unlock.
- Level gate: each drill family in the level has 3 stars on a **gate test**. A gate test has 30 trials, no hints, interleaved items, random keys and 2 octaves.

---

## 6. Drill designs with parameters

### D1. Scale-degree ID after cadence (core drill, new exercise type)
- Context: I-IV-V7-I in close position at 90 bpm. Quarter-note chords, 0.6 s gap, then the target note. For minor, use i-iv-V7-i.
- Target: a single piano note, 1.2 s long, starting within the octave above the tonic. From Level 2, use a range of tonic -5 to tonic +12 semitones.
- Answer: an on-screen degree pad (1 to 7, with chromatic degrees later), **or** the learner plays the note on the keyboard. In keyboard mode, play-back counts as an answer when the right pitch class is played. Show the degree after.
- Feedback (within 300 ms or less): green or red. After an error, play the learner's degree and then the correct degree, each resolving to tonic, so the feedback is fully informative.
- Variants: (a) drone context (a sustained tonic plus fifth) instead of a cadence, at higher levels. (b) Context fading: the cadence plays only every N trials, with N rising from 1 to 10. (c) Two- and three-note degree sequences.
- Item set progression: {1,5}, then {1,3,5}, then +{2,7}, then +{4,6}, then minor, then chromatic. This is exactly the set progression in Section 4.

### D2. Melodic dictation on keyboard (new)
- Prompt: tonic chord plus a count-in (1 bar of clicks), then the melody. Lengths step up as 2, 3, 4, 6 and 8 notes, then 2 bars, then 4 bars. Tempo is 72 to 100 bpm. Replays: unlimited at Levels 0 to 2, 3 at Level 3, 2 at Level 5 and above.
- The learner plays the notes back on the on-screen keyboard or a MIDI keyboard. Pitch is graded first: an edit-distance alignment (Levenshtein on pitches) gives partial credit = 1 - edits/len. Rhythm is graded later as a separate dimension (onset quantised to a 16th-note grid).
- Scaffolds, faded with skill: show the first note, show the contour (an up/down arrow strip), give a chunk hint (a bar line), and highlight the keys in the scale. This follows Karpinski's extractive listening ("get first and last note, then contour, then fill").
- Generator: mostly stepwise motion (70%) with leaps within chord tones (30%). End on 1 or 3. Apply a melodic-tendency constraint (7 resolves to 1, 4 to 3 in at least 80% of cases).

### D3. Play-the-degree (keyboard production, replaces vocal sing-back)
- **App constraint: no singing or vocal exercises.** Every response is a key tap or an on-screen choice. Kodaly and Gordon use singing to externalise audiation [P]. Here the keyboard stands in for the voice: the learner has to *produce* the sound from inner hearing, not only recognise it.
- Tasks: (a) after the cadence, a prompt such as "play 5": the learner finds the degree on the keyboard with no audio preview. (b) Play an interval up or down from a given note. (c) Hear a short melody and play it back (as in D2). (d) "Audiate then check": the learner imagines the target, taps it, then hears it.
- Grading: correct pitch class first try = 1. A second try within 3 s = 0.5. Show the correct key, play the learner's note, then the right one (contrast feedback).
- Solfege syllables (do-re-mi) may appear as optional *labels* on the degree pad. The app never asks the learner to vocalise them.

### D4. Interval ID
- Root random in C3 to C5. Direction order: up, then down, then harmonic. Tone 0.8 s each, gap 0.1 s (melodic).
- Answer buttons show only the active set. The optional song hint is available only in I1 to I3 practice, never on gates.
- A "degree view" toggle shows the interval as degrees from the lower note (for example 1 to b6). This links intervals to the functional framework.

### D5. Chord quality and inversion
- Close position in the middle register, spread voicing later. Duration 1.5 s. Optional arpeggiated replay.
- Item progression: {maj, min}, then +dim, then +aug, then inversions, then 7ths {dom7, maj7}, then +m7, then +m7b5 and dim7.

### D6. Chord function and progression
- After the cadence, play 1 chord (then 2, then 4). Answer with Roman numerals plus the bass degree. The bass line can be isolated with a toggle (a "hear the bass" replay that solos the bottom voice). This is a strong scaffold for the bass-versus-melody misconception.

### D7. Cadence ID
- Two chords at the end of a 4-chord phrase. Categories: PAC, IAC, HC, plagal, deceptive. The feedback explanation names the deciding feature: "the bass went 5 to 6, so it's deceptive."

### D8. Rhythm quartet (per rhythm topic, EarMaster pattern)
1. **Clapback/tap-back**: tap on the spacebar, the keyboard or a key. Onset tolerance is ±60 ms at 80 bpm, scaled by the beat length (±0.08 beat).
2. **Error detection**: notation is shown, the audio differs at one spot, and the learner taps the wrong beat.
3. **Sight-reading**: tap the notated rhythm with a metronome.
4. **Dictation**: hear 1 to 2 bars, then build the rhythm from tiles.

Meter order: 4/4, 2/4, 3/4, 6/8, then mixed. Duration order: quarter and half; then whole, eighth pairs and rests; then dotted quarter; then sixteenths; then syncopation and ties; then triplets.

### D9. Error-detection melodic (new, cheap and powerful)
- Notation is shown, the audio has one changed pitch, and the learner finds it. This trains score-to-sound mapping, which piano learners need before sight-reading at speed.

### D10. Theory micro-drills (non-aural)
- Note naming on the staff, key signature ID, interval spelling, chord spelling, and Roman numeral analysis of a short excerpt. These run on the same Elo/spacing engine, with T_target 3 s, and each is paired with the matching aural drill in the same level.

---

## 7. New exercise types the app needs (priority order)

1. **Scale-degree ID after a cadence, with resolution feedback** (D1). This is the backbone of the whole curriculum.
2. **Keyboard echo / melodic dictation answered by playing** (D2). It uses the piano as the answer device, the app's unique advantage.
3. **Contrast-pair feedback** (Section 5.2). Play the learner's wrong answer and the correct answer back to back.
4. **Rhythm tap-back with timing visualisation** (D8.1).
5. **Chord function / Roman numeral ID in key, with a bass-solo toggle** (D6).
6. **Play-the-degree / play-the-interval production on keyboard** (D3). The app has no microphone or singing exercises, by design.
7. **Cadence ID** (D7), and **error detection** for melody and rhythm (D8.2, D9).
8. **Progressive context fading** (a cadence every trial, then every N trials, then a drone, then no context in the advanced section).
9. Optional **AP side-track** with honest expectations.

---

## 8. Open questions and caveats

- I found no controlled study comparing functional/degree-first training with interval-first training for transfer to dictation or playing by ear. The recommendation rests on convergent pedagogy (Karpinski, Kodály, Gordon, Benbassat) plus the interleaving and feedback literature. It would be worth A/B testing in-app (for example, dictation accuracy at Level 3 under a degree-first versus an interval-first order).
- The 75% target success rate is from Pelánek's general adaptive-practice work, not from music. Tune it from data, within a range of 65 to 85%.
- Timbre generalisation: Loh's dissertation found that training effects depended on the instrument recording, with guitar intervals transferring better than piano ([Loh 2004, UGA](https://getd.libs.uga.edu/pdfs/loh_christian_s_200408_phd.pdf)). Rotate timbres (piano, then electric piano, strings and voice) once an item is mastered, to avoid timbre-bound categories.
- Some details of the app structures (for example, Teoria's exact menus) were not checked against current versions.

## 9. Sources

- Wong, Chen and Lim (2021), *Learning melodic musical intervals: To block or to interleave?*, Psychology of Music 49(4). https://ink.library.smu.edu.sg/soss_research/4316 ; https://sage.cnpereading.com/doi/10.1177/0305735620922595
- Van Hedger, Heald and Nusbaum (2019), *Absolute pitch can be learned by some adults*, PLOS ONE. https://pubmed.ncbi.nlm.nih.gov/31550277/ ; https://www.ncbi.nlm.nih.gov/pmc/articles/PMC6759182/
- UChicago news on Van Hedger 2015. https://news.uchicago.edu/story/acquiring-perfect-pitch-may-be-possible-some-adults
- Wong, Lui, Yip and Wong (2020), Attention, Perception and Psychophysics 82. https://link.springer.com/article/10.3758%2Fs13414-019-01869-3
- Psychonomic featured summary. https://featuredcontent.psychonomic.org/from-pitchy-to-pitch-perfect-training-absolute-pitch-in-adults/
- PBR 2024/25 on adult AP. https://link.springer.com/article/10.3758/s13423-024-02620-2
- Karpinski (2000), *Aural Skills Acquisition*, OUP. https://academic.oup.com/book/48998
- Chenette (2018), working memory and aural skills, JMTP. https://journals.ou.edu/jmtp/article/download/543/1229/1221
- Open aural-skills text, chunking and extractive listening. https://uen.pressbooks.pub/auralskills/chapter/chunking-and-extractive-listening/
- Gordon Music Learning Theory. https://en.wikipedia.org/wiki/Gordon_music_learning_theory ; https://d.lib.msu.edu/etd/31042/FULL_TEXT/view
- Benbassat, Functional Ear Trainer. https://www.miles.be/software/functional-ear-trainer-v2/
- NaturalEar. https://posmlabs.github.io/NaturalEarTrainer/
- Advancing Musician. https://advancingmusician.com/functional-ear-training
- Solmization: Hung (2012) dissertation https://repository.usfca.edu/diss/38 ; JMTP commentaries https://journals.ou.edu/jmtp/article/download/742/1583/1573 , https://journals.ou.edu/jmtp/article/download/714/1555/1545 ; FSU handout https://myweb.fsu.edu/nrogers/Handouts/Pitch_Solmization_Handout.pdf
- Interleaving and discriminative contrast: Carvalho and Goldstone (2014) https://link.springer.com/article/10.3758/s13421-013-0371-0 ; PBR 2020 review https://link.springer.com/content/pdf/10.3758/s13423-020-01838-0.pdf ; https://pmc.ncbi.nlm.nih.gov/articles/PMC4141442
- Feedback timing: Maddox, Ashby and Bohil (2003) https://link.springer.com/article/10.3758/BF03200461 ; review https://pmc.ncbi.nlm.nih.gov/articles/PMC3560315 ; Dunn, Newell and Kalish (2012) https://cogsci.syr.edu/wp-content/uploads/2021/03/DunnNK2012.pdf ; deferred feedback replication https://www.ncbi.nlm.nih.gov/pmc/articles/PMC11970646/
- Elo adaptive practice: Pelánek (2016) https://www.fi.muni.cz/~xpelanek/publications/CAE-elo.pdf ; adaptive practice https://www.fi.muni.cz/~xpelanek/publications/umuai-adaptive-practice.pdf ; EDM 2015 https://www.educationaldatamining.org/EDM2015/proceedings/full109-116.pdf ; Bolsinova et al. (2025) https://www.ncbi.nlm.nih.gov/pmc/articles/PMC12784335/
- Apps: Tenuto https://apps.apple.com/us/app/tenuto/id459313476 ; Complete Ear Trainer https://apps.apple.com/app/id1012455471 ; EarMaster https://en.wikipedia.org/wiki/EarMaster , https://www.earmaster.com/24-support/cloud-student-support.html , https://apps.apple.com/app/earmaster-music-theory/id1105030163
- Interval recognition overview. https://en.wikipedia.org/wiki/Interval_recognition
- Loh (2004) dissertation, web-based interval training. https://getd.libs.uga.edu/pdfs/loh_christian_s_200408_phd.pdf
- Reference song resources. https://www.musical-u.com/learn/interval-reference-songs-that-youve-actually-heard-of/ ; https://www.musicca.com/interval-song-chart
