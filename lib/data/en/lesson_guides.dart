import '../../models/course.dart';

/// Dẫn dắt cho từng bài: ví von trước, giải nghĩa từ mới, rồi tóm tắt.
const lessonGuides = <String, LessonGuide>{
  // ---------------- Cơ bản ----------------
  'b1': LessonGuide(
    'A producer is like a film director: they needn’t play every role, but they decide how it all sounds.',
    [('Beat', 'The backing music with drums.'), ('DAW', 'Music software.'), ('Plugin', 'An instrument or effect that plugs into a DAW.')],
    [
      '5 stages: idea → writing → arrangement → mixing → mastering.',
      'A computer, a DAW and headphones are enough to start.',
      'Skill matters more than gear.',
    ],
  ),
  'b2': LessonGuide(
    'Sound is like ripples on water: tight ripples are high, big ripples are loud, and their shape gives the “colour”.',
    [
      ('Hz', 'Vibrations per second.'),
      ('dB', 'The unit of loudness.'),
      ('Clipping', 'Distortion from exceeding the maximum.'),
      ('Harmonics', 'Extra frequencies that create tone colour.'),
    ],
    [
      'Frequency decides pitch, amplitude decides loudness.',
      '0 dBFS is the ceiling; don’t go over.',
      'Harmonics make a piano differ from a violin.',
    ],
  ),
  'b13': LessonGuide(
    'A computer records sound like filming: many “frames” of the wave per second, then plays them back in a row.',
    [
      ('Sample rate', 'Snapshots per second.'),
      ('Stereo', 'Sound with left and right.'),
      ('Phase (pha)', 'Whether the wave is rising or falling at a moment.'),
      ('Latency', 'The delay between pressing and hearing.'),
    ],
    ['Set the project to 48 kHz / 24-bit.', 'Two opposite-phase waves erase each other.', 'Recording: small buffer. Mixing: large buffer.'],
  ),
  'b3': LessonGuide(
    'A DAW is a miniature studio: an instrument cupboard, a film strip to arrange on, a note-drawing board and a mixing desk.',
    [
      ('Track', 'A row for one instrument or voice.'),
      ('MIDI', 'A note instruction; silent on its own.'),
      ('BPM', 'Beats per minute.'),
      ('Export', 'Rendering the song to a file.'),
    ],
    ['MIDI is sheet music, audio is a tape.', 'Instruments make sound, effects change it.', 'Save often and name things clearly.'],
  ),
  'b4': LessonGuide(
    'The drum beat is the song’s heartbeat: steady, and everything else leans on it.',
    [
      ('Beat', 'One foot tap.'),
      ('Bar', 'A group of 4 beats.'),
      ('Kick / Snare / Hi-hat', 'Deep drum / crack / tick.'),
      ('Half-time', 'A feel of half speed.'),
    ],
    [
      'Beats 1–4 are on steps 1, 5, 9, 13.',
      'Place kick first, then snare, then hi-hat.',
      'House is steady, boom-bap off-centre, trap half-time.',
    ],
  ),
  'b12': LessonGuide(
    'A real drummer is never as even as a clock. Those small deviations are what make us nod.',
    [
      ('Groove', 'The urge to move to music.'),
      ('Quantize', 'Snapping notes onto the beat.'),
      ('Swing', 'Delaying the in-between notes.'),
      ('Velocity', 'How hard a note is.'),
    ],
    ['Vary velocity first, then add swing.', '100% quantize isn’t always good.', 'Keep kick and bass solid, nudge hi-hat and snare.'],
  ),
  'b5': LessonGuide(
    '12 notes are the full palette. A scale is the few colours you pick for one picture.',
    [
      ('Semitone', 'The distance between two neighbouring keys.'),
      ('Interval', 'The distance between two notes.'),
      ('Scale', 'A set of 7 notes used in a song.'),
      ('Vocal', 'A scale plus its “home” note, e.g. A minor.'),
    ],
    ['Major third = 4 semitones, minor third = 3.', 'Major sounds bright, minor sounds sad.', 'All white keys are C major or A minor.'],
  ),
  'b14': LessonGuide(
    'Chords are the emotional backdrop: same sung line, new backdrop, new mood.',
    [
      ('The chords', 'Several notes sounding together.'),
      ('Root', 'The note that names the chord.'),
      ('Roman numeral', 'The chord’s position in the key.'),
      ('Chord progressions', 'A repeating series of chords.'),
    ],
    ['Build a chord: take a note, skip one.', '3 semitones at the bottom is minor, 4 is major.', 'Start with a ready progression.'],
  ),
  'b9': LessonGuide(
    'Bass is the floor: few notice it, but without it everything wobbles.',
    [
      ('Bassline', 'The song’s low line.'),
      ('808 / Sub', 'Very low bass, almost pure vibration.'),
      ('Octave', 'The same note name, one step higher or lower.'),
    ],
    ['Start with the chord’s root.', 'The bass rhythm must lock with the kick.', 'Check on small speakers that you still hear bass.'],
  ),
  'b10': LessonGuide(
    'A melody is like a spoken sentence: rises, falls and pauses to breathe.',
    [('Melody', 'The melody.'), ('Hook', 'The most memorable line of the song.'), ('Motif', 'A short 2–5 note idea.')],
    ['Put chord notes on strong beats.', 'Repeat, repeat, then change.', 'If you can hum it back, it is a hook.'],
  ),
  'b8': LessonGuide(
    'Samples are like ready-made ingredients: they save time, but must suit the dish and have a legitimate source.',
    [
      ('One-shot', 'A single hit.'),
      ('Loop', 'A loopable phrase.'),
      ('Time-stretch', 'Changing speed while keeping pitch.'),
      ('Royalty-free', 'Usable under licence with no extra royalties.'),
    ],
    [
      'Loops must match tempo; loops with notes must match key too.',
      'Keep a small, good library.',
      'Taking from someone’s song requires permission.',
    ],
  ),
  'b11': LessonGuide(
    'A sampler plays back recordings. A synth is modelling clay: you shape sound from scratch.',
    [
      ('Synth', 'An instrument that makes sound electronically.'),
      ('Preset', 'A ready-made sound.'),
      ('Filter', 'The knob that makes it dark or bright.'),
      ('Envelope', 'How a sound swells and fades.'),
    ],
    [
      'The oscillator makes it, the filter trims it, the envelope shapes it.',
      'Cutoff is the first knob to try.',
      'Pick a close preset, then tweak.',
    ],
  ),
  'b6': LessonGuide(
    'A song is like a story: opening, build, climax, rest, ending.',
    [
      ('Arrangement', 'Ordering sections and instruments over time.'),
      ('Verse / Chorus', 'The storytelling part / the chorus.'),
      ('Drop', 'The climax of electronic music.'),
      ('Transition', 'A link between two parts.'),
    ],
    [
      'Sections are usually 4, 8 or 16 bars.',
      'Make the fullest part first, then remove layers.',
      'For a strong climax, the part before must be quieter.',
    ],
  ),
  'b7': LessonGuide(
    'A mixer is like a choir conductor: sing louder, you quieter, stand left or right.',
    [
      ('Fader', 'The volume slider.'),
      ('Gain', 'The level going into a channel.'),
      ('Master', 'The main channel of the whole song.'),
      ('Headroom', 'The room left before 0 dB.'),
    ],
    ['Balance with faders before any effect.', 'If the Master is red, lower the channels.', 'Listen quietly to find what is too loud.'],
  ),
  'b15': LessonGuide(
    'Vietnamese lyrics are like shoes: words must fit the notes; forced in, they hurt and listeners mishear.',
    [
      ('Tone', 'The six tone marks of Vietnamese.'),
      ('Syllable', 'One spoken unit, usually one note.'),
      ('Slur', 'Sliding one word over several notes.'),
    ],
    ['Sắc and ngã go high; huyền, nặng, hỏi go low.', 'Hum the melody first, fit words later.', 'Sing to others to catch misheard words.'],
  ),
  'b16': LessonGuide(
    'Like a driving test: you practised each move, now drive the whole circuit.',
    [
      ('Project', 'A task that produces a whole piece.'),
      ('Demo', 'A draft you can hear from start to end.'),
      ('Deadline', 'The deadline.'),
    ],
    ['Done beats perfect.', 'Build from drums up; arrange and balance last.', 'Note one thing to improve next time.'],
  ),
  // ---------------- Nâng cao ----------------
  'a4': LessonGuide(
    'Subtractive means carving, like sculpture: start with a thick sound and cut what you don’t need.',
    [
      ('Oscillator', 'The source of the sound wave.'),
      ('Cutoff', 'Where the filter starts cutting.'),
      ('ADSR', 'Four stages: rise, fall, hold, release.'),
      ('LFO', 'A very slow wave that turns knobs for you.'),
    ],
    [
      'Order: oscillator → filter → envelope → LFO.',
      'Pluck: dies fast. Pad: rises slowly, sustains.',
      'Change one knob at a time and listen.',
    ],
  ),
  'a5': LessonGuide(
    'Recording is like photography: good light from the start means little editing later.',
    [
      ('Chop', 'Cutting a sample into pieces.'),
      ('Comping', 'Assembling the best parts of several takes.'),
      ('Tuning', 'Correcting vocal pitch.'),
      ('De-esser', 'A tool that tames harsh “s” sounds.'),
    ],
    [
      'A dead room and good mic distance matter more than an expensive mic.',
      'Record peaks around −12 to −6 dBFS.',
      'Record several takes, then comp.',
    ],
  ),
  'a6': LessonGuide(
    'Mixing is like tidying a room: sort first, big things first, decorate last.',
    [
      ('Session', 'The project you are working on.'),
      ('Gain staging', 'Keeping sensible levels at every stage.'),
      ('Reference track', 'A benchmark song to compare with.'),
      ('Bus', 'A channel gathering several tracks.'),
    ],
    ['Clean up and name tracks before mixing.', 'Level and pan first, effects later.', 'Compare with a reference at equal loudness.'],
  ),
  'a1': LessonGuide(
    'EQ is like the bass/treble knobs, but you choose exactly which area goes up or down.',
    [
      ('Filter', 'A filter that passes or blocks a range.'),
      ('High-pass', 'Cuts lows and lets highs through.'),
      ('Q', 'The width of the affected area.'),
      ('Masking', 'Two sounds in one range hide each other.'),
    ],
    [
      'Cut narrow, boost wide.',
      'Try cutting what masks before boosting what is masked.',
      'Adjust while hearing the whole song, not only solo.',
    ],
  ),
  'a2': LessonGuide(
    'A compressor is like someone who turns the volume down every time it jumps.',
    [
      ('Threshold', 'The level above which compression starts.'),
      ('Ratio', 'How hard it compresses.'),
      ('Attack / Release', 'How fast it grabs / lets go.'),
      ('Transient', 'The sharp hit at the start of a sound.'),
    ],
    [
      'Lower the threshold until the meter shows 3–6 dB reduction.',
      'Slow attack keeps the punch.',
      'Can’t hear a difference? Remove the compressor.',
    ],
  ),
  'a8': LessonGuide(
    'Saturation is like seasoning: a little enriches, too much turns harsh.',
    [
      ('Saturation', 'Deliberate light distortion that adds harmonics.'),
      ('Distortion', 'Heavy, obvious distortion.'),
      ('Drive', 'The knob that pushes the signal in for more distortion.'),
      ('Tape / Tube', 'Distortion modelled on tape / tubes.'),
    ],
    [
      'The added harmonics make bass audible on small speakers.',
      'Compare before and after at equal loudness.',
      'A little on many tracks rather than a lot on one.',
    ],
  ),
  'a7': LessonGuide(
    'Routing is plumbing: where each instrument’s sound flows before the speakers.',
    [
      ('Bus / Group', 'A channel that collects tracks to adjust together.'),
      ('Send', 'Sends a copy of the sound to another channel.'),
      ('Return', 'The channel receiving the copy, usually with reverb/delay.'),
      ('Pre / Post fader', 'Takes the signal before or after the volume fader.'),
    ],
    ['A bus adjusts a whole group at once.', 'Send/return lets many tracks share one reverb.', 'Keep return effects 100% wet.'],
  ),
  'a3': LessonGuide(
    'Reverb tells whether you are in a small room or a cathedral. Delay is an echo in the mountains.',
    [
      ('Reverb', 'The echo of a space.'),
      ('Delay', 'A repeating sound.'),
      ('Decay', 'How long the tail lasts.'),
      ('Wet / Dry', 'Processed / original.'),
    ],
    ['For distance: quieter, darker, more reverb.', 'Trim the reverb’s lows and highs to avoid mud.', 'Set delay from the BPM.'],
  ),
  'a12': LessonGuide(
    'Stereo is the stage before you: who is centre, who is at the sides, how wide it is.',
    [
      ('Pan', 'Left–right position.'),
      ('LCR', 'Placing only hard left, centre or hard right.'),
      ('Haas', 'Delaying one side a few ms to sound wide.'),
      ('Mono compatibility', 'Still fine when summed to mono.'),
    ],
    ['Low end and lead vocal in the middle.', 'Recording twice and panning sounds wide and safe.', 'Always press mono to check.'],
  ),
  'a10': LessonGuide(
    'A drum kit is a team: each has a range and a role, and nobody treads on another.',
    [
      ('Transient', 'The first hit of a drum sound.'),
      ('Drum bus', 'The channel collecting all drums.'),
      ('Glue', 'Light compression that glues hits.'),
      ('Parallel', 'Blending a heavily compressed copy with the original.'),
    ],
    ['Pick good sounds before processing.', 'Shape each drum, then the bus.', 'Keep the hit with slow attack.'],
  ),
  'a11': LessonGuide(
    'The vocal is the main character: clean it, keep it even, make it clear, then add space.',
    [
      ('Clean-up', 'Removing noise and loud breaths.'),
      ('De-esser', 'Reducing “s” sounds.'),
      ('Double', 'Singing it a second time on top.'),
      ('Adlib', 'Improvised interjections.'),
    ],
    [
      'Order: clean → subtractive EQ → compress → de-esser → reverb.',
      'Two gentle compressions sound more natural than one heavy one.',
      'Use automation so every word is clear.',
    ],
  ),
  'a9': LessonGuide(
    'Automation is like an assistant turning knobs at the right moment while the song plays.',
    [
      ('Automation', 'A drawn line that changes a knob over time.'),
      ('Build-up', 'The part that piles up tension before the climax.'),
      ('Riser', 'A sound that rises.'),
      ('Fill', 'A few drum notes announcing a new part.'),
    ],
    ['Almost any knob can be automated.', 'The build-up rises, the drop bursts.', 'A short gap before the drop works very well.'],
  ),
  'a13': LessonGuide(
    'Like a doctor’s visit: describe the symptom, find the sore spot, then prescribe.',
    [('Muddy', 'Mud in the low-mids.'), ('Harsh', 'Harsh, tiring.'), ('Clipper', 'A tool that trims sharp peaks.')],
    ['Find the culprit by muting before adding plugins.', 'Muddy: 200–500 Hz. Harsh: 2–5 kHz.', 'Fix the simplest way first.'],
  ),
  'a14': LessonGuide(
    'Like cooking a whole meal: you know each dish, now mind the order, timing and tasting before serving.',
    [
      ('Multitrack', 'Separate files for each instrument.'),
      ('Headroom', 'The room left under 0 dBFS.'),
      ('Recall', 'Reopening the mix to edit later.'),
    ],
    ['One purpose per mix pass.', 'Always compare before and after at equal loudness.', 'Limit revisions, then finalise.'],
  ),
  // ---------------- Rất nâng cao ----------------
  'e5': LessonGuide(
    'If the 7 chords of a key are your basic palette, this lesson shows how to borrow colours from another box at the right moment.',
    [
      ('Mode', 'A scale made by changing which note is “home”.'),
      ('Borrowed chord', 'A chord borrowed from the parallel key.'),
      ('Secondary dominant', 'A chord that temporarily leads into another.'),
      ('Voice leading', 'How each note moves to the next chord.'),
    ],
    ['One “strange” chord is enough to catch the ear.', 'Invert chords so notes move little.', 'Tension then release creates emotion.'],
  ),
  'e10': LessonGuide(
    '4/4 is walking. Odd meters and polyrhythm are walking while clapping a different cycle.',
    [
      ('Odd meter', 'A meter with an odd number of beats, like 7/8.'),
      ('Polyrhythm', 'Two beat divisions running at once.'),
      ('Triplet', 'Splitting a beat in 3.'),
      ('Dotted', 'A note lengthened by half.'),
    ],
    ['Count aloud in groups of 2 and 3.', '3 against 2 is the easiest polyrhythm.', 'Keep one thing steady for listeners to hold on to.'],
  ),
  'e4': LessonGuide(
    'Three ways to make new sounds: let one wave shake another (FM), flip through wave frames (wavetable), or shred sound into grains (granular).',
    [
      ('Carrier / Modulator', 'The wave you hear / the wave that distorts it.'),
      ('Wavetable', 'A sequence of waveforms to sweep through.'),
      ('Grain', 'A piece of sound a few tens of milliseconds long.'),
      ('Resampling', 'Bounce the sound and process it further like a sample.'),
    ],
    ['FM: bells, metal, aggressive bass.', 'Wavetable: moving sounds.', 'Layering: one job per layer.'],
  ),
  'e12': LessonGuide(
    'Modern bass has two floors: the bottom stays still and solid, the top can do anything.',
    [
      ('Sub', 'The lowest layer, usually a sine.'),
      ('Reese', 'Two detuned saws, rolling.'),
      ('Wobble', 'A “wah-wah” bass from an LFO opening and closing the filter.'),
      ('Formant', 'Resonant areas that make a sound seem to talk.'),
    ],
    [
      'Separate the sub and keep it mono.',
      'Distort and widen only the top layer.',
      'Resample then chop and rearrange for something unique.',
    ],
  ),
  'e9': LessonGuide(
    'Mixing makes the voice sound good. Vocal production decides what is sung, how many layers, and which comes in when.',
    [
      ('Comping', 'Assembling the best takes.'),
      ('Harmony', 'Parts singing different notes alongside the melody.'),
      ('Stack', 'Many vocal layers stacked.'),
      ('Vocal chop', 'Chopping a voice into an instrument.'),
    ],
    [
      'Emotion beats perfection.',
      'Tune lightly to stay natural, unless you want the effect.',
      'Make the chorus thicker than the verse with more layers.',
    ],
  ),
  'e8': LessonGuide(
    'Remixing is like renovating a house: keep what people recognise, rebuild the rest.',
    [
      ('Stem', 'A separate file for one group of sounds.'),
      ('Acapella', 'A voice without music.'),
      ('Warp', 'Stretching to fit the tempo.'),
      ('Bootleg', 'An unlicensed remix.'),
    ],
    ['Find tempo and key first.', 'Build new music around the vocal.', 'Releasing requires permission.'],
  ),
  'e11': LessonGuide(
    'A room is an invisible EQ: it boosts some sounds and removes others before they reach your ears.',
    [
      ('Monitor', 'Studio monitors.'),
      ('Room mode', 'Low frequencies the room piles up or cancels.'),
      ('Early reflections', 'Wall bounces arriving right after the direct sound.'),
      ('Bass trap', 'A bass absorber placed in a corner.'),
    ],
    [
      'Speakers and your head form an equilateral triangle.',
      'Treat the room before buying expensive speakers.',
      'Check on headphones you know well.',
    ],
  ),
  'e2': LessonGuide(
    'Ear and brain don’t measure sound like machines. Know where they are “fooled” and you mix better.',
    [
      ('Psychoacoustics', 'How the brain perceives sound.'),
      ('Fletcher–Munson', 'At low volume, lows and highs seem weaker.'),
      ('Mid / Side', 'The middle / the sides.'),
      ('Dynamic EQ', 'An EQ that acts only when that area crosses the threshold.'),
    ],
    [
      'Change listening volume to check the mix.',
      'One sound can hide another that is still playing.',
      'Choose the tool by the problem: constant or occasional.',
    ],
  ),
  'e3': LessonGuide(
    'The low end is a tiny room: kick and bass must take turns or split the space; they can’t both crowd in.',
    [
      ('Low-end', 'The song’s low region.'),
      ('Tune', 'Tuning kick/808 to the right note.'),
      ('Sidechain', 'One sound ducks when the other hits.'),
      ('Glide', 'An 808 note sliding to another.'),
    ],
    ['Decide who goes lower: kick or bass.', 'Keep the sub mono.', 'Check phase and listen on several speakers.'],
  ),
  'e7': LessonGuide(
    'Meters are like a car dashboard: they don’t drive for you, but warn when something is wrong.',
    [
      ('Spectrum analyzer', 'A graph of frequencies.'),
      ('LUFS', 'Loudness as the ear perceives it.'),
      ('True peak', 'The real peak at the speaker.'),
      ('Correlation', 'Tells whether stereo cancels when summed to mono.'),
    ],
    ['Ears decide, meters confirm.', 'Integrated LUFS measures the whole song.', 'Negative correlation for long means a phase problem.'],
  ),
  'e1': LessonGuide(
    'Mastering is the final polish: it can’t rescue a ruined dish, only present a good one better.',
    [
      ('Limiter', 'Stopping peaks so loudness can be raised.'),
      ('LUFS', 'The unit of perceived loudness.'),
      ('True peak', 'The real peak at the speaker.'),
      ('Dither', 'Tiny noise added when reducing bit depth.'),
    ],
    [
      'If the mix isn’t right, go back to it.',
      'Too loud and the streaming platform turns it down anyway.',
      'Leave about −1 dBTP of true peak.',
    ],
  ),
  'e6': LessonGuide(
    'Making good music is half. The other half is finishing it, keeping your rights and getting it to listeners.',
    [
      ('Split sheet', 'A document recording who owns what share of a song.'),
      ('Master / Publishing', 'Recording right / writing right.'),
      ('Distributor', 'A service that puts music on platforms.'),
      ('ISRC', 'A recording’s identifier code.'),
    ],
    ['Finishing regularly matters more than perfection.', 'Agree on shares as soon as you collaborate.', 'Keep stems and sample licences.'],
  ),
  'e13': LessonGuide(
    'Releasing is like opening a shop: good food isn’t enough, you need a licence, a sign and people who know about it.',
    [
      ('Single', 'A song released on its own.'),
      ('Distributor', 'A service that puts music on platforms.'),
      ('Instrumental', 'The version without vocals.'),
      ('Pitch', 'Pitching a song to playlists.'),
    ],
    ['Rights and paperwork done before uploading.', 'Upload 3–4 weeks early.', 'Promote both before and after release day.'],
  ),
};
