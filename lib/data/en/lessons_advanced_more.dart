import '../../models/course.dart';

/// Bài 7–12 của cấp Nâng cao.
const advancedMoreLessons = <Lesson>[
  // ================================================================
  Lesson(
    id: 'a7',
    title: 'Bus, Send & Routing',
    summary: 'Grouping into buses, shared effect channels, pre/post fader and the routing of a pro project.',
    minutes: 22,
    objectives: [
      'Use buses to process a group of instruments together',
      'Set up send/return channels for reverb and delay',
      'Understand pre-fader versus post-fader sends',
    ],
    theory: [
      H('What is routing?'),
      P(
        'Routing is the “plumbing diagram” deciding where sound goes in the mixer. A small project can send everything straight to the Master; a 40–80 channel one needs organising, or you get lost in a forest of faders.',
      ),
      H('Bus (Group)'),
      P(
        'A bus is a channel that receives several others. E.g. kick, snare, hi-hat, toms → Drum Bus. One fader then controls the whole kit, and a bus compressor “glues” the hits together.',
      ),
      Fig(
        BusFig(['Kick', 'Snare', 'Hi-hat', 'Tom'], bus: 'Drum Bus'),
        'Four drum channels feed the Drum Bus, which feeds the Master. Moving the bus fader adjusts the whole kit while keeping its internal balance.',
      ),
      TableBlock([
        ['Common buses', 'Contains', 'Suggested processing'],
        ['Drum Bus', 'Kick, snare, hat, perc', 'Gentle glue compressor, saturation'],
        ['Bass Bus', 'Sub, bass synth, 808', 'Shared EQ, mono below 120 Hz'],
        ['Music Bus', 'Piano, guitar, pad, synth', 'EQ to make room for vocals (a slight 2–4 kHz dip)'],
        ['Vocal Bus', 'Lead, double, harmony, adlib', 'Shared compressor and de-esser'],
      ]),
      H('Send / return (effect channels)'),
      P(
        'Instead of a reverb on every channel (insert), make ONE reverb channel (a return/aux) at 100% wet, and send some signal from each channel to it. The higher the send, the “further away” the instrument.',
      ),
      Fig(
        BusFig(['Vocal', 'Snare', 'Piano'], bus: 'Source channel (dry)', send: 'Return: Reverb'),
        'Solid line: the dry signal. Dashed: the amount sent to reverb. All three instruments share a “room” → a glued mix with little CPU.',
      ),
      Bullets([
        'On the return channel: set the reverb/delay plugin to Mix = 100% wet.',
        'You can EQ the return: cut lows under 200–300 Hz and tame highs above 8 kHz so the reverb doesn’t muddy the mix.',
        'Usually 2–4 returns: short reverb (room), long reverb (hall/plate), 1/4 delay, dotted 1/8 delay.',
      ]),
      H('Pre-fader and post-fader'),
      TableBlock([
        ['Send type', 'Send level follows the fader?', 'Use for'],
        ['Post-fader (default)', 'Yes — pull the fader down and the reverb drops too', 'Reverb and delay in the mix'],
        ['Pre-fader', 'No — it still sends fully with the fader at zero', 'Headphone mixes for singers, “reverb only” effects'],
      ]),
      Tip(
        'A fun effect: use a pre-fader send and pull the source fader to zero — only the “ghostly” reverb remains, great for intros/outros.',
      ),
      H('A tidy project layout'),
      Fig(
        FlowFig(
          ['Instrument channels', 'Group buses', 'Mix Bus', 'Master'],
          notes: ['30–80 channels', 'Drums, Bass, Music, Vocal', 'light processing of the whole song', 'final output'],
        ),
        'A pyramid: many channels → a few buses → one mix bus → Master.',
      ),
      Bullets([
        'Colour code: drums red, bass orange, harmony green, vocals blue, FX purple.',
        'Short names: “KICK”, “SNR”, “VOX LEAD”, “VERB HALL”.',
        'Save this routing as a template so you don’t rebuild it every song.',
      ]),
      Warn(
        'Feedback loop: if channel A sends to B and B sends back to A, the sound amplifies itself endlessly — very dangerous for ears and speakers. Keep the volume low when trying new routing.',
      ),
    ],
    practice: [
      PracticeTask(
        title: 'Build a routing template',
        goal: 'Make a template project with buses and returns for every future song.',
        steps: [
          'In your DAW, make 4 buses: Drums, Bass, Music, Vocal.',
          'Make 2 returns: Reverb (plate, 1.8 s decay) and Delay (dotted 1/8).',
          'Cut lows under 250 Hz on both returns.',
          'Colour, name and save as a template.',
        ],
        checkpoint: 'Opening the template gives you buses and returns; just make music.',
      ),
      PracticeTask(
        title: 'One reverb for the whole beat',
        goal: 'Compare insert reverb with send reverb.',
        toolId: 'sequencer',
        steps: [
          'Open Beat Studio and open the FX panel.',
          'Adjust lead reverb and chord reverb — these are send amounts into one shared reverb.',
          'Try lots of reverb on chords and little on the lead: the lead sounds close, the chords move back.',
        ],
        checkpoint: 'You have created depth: lead in front, chords behind.',
      ),
    ],
    quiz: [
      QuizQuestion(
        'The main benefit of a drum bus?',
        ['Raises the tempo', 'Controlling and processing the whole kit together', 'Writing patterns for you', 'Turns off the hi-hat'],
        1,
        'A bus groups channels for shared level and processing.',
      ),
      QuizQuestion(
        'What Mix setting should a reverb on a return use?',
        ['0% wet', '50%', '100% wet', 'It depends, always 30%'],
        2,
        'The amount is set by the send, so the return stays 100% wet.',
      ),
      QuizQuestion(
        'How does a pre-fader send differ from post-fader?',
        ['Pre-fader ignores the channel fader position', 'Pre-fader is louder', 'Post-fader is mono', 'No difference'],
        0,
        'Pre-fader sends before the fader, so moving it doesn’t change the send.',
      ),
      QuizQuestion(
        'Why cut lows on a reverb channel?',
        ['So reverb doesn’t muddy the low end', 'To make reverb louder', 'Because reverb has no lows', 'To save CPU'],
        0,
        'Low-frequency reverb makes the mix boomy and muddy.',
      ),
      QuizQuestion(
        'A sends to B and B sends back to A. What happens?',
        ['Clearer sound', 'A dangerous feedback loop', 'Wider stereo', 'Nothing'],
        1,
        'Feedback amplifies itself and can harm ears and speakers.',
      ),
    ],
  ),
  // ================================================================
  Lesson(
    id: 'a8',
    title: 'Saturation & Distortion',
    summary:
        'Harmonics, the types of saturation (tape, tube, transistor, bitcrush) and how to use them for warmth, thickness and presence.',
    minutes: 22,
    objectives: [
      'Understand how saturation makes harmonics',
      'Tell soft saturation from hard distortion',
      'Use saturation to make bass audible on small speakers and vocals stand out',
    ],
    theory: [
      H('What is saturation?'),
      P(
        'When you push an analog device (tape, tube, transistor) too hard, the wave peaks get “rounded off”. That bending adds new frequencies — harmonics — making the sound warmer, thicker and louder without raising the peak.',
      ),
      Fig(
        ShaperFig(drive: 3),
        'Left: input→output curve. Dashed is “clean”; the soft curve (tape/tube) rounds gradually; the hard one chops flat. Right: a sine after each.',
      ),
      H('Even and odd harmonics'),
      Fig(
        HarmonicsFig([1, 0.35, 0.05, 0.18, 0.03, 0.09, 0.02, 0.05], title: 'Tube: lots of even harmonics (2f, 4f…)'),
        'Even harmonics are octaves and octave+fifths above the note → warm, “sweet”, consonant.',
      ),
      Fig(
        HarmonicsFig([1, 0.03, 0.33, 0.02, 0.2, 0.02, 0.14, 0.01], title: 'Hard clip / transistor: mostly odd harmonics'),
        'Odd harmonics sound harsher, “edgy”, more aggressive — good for rock guitar and dubstep bass.',
      ),
      H('Types of saturation'),
      TableBlock([
        ['Type', 'Character', 'Use for'],
        ['Tape', 'Warm, smooth, rounds transients, slightly softens highs', 'Mix bus, drums, a “vintage” whole song'],
        ['Tube', 'Warm, thick, even harmonics', 'Vocal, bass, synth'],
        ['Transistor / Console', 'Clear, forceful, a bit harsh', 'Drums, guitar'],
        ['Distortion / Fuzz', 'Heavy distortion, lots of harmonics', 'Rock guitar, ferocious bass'],
        ['Bitcrusher', 'Reducing bits/sample rate → “game”, digital crunch', 'Lo-fi and chiptune effects'],
      ]),
      H('Practical uses'),
      Bullets([
        '808/sub audible on phones: saturation adds harmonics at 100–400 Hz and the brain “infers” the root note (missing fundamental).',
        'A vocal that cuts through a dense mix: a little saturation instead of boosting highs.',
        'Punchier drums: tape saturation on the drum bus trims peaks and raises average level.',
        'A too “digitally clean” pad: add tape for a bit of warmth and movement.',
      ]),
      Fig(
        SpectrumFig([('Original sub (phones can’t play it)', 30, 60), ('Harmonics created by saturation', 90, 400)], bands: true),
        'Saturation adds harmonics above the sub → small speakers still “hear” the bass.',
      ),
      H('The usual knobs'),
      Bullets([
        'Drive: how hard you push — higher means more distortion.',
        'Mix (dry/wet): blends clean with distorted — a safe way to keep saturation “subtle”.',
        'Output: compensates level (saturation sounds louder → easily mistaken for better).',
        'Tone/Filter: trims harsh highs after distortion.',
      ]),
      Warn('Always compare at matched loudness (bypass with compensated output). Ears always prefer louder — don’t be fooled.'),
      Tip(
        'Parallel saturation: send bass to a heavily distorted channel, cut below 200 Hz there, then blend it in quietly. The sub stays clean, with “teeth” above.',
      ),
    ],
    practice: [
      PracticeTask(
        title: 'Hear harmonics',
        goal: 'Tell waveforms apart by their harmonics.',
        toolId: 'synth',
        steps: [
          'In Synth Lab play a note with a sine wave (no harmonics).',
          'Switch to triangle, square, saw — increasingly rich in harmonics.',
          'Describe them: round, soft, hollow, bright…',
        ],
        checkpoint: 'You connect “many harmonics” with “bright/harsh”.',
      ),
      PracticeTask(
        title: 'Make an 808 audible on a phone',
        goal: 'Use saturation on bass.',
        steps: [
          'In your DAW make an 808/sub sine on F1.',
          'Listen on phone or laptop speakers: almost inaudible.',
          'Add saturation (tube/tape) and raise drive until you hear it on small speakers.',
          'Compensate output and compare bypass at equal loudness.',
        ],
        checkpoint: 'The 808 is audible on small speakers and the sub is still full on headphones.',
      ),
    ],
    quiz: [
      QuizQuestion(
        'What does saturation do to sound?',
        ['Removes harmonics', 'Adds harmonics by bending the wave peaks', 'Changes tempo', 'Raises the sample rate'],
        1,
        'Bending the transfer curve creates new frequencies.',
      ),
      QuizQuestion(
        'Even harmonics usually sound?',
        ['Harsh, piercing', 'Warm, consonant', 'Inaudible', 'Like noise'],
        1,
        'Even harmonics are octaves and consonant intervals.',
      ),
      QuizQuestion(
        'Why does saturation make an 808 audible on small speakers?',
        [
          'It boosts the sub',
          'It creates higher harmonics that small speakers can play',
          'It changes the 808’s key',
          'It makes the 808 stereo',
        ],
        1,
        'The brain infers the root note from the harmonics (missing fundamental).',
      ),
      QuizQuestion(
        'What kind of sound does a bitcrusher make?',
        ['Warm vintage', 'Digital crunch, old-game style', 'Long reverb', 'Wide stereo'],
        1,
        'Reducing bit depth/sample rate → digital lo-fi.',
      ),
      QuizQuestion(
        'What matters when toggling saturation to compare?',
        ['The “on” version is always better', 'Match the loudness of both', 'Take headphones off', 'Listen at maximum volume'],
        1,
        'Louder always seems better — compensate the output.',
      ),
    ],
  ),
  // ================================================================
  Lesson(
    id: 'a9',
    title: 'Automation & transitions',
    summary: 'Draw automation for volume, filters and effects; build-ups, risers, drops, fills and pro transition techniques.',
    minutes: 24,
    objectives: [
      'Draw and edit automation for any parameter',
      'Build effective build-ups with filter, riser and drum rolls',
      'Use 5 transition techniques so the song doesn’t “break”',
    ],
    theory: [
      H('What is automation?'),
      P(
        'Automation records how a knob changes over time. Instead of turning it on every playback, you “draw” its path and the DAW turns it for you. Nearly any parameter can be automated: volume, pan, cutoff, reverb, even tempo.',
      ),
      Fig(
        AutoFig([(0, 0.15), (0.5, 0.15), (0.95, 0.95), (1, 0.95)], param: 'Low-pass cutoff', sections: ['Verse', 'Build-up', 'Drop']),
        'The classic: a filter opening during the build-up so the sound “bursts” bright at the drop.',
      ),
      H('Common automation types'),
      TableBlock([
        ['Parameter', 'What it does', 'Examples'],
        ['Volume', 'Bring a part forward or back', 'Volume ride vocal, fade in/out'],
        ['Filter cutoff', 'Open/close brightness', 'Build-ups, “through the wall” intros'],
        ['Send reverb/delay', 'Create reverb tails at line ends', 'Delay throw on the last word of a line'],
        ['Pan', 'Left–right movement', 'Sweeps, percussion flying around'],
        ['Pitch', 'Pitch slides up/down', 'Riser, “tape stop”'],
        ['Synth parameters', 'Moving tone colour', 'Wavetable position, resonance'],
      ]),
      H('Build-up: gathering energy'),
      Fig(
        EnergyFig([('Breakdown', 8, 2), ('Build-up', 8, 4), ('Drop', 16, 5), ('Verse', 16, 3)]),
        'A build-up is usually 4–8 bars with rising energy, then “released” at the drop.',
      ),
      Bullets([
        'A low-pass opening up, or a high-pass rising to remove the bass → a sense of lift.',
        'Riser/white-noise sweep rising in level and pitch.',
        'Drum roll: snare 1/4 → 1/8 → 1/16 → 1/32.',
        'Last bar: cut all drums and bass (a one-beat gap) right before the drop — silence makes the drop hit harder.',
      ]),
      Fig(
        GridFig([
          GridRow('Bar 1', 'x...x...x...x...'),
          GridRow('Bar 2', 'x.x.x.x.x.x.x.x.'),
          GridRow('Bar 3', 'xxxxxxxxxxxxxxxx'),
          GridRow('Bar 4', 'xxxxxxxxxxxx....'),
        ]),
        'A snare roll over 4 bars: density doubles each bar, the last one stops early, leaving a gap before the drop.',
      ),
      H('5 transition techniques'),
      Bullets([
        'Drum fill: a burst of drums in the last bar announcing the new part.',
        'Riser & downlifter: riser before a strong part, downlifter (falling slide) after it.',
        'Reverse cymbal/reverse reverb: a sound “sucking in” just before beat 1.',
        'Impact/crash on beat 1 of the new part: a clear marker.',
        'Stop/break: cut everything for half a beat to a beat.',
      ], numbered: true),
      H('Delay throw: subtle automation'),
      P(
        'Only open the delay send on the last word of a line (push the send up for a beat, then back to 0). That word echoes into the gap between lines without cluttering the others.',
      ),
      Fig(
        AutoFig([(0, 0), (0.7, 0), (0.72, 0.85), (0.85, 0.85), (0.87, 0), (1, 0)], param: 'Send → Delay'),
        'The delay send opens only on the last word (“…baby”) then closes.',
      ),
      Tip('Draw automation as curves rather than straight lines: ears hear loudness logarithmically, so curved fades sound natural.'),
      Warn(
        'Remember to reset the value at the start of the next part. A common error: the filter closed during the build-up and never reopened, leaving the whole drop dull.',
      ),
    ],
    practice: [
      PracticeTask(
        title: 'A build-up in Beat Studio',
        goal: 'Make a complete build-up with automation.',
        toolId: 'sequencer',
        steps: [
          'Switch to Song mode and add sections: Verse – Build-up – Drop.',
          'Build-up section: choose the “Open filter” automation and turn on Riser.',
          'Drop section: use the busier pattern B, automation “None”.',
          'Play the whole song and adjust the build-up length (4 or 8 bars).',
        ],
        checkpoint: 'The drop clearly “bursts” after the build-up.',
      ),
      PracticeTask(
        title: 'Plan your transitions',
        goal: 'Choose a transition technique for each join.',
        toolId: 'arrange',
        steps: [
          'Open the Song structure tool and pick a template.',
          'For each join between two sections, note a technique (fill, riser, stop, impact…).',
          'Don’t repeat one technique more than twice in a row.',
        ],
        checkpoint: 'A structure with varied, planned transitions.',
      ),
    ],
    quiz: [
      QuizQuestion(
        'What is automation?',
        ['Writing chords automatically', 'Recording how a parameter changes over time', 'Mixing the song by itself', 'Changes tempo'],
        1,
        'Automation “draws” a knob’s path.',
      ),
      QuizQuestion(
        'The classic build-up technique?',
        ['Opening filter + snare roll', 'Muting everything for 8 bars', 'Slowing the tempo', 'Panning hard left'],
        0,
        'Opening filter, riser and drum roll build energy.',
      ),
      QuizQuestion(
        'What is a delay throw?',
        [
          'Delay on for the whole song',
          'Opening the delay send only on the last word of a line',
          'Throwing the microphone',
          'Reverse delay',
        ],
        1,
        'Only one word echoes.',
      ),
      QuizQuestion(
        'Why does a gap right before the drop work?',
        ['It saves CPU', 'The contrast makes the drop hit harder', 'So the singer can breathe', 'It is required by law'],
        1,
        'Silence builds anticipation and contrast.',
      ),
      QuizQuestion(
        'A common filter automation mistake?',
        ['Opening the filter too fast', 'Forgetting to reopen it in the next section', 'Using a low-pass', 'Drawing curves'],
        1,
        'Return parameters to the right value in the next part.',
      ),
    ],
  ),
  // ================================================================
  Lesson(
    id: 'a10',
    title: 'Deep drum mixing',
    summary: 'EQ, compression, transients, drum bus and parallel compression for kick, snare, hi-hat.',
    minutes: 25,
    objectives: [
      'Know the key frequency areas of kick, snare, hi-hat',
      'Use compressor and transient shaper for punch',
      'Build a drum bus with glue and parallel compression',
    ],
    theory: [
      H('Drum frequency map'),
      Fig(
        SpectrumFig([
          ('Kick: sub & body', 40, 120),
          ('Kick: “click”', 2500, 5000),
          ('Snare: body', 150, 250),
          ('Snare: “crack”', 2000, 5000),
          ('Snare: wires', 5000, 10000),
          ('Hi-hat', 6000, 16000),
        ]),
        'Each drum has two “faces”: the low part (body, weight) and the high part (definition, accent).',
      ),
      TableBlock([
        ['Drum', 'Boost for', 'Cut to fix'],
        ['Kick', '50–80 Hz: weight; 2–5 kHz: clear click', '250–500 Hz: “cardboard” sound'],
        ['Snare', '150–250 Hz: thick body; 3–5 kHz: crack', '400–800 Hz: “boxy”, annoying ring'],
        ['Hi-hat', '8–12 kHz: brightness', 'Below 300–500 Hz (high-pass)'],
        ['Tom', '80–200 Hz: body', '300–600 Hz: mud'],
      ]),
      Fig(
        EqFig([
          EqBand(EqType.highPass, 30, q: 0.7, label: 'HPF 30'),
          EqBand(EqType.bell, 60, gain: 3, q: 1.2, label: 'Weight'),
          EqBand(EqType.bell, 350, gain: -5, q: 1.5, label: 'Less “cardboard”'),
          EqBand(EqType.bell, 3500, gain: 3, q: 1.2, label: 'Click'),
        ]),
        'Typical kick EQ: two “peaks” (low and click) and a “valley” between.',
      ),
      H('Transient – the first hit'),
      P(
        'The transient is the very short start of a drum — the “smack”. The body/tail (sustain) follows. Their ratio decides whether drums hit hard or soft.',
      ),
      Bullets([
        'Transient shaper: Attack knob (more/less smack), Sustain knob (longer/shorter tail).',
        'Compressor with slow attack (10–30 ms): lets the transient through before compressing → punchier.',
        'Fast attack (< 1 ms): clips the transient → softer, further back.',
      ]),
      Fig(
        AdsrFig(attack: 0.002, decay: 0.12, sustain: 0.15, release: 0.15),
        'The shape of a drum hit: sharp transient, short body. A slow-attack compressor keeps the spike.',
      ),
      H('Compressing each drum'),
      Fig(
        CompFig(threshold: -18, ratio: 4),
        'Snare: ratio 3–5:1, attack 10–20 ms, release in time (100–200 ms), 3–6 dB reduction. Kick: similar but usually lighter.',
      ),
      H('Drum Bus: glue & parallel'),
      Fig(
        BusFig(['Kick', 'Snare', 'Hats', 'Perc'], bus: 'Drum Bus (glue)', send: 'Parallel: crush'),
        'Gentle drum-bus compression (2:1, 1–3 dB) glues the hits. Add a parallel channel crushed hard (10–15 dB) blended low → thick and powerful.',
      ),
      Bullets([
        'Glue compressor: attack 10–30 ms, auto or tempo-based release, 2:1.',
        'Parallel: fast attack and release, ratio 8:1+, optionally saturation, blended 10–30%.',
        'Usually send kick, snare and toms to parallel; little hi-hat (it gets harsh).',
      ]),
      H('Arranging drum space'),
      Fig(
        PanFig([
          ('Kick', 0, 0.15),
          ('Snare', 0, 0.25),
          ('Hi-hat', 0.35, 0.4),
          ('High tom', 0.45, 0.45),
          ('Low tom', -0.45, 0.45),
          ('Overhead/Crash', -0.6, 0.7),
        ]),
        'Kick and snare in the middle; hi-hat, toms and cymbals spread as in front of a real kit (audience or drummer view — pick one and stick to it).',
      ),
      Warn(
        'Reverb on the kick nearly always muddies the low end. If you want space on a kick, use a very short reverb and cut the lows on the reverb channel.',
      ),
    ],
    practice: [
      PracticeTask(
        title: 'Train your ear on drum ranges',
        goal: 'Recognise the important frequency areas.',
        toolId: 'eq_trainer',
        steps: [
          'Open EQ ear training.',
          'Focus on the low bands (60–250 Hz) and highs (2–8 kHz).',
          'Do 10 rounds and note which ranges you confuse.',
        ],
        checkpoint: 'Get at least 6/10 right.',
      ),
      PracticeTask(
        title: 'Hear what a compressor does',
        goal: 'Understand how slow and fast attack affect transients.',
        toolId: 'compressor',
        steps: [
          'Open Compressor Lab and choose the drum signal.',
          'Set the fastest attack, listen before/after.',
          'Set a slow attack (20–30 ms) and listen again.',
          'Write down: which makes the drums hit harder?',
        ],
        checkpoint: 'You can explain why slow attack keeps the smack.',
      ),
    ],
    quiz: [
      QuizQuestion(
        'A kick’s “cardboard” sound usually lives at?',
        ['20–40 Hz', '250–500 Hz', '8–12 kHz', '15 kHz'],
        1,
        'Cut a little at 250–500 Hz for a cleaner kick.',
      ),
      QuizQuestion(
        'A slow-attack compressor makes drums?',
        ['Softer', 'Punchier because the transient gets through', 'Lose all bass', 'Out of phase'],
        1,
        'Slow attack lets the hit pass before compressing.',
      ),
      QuizQuestion(
        'The purpose of glue compression on a drum bus?',
        ['Making drums very loud', 'Helping the hits stick together', 'Changes tempo', 'Adds reverb'],
        1,
        'Gentle bus compression makes them feel like one.',
      ),
      QuizQuestion(
        'How is hi-hat usually treated?',
        ['Boost 60 Hz', 'High-pass the lows', 'Heavy parallel compression', 'Centre mono with long reverb'],
        1,
        'Hi-hats need no lows; cut them for a clean mix.',
      ),
      QuizQuestion(
        'How much parallel compression is usually blended?',
        ['100%', 'About 10–30%', '0%', 'Exactly 50%'],
        1,
        'Blend a little for thickness while staying natural.',
      ),
    ],
  ),
  // ================================================================
  Lesson(
    id: 'a11',
    title: 'Deep vocal mixing',
    summary: 'A step-by-step vocal chain: EQ, serial compression, de-esser, space, doubles/harmonies and automation.',
    minutes: 28,
    objectives: [
      'Build a vocal chain in the right order',
      'Use two serial compressors and a de-esser properly',
      'Place the vocal in space and handle backing vocals and adlibs',
    ],
    theory: [
      H('The vocal is the “star” of the song'),
      P(
        'Ordinary listeners hear the vocal first. The goal: clear words, steady level, sitting “on top” of the beat yet still part of it. Every process serves that goal.',
      ),
      Fig(
        FlowFig(['Clean-up', 'EQ cut', 'Comp 1', 'De-esser', 'Comp 2', 'EQ colour', 'Saturation', 'Send: Verb/Delay']),
        'A typical vocal chain. Fix problems first, control dynamics, then colour and place in space.',
      ),
      H('1. Clean-up'),
      Bullets([
        'Cut silences and over-loud breaths (lower by 6–10 dB rather than delete, to stay natural).',
        'Gently correct pitch (tuning) if needed.',
        'Gain staging: even out phrases with clip gain before compressing.',
      ]),
      H('2. Subtractive EQ'),
      Fig(
        EqFig([
          EqBand(EqType.highPass, 90, q: 0.7, label: 'HPF 80–100'),
          EqBand(EqType.bell, 300, gain: -3, q: 1.4, label: 'Less mud'),
          EqBand(EqType.bell, 3000, gain: 2.5, q: 1, label: 'Clear words'),
          EqBand(EqType.highShelf, 10000, gain: 3, q: 0.7, label: 'Air'),
        ]),
        'Vocal EQ summed up: high-pass to remove rumble, a slight mud cut, a gentle boost for clarity and “air”. The numbers are only starting points — listen.',
      ),
      H('3. Two serial compressors'),
      P('Instead of one compressor doing 10 dB (easy to “choke”), use two doing 3–5 dB each with different jobs.'),
      TableBlock([
        ['', 'Compressor 1', 'Compressor 2'],
        ['Role', 'Catches unusually loud peaks', 'Evens out, adds colour'],
        ['Type', 'Fast (FET, 1176 style)', 'Smooth (opto, LA-2A style)'],
        ['Attack', 'Fast', 'Medium/slow'],
        ['Reduction', '3–5 dB on peaks', '2–4 dB constantly'],
      ]),
      Fig(DynFig(threshold: 0.45, ratio: 4), 'Result: quiet lines stay clear and loud lines don’t “shout” in your ear.'),
      H('4. De-esser'),
      P(
        '“S”, “sh” and “ch” are piercing at 5–9 kHz, more so after compression and air boost. A de-esser is a compressor that reacts only there.',
      ),
      Fig(
        EqFig([EqBand(EqType.bell, 7000, gain: -6, q: 2, label: 'De-ess ~7 kHz (only when there is “s”)')]),
        'The de-esser reduces 5–9 kHz only during sibilance and leaves the rest alone.',
      ),
      H('5. Space'),
      Bullets([
        'Short–medium plate (1–1.8 s), 20–40 ms pre-delay so words don’t smear.',
        '1/4 or dotted 1/8 delay, very quiet — the vocal sounds “expensive” without obvious delay.',
        'EQ on the reverb channel: cut below 300 Hz and above 8 kHz.',
        'Sidechain the reverb from the vocal (ducking): it shrinks while singing and blooms in the gaps.',
      ]),
      Fig(EchoFig(reverb: true), 'Pre-delay separates words from the tail → clear lyrics with space.'),
      H('6. Double, harmony, adlib'),
      Fig(
        PanFig([
          ('Lead', 0, 0.05),
          ('Double L', -0.4, 0.3),
          ('Double R', 0.4, 0.3),
          ('Harmony', -0.7, 0.6),
          ('Harmony', 0.7, 0.6),
          ('Adlib', 0.25, 0.75),
        ]),
        'Lead in the middle, closest. Doubles quieter and slightly panned; harmonies wider and further; adlibs deep with lots of reverb/delay.',
      ),
      Bullets([
        'Double: sing it again exactly, 6–10 dB under the lead, higher high-pass.',
        'Harmony: sing thirds/fifths, compress hard and de-ess more than the lead.',
        'Adlibs: extra shouts (“yeah”, “oh”), panned to the sides, lots of effects.',
      ]),
      H('7. Automation'),
      P(
        'Last and most important: automate volume line by line, word by word so the vocal always sits right on the beat. This separates amateur from pro vocal mixes.',
      ),
      Tip('Mix vocals quietly: if every word is still clear at whisper level, the vocal is loud enough.'),
    ],
    practice: [
      PracticeTask(
        title: 'A 7-step vocal chain',
        goal: 'Practise the whole process on a recording.',
        steps: [
          'Choose a vocal (your own or a free acapella).',
          'Go in order: clean-up → subtractive EQ → comp 1 → de-esser → comp 2 → colour EQ → reverb/delay sends.',
          'After each step, bypass to hear the difference (matched loudness).',
          'Draw volume automation for at least 8 lines.',
        ],
        checkpoint: 'The vocal is clear, even, not sibilant, with space.',
      ),
      PracticeTask(
        title: 'Run the mix checklist',
        goal: 'Judge your vocal mix against the list.',
        toolId: 'checklist',
        steps: ['Open the Pre-release checklist.', 'Tick the vocal-related items.', 'Fix the ones that fail.'],
        checkpoint: 'Every vocal item on the checklist passes.',
      ),
    ],
    quiz: [
      QuizQuestion(
        'Why use two serial compressors?',
        [
          'To get twice as loud',
          'Each compresses a little with a different job → more natural',
          'It is a required standard',
          'To save CPU',
        ],
        1,
        'Splitting the work avoids choking the sound.',
      ),
      QuizQuestion(
        'Which range does a de-esser treat?',
        ['50–100 Hz', '300–500 Hz', '5–9 kHz', '15–20 kHz'],
        2,
        'Sibilant “s” and “sh” sit at 5–9 kHz.',
      ),
      QuizQuestion(
        'What does vocal reverb pre-delay do?',
        ['Adds bass', 'Separates words from the tail for clarity', 'Creates stereo', 'Slowing the tempo'],
        1,
        'A short gap keeps words clear.',
      ),
      QuizQuestion(
        'A vocal double is usually?',
        ['Louder than the lead', 'Quieter than the lead, slightly panned', 'Mono centre, as loud as the lead', 'Only in the outro'],
        1,
        'The double supports the lead without overpowering it.',
      ),
      QuizQuestion(
        'Which step sets a pro vocal mix apart?',
        ['Using many plugins', 'Detailed line-by-line volume automation', 'Very long reverb', 'No EQ'],
        1,
        'Volume automation keeps the vocal in place.',
      ),
    ],
  ),
  // ================================================================
  Lesson(
    id: 'a12',
    title: 'Stereo, panning & width',
    summary: 'The stereo image, pan law, mono checks, widening (double, Haas, chorus) and phase traps.',
    minutes: 22,
    objectives: ['Build a balanced stereo image', 'Widen sounds while staying mono-safe', 'Find and fix phase problems'],
    theory: [
      H('The stereo image'),
      P(
        'With two speakers (or headphones) the brain builds a virtual “stage” from left to right. Equal level on both sides → heard in the middle (phantom centre). A level or time difference → heard off to one side.',
      ),
      Fig(
        PanFig([
          ('Kick + Bass', 0, 0.2),
          ('Vocal', 0, 0.05),
          ('Guitar 1', -0.9, 0.35),
          ('Guitar 2', 0.9, 0.35),
          ('Hat', 0.3, 0.5),
          ('Shaker', -0.35, 0.55),
          ('Pad (wide)', 0, 0.95),
        ]),
        'A balanced mix: low end and lead in the middle, instrument pairs spread symmetrically.',
      ),
      H('The LCR rule'),
      P(
        'Many engineers use “LCR”: only hard left – centre – hard right. It sounds extreme but gives a clear, wide mix. A softer version adds 30% and 60% positions.',
      ),
      H('Why keep the low end in the middle?'),
      Bullets([
        'Bass energy is large: splitting it equally keeps the mix balanced, not “leaning”.',
        'Vinyl, club systems and single Bluetooth speakers often sum bass to mono.',
        'Ears struggle to locate low frequencies, so panning bass gains nothing.',
      ]),
      Tip('On the bass bus: use “mono below 120 Hz” (or M/S EQ cutting the sides below 120 Hz).'),
      H('Widening a sound'),
      TableBlock([
        ['Technique', 'How', 'Mono-safe?'],
        ['Double tracking', 'Record twice, pan L/R', 'Very good'],
        ['Two different synths', 'Two similar presets, pan L/R', 'Good'],
        ['Chorus / Unison detune', 'Several slightly detuned copies', 'Fair (check)'],
        ['Haas (10–30 ms delay on one side)', 'Copy, delay one channel', 'Poor — combs easily in mono'],
        ['Stereo widener', 'Boost the side signal', 'Depends, easy to overdo'],
      ]),
      H('The phase trap: comb filtering'),
      P(
        'Adding a sound to a copy of itself delayed by a few milliseconds (what happens when you hear a Haas effect in mono) cancels some frequencies and boosts others — a comb-shaped spectrum. It sounds thin, “tubey”, metallic.',
      ),
      Fig(
        SinesFig([('Left channel', 3, 0.8, 0), ('Delayed right channel', 3, 0.8, 0.5)], sum: true),
        'Worst case: at some frequency the delayed copy is exactly inverted → the mono sum is 0.',
      ),
      Fig(
        EqFig([
          EqBand(EqType.notch, 500, q: 3),
          EqBand(EqType.notch, 1500, q: 3),
          EqBand(EqType.notch, 2500, q: 3),
          EqBand(EqType.notch, 3500, q: 3),
          EqBand(EqType.notch, 4500, q: 3),
        ]),
        'The “comb” spectrum from adding a signal to a 1 ms delayed copy: evenly spaced notches.',
      ),
      H('Mono check'),
      Bullets([
        'Press Mono on the master (or a utility plugin) several times while mixing.',
        'If an instrument vanishes or drops a lot in mono → there is a phase problem.',
        'Correlation meter: +1 = fully mono, 0 = very wide, negative = danger (out of phase).',
      ], numbered: true),
      Warn('A “super wide” headphone mix can lose the vocal or bass on a mono phone speaker. Always check mono before exporting.'),
    ],
    practice: [
      PracticeTask(
        title: 'Build a stereo stage',
        goal: 'Give every instrument a position.',
        steps: [
          'Open a project with at least 8 channels.',
          'Draw the “stage” on paper: who is left, right, centre, near, far.',
          'Pan according to the drawing and use reverb to push instruments back.',
          'Switch to mono and check nothing disappears.',
        ],
        checkpoint: 'A wide mix that is still complete in mono.',
      ),
      PracticeTask(
        title: 'Hear phase',
        goal: 'Feel phase cancellation.',
        steps: [
          'In your DAW, copy a bass track to a new track.',
          'Invert the copy’s phase — the sound disappears.',
          'Nudge the copy 1–5 ms late (without inverting) — hear the “tube” sound.',
        ],
        checkpoint: 'You recognise the “combed” tone of a phase problem.',
      ),
    ],
    quiz: [
      QuizQuestion(
        'Why is the low end usually mono/centred?',
        [
          'Because bass doesn’t matter',
          'Large energy, systems often sum it to mono, and ears can’t locate it',
          'Because the DAW forces it',
          'To save CPU',
        ],
        1,
        'Bass in the middle keeps things balanced and safe.',
      ),
      QuizQuestion(
        'The most mono-safe widening technique?',
        ['Haas 20 ms', 'Real double tracking, panned L/R', 'Inverting one channel', 'Widener at maximum'],
        1,
        'Two different takes don’t cancel in mono.',
      ),
      QuizQuestion(
        'A negative correlation meter means?',
        ['Perfect mono', 'Risk of phase inversion and lost sound in mono', 'Low volume', 'Slow tempo'],
        1,
        'Negative values signal phase problems.',
      ),
      QuizQuestion(
        'Comb filtering happens when?',
        ['Cutting with EQ', 'A signal is added to a copy of itself delayed by a few ms', 'Pan left', 'Raises the sample rate'],
        1,
        'Adding a delayed copy creates regular cancellation notches.',
      ),
      QuizQuestion(
        'What is LCR panning?',
        ['Using only hard left, centre, hard right', 'Automatic panning with an LFO', 'A type of reverb', 'A mic technique'],
        0,
        'Left – Center – Right.',
      ),
    ],
  ),
];
