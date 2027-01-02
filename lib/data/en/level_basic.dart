import 'package:material_ui/material_ui.dart';

import '../../models/course.dart';
import 'lessons_projects.dart';
import 'lessons_basic_more.dart';

const basicLevel = Level(
  id: 'basic',
  title: 'Basics',
  subtitle: 'From zero to your first beat',
  description: 'Step by step: sound and software, drum rhythm, notes and chords, then putting it all into a complete song.',
  icon: Icons.school_rounded,
  color: Color(0xFF26C6DA),
  lessons: [
    // ================================================================
    Lesson(
      id: 'b1',
      title: 'Introduction to Music Production',
      summary: 'What a producer does, the stages of a song, and what gear you need.',
      minutes: 15,
      objectives: ['Explain what a producer does', 'Name the 5 stages of making a song', 'Know what to buy and what you don’t need yet'],
      theory: [
        H('What does a producer do?'),
        P(
          'Making a song is like making a film. Singers and players are the actors. The producer is the director: they decide how the song sounds, from the first drum hit to the final version.',
        ),
        P('Today, in pop, hip-hop or electronic music, one person with a computer and headphones can do almost every stage.'),
        H('The 5 stages of making a song'),
        P('Remember them in this order. The whole course follows the same order.'),
        TableBlock([
          ['Stage', 'What you do', 'Like cooking'],
          ['1. Idea', 'Find a rhythm, a few chords or a sung line', 'Deciding what to cook'],
          ['2. Writing', 'Write drums, chords, bass, melody; choose sounds (sound design)', 'Preparing the ingredients'],
          ['3. Arrangement', 'Order it into intro, main parts, chorus and ending', 'Planning the courses'],
          ['4. Mixing', 'Make every sound clear and balanced', 'Seasoning to taste'],
          ['5. Mastering', 'Make the whole song loud enough and good on any speaker', 'Plating the dish'],
        ]),
        Fig(
          FlowFig(['Idea', 'Writing', 'Arranging', 'Sound design', 'Recording', 'Mixing', 'Mastering']),
          'Seven steps from idea to release. In practice you will go back to earlier steps many times — that is normal.',
        ),
        Tip('Don’t do all 5 stages at once. While you are still writing, don’t worry about perfect sound.'),
        H('What do you need to buy?'),
        TableBlock([
          ['Item', 'What for', 'Needed now?'],
          ['Computer (8 GB RAM or more)', 'Runs the music software', 'Yes'],
          ['DAW', 'Music software (FL Studio, Ableton, Logic, Reaper…)', 'Yes'],
          ['Good headphones', 'Hear every sound clearly', 'Nice to have'],
          ['MIDI keyboard', 'Play notes faster than with a mouse', 'Can wait'],
          ['Studio monitors, microphone, audio interface', 'Honest listening, recording voice and instruments', 'When you truly need them'],
        ]),
        Warn(
          'Don’t buy expensive gear before you can use the software. A laptop and good headphones are enough for your first song. This app already has Beat Studio to practise in.',
        ),
        H('Who does what?'),
        Bullets([
          'Beatmaker: makes the backing music (the beat).',
          'Songwriter / topliner: writes the lyrics and vocal melody.',
          'Recording engineer: records vocals and instruments.',
          'Mixing / mastering engineer: shapes the sound in the last two stages.',
        ]),
        H('Protect your ears'),
        Warn(
          'Damaged hearing cannot be repaired. Listen at a moderate level, rest 10 minutes every hour, and wear earplugs in very loud places.',
        ),
        P('One person can play several roles. As a beginner you play all of them, and that is perfectly fine.'),
      ],
      practice: [
        PracticeTask(
          title: 'Analyse a song you love',
          goal: 'Train yourself to listen “like a producer” instead of like an ordinary listener.',
          steps: [
            'Pick a favourite song and listen on headphones.',
            'First listen: focus only on the drums — where are the kick, snare and hi-hat?',
            'Second listen: only the bass. Does it follow the kick or go its own way?',
            'Third listen: list every instrument you can hear.',
            'Fourth listen: note the time (min:sec) where intro, verse and chorus start.',
          ],
          checkpoint: 'You have an instrument list and a structure map of the song.',
        ),
        PracticeTask(
          title: 'Set up your music corner',
          goal: 'Prepare a tidy space that is ready for creating.',
          steps: [
            'Install a DAW (a trial version, or the free Reaper/Cakewalk).',
            'Connect headphones and check that the DAW makes sound.',
            'Create separate “Projects” and “Samples” folders with clear names.',
            'Turn off unneeded notifications while making music.',
          ],
          checkpoint: 'The DAW opens and you hear it through your headphones.',
        ),
      ],
      quiz: [
        QuizQuestion(
          'Which step is usually the LAST one before release?',
          ['Mixing', 'Mastering', 'Arrangement', 'Sound design'],
          1,
          'Mastering is the final polishing step after the mix is done.',
        ),
        QuizQuestion(
          'Which gear is essential to start making music?',
          ['Expensive studio monitors', 'Micro condenser', 'A computer + a DAW', 'An analog mixing desk'],
          2,
          'A computer with a DAW (and headphones) is enough to start.',
        ),
        QuizQuestion(
          'What is arrangement?',
          ['Setting the final volume', 'Deciding which part and instrument appears when', 'Recording vocals', 'Exporting an MP3'],
          1,
          'Arrangement = organising structure and instrument layers over time.',
        ),
        QuizQuestion(
          'What is the main aim of mixing?',
          ['Writing lyrics', 'Balancing and clarifying the parts so they blend', 'Creating melodies', 'Registering copyright'],
          1,
          'Mixing is balancing level, frequency, dynamics and space.',
        ),
      ],
    ),
    // ================================================================
    Lesson(
      id: 'b2',
      title: 'Sound: pitch, loudness, tone colour',
      summary: 'Three things your ear hears in every sound: frequency, amplitude and harmonics.',
      minutes: 20,
      objectives: [
        'Know that frequency sets the pitch',
        'Understand dB, dBFS and why you must not exceed 0',
        'Explain why a piano and a violin sound different',
      ],
      theory: [
        H('Sound is vibration'),
        P(
          'Pluck a string and it swings back and forth. It pushes the air in waves, like ripples from a stone in water. When the wave reaches your ear, you hear a sound.',
        ),
        P(
          'Computers draw this wave as a wiggly line called a waveform: left to right is time, up and down is strength. Every sound has three things you can tell apart: how high, how loud, and what “colour”.',
        ),
        H('1. High or low: frequency'),
        P(
          'Frequency is the number of vibrations per second, measured in Hertz (Hz). Faster vibration, higher sound. Humans hear about 20 Hz to 20,000 Hz (20 kHz).',
        ),
        Fig(
          SinesFig([('110 Hz', 2, 0.85, 0), ('220 Hz', 4, 0.85, 0), ('880 Hz', 16, 0.85, 0)]),
          'Over the same time span: the tighter the wave (more cycles per second), the higher the note. 220 Hz is twice 110 Hz = exactly one octave higher.',
        ),
        Formula('Double the frequency = one octave higher', caption: '220 Hz → 440 Hz → 880 Hz: all are the note A'),
        P('In music we split the frequency range into a few regions. No need to memorise them, just know where to look them up:'),
        TableBlock([
          ['Region', 'Range', 'How it sounds'],
          ['Sub bass', '20–60 Hz', 'Felt in the chest more than heard'],
          ['Bass', '60–250 Hz', 'Weight of the kick and bass'],
          ['Low-mids', '250–500 Hz', 'Warm; too much sounds muddy'],
          ['Trung', '500 Hz–2 kHz', 'Body of vocals and instruments'],
          ['High-mids', '2–6 kHz', 'Clear; too much sounds harsh'],
          ['Highs', '6–20 kHz', 'Bright, airy, the hissing “s”'],
        ]),
        H('2. Loud or quiet: amplitude and dB'),
        P(
          'Amplitude is the strength of the vibration. Pluck harder and the wave is taller and the sound louder. The pitch stays the same.',
        ),
        Fig(
          SinesFig([('Loud', 3, 0.95, 0), ('Quiet', 3, 0.3, 0)]),
          'Same frequency (same pitch), different amplitude: the “taller” wave sounds louder.',
        ),
        P(
          'Loudness is measured in decibels (dB). Remember two marks: +6 dB doubles the height of the wave; about +10 dB is what the ear calls “twice as loud”.',
        ),
        P(
          'In music software the unit is dBFS. Think of 0 dBFS as the ceiling: nothing may go above it. That is why normal levels are negative numbers, such as −6 or −18.',
        ),
        Fig(ClipFig(), 'Above 0 dBFS the wave tops are chopped flat → crackling, broken sound. Always leave headroom on the meter.'),
        Warn('Going above 0 dBFS chops off the wave tops. This is called clipping and sounds crackly. Once exported, it cannot be fixed.'),
        P('Two different sounds of equal loudness played together are only about 3 dB louder, not twice as loud.'),
        H('3. Tone colour: harmonics'),
        P(
          'The same A sounds different on a piano and a violin. Besides the main frequency, each instrument also produces higher ones (2, 3, 4… times). These are harmonics. Their recipe gives each instrument its “colour”, called timbre.',
        ),
        Fig(WaveFig(), 'The same A (220 Hz) with four waveforms gives four tone colours — tap each box to hear it.'),
        P(
          'You will meet these four basic waveforms again with synths: sine is soft and smooth, saw bright and buzzy, square hollow, triangle gentle.',
        ),
        Fig(
          HarmonicsFig([1, 0.5, 0.33, 0.25, 0.2, 0.17, 0.14, 0.12], title: 'Harmonics of a saw wave'),
          'A saw wave holds every multiple of the fundamental (2f, 3f, 4f…), getting weaker → a bright, “buzzy” tone. A sine wave has only the first bar.',
        ),
      ],
      practice: [
        PracticeTask(
          title: 'Hear frequencies and octaves',
          goal: 'Feel the link between Hz and pitch.',
          toolId: 'piano',
          steps: [
            'Open the Piano & frequencies tool.',
            'Tap A4 (440 Hz), then A5 (880 Hz), then A3 (220 Hz). Notice: same note name, different height.',
            'Compare the frequencies of C4 and C5 — the ratio is exactly 2.',
            'Switch the wave to Saw then Sine: same note, different colour because of harmonics.',
          ],
          checkpoint: 'You can explain why A5 = 2 × A4.',
        ),
        PracticeTask(
          title: 'Instrument frequency chart',
          goal: 'Know which range each instrument occupies.',
          toolId: 'freq_chart',
          steps: [
            'Open the Frequency chart.',
            'Find the instruments with the lowest and highest ranges.',
            'Note the instruments likely to “fight” over 100–300 Hz.',
          ],
        ),
        PracticeTask(
          title: 'Decibel maths',
          goal: 'Get used to the logarithmic scale.',
          toolId: 'loudness',
          steps: [
            'Open the dB & Loudness calculator.',
            'Enter +6 dB and check the amplitude factor (≈ 2.0).',
            'Enter -20 dB: what percentage of the amplitude is left?',
            'Add two uncorrelated -6 dBFS signals: the result ≈ -3 dBFS.',
          ],
        ),
      ],
      quiz: [
        QuizQuestion(
          'A4 = 440 Hz. What is the frequency of A3?',
          ['880 Hz', '220 Hz', '330 Hz', '110 Hz'],
          1,
          'One octave down = half the frequency.',
        ),
        QuizQuestion(
          'What does 0 dBFS mean?',
          ['Silence', 'The maximum level before clipping', 'The standard average level', 'Radio volume'],
          1,
          'In digital audio, 0 dBFS is an absolute ceiling.',
        ),
        QuizQuestion(
          'Too much 250–500 Hz usually feels how?',
          ['Piercing', 'Muddy', 'Lacking bass', 'Airy'],
          1,
          'Low-mid build-up sounds muddy.',
        ),
        QuizQuestion(
          'A 6 dB boost equals?',
          ['Double the amplitude', 'Ten times the amplitude', 'Half the level', 'No change'],
          0,
          '20·log10(2) ≈ 6.02 dB.',
        ),
      ],
    ),
    Lesson(
      id: 'b13',
      title: 'Audio inside the computer',
      summary: 'Sample rate, bit depth, mono/stereo, phase and latency.',
      minutes: 15,
      objectives: [
        'Choose the right sample rate and bit depth for a project',
        'Tell mono, stereo and pan apart',
        'Spot phase problems and fix latency with the buffer',
      ],
      theory: [
        H('How does a computer record sound?'),
        P(
          'A computer cannot store a smooth curve. It takes “snapshots” of the sound wave many times a second, like a film camera joining frames into motion.',
        ),
        Fig(
          SampleFig(),
          'The computer “snapshots” the wave tens of thousands of times a second (sample rate) and rounds each snapshot to a step (bit depth). More snapshots and more steps → closer to the original.',
        ),
        TableBlock([
          ['Setting', 'In simple terms', 'Choose'],
          ['Sample rate', 'Snapshots per second', '48 kHz (48,000)'],
          ['Bit depth', 'How detailed each snapshot is', '24-bit'],
          ['WAV', 'Keeps full quality', 'Use while producing'],
          ['MP3', 'Smaller compressed file, loses a little detail', 'Use for sharing previews'],
        ]),
        Tip('As a beginner, set the project to 48 kHz / 24-bit and forget about it.'),
        H('Mono and stereo'),
        P(
          'Mono is one audio path: both ears hear the same. Stereo is two, left and right, so sounds seem placed in front of you. Moving a sound left or right is called panning.',
        ),
        Fig(
          PanFig([('Vocal', 0, 0.1), ('Kick', 0.0, 0.35), ('Guitar', -0.75, 0.4), ('Keys', 0.7, 0.45), ('Pad', 0.0, 0.9)]),
          'Pan places instruments left/right; level and reverb create near/far. Kick, bass and vocal usually sit in the middle.',
        ),
        H('Phase: two sounds cancelling each other'),
        P(
          'Two people push a swing: push together and it flies high; one pushes while the other pulls and it stays still. Sound waves do the same. Two identical waves moving opposite ways erase each other.',
        ),
        Fig(
          SinesFig([('Wave A', 2, 0.8, 0), ('Wave B (inverted)', 2, 0.8, 0.5)], sum: true),
          'Two identical waves half a cycle apart: where one is positive the other is negative → they add to 0 and the sound vanishes. That is why phase problems make sounds “thin”.',
        ),
        P(
          'You will meet this when layering two kicks, or recording one instrument with two mics. If the sum sounds thinner, suspect phase.',
        ),
        H('Latency and buffer'),
        P(
          'The computer processes audio in batches; the batch size is the buffer. Small batches: keys respond instantly but the computer works hard. Large batches: easy on the computer but the sound is late.',
        ),
        Fig(
          FlowFig(
            ['Press a key', 'Input buffer', 'DAW processing', 'Output buffer', 'Headphones'],
            notes: ['', 'waits for enough samples', 'plugin, synth', 'waits for enough samples', ''],
          ),
          'Each buffer is a “waiting bucket”. Small bucket → little delay but a busy CPU; large bucket → easy on the machine but keys sound late.',
        ),
        Tip('Recording or playing keys: buffer 64–128. Mixing with many effects: 512–1024.'),
      ],
      practice: [
        PracticeTask(
          title: 'A standard project setup',
          goal: 'Set up the DAW correctly from the start.',
          steps: [
            'In the DAW’s Audio Settings, choose a 48 kHz sample rate.',
            'Set the buffer size to 256 for beatmaking; lower it to 64–128 for recording.',
            'Check the recording bit depth: 24-bit.',
          ],
        ),
        PracticeTask(
          title: 'Create a phase problem yourself',
          goal: 'Hear two sounds cancel with your own ears.',
          steps: [
            'In the DAW, duplicate a track (kick or vocal).',
            'Flip the polarity (Ø) of the copy: the sound almost disappears.',
            'Flip it back, then nudge the copy a few milliseconds late: the sound turns thin and odd.',
          ],
        ),
      ],
      quiz: [
        QuizQuestion(
          'What is the highest frequency a 48 kHz sample rate can reproduce?',
          ['48 kHz', '96 kHz', '24 kHz', '20 Hz'],
          2,
          'Nyquist theorem: highest frequency = sample rate / 2.',
        ),
        QuizQuestion(
          'When should you use a small buffer?',
          ['When mixing with many plugins', 'When recording or playing MIDI live', 'When exporting', 'Never'],
          1,
          'Small buffer = low latency, needed when performing or recording.',
        ),
        QuizQuestion(
          'How is mono different from stereo?',
          ['Mono is louder', 'Mono has one audio path, both ears hear the same', 'Mono is a compressed file', 'Mono has only low sounds'],
          1,
          'Only stereo has different left and right.',
        ),
        QuizQuestion(
          'Two identical waves with opposite phase, added together, give what?',
          ['Twice as loud', 'They cancel out', 'One octave higher', 'No change'],
          1,
          'Where one is positive the other is negative; they add to 0.',
        ),
      ],
    ),
    // ================================================================
    Lesson(
      id: 'b3',
      title: 'Getting to know the DAW',
      summary: 'Music software: the main areas, MIDI and audio, quantize, saving and exporting.',
      minutes: 25,
      objectives: ['Know the 5 main areas of a DAW', 'Tell MIDI from audio', 'Save and export correctly'],
      theory: [
        H('What is a DAW?'),
        P(
          'A DAW (Digital Audio Workstation) is music production software. Think of it as a whole studio inside your computer: play instruments, record vocals, arrange, shape sound and export.',
        ),
        TableBlock([
          ['DAW', 'Strong at', 'Good for'],
          ['FL Studio', 'Fast beatmaking, easy note drawing', 'Hip-hop, trap, EDM'],
          ['Ableton Live', 'Quick idea sketching, live playing', 'Electronic music'],
          ['Logic Pro (Mac only)', 'Many built-in instruments and loops', 'Pop, vocals and instruments'],
          ['Reaper', 'Light and cheap', 'Recording on a small budget'],
        ]),
        Tip('There is no best DAW. Pick one and use it for at least 6 months. What you learn in this app works in any DAW.'),
        H('The 5 areas you will see'),
        Bullets([
          'Browser: the cupboard where you pick sounds and instruments.',
          'Playlist / Arrangement: the film strip of the song, running left to right.',
          'Piano roll: a grid for drawing notes. Higher up is higher pitch, further right is later.',
          'Mixer: one volume fader per instrument.',
          'Transport: play, stop, record and song tempo (BPM).',
        ], numbered: true),
        H('MIDI and audio'),
        P(
          'This is where beginners get confused most. MIDI is like sheet music: it only says “which note, when, how hard” and makes no sound itself. Audio is like a tape recording: actual recorded sound.',
        ),
        TableBlock([
          ['', 'MIDI', 'Audio'],
          ['What it holds', 'Note instructions', 'Recorded sound'],
          ['To hear it', 'An instrument must play it', 'Just press play'],
          ['Fixing a wrong note', 'Just drag the note', 'Much harder'],
          ['Changing instrument', 'Yes', 'No'],
        ]),
        Fig(
          RollFig([(0, 2, 60), (2, 2, 64), (4, 2, 67), (6, 2, 72), (8, 4, 71), (12, 4, 67)], bpm: 96),
          'MIDI is only the “score”: which note, when, how long, how hard. The same data can be played by a piano, synth or violin.',
        ),
        P('Each MIDI note has a pitch (number 60 is middle C, C4), a velocity (0 to 127), a start time and a length.'),
        H('Instruments and effects'),
        P(
          'Software that plugs into the DAW is called a plugin. There are two kinds. A virtual instrument makes sound. An effect changes existing sound, such as tone (EQ), evening out loudness (compressor) or adding echo (reverb). The Advanced level covers each in detail.',
        ),
        Fig(
          FlowFig(
            ['MIDI note', 'Instrument', 'EQ', 'Compressor', 'Reverb', 'Master'],
            notes: ['', 'makes the sound', 'effect', 'effect', 'effect', ''],
          ),
          'An instrument channel: the Instrument turns MIDI into sound, then each Effect changes that sound in turn.',
        ),
        H('Quantize: snapping notes to the beat'),
        P('Notes played by hand are a little early or late. Quantize pulls them onto the grid lines, like a ruler straightening a sketch.'),
        H('Saving and exporting'),
        Bullets([
          'Press Ctrl/Cmd + S often and turn on auto-save.',
          'Name versions: SongName_v01, SongName_v02.',
          'Name and colour every track; don’t leave “Track 1, Track 2”.',
          'Export 24-bit WAV for release; 320 kbps MP3 for sharing previews.',
          'Stems are separate exports per group (drums, bass, vocals) so others can keep mixing.',
        ]),
      ],
      practice: [
        PracticeTask(
          title: 'Draw your first notes in the piano roll',
          goal: 'Get used to pitch and note length.',
          steps: [
            'Create an instrument track (any piano or synth).',
            'Open the piano roll and set grid = 1/4.',
            'Draw 4 notes C4 – E4 – G4 – C5, each one beat long.',
            'Loop one bar and listen. Change the velocity of the 2nd note to 60 and compare.',
          ],
          checkpoint: 'You hear a broken C major chord.',
        ),
        PracticeTask(
          title: 'Understand MIDI: one note, many sounds',
          goal: 'See clearly that MIDI is just “instructions”.',
          steps: [
            'Copy the MIDI you drew to 3 different instruments: piano, synth bass, pad.',
            'Hear the same melody in 3 different tone colours.',
            'Transpose the MIDI up 12 semitones — exactly one octave.',
          ],
        ),
        PracticeTask(
          title: 'Test export',
          goal: 'Know how to export WAV and MP3.',
          steps: ['Select a 4-bar region.', 'Export as 24-bit, 48 kHz WAV.', 'Export as 320 kbps MP3.', 'Compare the two file sizes.'],
        ),
      ],
      quiz: [
        QuizQuestion(
          'What does MIDI data contain?',
          ['Recorded audio', 'Note instructions: pitch, timing, velocity', 'A reverb effect', 'File MP3'],
          1,
          'MIDI is control data, not sound.',
        ),
        QuizQuestion(
          'What does velocity mean in MIDI?',
          ['Song tempo', 'How hard the note is played', 'Note length', 'Pitch'],
          1,
          'Velocity 0–127 = playing force.',
        ),
        QuizQuestion(
          'What does quantize do?',
          ['Turns up the volume', 'Moves notes onto the rhythm grid', 'Changes pitch', 'Adds reverb'],
          1,
          'Quantize snaps notes to the grid.',
        ),
        QuizQuestion(
          'Which format suits sending to a mastering engineer?',
          ['MP3 128 kbps', 'WAV 24-bit', 'MIDI', 'The DAW project file'],
          1,
          'Send uncompressed, high-resolution files.',
        ),
        QuizQuestion('Which note is MIDI note 60?', ['A4', 'C4 (Middle C)', 'C3', 'G4'], 1, 'By the common convention, MIDI 60 = C4.'),
      ],
    ),
    // ================================================================
    Lesson(
      id: 'b4',
      title: 'Rhythm & drum programming',
      summary: 'Counting beats, the 16-step grid, the three main drums and common grooves.',
      minutes: 25,
      objectives: ['Count beats in 4/4 time', 'Place kick, snare and hi-hat on a 16-step grid', 'Make House, Boom-bap and Trap beats'],
      theory: [
        H('Beats, bars and BPM'),
        P(
          'Play a song and tap your foot. Each tap is a beat. BPM is beats per minute: 60 BPM is one beat a second, 120 BPM is twice as fast.',
        ),
        P('Every 4 beats make one bar. Count “1, 2, 3, 4” and start again. Almost all pop, hip-hop and EDM count this way (4/4 time).'),
        H('The 16-step grid'),
        P(
          'Split each beat into 4 equal parts and one bar becomes 16 steps. Switch a step on and the drum hits there. Beats 1, 2, 3, 4 fall on steps 1, 5, 9, 13.',
        ),
        Fig(
          GridFig([GridRow('Beat', 'x...x...x...x...'), GridRow('1/8 note', 'x.o.x.o.x.o.x.o.'), GridRow('1/16 note', 'xooooooooooooooo')]),
          'One 4/4 bar = 4 beats. Each beat splits into 4 small steps (1/16) → the familiar 16-step grid of a step sequencer.',
        ),
        H('The three main drums'),
        TableBlock([
          ['Drum', 'Sounds like', 'Role', 'Usually placed on'],
          ['Kick', 'A deep “boom”', 'The pulse and foundation', 'Beat 1 and spots that need a push'],
          ['Snare / Clap', 'A sharp “crack”', 'The clap-along sound', 'Beats 2 and 4 (steps 5, 13)'],
          ['Hi-hat', '“Tick tick”', 'Keeps time, adds speed', 'Evenly across the steps'],
        ]),
        Tip('Write in order: kick first, then snare, and hi-hat last. Listen after each step.'),
        H('Three grooves to know by heart'),
        P('House: the kick stomps on all 4 beats.'),
        Fig(
          GridFig([
            GridRow('Kick', 'x...x...x...x...', sound: DrumSound.kick),
            GridRow('Clap', '....x.......x...', sound: DrumSound.clap),
            GridRow('Hi-hat', '..x...x...x...x.', sound: DrumSound.closedHat),
            GridRow('Open hat', '..............o.', sound: DrumSound.openHat),
          ], bpm: 124),
          'House / four-on-the-floor: kick on every beat, clap on 2 and 4, hi-hat on the offbeats.',
        ),
        P('Boom-bap (old-school hip-hop): the kick falls off-centre, the snare holds beats 2 and 4.'),
        Fig(
          GridFig(
            [
              GridRow('Kick', 'x.........x.x...', sound: DrumSound.kick),
              GridRow('Snare', '....x.......x...', sound: DrumSound.snare),
              GridRow('Hi-hat', 'x.x.x.x.x.x.x.xo', sound: DrumSound.closedHat),
            ],
            bpm: 90,
            swing: 0.3,
          ),
          'Boom-bap: a freely “off” kick, firm snare on 2 and 4, swung 1/8 hi-hats → a “head-nod” feel.',
        ),
        P('Trap: the snare only hits on beat 3, so it feels half as fast (half-time) even though the hi-hats race.'),
        Fig(
          GridFig([
            GridRow('Kick', 'x......x..x.....', sound: DrumSound.kick),
            GridRow('Snare', '........x.......', sound: DrumSound.snare),
            GridRow('Hi-hat', 'xoxoxoxoxxxxxoxo', sound: DrumSound.closedHat),
          ], bpm: 140),
          'Half-time trap: snare only on beat 3 so it feels half speed, dense hi-hats with “rolls”.',
        ),
        H('Typical tempos'),
        TableBlock([
          ['Genre', 'BPM'],
          ['Lo-fi', '70–90'],
          ['Boom-bap', '80–95'],
          ['Pop / Ballad', '70–120'],
          ['House', '118–128'],
          ['Techno', '125–140'],
          ['Trap', '130–160 (feels like 65–80)'],
          ['Drum & Bass', '170–176'],
        ]),
        H('Giving drums “feel”'),
        P(
          'If every hit is equally loud and perfectly even, drums sound like a machine. There are three fixes, covered in more detail in the next lesson, Groove:',
        ),
        Bullets([
          'Velocity: how hard each note is hit. Make some hi-hats softer.',
          'Ghost note: a very quiet snare tucked between beats.',
          'Swing: push the in-between notes (steps 2, 4, 6…) slightly late so the rhythm sways. In this app 0% is straight.',
        ]),
        Fig(
          GridFig(
            [
              GridRow('Kick', 'x.....x...x.....', sound: DrumSound.kick),
              GridRow('Snare', '....x..o.o..x..o', sound: DrumSound.snare),
              GridRow('Hi-hat', 'xoxoxoxoxoxoxoxo', sound: DrumSound.closedHat),
            ],
            bpm: 92,
            swing: 0.2,
          ),
          'Dark cell = hard hit, light cell = ghost note (very soft). Alternating hard and soft is the secret to “living” drums.',
        ),
      ],
      practice: [
        PracticeTask(
          title: 'Your first four-on-the-floor',
          goal: 'Program a standard House pattern.',
          toolId: 'sequencer',
          steps: [
            'Open Beat Studio and set BPM = 124.',
            'Kick: turn on steps 1, 5, 9, 13.',
            'Clap: turn on steps 5 and 13.',
            'Open hat: turn on steps 3, 7, 11, 15.',
            'Hi-hat: turn on all even steps. Press Play and feel it.',
          ],
          checkpoint: 'You have a bouncy House loop that makes you want to move.',
        ),
        PracticeTask(
          title: 'Boom-bap with swing',
          goal: 'Feel what swing does.',
          toolId: 'sequencer',
          steps: [
            'Set BPM = 90, load the “Boom bap” preset or draw it: kick 1, 8, 11; snare 5, 13; hats in 1/8.',
            'Listen with 0% swing.',
            'Raise swing to 30–50% in the app (≈ 58–62% in a DAW). Compare the feel.',
          ],
        ),
        PracticeTask(
          title: 'Trap half-time',
          goal: 'Understand the half-time feel.',
          toolId: 'sequencer',
          steps: [
            'Set BPM = 140. Snare only on step 9.',
            'Turn on all 16 hi-hat steps.',
            'Kick on steps 1, 4, 11 (try variations).',
            'Notice: although it is 140 BPM it feels like 70.',
          ],
        ),
        PracticeTask(
          title: 'Add velocity & ghost notes in a DAW',
          goal: 'Make the drums natural.',
          steps: [
            'In your DAW, program 1/16 hi-hats for one bar.',
            'Set velocities in the pattern 110 – 60 – 85 – 60, repeating.',
            'Add 2 ghost snares (velocity 30) on steps 8 and 15.',
            'Compare with a version where every velocity is 100.',
          ],
        ),
      ],
      quiz: [
        QuizQuestion(
          'In 4/4 on a 1/16 grid, which step does beat 2 fall on?',
          ['Step 2', 'Step 4', 'Step 5', 'Step 9'],
          2,
          'Beat 1 = step 1, beat 2 = step 5, beat 3 = 9, beat 4 = 13.',
        ),
        QuizQuestion(
          'What defines a “four-on-the-floor” pattern?',
          ['Snare on every beat', 'Kick on all 4 beats', 'No hi-hat', 'Kick only on beat 1'],
          1,
          'A steady kick on every beat.',
        ),
        QuizQuestion(
          'What feel does a snare only on beat 3 create?',
          ['Double-time', 'Half-time', 'Shuffle', 'Rubato'],
          1,
          'The backbeat is stretched to double length → half-time, very common in trap.',
        ),
        QuizQuestion(
          'Which notes does swing affect?',
          ['The main notes on the beats', 'The in-between notes (off-beat 1/16 or 1/8)', 'Only the kick', 'No notes'],
          1,
          'Swing delays the in-between notes to create groove.',
        ),
        QuizQuestion(
          'What is a ghost note?',
          ['A deleted note', 'A very soft note that adds movement', 'An out-of-tune note', 'A reverb effect'],
          1,
          'Ghost notes have low velocity.',
        ),
        QuizQuestion(
          'What is a typical House tempo?',
          ['70–80', '118–128', '170–176', '90–95'],
          1,
          'House usually sits around 120–128 BPM.',
        ),
      ],
    ),
    // ================================================================
    Lesson(
      id: 'b5',
      title: 'Notes, intervals & scales',
      summary: 'The 12 notes, the distance between two notes, and choosing a “set of notes” for a song.',
      minutes: 20,
      objectives: ['Name the 12 notes on a keyboard', 'Count intervals in semitones', 'Build major and minor scales'],
      theory: [
        H('The 12 notes'),
        P(
          'Look at a piano keyboard: the keys repeat in groups. Each group has 12 notes, 7 white keys and 5 black. After a group you return to the first note, only higher.',
        ),
        Formula('C = Do · D = Re · E = Mi · F = Fa\nG = Sol · A = La · B = Si', caption: 'Letter names and solfège names'),
        P('A black key takes the name of the white key to its left plus a sharp: C# is the black key just right of C.'),
        Fig(
          KeysFig(
            [60, 61, 62, 63, 64, 65, 66, 67, 68, 69, 70, 71],
            labels: ['C', 'C#', 'D', 'D#', 'E', 'F', 'F#', 'G', 'G#', 'A', 'A#', 'B'],
          ),
          'The 12 notes repeat every octave. Two neighbouring keys (black included) are a semitone apart. Tap the keys to listen.',
        ),
        H('The semitone: our ruler'),
        P(
          'Going from one key to the very next (black included) is 1 semitone (a half step). Two semitones make a whole tone. There is no black key between E–F or B–C, so they are only a semitone apart.',
        ),
        H('Interval: the distance between two notes'),
        P('Count the semitones from one note to another. Each distance has its own feel. These are the most worth remembering:'),
        TableBlock([
          ['Semitones', 'Interval name', 'Feel'],
          ['3', 'Minor third', 'Sad'],
          ['4', 'Major third', 'Happy, bright'],
          ['7', 'Perfect fifth', 'Solid, stable'],
          ['12', 'Octave', 'Same note name, higher'],
        ]),
        Fig(KeysFig([60, 64], chord: true, labels: ['C', 'E — a major third (4 semitones)']), 'A major third sounds bright and happy.'),
        Fig(
          KeysFig([60, 67], chord: true, labels: ['C', 'G — a perfect fifth (7 semitones)']),
          'A perfect fifth sounds “hollow” and strong — it is the rock guitar power chord.',
        ),
        H('Scale: the note set of a song'),
        P(
          'A song usually doesn’t use all 12 notes but picks 7. That set of 7 is a scale, like a paint box chosen for one picture. Stay inside it and it is hard to sound wrong.',
        ),
        Formula('Major: 2 – 2 – 1 – 2 – 2 – 2 – 1', caption: 'Semitones between notes. Starting from C: C D E F G A B'),
        Fig(
          KeysFig([60, 62, 64, 65, 67, 69, 71, 72], labels: ['C', 'D', 'E', 'F', 'G', 'A', 'B', 'C']),
          'C major scale: all white keys. Steps: whole – whole – half – whole – whole – whole – half.',
        ),
        Formula('Minor: 2 – 1 – 2 – 2 – 1 – 2 – 2', caption: 'Starting from A: A B C D E F G'),
        Fig(
          KeysFig([57, 59, 60, 62, 64, 65, 67, 69], start: 57, octaves: 1, labels: ['A', 'B', 'C', 'D', 'E', 'F', 'G', 'A']),
          'A minor scale: the same white keys but starting from A → it sounds sadder.',
        ),
        P('C major and A minor share the white keys; only the “home” note differs. Major sounds bright, minor sounds sad.'),
        Tip('Not sure yet? Just write with white keys only (C major or A minor). To change key, transpose the whole song up or down.'),
      ],
      practice: [
        PracticeTask(
          title: 'Interval practice on the piano',
          goal: 'Recognise major and minor thirds.',
          toolId: 'piano',
          steps: [
            'Tap C then E (4 semitones) — a major third, bright.',
            'Tap C then D# (3 semitones) — a minor third, sad.',
            'Repeat from other starting notes (D, F, G).',
          ],
        ),
        PracticeTask(
          title: 'Major and minor',
          goal: 'Hear the two colours of the same white keys.',
          toolId: 'piano',
          steps: [
            'Play C D E F G A B C.',
            'Play A B C D E F G A.',
            'Tap a few white notes, ending on C the first time and on A the second. Compare the feel.',
          ],
          checkpoint: 'You hear that ending on C is bright and ending on A is sombre.',
        ),
      ],
      quiz: [
        QuizQuestion(
          'Which semitone pattern is the major scale?',
          ['2-1-2-2-1-2-2', '2-2-1-2-2-2-1', '1-2-2-2-1-2-2', '2-2-2-1-2-2-1'],
          1,
          'Major: 2 – 2 – 1 – 2 – 2 – 2 – 1.',
        ),
        QuizQuestion(
          'Which pair of white keys is only a semitone apart?',
          ['C and D', 'E and F', 'F and G', 'A and B'],
          1,
          'There is no black key between E–F (or B–C).',
        ),
        QuizQuestion(
          'What is the relative minor of C major?',
          ['C minor', 'A minor', 'E minor', 'G minor'],
          1,
          'C major and A minor share the same notes.',
        ),
        QuizQuestion('How many semitones is a perfect fifth?', ['5', '6', '7', '8'], 2, 'Perfect fifth = 7 semitones.'),
      ],
    ),
    Lesson(
      id: 'b14',
      title: 'Chords & progressions',
      summary: 'Build three-note chords, number them with Roman numerals and use familiar progressions.',
      minutes: 20,
      objectives: ['Build major and minor chords yourself', 'Read Roman numerals I, IV, V, vi', 'Put together a 4-chord progression'],
      theory: [
        H('What is a chord?'),
        P(
          'Several notes played together make a chord. The simplest has 3 notes. If the melody is the main character, chords are the backdrop that sets the mood.',
        ),
        H('How to build one: take one, skip one'),
        P(
          'Pick a note of the scale as the root. Skip the next note and take the one after. Skip again and take the next. From C: C, (skip D), E, (skip F), G. That is a C major chord: C – E – G.',
        ),
        Fig(
          KeysFig([60, 64, 67], chord: true, labels: ['C', 'E', 'G']),
          'C major chord = root + major third + fifth. Formula: 4 + 3 semitones.',
        ),
        P(
          'Do the same from A and you get A – C – E, which is A minor (written Am). The middle note makes the difference: 4 semitones above the root is major, 3 is minor.',
        ),
        Fig(
          KeysFig([57, 60, 64], start: 57, chord: true, labels: ['A', 'C', 'E']),
          'A minor chord = root + minor third + fifth. Formula: 3 + 4 semitones — one note changes and the colour is completely different.',
        ),
        H('Every key has 7 chords'),
        P(
          'Build a chord on each of the 7 notes of C major and you get 7 chords. They are numbered with Roman numerals so they work in any key: UPPERCASE is major, lowercase is minor.',
        ),
        TableBlock([
          ['Numeral', 'In C major', 'Type'],
          ['I', 'C', 'major'],
          ['ii', 'Dm', 'minor'],
          ['iii', 'Em', 'minor'],
          ['IV', 'F', 'major'],
          ['V', 'G', 'major'],
          ['vi', 'Am', 'minor'],
          ['vii°', 'Bdim', 'diminished'],
        ]),
        P('vii° is a diminished chord; it sounds tense and is rarely used by beginners.'),
        H('Chord progressions'),
        P('A series of chords that repeats is a chord progression. You don’t have to invent one: these few are in countless songs.'),
        TableBlock([
          ['Progression', 'In C major / A minor', 'Feel'],
          ['I – V – vi – IV', 'C – G – Am – F', 'Bright pop'],
          ['vi – IV – I – V', 'Am – F – C – G', 'Wistful'],
          ['I – vi – IV – V', 'C – Am – F – G', 'Nostalgic, ballad'],
          ['ii – V – I', 'Dm – G – C', 'Jazz, R&B'],
          ['IV – V – iii – vi', 'F – G – Em – Am', 'Asian pop'],
        ]),
        Fig(
          RollFig([
            (0, 4, 60),
            (0, 4, 64),
            (0, 4, 67),
            (4, 4, 59),
            (4, 4, 62),
            (4, 4, 67),
            (8, 4, 57),
            (8, 4, 60),
            (8, 4, 64),
            (12, 4, 57),
            (12, 4, 60),
            (12, 4, 65),
          ], bpm: 60),
          'The I–V–vi–IV progression in C: C – G – Am – F. The notes move very little between chords, so it sounds smooth.',
        ),
        H('Four-note chords (extra reading)'),
        P(
          'Stack one more note the same “skip one, take one” way and you get a 7th chord, softer and classier: Cmaj7 (C E G B), Am7 (A C E G). Lo-fi and R&B use them a lot.',
        ),
        Tip('No ideas yet? Open the Chords & scales tool, pick a ready progression and press play.'),
      ],
      practice: [
        PracticeTask(
          title: 'Explore scales and chords',
          goal: 'See and hear the chords of a key.',
          toolId: 'chords',
          steps: [
            'Open Chords & scales and choose C – Major.',
            'Tap chords I to vii° in turn and notice the major/minor feel.',
            'Switch to A – Natural minor: compare its notes with C major.',
            'Play the I – V – vi – IV progression.',
          ],
          checkpoint: 'You recognise I–V–vi–IV in at least one song you know.',
        ),
        PracticeTask(
          title: 'Your first chord progression',
          goal: 'Combine chords with the drum beat you made.',
          toolId: 'sequencer',
          steps: [
            'Open Beat Studio and pick a drum preset.',
            'In the Chords section, choose the key of A minor.',
            'Set 4 chords: i – VI – III – VII (Am – F – C – G).',
            'Swap two chords and hear the mood change.',
          ],
          checkpoint: 'You have a complete-sounding drum and chord loop.',
        ),
      ],
      quiz: [
        QuizQuestion('Which notes make a C major chord?', ['C E G', 'C D# G', 'C F A', 'C E G#'], 0, 'Major triad: 0-4-7.'),
        QuizQuestion('In C major, what is the vi chord?', ['F', 'Am', 'G', 'Dm'], 1, 'The 6th note of C is A → Am.'),
        QuizQuestion(
          'Which notes make an A minor (Am) chord?',
          ['A C E', 'A C# E', 'A D E', 'A C F'],
          0,
          'Root A, up 3 semitones is C, then E.',
        ),
        QuizQuestion(
          'What is the I – V – vi – IV progression in C major?',
          ['C – F – G – Am', 'C – G – Am – F', 'Am – F – C – G', 'C – Am – F – G'],
          1,
          'I = C, V = G, vi = Am, IV = F.',
        ),
      ],
    ),
    // ================================================================
    Lesson(
      id: 'b6',
      title: 'Arrangement: from loop to song',
      summary: 'Song structure, energy curve, adding/removing layers and transitions.',
      minutes: 30,
      objectives: [
        'Escape the “8-bar loop”',
        'Know the structure of pop and EDM songs',
        'Control energy by adding and removing layers',
        'Use transition effects',
      ],
      theory: [
        H('The “loop-itis” problem'),
        P(
          'Many new producers get stuck with a great 8-bar loop that never becomes a song. Arrangement is the skill of stretching that loop into a 2–4 minute journey that doesn’t bore the listener.',
        ),
        H('Parts of a song'),
        TableBlock([
          ['Part', 'Job', 'Usual length'],
          ['Intro', 'Introduces and leads in', '4–16 bars'],
          ['Verse', 'Tells the story, medium energy', '8–16'],
          ['Pre-chorus', 'Builds tension', '4–8'],
          ['Chorus / Drop', 'Peak, hook', '8–16'],
          ['Bridge / Breakdown', 'Contrast, a rest', '8'],
          ['Outro', 'Ends', '4–16'],
        ]),
        Example('Common pop structure', 'Intro – Verse 1 – Pre – Chorus – Verse 2 – Pre – Chorus – Bridge – Chorus x2 – Outro.'),
        Example(
          'EDM/House structure',
          'Intro (16) – Build-up (8) – Drop 1 (16) – Breakdown (16) – Build-up (8) – Drop 2 (16) – Outro (16). DJs need intros/outros with drums to mix.',
        ),
        Tip('Bar counts are almost always multiples of 4 (4, 8, 16). Listeners feel the “8-bar cycle” without thinking.'),
        H('Energy curve'),
        P(
          'Picture a graph: time across, energy up. A good song rises and falls: low verse, high chorus, a drop in the bridge, highest final chorus.',
        ),
        Bullets([
          'Raise energy: add instruments, busier hi-hats, open a filter, go higher in pitch, add backing parts, widen the stereo.',
          'Lower energy: remove drums/kick, filter out highs (low-pass), keep only pad + vocal.',
          'Contrast is the key: a drop only impresses when what came before was quieter.',
        ]),
        Fig(
          EnergyFig([
            ('Intro', 8, 1),
            ('Verse', 16, 2),
            ('Pre-chorus', 8, 3),
            ('Chorus', 16, 5),
            ('Verse', 16, 2),
            ('Chorus', 16, 5),
            ('Bridge', 8, 2),
            ('Chorus', 16, 5),
            ('Outro', 8, 1),
          ]),
          'A typical pop structure: energy rises and falls like waves, highest in the last chorus. The number under each part = bars.',
        ),
        H('“Subtractive arrangement”'),
        Bullets([
          'Step 1: make the “fullest” part (usually chorus/drop), 8–16 bars with every layer.',
          'Step 2: copy that block across 3 minutes.',
          'Step 3: remove layers in each part to create intro, verse and breakdown.',
          'Benefits: fast, and every part always fits together.',
        ], numbered: true),
        H('Transitions'),
        Bullets([
          'Riser / uplifter: noise or synth climbing in pitch before the drop.',
          'Downlifter / sweep down: after the peak.',
          'Crash cymbal / impact: on beat 1 of the new part.',
          'Reverse cymbal / reverse reverb: “sucks” into the new part.',
          'Snare roll: gets denser from 1/4 → 1/8 → 1/16 → 1/32.',
          'Drop-out: mute everything for a beat (or half a bar) right before the drop — extremely effective.',
          'Filter sweep: gradually open a high-pass or low-pass on the master or instrument bus.',
        ]),
        Warn('Don’t put a riser on every transition. Sometimes silence is the strongest one.'),
        Fig(
          AutoFig(
            [(0, 0.15), (0.5, 0.15), (0.97, 0.95), (1, 1)],
            param: 'Filter cutoff (opening)',
            sections: ['Verse', 'Build-up', 'Drop'],
          ),
          'Build-up: an opening filter + riser makes the listener wait for the drop.',
        ),
        H('Adding variation'),
        Bullets([
          'Each time a part repeats, change at least one thing (add a counter-melody, change the hi-hat pattern, change chord voicings).',
          'Call & response: two instruments “answer” each other.',
          'Automation: volume, filter and reverb change over time.',
        ]),
      ],
      practice: [
        PracticeTask(
          title: 'Map a reference song',
          goal: 'Learn arrangement from professional tracks.',
          steps: [
            'Drag a song of the same genre (reference track) into the DAW.',
            'Set the DAW tempo to the song’s BPM and line up beat 1.',
            'Put a marker at each part (Intro, Verse, Chorus…).',
            'Count the bars of each part and note which instruments enter or leave.',
          ],
          checkpoint: 'You have a full bar map of the reference song.',
        ),
        PracticeTask(
          title: 'Turn an 8-bar loop into a 2-minute song',
          goal: 'Apply subtractive arrangement.',
          steps: [
            'Use the 8-bar loop from the music theory lessons.',
            'Copy it out to about 2 minutes.',
            'Build the structure: Intro 8 – Verse 16 – Chorus 16 – Breakdown 8 – Chorus 16 – Outro 8.',
            'Remove layers to make the intro (pad only), verse (no lead) and breakdown (no drums).',
            'Add at least 3 transitions: riser, crash, drop-out.',
          ],
        ),
        PracticeTask(
          title: 'Work out part lengths',
          goal: 'Understand duration from BPM.',
          toolId: 'tempo',
          steps: [
            'Open the Tempo calculator and enter the song’s BPM.',
            'See the length of one bar (seconds). Multiply by 16 → the length of a chorus.',
            'At 120 BPM one bar = 2 seconds; how long is a 64-bar song?',
          ],
        ),
      ],
      quiz: [
        QuizQuestion(
          'Which part usually has the highest energy?',
          ['Intro', 'Verse', 'Chorus/Drop', 'Outro'],
          2,
          'The chorus/drop is the peak.',
        ),
        QuizQuestion(
          'What is subtractive arrangement?',
          [
            'Start with the fullest part, then remove layers',
            'Using only EQ cuts',
            'Writing each part from scratch',
            'Deleting all the drums',
          ],
          0,
          'Make the fullest part, duplicate it, then remove layers.',
        ),
        QuizQuestion(
          'Which technique builds tension right before a drop?',
          ['Adding constant sub bass', 'Drop-out (a short silence) and a riser', 'Lowering the BPM', 'Muting the master'],
          1,
          'A riser + a short gap creates contrast before the drop.',
        ),
        QuizQuestion(
          'At 120 BPM in 4/4, how long are 8 bars?',
          ['8 seconds', '16 seconds', '4 seconds', '32 seconds'],
          1,
          '1 bar = 4 beats × 0.5 s = 2 s → 8 bars = 16 s.',
        ),
        QuizQuestion(
          'Why do EDM tracks for DJs usually have drum-only intros/outros?',
          ['To save CPU', 'So DJs can mix between tracks easily', 'Because of copyright law', 'No reason'],
          1,
          'DJs beatmatch over the drum section.',
        ),
      ],
    ),
    ...basicMoreLessons,
    ...basicProjectLessons,
  ],
);
