import '../../models/course.dart';

/// Bài 7–12 của cấp Rất nâng cao.
const expertMoreLessons = <Lesson>[
  // ================================================================
  Lesson(
    id: 'e7',
    title: 'Đo lường & Phân tích âm thanh',
    summary: 'Đọc spectrum analyzer, LUFS (momentary, short-term, integrated), true peak, dải động và correlation để ra quyết định mix chính xác.',
    minutes: 25,
    objectives: [
      'Đọc spectrum analyzer và so sánh với bài tham chiếu',
      'Phân biệt các loại đo loudness và true peak',
      'Dùng công cụ đo để xác nhận — không thay thế — đôi tai',
    ],
    theory: [
      H('Vì sao cần đo?'),
      P(
        'Tai người bị đánh lừa bởi phòng nghe, mệt mỏi, âm lượng và cả… tâm trạng. Công cụ đo không có cảm xúc: nó giúp kiểm tra những gì tai khó đánh giá — tần số rất thấp, loudness tổng thể, độ rộng stereo, pha.',
      ),
      Warn('Nguyên tắc: “Nghe để quyết định, đo để xác nhận”. Đừng mix bằng mắt — một bài nhìn đẹp trên analyzer vẫn có thể nghe dở.'),
      H('Spectrum analyzer'),
      P(
        'Analyzer hiển thị năng lượng theo tần số. Trục ngang là tần số (log, 20 Hz–20 kHz), trục dọc là mức. Hầu hết bài nhạc thương mại có đường phổ dốc xuống dần về phía cao (gần như “pink noise”).',
      ),
      Fig(
        SpectrumFig([('Kick & sub', 30, 100), ('Thân nhạc cụ', 100, 800), ('Vocal & lead', 800, 5000), ('Hi-hat & air', 5000, 16000)]),
        'Đọc analyzer theo vùng: mỗi vùng thường có một “chủ nhân” chính. Vùng nào quá đầy so với bài tham chiếu là chỗ cần xem lại.',
      ),
      Bullets([
        'Đặt slope 4.5 dB/oct: phổ của mix cân bằng sẽ gần như nằm ngang — dễ đọc hơn.',
        'Dùng chế độ “average/max hold” để xem xu hướng thay vì nhìn chớp nháy.',
        'So sánh chồng phổ (overlay) với bài tham chiếu cùng thể loại.',
        'Chú ý vùng dưới 30 Hz: năng lượng ở đây thường vô ích, chỉ ăn headroom.',
      ]),
      H('Các loại đo loudness'),
      TableBlock([
        ['Đo', 'Khung thời gian', 'Dùng để'],
        ['Peak (sample peak)', 'Tức thời', 'Tránh clipping trong DAW'],
        ['True peak (dBTP)', 'Tức thời, tính cả giữa các mẫu', 'Tránh méo khi chuyển MP3/AAC — giới hạn −1 dBTP'],
        ['Momentary LUFS', '400 ms', 'Xem độ to từng khoảnh khắc'],
        ['Short-term LUFS', '3 giây', 'So sánh độ to các đoạn (verse vs chorus)'],
        ['Integrated LUFS', 'Cả bài', 'Con số nền tảng streaming dùng để chuẩn hóa'],
        ['LRA (Loudness Range)', 'Cả bài', 'Độ chênh lệch to/nhỏ giữa các phần'],
      ]),
      Fig(
        MeterFig([('Short-term verse', -11), ('Short-term chorus', -8), ('Integrated', -9), ('True peak', -1)], target: -1),
        'Ví dụ một bài pop: chorus to hơn verse khoảng 3 LU, cả bài −9 LUFS, true peak giữ ở −1 dBTP.',
      ),
      H('Dải động: PLR và crest factor'),
      P(
        'PLR (Peak to Loudness Ratio) = true peak − integrated LUFS. PLR lớn (12–16) → bài “thở”, transient rõ; PLR nhỏ (6–8) → bài bị nén chặt, to nhưng mệt tai.',
      ),
      Formula('PLR = True Peak − Integrated LUFS', caption: 'Ví dụ: −1 dBTP − (−9 LUFS) = 8 dB'),
      H('Correlation & Goniometer'),
      Bullets([
        'Correlation +1: hai kênh giống hệt (mono).',
        'Correlation 0: hai kênh hoàn toàn khác nhau (rất rộng).',
        'Correlation âm: ngược pha — mất tiếng khi mono. Một mix khỏe thường dao động +0.3 đến +0.9.',
        'Goniometer (vectorscope): hình đứng thẳng = mono; hình tròn tỏa rộng = stereo rộng; hình nằm ngang = ngược pha.',
      ]),
      Fig(
        SinesFig([('Trái', 2, 0.8, 0), ('Phải', 2, 0.8, 0.5)], sum: true),
        'Correlation −1: hai kênh ngược pha hoàn toàn. Khi gộp mono, tổng bằng 0 — bài “biến mất”.',
      ),
      Tip('Đặt analyzer, LUFS meter, correlation meter trên master nhưng thu nhỏ cửa sổ. Liếc nhìn sau khi đã nghe, không nhìn liên tục.'),
    ],
    practice: [
      PracticeTask(
        title: 'Đo loudness bài tham chiếu',
        goal: 'Hiểu số liệu của các bài thương mại.',
        toolId: 'loudness',
        steps: [
          'Mở công cụ Loudness và đọc phần giải thích LUFS.',
          'Trong DAW, đo integrated LUFS, true peak và LRA của 3 bài cùng thể loại.',
          'Tính PLR của từng bài và ghi vào bảng.',
        ],
        checkpoint: 'Bạn có bảng số liệu tham chiếu cho thể loại của mình.',
      ),
      PracticeTask(
        title: 'So phổ với tham chiếu',
        goal: 'Dùng analyzer phát hiện chênh lệch tần số.',
        toolId: 'freq_chart',
        steps: [
          'Mở Bản đồ tần số để ôn các vùng.',
          'Trong DAW, đặt bài tham chiếu và bản mix của bạn cùng loudness.',
          'Bật analyzer overlay, tìm vùng chênh hơn 3 dB.',
          'Nghe lại vùng đó trước khi quyết định EQ.',
        ],
        checkpoint: 'Bạn tìm được ít nhất một vùng cần chỉnh và xác nhận bằng tai.',
      ),
    ],
    quiz: [
      QuizQuestion(
        'Con số nền tảng streaming dùng để chuẩn hóa âm lượng?',
        ['Sample peak', 'Integrated LUFS', 'Momentary LUFS', 'RMS 50 ms'],
        1,
        'Integrated LUFS đo độ to cả bài.',
      ),
      QuizQuestion(
        'Vì sao giới hạn true peak −1 dBTP?',
        ['Để bài nhỏ hơn', 'Tránh méo khi chuyển sang MP3/AAC', 'Bắt buộc với WAV', 'Để tăng bass'],
        1,
        'Nén mất dữ liệu có thể tạo đỉnh vượt 0.',
      ),
      QuizQuestion(
        'PLR nhỏ (khoảng 6) cho biết?',
        ['Bài rất “thở”', 'Bài bị nén chặt', 'Bài mono', 'Bài lệch pha'],
        1,
        'Chênh lệch đỉnh và loudness nhỏ → nén nhiều.',
      ),
      QuizQuestion(
        'Correlation âm báo hiệu điều gì?',
        ['Mix quá to', 'Vấn đề pha, mất tiếng khi mono', 'Bass quá nhiều', 'Tempo sai'],
        1,
        'Hai kênh có xu hướng ngược pha.',
      ),
      QuizQuestion(
        'Nguyên tắc dùng công cụ đo?',
        ['Mix bằng mắt', 'Nghe để quyết định, đo để xác nhận', 'Không bao giờ đo', 'Chỉ tin analyzer'],
        1,
        'Đôi tai vẫn là trọng tài cuối cùng.',
      ),
    ],
  ),
  // ================================================================
  Lesson(
    id: 'e8',
    title: 'Remix & Làm việc với Stems',
    summary: 'Chuẩn bị stems, khớp tempo/giọng, xây dựng lại bài từ acapella, tách nguồn bằng AI và quy tắc pháp lý của remix.',
    minutes: 25,
    objectives: [
      'Chuẩn bị và nhận stems đúng chuẩn',
      'Xây dựng remix mới quanh acapella gốc',
      'Hiểu quyền và quy trình phát hành remix hợp pháp',
    ],
    theory: [
      H('Stems là gì?'),
      P(
        'Stems là các file âm thanh xuất riêng từng nhóm của bài: trống, bass, hòa âm, vocal… Khi phát cùng lúc từ đầu bài, chúng tái tạo đúng bản mix. Remixer, kỹ sư mix và DJ đều làm việc với stems.',
      ),
      Fig(
        BusFig(['Drums', 'Bass', 'Music', 'Lead vocal', 'Backing vox'], bus: 'Phát cùng lúc', send: 'FX (riser, impact)'),
        'Bộ stems tiêu chuẩn: mỗi nhóm một file WAV, cùng điểm bắt đầu, cùng độ dài.',
      ),
      H('Chuẩn stems chuyên nghiệp'),
      Bullets([
        'WAV 24-bit, cùng sample rate với project (44.1 hoặc 48 kHz).',
        'Tất cả bắt đầu từ ô nhịp 1 (kể cả có khoảng lặng ở đầu), cùng độ dài.',
        'Ghi tên rõ: TenBai_128BPM_Am_Drums.wav.',
        'Có hai phiên bản: dry (không reverb/delay) và wet (như trong mix) nếu được yêu cầu.',
        'Tắt limiter trên master khi xuất stems.',
      ], numbered: true),
      H('Quy trình remix'),
      Fig(
        FlowFig(['Nghe & chọn phần giữ lại', 'Khớp tempo/giọng', 'Beat mới', 'Hòa âm mới', 'Sắp xếp', 'Mix & master']),
        'Thường chỉ giữ acapella (vocal), đôi khi một hook nhạc cụ đặc trưng — còn lại làm mới hoàn toàn.',
      ),
      H('Khớp tempo'),
      Bullets([
        'Nếu tempo mới gần tempo gốc (±10%): time-stretch vocal giữ cao độ.',
        'Nếu chênh nhiều: dùng tempo gấp đôi/một nửa. Vocal 85 BPM hợp với beat 170 BPM drum & bass.',
        'Đặt warp marker ở đầu mỗi câu hát để vocal khớp lưới chính xác.',
      ]),
      Fig(
        GridFig([GridRow('Gốc 85', 'x...x...'), GridRow('DnB 170', 'x.x.x.x.x.x.x.x.')]),
        'Half-time / double-time: mỗi phách của bài gốc 85 BPM ứng với hai phách ở 170 BPM — vocal giữ nguyên tốc độ.',
      ),
      H('Khớp giọng & hòa âm mới'),
      P(
        'Tìm giọng gốc (key) của vocal, rồi viết lại vòng hợp âm mới trong cùng giọng. Bí quyết làm remix “có hồn”: đổi màu sắc hòa âm — ví dụ bài gốc trưởng vui, remix dùng hợp âm thứ hoặc hợp âm 7/9 để buồn và sâu hơn.',
      ),
      Fig(
        KeysFig([57, 60, 64, 67], start: 57, chord: true, labels: ['A', 'C', 'E', 'G']),
        'Vocal ở C trưởng có thể đặt trên Am7 (A–C–E–G): cùng các nốt nhưng cảm xúc u buồn hơn.',
      ),
      H('Tách nguồn bằng AI'),
      P(
        'Công cụ tách nguồn (stem separation) dùng AI có thể tách vocal, trống, bass từ file mix. Chất lượng ngày càng tốt nhưng thường để lại “artifact” (tiếng lạ, méo nhẹ).',
      ),
      Bullets([
        'Che artifact bằng reverb/delay hoặc dùng vocal ở đoạn nhạc dày.',
        'Kết hợp EQ cắt vùng có tiếng lẫn.',
        'Chỉ dùng để luyện tập/biểu diễn cá nhân nếu chưa có quyền.',
      ]),
      H('Pháp lý của remix'),
      Warn(
        'Remix dùng vocal/bản ghi của người khác là tác phẩm phái sinh: cần sự cho phép của chủ sở hữu bản ghi (thường là hãng đĩa) VÀ tác giả bài hát (nhà xuất bản). Phát hành không phép có thể bị gỡ và mất toàn bộ doanh thu.',
      ),
      TableBlock([
        ['Loại', 'Cần làm gì'],
        ['Remix chính thức (official)', 'Hợp đồng với hãng đĩa/nghệ sĩ: phí trọn gói hoặc chia doanh thu'],
        ['Cuộc thi remix', 'Đọc điều khoản: thường hãng giữ toàn quyền bản remix'],
        ['Bootleg/Edit cho DJ', 'Chỉ chơi trong set, không bán/không phát hành streaming'],
        ['Remix bài của chính bạn', 'Tự do — và là cách hay để kéo dài vòng đời bài'],
      ]),
    ],
    practice: [
      PracticeTask(
        title: 'Remix trong Beat Studio',
        goal: 'Tập đổi thể loại với cùng một ý tưởng.',
        toolId: 'sequencer',
        steps: [
          'Mở một beat bạn đã lưu (bản “gốc”).',
          'Giữ nguyên giai điệu, đổi tempo và trống sang thể loại khác (ví dụ house → trap).',
          'Đổi vòng hợp âm sang màu khác (trưởng → thứ hoặc thêm hợp âm 7).',
          'Lưu với tên “Remix”.',
        ],
        checkpoint: 'Bản remix nhận ra giai điệu gốc nhưng cảm xúc khác hẳn.',
      ),
      PracticeTask(
        title: 'Xuất stems chuẩn',
        goal: 'Chuẩn bị stems cho người khác dùng.',
        steps: [
          'Mở một project đã xong.',
          'Gộp kênh thành 5–8 nhóm (bus).',
          'Xuất từng bus thành WAV 24-bit từ ô nhịp 1 đến hết.',
          'Kéo tất cả vào project mới — phải phát lại giống hệt bản mix (trừ limiter).',
        ],
        checkpoint: 'Bộ stems ghép lại khớp hoàn toàn bản gốc.',
      ),
    ],
    quiz: [
      QuizQuestion(
        'Stems chuẩn phải?',
        ['Mỗi file bắt đầu ở thời điểm khác nhau', 'Cùng điểm bắt đầu và độ dài', 'Là MP3 128 kbps', 'Có limiter trên master'],
        1,
        'Để ghép lại khớp ngay.',
      ),
      QuizQuestion(
        'Vocal 85 BPM hợp với beat nào mà không cần kéo giãn?',
        ['100 BPM', '128 BPM', '170 BPM', '140 BPM'],
        2,
        'Double-time: 170 = 2 × 85.',
      ),
      QuizQuestion(
        'Phát hành remix bài người khác cần?',
        ['Không cần gì', 'Sự cho phép của chủ bản ghi và tác giả', 'Chỉ cần ghi credit', 'Đổi tempo là đủ'],
        1,
        'Remix là tác phẩm phái sinh.',
      ),
      QuizQuestion(
        'Nhược điểm của tách nguồn bằng AI?',
        ['Không tách được vocal', 'Có thể để lại artifact', 'Luôn hoàn hảo', 'Chỉ dùng cho piano'],
        1,
        'Cần che hoặc xử lý artifact.',
      ),
      QuizQuestion(
        'Cách làm remix có cảm xúc mới?',
        ['Giữ nguyên mọi thứ', 'Đổi màu hòa âm và thể loại nhịp', 'Chỉ tăng âm lượng', 'Đảo ngược vocal'],
        1,
        'Hòa âm và nhịp mới tạo cảm xúc mới.',
      ),
    ],
  ),
  // ================================================================
  Lesson(
    id: 'e9',
    title: 'Vocal Production nâng cao',
    summary: 'Comping, chỉnh cao độ tự nhiên/kiểu hiệu ứng, sắp xếp bè, vocal chop và các lớp vocal của bài pop hiện đại.',
    minutes: 26,
    objectives: [
      'Comp và chỉnh cao độ vocal tự nhiên',
      'Sắp xếp bè (harmony) và stack vocal như sản phẩm thương mại',
      'Tạo vocal chop làm hook',
    ],
    theory: [
      H('Vocal production khác mix vocal'),
      P(
        'Mix vocal là xử lý âm thanh (EQ, nén…). Vocal production là “dàn dựng” giọng hát: chọn take tốt nhất, chỉnh cao độ, viết bè, xếp lớp, tạo hiệu ứng — xảy ra TRƯỚC khi mix.',
      ),
      H('Comping'),
      Bullets([
        'Thu 3–6 take cho mỗi đoạn.',
        'Nghe từng câu, chấm điểm (cảm xúc > kỹ thuật).',
        'Ghép câu/chữ tốt nhất thành một take hoàn chỉnh; crossfade 5–20 ms ở mỗi chỗ cắt.',
        'Cắt ở khoảng nghỉ hoặc ngay trước phụ âm (“t”, “k”, “p”) để chỗ nối không lộ.',
      ], numbered: true),
      H('Chỉnh cao độ (tuning)'),
      Fig(
        RollFig([(0, 4, 64), (4, 2, 65), (6, 2, 67), (8, 6, 69), (14, 2, 67)], bpm: 80),
        'Chỉnh cao độ “đặt” nốt hát về đúng ô như piano roll. Chỉnh tự nhiên: giữ vibrato và đoạn trượt giữa các nốt.',
      ),
      TableBlock([
        ['Kiểu', 'Cài đặt', 'Kết quả'],
        ['Tự nhiên', 'Retune chậm (40–80 ms), giữ vibrato', 'Như hát đúng, không lộ'],
        ['Hiện đại pop', 'Retune vừa (15–30 ms), sửa kỹ từng nốt', 'Sạch, chính xác'],
        ['Hiệu ứng (hard-tune)', 'Retune 0 ms, theo âm giai', 'Tiếng robot nhảy bậc — trap, hyperpop'],
      ]),
      Warn('Luôn đặt đúng giọng (key/scale) cho plugin tuning. Sai giọng → nốt bị kéo về nốt sai, nghe rất “phô”.'),
      H('Viết bè (harmony)'),
      P(
        'Bè thường đi song song với giai điệu chính, cách quãng 3 hoặc quãng 6 (trên hoặc dưới), dùng nốt trong âm giai nên quãng có thể là trưởng hoặc thứ tùy vị trí.',
      ),
      Fig(
        RollFig([(0, 4, 64), (4, 4, 65), (8, 4, 67), (12, 4, 64), (0, 4, 67), (4, 4, 69), (8, 4, 71), (12, 4, 67)], bpm: 80),
        'Giai điệu E–F–G–E (dưới) và bè quãng 3 phía trên G–A–B–G. Bấm Nghe: hai giọng hòa vào nhau.',
      ),
      Bullets([
        'Bè quãng 3 trên: ngọt, sáng — phổ biến nhất.',
        'Bè quãng 6 dưới (= quãng 3 đảo): ấm, đầy.',
        'Bè quãng 5: mạnh, “rỗng”, dễ nghe như hai bè song song kiểu cổ điển — dùng tiết chế.',
        'Bè không cần chạy suốt: chỉ ở hook, cuối câu, hay từ quan trọng.',
      ]),
      H('Lớp vocal của bài pop thương mại'),
      Fig(
        PanFig([
          ('Lead', 0, 0.05),
          ('Double', -0.15, 0.2),
          ('Bè cao L', -0.6, 0.5),
          ('Bè cao R', 0.6, 0.5),
          ('Bè thấp L', -0.8, 0.6),
          ('Bè thấp R', 0.8, 0.6),
          ('Adlib', 0.3, 0.8),
          ('Pad “ooh”', 0, 0.95),
        ]),
        'Một hook pop có thể có 8–20 track vocal. Lead luôn ở trung tâm và rõ nhất; các lớp khác tạo “bức tường” phía sau.',
      ),
      H('Vocal chop'),
      P(
        'Cắt vocal thành mảnh rất ngắn (một âm tiết, một nguyên âm), đặt lên sampler và chơi như nhạc cụ để tạo giai điệu mới. Đặc trưng của future bass, tropical house, pop hiện đại.',
      ),
      Fig(
        GridFig([GridRow('Chop', 'x..x..x...x.x...'), GridRow('Pitch', 'o..x..o...x.o...')]),
        'Vocal chop thường dùng nhịp syncopation (lệch phách), mỗi chop một cao độ khác nhau tạo thành giai điệu.',
      ),
      Bullets([
        'Chọn nguyên âm sạch (“ah”, “oh”, “ey”) — dễ đổi cao độ nhất.',
        'Envelope ngắn, fade nhẹ ở đầu và cuối để không có tiếng “click”.',
        'Thêm formant shift, reverb, delay, sidechain để chop nghe như một nhạc cụ.',
      ]),
      Tip(
        'Thu bè và double bằng chính ca sĩ lead (không copy-paste): khác biệt nhỏ về thời gian và cao độ chính là thứ tạo nên độ dày tự nhiên.',
      ),
    ],
    practice: [
      PracticeTask(
        title: 'Viết bè trên piano',
        goal: 'Tìm bè quãng 3 cho một giai điệu.',
        toolId: 'piano',
        steps: [
          'Chơi giai điệu C–D–E–C trên piano.',
          'Chơi thêm bè cao hơn 2 bậc âm giai (E–F–G–E).',
          'Thử bè thấp hơn: A–B–C–A (quãng 6 dưới).',
          'Chọn bè hợp nhất và ghi lại.',
        ],
        checkpoint: 'Bạn hát/chơi được bè quãng 3 song song với giai điệu.',
      ),
      PracticeTask(
        title: 'Vocal chop hook',
        goal: 'Biến một câu hát thành hook nhạc cụ.',
        steps: [
          'Chọn một câu acapella, cắt 4–6 mảnh nguyên âm.',
          'Đặt lên sampler, gán vào các phím.',
          'Viết hook 1 ô nhịp, nhịp lệch phách.',
          'Thêm reverb, sidechain theo kick.',
        ],
        checkpoint: 'Hook vocal chop nghe như một nhạc cụ riêng.',
      ),
    ],
    quiz: [
      QuizQuestion(
        'Comping là?',
        ['Nén vocal', 'Ghép các câu tốt nhất từ nhiều take', 'Chỉnh cao độ', 'Thêm reverb'],
        1,
        'Composite take = ghép take tốt nhất.',
      ),
      QuizQuestion(
        'Tuning kiểu robot (hard-tune) dùng retune speed?',
        ['Rất chậm', 'Gần 0 ms', '200 ms', 'Không liên quan'],
        1,
        'Retune tức thì tạo bước nhảy cao độ.',
      ),
      QuizQuestion('Bè phổ biến và ngọt nhất?', ['Quãng 2', 'Quãng 3', 'Quãng 7', 'Quãng 4 tăng'], 1, 'Quãng 3 (trên) hòa hợp và sáng.'),
      QuizQuestion(
        'Nên cắt ở đâu khi comping?',
        ['Giữa nguyên âm dài', 'Khoảng nghỉ hoặc trước phụ âm', 'Ngẫu nhiên', 'Giữa tiếng thở'],
        1,
        'Chỗ nối khó bị phát hiện.',
      ),
      QuizQuestion(
        'Vocal chop thường dùng mảnh nào?',
        ['Phụ âm “s”', 'Nguyên âm sạch như “ah”, “oh”', 'Tiếng thở', 'Khoảng lặng'],
        1,
        'Nguyên âm dễ đổi cao độ và nghe như nhạc cụ.',
      ),
    ],
  ),
  // ================================================================
  Lesson(
    id: 'e10',
    title: 'Nhịp nâng cao: Polyrhythm, Odd meter & Tempo',
    summary: 'Nhịp 3/4, 6/8, 7/8, polyrhythm 3:2 và 3:4, nhịp chấm (dotted), triplet, half-time và thay đổi tempo trong bài.',
    minutes: 24,
    objectives: [
      'Đếm và lập trình nhịp lẻ (odd meter)',
      'Tạo polyrhythm và cảm giác “lệch” bằng triplet, dotted',
      'Dùng half-time/double-time và tempo change để tạo tương phản',
    ],
    theory: [
      H('Ngoài 4/4'),
      P(
        'Phần lớn nhạc phổ thông dùng 4/4, nhưng nhịp khác tạo màu sắc riêng: 3/4 (valse) đung đưa, 6/8 cuộn tròn như sóng, 7/8 và 5/4 lệch lạ — đặc trưng math rock, progressive, nhạc Balkan.',
      ),
      TableBlock([
        ['Nhịp', 'Đếm', 'Cảm giác', 'Ví dụ'],
        ['3/4', '1-2-3', 'Valse, đung đưa', 'Ballad, nhạc vũ hội'],
        ['6/8', '1-2-3-4-5-6 (nhấn 1 và 4)', 'Cuộn tròn, “lắc lư”', 'Soul ballad, Afro, nhạc Ireland'],
        ['5/4', '1-2-3 + 1-2', 'Lửng, bất ngờ', 'Jazz, progressive'],
        ['7/8', '1-2 + 1-2 + 1-2-3', 'Vấp nhẹ, cuốn', 'Math rock, Balkan'],
      ]),
      Fig(
        GridFig([GridRow('Kick', 'x.....x.....'), GridRow('Snare', '...x.....x..'), GridRow('Hat', 'xoxoxoxoxoxo')]),
        'Một ô nhịp 6/8 chia 12 bước: nhấn ở bước 1 và 7 (phách 1 và 4) — cảm giác hai nhóm ba.',
      ),
      Fig(
        GridFig([GridRow('Kick', 'x...x...x.....'), GridRow('Snare', '..x...x...x.x.'), GridRow('Nhóm', 'x.o.x.o.x.o.o.')]),
        '7/8 chia 2 + 2 + 3: đếm “1-2, 1-2, 1-2-3”. Nhóm 3 ở cuối tạo cảm giác “vấp” đặc trưng.',
      ),
      H('Polyrhythm'),
      P(
        'Polyrhythm là hai (hoặc nhiều) nhịp chia khác nhau chạy cùng lúc trong một khoảng thời gian. Phổ biến nhất: 3 chống 2 (3:2) và 3 chống 4 (3:4).',
      ),
      Fig(
        GridFig([GridRow('3 nốt', 'x...x...x...'), GridRow('2 nốt', 'x.....x.....')]),
        'Polyrhythm 3:2 — cùng một khoảng: hàng trên 3 nốt đều, hàng dưới 2 nốt đều. Chỉ gặp nhau ở phách đầu.',
      ),
      Fig(
        GridFig([GridRow('3 nốt', 'x...x...x...'), GridRow('4 nốt', 'x..x..x..x..')]),
        'Polyrhythm 3:4 — nền tảng của nhạc Afro, Amapiano (log drum) và nhiều đoạn hi-hat trap.',
      ),
      H('Triplet và Dotted'),
      Bullets([
        'Triplet: chia một phách thành 3 thay vì 2/4 → nhịp “tròn”, nhảy nhót. Hi-hat triplet là “chữ ký” của trap/drill.',
        'Dotted (chấm): nốt dài gấp 1.5 lần. Nhịp 1/8 chấm lặp lại tạo nhóm 3+3+2 trên lưới 16 bước — rất phổ biến (dembow, tresillo, delay 1/8 chấm).',
      ]),
      Fig(
        GridFig([
          GridRow('Kick', 'x..x..x.x..x..x.', sound: DrumSound.kick),
          GridRow('Clap', '....x.......x...', sound: DrumSound.clap),
          GridRow('Hat', 'x.x.x.x.x.x.x.x.', sound: DrumSound.closedHat),
        ], bpm: 105),
        'Tresillo 3+3+2: kick nhóm 3–3–2 trên lưới 16 bước — nền của reggaeton, afrobeats, moombahton. Bấm Nghe.',
      ),
      H('Half-time & Double-time'),
      P(
        'Giữ nguyên tempo nhưng đổi vị trí snare: snare ở phách 3 (half-time) → nghe chậm, nặng; snare dày ở mọi phách (double-time) → nghe gấp đôi tốc độ. Kỹ thuật này tạo tương phản mạnh giữa các đoạn mà không cần đổi BPM.',
      ),
      Fig(
        GridFig([
          GridRow('Kick', 'x.........x.....', sound: DrumSound.kick),
          GridRow('Snare', '........x.......', sound: DrumSound.snare),
          GridRow('Hat', 'x.x.x.x.x.x.x.x.', sound: DrumSound.closedHat),
        ], bpm: 140),
        'Half-time ở 140 BPM: snare chỉ ở phách 3 → cảm giác như 70 BPM. Đặc trưng dubstep, trap.',
      ),
      H('Thay đổi tempo trong bài'),
      Bullets([
        'Tempo ramp (tăng dần) trong build-up: tạo hưng phấn — cẩn thận với delay/LFO đồng bộ tempo.',
        'Đổi tempo đột ngột giữa hai đoạn: dùng khoảng lặng hoặc fill để “che” chỗ nối.',
        'Mẹo tương phản: đoạn bridge chuyển sang half-time thay vì đổi BPM.',
      ]),
      Tip('Với nhịp lẻ, giữ một yếu tố ổn định (ví dụ hi-hat đều) để người nghe không bị lạc.'),
    ],
    practice: [
      PracticeTask(
        title: 'Tresillo & dembow',
        goal: 'Lập trình nhịp 3+3+2.',
        toolId: 'sequencer',
        steps: [
          'Mở Beat Studio, đặt 100–105 BPM.',
          'Kick ở bước 1, 4, 7, 9, 12, 15 (nhóm 3–3–2 lặp hai lần).',
          'Snare/clap ở bước 4, 7, 12, 15 để thành dembow; thử so sánh.',
        ],
        checkpoint: 'Bạn nghe ra nhóm 3–3–2 rõ ràng.',
      ),
      PracticeTask(
        title: 'Đếm polyrhythm',
        goal: 'Cảm nhận 3:2 bằng cơ thể.',
        toolId: 'tempo',
        steps: [
          'Mở công cụ Tempo, đặt 60 BPM.',
          'Tay trái vỗ theo nhịp (2 lần mỗi chu kỳ), tay phải vỗ 3 lần đều trong cùng khoảng.',
          'Đọc nhẩm “pass the GOLD-en BUT-ter” để giữ 3:2.',
        ],
        checkpoint: 'Bạn vỗ được 3:2 liên tục 8 chu kỳ.',
      ),
    ],
    quiz: [
      QuizQuestion('Nhịp 6/8 thường nhấn ở?', ['Mọi phách', 'Phách 1 và 4', 'Phách 2 và 6', 'Chỉ phách 6'], 1, '6/8 là hai nhóm ba.'),
      QuizQuestion(
        'Polyrhythm 3:2 là?',
        ['3 bài cùng lúc', '3 nốt đều chống 2 nốt đều trong cùng khoảng thời gian', 'Tempo 3/2', 'Nhịp 3/4'],
        1,
        'Hai cách chia khác nhau chạy song song.',
      ),
      QuizQuestion(
        'Nhóm 3+3+2 trên lưới 16 bước gọi là?',
        ['Four-on-the-floor', 'Tresillo', 'Blast beat', 'Shuffle'],
        1,
        'Tresillo là nền của nhiều nhịp Latin/Afro.',
      ),
      QuizQuestion(
        'Half-time tạo cảm giác gì?',
        ['Nhanh gấp đôi', 'Chậm, nặng một nửa dù BPM giữ nguyên', 'Lệch tông', 'Mất bass'],
        1,
        'Snare thưa ở phách 3.',
      ),
      QuizQuestion('7/8 có thể chia thành?', ['4 + 4', '2 + 2 + 3', '3 + 3 + 3', '8 nhóm 1'], 1, 'Tổng 7: 2+2+3 hoặc 3+2+2…'),
    ],
  ),
  // ================================================================
  Lesson(
    id: 'e11',
    title: 'Âm học phòng & Monitoring',
    summary: 'Phòng ảnh hưởng tới tiếng nghe thế nào: room mode, phản xạ, đặt loa, xử lý tiêu âm/tán âm, hiệu chỉnh và mix bằng tai nghe.',
    minutes: 25,
    objectives: [
      'Đặt loa kiểm âm và vị trí ngồi đúng',
      'Hiểu room mode, phản xạ sớm và cách xử lý',
      'Kết hợp loa, tai nghe và hệ thống tham chiếu để mix chuẩn',
    ],
    theory: [
      H('Phòng là nhạc cụ ẩn'),
      P(
        'Bạn không nghe loa — bạn nghe loa CỘNG với căn phòng. Trong phòng nhỏ chưa xử lý, có thể có chỗ thừa 10–15 dB, chỗ thiếu gần như hoàn toàn ở vùng trầm. Mix trong phòng như vậy giống chụp ảnh qua kính màu.',
      ),
      H('Đặt loa: tam giác đều'),
      Fig(
        RoomFig(),
        'Hai loa và đầu bạn tạo tam giác đều (góc 60°). Tweeter ngang tai, loa xoay hướng vào tai, cách tường sau ít nhất 30–50 cm.',
      ),
      Bullets([
        'Ngồi ở vị trí khoảng 38% chiều dài phòng tính từ tường trước — tránh đúng giữa phòng (nơi bass thường bị triệt tiêu).',
        'Đặt đối xứng trái–phải: khoảng cách tới hai tường bên bằng nhau.',
        'Dùng chân đế hoặc miếng cách ly để loa không rung bàn.',
        'Đặt loa theo chiều dài phòng (bắn dọc phòng) thay vì chiều ngang.',
      ], numbered: true),
      H('Room mode – kẻ thù vùng trầm'),
      P(
        'Sóng âm trầm dài vài mét, dội qua lại giữa hai bức tường song song tạo “sóng đứng”: ở tần số đó, có chỗ trong phòng bass rất to, chỗ khác gần như mất hẳn.',
      ),
      Formula(
        'f = 343 ÷ (2 × L)',
        caption: 'Tần số room mode đầu tiên; L = khoảng cách hai tường (m). Phòng dài 4 m → ~43 Hz và các bội số 86, 129 Hz…',
      ),
      Fig(
        EqFig([
          EqBand(EqType.bell, 43, gain: 12, q: 6, label: '+12 dB @43'),
          EqBand(EqType.bell, 86, gain: -14, q: 6, label: '−14 dB @86'),
          EqBand(EqType.bell, 129, gain: 8, q: 6, label: '+8 dB @129'),
          EqBand(EqType.bell, 170, gain: -8, q: 6),
        ], range: 18),
        'Đáp tuyến tần số đo tại vị trí ngồi trong phòng chưa xử lý: các đỉnh và hố sâu ở vùng trầm. Bạn sẽ mix bass sai hoàn toàn nếu tin vào đây.',
      ),
      H('Xử lý âm học'),
      TableBlock([
        ['Vật liệu', 'Tác dụng', 'Đặt ở đâu'],
        ['Bass trap (dày 10–20 cm)', 'Hấp thụ trầm, giảm room mode', 'Các góc phòng (từ sàn tới trần)'],
        ['Tấm tiêu âm (5–10 cm)', 'Hấp thụ trung–cao, giảm phản xạ sớm', 'Điểm phản xạ hai bên, trần phía trên bàn'],
        ['Tán âm (diffuser)', 'Phân tán âm, giữ phòng “sống”', 'Tường sau lưng người nghe'],
        ['Thảm, rèm dày', 'Giảm phản xạ sàn, cửa kính', 'Sàn giữa bàn và loa'],
      ]),
      Tip(
        'Tìm điểm phản xạ hai bên bằng “mẹo gương”: một người cầm gương áp lên tường bên, bạn ngồi đúng vị trí mix — chỗ bạn nhìn thấy loa trong gương là chỗ đặt tấm tiêu âm.',
      ),
      Warn(
        'Mút trứng (foam mỏng) chỉ hấp thụ tần số cao, không giải quyết vùng trầm — dán kín phòng sẽ làm phòng “chết” cao mà vẫn ù trầm.',
      ),
      H('Hiệu chỉnh bằng phần mềm'),
      P(
        'Phần mềm đo phòng (micro đo + plugin hiệu chỉnh) đo đáp tuyến tại chỗ ngồi rồi tạo EQ bù. Hữu ích cho các đỉnh, nhưng KHÔNG thể lấp đầy hố sâu do triệt tiêu — chỉ xử lý vật lý mới giải quyết được.',
      ),
      H('Tai nghe và hệ thống tham chiếu'),
      Bullets([
        'Tai nghe: không có ảnh hưởng của phòng — tốt cho chi tiết, kiểm tra trầm; nhưng hình ảnh stereo “trong đầu” và khó đánh giá reverb.',
        'Plugin mô phỏng phòng/loa trên tai nghe giúp nghe gần với loa hơn.',
        'Kiểm tra trên: loa chính, tai nghe, tai nghe nhét tai, loa điện thoại, xe hơi.',
        'Nghe bài tham chiếu trên chính hệ thống của bạn để “hiệu chỉnh tai”.',
      ]),
      Fig(
        LoudnessCurveFig(),
        'Mix ở mức khoảng 75–85 dB SPL (vừa phải): tai nghe cân bằng nhất. Nghe quá nhỏ dễ thêm thừa bass, nghe quá to dễ mệt và thiếu cao.',
      ),
    ],
    practice: [
      PracticeTask(
        title: 'Đặt lại góc làm nhạc',
        goal: 'Tối ưu vị trí loa và chỗ ngồi.',
        steps: [
          'Đo chiều dài phòng, tính vị trí 38% từ tường trước.',
          'Đặt bàn và loa theo tam giác đều, tweeter ngang tai.',
          'Dùng mẹo gương tìm 2 điểm phản xạ bên.',
          'Nghe một bài quen thuộc trước và sau khi chỉnh.',
        ],
        checkpoint: 'Vocal nghe đứng giữa rõ ràng, trầm đều hơn.',
      ),
      PracticeTask(
        title: 'Quét tần số tìm room mode',
        goal: 'Nghe các đỉnh/hố trầm trong phòng.',
        toolId: 'freq_chart',
        steps: [
          'Mở Bản đồ tần số, phát lần lượt các tần số 40–200 Hz ở âm lượng vừa phải.',
          'Ghi lại tần số nào nghe to bất thường hoặc gần như mất.',
          'Di chuyển ghế 30 cm, nghe lại — kết quả thay đổi thế nào?',
        ],
        checkpoint: 'Bạn tìm được ít nhất một tần số đỉnh và một tần số hố trong phòng.',
      ),
    ],
    quiz: [
      QuizQuestion(
        'Góc giữa hai loa và người nghe khi đặt chuẩn?',
        ['30°', '60° (tam giác đều)', '90°', '180°'],
        1,
        'Tam giác đều cho hình ảnh stereo chính xác.',
      ),
      QuizQuestion(
        'Room mode gây ra vấn đề chủ yếu ở vùng?',
        ['Treble trên 10 kHz', 'Trầm dưới ~300 Hz', 'Trung 1–2 kHz', 'Không vùng nào'],
        1,
        'Sóng dài của âm trầm tạo sóng đứng.',
      ),
      QuizQuestion('Bass trap nên đặt ở?', ['Giữa trần', 'Các góc phòng', 'Sau màn hình', 'Dưới ghế'], 1, 'Năng lượng trầm dồn về góc.'),
      QuizQuestion(
        'Phần mềm hiệu chỉnh phòng KHÔNG làm được gì?',
        ['Giảm đỉnh trầm', 'Lấp đầy hố triệt tiêu sâu', 'Đo đáp tuyến', 'Tạo EQ bù'],
        1,
        'Hố do triệt tiêu không thể bù bằng EQ.',
      ),
      QuizQuestion(
        'Mút trứng mỏng có xử lý được ù trầm không?',
        ['Có, hoàn toàn', 'Không, nó chỉ hấp thụ tần số cao', 'Chỉ khi dán trần', 'Chỉ khi sơn đen'],
        1,
        'Cần bass trap dày cho vùng trầm.',
      ),
    ],
  ),
  // ================================================================
  Lesson(
    id: 'e12',
    title: 'Sound design bass hiện đại: Reese, Growl, Wobble',
    summary: 'Thiết kế bass cho drum & bass, dubstep, bass music: detune, LFO wobble, FM growl, distortion chain, resampling và mix bass rộng mà sub vẫn mono.',
    minutes: 28,
    objectives: [
      'Tạo Reese bass bằng detune và filter chuyển động',
      'Tạo wobble bằng LFO đồng bộ tempo và growl bằng FM + distortion',
      'Tách sub và mid-bass để bass vừa dữ dội vừa sạch',
    ],
    theory: [
      H('Kiến trúc của bass hiện đại'),
      P(
        'Bass trong dubstep, DnB, bass house thường gồm hai phần tách biệt: Sub (sine sạch, mono, dưới ~100 Hz) mang sức nặng; Mid-bass (100 Hz–5 kHz) mang tính cách — méo, chuyển động, rộng. Tách hai phần giúp làm mid-bass dữ dội tùy ý mà không phá low-end.',
      ),
      Fig(
        SpectrumFig([('Sub (sine, mono)', 30, 100), ('Mid-bass (méo, rộng)', 100, 5000), ('Kick', 45, 120)]),
        'Tách lớp theo tần số: sub và kick chia sẻ vùng thấp nhờ sidechain; mid-bass chiếm vùng giữa.',
      ),
      Fig(
        FlowFig(['Sub sine', 'Mid-bass synth', 'Distortion chain', 'EQ + HPF 100 Hz', 'Bass Bus (sub mono)']),
        'Đường đi: sub đi thẳng vào bus; mid-bass qua chuỗi méo rồi cắt trầm trước khi gộp.',
      ),
      H('Reese bass'),
      P(
        'Hai (hoặc nhiều) sóng saw lệch cao độ nhẹ (detune 10–30 cent). Sự lệch tạo “phách” (beating) — âm thanh cuồn cuộn, quay vòng. Thêm low-pass filter chuyển động chậm là có Reese kinh điển của DnB.',
      ),
      Fig(
        SinesFig([('Saw 1', 6, 0.7, 0), ('Saw 2 (detune)', 6.6, 0.7, 0)], sum: true),
        'Hai sóng gần giống nhau cộng lại: lúc cùng pha thì to, lúc lệch pha thì nhỏ → biên độ “phập phồng” chậm. Đó là chuyển động của Reese.',
      ),
      H('Wobble – LFO đồng bộ tempo'),
      P(
        'Gắn LFO vào filter cutoff (và/hoặc âm lượng), đồng bộ theo tempo: 1/4, 1/8, 1/8 triplet, 1/16. Đổi tốc độ LFO theo nhịp chính là “lời nói” của bass dubstep.',
      ),
      Fig(
        AutoFig(
          [
            (0, 0.1),
            (0.125, 0.9),
            (0.25, 0.1),
            (0.375, 0.9),
            (0.5, 0.1),
            (0.5625, 0.9),
            (0.625, 0.1),
            (0.6875, 0.9),
            (0.75, 0.1),
            (0.78, 0.9),
            (0.81, 0.1),
            (0.84, 0.9),
            (0.875, 0.1),
            (0.9, 0.9),
            (0.93, 0.1),
            (0.96, 0.9),
            (1, 0.1),
          ],
          param: 'LFO → Cutoff',
          sections: ['1/4', '1/8', '1/16'],
        ),
        'Wobble: LFO mở–đóng filter, tốc độ tăng dần từ 1/4 lên 1/8 rồi 1/16 — bass “nói” nhanh hơn.',
      ),
      H('Growl – FM + formant + distortion'),
      Bullets([
        'FM: một oscillator điều chế tần số oscillator khác → nhiều hài âm “kim loại”.',
        'Formant filter / vowel filter: tạo tiếng “a–o–u” như giọng nói.',
        'Automation vị trí wavetable/FM amount theo nhịp → tiếng gầm biến đổi.',
        'Resample nhiều vòng: bounce → méo → cắt → bounce lại.',
      ]),
      H('Chuỗi distortion'),
      Fig(ShaperFig(drive: 4), 'Mỗi kiểu méo tạo hài âm khác nhau; xếp nhiều tầng nhẹ thường tốt hơn một tầng thật nặng.'),
      TableBlock([
        ['Bước', 'Plugin', 'Mục đích'],
        ['1', 'Soft saturation (tube/tape)', 'Thêm hài âm ấm'],
        ['2', 'EQ', 'Cắt bớt vùng đục 200–400 Hz trước khi méo nặng'],
        ['3', 'Distortion/waveshaper', 'Tạo “răng”'],
        ['4', 'OTT / multiband compressor', 'Nén mạnh từng dải → dày, sáng, “hiện đại”'],
        ['5', 'EQ cuối + HPF 100 Hz', 'Gọn gàng, nhường sub'],
      ]),
      H('Stereo cho bass'),
      Fig(
        PanFig([('Sub', 0, 0.1), ('Mid-bass', 0, 0.35), ('Mid-bass rộng (L)', -0.6, 0.5), ('Mid-bass rộng (R)', 0.6, 0.5)]),
        'Sub mono tuyệt đối ở giữa; mid-bass có thể rộng (chorus, unison) nhưng chỉ từ ~150 Hz trở lên.',
      ),
      H('Sidechain & mix'),
      Fig(DuckFig(depth: 0.9), 'Bass music thường sidechain rất sâu theo kick (cả sub lẫn mid-bass) để kick xuyên qua bức tường bass.'),
      Bullets([
        'Tune sub theo giọng bài, kiểm tra nốt thấp nhất không dưới ~30 Hz.',
        'Kiểm tra mono: mid-bass rộng không được làm mất năng lượng khi gộp mono.',
        'So sánh với bài tham chiếu cùng thể loại ở cùng loudness — bass music rất dễ “thừa” 200–500 Hz.',
      ]),
      Warn('Nghe bass méo nặng lâu rất mệt tai và dễ “quen” với tiếng gắt. Nghỉ 5 phút mỗi 30–45 phút và giữ âm lượng vừa phải.'),
    ],
    practice: [
      PracticeTask(
        title: 'Reese trong Synth Lab',
        goal: 'Tạo bass cuồn cuộn bằng detune.',
        toolId: 'synth',
        steps: [
          'Mở Synth Lab, chọn sóng Saw, tăng unison và detune.',
          'Hạ cutoff khoảng 400–800 Hz, chơi nốt thấp (E1–A1).',
          'Thay đổi cutoff chậm khi giữ nốt để nghe chuyển động.',
        ],
        checkpoint: 'Bạn nghe được tiếng “phập phồng” do detune.',
      ),
      PracticeTask(
        title: 'Drop bass music',
        goal: 'Ghép sub + mid-bass + sidechain trong bố cục.',
        toolId: 'sequencer',
        steps: [
          'Mở Beat Studio, chọn âm sắc bass dày (Reese/Wobble nếu có), tempo 140 hoặc 174.',
          'Viết bass theo half-time với kick ở phách 1, snare ở phách 3.',
          'Tăng sidechain lên cao trong bảng FX.',
          'Dựng Build-up (mở filter + riser) → Drop.',
        ],
        checkpoint: 'Drop có kick rõ ràng xuyên qua bass dày.',
      ),
    ],
    quiz: [
      QuizQuestion(
        'Vì sao tách sub và mid-bass?',
        ['Để bass nhỏ hơn', 'Méo mid-bass tùy ý mà sub vẫn sạch, mono', 'Vì DAW yêu cầu', 'Để tiết kiệm CPU'],
        1,
        'Mỗi phần có nhiệm vụ riêng.',
      ),
      QuizQuestion(
        'Reese bass được tạo chủ yếu bằng?',
        ['Một sóng sine', 'Hai sóng saw detune nhẹ', 'Noise', 'Reverb dài'],
        1,
        'Detune tạo beating cuồn cuộn.',
      ),
      QuizQuestion(
        'Wobble được tạo bằng?',
        ['LFO điều khiển cutoff đồng bộ tempo', 'Tăng âm lượng', 'Đảo phase', 'Compressor ratio 1:1'],
        0,
        'LFO mở/đóng filter theo nhịp.',
      ),
      QuizQuestion(
        'Stereo cho bass nên?',
        ['Sub rộng, mid mono', 'Sub mono, mid-bass có thể rộng', 'Tất cả rộng tối đa', 'Pan bass hẳn sang trái'],
        1,
        'Sub mono để an toàn, mid-bass rộng để ấn tượng.',
      ),
      QuizQuestion(
        'OTT/multiband compression trong bass music giúp?',
        ['Làm bass nhỏ lại', 'Nén mạnh từng dải → dày, sáng', 'Tạo reverb', 'Đổi giọng'],
        1,
        'Đặc trưng âm thanh “hiện đại” của bass music.',
      ),
    ],
  ),
];
