# Music Cognition for the Opening Stage: "What music is and why humans love it"

Research notes for the first stage of the learn-piano app, written for absolute beginners. Each topic has: key findings, confidence/controversy, a beginner explanation (2 sentences or fewer), piano listening exercises with exact notes, and citations.

**Notation used in exercises.** Scientific pitch notation (C4 = middle C, A4 = 440 Hz). `+` = played together (a chord or dyad). `/w /h /q /e` = whole, half, quarter, eighth note. `->` = then. Default tempo is 80 BPM unless stated. "Ask" is the in-app question; "Reveal" is what the app explains afterwards. Some exercises need app synthesis (sine tones, detuning, a metronome); these are marked **[synth]** and everything else works on a real piano.

**Confidence scale.** HIGH = replicated, broadly accepted. MEDIUM = good evidence, mechanism or generality debated. LOW/CONTESTED = interesting, but present as "one idea scientists have".

**Teaching caution (applies throughout).** Much classic work used Western listeners. Wherever cross-cultural data disagree (consonance preference, octave equivalence, major = happy), the app should say "for people who grew up with music like this..." rather than "humans always...".

---

## 1. Physics of sound: vibration, frequency, amplitude, harmonics, timbre, envelope

### Key findings
- Sound is a pressure wave produced by a vibrating object. On a piano, a felt hammer strikes a steel string; the string's vibration passes through the bridge to the soundboard, which moves much more air.
- **Frequency** (vibrations per second, Hz) maps mainly onto perceived **pitch**. A4 = 440 Hz; each octave up doubles the frequency (A5 = 880 Hz, A3 = 220 Hz). The 88-key piano spans about 27.5 Hz (A0) to 4186 Hz (C8). Equal temperament divides the octave into 12 equal ratio steps of 2^(1/12) ≈ 1.0595.
- **Amplitude** (size of the pressure change) maps mainly onto **loudness**, which is perceived roughly logarithmically (decibels) and depends on frequency (equal-loudness contours, ISO 226).
- **Harmonic series.** A vibrating string vibrates as a whole and in halves, thirds, quarters... at once, producing partials at f, 2f, 3f, 4f... For C2 (~65 Hz) the series runs approximately C2, C3, G3, C4, E4, G4, Bb4 (flat), C5, D5, E5... The intervals between low harmonics are the octave (2:1), fifth (3:2), fourth (4:3), major third (5:4) - the same intervals music theory calls consonant.
- **Inharmonicity.** Real piano strings are stiff, so upper partials are slightly sharp of exact integer multiples. Tuners therefore "stretch" octaves (Railsback curve), with treble notes tuned slightly sharp and bass slightly flat.
- **Timbre** is everything that distinguishes two sounds of equal pitch and loudness: the relative strengths of the partials (spectrum) and how the sound changes over time (**envelope**: attack, decay, sustain, release). A piano has a fast percussive attack and then a continuous decay; it cannot truly sustain. Classic experiments (Risset, Grey) show that cutting off the attack makes instruments very hard to identify.
- **Missing fundamental.** If you play only harmonics 2f, 3f, 4f..., listeners still hear pitch f. Pitch is computed by the brain from the pattern of harmonics, not just read off the lowest component.

### Confidence
HIGH. This is textbook acoustics and psychoacoustics. The precise neural code of pitch (temporal vs place coding) is still debated but irrelevant for beginners.

### Beginner explanation
Every sound is something shaking the air: faster shaking sounds higher, bigger shaking sounds louder. One piano note is actually a stack of hidden higher notes, and that hidden mix is why a piano sounds like a piano and not a flute.

### Exercises
1. **Hear the hidden harmonics (real piano).** Silently hold down C4, E4, G4 and C5 (press keys so dampers lift, no sound). Strike C2 hard and staccato. Ask: "Do you still hear something after the low note stops?" Reveal: the held strings ring sympathetically because they match harmonics of C2. Repeat silently holding C#4+F#4 instead; they barely ring (they are not in C2's series).
2. **Octave = double speed.** Play A3/h -> A4/h -> A5/h. Show 220 -> 440 -> 880 Hz on screen with an animated wave squeezing to half its width each time.
3. **Loud vs soft, same pitch.** Play C4/h at pp, then C4/h at ff. Ask: "Did the note go higher?" (No; only amplitude changed.) Bonus: point out ff also sounds "brighter" because a harder hammer excites more high partials - timbre changes with loudness on a piano.
4. **Envelope swap [synth].** Play a recorded C4 piano note forwards, then reversed. Ask which sounds like a piano. Then play the same note with the first 50 ms removed. Reveal that the attack carries much of instrument identity.

### Citations
- Helmholtz, H. von (1863/1885). *On the Sensations of Tone* (trans. A. J. Ellis). https://archive.org/details/onsensationsofto00helmrich
- Fletcher, N. H., & Rossing, T. D. (1998). *The Physics of Musical Instruments* (2nd ed.). Springer. https://doi.org/10.1007/978-0-387-21603-4
- Fletcher, H., Blackham, E. D., & Stratton, R. (1962). Quality of piano tones. *JASA*, 34(6), 749-761. https://doi.org/10.1121/1.1918192
- Railsback, O. L. (1938). Scale temperament as applied to piano tuning. *JASA*, 9, 274. https://doi.org/10.1121/1.1902056
- Grey, J. M. (1977). Multidimensional perceptual scaling of musical timbres. *JASA*, 61(5), 1270-1277. https://doi.org/10.1121/1.381428
- Oxenham, A. J. (2012). Pitch perception. *Journal of Neuroscience*, 32(39), 13335-13338. https://doi.org/10.1523/JNEUROSCI.3815-12.2012
- ISO 226:2023 Equal-loudness contours. https://www.iso.org/standard/83117.html

---

## 2. Pitch perception and octave equivalence

### Key findings
- Pitch has two perceived dimensions: **pitch height** (low to high) and **pitch chroma** (the "C-ness" shared by all Cs). Shepard's helix and Shepard tones (which separate chroma from height) illustrate this.
- **Octave equivalence**: Western listeners treat notes an octave apart as "the same note"; nearly all music cultures with names for pitches reuse them across octaves, and men and women singing "the same" melody naturally sing an octave apart.
- Pitch processing has early infant roots: infants detect octave and fifth changes, and relative pitch (recognising a transposed melody) is present early. Most humans use **relative pitch**; **absolute pitch** is rare (roughly 1 in 10,000 in Western populations, higher with early training and tone-language exposure; Deutsch et al. 2006).
- **Cross-cultural challenge.** Jacoby et al. (2019, *Current Biology*) asked US participants and Tsimane' (Bolivian Amazon, little exposure to Western music) to sing back tones. Both groups reproduced relative intervals, but Tsimane' did not show octave-equivalent transposition when tones were outside their vocal range - they sang the pitch "height" rather than the same chroma an octave away. Interpretation: octave equivalence (as a perceptual mapping) may be partly learned, while the log-frequency pitch scale and relative pitch appear universal.
- Animal evidence is mixed: rhesus monkeys showed some octave generalisation (Wright et al. 2000) for tonal melodies; birds generally use absolute pitch more than relative pitch.

### Confidence
Pitch height and relative pitch: HIGH. Octave equivalence as a perceptual universal: CONTESTED (strong in Western listeners, but Jacoby 2019 suggests a cultural component; octaves are still acoustically special because their harmonics overlap maximally).

### Beginner explanation
Two notes an octave apart sound like the "same" note in a higher or lower voice, which is why the piano repeats the same letter names every 12 keys. Scientists think this is partly physics (the notes share most of their harmonics) and partly learned from the music you grew up with.

### Exercises
1. **Same name, different height.** Play C3/q -> C4/q -> C5/q -> C6/q, then C4/q -> G4/q. Ask: "Which pair sounded more like the same note?" Highlight all C keys on the keyboard graphic.
2. **Melody in a different octave.** Play "Twinkle" opening C4 C4 G4 G4 A4 A4 G4/h, then the same in C5, then the same starting on F4 (F4 F4 C5 C5 D5 D5 C5/h). Ask: "Is it the same song each time?" Reveal: yes, because your brain tracks the *pattern of steps* (relative pitch), not exact notes.
3. **Octave-scrambled melody.** Play Twinkle with notes randomly assigned to different octaves (C4 C5 G3 G4 A5 A3 G4/h). Ask whether it is recognisable. Reveal: it's much harder (Deutsch's "Yankee Doodle" demonstration) - same chroma isn't enough without the contour.
4. **Shepard staircase [synth].** Loop Shepard tones ascending by semitones; ask whether it ever stops rising. Fun reveal about chroma vs height.

### Citations
- Shepard, R. N. (1964). Circularity in judgments of relative pitch. *JASA*, 36, 2346. https://doi.org/10.1121/1.1919362
- Jacoby, N., Undurraga, E. A., McPherson, M. J., Valdés, J., Ossandón, T., & McDermott, J. H. (2019). Universal and non-universal features of musical pitch perception revealed by singing. *Current Biology*, 29(19), 3229-3243. https://doi.org/10.1016/j.cub.2019.08.020 (MIT news: https://bcs.mit.edu/news/perception-musical-pitch-varies-across-cultures)
- Deutsch, D., Henthorn, T., Marvin, E., & Xu, H. (2006). Absolute pitch among American and Chinese conservatory students. *JASA*, 119(2), 719-722. https://doi.org/10.1121/1.2151799
- Deutsch, D. (1972). Octave generalization and tune recognition. *Perception & Psychophysics*, 11, 411-412. https://doi.org/10.3758/BF03206280
- Wright, A. A., Rivera, J. J., Hulse, S. H., Shyan, M., & Neiworth, J. J. (2000). Music perception and octave generalization in rhesus monkeys. *JEP: General*, 129(3), 291-307. https://doi.org/10.1037/0096-3445.129.3.291
- Plantinga, J., & Trainor, L. J. (2005). Memory for melody: infants use a relative pitch code. *Cognition*, 98(1), 1-11. https://doi.org/10.1016/j.cognition.2004.09.008

---

## 3. Consonance and dissonance

### Key findings
- **Helmholtz / roughness theory.** When two tones have partials close in frequency (within a critical band), they interfere and produce rapid "beating" heard as roughness. Plomp & Levelt (1965) showed maximum roughness at roughly a quarter of a critical bandwidth. Intervals with simple ratios (octave, fifth) have partials that coincide rather than nearly-coincide, so they are smooth.
- **Harmonicity theory.** Consonant chords' combined partials resemble a single harmonic series (as if from one source). McDermott, Lehr & Oxenham (2010, *Current Biology*) measured individual differences in Western listeners: consonance preference correlated with preference for harmonicity, **not** with aversion to roughness (many people dislike beating but that didn't predict interval preference). Preference strength also correlated with musical training, hinting at learning.
- **Tsimane' study.** McDermott, Schultz, Undurraga & Godoy (2016, *Nature*): Tsimane' listeners rated consonant and dissonant chords as equally pleasant, though they did dislike rough sounds and could perceive the differences. Bolivian town dwellers and musicians showed progressively stronger consonance preference. Conclusion: aesthetic *preference* for consonance is substantially culture-shaped.
- **But perception is partly universal.** McPherson et al. (2020, *Nature Communications*): Tsimane' were more likely to hear consonant intervals as "one sound" (fusion), like Westerners - so consonant intervals are perceptually special everywhere, even if not preferred everywhere.
- **Bowling & Purves.** Bowling, Purves & Gill (2018, *PNAS*) argue consonance ranking tracks similarity to human vocal harmonic spectra (vocal similarity hypothesis); they read consonance as a biological attraction to voice-like sounds. They have disputed the Tsimane' interpretation.
- **Infants:** early studies (Trainor, Zentner & Kagan) reported infants prefer consonance; later careful work (Plantinga & Trehub 2014) found infant preferences inconsistent and shaped by exposure.
- **Large-scale modelling.** Harrison & Pearce (2020, *Psychological Review*) found that both roughness and harmonicity (plus familiarity) are needed to explain Western consonance judgments; Marjieh et al. (2024, *Nature Communications*) showed that changing timbre (e.g., gamelan-like or stretched spectra) shifts which intervals sound consonant - supporting an interaction of acoustics and culture.

### Confidence
That simple-ratio intervals are acoustically and perceptually distinct (smoothness, fusion): HIGH. That humans innately *prefer* consonance: CONTESTED - strong cultural component. Roughness vs harmonicity: both contribute; relative weight debated.

### Beginner explanation
Some note combinations blend smoothly because their hidden harmonics line up; others clash and seem to "buzz". Whether people *like* the smooth ones best depends a lot on the music they grew up with - and composers use the clashy ones on purpose to create tension.

### Exercises
1. **Restful vs tense.** Play C4+E4+G4/h, then C4+C#4+D4/h. Ask: "Which feels restful?" Then play C4+G4/h vs C4+F#4/h. Reveal smoothness vs roughness, with the caveat that preference is partly learned.
2. **Hear the beating.** Play C4+C#4/w at forte low in the keyboard (try C2+C#2/w, roughness is very obvious). Ask the learner to listen for "wobbling". **[synth]** variant: two sine tones at 440 and 444 Hz -> slow 4 Hz beats; then 440 and 470 Hz -> roughness; then 440 and 660 Hz -> smooth fifth.
3. **Tension and release.** Play G3+B3+D4+F4/h (G7) -> C4+E4+G4/h (C major). Then reverse order. Ask which ending sounds "finished". Reveal: dissonance creates a desire to move, which music then satisfies.
4. **Dissonance is spice.** Play C4+E4+G4+B4/w (Cmaj7) - mild dissonance many listeners call "dreamy" or "jazzy". Ask the learner to rate pleasantness 1-5 vs plain C major. Shows dissonance can be liked.

### Citations
- Plomp, R., & Levelt, W. J. M. (1965). Tonal consonance and critical bandwidth. *JASA*, 38, 548-560. https://doi.org/10.1121/1.1909741
- McDermott, J. H., Lehr, A. J., & Oxenham, A. J. (2010). Individual differences reveal the basis of consonance. *Current Biology*, 20(11), 1035-1041. https://doi.org/10.1016/j.cub.2010.04.019
- McDermott, J. H., Schultz, A. F., Undurraga, E. A., & Godoy, R. A. (2016). Indifference to dissonance in native Amazonians reveals cultural variation in music perception. *Nature*, 535, 547-550. https://doi.org/10.1038/nature18635
- McPherson, M. J., Dolan, S. E., Durango, A., Ossandón, T., Valdés, J., Undurraga, E. A., Jacoby, N., Godoy, R. A., & McDermott, J. H. (2020). Perceptual fusion of musical notes by native Amazonians suggests universal representations of musical intervals. *Nature Communications*, 11, 2786. https://doi.org/10.1038/s41467-020-16448-6 (PMC: https://pmc.ncbi.nlm.nih.gov/articles/PMC7270137)
- Bowling, D. L., Purves, D., & Gill, K. Z. (2018). Vocal similarity predicts the relative attraction of musical chords. *PNAS*, 115(1), 216-221. https://doi.org/10.1073/pnas.1713206115
- Bowling, D. L., & Purves, D. (2015). A biological rationale for musical consonance. *PNAS*, 112(36), 11155-11160. https://doi.org/10.1073/pnas.1505768112
- Plantinga, J., & Trehub, S. E. (2014). Revisiting the innate preference for consonance. *JEP: HPP*, 40(1), 40-49. https://doi.org/10.1037/a0033471
- Harrison, P. M. C., & Pearce, M. T. (2020). Simultaneous consonance in music perception and composition. *Psychological Review*, 127(2), 216-244. https://doi.org/10.1037/rev0000169
- Marjieh, R., Harrison, P. M. C., Lee, H., Deligiannaki, F., & Jacoby, N. (2024). Timbral effects on consonance disentangle psychoacoustic mechanisms and suggest perceptual origins for musical scales. *Nature Communications*, 15, 1482. https://doi.org/10.1038/s41467-024-45812-z

---

## 4. Beat perception, entrainment and groove

### Key findings
- **Beat** = the perceived regular pulse we tap to; **meter** = grouping of beats into strong/weak patterns (1-2-3-4). Beat is inferred by the brain; it can be felt even when no sound occurs on the beat (syncopation, silence).
- **Brain basis.** Beat perception recruits motor areas - basal ganglia (putamen), supplementary motor area, premotor cortex - even when people sit still (Grahn & Brett 2007). Fujioka et al. (2012) showed beta-band oscillations tracking the beat. Patel & Iversen's **ASAP** hypothesis (2014): the motor system simulates the beat to predict the next one.
- **Vocal learning hypothesis.** Patel (2006) proposed that flexible beat entrainment requires brain circuits evolved for vocal learning. Support: Snowball the sulphur-crested cockatoo bobs to the beat and adjusts to tempo changes (Patel et al. 2009, *Current Biology*); later work documented 14 distinct movement types (Keehn et al. 2019). Challenges: Ronan the California sea lion (not a known vocal learner) learned to entrain (Cook et al. 2013), weakening the strict version; Patel's later "gradual audiomotor evolution" view (with Merchant & Honing, 2015) proposes graded abilities across primates.
- **Primates.** Merchant & Honing (2014) and Merchant et al. (2015): rhesus monkeys can time intervals and synchronise reactively but tend to lag rather than predict the beat, unlike humans who anticipate it (negative mean asynchrony). With feedback training, macaques can learn predictive tapping (Gámez et al. 2018). Chimpanzees show some spontaneous rhythmic swaying (Hattori & Tomonaga 2020).
- **Infants.** Winkler, Háden, Ladinig, Sziller & Honing (2009, *PNAS*): newborns showed a mismatch brain response when a downbeat was omitted from a drum pattern, suggesting early beat sensitivity (later debated: Bouwer, Honing and colleagues argued effects may reflect statistical learning of patterns, not necessarily beat). Zentner & Eerola (2010): 5-24-month-olds move rhythmically more to music than to speech, but do not yet synchronise precisely. Phillips-Silver & Trainor (2005): bouncing infants on every 2nd vs 3rd beat changed how they later "heard" an ambiguous rhythm - movement shapes rhythm perception.
- **Groove.** Janata, Tomic & Haberman (2012, *JEP: General*) defined groove as "the pleasurable urge to move to music" and found it is consistently rated across listeners, linked to perceived ease of sensorimotor coupling, and associated with positive affect. Witek et al. (2014, *PLOS ONE*): drum breaks with *medium* syncopation elicited the most wanting-to-move and pleasure - an inverted-U. Replication is mixed: Matthews et al. (2019) found the inverted U again (with harmonic complexity also mattering), while Senn et al. (2018) did not find a clear inverted U. Matthews et al. (2020) linked groove to motor and reward networks.

### Confidence
Beat perception engages motor system: HIGH. Humans are unusually good at predictive synchronisation: HIGH. Vocal learning as *necessary*: CONTESTED (strong version weakened by sea lion; graded versions still live). Newborn beat detection: MEDIUM/CONTESTED. Groove inverted-U with syncopation: MEDIUM (replicated in some studies, not others; present as "a sweet spot").

### Beginner explanation
Your brain predicts when the next beat will come, using the same parts that plan movement - that's why music makes you want to tap your foot. A rhythm that is a little surprising, but not too much, tends to feel the most "groovy".

### Exercises
1. **Find the pulse.** Play a left-hand C3/q repeated 8 times at 100 BPM with right-hand C4 E4 G4 E4 (eighths) on top. Ask the learner to tap the spacebar on the beat; show their timing vs the beat. Reveal: most people tap slightly *before* the beat - they're predicting.
2. **Strong and weak beats (meter).** Play C3/q accented + E3/q + G3/q + E3/q (4/4, accent on 1), then C3/q accented + E3/q + G3/q (3/4 waltz). Ask: "Which feels like marching, which like swaying/waltzing?"
3. **Syncopation sweet spot.** At 100 BPM, with a metronome click on quarters **[synth]**, play C4+E4+G4 chord rhythms over one bar: (a) on every beat: q q q q; (b) medium syncopation: e q e q q ("1 &-2 ... &" anticipating beat 3 tied over); (c) heavy syncopation: chords only on off-beats: e-rest e e-rest e e-rest e e-rest e. Ask: "Which makes you most want to move?" Reveal Witek's sweet-spot idea, noting it's not settled science.
4. **Missing beat.** Play the steady pattern from exercise 1 for two bars, then omit beat 1 of bar 3 (rest), then continue. Ask: "Did you feel the beat even when nothing played?" Reveal: beat is in your brain, not only in the sound.

### Citations
- Patel, A. D. (2006). Musical rhythm, linguistic syntax, and human evolution. *Music Perception*, 24(1), 99-104. https://doi.org/10.1525/mp.2006.24.1.99
- Patel, A. D., Iversen, J. R., Bregman, M. R., & Schulz, I. (2009). Experimental evidence for synchronization to a musical beat in a nonhuman animal. *Current Biology*, 19(10), 827-830. https://doi.org/10.1016/j.cub.2009.03.038
- Keehn, R. J. J., Iversen, J. R., Schulz, I., & Patel, A. D. (2019). Spontaneity and diversity of movement to music are not uniquely human. *Current Biology*, 29(13), R621-R622. https://doi.org/10.1016/j.cub.2019.05.035
- Cook, P., Rouse, A., Wilson, M., & Reichmuth, C. (2013). A California sea lion can keep the beat. *J. Comparative Psychology*, 127(4), 412-427. https://doi.org/10.1037/a0032345
- Patel, A. D., & Iversen, J. R. (2014). The evolutionary neuroscience of musical beat perception: the ASAP hypothesis. *Frontiers in Systems Neuroscience*, 8, 57. https://doi.org/10.3389/fnsys.2014.00057
- Merchant, H., & Honing, H. (2014). Are non-human primates capable of rhythmic entrainment? Evidence for the gradual audiomotor evolution hypothesis. *Frontiers in Neuroscience*, 7, 274. https://doi.org/10.3389/fnins.2013.00274
- Merchant, H., Grahn, J., Trainor, L., Rohrmeier, M., & Fitch, W. T. (2015). Finding the beat: a neural perspective across humans and non-human primates. *Phil. Trans. R. Soc. B*, 370, 20140093. https://doi.org/10.1098/rstb.2014.0093
- Gámez, J., Yc, K., Ayala, Y. A., Dotov, D., Prado, L., & Merchant, H. (2018). Predictive rhythmic tapping to isochronous and tempo changing metronomes in the nonhuman primate. *Annals NYAS*, 1423, 396-414. https://doi.org/10.1111/nyas.13671
- Grahn, J. A., & Brett, M. (2007). Rhythm and beat perception in motor areas of the brain. *J. Cognitive Neuroscience*, 19(5), 893-906. https://doi.org/10.1162/jocn.2007.19.5.893
- Fujioka, T., Trainor, L. J., Large, E. W., & Ross, B. (2012). Internalized timing of isochronous sounds is represented in neuromagnetic beta oscillations. *J. Neuroscience*, 32(5), 1791-1802. https://doi.org/10.1523/JNEUROSCI.4107-11.2012
- Winkler, I., Háden, G. P., Ladinig, O., Sziller, I., & Honing, H. (2009). Newborn infants detect the beat in music. *PNAS*, 106(7), 2468-2471. https://doi.org/10.1073/pnas.0809035106
- Bouwer, F. L., Honing, H., & Slagter, H. A. (2020). Beat-based and memory-based temporal expectations in rhythm. *J. Cognitive Neuroscience*, 32(7), 1221-1241. https://doi.org/10.1162/jocn_a_01529
- Zentner, M., & Eerola, T. (2010). Rhythmic engagement with music in infancy. *PNAS*, 107(13), 5768-5773. https://doi.org/10.1073/pnas.1000121107
- Phillips-Silver, J., & Trainor, L. J. (2005). Feeling the beat: movement influences infant rhythm perception. *Science*, 308(5727), 1430. https://doi.org/10.1126/science.1110922
- Janata, P., Tomic, S. T., & Haberman, J. M. (2012). Sensorimotor coupling in music and the psychology of the groove. *JEP: General*, 141(1), 54-75. https://doi.org/10.1037/a0024208
- Witek, M. A. G., Clarke, E. F., Wallentin, M., Kringelbach, M. L., & Vuust, P. (2014). Syncopation, body-movement and pleasure in groove music. *PLOS ONE*, 9(4), e94446. https://doi.org/10.1371/journal.pone.0094446
- Matthews, T. E., Witek, M. A. G., Heggli, O. A., Penhune, V. B., & Vuust, P. (2019). The sensation of groove is affected by the interaction of rhythmic and harmonic complexity. *PLOS ONE*, 14(1), e0204539. https://doi.org/10.1371/journal.pone.0204539 (PMC: https://pmc.ncbi.nlm.nih.gov/articles/PMC6328141)
- Senn, O., Kilchenmann, L., Bechtold, T., & Hoesl, F. (2018). Groove in drum patterns as a function of both rhythmic properties and listeners' attitudes. *PLOS ONE*, 13(6), e0199604. https://doi.org/10.1371/journal.pone.0199604 (PMC: https://pmc.ncbi.nlm.nih.gov/articles/PMC6025871)
- Matthews, T. E., Witek, M. A. G., Lund, T., Vuust, P., & Penhune, V. B. (2020). The sensation of groove engages motor and reward networks. *NeuroImage*, 214, 116768. https://doi.org/10.1016/j.neuroimage.2020.116768

---

## 5. Expectation and reward

### Key findings
- **Huron's ITPRA theory** (*Sweet Anticipation*, 2006): expectation produces five response phases - **I**magination (before), **T**ension (just before), then **P**rediction response (reward for being right), **R**eaction response (fast, often defensive, to surprise) and **A**ppraisal (slower re-evaluation). Pleasure can come from correct prediction itself ("prediction effect", explaining why familiar music is pleasing) and from "contrastive valence" - a surprise first registered as alarming, then appraised as harmless, feels good (a candidate explanation for chills, laughter and awe).
- **Statistical learning.** Listeners implicitly learn the probabilities of musical events (e.g., which note tends to follow which). Computational models (Pearce's IDyOM) predict listener expectations and surprise well.
- **Dopamine.** Salimpoor et al. (2011, *Nature Neuroscience*): PET with raclopride showed dopamine release in the striatum during peak pleasure (chills); fMRI showed the **caudate** active during *anticipation* and **nucleus accumbens** during the *peak* experience. Salimpoor et al. (2013, *Science*): nucleus accumbens activity while hearing new music predicted how much money people would pay for it, with stronger accumbens-auditory cortex coupling.
- **Causal evidence.** Ferreri et al. (2019, *PNAS*): levodopa (dopamine precursor) increased musical pleasure and willingness to pay; risperidone (antagonist) decreased them. Mas-Herrero et al. (2014): "specific musical anhedonia" - some people get no reward from music despite normal reward from money.
- **Uncertainty x surprise.** Gold, Pearce, Mas-Herrero, Dagher & Zatorre (2019, *J. Neuroscience*): pleasure was highest for chord sequences with low uncertainty + high surprise or high uncertainty + low surprise - an interaction, i.e., a sweet spot of predictability. Cheung et al. (2019, *Current Biology*) found the same pattern with 80,000 pop chords, involving amygdala, hippocampus and auditory cortex. Gold et al. (2019, *Frontiers*) also showed preferences for intermediate predictive complexity (inverted-U), echoing Berlyne.
- **Chills / frisson.** Reported by roughly 50-90% of people depending on sample; triggered by sudden dynamic changes, new voice/instrument entries, unexpected harmonies, crescendos (Sloboda 1991; Grewe et al. 2007). Personality trait "openness to experience" predicts chills (Nusbaum & Silvia 2011; Colver & El-Alayli 2016). Blood & Zatorre (2001, *PNAS*) first linked chills to reward circuitry.

### Confidence
Music engages dopaminergic reward circuitry: HIGH (including causal pharmacology). Expectation is a key source of pleasure: HIGH. ITPRA specifics (e.g., contrastive valence): MEDIUM - an influential framework more than a tested model. Uncertainty x surprise interaction: MEDIUM-HIGH (two independent datasets).

### Beginner explanation
Your brain is constantly guessing what comes next in music, and it rewards you with a hit of dopamine - the same chemical as for food or winning - when the guess pays off or is surprised in a delightful way. Music that's too predictable is boring and too random is confusing; the magic is in between.

### Exercises
1. **Finish the phrase.** Play C4 D4 E4 F4 G4 A4 B4/h and stop. Ask: "What note should come next?" Then play C5/w. Then repeat and instead end on C#5/w. Ask which felt satisfying and which surprised. Reveal the leading tone pulling to C (prediction response).
2. **Deceptive cadence.** Play C4+E4+G4/h -> F4+A4+C5/h -> G3+B3+D4+G4/h -> expected C4+E4+G4/w. Then the same with A3+C4+E4/w (A minor) as the last chord. Ask: "Was the second ending wrong, or interesting?" Reveal: composers use "almost what you expected" to create emotion.
3. **Predictability dial.** Three 8-note right-hand melodies: (a) C4 C4 C4 C4 C4 C4 C4 C4 (fully predictable); (b) C4 D4 E4 G4 E4 D4 E4 C4 (moderate); (c) C4 F#5 A3 D#5 B3 G5 C#4 F4 (random). Ask the learner to rate each 1-5 for "how much do I like it". Show the inverted-U chart from collective users.
4. **Chill trigger.** Play C4+E4+G4 blocked, quietly (pp), for 4 bars as quarters, then suddenly forte with the bass dropped to C2 and the right hand an octave higher: C2 / C5+E5+G5+C6/w. Ask whether they felt a tingle. Reveal frisson triggers: sudden loudness, register expansion.

### Citations
- Huron, D. (2006). *Sweet Anticipation: Music and the Psychology of Expectation*. MIT Press. https://mitpress.mit.edu/9780262582780/sweet-anticipation/
- Pearce, M. T. (2018). Statistical learning and probabilistic prediction in music cognition: mechanisms of stylistic enculturation. *Annals NYAS*, 1423, 378-395. https://doi.org/10.1111/nyas.13654
- Salimpoor, V. N., Benovoy, M., Larcher, K., Dagher, A., & Zatorre, R. J. (2011). Anatomically distinct dopamine release during anticipation and experience of peak emotion to music. *Nature Neuroscience*, 14(2), 257-262. https://doi.org/10.1038/nn.2726
- Salimpoor, V. N., van den Bosch, I., Kovacevic, N., McIntosh, A. R., Dagher, A., & Zatorre, R. J. (2013). Interactions between the nucleus accumbens and auditory cortices predict music reward value. *Science*, 340(6129), 216-219. https://doi.org/10.1126/science.1231059
- Ferreri, L., Mas-Herrero, E., Zatorre, R. J., et al. (2019). Dopamine modulates the reward experiences elicited by music. *PNAS*, 116(9), 3793-3798. https://doi.org/10.1073/pnas.1811878116
- Mas-Herrero, E., Zatorre, R. J., Rodriguez-Fornells, A., & Marco-Pallarés, J. (2014). Dissociation between musical and monetary reward responses in specific musical anhedonia. *Current Biology*, 24(6), 699-704. https://doi.org/10.1016/j.cub.2014.01.068
- Gold, B. P., Pearce, M. T., Mas-Herrero, E., Dagher, A., & Zatorre, R. J. (2019). Predictability and uncertainty in the pleasure of music: a reward for learning? *J. Neuroscience*, 39(47), 9397-9409. https://doi.org/10.1523/JNEUROSCI.0428-19.2019
- Gold, B. P., Pearce, M. T., Mas-Herrero, E., Dagher, A., & Zatorre, R. J. (2019). Musical reward prediction errors engage the nucleus accumbens and motivate learning. *PNAS*, 116(8), 3310-3315. https://doi.org/10.1073/pnas.1809855116
- Cheung, V. K. M., Harrison, P. M. C., Meyer, L., Pearce, M. T., Haynes, J.-D., & Koelsch, S. (2019). Uncertainty and surprise jointly predict musical pleasure and amygdala, hippocampus, and auditory cortex activity. *Current Biology*, 29(23), 4084-4092. https://doi.org/10.1016/j.cub.2019.09.067
- Blood, A. J., & Zatorre, R. J. (2001). Intensely pleasurable responses to music correlate with activity in brain regions implicated in reward and emotion. *PNAS*, 98(20), 11818-11823. https://doi.org/10.1073/pnas.191355898
- Sloboda, J. A. (1991). Music structure and emotional response: some empirical findings. *Psychology of Music*, 19(2), 110-120. https://doi.org/10.1177/0305735691192002
- Grewe, O., Nagel, F., Kopiez, R., & Altenmüller, E. (2007). Listening to music as a re-creative process: physiological, psychological, and psychoacoustical correlates of chills and strong emotions. *Music Perception*, 24(3), 297-314. https://doi.org/10.1525/mp.2007.24.3.297
- Nusbaum, E. C., & Silvia, P. J. (2011). Shivers and timbres: personality and the experience of chills from music. *Social Psychological and Personality Science*, 2(2), 199-204. https://doi.org/10.1177/1948550610386810

---

## 6. Emotion in music

### Key findings
- **BRECVEMA** (Juslin & Västfjäll 2008; Juslin 2013): music induces emotion through eight mechanisms - **B**rain-stem reflex (sudden loud/dissonant sounds), **R**hythmic entrainment (body rhythms sync to music), **E**valuative conditioning (paired with past events), **C**ontagion (we mirror the voice-like emotional expression), **V**isual imagery, **E**pisodic memory ("our song"), **M**usical expectancy, **A**esthetic judgment. Useful because it explains why the same piece moves different people differently.
- **Perceived vs felt emotion.** Listeners can recognise sadness in music without feeling sad; sad music is often enjoyed (Vuoskoski & Eerola; Sachs et al. 2015 review).
- **Shared acoustic code with speech.** Juslin & Laukka (2003) meta-analysis of 145 studies: the same cues signal emotion in speech and music - fast tempo, high pitch, loud, bright timbre = happy/angry; slow, low, soft, dull = sad/tender. Cross-cultural recognition of basic emotions in music is above chance (Fritz et al. 2009 with the Mafa of Cameroon; Balkwill & Thompson 1999).
- **Major/minor.** Bowling, Sundararajan, Han & Purves (2012) and Bowling et al. (2010): major intervals resemble spectra of excited speech; minor intervals resemble subdued speech, and small melodic intervals mark sad speech across English and Tamil, Mandarin. Counter-evidence: Athanasopoulos, Eerola, Lahdelma & Kaliakatsos-Papakostas (2021) found remote Papua New Guinea (Uruwa) listeners with little Western exposure did *not* associate major with happy and minor with sad, while urban groups did. In Western children the major-happy/minor-sad link emerges around ages 5-6, after tempo cues (Dalla Bella et al. 2001). Mode associations also vary historically and cross-culturally. Best current view: tempo/loudness/register cues are broadly universal; mode-emotion links are substantially learned.

### Confidence
Shared speech-music emotional cues: HIGH. BRECVEMA: MEDIUM (influential framework; individual mechanisms have uneven evidence). Major=happy as universal: LOW/CONTESTED.

### Beginner explanation
Music speaks the same emotional "body language" as voices - fast, high and bright sounds cheerful, slow, low and soft sounds sad or calm. Some links, like "minor keys sound sad", are largely learned from the music around you.

### Exercises
1. **Major vs minor.** Play C4+E4+G4/w, then C4+Eb4+G4/w. Ask "Which sounds happier?" Then show that only one note moved by one key. Reveal: many Western listeners hear minor as sad, but research in remote communities suggests this is largely learned.
2. **Tempo beats mode.** Play a C-minor melody fast and staccato: C4/e Eb4/e G4/e C5/e G4/e Eb4/e C4/q at 160 BPM. Then a C-major melody slow and soft: C4/h E4/h G4/h E4/h C4/w at 50 BPM, pp. Ask which is happier. Reveal: tempo and loudness often win over mode.
3. **Musical "voice".** Play a high, loud, wide-leaping figure G4 C5 G5 E5 C6/q (excited), then a low, soft, stepwise C3 D3 C3 B2 C3/h (subdued). Ask the learner to match each to a recording of a person speaking excitedly or sadly. Reveals contagion/speech prosody link.
4. **BRECVEMA quiz.** After playing a sudden fortissimo C1+C2+G2 cluster after soft music, ask "Why did you jump?" (Brain-stem reflex.) Then ask learners to name a song tied to a memory (Episodic memory).

### Citations
- Juslin, P. N., & Västfjäll, D. (2008). Emotional responses to music: the need to consider underlying mechanisms. *Behavioral and Brain Sciences*, 31(5), 559-575. https://doi.org/10.1017/S0140525X08005293
- Juslin, P. N. (2013). From everyday emotions to aesthetic emotions: towards a unified theory of musical emotions. *Physics of Life Reviews*, 10(3), 235-266. https://doi.org/10.1016/j.plrev.2013.05.008
- Juslin, P. N., & Laukka, P. (2003). Communication of emotions in vocal expression and music performance: different channels, same code? *Psychological Bulletin*, 129(5), 770-814. https://doi.org/10.1037/0033-2909.129.5.770
- Fritz, T., Jentschke, S., Gosselin, N., et al. (2009). Universal recognition of three basic emotions in music. *Current Biology*, 19(7), 573-576. https://doi.org/10.1016/j.cub.2009.02.058
- Bowling, D. L., Gill, K., Choi, J. D., Prinz, J., & Purves, D. (2010). Major and minor music compared to excited and subdued speech. *JASA*, 127(1), 491-503. https://doi.org/10.1121/1.3268504
- Bowling, D. L., Sundararajan, J., Han, S., & Purves, D. (2012). Expression of emotion in Eastern and Western music mirrors vocalization. *PLOS ONE*, 7(3), e31942. https://doi.org/10.1371/journal.pone.0031942
- Lahdelma, I., Athanasopoulos, G., & Eerola, T. (2021). Sweetness is in the ear of the beholder: chord preference across United Kingdom and Pakistani listeners. *Annals NYAS*, 1502, 72-84. https://doi.org/10.1111/nyas.14655 ; and Athanasopoulos, G., Eerola, T., Lahdelma, I., & Kaliakatsos-Papakostas, M. (2021). Harmonic organisation conveys both universal and culture-specific cues for emotional expression in music. *PLOS ONE*, 16(1), e0244964. https://doi.org/10.1371/journal.pone.0244964
- Dalla Bella, S., Peretz, I., Rousseau, L., & Gosselin, N. (2001). A developmental study of the affective value of tempo and mode in music. *Cognition*, 80(3), B1-B10. https://doi.org/10.1016/S0010-0277(00)00136-0
- Sachs, M. E., Damasio, A., & Habibi, A. (2015). The pleasures of sad music: a systematic review. *Frontiers in Human Neuroscience*, 9, 404. https://doi.org/10.3389/fnhum.2015.00404

---

## 7. Musical universals

### Key findings
- **Savage, Brown, Sakai & Currie (2015, *PNAS*)**: analysed 304 recordings from the Garland Encyclopedia of World Music. No feature was absolutely universal, but **18 features were statistically universal** (present across all regions far more than chance), including: discrete pitches, scales of 7 or fewer notes, small melodic intervals (mostly 2 semitones or less), descending/arched melodic contours, isochronous beat, two-beat subdivisions (duple), motivic patterns (repetition), short phrases (<9 s), and a strong link to group performance, dance and social context. Many features co-occur in a "network" centred on group coordination.
- **Mehr et al. (2019, *Science*, "Universality and diversity in human song")**: Natural History of Song ethnography (315 societies) and discography (118 recordings from 86 societies). Music appears in **every** society sampled. Song is associated with behaviours like infant care, healing, dance and love everywhere; naive listeners (and machine classifiers) can identify song function (lullaby, dance, healing, love) from audio alone above chance. Songs nearly universally show **tonality** (a tonal centre), and use rhythmic and melodic patterns that follow power laws (few large intervals, many small ones). Variation *within* societies is greater than variation between them.
- **Lullabies and infant-directed song** are recognised cross-culturally (Mehr, Singh, York, Glowacki & Krasnow 2018) and calm infants even in unfamiliar languages (Bainbridge et al. 2021).
- **Singing back/tapping across cultures**: Jacoby et al. (2024, *Nature Human Behaviour*) tested 39 groups in 15 countries; all showed rhythm priors favouring small-integer ratios (1:1:2, 1:2:1 etc.), though which ratios dominated varied by culture.

### Confidence
Music is universal across human societies: HIGH. Specific "statistical universals": MEDIUM-HIGH (sampling biases, Western analysts' transcription choices debated). Function recognition from acoustics: HIGH (replicated in Yurdum et al. 2023 across many languages).

### Beginner explanation
Every known human culture makes music, and most use a home note, small steps between notes, and a steady beat. Even if you don't know a language, you can often tell a lullaby from a dance song just by listening.

### Exercises
1. **Lullaby or dance?** Play (a) a slow, soft, falling melody at 60 BPM: G4/h E4/q D4/q C4/w (repeat with left-hand C3/w); (b) a fast, loud, bouncy one at 140 BPM: C4/e C4/e G4/e G4/e A4/e G4/e E4/e C4/e over left hand C3/q G2/q C3/q G2/q. Ask which would rock a baby to sleep. Reveal Mehr et al. finding that people worldwide can guess.
2. **The home note (tonality).** Play C4 D4 E4 F4 G4 F4 E4 D4 and stop. Ask the learner to tap the key that would "end" it. Most choose C4. Reveal: almost all songs worldwide have a home note.
3. **Small steps rule.** Play a stepwise tune E4 D4 C4 D4 E4 E4 E4/h ("Mary Had a Little Lamb") then a version where every note jumps an octave or more: E4 D5 C3 D6 E3 E5 E2/h. Ask which is easier to sing back. Reveal: most melodies in the world move in small steps.
4. **Five-note scale.** Play only black keys F#4 G#4 A#4 C#5 D#5 freely; explain that pentatonic scales (5 notes) appear in many cultures, and almost anything you play sounds musical.

### Citations
- Savage, P. E., Brown, S., Sakai, E., & Currie, T. E. (2015). Statistical universals reveal the structures and functions of human music. *PNAS*, 112(29), 8987-8992. https://doi.org/10.1073/pnas.1414495112
- Mehr, S. A., Singh, M., Knox, D., Ketter, D. M., Pickens-Jones, D., Atwood, S., Lucas, C., Jacoby, N., Egner, A. A., Hopkins, E. J., Howard, R. M., Hartshorne, J. K., Jennings, M. V., Simson, J., Bainbridge, C. M., Pinker, S., O'Donnell, T. J., Krasnow, M. M., & Glowacki, L. (2019). Universality and diversity in human song. *Science*, 366(6468), eaax0868. https://doi.org/10.1126/science.aax0868 (open PMC: https://pmc.ncbi.nlm.nih.gov/articles/PMC7001657)
- Mehr, S. A., Singh, M., York, H., Glowacki, L., & Krasnow, M. M. (2018). Form and function in human song. *Current Biology*, 28(3), 356-368. https://doi.org/10.1016/j.cub.2017.12.042
- Bainbridge, C. M., Bertolo, M., Youngers, J., et al. (2021). Infants relax in response to unfamiliar foreign lullabies. *Nature Human Behaviour*, 5, 256-264. https://doi.org/10.1038/s41562-020-00963-z
- Yurdum, L., Singh, M., Glowacki, L., et al. (2023). Universal interpretations of vocal music. *PNAS*, 120(37), e2218593120. https://doi.org/10.1073/pnas.2218593120
- Jacoby, N., Polak, R., Grahn, J. A., et al. (2024). Commonality and variation in mental representations of music revealed by a cross-cultural comparison of rhythm priors in 15 countries. *Nature Human Behaviour*, 8, 846-877. https://doi.org/10.1038/s41562-023-01800-9

---

## 8. Why did music evolve? Competing hypotheses

### Key findings
- **Sexual selection** (Darwin 1871; Miller 2000): music as courtship display. Weak direct evidence; little support in recent large studies.
- **"Auditory cheesecake"** (Pinker 1997): music is a by-product that tickles faculties evolved for language, auditory scene analysis, emotion and motor control - not an adaptation itself.
- **Social bonding hypothesis** (Savage, Loui, Tarr, Schachner, Glowacki, Mithen & Fitch 2021, *Behavioral and Brain Sciences*, "Music as a coevolved system for social bonding"): musicality evolved (through gene-culture coevolution) to strengthen and expand social bonds - between infant and caregiver, and among groups. Supporting evidence: synchronised movement and singing increase cooperation, pain thresholds (endorphin proxy) and liking (e.g., Tarr et al. 2016; Hove & Risen 2009; Wiltermuth & Heath 2009; Pearce, Launay & Dunbar 2015 "ice-breaker" effect).
- **Credible signalling hypothesis** (Mehr, Krasnow, Bryant & Hagen 2021, same BBS issue, "Origins of music in credible signaling"): music evolved as an honest signal - (1) coalition quality (a group that can perform coordinated music/dance is a strong, cohesive group - signalled to outsiders), and (2) parental attention (infant-directed song is a costly, hard-to-fake signal that a caregiver is attending). They argue social bonding is an *effect*, not the original function.
- The BBS target articles drew dozens of commentaries; the debate is unresolved. The hypotheses aren't fully exclusive. Many researchers favour multi-functional or "mosaic" views (music built from components with separate histories, e.g., beat, pitch processing, vocal learning; Honing 2018 "musicality" framework).

### Confidence
That group music-making increases social closeness short-term: MEDIUM-HIGH (but effect sizes modest and some replication concerns). Any single evolutionary origin story: LOW (inherently hard to test). Present as competing hypotheses.

### Beginner explanation
Nobody knows for sure why humans evolved music, but leading ideas are that it bonds people together (singing to babies, singing in groups) or that it signals "I'm paying attention to you" and "our group is strong". It might also be a happy side effect of brains built for language and movement.

### Exercises
1. **Play together.** Duet mode: the app plays a left-hand ostinato C3/q G3/q C3/q G3/q; the learner plays C4 on every beat with it, trying to land exactly together. Ask afterwards: "Did it feel good when you were perfectly in sync?" Reveal synchrony and bonding research.
2. **Lullaby for one.** Learner plays a soft slow lullaby (G4/h E4/h G4/q G4/q E4/h; F4/q E4/q D4/q E4/q C4/w) at 60 BPM, imagining singing to a baby. Explain the credible-signalling idea of infant-directed song.
3. **Call and response.** App plays C4 E4 G4/h; learner echoes. App plays G4 E4 C4/h; learner echoes. Explain call-and-response is found in many cultures and supports group coordination.

### Citations
- Savage, P. E., Loui, P., Tarr, B., Schachner, A., Glowacki, L., Mithen, S., & Fitch, W. T. (2021). Music as a coevolved system for social bonding. *Behavioral and Brain Sciences*, 44, e59. https://doi.org/10.1017/S0140525X20000333
- Mehr, S. A., Krasnow, M. M., Bryant, G. A., & Hagen, E. H. (2021). Origins of music in credible signaling. *Behavioral and Brain Sciences*, 44, e60. https://doi.org/10.1017/S0140525X20000345
- Pinker, S. (1997). *How the Mind Works*. Norton.
- Honing, H. (Ed.) (2018). *The Origins of Musicality*. MIT Press. https://mitpress.mit.edu/9780262538510/the-origins-of-musicality/
- Tarr, B., Launay, J., & Dunbar, R. I. M. (2016). Silent disco: dancing in synchrony leads to elevated pain thresholds and social closeness. *Evolution and Human Behavior*, 37(5), 343-349. https://doi.org/10.1016/j.evolhumbehav.2016.02.004
- Pearce, E., Launay, J., & Dunbar, R. I. M. (2015). The ice-breaker effect: singing mediates fast social bonding. *Royal Society Open Science*, 2, 150221. https://doi.org/10.1098/rsos.150221
- Wiltermuth, S. S., & Heath, C. (2009). Synchrony and cooperation. *Psychological Science*, 20(1), 1-5. https://doi.org/10.1111/j.1467-9280.2008.02253.x
- Hove, M. J., & Risen, J. L. (2009). It's all in the timing: interpersonal synchrony increases affiliation. *Social Cognition*, 27(6), 949-960. https://doi.org/10.1521/soco.2009.27.6.949

---

## 9. Music and memory; earworms

### Key findings
- **Music-evoked autobiographical memories** (MEAMs) are vivid and emotional; Janata, Tomic & Rakowski (2007) found ~30% of popular songs from childhood/adolescence evoked memories. The medial prefrontal cortex tracks tonal structure and autobiographical salience (Janata 2009). A "reminiscence bump" for music from ages ~10-30 is robust (Krumhansl & Zupnick 2013).
- **Preservation in dementia**: musical memory can be relatively spared in Alzheimer's disease; Jacobsen et al. (2015, *Brain*) found brain regions encoding long-known music (caudal anterior cingulate, ventral pre-SMA) show less atrophy.
- **Melody aids verbal memory** (alphabet song), though mainly when the melody is simple and repeated (Wallace 1994).
- **Earworms** (involuntary musical imagery, INMI): ~90% of people experience them at least weekly (Liikkanen 2012). Jakubowski, Finkel, Stewart & Müllensiefen (2017, *Psychology of Aesthetics, Creativity and the Arts*): earworm tunes tend to be faster, have more common global melodic contours (rise then fall) and unusual interval patterns (repeated notes or surprising leaps) - "familiar shape with a twist". Triggers: recent and repeated exposure, memory associations, low-attention states. Effective cures reported: chewing gum (Beaman et al. 2015), engaging tasks (e.g., anagrams), or listening to the whole song to "complete" it.

### Confidence
Strong music-memory link and reminiscence bump: HIGH. Dementia sparing: MEDIUM-HIGH (heterogeneous). Earworm melodic features: MEDIUM (one main large study). Gum: MEDIUM-LOW (single lab).

### Beginner explanation
Music sticks in memory unusually well, which is why a song can transport you back years and why tunes get stuck in your head. Catchy tunes often use a familiar up-and-down shape plus one memorable surprise.

### Exercises
1. **Memory with and without a tune.** Show 7 letters (e.g., A B C D E F G) and have the app sing/play them to C4 C4 G4 G4 A4 A4 G4/h. Next day (spaced repetition), ask recall. Light, fun demo of melody as a memory scaffold.
2. **Build an earworm.** Compare (a) C4 D4 E4 F4 G4 F4 E4 D4 C4/h (plain arch) with (b) C4 C4 C4 G4 E4 E4 C5/q G4/h (repeated notes + leap). Ask which they'll still be humming in an hour; prompt in-app later.
3. **Name that tune from rhythm vs pitch.** Play only the rhythm of "Happy Birthday" on C4 (all same note: e. s q q q h) then the full melody G4 G4 A4 G4 C5 B4/h. Ask when they recognised it. Reveals that melody (pitch contour) carries much of memory.

### Citations
- Janata, P., Tomic, S. T., & Rakowski, S. K. (2007). Characterisation of music-evoked autobiographical memories. *Memory*, 15(8), 845-860. https://doi.org/10.1080/09658210701734593
- Janata, P. (2009). The neural architecture of music-evoked autobiographical memories. *Cerebral Cortex*, 19(11), 2579-2594. https://doi.org/10.1093/cercor/bhp008
- Krumhansl, C. L., & Zupnick, J. A. (2013). Cascading reminiscence bumps in popular music. *Psychological Science*, 24(10), 2057-2068. https://doi.org/10.1177/0956797613486486
- Jacobsen, J.-H., Stelzer, J., Fritz, T. H., Chételat, G., La Joie, R., & Turner, R. (2015). Why musical memory can be preserved in advanced Alzheimer's disease. *Brain*, 138(8), 2438-2450. https://doi.org/10.1093/brain/awv135
- Wallace, W. T. (1994). Memory for music: effect of melody on recall of text. *JEP: LMC*, 20(6), 1471-1485. https://doi.org/10.1037/0278-7393.20.6.1471
- Liikkanen, L. A. (2012). Musical activities predispose to involuntary musical imagery. *Psychology of Music*, 40(2), 236-256. https://doi.org/10.1177/0305735611406578
- Jakubowski, K., Finkel, S., Stewart, L., & Müllensiefen, D. (2017). Dissecting an earworm: melodic features and song popularity predict involuntary musical imagery. *Psychology of Aesthetics, Creativity, and the Arts*, 11(2), 122-135. https://doi.org/10.1037/aca0000090
- Beaman, C. P., Powell, K., & Rapley, E. (2015). Want to block earworms from conscious awareness? B(u)y gum! *Quarterly Journal of Experimental Psychology*, 68(6), 1049-1057. https://doi.org/10.1080/17470218.2015.1034142

---

## 10. Why repetition?

### Key findings
- **Repetition is a defining property of music.** Margulis (*On Repeat: How Music Plays the Mind*, 2014) estimates that about 90% of music people hear is material they've heard before, and that repetition within pieces (choruses, riffs, ostinatos) is vastly more common than in speech or literature.
- **Speech-to-song illusion.** Deutsch, Henthorn & Lapidis (2011): a spoken phrase ("sometimes behave so strangely"), looped several times, starts to sound sung. Margulis argues repetition shifts attention from meaning to sound and movement - it transforms how we listen.
- **Repetition makes things musical.** Margulis (2013) found listeners rated randomly generated "modern" pieces as more enjoyable, interesting and *more likely composed by a human* when segments were repeated.
- **Mere exposure** (Zajonc 1968): familiarity increases liking, up to a point; for music, liking often follows an inverted-U across repeated hearings (Szpunar, Schellenberg & Pliner 2004), linked to the predictability sweet spot (Section 5). Repetition lets listeners "participate" by anticipating - you hum along in your head.
- **Learning implication.** Repetition is also how musical skill is acquired: sequence learning, chunking and motor consolidation all depend on repeated practice.

### Confidence
Prevalence of repetition and speech-to-song illusion: HIGH (illusion robust, though strength varies by language and stimulus). Repetition increasing "musicality" ratings: MEDIUM. Inverted-U of liking with exposure: MEDIUM.

### Beginner explanation
Music repeats far more than speech does, and repetition is what lets you predict, sing along and feel "inside" a song. Even ordinary words start to sound like singing when you hear them looped.

### Exercises
1. **Speech-to-song [synth/recording].** Play a short spoken phrase once, then loop it 8 times; ask whether it began to sound like singing. Then invite the learner to pick out the "melody" on the piano (the app suggests the nearest notes, e.g., D4 D4 C4 Bb3 C4).
2. **Random vs repeated.** Play a random 8-note line (C4 F#4 B3 E5 G4 D#4 A4 C#5) once; then play it twice in a row, then a "song" form A-A-B-A with B = C4 D4 E4 G4/h. Ask which sounds most like real music. Reveal Margulis 2013.
3. **Ostinato.** Learner repeats left-hand C3 G3 C4 G3 (eighths) eight times while the app improvises above. Ask whether repeating got boring or hypnotic; discuss riffs and grooves.
4. **Liking over time.** Play a short unfamiliar 4-bar tune (e.g., A4 C5 B4 G4 | A4 E4/h | F4 A4 G4 E4 | D4/w) and ask for a 1-5 liking rating after 1st, 3rd and 6th listen (spaced over the stage). Show the learner's own exposure curve.

### Citations
- Margulis, E. H. (2014). *On Repeat: How Music Plays the Mind*. Oxford University Press. https://doi.org/10.1093/acprof:oso/9780199990825.001.0001
- Margulis, E. H. (2013). Aesthetic responses to repetition in unfamiliar music. *Empirical Studies of the Arts*, 31(1), 45-57. https://doi.org/10.2190/EM.31.1.c
- Deutsch, D., Henthorn, T., & Lapidis, R. (2011). Illusory transformation from speech to song. *JASA*, 129(4), 2245-2252. https://doi.org/10.1121/1.3562174
- Zajonc, R. B. (1968). Attitudinal effects of mere exposure. *JPSP*, 9(2, Pt.2), 1-27. https://doi.org/10.1037/h0025848
- Szpunar, K. K., Schellenberg, E. G., & Pliner, P. (2004). Liking and memory for musical stimuli as a function of exposure. *JEP: LMC*, 30(2), 370-381. https://doi.org/10.1037/0278-7393.30.2.370

---

## Suggested stage flow (synthesis)

A 10-15 minute opening stage built from the above, ordered from concrete to abstract:

1. **Sound is vibration** (Sec. 1, ex. 2-3) - press a key, see the wave.
2. **The hidden notes** (Sec. 1, ex. 1) - sympathetic resonance "magic trick" (memorable hook; works only on acoustic pianos - for digital pianos use a synth spectrum view).
3. **Same note, higher voice** (Sec. 2, ex. 1-2) - introduces C keys and octaves; leads naturally into keyboard geography.
4. **Smooth vs clashy** (Sec. 3, ex. 1, 3) - tension and release.
5. **Find the beat** (Sec. 4, ex. 1, 3) - tap along; groove sweet spot.
6. **Guess the next note** (Sec. 5, ex. 1-2) - dopamine and prediction.
7. **Happy or sad?** (Sec. 6, ex. 1-2) - with the cultural caveat.
8. **Music everywhere** (Sec. 7, ex. 1) - lullaby vs dance; universals.
9. **Why we sing together** (Sec. 8, ex. 1) - first duet with the app.
10. **Play it again** (Sec. 10, ex. 3) - the learner's first ostinato; end the stage by making music.

Design principles from the research: keep each claim tied to something the learner *hears and does*; always use a question before the reveal (exploits expectation/reward, Sec. 5); mark contested claims gently ("scientists are still debating..."), and avoid universal claims about major=happy or consonance preference.

## Further reading (reviews)
- Patel, A. D. (2008). *Music, Language, and the Brain*. Oxford University Press.
- Zatorre, R. (2023). *From Perception to Pleasure: The Neuroscience of Music and Why We Love It*. Oxford University Press. https://doi.org/10.1093/oso/9780197558287.001.0001
- Huron, D. (2001). Is music an evolutionary adaptation? *Annals NYAS*, 930, 43-61. https://doi.org/10.1111/j.1749-6632.2001.tb05724.x
- Jacoby, N., Margulis, E. H., Clayton, M., et al. (2020). Cross-cultural work in music cognition: challenges, insights, and recommendations. *Music Perception*, 37(3), 185-195. https://doi.org/10.1525/mp.2020.37.3.185
- Vuust, P., Heggli, O. A., Friston, K. J., & Kringelbach, M. L. (2022). Music in the brain. *Nature Reviews Neuroscience*, 23, 287-305. https://doi.org/10.1038/s41583-022-00578-5
