import '../../models/course.dart';

/// Bài 7–12 của cấp Cơ bản.
const basicMoreLessons = <Lesson>[
  // ================================================================
  Lesson(
    id: 'b7',
    title: 'Mixer, gain & level meters',
    summary: 'Faders, gain, pan, mute/solo and reading meters so your song doesn’t distort.',
    minutes: 20,
    objectives: [
      'Tell a channel’s gain (input) from its fader (output)',
      'Read a dBFS meter and know what “too loud” is',
      'Balance a simple beat using only faders and pan',
    ],
    theory: [
      H('What is a mixer?'),
      P(
        'The mixer is where every sound in the song meets. Each instrument has a channel, like a lane; all lanes merge into one motorway called the Master.',
      ),
      P(
        'Imagine the TV volume control, but with dozens of knobs: one for drums, one for bass, one for vocals… Your job is to set them so nobody “talks over” anybody.',
      ),
      Fig(
        BusFig(['Kick', 'Snare', 'Bass', 'Piano'], bus: 'Own channel', send: 'Reverb'),
        'Each instrument has its own channel and all go to the Master. Some also send to shared effect channels such as reverb.',
      ),
      H('The controls on a channel'),
      TableBlock([
        ['Control', 'What it does', 'Analogy'],
        ['Gain / Trim', 'Signal level going INTO the channel', 'The tap at the start of the pipe'],
        ['Insert (FX)', 'Effects in line: EQ, compressor…', 'Filters fitted on the pipe'],
        ['Fader', 'Level going OUT of the channel', 'The tap at the end of the pipe'],
        ['Pan', 'Places the sound left/right', 'Where you sit on stage'],
        ['Mute (M)', 'Silences the channel', 'A hand over the mouth'],
        ['Solo (S)', 'Hear only this channel', 'A spotlight on one person'],
        ['Send', 'Sends part of the signal to an effect channel', 'A branch in the pipe'],
      ]),
      Tip(
        'Order in a channel: Gain → Insert FX → Fader → Pan → Master. So pulling the fader down does NOT make the compressor compress less — to do that, lower the gain before the plugin.',
      ),
      H('Decibels on the meter: dBFS'),
      P(
        'DAW meters use the dBFS scale. 0 is at the TOP — the absolute ceiling. Everything else is negative: −6, −12, −18… The more negative, the quieter.',
      ),
      Fig(
        MeterFig([('Kick', -8), ('Bass', -11), ('Piano', -16), ('Master', -4), ('Too loud', 2)], target: -6),
        'Green: safe. Yellow: near the ceiling. Red: above 0 dBFS → clipping (crackly, broken). While working, aim for master peaks around −6 to −3 dBFS.',
      ),
      Bullets([
        '−6 dB ≈ half the amplitude.',
        '+10 dB ≈ sounds “twice as loud”.',
        'A 1 dB change: only a trained ear notices; 3 dB: anyone does.',
      ]),
      Warn(
        'A red light on the Master = clipping. Don’t fix it by letting a limiter squash it — pull the faders down until the Master stops turning red.',
      ),
      H('Peak and RMS'),
      P(
        'Peak is the highest instant — important for avoiding clipping. RMS/LUFS is average loudness — closer to what your ear feels. A kick has a high peak but low RMS because it is very short; a pad has a low peak but sounds “full”.',
      ),
      H('Level balancing: a 5-minute routine'),
      Bullets([
        'Pull all faders to zero (or very low).',
        'Bring up the kick first, peaking around −10 dBFS on its channel.',
        'Add bass until kick and bass “hug”, neither pushing the other aside.',
        'Add snare/clap, then hi-hat — hi-hats are usually quieter than you think.',
        'Add harmony instruments (piano, pad) and melody. Vocal/lead must always be clearest.',
        'Pan supporting parts to the sides; keep kick, bass, snare and vocal in the middle.',
      ], numbered: true),
      Example(
        'The “listen quietly” trick',
        'Turn headphones/speakers down to whisper level. Only the loudest instruments remain clear — if the hi-hat still stings, it is too loud.',
      ),
    ],
    practice: [
      PracticeTask(
        title: 'Balance a beat with faders only',
        goal: 'Train your ear for level balance before using any plugin.',
        toolId: 'sequencer',
        steps: [
          'Open Beat Studio and pick a preset with drums + bass + chords.',
          'Open the Mixer and set all channels to about 50%.',
          'Follow the 5-minute routine: kick → bass → snare → hat → chords → lead.',
          'Mute (M) each channel in turn to hear what it adds.',
          'Save the beat as “Balance 1”.',
        ],
        checkpoint: 'Kick and melody are clear and no channel dominates.',
      ),
      PracticeTask(
        title: 'Reading the meter',
        goal: 'Understand how dB relates to perceived loudness.',
        toolId: 'loudness',
        steps: [
          'Open the Loudness tool.',
          'Listen at −18 dBFS, then raise to −12 and −6.',
          'Watch the meter and note: how many dB before it clearly sounds louder?',
        ],
        checkpoint: 'You can say: “+6 dB is clearly louder, +1 dB is barely noticeable”.',
      ),
    ],
    quiz: [
      QuizQuestion(
        'On a dBFS meter, which level is the ceiling?',
        ['+12 dBFS', '0 dBFS', '−18 dBFS', '−60 dBFS'],
        1,
        '0 dBFS is the ceiling; going over clips.',
      ),
      QuizQuestion(
        'To make a channel compressor compress less, what should you change?',
        ['Lower the fader', 'Reduce gain before the compressor', 'Pan left', 'Press Solo'],
        1,
        'The fader comes AFTER the plugins, so it doesn’t change the level into the compressor.',
      ),
      QuizQuestion(
        'What is the Solo button for?',
        ['Silences the channel', 'Hearing only that channel', 'Sending the channel to reverb', 'Flipping polarity'],
        1,
        'Solo lets you hear one channel; Mute is what silences.',
      ),
      QuizQuestion(
        'The Master is red (clipping). What is the right fix?',
        ['Add a very strong limiter', 'Pull the channel faders down', 'Turn up the master gain', 'Ignore it and export'],
        1,
        'Lower the channels so the Master has headroom; limiting belongs to mastering.',
      ),
      QuizQuestion(
        'Which instruments are usually panned to the centre?',
        ['Kick, bass, lead vocal', 'Hi-hat and shaker', 'Rhythm guitar', 'Background pad'],
        0,
        'Low end and main parts in the middle for balance and solidity in mono.',
      ),
    ],
  ),
  // ================================================================
  Lesson(
    id: 'b8',
    title: 'Samples, loops & sound libraries',
    summary: 'One-shots, loops, matching tempo/key, organising a library and sample copyright.',
    minutes: 20,
    objectives: [
      'Tell one-shots from loops and know when to use each',
      'Match a loop’s tempo and key to your song',
      'Organise your sample library so you find sounds in seconds',
    ],
    theory: [
      H('What is a sample?'),
      P(
        'A sample is a pre-recorded bit of audio you put in your song: a kick, a guitar phrase, rain. Nearly every modern producer uses samples — nobody re-records a kick for every song.',
      ),
      TableBlock([
        ['Type', 'What it is', 'Examples', 'Use when'],
        ['One-shot', 'A single hit', 'Kick, snare, a “hey” shout', 'Programming your own rhythm/melody'],
        ['Loop', 'A repeating rhythmic phrase', '4-bar drum loop, guitar loop', 'Sketching ideas fast, as a bed'],
        ['Stem', 'An isolated part of a song', 'Vocal acapella, drum stem', 'Remix'],
        ['Texture/FX', 'Sound without rhythm', 'Riser, rain, vinyl crackle', 'Transitions, atmosphere'],
      ]),
      H('Reading sample file names'),
      P(
        'Professional sample packs put information right in the file name. Learning to read it helps you pick the right loop without listening to all of it.',
      ),
      Formula('PK_Guitar_Loop_Chill_90_Am.wav', caption: 'Pack _ Instrument _ Type _ Description _ Tempo 90 BPM _ Key A minor'),
      H('Matching tempo (time-stretch)'),
      P(
        'A 90 BPM loop in a 100 BPM song will drift. DAWs have time-stretch (Warp in Ableton, Stretch in FL) to stretch or squeeze a loop to fit without changing pitch.',
      ),
      Bullets([
        'Changes within about ±10% of tempo usually still sound natural.',
        'Bigger changes easily sound “warped”, especially drums and vocals.',
        'Tip: choose loops close to your tempo, or set the song tempo to your favourite loop.',
      ]),
      H('Matching key'),
      P('Loops with chords or melody must be in the song’s key, or they sound “off”. Drum loops have no pitch, so no matching needed.'),
      Fig(
        KeysFig([57, 60, 64], start: 57, chord: true, labels: ['A', 'C', 'E']),
        'A loop marked “Am” revolves around A minor. A song in C major or A minor (same white keys) fits straight away.',
      ),
      Tip(
        'Transposing by semitones keeps the tempo but changes the tone: beyond ±3 semitones vocals sound like a “chipmunk” or a “monster”.',
      ),
      H('Organising your library'),
      Fig(
        FlowFig(['Samples', 'Drums', 'Kicks', 'Kick_Punchy_01.wav'], notes: ['root folder', 'main group', 'type', 'clear names']),
        'A tree of folders: main group → type → file. Rename samples you use often so you find them faster.',
      ),
      Bullets([
        'Make a “Favorites” folder with your 20–30 most used kicks/snares/hats.',
        'Star/tag files in your DAW’s browser.',
        'Delete packs you don’t use — a huge library means more time choosing than making music.',
      ]),
      H('Sample copyright'),
      Warn(
        'Samples from “royalty-free” packs may be used in released songs (read the licence). Samples cut from other artists’ songs MUST be cleared, or your song can be taken down or lose its revenue.',
      ),
      Example(
        'Quick check',
        'Before release, list every sample in the song and where it came from. Keep receipts/licences for packs you bought.',
      ),
    ],
    practice: [
      PracticeTask(
        title: 'Build a beat from one-shots',
        goal: 'Understand how programming one-shots differs from using loops.',
        toolId: 'sequencer',
        steps: [
          'Open Beat Studio and clear the drums (empty pattern).',
          'Use only kick, snare and hat (all one-shots) to build a beat.',
          'Compare with a preset: which do you like more?',
        ],
        checkpoint: 'You can build a one-bar beat from one-shots.',
      ),
      PracticeTask(
        title: 'Organise your library in 30 minutes',
        goal: 'Build an organising habit that makes music-making faster.',
        steps: [
          'Create folders: Drums (Kicks, Snares, Hats, Percs), Loops, FX, Vocals.',
          'Put your 10 favourite kicks, snares and hats into “Favorites”.',
          'Rename like this: Type_Character_Number (e.g. Kick_Punchy_01).',
        ],
        checkpoint: 'You find a kick you like in under 10 seconds.',
      ),
    ],
    quiz: [
      QuizQuestion(
        'A single snare sound is called?',
        ['Loop', 'One-shot', 'Stem', 'Bus'],
        1,
        'A one-shot is a single hit; you program the rhythm yourself.',
      ),
      QuizQuestion(
        'What does the file “Keys_Loop_120_Fm.wav” tell you?',
        ['A keys loop, 120 BPM, in F minor', 'Kick 120 Hz', 'A 120-bar drum loop', 'A vocal in F major'],
        0,
        'File names usually give instrument, type, tempo and key.',
      ),
      QuizQuestion(
        'Does a drum loop need to match the song’s key?',
        ['Yes, always', 'No, because drums usually have no clear pitch', 'Only in minor keys', 'Only above 120 BPM'],
        1,
        'Drum loops mainly need matching tempo; loops with chords/melody need matching key.',
      ),
      QuizQuestion(
        'What is time-stretch for?',
        ['Changes pitch', 'Stretching/squeezing a loop to the tempo without changing pitch', 'Turns up the volume', 'Adds reverb'],
        1,
        'Warp/stretch matches a loop’s tempo to the song.',
      ),
      QuizQuestion(
        'You want to use a line cut from a famous singer’s song. What must you do?',
        [
          'Nothing if it is under 10 seconds',
          'Get permission (clear the sample)',
          'Changing the key is enough',
          'Credit the singer in the description',
        ],
        1,
        'There is no “10-second rule”: any sample from a copyrighted recording needs permission.',
      ),
    ],
  ),
  // ================================================================
  Lesson(
    id: 'b9',
    title: 'Bass & basslines for beginners',
    summary: 'The role of bass, writing a bassline over chords, locking with the kick and choosing a bass sound.',
    minutes: 22,
    objectives: [
      'Understand bass as both rhythm and harmony',
      'Write a bassline from root notes, then vary it with fifths and octaves',
      'Arrange bass and kick so they don’t fight',
    ],
    theory: [
      H('What does the bass do?'),
      P(
        'Bass is the “bridge” between drums and chords. It gives rhythm (like drums) and tells you the chord (like piano). Take it out and the song sounds hollow, like a house with no floor.',
      ),
      Fig(
        SpectrumFig([('Sub bass', 30, 70), ('Bass (body)', 60, 300), ('Kick', 45, 120), ('Piano', 100, 4000)]),
        'Bass lives in the lowest frequencies. So does the kick — that is why they must “take turns”.',
      ),
      H('Step 1: play the root notes'),
      P(
        'The safest way: for each chord, play its root. For C – G – Am – F the bass plays C – G – A – F, an octave low. That alone already sounds right.',
      ),
      Fig(
        RollFig([(0, 16, 36), (16, 16, 43), (32, 16, 45), (48, 16, 41)], steps: 64, bpm: 100),
        'Root-note bassline, one note per bar for each chord: C – G – A – F. Press Play.',
      ),
      H('Step 2: add rhythm'),
      P('Keep the notes but split them rhythmically. Bass usually hits with the kick or between kicks.'),
      Fig(
        RollFig([(0, 3, 36), (3, 1, 36), (6, 2, 36), (8, 3, 43), (11, 1, 43), (14, 2, 43)], bpm: 100),
        'Same roots but with rhythm: long notes on strong beats, short ones “pushing” into the next.',
      ),
      Fig(
        RollFig([(0, 3, 36), (3, 1, 36), (4, 3, 43), (7, 1, 43), (8, 3, 45), (11, 1, 45), (12, 3, 41), (15, 1, 41)], bpm: 100),
        'A simple bassline for C–G–Am–F: play each chord’s root, plus a short note for rhythm.',
      ),
      H('Step 3: octaves and fifths'),
      Bullets([
        'Jump up an octave (same note, 12 semitones higher): a bouncy feel, great in disco and house.',
        'Add the fifth (7 semitones up): it fits both major and minor chords — totally safe.',
        'Passing note: a short note stepping towards the next chord.',
      ]),
      Fig(
        RollFig([(0, 2, 36), (2, 2, 48), (4, 2, 36), (6, 2, 48), (8, 2, 43), (10, 2, 55), (12, 2, 43), (14, 2, 42)], bpm: 118),
        'Disco-style “octave” bass: root – octave – root… the last F# leads into the next chord.',
      ),
      H('Kick and bass: who hits when?'),
      Fig(
        GridFig([GridRow('Kick', 'x.....x...x.....', sound: DrumSound.kick), GridRow('Bass', '..x.x...x...x.x.')]),
        'Option 1: the bass fills the gaps between kicks → both stay clear. Option 2: bass hits with the kick but uses sidechain (Advanced level).',
      ),
      H('Choosing a bass sound'),
      TableBlock([
        ['Bass type', 'Character', 'Genre'],
        ['Sub / 808', 'Almost a sine wave, very low, long', 'Trap, hip-hop, R&B'],
        ['Synth bass (saw/square)', 'Has “teeth”, audible on small speakers', 'House, synthwave, pop'],
        ['Electric bass', 'Warm, with the pluck of the string', 'Funk, indie, neo-soul'],
        ['Reese bass', 'Two detuned saws, rolling', 'Drum & bass, dubstep'],
      ]),
      Warn(
        'Small headphones/speakers can’t play sub below 60 Hz. If your bass is only sub, phone listeners hear nothing — add some harmonics (saturation or a synth layer on top).',
      ),
      Tip('Keep bass in octaves 1–2 (C1–C3). Too high and it clashes with piano/guitar and stops being the foundation.'),
    ],
    practice: [
      PracticeTask(
        title: 'Write 3 versions of a bassline',
        goal: 'Feel three levels of bass complexity.',
        toolId: 'sequencer',
        steps: [
          'Open Beat Studio and pick a chord progression (e.g. i – VI – III – VII).',
          'Version 1: the Bass lane plays only degree 0 (root) on steps 1 and 9.',
          'Version 2: add notes on steps 4, 7, 12 following the kick.',
          'Version 3: add degree 4 (fifth) and degree 7 (octave) alternately.',
          'Save all three and compare.',
        ],
        checkpoint: 'You can say which suits “chill” and which suits “dance”.',
      ),
      PracticeTask(
        title: 'Find bass notes on the keyboard',
        goal: 'Recognise the root of a chord.',
        toolId: 'piano',
        steps: [
          'Open Piano and play C, G, Am, F chords with your right hand.',
          'Find each chord’s root in the lowest octave and play it too.',
          'Try the fifth instead of the root — how does it differ?',
        ],
        checkpoint: 'You can play a root-note bassline for a 4-chord progression.',
      ),
    ],
    quiz: [
      QuizQuestion(
        'What is the safest way to write a bassline for a progression?',
        ['Play each chord’s root', 'Play the chord’s highest note', 'Play at random', 'Play the same as the vocal melody'],
        0,
        'The root defines the chord most clearly.',
      ),
      QuizQuestion(
        'Which interval is completely “safe” to add to the bass?',
        ['Minor second', 'Perfect fifth', 'Minor seventh', 'Augmented fourth'],
        1,
        'The fifth is in both major and minor chords.',
      ),
      QuizQuestion(
        'Why can a sub-only 808 “disappear” on a phone?',
        ['Small speakers can’t play very low frequencies', 'The 808 is broken', 'Phones switch bass off', 'Wrong tempo'],
        0,
        'Small speakers can’t reproduce below ~80 Hz; add harmonics.',
      ),
      QuizQuestion(
        'One way to stop kick and bass fighting?',
        ['Pan the bass left', 'Put bass notes in the gaps between kicks', 'Turn both up', 'Put long reverb on the bass'],
        1,
        'Stagger the rhythms or use sidechain.',
      ),
      QuizQuestion(
        'In which genre is the Reese bass common?',
        ['Bossa nova', 'Drum & bass', 'Ballad piano', 'Country'],
        1,
        'Reese is the signature bass of DnB.',
      ),
    ],
  ),
  // ================================================================
  Lesson(
    id: 'b10',
    title: 'Writing melody & hooks',
    summary: 'Melody shape, steps and leaps, repetition, call–response and how to write a memorable hook.',
    minutes: 25,
    objectives: [
      'Write melodies from chord and scale notes',
      'Use repetition and variation to make melodies memorable',
      'Apply call–response phrasing',
    ],
    theory: [
      H('What is a melody?'),
      P(
        'A melody is a line of notes you can hum along to. The hook is the “stickiest” part — what people still sing after the music stops.',
      ),
      H('Contour (shape)'),
      P(
        'Plot the notes and join them and you see the melody’s shape: rising, falling, arch, V-shape… Good melodies usually have one clear high point (climax).',
      ),
      Fig(
        RollFig(
          [
            (0, 2, 64),
            (2, 2, 65),
            (4, 2, 67),
            (6, 2, 69),
            (8, 4, 72),
            (12, 2, 69),
            (14, 2, 67),
            (16, 2, 65),
            (18, 2, 64),
            (20, 4, 62),
            (24, 8, 60),
          ],
          steps: 32,
          bpm: 100,
        ),
        'Arch melody: climbing step by step to the top (high C) then coming down to end on the tonic C. Press Play.',
      ),
      H('Steps and leaps'),
      Bullets([
        'Step: to the next note of the scale → smooth, easy to sing.',
        'Leap: a third or more → grabs attention, adds emotion.',
        'Golden rule: after a big leap, move back the other way in small steps.',
      ]),
      Fig(
        RollFig([(0, 4, 60), (4, 4, 69), (8, 2, 67), (10, 2, 65), (12, 4, 64)], bpm: 90),
        'Leap up a sixth (C → A) for impact, then step down to “land” softly.',
      ),
      H('Lean on chord notes'),
      P(
        'The easiest way to fit melody to chords: put chord notes on strong beats (1 and 3) and use other scale notes to connect on weak beats.',
      ),
      Fig(
        KeysFig([60, 64, 67], chord: true, labels: ['C', 'E', 'G']),
        'Over a C chord, C – E – G on strong beats always work. D, F, A, B are passing notes.',
      ),
      H('Repetition and variation'),
      P(
        'Brains love patterns. A motif (a short 2–5 note idea) repeated a few times sticks; repeated exactly forever it bores. The trick: repeat – repeat – change.',
      ),
      Formula('A  A  A′  B', caption: 'Line 1 = motif, line 2 repeats it, line 3 varies it slightly, line 4 is different to close'),
      H('Call & response'),
      P(
        'Split the melody into two phrases: the “question” ends open (not on the tonic), the “answer” ends closed on the tonic. Like a conversation.',
      ),
      Fig(
        RollFig(
          [(0, 2, 67), (2, 2, 69), (4, 2, 67), (6, 2, 64), (8, 8, 62), (16, 2, 67), (18, 2, 69), (20, 2, 67), (22, 2, 64), (24, 8, 60)],
          steps: 32,
          bpm: 100,
        ),
        'The question ends on D (open, waiting) — the answer is nearly identical but ends on C (closed). Press Play and feel it.',
      ),
      Fig(
        RollFig(
          [
            (0, 2, 67),
            (2, 2, 69),
            (4, 4, 72),
            (8, 2, 71),
            (10, 2, 69),
            (12, 4, 67),
            (16, 2, 64),
            (18, 2, 67),
            (20, 6, 69),
            (26, 2, 67),
            (28, 4, 64),
          ],
          steps: 32,
          bpm: 100,
        ),
        'A good melody mostly steps, sometimes leaps; the first phrase “asks”, the second “answers” and ends on a stable note.',
      ),
      H('Melodic rhythm'),
      P(
        'Famous hooks often have a very distinctive rhythm — sometimes you know the song from the tapping alone. Write the rhythm first (tap the table), then choose notes.',
      ),
      Bullets([
        'Starting the line off beat 1 (half a beat late) sounds modern and groovy.',
        'Leave rests: melodies need to “breathe”. Silence makes the next line stand out.',
        'A good hook usually sits within one octave, with many repeated notes.',
      ]),
      Tip('Record a “la la la” on your phone while walking or in the shower — many famous hooks started that way.'),
    ],
    practice: [
      PracticeTask(
        title: 'A 4-note hook',
        goal: 'Create a short motif and develop it as A A A′ B.',
        toolId: 'sequencer',
        steps: [
          'Open Beat Studio, pick a preset with chords, open the Melody lane.',
          'Use only 4 notes in one bar, with chord notes on steps 1 and 9.',
          'Make pattern B: copy the melody, change the last 1–2 notes (A′).',
          'Switch to Song mode, arrange A – A – B – A and listen.',
        ],
        checkpoint: 'You can hum the hook after the music stops.',
      ),
      PracticeTask(
        title: 'Call and response on the piano',
        goal: 'Feel open versus closed endings.',
        toolId: 'piano',
        steps: [
          'Play G – A – G – E – D (the question).',
          'Play G – A – G – E – C (the answer).',
          'Write another call–response pair with a different last note.',
        ],
        checkpoint: 'You can hear which line sounds “unfinished” and which “done”.',
      ),
    ],
    quiz: [
      QuizQuestion(
        'After a big leap, a melody should usually?',
        ['Leap again the same way', 'Move back the other way in small steps', 'Stop completely', 'Repeat that note 8 times'],
        1,
        'Small steps back balance the melody and keep it singable.',
      ),
      QuizQuestion(
        'Which notes go on strong beats so the melody fits the chord?',
        ['Notes outside the scale', 'Notes of the current chord', 'The highest note possible', 'Any note'],
        1,
        'Chord notes on strong beats sound consonant.',
      ),
      QuizQuestion(
        'What does A A A′ B mean?',
        ['4 different lines', 'Repeat, repeat, vary, then a new line to close', 'Only 2 lines', 'Inverting the melody'],
        1,
        'Repetition builds familiarity, variation adds surprise.',
      ),
      QuizQuestion(
        'Where does the “question” in call–response usually end?',
        ['On the tonic', 'On an unstable note that feels open', 'On the song’s lowest note', 'On a long silence'],
        1,
        'The question stays open; the answer returns to the tonic.',
      ),
      QuizQuestion(
        'Memorable hooks are usually?',
        ['Spread over 3 octaves', 'Within about an octave, with repetition', 'Without clear rhythm', '32 bars long'],
        1,
        'Compact, repetitive, with a distinctive rhythm.',
      ),
    ],
  ),
  // ================================================================
  Lesson(
    id: 'b11',
    title: 'Virtual instruments & synth basics',
    summary: 'Samplers and synths, presets, the key knobs (oscillator, filter, envelope) and choosing sounds.',
    minutes: 22,
    objectives: [
      'Tell samplers (play recordings) from synths (make sound from waves)',
      'Know a synth’s 3 main blocks: oscillator, filter, envelope',
      'Quickly tweak a preset to fit the song',
    ],
    theory: [
      H('Virtual instruments (VST/AU)'),
      P(
        'A virtual instrument is a plugin that takes MIDI notes and makes sound. Two main “families”: samplers (play back recordings of real instruments — piano, violin, drums) and synths (generate sound from electronic waveforms).',
      ),
      TableBlock([
        ['', 'Sampler / ROMpler', 'Synthesizer'],
        ['Sound', 'Recordings of real instruments', 'Made from waveforms'],
        ['Strong at', 'Piano, strings, brass, acoustic drums', 'Electronic bass, leads, pads, effects'],
        ['Editing', 'Limited (volume, attack…)', 'Almost unlimited'],
        ['Examples', 'Kontakt, Sampler, Labs', 'Serum, Vital, Sylenth, your DAW’s built-in synths'],
      ]),
      H('How does a synth work?'),
      Fig(
        FlowFig(
          ['Oscillator', 'Filter', 'Amp + Envelope', 'Effects'],
          notes: ['creates a wave', 'shapes frequencies', 'loud/quiet over time', 'reverb, chorus…'],
        ),
        'The signal path in a simple synth. Learn the first 3 blocks and you can tweak 80% of presets.',
      ),
      H('1. Oscillator – pick a waveform'),
      Fig(WaveFig(), 'Tap to hear: sine is round and warm; triangle soft; saw bright and thick; square hollow, “8-bit game”.'),
      Bullets([
        'Sine → sub bass, simple flute-like tones.',
        'Saw → lead, pad, supersaw EDM, brass.',
        'Square → “chiptune” bass, soft leads when filtered.',
        'Several slightly detuned oscillators (detune/unison) → thick, wide sound.',
      ]),
      H('2. Filter – trimming the brightness'),
      P(
        'The most important knob is the low-pass filter’s Cutoff: turn it down for dark, soft, distant; up for bright, sharp, close. Resonance boosts around the cutoff point.',
      ),
      Fig(
        EqFig([EqBand(EqType.lowPass, 900, q: 1.5, label: 'Cutoff 900 Hz')]),
        'Low-pass: keeps the lows, trims the highs. Sweeping cutoff from low to high is the “filter sweep” of dance music.',
      ),
      H('3. Envelope – how the sound changes over time'),
      P('The ADSR envelope decides how fast a sound starts, how long it holds and how it fades.'),
      Fig(
        AdsrFig(attack: 0.005, decay: 0.3, sustain: 0.2, release: 0.15),
        'A “pluck”: starts instantly then dies away quickly. Press Play.',
      ),
      Fig(
        AdsrFig(attack: 0.6, decay: 0.4, sustain: 0.85, release: 1.0),
        'A “pad”: swells slowly and fades slowly after you release the key.',
      ),
      H('Tweak a preset in 1 minute'),
      Bullets([
        'Too harsh/fights the vocal → lower Cutoff.',
        'Too “muddy” in the mix → raise Cutoff or EQ out some lows.',
        'Want it short and rhythmic → lower Decay/Release.',
        'Want it soft → raise Attack.',
        'Too wide and messy → lower Unison/Detune or stereo width.',
      ], numbered: true),
      Tip('A preset is a starting point, not the finish. Pro producers almost always tweak presets to fit the song.'),
      Warn('Don’t spend 2 hours scrolling 3,000 presets. Set a limit: listen to 20 at most, take the closest and tweak it.'),
    ],
    practice: [
      PracticeTask(
        title: 'Explore Synth Lab',
        goal: 'Hear what oscillator, filter and envelope each do.',
        toolId: 'synth',
        steps: [
          'Open Synth Lab, choose a saw wave and play some notes.',
          'Sweep Cutoff from low to high while holding a note.',
          'Raise Attack — how does the sound change?',
          'Try to make a pluck and a pad.',
        ],
        checkpoint: 'You can make a pluck (short) and a pad (long, soft).',
      ),
      PracticeTask(
        title: 'Change sounds in Beat Studio',
        goal: 'The same melody on another instrument feels different.',
        toolId: 'sequencer',
        steps: [
          'Open a beat that has a melody.',
          'Change the Lead, Chord and Bass sounds one by one.',
          'Note which combination feels “sad” and which feels “lively”.',
        ],
        checkpoint: 'You can choose sounds that match the beat’s mood.',
      ),
    ],
    quiz: [
      QuizQuestion(
        'For the most realistic piano, use?',
        ['A square-wave synth', 'A sampler with piano recordings', 'Only an EQ', 'LFO'],
        1,
        'A sampler plays back recordings of the real instrument.',
      ),
      QuizQuestion(
        'Which knob makes a synth darker/brighter?',
        ['Attack', 'The filter cutoff', 'Pan', 'Release'],
        1,
        'Cutoff decides how much of the highs remain.',
      ),
      QuizQuestion(
        'A soft swelling pad needs what?',
        ['Slow attack, long release', 'Attack 0, sustain 0', 'Maximum cutoff', 'No envelope'],
        0,
        'Slow attack gives the “swell”, long release a soft tail.',
      ),
      QuizQuestion(
        'Which waveform is usually used for sub bass?',
        ['Saw', 'Sine', 'Noise', 'Square with 7-voice unison'],
        1,
        'A sine has only the fundamental → a clean sub.',
      ),
      QuizQuestion(
        'A lead synth is harsh and covers the vocal. What do you try first?',
        ['Raise resonance', 'Lower cutoff or EQ out some highs', 'Add unison', 'Turns up the volume'],
        1,
        'Taking highs away lets the lead sit behind the vocal.',
      ),
    ],
  ),
  // ================================================================
  Lesson(
    id: 'b12',
    title: 'Groove: Quantize, Swing & Humanize',
    summary: 'Why “perfectly on time” sounds stiff, and how to use quantize, swing and velocity for groove.',
    minutes: 20,
    objectives: [
      'Understand quantize and when (not) to use 100%',
      'Use swing for a “head-nod” feel',
      'Use velocity and slight timing shifts to bring drums to life',
    ],
    theory: [
      H('What is groove?'),
      P(
        'Groove is the feeling that makes you nod and move. It comes not from playing “correctly” but from small DELIBERATE deviations: notes slightly early or late, hard and soft.',
      ),
      H('Quantize – snapping to the grid'),
      P(
        'Playing a MIDI keyboard, notes never land exactly on the lines. Quantize pulls them to the nearest one. At 100% it is tidy but can feel “mechanical”.',
      ),
      Bullets([
        '100% quantize: electronic, trap, EDM — precision is part of the style.',
        '50–80% (strength): keeps some human feel, good for pop, R&B, lo-fi.',
        'No quantize: jazz, acoustic music, free expressive playing.',
      ]),
      H('Swing – the head-nod'),
      P('Swing delays the even notes (the 2nd, 4th, 6th… of each pair) a little. The rhythm “sways” instead of marching.'),
      Fig(
        GridFig([
          GridRow('Kick', 'x.....x...x.....', sound: DrumSound.kick),
          GridRow('Snare', '....x.......x...', sound: DrumSound.snare),
          GridRow('Hi-hat', 'xoxoxoxoxoxoxoxo', sound: DrumSound.closedHat),
        ], bpm: 92),
        'No swing: machine-straight hi-hats. Press Play and compare with the figure below.',
      ),
      Fig(
        GridFig(
          [
            GridRow('Kick', 'x.....x...x.....', sound: DrumSound.kick),
            GridRow('Snare', '....x.......x...', sound: DrumSound.snare),
            GridRow('Hi-hat', 'xoxoxoxoxoxoxoxo', sound: DrumSound.closedHat),
          ],
          bpm: 92,
          swing: 0.35,
        ),
        'Same pattern, 35% swing: the softer hi-hats come later → a boom-bap, lo-fi feel.',
      ),
      TableBlock([
        ['Swing', 'Feel', 'Genre'],
        ['0%', 'Straight, mechanical', 'Techno, trap, EDM'],
        ['10–25%', 'Slight bounce', 'House, pop, R&B'],
        ['30–50%', 'Clear sway', 'Hip-hop boom-bap, lo-fi, UK garage'],
        ['60%+', 'Near triplet (shuffle)', 'Blues, shuffle, swing jazz'],
      ]),
      H('Velocity – hard and soft'),
      P(
        'Velocity is how hard a key is hit (0–127). Real drummers never hit every note equally: strong beats louder, ghost notes very soft.',
      ),
      Fig(
        GridFig([
          GridRow('Hi-hat', 'xoooxoooxoooxooo', sound: DrumSound.closedHat),
          GridRow('Snare', '....x..o.o..x...', sound: DrumSound.snare),
          GridRow('Kick', 'x.......x.x.....', sound: DrumSound.kick),
        ], bpm: 96),
        'Dark cell = high velocity, light = low. Accented hi-hats at the start of each beat and snare ghost notes make it “breathe”.',
      ),
      H('Humanize – timing shifts'),
      Bullets([
        'Nudge the snare 5–15 ms late: a “lazy”, relaxed, laid-back feel — typical of neo-soul and lo-fi.',
        'Nudge the hi-hat a few ms early: an urgent, forward-pushing feel.',
        'Randomise velocity by ±10%: less “copy–paste”.',
      ]),
      Warn(
        'Don’t humanize kick and bass too much — the foundation must be solid. Timing shifts are mainly for hi-hat, percussion and snare.',
      ),
      Example(
        'Quick experiment',
        'Take a straight 16th hi-hat loop and drop every other note to 60% velocity. That one change turns a machine into a player.',
      ),
    ],
    practice: [
      PracticeTask(
        title: 'Swing experiment',
        goal: 'Hear the difference between swing amounts.',
        toolId: 'sequencer',
        steps: [
          'Open Beat Studio and pick the Boom-bap or Lo-fi preset.',
          'Set Swing 0% and listen for 2 loops.',
          'Raise to 20%, 40%, 60% — 2 loops each.',
          'Choose the level that grooves best and save the beat.',
        ],
        checkpoint: 'You can choose a swing amount and explain why.',
      ),
      PracticeTask(
        title: 'Hi-hats with feel',
        goal: 'Use velocity to give hi-hats groove.',
        toolId: 'sequencer',
        steps: [
          'Turn on all 16 hi-hat steps.',
          'Make steps 1, 5, 9, 13 hard; the rest soft.',
          'Add 2 snare ghost notes on steps 8 and 10.',
          'Compare with a version where everything is equally loud.',
        ],
        checkpoint: 'The version with velocity sounds natural, less “machine”.',
      ),
    ],
    quiz: [
      QuizQuestion(
        'What does swing do to a rhythm?',
        ['Raises the tempo', 'Pushes even notes slightly late', 'Turns off the hi-hat', 'Changes key'],
        1,
        'Swing shifts the even-position notes slightly.',
      ),
      QuizQuestion(
        'Which genre uses a lot of swing?',
        ['Techno', 'Hip-hop boom-bap / lo-fi', 'Modern trap', 'Hardstyle'],
        1,
        'Boom-bap and lo-fi are known for their bounce.',
      ),
      QuizQuestion(
        'What is velocity?',
        ['Song tempo', 'How hard a note is hit', 'Note length', 'Pitch'],
        1,
        'Velocity = playing force; it affects loudness and tone.',
      ),
      QuizQuestion(
        'Nudging the snare a few ms late creates what feel?',
        ['Urgency', 'Relaxed, “laid-back”', 'Out of tune', 'No change'],
        1,
        'A late snare feels lazy and relaxed.',
      ),
      QuizQuestion(
        'Which parts should stay solid with little humanizing?',
        ['Hi-hat', 'Shaker', 'Kick and bass', 'Extra percussion'],
        2,
        'Kick and bass are the rhythmic foundation and must be steady.',
      ),
    ],
  ),
];
