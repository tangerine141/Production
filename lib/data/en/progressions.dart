import '../../models/progression.dart';

/// Vòng hợp âm gợi ý theo cảm xúc/thể loại.
const majorProgressions = [
  ProgressionIdea('Pop “4 chords”', 'Happy, familiar — thousands of hits', [0, 4, 5, 3]),
  ProgressionIdea('Emotional ballad', 'Wistful, starting on a minor chord', [5, 3, 0, 4]),
  ProgressionIdea('Royal road (V-pop/J-pop)', 'Romantic, colourful — great for V-pop', [3, 4, 2, 5]),
  ProgressionIdea('The 50s', 'Nostalgic, sweet', [0, 5, 3, 4]),
  ProgressionIdea('Lofi / Neo-soul', 'Dreamy, soft 7th chords', [3, 2, 1, 0], sevenths: true),
  ProgressionIdea('Jazz ii–V–I', 'The classic jazz resolution', [1, 4, 0, 0], sevenths: true),
  ProgressionIdea('Rock / Anthem', 'Strong, bright', [0, 3, 4, 3]),
];

const minorProgressions = [
  ProgressionIdea('Epic / EDM', 'Epic, soaring — a standard EDM drop', [0, 5, 2, 6]),
  ProgressionIdea('Dark trap', 'Gloomy, minimal — just two chords', [0, 5]),
  ProgressionIdea('Deep sadness', 'Minor ballad, storytelling', [0, 3, 6, 2]),
  ProgressionIdea('Minor lo-fi', 'Chill, hypnotic loop', [0, 3], sevenths: true),
  ProgressionIdea('Latin / Reggaeton', 'Danceable, very Latin', [0, 6, 5, 6]),
  ProgressionIdea('Drum & Bass', 'Tense, driving forward', [0, 5, 3, 4]),
  ProgressionIdea('Dark Pop', 'Mysterious, modern', [0, 2, 6, 5]),
];

/// Nhịp đánh hợp âm mẫu (16 bước).
const chordRhythms = [
  ('Held for the bar', 'x...............'),
  ('Every beat', 'x...x...x...x...'),
  ('Off-beat (House)', '..x...x...x...x.'),
  ('Syncopated', 'x..x..x...x..x..'),
  ('Charleston', 'x..x............'),
];
