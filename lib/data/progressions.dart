/// Vòng hợp âm gợi ý theo cảm xúc/thể loại. Bậc tính từ 0 (= I hoặc i).
class ProgressionIdea {
  final String name;
  final String mood;
  final List<int> degrees;
  final bool sevenths;
  const ProgressionIdea(this.name, this.mood, this.degrees, {this.sevenths = false});
}

const majorProgressions = [
  ProgressionIdea('Pop “4 hợp âm”', 'Vui, quen tai — hàng ngàn bản hit', [0, 4, 5, 3]),
  ProgressionIdea('Ballad cảm xúc', 'Da diết, bắt đầu từ hợp âm thứ', [5, 3, 0, 4]),
  ProgressionIdea('Royal road (V-pop/J-pop)', 'Lãng mạn, nhiều “màu” — rất hợp V-pop', [3, 4, 2, 5]),
  ProgressionIdea('Thập niên 50', 'Hoài cổ, ngọt ngào', [0, 5, 3, 4]),
  ProgressionIdea('Lofi / Neo-soul', 'Mơ màng, hợp âm 7 mềm mại', [3, 2, 1, 0], sevenths: true),
  ProgressionIdea('Jazz ii–V–I', 'Giải quyết kinh điển của jazz', [1, 4, 0, 0], sevenths: true),
  ProgressionIdea('Rock / Anthem', 'Mạnh mẽ, sáng', [0, 3, 4, 3]),
];

const minorProgressions = [
  ProgressionIdea('Epic / EDM', 'Hùng tráng, bay bổng — chuẩn drop EDM', [0, 5, 2, 6]),
  ProgressionIdea('Trap tối', 'U ám, tối giản — chỉ hai hợp âm', [0, 5]),
  ProgressionIdea('Buồn sâu lắng', 'Ballad thứ, kể chuyện', [0, 3, 6, 2]),
  ProgressionIdea('Lofi thứ', 'Chill, lặp thôi miên', [0, 3], sevenths: true),
  ProgressionIdea('Latin / Reggaeton', 'Nhảy múa, đậm chất Latin', [0, 6, 5, 6]),
  ProgressionIdea('Drum & Bass', 'Căng, hướng về phía trước', [0, 5, 3, 4]),
  ProgressionIdea('Dark Pop', 'Bí ẩn, hiện đại', [0, 2, 6, 5]),
];

/// Nhịp đánh hợp âm mẫu (16 bước).
const chordRhythms = [
  ('Ngân cả ô', 'x...............'),
  ('Mỗi phách', 'x...x...x...x...'),
  ('Off-beat (House)', '..x...x...x...x.'),
  ('Đảo phách', 'x..x..x...x..x..'),
  ('Charleston', 'x..x............'),
];
