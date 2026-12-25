# Piano / Music Learning Apps: Competitive and UX Research

*Prepared 2026-12-25 for the calm, self-paced Flutter piano app (Android + web), sister of the chess-learning app.*

## 0. Method and confidence

This draws on web searches of review aggregates (Trustpilot, App Store, GummySearch's Reddit roll-ups), editorial reviews (MusicRadar, American Songwriter, TechRadar, Pianoers, Stuff), vendor documentation (Flowkey, Simply, Piano Marvel), platform documentation (caniuse, MDN, Chrome), and the motor-learning literature on augmented feedback. Confidence labels:

- **[E]** Evidence: a source found in this session says it directly.
- **[P]** Pattern: a recurring theme in reviews, or widely known product behaviour. I give a representative source where I have one, but this is not a systematic count.
- **[J]** Judgement: design inference.

Caveats: the Reddit evidence is secondhand (aggregators), and individual reviews are anecdotal. Some comparison sites are affiliate or sponsored, and I note where. The search did not turn up an r/piano thread specifically about falling notes and reading, so that claim rests on editorial reviews plus the general pattern.

---

## 1. Landscape in one paragraph per competitor

- **Simply Piano (JoyTunes/Simply):** best-in-class first-week experience. Short, song-first lessons with immediate mic/MIDI feedback make you *feel* you are progressing. The criticisms are that it plateaus at beginner level, its real reading ability is murky, and it uses aggressive trial-to-subscription billing. Pianoers: its core skill is "making you feel like you're progressing", and whether you are building real skill is "murkier" [E]. American Songwriter calls it good mainly for novices [E]. Trustpilot reviewers report unannounced charges and refund chases [E, anecdotal]. Simply's own help page shows payments can run through Stripe rather than the store, so users may need to cancel in more than one place [E].
- **Flowkey:** song library with video of real hands plus notation, and a well-loved **Wait Mode**. Its biggest pain point is mic detection in Wait Mode, especially for two-handed playing and chords. Flowkey's support itself tells acoustic-piano users to switch to the more forgiving "Just Play" mode [E].
- **Yousician:** gamified, multi-instrument, scrolling "highway" with scores. One user found its detection more reliable than Flowkey's under identical conditions (anecdotal) [E]. Common complaints are price ($120–180/yr per a 2026 comparison [E]) and score-chasing pressure [P].
- **Skoove:** structured course with immediate pitch-error feedback. Mic struggles with fast passages; reviewers flag subscription-cancellation complaints [E]. American Songwriter frames it as "better for intermediates" [E].
- **Playground Sessions:** video lessons plus a scored "rock band" style player. MusicRadar reviewed it [E]. Known for strong MIDI integration and weak mic support [P].
- **Piano Marvel:** the reading-first option. The Reddit aggregate rates it 4.5/5 and recommends it for learning to read [E]. It has a 90-level **SASR** sight-reading assessment with thousands of excerpts and adaptive selection [E]. Weaknesses are that it "might feel too professional" for some users, and one reviewer saw grace notes scored as regular notes [E]. Effectively MIDI-first [P].
- **Pianote:** human-teacher video membership with community. Its weakness is a lack of real-time feedback [P].
- **Duolingo Music:** tap-the-on-screen-keys theory and reading, strongly streak-driven. TechRadar's reviewer admits "it's probably just the achievement of keeping a decent streak" that keeps them going [E]. No external MIDI as of April 2025 [E]. Its approach to no-instrument users is a useful pattern.
- **Synthesia:** falling notes over a keyboard ("piano hero"). Powerful for learning specific songs. Teachers widely see it as a reading crutch [P].
- **Melodics:** short daily "lessons" for finger drumming and keys, with a practice-time focus [P].
- **musictheory.net / Tenuto / EarMaster:** single-purpose drill tools (note naming, intervals, ear training) with configurable, minimal, self-paced exercises and no social pressure. EarMaster adds sing-back and rhythm tapping via mic [P].

**Strategic gap [J]:** no one combines *Simply's onboarding warmth* with *Piano Marvel's reading rigour* in a *calm, no-streak-guilt* wrapper that also works for people with no instrument. That is our position.

---

## 2. Motor-learning science that should shape feedback design

1. **Guidance hypothesis (Salmoni, Schmidt & Walter, 1984).** Their review of knowledge-of-results (KR) studies found that feedback on every trial helps performance *during practice* but often hurts *retention*. Learners come to depend on it, neglect their own kinesthetic and auditory feedback, and make "maladaptive short-term corrections" [E]. So the 100% real-time green/red that every piano app ships is the condition the literature predicts will feel best and transfer worst.
2. **Reduced and faded KR (Winstein & Schmidt, 1990).** KR on 67% of trials, faded across practice, gave better retention than KR on 100% of trials [E]. With faded schedules, learners shift onto intrinsic feedback [E].
3. **Mixed evidence, so be humble.** Several studies find no reversal effect. Feedback that induces an *external focus* (on the sound or the effect) can work well even at high frequency [E]. Wulf & Shea's review is the standard counterpoint [E, citation only]. The practical reading [J]: fade *corrective, error-pointing* feedback, but keep *outcome/effect* feedback (hearing yourself; "that phrase was even") freely available.
4. **KR vs KP.** Knowledge of results is the outcome (score, notes correct). Knowledge of performance is about the movement (timing drift, rushing beat 3, uneven left hand). For piano, KP about *timing* is high-value and hard for learners to perceive themselves. Wrong notes are easy to perceive by ear [J].
5. **Self-controlled feedback.** Letting learners request feedback when they want it tends to improve learning. Patterson et al. (2011) show that even a low proportion of self-controlled trials works [E, from the Patterson PDF in results]. This is a gift to a "calm" app: feedback on request is both kinder and better for learning [J].
6. **Summary feedback.** Feedback after a phrase or run ("bandwidth" or summary KR) rather than per note is the standard way to reduce frequency [P, from the same literature].

---

## 3. Top 25 recommendations, ranked by impact

Each item has: **what to do**, **why** (evidence), and a **confidence** label.

### 1. Make Wait Mode the default for new material, then let the learner graduate to tempo
Show the note and wait until it is played correctly, with no penalty for time. It is the single most praised feature in Flowkey reviews ("invaluable") [E]. It removes the panic of a highway scrolling past you, and it fits "calm, self-paced" exactly. Progression: Wait, then a slow steady tempo (50–70%), then target tempo. **[E]**

### 2. Teach reading on real notation from day one; never make falling notes the only view
Falling-note and highway UIs (Synthesia, Yousician, Simply's simplified views) let people play songs without reading, and reviewers repeatedly say these apps don't produce real sheet-music readers (Pianoers; American Songwriter) [E]. Meanwhile, the app Reddit recommends for reading (Piano Marvel) is notation-first [E]. Use a scrolling or paged staff as the primary surface. Offer a keyboard-highlight hint that **fades** (see #4). If falling notes exist at all, put them in an explicit "learn this song by ear and eye" mode, not the core path. **[E/P]**

### 3. Fade corrective feedback; keep outcome feedback on request
Implement a feedback schedule: per-note highlights while a skill is new, then phrase-level summaries, then just "play it, then ask how it went". Base this on Salmoni et al. 1984 and Winstein & Schmidt 1990 [E]. Expose a "Show me how I did" button, which is self-controlled KR [E]. **[E]**

### 4. Fade guidance hints with mastery (keyboard labels, note names, finger numbers)
Note-name labels and lit keys are physical guidance, and the guidance hypothesis applies to them as well [E]. Remove them automatically as accuracy holds across sessions, and let the learner re-summon them with one tap. Show the learner the fade ("You're reading these without labels now"), because visible progress motivates. **[E/J]**

### 5. Zero-instrument first session: a meaningful result in under 3 minutes, with no hardware and no account
Simply's strength is the first few minutes [P]. Duolingo Music proves on-screen-keys learning works for absolute beginners [E]. Let the first session run entirely on the on-screen keyboard: play a 4-note melody, read it, hear it. Ask about hardware afterwards. Never require sign-up before value. **[E/P]**

### 6. Treat MIDI as first-class and the mic as best-effort, and say so honestly
Reviewers consistently describe MIDI as the more reliable input; mic misses fast passages and chords [E]. Flowkey itself steers acoustic users away from Wait Mode [E]. Onboarding copy: "Have a digital keyboard with USB? That's the best experience. Acoustic piano? We'll listen, and here's what works best." In mic mode, keep content monophonic or single-hand early, and loosen chord matching. **[E]**

### 7. Make detection errors forgivable and visible
When the mic misses a note, the user blames the app, and these misses are the most common 1-star theme for Flowkey [E]. Provide: (a) a live "what I heard" indicator, (b) a "that was right, move on" skip in Wait Mode, (c) per-device calibration (noise floor, test chord), and (d) automatic tolerance widening after repeated failures on the same note. **[E/J]**

### 8. Platform-aware MIDI setup (web: Chrome/Edge/Firefox only, never Safari)
Web MIDI is supported in Chromium and in Firefox 108+, gated behind a permission prompt. Safari on macOS and iOS has **no** support [E]. On web, detect the browser and explain the permission before triggering it. On Safari, say plainly that "MIDI needs Chrome, Edge or Firefox" and offer mic or on-screen input. On Android, use USB-OTG MIDI via a plugin (e.g. `flutter_midi_command`) and show a "plug it in now" step with an animated cable diagram. **[E]**

### 9. Short lessons: 3–7 minutes, with natural stopping points
Melodics, Duolingo and Simply all use bite-sized units [P]. Short units lower the activation energy and suit spaced practice. Every lesson should end on a success and state what is next, so stopping feels finished rather than abandoned. **[P]**

### 10. Replace streaks with gentle consistency, with no loss mechanics
Streak anxiety is well described: the motive shifts from "I want to learn" to "I'm afraid of losing my progress", producing a "minimum viable effort" loop of doing the easiest lesson to keep the streak alive [E]. That loop is especially harmful for a motor skill, where quality repetition matters. Use instead a *practice calendar* that only ever adds (days practised this month, minutes this week), with no flame that dies, no guilt notifications, and optional reminders that the user sets. This matches the chess app's calm brand. **[E]**

### 11. A built-in tempo ladder and slow-practice nudge
Slow, accurate practice is the universal teacher advice [P]. Offer a "tempo ladder": once a phrase is clean at 60%, suggest 70%, and so on. Reward *accuracy at a tempo*, never raw speed. **[P/J]**

### 12. Loop and section practice on any passage
Intermediates in reviews want to drill the hard four bars, not replay the whole song [P]. Allow drag-select of a bar range plus looping, combined with the tempo ladder and with hands-separate practice. **[P]**

### 13. Hands-separate, then hands-together, built into every piece
This is standard pedagogy, and two-handed play is where mic detection fails most [E]. Make the default flow RH, then LH, then HT, with the option to skip. **[E/P]**

### 14. Timing feedback (KP) as a calm visual after the phrase
After a phrase, show a small timeline of early/late dots, with optional metronome-relative coloring. This is knowledge of performance learners can't easily self-perceive [J]. Deliver it after the phrase, not during, to avoid split attention and over-guidance [E, guidance hypothesis]. **[E/J]**

### 15. A reading-skill track separate from songs (sight-reading drills)
Piano Marvel's SASR shows demand for leveled, measurable reading [E]. Generate short, novel 2–4 bar excerpts at the learner's level, each played *once* (true sight reading: no repeats, no wait mode), and track a reading level over time. Procedural generation means content never runs out. **[E/J]**

### 16. A placement test for returning players
Intermediates complain of being forced through beginner content or stuck "repeating the same stuff" [E]. Offer a 5-minute optional placement (read a few excerpts, play a scale) that unlocks the right level. **[E]**

### 17. Honest, cancellable, no-surprise monetisation
Surprise charges after a trial and confusing multi-channel cancellation are a recurring Trustpilot theme for Simply and Skoove [E]. If we monetise: no card for a trial, a reminder 2 days before any charge, one-tap cancel, and a generous free core. Trust is the brand. **[E]**

### 18. Ear and theory micro-drills that work without a piano
musictheory.net, Tenuto and EarMaster show that note-naming, interval, rhythm-tapping and key-signature drills are valuable on their own [P]. They give no-instrument users (commuters, people before buying a keyboard) a meaningful daily path, and they feed the reading track. **[P]**

### 19. Rhythm by tapping
Clap or tap rhythms on the screen (or on any key) before playing pitches. This separates the two hardest reading dimensions. It is cheap to build and works without an instrument. **[P/J]**

### 20. Latency calibration and offset
Bluetooth audio and web audio add tens to hundreds of milliseconds. Without calibration, timing feedback (#14) is wrong and feels unfair [J]. Run a tap-along calibration at setup, and remind the user to use wired headphones or the speaker. **[J]**

### 21. Accessibility as a baseline, not an add-on
Requirements: colour-blind-safe correct/incorrect cues (shape plus colour, e.g. check/cross and note-head fill, never red/green alone); scalable notation; a high-contrast staff theme; screen-reader labels for all controls; left-handed and one-handed content options; adjustable note-hold tolerance for motor impairments; and captions and transcripts for any video [J, standard WCAG practice]. Reduced-motion mode should replace scrolling notation with paging. **[J]**

### 22. Repertoire that matters to adults, plus theory-in-context
Simply wins on pop songs [E]. Learners want recognisable music. Public-domain classics, folk melodies and original pieces in many styles avoid licensing costs. Attach a one-line "what's new here" (a new note, a new rhythm) to each piece, so songs teach rather than just entertain. **[E/J]**

### 23. Recording and self-listening
Record a take, listen back, and optionally compare it to the reference. Self-evaluation builds the intrinsic error detection the guidance hypothesis says over-feedback erodes [E]. This is also a calm, private "proof of progress" in place of leaderboards. **[E/J]**

### 24. Spaced review of earlier pieces and skills
Surface "revisit: Ode to Joy, 2 weeks ago" items. Retention, not acquisition, is what matters [E, Salmoni]. This is the same spaced-repetition engine the chess app likely uses for tactics, so reuse it. **[J]**

### 25. Week-1 and month-1 anti-quit design
People quit in week 1 over setup friction (mic and MIDI), early detection failure, paywalls before value, and lessons that feel too long or childish [E/P]. They quit in month 1 at the plateau ("same stuff again", hitting the limits of simplified arrangements), when reading never clicks, under streak burnout, and at the first renewal charge [E]. Explicit countermeasures: ship #5–#8 for week 1, and #10, #15, #16 and #17 for month 1. Add a gentle "welcome back, here's a 3-minute warm-up" after absences, never "you lost your streak". **[E/P]**

---

## 4. Anti-patterns to avoid

1. **Streak loss mechanics and guilt notifications** ("Your streak is about to die!"). These cause anxiety and minimum-effort practice [E].
2. **Falling notes or a highway as the only display.** These produce song-players who can't read [E/P].
3. **100% real-time per-note red/green with no fading.** It feels great and retains poorly [E].
4. **Hiding value behind a paywall in the first session; requiring a card for a trial; hard cancellation** [E].
5. **Wait Mode that silently refuses a correct note.** Mic false negatives with no override are the top Flowkey complaint [E].
6. **Requiring an account or hardware before the first success** [P].
7. **Scoring speed or perfection over accuracy at a chosen tempo** [J].
8. **Leaderboards and social comparison by default.** Off-brand for "calm", and they demotivate slower adult learners [J].
9. **Promising "learn piano fast".** It sets up a plateau disappointment in month 1 [E: the Pianoers critique of feel-good progress].
10. **Childish tone for adult learners**, or an adult-only tone for kids. Use one warm, neutral voice like the chess app's [J].
11. **Simplified arrangements forever.** There must be a visible bridge to real, full scores [E].
12. **Long unskippable video intros.** Respect self-pacing [P].
13. **Counting grace notes or ornaments as errors**, and other rigid scoring. One Piano Marvel review flags exactly this [E].
14. **Assuming Safari supports Web MIDI** [E].
15. **Feedback during the phrase that splits attention between the screen and the hands** for skills the learner already has [E/J].

---

## 5. Onboarding blueprint (synthesised)

1. **Welcome (10 s).** "Learn at your own pace. No streaks, no pressure." One tap starts.
2. **Instant play (90 s).** On-screen keyboard. Play the 3 notes shown on a staff, which are also lit on the keys. Success sound.
3. **Read one thing (60 s).** The same notes with key highlights off: "You just read music."
4. **Equipment question.** No instrument / digital keyboard (MIDI) / acoustic piano or keyboard (mic). Branch:
   - *MIDI:* platform-specific instructions, permission explainer, then "press any key" confirmation.
   - *Mic:* quiet-room tip, calibration with a single note and then a chord, plus "we'll be forgiving; tap ✓ if we miss you."
   - *None:* the theory, ear and on-screen path, with "add a keyboard any time".
5. **Experience question.** New / some / returning, and returning offers the placement test.
6. **Goal (optional).** Read music, play songs, or both. This only reorders content and never locks it.
7. **Optional account** to sync progress, shared with the chess app's account system if one exists.

---

## 6. Proposed feature roadmap

### v1: Calm core (ship it)
- Grand staff notation renderer (treble first, bass by level ~5), with paged and scrolling modes
- On-screen keyboard input (touch, multi-touch), USB MIDI on Android, Web MIDI on Chromium and Firefox, with a graceful Safari message
- Wait Mode, plus a tempo slider (40–100%) and metronome
- ~40 short lessons: notes C-position, rhythm basics, simple RH melodies, then LH, then simple HT
- Faded feedback v1: per-note feedback in new lessons, phrase summary in review, and a "show how I did" button
- Fading key labels and note names tied to mastery
- Rhythm tap drills and note-naming drills (no instrument needed)
- Non-punitive practice calendar (additive only); optional user-set reminder
- Colour-blind-safe cues, scalable notation, reduced motion, screen-reader labels
- Offline-first local progress; no account required

### v2: Depth and listening
- Microphone pitch detection (monophonic first, then simple dyads), calibration, a "what I heard" display, and a manual override
- Latency calibration
- Loop/section practice, tempo ladder, hands-separate flow
- Post-phrase timing (KP) visualisation
- Procedural sight-reading generator and a reading level (SASR-like, our own scale)
- Placement test
- Interval and chord ear training
- Record and listen back
- Spaced review queue
- Public-domain and original repertoire library (~100 pieces), each tagged with skills
- Account sync shared with the chess app

### v3: Intermediate and beyond
- Polyphonic mic detection improvements; chord voicing feedback
- Import MusicXML (user's own scores) with all practice tools
- Dynamics and articulation feedback via MIDI velocity, and pedal (CC64) feedback
- Scales, arpeggios and technique tracks with tempo goals
- Lead-sheet and chord-symbol reading, plus basic improvisation and accompaniment patterns
- Teacher/parent share link (read-only progress), with no social feed
- Adaptive curriculum (difficulty from per-skill error models)
- Optional gentle "weekly reflection" (minutes, pieces revisited, reading level change)

---

## 7. Mapping to the chess sister app (reuse)

- **Calm brand:** no streak loss and an additive calendar, shared across both apps [J].
- **Spaced repetition engine:** chess tactics review maps onto piece and skill review [J].
- **Hint fading:** chess's "show hint" and piano's key labels are both guidance to be faded [E: guidance hypothesis].
- **Puzzle-of-the-day becomes "excerpt of the day"**, a one-shot sight-reading item [J].

---

## 8. Open questions for validation

1. How accurate is Flutter-side mic pitch detection on low-end Android phones next to an acoustic piano? Prototype and measure before v2 commitments.
2. Is our faded-feedback schedule perceived as "less helpful" in the first week? Run an A/B on retention (a re-test after 2 days without feedback), not on session satisfaction.
3. How large is the no-instrument segment, and does it convert to an instrument later?
4. What do Firefox for Android and Web MIDI support look like in practice? The caniuse entries conflict [E].

---

## 9. Citations

Competitor reviews and user feedback
- Pianoers, Simply Piano review: https://pianoers.com/simply-piano/
- American Songwriter, Simply Piano review: https://americansongwriter.com/simply-piano-review/
- American Songwriter, Best piano learning apps 2025: https://americansongwriter.com/best-piano-learning-apps/
- American Songwriter, Skoove review: https://americansongwriter.com/skoove-review/
- MusicRadar, Simply Piano review: https://www.musicradar.com/reviews/simply-piano-review
- MusicRadar, Playground Sessions review: https://musicradar.com/reviews/playground-sessions-review
- MusicRadar, flowkey review: https://www.musicradar.com/reviews/flowkey-review
- GummySearch, Piano app reviews from Reddit: https://gummysearch.com/tools/best-products/piano-app/
- GummySearch, Piano learning app reviews from Reddit: https://gummysearch.com/tools/best-products/piano-learning-app/
- Justuseapp, Simply Piano reviews: https://justuseapp.com/en/app/1019442026/simply-piano-by-joytunes/reviews
- TidBITS, Learn to tickle the ivories with Simply Piano: https://tidbits.com/2022/01/20/learn-to-tickle-the-ivories-with-simply-piano/
- Trustpilot, flowkey: https://uk.trustpilot.com/review/flowkey.com?page=2 and https://www.trustpilot.com/review/flowkey.com?page=3
- App Store, flowkey: https://apps.apple.com/us/app/flowkey-learn-to-play-piano/id1020357408
- Dan Hon, Flowkey review: https://danhon.substack.com/p/flowkey-review
- Stuff, piano app comparison: https://www.stuff.tv/?p=989306
- HackerNoon, Best piano learning apps 2026: https://hackernoon.com/lite/best-piano-learning-apps-in-2026-an-in-depth-comparison-of-music-education-technology
- Trustpilot, Simply (hellosimply.com): https://ca.trustpilot.com/review/hellosimply.com
- Trustpilot, JoyTunes: https://ca.trustpilot.com/review/joytunes.com
- Trustpilot, simplypiano.com: https://nl-be.trustpilot.com/review/www.simplypiano.com
- Simply help, Cancel your subscription: https://piano-help.hellosimply.com/articles/2636337-cancel-your-subscription
- Unstar (sponsored, low reliability), music apps ranked 2026: https://unstar.app/fr/blog/yousician-simply-piano-flowkey-fender-play-music-learning-apps-ranked-2026
- Piano Marvel, SASR: https://pianomarvel.com/feature/sasr
- Piano Marvel, The Ultimate Sight Reading Test: https://pianomarvel.com/article/the-ultimate-sight-reading-test
- Piano Marvel, Acoustic piano use: https://pianomarvel.com/article/how-to-use-piano-marvel-with-an-acoustic-piano
- Top Ten Reviews, Piano Marvel: https://www.toptenreviews.com/piano-marvel-review
- Mark Plays Piano, Piano Marvel review: https://medium.com/@markplayspiano/to-kick-off-my-series-of-piano-app-reviews-im-going-to-begin-by-taking-a-look-at-piano-marvel-a2eb47a8bd4a
- Pianist's Compass, Piano Marvel review: https://pianistscompass.com/?p=15455
- TechRadar, 4 months of Duolingo Music: https://www.techradar.com/computing/websites-apps/ive-been-using-duolingo-music-for-4-months-alongside-actual-piano-lessons-heres-what-i-found
- Rock Nerd, Duolingo Music review: https://rocknerd.co.uk/2024/11/12/duolingo-music-review/
- Piano Pantry, 365 days of Duolingo: https://pianopantry.com/?p=17937
- Screenwise, Managing Duolingo streaks: https://screenwiseapp.com/guides/managing-duolingo-streaks-when-gamification-becomes-stressful
- mmapped, 3000 days of Duolingo: https://mmapped.blog/posts/39-3000-days-of-duolingo

Platform
- caniuse, Web MIDI: https://caniuse.com/midi
- MDN, Web MIDI API: https://developer.mozilla.org/docs/Web/API/Web_MIDI_API
- Chrome, Web MIDI permission prompt: https://developer.chrome.com/blog/web-midi-permission-prompt
- WebKit bug 107250: https://bugs.webkit.org/show_bug.cgi?id=107250
- Mozilla bug 836897: https://bugzilla.mozilla.org/show_bug.cgi?id=webmidi
- web-features explorer, Web MIDI: https://web-platform-dx.github.io/web-features-explorer/features/web-midi

Motor learning
- Salmoni, Schmidt & Walter (1984), Knowledge of results and motor learning: a review and critical reappraisal, *Psychological Bulletin* 95(3), 355–386. Discussed in: https://pmc.ncbi.nlm.nih.gov/articles/PMC3153799 and https://www.frontiersin.org/articles/10.3389/fpsyg.2010.00190/full
- Winstein & Schmidt (1990), Reduced frequency of knowledge of results enhances motor skill learning, *JEP: LMC* 16, 677–691. Technical report: https://apps.dtic.mil/sti/pdfs/ADA191559.pdf
- Physical guidance and KR: support for the guidance hypothesis: https://experts.nau.edu/en/publications/effects-of-physical-guidance-and-knowledge-of-results-on-motor-le/
- Patterson et al. (2011), self-controlled KR proportion: https://raw.github.com/cartermaclab/carterlab-papers/main/2011_patterson-etal_decreasing-the-proportion-of-self-control-trials-during-the-acquisition-period-does-not-compromise-t.pdf
- Review discussing mixed evidence and attentional focus: https://pmc.ncbi.nlm.nih.gov/articles/PMC1780106 and https://pmc.ncbi.nlm.nih.gov/articles/PMC7205416
- OUHSC, Use of feedback (overview): https://ouhsc.edu/bserdac/dthompso/web/mtrlrng/feedback.htm
- Motor learning fundamentals (open textbook): https://txwes.pressbooks.pub/psychologyoflearningtxwes/chapter/08-1-motor-learning-fundamentals
- Wulf & Shea (2004), review of KR frequency (cited via Patterson et al. 2011; not read directly)
