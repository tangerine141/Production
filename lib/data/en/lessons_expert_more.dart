import '../../models/course.dart';

/// Bài 7–12 của cấp Rất nâng cao.
const expertMoreLessons = <Lesson>[
  // ================================================================
  Lesson(
    id: 'e7',
    title: 'Measuring & analysing audio',
    summary: 'Read a spectrum analyser, LUFS (momentary, short-term, integrated), true peak, dynamic range and correlation to make accurate mix decisions.',
    minutes: 25,
    objectives: [
      'Read a spectrum analyser and compare with a reference',
      'Tell loudness measurements and true peak apart',
      'Use meters to confirm — not replace — your ears',
    ],
    theory: [
      H('Why measure?'),
      P(
        'Ears are fooled by the room, fatigue, volume and even… mood. Meters have no feelings: they help check what ears judge poorly — very low frequencies, overall loudness, stereo width, phase.',
      ),
      Warn(
        'Rule: “listen to decide, measure to confirm”. Don’t mix with your eyes — a song can look great on an analyser and still sound bad.',
      ),
      H('Spectrum analyzer'),
      P(
        'An analyser shows energy by frequency. Horizontal is frequency (log, 20 Hz–20 kHz), vertical is level. Most commercial songs slope gently down towards the highs (close to “pink noise”).',
      ),
      Fig(
        SpectrumFig([('Kick & sub', 30, 100), ('Instrument body', 100, 800), ('Vocal & lead', 800, 5000), ('Hi-hat & air', 5000, 16000)]),
        'Read the analyser by region: each usually has a main “owner”. A region much fuller than the reference needs a look.',
      ),
      Bullets([
        'Set a 4.5 dB/oct slope: a balanced mix then looks nearly flat — easier to read.',
        'Use “average/max hold” to see the trend instead of flicker.',
        'Overlay the spectrum on a same-genre reference.',
        'Watch below 30 Hz: energy there is usually useless and just eats headroom.',
      ]),
      H('Kinds of loudness measurement'),
      TableBlock([
        ['Measure', 'Time window', 'Used for'],
        ['Peak (sample peak)', 'Instant', 'Avoiding clipping in the DAW'],
        ['True peak (dBTP)', 'Instant, including between samples', 'Avoiding distortion in MP3/AAC — limit −1 dBTP'],
        ['Momentary LUFS', '400 ms', 'Loudness moment to moment'],
        ['Short-term LUFS', '3 seconds', 'Comparing sections (verse vs chorus)'],
        ['Integrated LUFS', 'Whole song', 'The number streaming platforms normalise with'],
        ['LRA (Loudness Range)', 'Whole song', 'Loud/quiet difference between parts'],
      ]),
      Fig(
        MeterFig([('Short-term verse', -11), ('Short-term chorus', -8), ('Integrated', -9), ('True peak', -1)], target: -1),
        'E.g. a pop song: chorus about 3 LU louder than verse, overall −9 LUFS, true peak held at −1 dBTP.',
      ),
      H('Dynamics: PLR and crest factor'),
      P(
        'PLR (peak-to-loudness ratio) = true peak − integrated LUFS. High PLR (12–16) → the song “breathes”, clear transients; low (6–8) → squashed, loud but tiring.',
      ),
      Formula('PLR = True Peak − Integrated LUFS', caption: 'Example: −1 dBTP − (−9 LUFS) = 8 dB'),
      H('Correlation & Goniometer'),
      Bullets([
        'Correlation +1: both channels identical (mono).',
        'Correlation 0: completely different channels (very wide).',
        'Negative: out of phase — sound vanishes in mono. A healthy mix usually moves between +0.3 and +0.9.',
        'Goniometer (vectorscope): vertical shape = mono; round spread = wide stereo; horizontal = out of phase.',
      ]),
      Fig(
        SinesFig([('Left', 2, 0.8, 0), ('Right', 2, 0.8, 0.5)], sum: true),
        'Correlation −1: completely inverted channels. Summed to mono it is 0 — the song “disappears”.',
      ),
      Tip('Keep analyser, LUFS meter and correlation meter on the master but in small windows. Glance after listening, don’t stare.'),
    ],
    practice: [
      PracticeTask(
        title: 'Measure reference loudness',
        goal: 'Understand the numbers of commercial songs.',
        toolId: 'loudness',
        steps: [
          'Open the Loudness tool and read the LUFS explanation.',
          'In your DAW, measure integrated LUFS, true peak and LRA of 3 songs in your genre.',
          'Calculate each song’s PLR and put it in a table.',
        ],
        checkpoint: 'You have a reference data table for your genre.',
      ),
      PracticeTask(
        title: 'Compare spectra with a reference',
        goal: 'Use the analyser to find frequency differences.',
        toolId: 'freq_chart',
        steps: [
          'Open the Frequency chart to review the regions.',
          'In your DAW, play the reference and your mix at the same loudness.',
          'Turn on the analyser overlay and find regions differing by more than 3 dB.',
          'Listen to that region again before deciding on EQ.',
        ],
        checkpoint: 'You found at least one area to fix and confirmed it by ear.',
      ),
    ],
    quiz: [
      QuizQuestion(
        'Which number do streaming platforms use to normalise loudness?',
        ['Sample peak', 'Integrated LUFS', 'Momentary LUFS', 'RMS 50 ms'],
        1,
        'Integrated LUFS measures the loudness of the whole song.',
      ),
      QuizQuestion(
        'Why limit true peak to −1 dBTP?',
        ['To make the song quieter', 'To avoid distortion when converting to MP3/AAC', 'Required for WAV', 'To boost bass'],
        1,
        'Lossy encoding can create peaks above 0.',
      ),
      QuizQuestion(
        'A low PLR (about 6) tells you?',
        ['The song “breathes” a lot', 'The song is heavily compressed', 'The song is mono', 'The song is out of phase'],
        1,
        'Small gap between peak and loudness → heavy compression.',
      ),
      QuizQuestion(
        'What does negative correlation signal?',
        ['A too-loud mix', 'Phase problems and lost sound in mono', 'Too much bass', 'Tempo sai'],
        1,
        'The channels tend to be out of phase.',
      ),
      QuizQuestion(
        'The rule for using meters?',
        ['Mix with your eyes', 'Listen to decide, measure to confirm', 'Never measure', 'Trust only the analyser'],
        1,
        'Your ears are still the final judge.',
      ),
    ],
  ),
  // ================================================================
  Lesson(
    id: 'e8',
    title: 'Remixing & working with stems',
    summary: 'Preparing stems, matching tempo/key, rebuilding from an acapella, AI source separation and remix law.',
    minutes: 25,
    objectives: [
      'Prepare and receive stems correctly',
      'Build a new remix around the original acapella',
      'Understand the rights and process to release a remix legally',
    ],
    theory: [
      H('What are stems?'),
      P(
        'Stems are separate audio files per group of a song: drums, bass, harmony, vocals… Played together from the start they recreate the mix. Remixers, mix engineers and DJs all work with stems.',
      ),
      Fig(
        BusFig(['Drums', 'Bass', 'Music', 'Lead vocal', 'Backing vox'], bus: 'Played together', send: 'FX (riser, impact)'),
        'A standard stem set: one WAV per group, same start, same length.',
      ),
      H('Professional stem standards'),
      Bullets([
        'WAV 24-bit, same sample rate as the project (44.1 or 48 kHz).',
        'All start at bar 1 (even with leading silence) and have the same length.',
        'Clear names: SongName_128BPM_Am_Drums.wav.',
        'Two versions: dry (no reverb/delay) and wet (as in the mix) if asked.',
        'Turn off the master limiter when exporting stems.',
      ], numbered: true),
      H('The remix process'),
      Fig(
        FlowFig(['Listen & choose what to keep', 'Match tempo/key', 'New beat', 'New harmony', 'Arrange', 'Mix & master']),
        'Usually keep only the acapella, sometimes one signature instrumental hook — everything else is new.',
      ),
      H('Matching tempo'),
      Bullets([
        'If the new tempo is close to the original (±10%): time-stretch the vocal keeping pitch.',
        'If far apart: use double/half time. An 85 BPM vocal suits a 170 BPM drum & bass beat.',
        'Put a warp marker at the start of each line so the vocal sits on the grid.',
      ]),
      Fig(
        GridFig([GridRow('Original 85', 'x...x...'), GridRow('DnB 170', 'x.x.x.x.x.x.x.x.')]),
        'Half-time / double-time: each beat of the 85 BPM original equals two at 170 BPM — the vocal keeps its speed.',
      ),
      H('Matching key & new harmony'),
      P(
        'Find the vocal’s key, then write a new progression in it. The secret of a remix “with soul”: change the harmonic colour — e.g. a happy major original, remixed with minor or 7th/9th chords for something sadder and deeper.',
      ),
      Fig(
        KeysFig([57, 60, 64, 67], start: 57, chord: true, labels: ['A', 'C', 'E', 'G']),
        'A C major vocal can sit on Am7 (A–C–E–G): same notes, more melancholy.',
      ),
      H('AI source separation'),
      P(
        'Stem separation tools use AI to pull vocals, drums and bass out of a finished mix. Quality keeps improving but often leaves “artefacts” (odd noises, slight distortion).',
      ),
      Bullets([
        'Hide artefacts with reverb/delay or use the vocal over dense sections.',
        'Combine with EQ to cut bleeding ranges.',
        'Use only for practice/personal performance if you lack the rights.',
      ]),
      H('Remix law'),
      Warn(
        'A remix using someone else’s vocal/recording is a derivative work: you need permission from the recording owner (usually the label) AND the songwriter (publisher). Unauthorised releases can be removed and lose all revenue.',
      ),
      TableBlock([
        ['Type', 'What you need'],
        ['Official remix', 'A contract with the label/artist: flat fee or revenue share'],
        ['Remix contest', 'Read the terms: usually the label keeps all rights to the remix'],
        ['Bootleg/edit for DJs', 'Only play in sets, don’t sell or stream'],
        ['Remixing your own song', 'Free — and a good way to extend a song’s life'],
      ]),
    ],
    practice: [
      PracticeTask(
        title: 'Remix in Beat Studio',
        goal: 'Practise changing genre with the same idea.',
        toolId: 'sequencer',
        steps: [
          'Open a beat you saved (the “original”).',
          'Keep the melody, change tempo and drums to another genre (e.g. house → trap).',
          'Change the chord colour (major → minor or add 7ths).',
          'Save it as “Remix”.',
        ],
        checkpoint: 'The remix keeps the recognisable melody with a completely different mood.',
      ),
      PracticeTask(
        title: 'Export proper stems',
        goal: 'Prepare stems for someone else to use.',
        steps: [
          'Open a finished project.',
          'Group channels into 5–8 buses.',
          'Export each bus as 24-bit WAV from bar 1 to the end.',
          'Drag them all into a new project — it must play back exactly like the mix (minus the limiter).',
        ],
        checkpoint: 'The combined stems match the original exactly.',
      ),
    ],
    quiz: [
      QuizQuestion(
        'Proper stems must?',
        ['Start at different times', 'Share the same start and length', 'Be 128 kbps MP3', 'Have a limiter on the master'],
        1,
        'So they line up instantly.',
      ),
      QuizQuestion(
        'An 85 BPM vocal suits which beat without stretching?',
        ['100 BPM', '128 BPM', '170 BPM', '140 BPM'],
        2,
        'Double-time: 170 = 2 × 85.',
      ),
      QuizQuestion(
        'Releasing a remix of someone else’s song requires?',
        ['Nothing', 'Permission from the recording owner and the writers', 'Just a credit', 'Changing tempo is enough'],
        1,
        'A remix is a derivative work.',
      ),
      QuizQuestion(
        'A weakness of AI source separation?',
        ['It can’t separate vocals', 'It may leave artefacts', 'It is always perfect', 'It only works on piano'],
        1,
        'Artefacts need hiding or treating.',
      ),
      QuizQuestion(
        'How to give a remix a new emotion?',
        ['Keep everything', 'Change harmonic colour and rhythm genre', 'Just raise the volume', 'Reverse the vocal'],
        1,
        'New harmony and rhythm make a new emotion.',
      ),
    ],
  ),
  // ================================================================
  Lesson(
    id: 'e9',
    title: 'Advanced vocal production',
    summary: 'Comping, natural/effect tuning, arranging harmonies, vocal chops and the vocal layers of modern pop.',
    minutes: 26,
    objectives: [
      'Comp and tune vocals naturally',
      'Arrange harmonies and vocal stacks like a commercial release',
      'Make vocal chops into a hook',
    ],
    theory: [
      H('Vocal production is not vocal mixing'),
      P(
        'Mixing vocals is audio processing (EQ, compression…). Vocal production is “directing” the voice: choosing takes, tuning, writing harmonies, stacking, creating effects — it happens BEFORE the mix.',
      ),
      H('Comping'),
      Bullets([
        'Record 3–6 takes of each section.',
        'Listen line by line and score them (emotion > technique).',
        'Assemble the best lines/words into one take; crossfade 5–20 ms at each cut.',
        'Cut in pauses or just before consonants (“t”, “k”, “p”) so the joins don’t show.',
      ], numbered: true),
      H('Pitch correction (tuning)'),
      Fig(
        RollFig([(0, 4, 64), (4, 2, 65), (6, 2, 67), (8, 6, 69), (14, 2, 67)], bpm: 80),
        'Tuning “places” sung notes on the right pitches like a piano roll. Natural tuning keeps vibrato and the slides between notes.',
      ),
      TableBlock([
        ['Type', 'Setting', 'Result'],
        ['Natural', 'Slow retune (40–80 ms), keep vibrato', 'Sounds in tune, not obvious'],
        ['Modern pop', 'Medium retune (15–30 ms), edit each note carefully', 'Clean, precise'],
        ['Effect (hard-tune)', 'Retune 0 ms, locked to the scale', 'Robotic stepping voice — trap, hyperpop'],
      ]),
      Warn('Always set the right key/scale in the tuning plugin. Wrong key → notes get pulled to wrong pitches and sound badly off.'),
      H('Writing harmonies'),
      P(
        'Harmonies usually move parallel to the melody, a third or sixth above or below, using scale notes, so the interval is major or minor depending on position.',
      ),
      Fig(
        RollFig([(0, 4, 64), (4, 4, 65), (8, 4, 67), (12, 4, 64), (0, 4, 67), (4, 4, 69), (8, 4, 71), (12, 4, 67)], bpm: 80),
        'Melody E–F–G–E (bottom) with a third above G–A–B–G. Press Play: the two voices blend.',
      ),
      Bullets([
        'Third above: sweet and bright — the most common.',
        'Sixth below (= inverted third): warm and full.',
        'Fifth: strong, “hollow”, can sound like old-style parallel parts — use sparingly.',
        'Harmonies needn’t run throughout: use them in the hook, line ends or key words.',
      ]),
      H('Vocal layers of a commercial pop song'),
      Fig(
        PanFig([
          ('Lead', 0, 0.05),
          ('Double', -0.15, 0.2),
          ('High harmony L', -0.6, 0.5),
          ('High harmony R', 0.6, 0.5),
          ('Low harmony L', -0.8, 0.6),
          ('Low harmony R', 0.8, 0.6),
          ('Adlib', 0.3, 0.8),
          ('Pad “ooh”', 0, 0.95),
        ]),
        'A pop hook may have 8–20 vocal tracks. The lead is always central and clearest; the other layers build a “wall” behind.',
      ),
      H('Vocal chop'),
      P(
        'Cut vocals into tiny pieces (a syllable, a vowel), load them into a sampler and play them like an instrument to make new melodies. Typical of future bass, tropical house and modern pop.',
      ),
      Fig(
        GridFig([GridRow('Chop', 'x..x..x...x.x...'), GridRow('Pitch', 'o..x..o...x.o...')]),
        'Vocal chops often use syncopated rhythms with a different pitch per chop to form a melody.',
      ),
      Bullets([
        'Choose clean vowels (“ah”, “oh”, “ey”) — they repitch best.',
        'Short envelopes and tiny fades at both ends to avoid clicks.',
        'Add formant shift, reverb, delay and sidechain so the chops sound like an instrument.',
      ]),
      Tip(
        'Have the lead singer record harmonies and doubles (don’t copy-paste): the small timing and pitch differences are what create natural thickness.',
      ),
    ],
    practice: [
      PracticeTask(
        title: 'Write harmonies on the piano',
        goal: 'Find a third harmony for a melody.',
        toolId: 'piano',
        steps: [
          'Play the melody C–D–E–C on the piano.',
          'Add a harmony two scale steps higher (E–F–G–E).',
          'Try a lower one: A–B–C–A (a sixth below).',
          'Choose the best and write it down.',
        ],
        checkpoint: 'You can sing/play a third harmony alongside the melody.',
      ),
      PracticeTask(
        title: 'Vocal chop hook',
        goal: 'Turn a sung line into an instrumental hook.',
        steps: [
          'Take an acapella line and cut 4–6 vowel pieces.',
          'Load them into a sampler and map them to keys.',
          'Write a one-bar hook with off-beat rhythm.',
          'Add reverb and sidechain to the kick.',
        ],
        checkpoint: 'The vocal chop hook sounds like its own instrument.',
      ),
    ],
    quiz: [
      QuizQuestion(
        'What is comping?',
        ['Compressing vocals', 'Assembling the best lines from several takes', 'Tuning pitch', 'Adds reverb'],
        1,
        'A composite take = the best takes combined.',
      ),
      QuizQuestion(
        'Robotic (hard-tune) tuning uses what retune speed?',
        ['Very slow', 'Near 0 ms', '200 ms', 'It doesn’t matter'],
        1,
        'Instant retune makes stepped pitch jumps.',
      ),
      QuizQuestion(
        'The most common, sweetest harmony?',
        ['A second', 'A third', 'A seventh', 'Augmented fourth'],
        1,
        'A third (above) is consonant and bright.',
      ),
      QuizQuestion(
        'Where should you cut when comping?',
        ['In the middle of a long vowel', 'In pauses or before consonants', 'Anywhere', 'In the middle of a breath'],
        1,
        'The join is hard to detect.',
      ),
      QuizQuestion(
        'Vocal chops usually use which pieces?',
        ['The “s” consonant', 'Clean vowels like “ah”, “oh”', 'Breaths', 'Silence'],
        1,
        'Vowels repitch well and sound instrumental.',
      ),
    ],
  ),
  // ================================================================
  Lesson(
    id: 'e10',
    title: 'Advanced rhythm: polyrhythm, odd meters & tempo',
    summary: '3/4, 6/8, 7/8, 3:2 and 3:4 polyrhythms, dotted notes, triplets, half-time and tempo changes within a song.',
    minutes: 24,
    objectives: [
      'Count and program odd meters',
      'Create polyrhythms and “off” feels with triplets and dotted notes',
      'Use half-time/double-time and tempo changes for contrast',
    ],
    theory: [
      H('Beyond 4/4'),
      P(
        'Most popular music is in 4/4, but other meters have their own colour: 3/4 (waltz) sways, 6/8 rolls like waves, 7/8 and 5/4 feel odd — typical of math rock, progressive and Balkan music.',
      ),
      TableBlock([
        ['Rhythm', 'Count', 'Feel', 'Examples'],
        ['3/4', '1-2-3', 'Waltz, swaying', 'Ballads, ballroom'],
        ['6/8', '1-2-3-4-5-6 (accent 1 and 4)', 'Rolling, “rocking”', 'Soul ballads, Afro, Irish music'],
        ['5/4', '1-2-3 + 1-2', 'Open-ended, surprising', 'Jazz, progressive'],
        ['7/8', '1-2 + 1-2 + 1-2-3', 'Slight stumble, driving', 'Math rock, Balkan'],
      ]),
      Fig(
        GridFig([GridRow('Kick', 'x.....x.....'), GridRow('Snare', '...x.....x..'), GridRow('Hat', 'xoxoxoxoxoxo')]),
        'A 6/8 bar as 12 steps: accent steps 1 and 7 (beats 1 and 4) — two groups of three.',
      ),
      Fig(
        GridFig([GridRow('Kick', 'x...x...x.....'), GridRow('Snare', '..x...x...x.x.'), GridRow('Group', 'x.o.x.o.x.o.o.')]),
        '7/8 split 2 + 2 + 3: count “1-2, 1-2, 1-2-3”. The group of 3 at the end creates the typical “stumble”.',
      ),
      H('Polyrhythm'),
      P(
        'A polyrhythm is two (or more) different divisions running over the same span. Most common: 3 against 2 (3:2) and 3 against 4 (3:4).',
      ),
      Fig(
        GridFig([GridRow('3 notes', 'x...x...x...'), GridRow('2 notes', 'x.....x.....')]),
        '3:2 polyrhythm — same span: 3 even notes above, 2 below. They meet only on the first beat.',
      ),
      Fig(
        GridFig([GridRow('3 notes', 'x...x...x...'), GridRow('4 notes', 'x..x..x..x..')]),
        '3:4 polyrhythm — the basis of Afro music, Amapiano (log drum) and many trap hi-hat passages.',
      ),
      H('Triplets and dotted notes'),
      Bullets([
        'Triplet: split a beat into 3 instead of 2/4 → a “round”, bouncy rhythm. Triplet hi-hats are the signature of trap/drill.',
        'Dotted: a note 1.5× longer. Repeating dotted 1/8 notes makes 3+3+2 groups on the 16-step grid — very common (dembow, tresillo, dotted 1/8 delay).',
      ]),
      Fig(
        GridFig([
          GridRow('Kick', 'x..x..x.x..x..x.', sound: DrumSound.kick),
          GridRow('Clap', '....x.......x...', sound: DrumSound.clap),
          GridRow('Hat', 'x.x.x.x.x.x.x.x.', sound: DrumSound.closedHat),
        ], bpm: 105),
        'Tresillo 3+3+2: kicks grouped 3–3–2 on the 16-step grid — the base of reggaeton, afrobeats, moombahton. Press Play.',
      ),
      H('Half-time & Double-time'),
      P(
        'Keep the tempo but move the snare: snare on beat 3 (half-time) → slow and heavy; snare on every beat (double-time) → feels twice as fast. Strong contrast between parts without changing BPM.',
      ),
      Fig(
        GridFig([
          GridRow('Kick', 'x.........x.....', sound: DrumSound.kick),
          GridRow('Snare', '........x.......', sound: DrumSound.snare),
          GridRow('Hat', 'x.x.x.x.x.x.x.x.', sound: DrumSound.closedHat),
        ], bpm: 140),
        'Half-time at 140 BPM: snare only on beat 3 → feels like 70 BPM. Typical of dubstep and trap.',
      ),
      H('Tempo changes within a song'),
      Bullets([
        'A tempo ramp in a build-up creates excitement — careful with tempo-synced delays/LFOs.',
        'A sudden tempo change between parts: use a gap or a fill to “hide” the join.',
        'Contrast tip: switch the bridge to half-time instead of changing BPM.',
      ]),
      Tip('With odd meters, keep one steady element (e.g. even hi-hats) so the listener isn’t lost.'),
    ],
    practice: [
      PracticeTask(
        title: 'Tresillo & dembow',
        goal: 'Program a 3+3+2 rhythm.',
        toolId: 'sequencer',
        steps: [
          'Open Beat Studio at 100–105 BPM.',
          'Kick on steps 1, 4, 7, 9, 12, 15 (3–3–2 groups, twice).',
          'Snare/clap on steps 4, 7, 12, 15 for dembow; compare.',
        ],
        checkpoint: 'You clearly hear the 3–3–2 grouping.',
      ),
      PracticeTask(
        title: 'Count a polyrhythm',
        goal: 'Feel 3:2 in your body.',
        toolId: 'tempo',
        steps: [
          'Open the Tempo tool and set 60 BPM.',
          'Left hand claps the beat (2 per cycle), right hand claps 3 evenly in the same span.',
          'Say “pass the GOLD-en BUT-ter” to hold the 3:2.',
        ],
        checkpoint: 'You can clap 3:2 for 8 cycles.',
      ),
    ],
    quiz: [
      QuizQuestion(
        '6/8 is usually accented on?',
        ['Every beat', 'Beats 1 and 4', 'Beats 2 and 6', 'Only beat 6'],
        1,
        '6/8 is two groups of three.',
      ),
      QuizQuestion(
        'What is a 3:2 polyrhythm?',
        ['3 songs at once', '3 even notes against 2 even notes in the same span', 'Tempo 3/2', '3/4 time'],
        1,
        'Two different divisions running in parallel.',
      ),
      QuizQuestion(
        'The 3+3+2 grouping on a 16-step grid is called?',
        ['Four-on-the-floor', 'Tresillo', 'Blast beat', 'Shuffle'],
        1,
        'Tresillo underlies many Latin/Afro rhythms.',
      ),
      QuizQuestion(
        'What feel does half-time create?',
        ['Twice as fast', 'Slow and heavy, half speed at the same BPM', 'Out of tune', 'Loses the bass'],
        1,
        'A sparse snare on beat 3.',
      ),
      QuizQuestion('7/8 can be split as?', ['4 + 4', '2 + 2 + 3', '3 + 3 + 3', '8 groups of 1'], 1, 'Totalling 7: 2+2+3 or 3+2+2…'),
    ],
  ),
  // ================================================================
  Lesson(
    id: 'e11',
    title: 'Room acoustics & monitoring',
    summary: 'How the room affects what you hear: room modes, reflections, speaker placement, absorption/diffusion, calibration and mixing on headphones.',
    minutes: 25,
    objectives: [
      'Place monitors and your seat correctly',
      'Understand room modes, early reflections and their treatment',
      'Combine speakers, headphones and reference systems to mix accurately',
    ],
    theory: [
      H('The room is a hidden instrument'),
      P(
        'You don’t hear the speakers — you hear the speakers PLUS the room. A small untreated room may be 10–15 dB too loud in places and nearly silent in others in the low end. Mixing there is like taking photos through tinted glass.',
      ),
      H('Speaker placement: an equilateral triangle'),
      Fig(
        RoomFig(),
        'The two speakers and your head form an equilateral triangle (60°). Tweeters at ear height, toed in towards your ears, at least 30–50 cm from the back wall.',
      ),
      Bullets([
        'Sit about 38% of the room’s length from the front wall — avoid the exact middle (where bass often cancels).',
        'Place symmetrically left–right: equal distance to both side walls.',
        'Use stands or isolation pads so speakers don’t shake the desk.',
        'Fire the speakers down the long side of the room, not across.',
      ], numbered: true),
      H('Room modes – the enemy of the low end'),
      P(
        'Low waves are metres long and bounce between parallel walls, forming “standing waves”: at that frequency some spots are very loud and others almost silent.',
      ),
      Formula(
        'f = 343 ÷ (2 × L)',
        caption: 'The first room mode; L = distance between walls (m). A 4 m room → ~43 Hz and multiples 86, 129 Hz…',
      ),
      Fig(
        EqFig([
          EqBand(EqType.bell, 43, gain: 12, q: 6, label: '+12 dB @43'),
          EqBand(EqType.bell, 86, gain: -14, q: 6, label: '−14 dB @86'),
          EqBand(EqType.bell, 129, gain: 8, q: 6, label: '+8 dB @129'),
          EqBand(EqType.bell, 170, gain: -8, q: 6),
        ], range: 18),
        'Frequency response at the seat in an untreated room: deep peaks and dips in the low end. Trust it and your bass mix will be completely wrong.',
      ),
      H('Acoustic treatment'),
      TableBlock([
        ['Material', 'What it does', 'Where'],
        ['Bass trap (10–20 cm thick)', 'Absorbs lows, tames room modes', 'Room corners (floor to ceiling)'],
        ['Absorber panels (5–10 cm)', 'Absorb mids and highs, reduce early reflections', 'Side reflection points, ceiling above the desk'],
        ['Diffuser', 'Scatters sound, keeps the room “alive”', 'Wall behind the listener'],
        ['Rug, thick curtains', 'Reduce floor and window reflections', 'Floor between desk and speakers'],
      ]),
      Tip(
        'Find side reflection points with the “mirror trick”: someone holds a mirror on the side wall while you sit in the mix position — where you see a speaker in the mirror is where the panel goes.',
      ),
      Warn(
        'Thin egg foam absorbs only highs and does nothing for the lows — covering the room with it makes the highs “dead” while bass still booms.',
      ),
      H('Software calibration'),
      P(
        'Room measurement software (measurement mic + correction plugin) reads the response at your seat and builds a compensating EQ. Useful for peaks, but it CANNOT fill deep cancellation dips — only physical treatment can.',
      ),
      H('Headphones and reference systems'),
      Bullets([
        'Headphones: no room influence — good for detail and checking lows; but the stereo image is “inside your head” and reverb is hard to judge.',
        'Room/speaker simulation plugins make headphones sound closer to speakers.',
        'Check on: main speakers, headphones, earbuds, phone speaker, car.',
        'Listen to references on your own system to “calibrate your ears”.',
      ]),
      Fig(
        LoudnessCurveFig(),
        'Mix around 75–85 dB SPL (moderate): ears are most balanced there. Too quiet tempts you to add bass; too loud tires you and loses highs.',
      ),
    ],
    practice: [
      PracticeTask(
        title: 'Rearrange your music corner',
        goal: 'Optimise speaker and seat positions.',
        steps: [
          'Measure the room length and find the 38% point from the front wall.',
          'Set desk and speakers in an equilateral triangle, tweeters at ear height.',
          'Use the mirror trick to find the 2 side reflection points.',
          'Listen to a familiar song before and after.',
        ],
        checkpoint: 'The vocal sits clearly in the centre and the lows are more even.',
      ),
      PracticeTask(
        title: 'Sweep to find room modes',
        goal: 'Hear the low peaks and dips in your room.',
        toolId: 'freq_chart',
        steps: [
          'Open the Frequency chart and play 40–200 Hz one by one at moderate volume.',
          'Note which frequencies are unusually loud or nearly gone.',
          'Move your chair 30 cm and listen again — how does it change?',
        ],
        checkpoint: 'You find at least one peak and one dip frequency in your room.',
      ),
    ],
    quiz: [
      QuizQuestion(
        'The angle between the speakers and listener when set up correctly?',
        ['30°', '60° (equilateral triangle)', '90°', '180°'],
        1,
        'An equilateral triangle gives an accurate stereo image.',
      ),
      QuizQuestion(
        'Room modes mainly cause problems in which range?',
        ['Treble above 10 kHz', 'Lows under ~300 Hz', 'Trung 1–2 kHz', 'No range'],
        1,
        'Long low waves create standing waves.',
      ),
      QuizQuestion(
        'Where should bass traps go?',
        ['Middle of the ceiling', 'Room corners', 'Behind the screen', 'Under the chair'],
        1,
        'Bass energy collects in corners.',
      ),
      QuizQuestion(
        'What can room correction software NOT do?',
        ['Reduce low peaks', 'Fill deep cancellation dips', 'Measure response', 'Create a compensating EQ'],
        1,
        'Cancellation dips can’t be fixed with EQ.',
      ),
      QuizQuestion(
        'Can thin egg foam fix booming bass?',
        ['Yes, completely', 'No, it only absorbs highs', 'Only on the ceiling', 'Only if painted black'],
        1,
        'You need thick bass traps for the low end.',
      ),
    ],
  ),
  // ================================================================
  Lesson(
    id: 'e12',
    title: 'Modern bass sound design: Reese, growl, wobble',
    summary: 'Designing bass for drum & bass, dubstep and bass music: detune, LFO wobble, FM growl, distortion chains, resampling and wide bass with a mono sub.',
    minutes: 28,
    objectives: [
      'Make a Reese bass with detune and a moving filter',
      'Make wobbles with a tempo-synced LFO and growls with FM + distortion',
      'Split sub and mid-bass so the bass is both ferocious and clean',
    ],
    theory: [
      H('The architecture of modern bass'),
      P(
        'Bass in dubstep, DnB and bass house usually has two separate parts: the sub (clean sine, mono, below ~100 Hz) carries the weight; the mid-bass (100 Hz–5 kHz) carries the character — distorted, moving, wide. Splitting them lets you go wild on the mid-bass without wrecking the low end.',
      ),
      Fig(
        SpectrumFig([('Sub (sine, mono)', 30, 100), ('Mid-bass (distorted, wide)', 100, 5000), ('Kick', 45, 120)]),
        'Split by frequency: sub and kick share the bottom thanks to sidechain; mid-bass takes the middle.',
      ),
      Fig(
        FlowFig(['Sub sine', 'Mid-bass synth', 'Distortion chain', 'EQ + HPF 100 Hz', 'Bass Bus (sub mono)']),
        'Path: the sub goes straight to the bus; mid-bass goes through the distortion chain then a low cut before joining.',
      ),
      H('Reese bass'),
      P(
        'Two (or more) slightly detuned saws (10–30 cents). The offset creates “beating” — a rolling, swirling sound. Add a slowly moving low-pass and you have the classic DnB Reese.',
      ),
      Fig(
        SinesFig([('Saw 1', 6, 0.7, 0), ('Saw 2 (detune)', 6.6, 0.7, 0)], sum: true),
        'Two nearly identical waves added: loud when in phase, quiet when out → a slowly “pulsing” level. That is the Reese movement.',
      ),
      H('Wobble – tempo-synced LFO'),
      P(
        'Attach an LFO to filter cutoff (and/or volume), synced to tempo: 1/4, 1/8, 1/8 triplet, 1/16. Changing LFO speed in rhythm is how dubstep bass “talks”.',
      ),
      Fig(
        AutoFig(
          [
            (0, 0.1),
            (0.125, 0.9),
            (0.25, 0.1),
            (0.375, 0.9),
            (0.5, 0.1),
            (0.5625, 0.9),
            (0.625, 0.1),
            (0.6875, 0.9),
            (0.75, 0.1),
            (0.78, 0.9),
            (0.81, 0.1),
            (0.84, 0.9),
            (0.875, 0.1),
            (0.9, 0.9),
            (0.93, 0.1),
            (0.96, 0.9),
            (1, 0.1),
          ],
          param: 'LFO → Cutoff',
          sections: ['1/4', '1/8', '1/16'],
        ),
        'Wobble: an LFO opens and closes the filter, speeding up from 1/4 to 1/8 to 1/16 — the bass “talks” faster.',
      ),
      H('Growl – FM + formant + distortion'),
      Bullets([
        'FM: one oscillator modulating another’s frequency → lots of “metallic” harmonics.',
        'Formant/vowel filter: voice-like “a–o–u” sounds.',
        'Automate wavetable position/FM amount in rhythm → a morphing growl.',
        'Resample several times: bounce → distort → cut → bounce again.',
      ]),
      H('Distortion chain'),
      Fig(ShaperFig(drive: 4), 'Each distortion type adds different harmonics; several light stages usually beat one very heavy one.'),
      TableBlock([
        ['Step', 'Plugin', 'Purpose'],
        ['1', 'Soft saturation (tube/tape)', 'Add warm harmonics'],
        ['2', 'EQ', 'Cut some 200–400 Hz mud before heavy distortion'],
        ['3', 'Distortion/waveshaper', 'Create “teeth”'],
        ['4', 'OTT / multiband compressor', 'Crush each band → thick, bright, “modern”'],
        ['5', 'Final EQ + HPF 100 Hz', 'Tidy, makes room for the sub'],
      ]),
      H('Stereo for bass'),
      Fig(
        PanFig([('Sub', 0, 0.1), ('Mid-bass', 0, 0.35), ('Wide mid-bass (L)', -0.6, 0.5), ('Wide mid-bass (R)', 0.6, 0.5)]),
        'Sub strictly mono in the middle; mid-bass may be wide (chorus, unison) but only from ~150 Hz up.',
      ),
      H('Sidechain & mix'),
      Fig(
        DuckFig(depth: 0.9),
        'Bass music often sidechains very deeply from the kick (both sub and mid-bass) so the kick cuts through the wall of bass.',
      ),
      Bullets([
        'Tune the sub to the key and check the lowest note isn’t below ~30 Hz.',
        'Check mono: wide mid-bass mustn’t lose energy when summed.',
        'Compare with a same-genre reference at equal loudness — bass music easily builds up too much 200–500 Hz.',
      ]),
      Warn(
        'Long sessions with heavily distorted bass tire your ears and you “get used to” harshness. Rest 5 minutes every 30–45 and keep it moderate.',
      ),
    ],
    practice: [
      PracticeTask(
        title: 'A Reese in Synth Lab',
        goal: 'Make rolling bass with detune.',
        toolId: 'synth',
        steps: [
          'Open Synth Lab, choose saw, raise unison and detune.',
          'Lower cutoff to about 400–800 Hz and play low notes (E1–A1).',
          'Move the cutoff slowly while holding a note to hear movement.',
        ],
        checkpoint: 'You hear the “pulsing” from detune.',
      ),
      PracticeTask(
        title: 'Drop bass music',
        goal: 'Combine sub + mid-bass + sidechain in an arrangement.',
        toolId: 'sequencer',
        steps: [
          'Open Beat Studio, choose a thick bass sound (Reese/Wobble if available), tempo 140 or 174.',
          'Write half-time bass with kick on beat 1 and snare on beat 3.',
          'Raise sidechain high in the FX panel.',
          'Build a Build-up (open filter + riser) → Drop.',
        ],
        checkpoint: 'The drop has a clear kick cutting through thick bass.',
      ),
    ],
    quiz: [
      QuizQuestion(
        'Why split sub and mid-bass?',
        [
          'To make the bass smaller',
          'Distort the mid-bass freely while the sub stays clean and mono',
          'Because the DAW requires it',
          'To save CPU',
        ],
        1,
        'Each part has its own job.',
      ),
      QuizQuestion(
        'A Reese bass is mainly made from?',
        ['One sine wave', 'Two slightly detuned saws', 'Noise', 'Long reverb'],
        1,
        'Detune creates rolling beating.',
      ),
      QuizQuestion(
        'A wobble is made with?',
        ['A tempo-synced LFO on cutoff', 'Turns up the volume', 'Phase inversion', 'Compressor ratio 1:1'],
        0,
        'The LFO opens/closes the filter in rhythm.',
      ),
      QuizQuestion(
        'Stereo for bass should be?',
        ['Wide sub, mono mids', 'Mono sub, mid-bass may be wide', 'Everything as wide as possible', 'Bass panned hard left'],
        1,
        'Mono sub for safety, wide mid-bass for impact.',
      ),
      QuizQuestion(
        'OTT/multiband compression in bass music does what?',
        ['Makes the bass smaller', 'Crushes each band → thick, bright', 'Creates reverb', 'Changes key'],
        1,
        'The signature “modern” bass-music sound.',
      ),
    ],
  ),
];
