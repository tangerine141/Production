import '../../models/course.dart';

/// Lộ trình học: thứ tự ở đây quyết định thứ tự bài trong app.
/// Mỗi chương dựa trên kiến thức của các chương trước nó.
const basicChapters = [
  Chapter('Getting started', 'Learn what the job is, what sound is and how music software works.', ['b1', 'b2', 'b13', 'b3']),
  Chapter('Rhythm', 'Make a drum beat with real “feel”.', ['b4', 'b12']),
  Chapter('Notes & harmony', 'From 12 notes to chords, bass, melody and lyrics.', ['b5', 'b14', 'b9', 'b10', 'b15']),
  Chapter('Finish a song', 'Choose sounds, arrange them into a song and balance the levels.', ['b8', 'b11', 'b6', 'b7', 'b16']),
];

const advancedChapters = [
  Chapter('Creating sounds', 'Design your own synth sounds and record clean vocals.', ['a4', 'a5']),
  Chapter('Core mixing tools', 'The process first, then EQ, compression and saturation.', ['a6', 'a1', 'a2', 'a8']),
  Chapter('Space & width', 'Signal routing, reverb and left – right.', ['a7', 'a3', 'a12']),
  Chapter('Applying it to real songs', 'Mix drums, mix vocals, fix problems, then the mixing project.', ['a10', 'a11', 'a9', 'a13', 'a14']),
];

const expertChapters = [
  Chapter('Advanced writing', 'More complex harmony and rhythm.', ['e5', 'e10']),
  Chapter('Advanced sound design', 'FM, wavetable, granular and modern bass.', ['e4', 'e12']),
  Chapter('Deep production', 'Vocals and remixing.', ['e9', 'e8']),
  Chapter('Expert listening & mixing', 'Your room, how your brain hears, and the low end.', ['e11', 'e2', 'e3']),
  Chapter('Finishing & releasing', 'Measure, master and get your music out.', ['e7', 'e1', 'e6', 'e13']),
];
