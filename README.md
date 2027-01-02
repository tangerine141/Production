# Production Academy 🎛️

Ứng dụng Flutter dạy **Music Production** bài bản — từ con số 0 đến trình độ chuyên nghiệp, có **lý thuyết**, **thực hành** (công cụ tương tác có âm thanh thật) và **kiểm tra**. Có hai ngôn ngữ **Tiếng Việt** và **English**, đổi bằng nút `VI`/`EN` ở trang chủ hoặc trong màn Giao diện; tiến độ học dùng chung cho cả hai.

## Lộ trình (43 bài · 3 cấp độ)

Thứ tự bài nằm ở `lib/data/curriculum.dart`. Mỗi cấp kết thúc bằng một đồ án.

### 1 · Cơ bản

1. **Bắt đầu:** Nhập môn Music Production → Âm thanh: cao thấp, to nhỏ, âm sắc → Âm thanh trong máy tính → Làm quen DAW
2. **Nhịp:** Nhịp điệu & lập trình trống → Groove: Quantize, Swing & Humanize
3. **Nốt nhạc & hòa âm:** Nốt nhạc, quãng & âm giai → Hợp âm & vòng hợp âm → Bass & Bassline cho người mới → Viết giai điệu & Hook → Viết lời tiếng Việt cho giai điệu
4. **Hoàn thành một bài hát:** Sample, Loop & Thư viện âm thanh → Nhạc cụ ảo & Synth cơ bản → Arrangement: từ vòng lặp thành bài hát → Mixer, Gain & Đồng hồ mức → Đồ án 1: Beat đầu tiên từ A đến Z

### 2 · Nâng cao

1. **Tạo âm thanh:** Sound Design với Synth Subtractive → Sampling & Thu âm Vocal
2. **Công cụ mix cốt lõi:** Quy trình Mixing chuyên nghiệp → EQ – Cân bằng tần số → Compression – Kiểm soát động → Saturation & Distortion
3. **Không gian & độ rộng:** Bus, Send & Routing → Không gian: Reverb, Delay & Modulation → Stereo, Panning & Độ rộng
4. **Áp dụng vào bài thật:** Mix trống chuyên sâu → Mix vocal chuyên sâu → Automation & Chuyển đoạn → Cấp cứu bản mix: đục, chói, nhỏ, phẳng → Đồ án 2: Mix một bài từ đầu đến cuối

### 3 · Rất nâng cao

1. **Sáng tác nâng cao:** Hòa âm nâng cao & Sáng tác chuyên sâu → Nhịp nâng cao: Polyrhythm, Odd meter & Tempo
2. **Sound design nâng cao:** Sound Design nâng cao: FM, Wavetable, Granular → Sound design bass hiện đại: Reese, Growl, Wobble
3. **Sản xuất chuyên sâu:** Vocal Production nâng cao → Remix & Làm việc với Stems
4. **Nghe & mix đỉnh cao:** Âm học phòng & Monitoring → Psychoacoustics & Kỹ thuật mix cao cấp → Low-end chuyên sâu: Kick, Bass & 808
5. **Hoàn thiện & phát hành:** Đo lường & Phân tích âm thanh → Mastering & Chuẩn Loudness → Sự nghiệp, Workflow & Phát hành → Đồ án 3: Phát hành một single

Mỗi bài gồm:
- **Lý thuyết**: mục tiêu, “Hiểu nôm na”, từ mới, nội dung, “Ghi nhớ”; nội dung có bảng, công thức, ví dụ, mẹo và lưu ý, kèm **hình minh hoạ vẽ trong app** (theo giao diện sáng/tối):
  dạng sóng, phổ tần, đường cong EQ/filter, compressor, ADSR, phím đàn, lưới trống, piano roll, sơ đồ tín hiệu & bus, đồng hồ mức,
  sân khấu stereo, delay/reverb, bố cục bài, sidechain, hài âm, automation, saturation, đặt loa, đường đồng âm lượng…
  Nhiều hình **bấm “Nghe” được** (hợp âm, âm giai, nhịp trống, giai điệu, envelope, từng dạng sóng).
- **Thực hành**: bài tập từng bước — làm ngay trong app hoặc trên DAW, đánh dấu hoàn thành.
- **Kiểm tra**: quiz có giải thích, đạt ≥ 70% để hoàn thành. Mỗi cấp độ có thêm **bài thi tổng kết**.

## Phòng thực hành (âm thanh được tổng hợp ngay trong app, không cần file mẫu)

- **Beat Studio** – làm cả một bài từ đầu tới cuối:
  - **Trống** 16 bước (BPM, swing, velocity, mute) + **bassline** đi theo hợp âm (808 Sub, Pluck, Acid 303, Reese).
  - **Kênh hợp âm**: chọn giọng (12 nốt, trưởng/thứ, hợp âm 7), vòng 1–4 hợp âm (mỗi hợp âm 1 ô nhịp), 5 kiểu nhịp đánh, 4 tiếng (Keys, Pad, Pluck, Stab). **Gợi ý vòng hợp âm theo giọng** (Pop 4 hợp âm, Royal road, ii–V–I, Epic, Trap tối, Lofi…) – nghe thử trước rồi bấm để dùng.
  - **Kênh giai điệu**: lưới 10 nốt trong âm giai (Bell, Saw lead, Flute, Pluck), nút **gợi ý giai điệu** (phách mạnh rơi vào nốt hợp âm).
  - **Nhiều pattern (A–D)**: nhân bản để tạo biến thể; 8 preset thể loại có sẵn hợp âm + giai điệu.
  - **Chế độ Bài hát**: ghép đoạn Intro/Verse/Chorus/Drop… – mỗi đoạn chọn pattern, số ô nhịp và **lớp nhạc cụ** (trống/bass/hợp âm/giai điệu); dựng nhanh từ mẫu của **Bố cục bài hát** (hoặc bấm “Dựng bài này trong Beat Studio” ngay trong công cụ đó); timeline + thời lượng. Chạm một đoạn để **chọn / nhảy tới**, thanh phát cố định dưới cùng có **đoạn trước/sau** và **lặp riêng đoạn**; **Sửa pattern** mở đúng lưới của đoạn đó (tách riêng nếu không muốn ảnh hưởng đoạn khác); giữ ⠿ để kéo đổi thứ tự.
  - **Hiệu ứng (FX)**: **sidechain** (bass + hợp âm “nhún” theo kick, có đồ thị đường âm lượng), **reverb** cho giai điệu/hợp âm, **delay** theo nhịp (1/8, 1/8 chấm, 1/4 – hiện ra ms theo BPM); gói nhanh Khô / Vừa / Club-EDM / Không gian; mỗi preset thể loại có FX riêng.
  - **Automation theo đoạn**: Lọc mở dần (low-pass 250 Hz → 18 kHz), Lọc đóng dần, Cắt trầm dần (high-pass lên 1 kHz) + **Riser** noise ở 4 ô nhịp cuối; mẫu bố cục tự gán (Intro/Build-up mở lọc, Build-up có riser, Outro đóng lọc). Khi xuất MIDI, automation thành **CC74**, reverb thành **CC91**.
  - **Mixer** 4 kênh nhạc cụ + trống; **lưu beat**, **xuất WAV** (pattern hoặc cả bài) và **xuất MIDI** 4 track (trống GM kênh 10, bass, hợp âm, giai điệu) để mở trong DAW.
- **Synth Lab**: oscillator (sine/triangle/saw/square), unison/detune, low-pass filter + resonance + filter envelope, ADSR; preset Sub bass, Pluck, Supersaw, Pad, Acid…
- **Luyện tai EQ**: đoán dải tần bị tăng/giảm (4/8/10 dải) trên pink noise, vòng trống hoặc hợp âm; vẽ đường cong Bell/HPF/LPF và nghe thử.
- **Compressor Lab**: đồ thị threshold/ratio/knee/makeup, mô phỏng attack/release theo thời gian, nghe trống trước/sau khi nén.
- **Hợp âm & Âm giai**: 11 âm giai/modes, hợp âm trong giọng (số La Mã, hợp âm 7), vòng hợp âm phổ biến, tự chọn hợp âm.
- **Bố cục bài hát**: mẫu Pop/V-pop, EDM, Hip-hop/Trap, Lofi, Ballad; chỉnh số ô nhịp, thời lượng theo BPM, đường năng lượng, mẹo từng đoạn.
- **Checklist Mix & Master**: từng bước gain staging → low end → EQ/không gian → dynamics → kiểm tra → master (LUFS, true peak, dither), có giải thích và lưu tiến độ.
- **Piano & Tần số**, **Máy tính Tempo** (tap tempo, delay/reverb theo nốt), **dB & Loudness** (LUFS, chuẩn hóa streaming), **Bản đồ tần số** nhạc cụ.

Ngoài ra: **Từ điển** hơn 150 thuật ngữ có tìm kiếm, và màn hình **Tiến độ** (lưu cục bộ bằng `shared_preferences`).

## Hướng dẫn theo dòng nhạc (40 dòng, kể cả sub-genre)

Trang chủ → **Hướng dẫn theo dòng nhạc** (tìm kiếm không dấu, lọc theo 6 nhóm):

- **Pop & V-pop**: Dance-pop, V-pop Ballad, K-pop, Synthwave, City pop, Bedroom pop, Hyperpop
- **Indie & Rock**: Indie rock, Indie pop, **Shoegaze**, Dream pop, Post-rock, Math rock, Pop-punk
- **R&B, Soul & Funk**: **Neo-soul**, R&B hiện đại, Alt R&B, Funk, Nu-disco
- **Hip-hop**: Boom bap, Trap, Drill, Lo-fi hip-hop, Phonk, Jersey club
- **Electronic**: Deep house, Tech house, Techno, Future bass, Dubstep, Drum & Bass, Liquid DnB, UK garage, Ambient
- **Latin, Afro & World**: Reggaeton, Afrobeats, Amapiano, Bossa nova

Mỗi hướng dẫn gồm: nguồn gốc, BPM, cảm giác, độ khó; dấu hiệu nhận biết; trống, bass, hòa âm, giai điệu/vocal, âm sắc, mix; **bố cục bài** (dòng thời gian theo BPM); công thức từng bước; lỗi thường gặp; nghệ sĩ tham khảo; dòng nhạc liên quan.
Có **beat mẫu** (pattern A/B + bố cục bài + FX) để nghe thử ngay hoặc **mở trong Beat Studio**. Bản nháp đang làm được tự cất vào thư viện “(nháp)” trước khi mở. Đánh dấu đã học: +15 XP.

Thêm dòng nhạc: thêm một `GenreGuide(...)` vào `lib/data/genres/<nhóm>.dart`; `test/genre_test.dart` tự kiểm tra nội dung, beat mẫu và liên kết.

## Động lực học mỗi ngày

- **XP**: lý thuyết +20, bài tập +15, quiz đạt +30, thi tổng kết đạt +100, mở công cụ +5/ngày, luyện tai đúng +3 (tối đa 10 lần/ngày), lưu beat +10, học một dòng nhạc +15. Phần thưởng một lần không “cày” lại được.
- **Chuỗi ngày học** (streak) + kỷ lục, **mục tiêu ngày** (20/30/50/100 XP), biểu đồ XP 14 ngày, **danh hiệu** từ “Người mới” tới “Huyền thoại phòng thu”.
- **Nhắc học hằng ngày** (Android/iOS, `flutter_local_notifications`): chọn giờ; app đặt trước 7 ngày và **bỏ qua hôm nay nếu bạn đã học**, nội dung nhắc giữ chuỗi.

## Giao diện (5 phong cách)

**Pastel Pop** (mặc định, có **chế độ tối**: Sáng / Tối / Tự động theo máy) · Clean Light · Paper Warm · Fresh Mint · Swiss Editorial — đổi trong **Tiến độ → Cài đặt** hoặc nút bảng màu ở trang chủ.
Token thiết kế nằm ở `lib/theme/app_style.dart`. Trên web có thể xem trước bằng URL: `?style=pastel&mode=dark&screen=tool:sequencer`.

Font (đều hỗ trợ đầy đủ tiếng Việt, giấy phép SIL Open Font License, từ Google Fonts): Be Vietnam Pro, Space Grotesk, Lora, JetBrains Mono — đặt trong `assets/fonts/`.

## Chạy ứng dụng

```bash
flutter pub get
flutter run            # Android / iOS
flutter run -d chrome  # Web
flutter test           # 255 kiểm thử: dữ liệu, hình minh hoạ, hướng dẫn dòng nhạc, âm thanh (DSP), XP/streak, nhắc học, hợp âm/giai điệu/bài hát, FX & automation, xuất WAV/MIDI, giao diện sáng/tối, bản tiếng Anh, bố cục trên máy nhỏ/chữ lớn/xoay ngang, vòng đời app, dữ liệu hỏng
AUDIO_SAMPLE_DIR=/tmp/wav flutter test test/audio_test.dart   # xuất file WAV mẫu để nghe thử
```

## Build bản phát hành

```bash
flutter build apk --release        # APK cài trực tiếp
flutter build appbundle --release  # AAB để đưa lên Google Play
```

Khóa ký đọc từ `android/key.properties` (không đưa vào git):

```properties
storeFile=/đường/dẫn/tới/release.jks
storePassword=...
keyAlias=upload
keyPassword=...
```

Không có file này thì bản release được ký bằng khóa debug của máy build (chỉ để thử). Giữ kỹ file khóa và mật khẩu: mất khóa thì không phát hành được bản cập nhật đè lên bản đã cài.

Âm thanh được tổng hợp ở luồng nền (`lib/services/background.dart`), nhạc tự dừng khi thoát ra ngoài app.

## Cấu trúc

```
lib/
  data/         vi/ và en/: nội dung khóa học (level_basic/advanced/expert.dart), từ điển, progressions (vòng hợp âm gợi ý),
                genres/ (40 hướng dẫn dòng nhạc kèm beat mẫu). course_data.dart, progressions.dart, genres/genres.dart chọn theo ngôn ngữ
  l10n/         lang.dart (ngôn ngữ, hàm tr()) + en_ui.dart (câu giao diện tiếng Anh)
  models/       Level, Lesson, Block (lý thuyết), PracticeTask, QuizQuestion, Beat (Pattern, SongSection), GenreGuide (BeatRecipe)
  services/     dsp.dart (synth, trống, biquad EQ, reverb, delay, WAV), beat_engine (bass/hợp âm/giai điệu, dựng bài, WAV/MIDI), beat_store,
                progress_service (XP, streak), reminder_service, file_share, audio_service, music_theory
  tools/        11 công cụ thực hành + tool_registry (Beat Studio: sequencer_tool, beat_song_view, beat_fx_panel, beat_sheets)
  screens/      Trang chủ, cấp độ, bài học, quiz, từ điển, tiến độ, dòng nhạc (genre_screens)
  widgets/      Bàn phím piano, hiển thị khối lý thuyết, figures.dart (hình minh hoạ vẽ bằng CustomPainter)
```

Thêm bài học mới: thêm một `Lesson(...)` vào file cấp độ tương ứng trong `lib/data/vi/` (bài 7–12 nằm ở `lessons_*_more.dart`) **và bản tiếng Anh cùng id trong `lib/data/en/`**. Thêm hình: chèn `Fig(EqFig([...]), 'chú thích')` vào `theory` (xem các loại trong `lib/models/figure.dart`). Một bài tập có thể mở công cụ trong app qua `toolId` (`sequencer`, `synth`, `eq_trainer`, `compressor`, `chords`, `arrange`, `checklist`, `piano`, `tempo`, `loudness`, `freq_chart`).

Chữ trên giao diện viết dạng `tr('câu tiếng Việt')`, chỗ chèn số/tên dùng `{0}`, `{1}`; thêm câu mới thì thêm bản dịch vào `lib/l10n/en_ui.dart` (kiểm thử `test/i18n_test.dart` sẽ báo nếu thiếu).
