import '../../services/dsp.dart';

// Tên ngắn cho các kênh trống — giúp viết pattern 16 bước gọn mắt.
const kick = DrumSound.kick;
const snare = DrumSound.snare;
const clap = DrumSound.clap;
const hat = DrumSound.closedHat;
const ohat = DrumSound.openHat;
const perc = DrumSound.perc;

// Giọng (nốt chủ âm).
const kC = 0, kDb = 1, kD = 2, kEb = 3, kE = 4, kF = 5, kFs = 6, kG = 7, kAb = 8, kA = 9, kBb = 10, kB = 11;

// Bậc hợp âm. Giọng trưởng: I ii iii IV V vi vii°; giọng thứ: i ii° III iv v VI VII.
const d1 = 0, d2 = 1, d3 = 2, d4 = 3, d5 = 4, d6 = 5, d7 = 6;
