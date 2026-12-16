# Production Academy 🎛️

Ứng dụng Flutter dạy **Music Production** bài bản — từ con số 0 đến trình độ chuyên nghiệp, có **lý thuyết**, **thực hành** (công cụ tương tác có âm thanh thật) và **kiểm tra**.

## Lộ trình (18 bài · 3 cấp độ)

| Cấp độ | Bài học |
|---|---|
| **1 · Cơ bản** | Nhập môn Music Production · Âm thanh hoạt động như thế nào · Làm quen DAW · Nhịp điệu & Lập trình trống · Lý thuyết âm nhạc cho Producer · Arrangement |
| **2 · Nâng cao** | EQ · Compression · Reverb, Delay & Modulation · Sound Design với synth subtractive · Sampling & Thu âm vocal · Quy trình Mixing chuyên nghiệp |
| **3 · Rất nâng cao** | Mastering & chuẩn Loudness (LUFS) · Psychoacoustics & kỹ thuật mix cao cấp (M/S, dynamic EQ, saturation) · Low-end chuyên sâu (kick, bass, 808) · FM / Wavetable / Granular · Hòa âm nâng cao (modes, hợp âm mượn, voice leading) · Sự nghiệp, workflow & phát hành |

Mỗi bài gồm:
- **Lý thuyết**: mục tiêu, nội dung có bảng, công thức, ví dụ, mẹo và lưu ý.
- **Thực hành**: bài tập từng bước — làm ngay trong app hoặc trên DAW, đánh dấu hoàn thành.
- **Kiểm tra**: quiz có giải thích, đạt ≥ 70% để hoàn thành. Mỗi cấp độ có thêm **bài thi tổng kết**.

## Phòng thực hành (âm thanh được tổng hợp ngay trong app, không cần file mẫu)

- **Drum Sequencer** 16 bước: BPM, swing, velocity, mute, preset House/Boom bap/Trap/Pop/Techno/Reggaeton/DnB.
- **Synth Lab**: oscillator (sine/triangle/saw/square), unison/detune, low-pass filter + resonance + filter envelope, ADSR; preset Sub bass, Pluck, Supersaw, Pad, Acid…
- **Luyện tai EQ**: đoán dải tần bị tăng/giảm (4/8/10 dải) trên pink noise, vòng trống hoặc hợp âm; vẽ đường cong Bell/HPF/LPF và nghe thử.
- **Compressor Lab**: đồ thị threshold/ratio/knee/makeup, mô phỏng attack/release theo thời gian, nghe trống trước/sau khi nén.
- **Hợp âm & Âm giai**: 11 âm giai/modes, hợp âm trong giọng (số La Mã, hợp âm 7), vòng hợp âm phổ biến, tự chọn hợp âm.
- **Piano & Tần số**, **Máy tính Tempo** (tap tempo, delay/reverb theo nốt), **dB & Loudness** (LUFS, chuẩn hóa streaming), **Bản đồ tần số** nhạc cụ.

Ngoài ra: **Từ điển** ~75 thuật ngữ có tìm kiếm, và màn hình **Tiến độ** (lưu cục bộ bằng `shared_preferences`).

## Giao diện (5 phong cách)

Clean Light · Paper Warm · Fresh Mint · Pastel Pop · Swiss Editorial (đều nền sáng) — đổi trong **Tiến độ → Giao diện** hoặc nút bảng màu ở trang chủ.
Token thiết kế nằm ở `lib/theme/app_style.dart`. Trên web có thể xem trước bằng URL: `?style=analog&screen=lesson`.

Font (đều hỗ trợ đầy đủ tiếng Việt, giấy phép SIL Open Font License, từ Google Fonts): Be Vietnam Pro, Space Grotesk, Lora, JetBrains Mono — đặt trong `assets/fonts/`.

## Chạy ứng dụng

```bash
flutter pub get
flutter run            # Android / iOS
flutter run -d chrome  # Web
flutter test           # Kiểm thử dữ liệu, âm thanh (DSP) và giao diện ở cả 5 style
AUDIO_SAMPLE_DIR=/tmp/wav flutter test test/audio_test.dart   # xuất file WAV mẫu để nghe thử
```

## Cấu trúc

```
lib/
  data/         Nội dung khóa học (level_basic/advanced/expert.dart) + từ điển
  models/       Level, Lesson, Block (lý thuyết), PracticeTask, QuizQuestion
  services/     dsp.dart (synth, trống, biquad EQ, WAV), audio_service, progress_service, music_theory
  tools/        9 công cụ thực hành + tool_registry
  screens/      Trang chủ, cấp độ, bài học, quiz, từ điển, tiến độ
  widgets/      Bàn phím piano, hiển thị khối lý thuyết
```

Thêm bài học mới: thêm một `Lesson(...)` vào file cấp độ tương ứng trong `lib/data/`. Một bài tập có thể mở công cụ trong app qua `toolId` (`sequencer`, `synth`, `eq_trainer`, `compressor`, `chords`, `piano`, `tempo`, `loudness`, `freq_chart`).
