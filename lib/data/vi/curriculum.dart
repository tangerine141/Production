import '../../models/course.dart';

/// Lộ trình học: thứ tự ở đây quyết định thứ tự bài trong app.
/// Mỗi chương dựa trên kiến thức của các chương trước nó.
const basicChapters = [
  Chapter('Bắt đầu', 'Biết nghề này làm gì, âm thanh là gì và phần mềm làm nhạc ra sao.', ['b1', 'b2', 'b13', 'b3']),
  Chapter('Nhịp', 'Tự làm được một nhịp trống có “hồn”.', ['b4', 'b12']),
  Chapter('Nốt nhạc & hòa âm', 'Từ 12 nốt đến hợp âm, bass, giai điệu và lời.', ['b5', 'b14', 'b9', 'b10', 'b15']),
  Chapter('Hoàn thành một bài hát', 'Chọn âm thanh, xếp thành bài và cân âm lượng.', ['b8', 'b11', 'b6', 'b7', 'b16']),
];

const advancedChapters = [
  Chapter('Tạo âm thanh', 'Tự thiết kế tiếng synth và thu giọng hát cho sạch.', ['a4', 'a5']),
  Chapter('Công cụ mix cốt lõi', 'Quy trình trước, rồi EQ, nén và saturation.', ['a6', 'a1', 'a2', 'a8']),
  Chapter('Không gian & độ rộng', 'Đường đi tín hiệu, tiếng vang và trái – phải.', ['a7', 'a3', 'a12']),
  Chapter('Áp dụng vào bài thật', 'Mix trống, mix giọng, chữa lỗi rồi làm đồ án mix.', ['a10', 'a11', 'a9', 'a13', 'a14']),
];

const expertChapters = [
  Chapter('Sáng tác nâng cao', 'Hòa âm và nhịp phức tạp hơn.', ['e5', 'e10']),
  Chapter('Sound design nâng cao', 'FM, wavetable, granular và bass hiện đại.', ['e4', 'e12']),
  Chapter('Sản xuất chuyên sâu', 'Giọng hát và remix.', ['e9', 'e8']),
  Chapter('Nghe & mix đỉnh cao', 'Phòng nghe, tai nghe của não và dải trầm.', ['e11', 'e2', 'e3']),
  Chapter('Hoàn thiện & phát hành', 'Đo lường, master rồi đưa nhạc ra ngoài.', ['e7', 'e1', 'e6', 'e13']),
];
