import '../../models/course.dart';

/// Các bài "làm thật": viết lời, cấp cứu bản mix và đồ án cuối mỗi cấp.
const basicProjectLessons = [
  // ================================================================
  Lesson(
    id: 'b15',
    title: 'Writing Vietnamese lyrics for a melody',
    summary: 'The six tones, placing words on notes without distorting them, rhyme and a step-by-step method.',
    minutes: 20,
    objectives: ['Understand why tones constrain a melody', 'Place words on notes so listeners don’t mishear', 'Write 4 rhyming lines'],
    theory: [
      H('What makes Vietnamese special?'),
      P(
        'In Vietnamese, changing pitch changes meaning: ma, má, mà, mả, mã, mạ. In singing, the melody is pitch too. If a low-tone word lands on a high note, listeners hear a different word.',
      ),
      Example('Distorted word', 'You mean to sing “mà”, but on a soaring note listeners easily hear “má”.'),
      H('Three tone levels'),
      P('No complex rules needed. When starting, split the six tones into three levels:'),
      TableBlock([
        ['Level', 'Thanh', 'Put it on a note that is'],
        ['Highs', 'Sắc, ngã', 'Higher than the neighbouring words'],
        ['Centre', 'Ngang (no mark)', 'In the middle'],
        ['Low', 'Huyền, nặng, hỏi', 'Lower than the neighbouring words'],
      ]),
      Fig(
        KeysFig([60, 64, 67], labels: ['Low: mà', 'Mid: ma', 'High: má']),
        'Three simple levels: huyền words on low notes, ngang in the middle, sắc on high notes. Tap to hear.',
      ),
      P(
        'It is a compass, not a hard law. Songwriters still slur (slide across two notes) to keep the tone. The final check is your ear: sing it and see whether anyone mishears.',
      ),
      H('A 5-step process'),
      Fig(
        FlowFig(['Hum “la la”', 'Count syllables', 'Choose an idea', 'Fit the words', 'Sing it through']),
        'Melody first, words after: easier than writing a poem and then setting it to music.',
      ),
      Bullets([
        'Hum the melody with “la la” and record it.',
        'Count the syllables of each line. That is how many words you get.',
        'Choose one idea for the whole song, e.g. “missing home on a rainy night”.',
        'Fit words: rising notes want higher tones, falling notes want lower tones.',
        'Sing it aloud to someone and ask what words they heard. Fix the misheard spots.',
      ], numbered: true),
      H('Rhyme and chorus'),
      Bullets([
        'Rhymes at line ends aid memory. They needn’t be strict: “xa – nhà – qua” is enough.',
        'Put the most important line (often the title) at the start or end of the chorus and repeat it.',
        'Verses tell concrete details (a road, a cup of coffee); the chorus states the big feeling.',
      ]),
      Tip('Stuck for a word? Change the note instead of forcing an awkward word. Melody and lyrics may give way to each other.'),
    ],
    practice: [
      PracticeTask(
        title: 'Hear the three levels',
        goal: 'Feel tones as musical notes.',
        toolId: 'piano',
        steps: [
          'Tap C and sing “mà”, E and sing “ma”, G and sing “má”.',
          'Swap: sing “má” on C and “mà” on G. Notice how awkward it is.',
          'Try your name: find the 2–3 notes that make it sound most natural.',
        ],
        checkpoint: 'You can tell when a word gets “distorted”.',
      ),
      PracticeTask(
        title: 'Write 4 lines for a hook',
        goal: 'Go through all 5 steps once.',
        toolId: 'sequencer',
        steps: [
          'In Beat Studio, make or open a beat with a 1–2 bar melody.',
          'Play it and hum “la la”, counting the syllables per line.',
          'Write 4 lines on one idea, the last two rhyming.',
          'Record on your phone, listen the next day and fix unclear words.',
        ],
        checkpoint: 'You have 4 singable lines that others understand correctly.',
      ),
    ],
    quiz: [
      QuizQuestion(
        'Why watch pitch when writing Vietnamese lyrics?',
        [
          'Because changing pitch can change a word’s meaning',
          'Because Vietnamese has few rhymes',
          'Because only low notes can be sung',
          'No need to care',
        ],
        0,
        'Vietnamese is a tonal language.',
      ),
      QuizQuestion(
        'Where should a huyền-tone word go?',
        ['The highest note of the line', 'A note lower than the neighbouring words', 'Only in the chorus', 'Any note'],
        1,
        'Huyền belongs to the low level.',
      ),
      QuizQuestion(
        'Which two tones are in the high level?',
        ['Huyền, nặng', 'Ngang, hỏi', 'Sắc, ngã', 'Nặng, sắc'],
        2,
        'Sắc and ngã go high.',
      ),
      QuizQuestion(
        'What is the easiest way for a beginner?',
        [
          'Write a long poem and force it into music',
          'Hum the melody first, count syllables, then fit words',
          'Only write rhymes',
          'Translate an English song word for word',
        ],
        1,
        'The melody gives the word count and up/down direction.',
      ),
    ],
  ),
  // ================================================================
  Lesson(
    id: 'b16',
    title: 'Project 1: your first beat from A to Z',
    summary: 'Use everything you have learned to finish a short song and export it.',
    minutes: 60,
    objectives: [
      'Go all the way from idea to a playable file',
      'Combine drums, chords, bass and melody into a structured song',
      'Assess your own work',
    ],
    theory: [
      H('Project rules'),
      P('The goal isn’t the best song but a FINISHED one. Set a limit: a 1–2 minute song in one or two sessions.'),
      Warn('Don’t loop 4 bars all session. Give each step a time limit and move on when it ends.'),
      H('6 steps'),
      Fig(
        FlowFig(
          ['Pick a style', 'Drums', 'The chords', 'Bass', 'Melody', 'Arrange & balance'],
          notes: ['5 min', '10 min', '10 min', '10 min', '15 min', '15 min'],
        ),
        'Six steps in the same order as the chapters you just studied, with suggested times.',
      ),
      TableBlock([
        ['Step', 'What it does', 'Done when'],
        ['Pick a style', 'One genre and a BPM', 'You have a reference song to listen to'],
        ['Drums', 'Kick, snare, hi-hat', 'You can nod along'],
        ['The chords', 'A 4-chord progression', 'It gives the mood you want'],
        ['Bass', 'Root notes locked to the kick', 'You miss it when muted'],
        ['Melody', 'A short hook', 'You can hum it back'],
        ['Arrange & balance', 'Intro, main, chorus, ending', 'The Master doesn’t hit red'],
      ]),
      H('Turn it into a song'),
      Fig(
        EnergyFig([('Intro', 4, 1), ('Verse', 8, 2), ('Chorus', 8, 4), ('Verse', 8, 2), ('Chorus', 8, 5), ('Outro', 4, 1)]),
        'A minimum frame for your first song: 40 bars, over 1.5 minutes at 100 BPM.',
      ),
      P('The intro drops some drums. The verse doesn’t use the main melody yet. The chorus turns every layer on. The outro fades.'),
      H('Grade yourself'),
      Bullets([
        'Listen start to finish without stopping: where do you want to skip?',
        'Turn it very low: can you still hear the kick and melody?',
        'Send it to a friend and ask: “Which part do you remember?”.',
        'Note 1 thing done well and 1 to fix next time. Don’t keep fixing this one forever.',
      ]),
    ],
    practice: [
      PracticeTask(
        title: 'Milestone 1: rhythm and harmony',
        goal: 'A working drum and chord loop.',
        toolId: 'sequencer',
        steps: ['Choose BPM and key.', 'Make drums for pattern A.', 'Add a 4-chord progression and bassline.', 'Save as “Project 1”.'],
        checkpoint: 'The loop sounds good 4 times in a row.',
      ),
      PracticeTask(
        title: 'Milestone 2: hook and chorus',
        goal: 'A pattern B as the climax.',
        toolId: 'sequencer',
        steps: ['Duplicate A into B.', 'Add a melody to B.', 'Make B’s drums a bit busier.'],
        checkpoint: 'Going from A to B clearly “lifts”.',
      ),
      PracticeTask(
        title: 'Milestone 3: a full song and export',
        goal: 'A finished WAV file.',
        toolId: 'sequencer',
        steps: [
          'Open Song mode and arrange Intro – Verse – Chorus – Verse – Chorus – Outro.',
          'Balance the mixer so the Master isn’t overloaded.',
          'Export the whole song as WAV and listen on your phone.',
          'Answer the 4 self-grading questions.',
        ],
        checkpoint: 'You have your first song. Congratulations!',
      ),
    ],
    quiz: [
      QuizQuestion(
        'The main goal of the first project?',
        ['A perfect song', 'A finished song', 'Using lots of plugins', 'As loud as commercial music'],
        1,
        'Finishing many songs improves you faster than fixing one forever.',
      ),
      QuizQuestion(
        'Which order makes sense?',
        ['Master → drums → chords', 'Drums → chords → bass → melody → arrange', 'Melody → master → drums', 'Arrange → choose BPM'],
        1,
        'Build from the foundation up; arrange and balance last.',
      ),
      QuizQuestion(
        'To make the chorus stand out?',
        [
          'Fill the verse with every layer',
          'Keep the verse sparse and turn everything on in the chorus',
          'Change BPM',
          'Mute the kick in the chorus',
        ],
        1,
        'Contrast creates the peak.',
      ),
      QuizQuestion(
        'A quick balance check?',
        ['Listen very loud', 'Turn it low and see if kick and melody are still clear', 'Only watch the meter', 'Solo each channel'],
        1,
        'Quiet listening reveals what is dominating.',
      ),
    ],
  ),
];

const advancedProjectLessons = [
  // ================================================================
  Lesson(
    id: 'a13',
    title: 'Mix first aid: muddy, harsh, quiet, flat',
    summary: 'Look up by symptom: usual causes and what to try, in order.',
    minutes: 25,
    objectives: ['Name the problem you are hearing', 'Find the culprit before adding plugins', 'Fix from simple to complex'],
    theory: [
      H('Diagnosis rules'),
      P(
        'Before adding any plugin, do three things: mute channels to find the culprit, try the fader, then try another sound or fewer layers. Most faults are there.',
      ),
      Fig(
        FlowFig(['Name the fault', 'Mute to find the culprit', 'Fader / change sound', 'EQ / compression', 'Compare bypass']),
        'Start with the simplest fix. Move on only when the previous step didn’t solve it.',
      ),
      H('Muddy'),
      TableBlock([
        ['Cause', 'Try'],
        ['Many instruments crowding 200–500 Hz', 'Cut 2–4 dB on pads, keys, guitar'],
        ['Tracks that need no lows still have them', 'High-pass every track except kick and bass'],
        ['Reverb building up in the lows', 'High-pass the reverb channel around 200–300 Hz'],
        ['Chords played too low', 'Move the chords up an octave'],
      ]),
      Fig(
        EqFig([EqBand(EqType.highPass, 120), EqBand(EqType.bell, 320, gain: -4, q: 1.2, label: 'Muddy area')], range: 12),
        'A common prescription for backing instruments: high-pass the excess lows and cut gently around 300 Hz.',
      ),
      H('Harsh, tiring'),
      TableBlock([
        ['Cause', 'Try'],
        ['Resonance at 2–5 kHz', 'Sweep to find the harsh spot, cut 2–4 dB'],
        ['Hi-hat too loud', 'Lower the fader first, EQ later'],
        ['Vocal with too much “s”', 'De-esser'],
        ['Too much saturation', 'Lower the drive'],
      ]),
      H('Quieter than other people’s music'),
      P(
        'Usually not a missing limiter but a few sharp peaks or too much sub eating the room. Clean the lows, tame drum peaks with a clipper or light saturation, then use the limiter.',
      ),
      Fig(
        MeterFig([('With sharp peaks', -3), ('Peaks trimmed', -8)], target: -1),
        'Both sound about equally loud, but the trimmed one peaks 5 dB lower, so there is room to turn it up.',
      ),
      H('Flat, no depth'),
      Bullets([
        'Everything in the middle: pan supporting instruments to the sides.',
        'Everything close: push some background layers back with reverb and fewer highs.',
        'The same from start to end: fewer layers in the verse, use automation.',
      ]),
      H('Kick and bass fighting'),
      Bullets([
        'Decide which keeps the very bottom and gently cut the other there.',
        'Shorten the kick or bass tail.',
        'Light sidechain so the bass ducks the kick.',
      ], numbered: true),
      Tip('Still not right after 30 minutes: rest your ears and compare with the same reference tomorrow.'),
    ],
    practice: [
      PracticeTask(
        title: 'Diagnose by ear',
        goal: 'Recognise the problem frequency area.',
        toolId: 'eq_trainer',
        steps: ['Practise 10 rounds at 4 bands.', 'Write down how each band feels: muddy, boxy, harsh, bright.', 'Then try 8 bands.'],
        checkpoint: 'Get at least 7/10 at 4 bands.',
      ),
      PracticeTask(
        title: 'Break it on purpose, then fix it',
        goal: 'Understand the cause of each symptom.',
        toolId: 'sequencer',
        steps: [
          'Open a beat and push chords and bass to maximum: it sounds muddy.',
          'Fix it with only faders and sound choice.',
          'Do the same with an over-loud hi-hat.',
        ],
        checkpoint: 'You fix it without adding effects.',
      ),
    ],
    quiz: [
      QuizQuestion(
        'The mix sounds muddy. What first?',
        ['Add a limiter', 'Mute channels to find the culprit', 'Boost 10 kHz on the master', 'Adds reverb'],
        1,
        'Find the real source before fixing.',
      ),
      QuizQuestion('Which range usually causes mud?', ['200–500 Hz', '8–12 kHz', '20–30 Hz', '3–5 kHz'], 0, 'Low-mid build-up.'),
      QuizQuestion(
        'Harsh, tiring sound usually lives at?',
        ['60–100 Hz', '2–5 kHz', '300 Hz', 'Below 40 Hz'],
        1,
        'The ear is very sensitive there.',
      ),
      QuizQuestion(
        'Your song is quieter than commercial music. Right approach?',
        ['Push every fader into the red', 'Clean excess lows and control peaks before limiting', 'Add lots of reverb', 'Export MP3'],
        1,
        'Peaks and excess sub eat the headroom.',
      ),
    ],
  ),
  // ================================================================
  Lesson(
    id: 'a14',
    title: 'Project 2: mix a song from start to finish',
    summary: 'Apply the whole mixing process to Project 1 or a set of stems, with before and after versions.',
    minutes: 90,
    objectives: ['Mix a whole song by the process', 'Compare objectively with a reference', 'Deliver a mix correctly for mastering'],
    theory: [
      H('Preparation'),
      Bullets([
        'Use Project 1 (mix inside Beat Studio, or export MIDI to a DAW) or a free educational multitrack.',
        'Export a “before mix” version to compare.',
        'Choose 1–2 same-genre references.',
      ]),
      H('Four mix passes'),
      Fig(
        FlowFig(['Level & pan', 'Fix problems (EQ, compression)', 'Space', 'Movement'], notes: ['30 min', '30 min', '15 min', '15 min']),
        'One purpose per pass. Rest your ears a few minutes between.',
      ),
      TableBlock([
        ['Pass', 'Goal'],
        ['Level & pan', 'The song is listenable with faders and pan alone'],
        ['Fix problems', 'No mud or harshness; kick and bass have their own space'],
        ['Space', 'Near and far exist; the vocal is in front'],
        ['Movement', 'The chorus opens up more than the verse'],
      ]),
      H('Check before finalising'),
      Fig(
        MeterFig([('Kick', -10), ('Instrument', -14), ('Vocal', -9), ('Master', -6)], target: -6),
        'Reference levels: Master peak around −6 dBFS to leave room for mastering. Channel values are only starting points.',
      ),
      Bullets([
        'Listen in mono: no instrument disappears.',
        'Listen on a phone, ordinary headphones and a car system if you can.',
        'Compare with the reference at equal loudness.',
        'Listen once more the next day, note at most 5 fixes, fix them and finalise.',
      ]),
    ],
    practice: [
      PracticeTask(
        title: 'Pass 1: level and pan',
        goal: 'The song is listenable without effects.',
        toolId: 'sequencer',
        steps: [
          'Open Project 1.',
          'Rebalance the mixer from zero: kick, bass, snare, then the rest.',
          'Export the “after pass 1” version.',
        ],
      ),
      PracticeTask(
        title: 'Passes 2–4 in a DAW',
        goal: 'Finish the mix.',
        steps: [
          'Apply EQ and compression only where really needed.',
          'Set up 1 shared reverb and 1 delay.',
          'Automate the chorus.',
          'Export 24-bit WAV, peaking around −6 dBFS.',
        ],
      ),
      PracticeTask(
        title: 'Check against the checklist',
        goal: 'Miss no basic fault.',
        toolId: 'checklist',
        steps: ['Open the Mix & Master checklist.', 'Go through the mixing part.', 'Compare before and after at equal loudness.'],
        checkpoint: 'You can name 3 improvements.',
      ),
    ],
    quiz: [
      QuizQuestion(
        'What does the first mix pass use?',
        ['Faders and pan', 'Multiband', 'Limiter', 'Reverb'],
        0,
        'Balance is the foundation of the whole mix.',
      ),
      QuizQuestion(
        'Why export a “before mix” version?',
        ['To post online', 'To compare and know if you really improved', 'For mastering', 'No need'],
        1,
        'Comparing at equal loudness stops self-deception.',
      ),
      QuizQuestion(
        'How much headroom to leave for mastering?',
        ['Peaks around −6 dBFS', 'Peaks at +3 dBFS', 'Peaks exactly at 0', '−40 dBFS'],
        0,
        'Leave room for mastering to work.',
      ),
      QuizQuestion(
        'Why listen in mono?',
        ['To be louder', 'To find layers cancelled by phase', 'To measure tempo', 'To tune the voice'],
        1,
        'Many speakers play mono.',
      ),
    ],
  ),
];

const expertProjectLessons = [
  // ================================================================
  Lesson(
    id: 'e13',
    title: 'Project 3: release a single',
    summary: 'From the final mix to a song on the platforms: master, paperwork, artwork and release schedule.',
    minutes: 90,
    objectives: [
      'Finish the master and delivery versions',
      'Prepare all information and rights before uploading',
      'Schedule a release with promotion',
    ],
    theory: [
      H('The road of a single'),
      Fig(
        FlowFig(['Lock the mix', 'Master', 'Paperwork & rights', 'Distributor', 'Promotion', 'Release']),
        'Paperwork and rights must be done before uploading, not after release.',
      ),
      H('Delivery package'),
      TableBlock([
        ['What you need', 'Notes'],
        ['Master WAV', '24-bit or 16-bit as your distributor asks'],
        ['Instrumental version', 'For live singing, ads, film'],
        ['Square artwork', 'Usually 3000 × 3000 px, an image you have the right to use'],
        ['Song information', 'Title, artist, writers, producer, lyrics'],
        ['Ownership shares', 'A split sheet with all signatures'],
      ]),
      H('Rights check'),
      Bullets([
        'Every sample and loop is licensed.',
        'Covers or remixes of others’ songs are authorised.',
        'Singers and players have agreed in writing (a clear message counts).',
        'In Vietnam, authors can entrust works to VCPMC to collect royalties.',
      ]),
      H('Release schedule'),
      Fig(
        EnergyFig([
          ('−4 weeks', 1, 1),
          ('−2 weeks', 1, 2),
          ('−1 week', 1, 3),
          ('Release day', 1, 5),
          ('+1 week', 1, 4),
          ('+3 weeks', 1, 2),
        ]),
        'Promotion intensity: build up before release day and don’t stop right after.',
      ),
      Bullets([
        'Upload to the distributor 3–4 weeks early for review and playlist pitching.',
        'Prepare 3–5 short hook clips for vertical video.',
        'Tell the making of: the early beat, vocal layers, before and after.',
        'After a month check the numbers: where listeners drop off, where plays come from.',
      ]),
      Tip('A single every 6–8 weeks usually helps more than an album that takes three years while nobody knows you.'),
    ],
    practice: [
      PracticeTask(
        title: 'Master and check',
        goal: 'A master that meets the standard.',
        toolId: 'checklist',
        steps: [
          'Master the mix from Project 2.',
          'Go through the mastering part of the Checklist.',
          'Check true peak and LUFS.',
          'Also export an instrumental.',
        ],
      ),
      PracticeTask(
        title: 'Release file',
        goal: 'All information ready before upload.',
        steps: ['Write the title, contributors and shares.', 'Make the square artwork.', 'List every sample and licence.'],
        checkpoint: 'One folder with master, instrumental, artwork and info file.',
      ),
      PracticeTask(
        title: 'A 6-week plan',
        goal: 'Know what to do each week.',
        steps: [
          'Pick a release date at least 4 weeks from today.',
          'Write tasks for each week before and after.',
          'Prepare 3 short videos.',
        ],
      ),
    ],
    quiz: [
      QuizQuestion(
        'When should you upload to the distributor?',
        ['On release day', 'About 3–4 weeks early', 'After promotion ends', 'No need'],
        1,
        'Review and playlist pitching take time.',
      ),
      QuizQuestion(
        'A split sheet is used to?',
        ['Chia stems', 'Records each writer’s share of the song', 'Cuts samples', 'Measures loudness'],
        1,
        'Agreeing early avoids disputes.',
      ),
      QuizQuestion(
        'What do you need to release a remix of someone’s song?',
        ['Nothing', 'Permission from the owners', 'Changing tempo is enough', 'Naming the original is enough'],
        1,
        'Crediting does not replace a licence.',
      ),
      QuizQuestion(
        'Why export an instrumental?',
        ['To make the file smaller', 'For live singing, ads, film', 'To replace the master', 'Required for mono listening'],
        1,
        'It opens more uses for the song.',
      ),
    ],
  ),
];
