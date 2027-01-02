import '../../models/course.dart';

/// Bài 7–12 của cấp Nâng cao.
const advancedMoreLessons = <Lesson>[
  // ================================================================
  Lesson(
    id: 'a7',
    title: 'Bus, Send & Routing',
    summary: 'Gộp kênh vào bus, kênh hiệu ứng dùng chung, pre/post fader và sơ đồ routing của một project chuyên nghiệp.',
    minutes: 22,
    objectives: [
      'Dùng bus để xử lý chung một nhóm nhạc cụ',
      'Thiết lập kênh send/return cho reverb và delay',
      'Hiểu khác biệt pre-fader và post-fader send',
    ],
    theory: [
      H('Routing là gì?'),
      P(
        'Routing là “sơ đồ đường ống” quyết định âm thanh đi từ đâu tới đâu trong mixer. Project nhỏ có thể để mọi kênh đổ thẳng vào Master; project 40–80 kênh thì cần sắp xếp, nếu không bạn sẽ lạc trong rừng fader.',
      ),
      H('Bus (Group)'),
      P(
        'Bus là một kênh nhận tín hiệu từ nhiều kênh khác. Ví dụ: kick, snare, hi-hat, tom → Drum Bus. Khi đó một fader điều khiển âm lượng cả bộ trống, và một compressor trên bus giúp các tiếng trống “dính” vào nhau (glue).',
      ),
      Fig(
        BusFig(['Kick', 'Snare', 'Hi-hat', 'Tom'], bus: 'Drum Bus'),
        'Bốn kênh trống đổ vào Drum Bus, Drum Bus đổ vào Master. Chỉnh một fader bus = chỉnh cả bộ trống mà vẫn giữ tỉ lệ bên trong.',
      ),
      TableBlock([
        ['Bus thường gặp', 'Gồm', 'Xử lý gợi ý'],
        ['Drum Bus', 'Kick, snare, hat, perc', 'Glue compressor nhẹ, saturation'],
        ['Bass Bus', 'Sub, bass synth, 808', 'EQ chung, mono dưới 120 Hz'],
        ['Music Bus', 'Piano, guitar, pad, synth', 'EQ nhường chỗ vocal (giảm 2–4 kHz nhẹ)'],
        ['Vocal Bus', 'Lead, double, harmony, adlib', 'Compressor, de-esser chung'],
      ]),
      H('Send / Return (kênh hiệu ứng)'),
      P(
        'Thay vì gắn reverb vào từng kênh (insert), bạn tạo MỘT kênh Reverb (gọi là return/aux) đặt 100% wet, rồi từ các kênh gửi (send) một lượng tín hiệu sang. Núm send càng cao, nhạc cụ đó càng “xa”.',
      ),
      Fig(
        BusFig(['Vocal', 'Snare', 'Piano'], bus: 'Kênh gốc (dry)', send: 'Return: Reverb'),
        'Nét liền: tín hiệu gốc. Nét đứt: lượng gửi sang reverb. Cả ba nhạc cụ chung một “căn phòng” → mix gắn kết, tốn ít CPU.',
      ),
      Bullets([
        'Trên kênh return: plugin reverb/delay để Mix = 100% wet.',
        'Có thể EQ ngay trên return: cắt trầm dưới 200–300 Hz và bớt cao trên 8 kHz để reverb không làm đục mix.',
        'Thường có 2–4 return: Reverb ngắn (room), Reverb dài (hall/plate), Delay 1/4, Delay 1/8 chấm.',
      ]),
      H('Pre-fader và Post-fader'),
      TableBlock([
        ['Kiểu send', 'Lượng gửi phụ thuộc fader?', 'Dùng cho'],
        ['Post-fader (mặc định)', 'Có — kéo fader xuống, reverb cũng nhỏ theo', 'Reverb, delay trong mix'],
        ['Pre-fader', 'Không — fader về 0 vẫn gửi đủ', 'Mix tai nghe cho ca sĩ, hiệu ứng “chỉ còn reverb”'],
      ]),
      Tip('Hiệu ứng thú vị: dùng send pre-fader rồi kéo fader kênh gốc về 0 — chỉ còn tiếng reverb “ma mị”, rất hay cho intro/outro.'),
      H('Sơ đồ project gọn gàng'),
      Fig(
        FlowFig(
          ['Kênh nhạc cụ', 'Bus nhóm', 'Mix Bus', 'Master'],
          notes: ['30–80 kênh', 'Drums, Bass, Music, Vocal', 'xử lý nhẹ toàn bài', 'đầu ra cuối'],
        ),
        'Cấu trúc kim tự tháp: nhiều kênh → vài bus → một Mix Bus → Master.',
      ),
      Bullets([
        'Tô màu: trống đỏ, bass cam, hòa âm xanh lá, vocal xanh dương, FX tím.',
        'Đặt tên ngắn gọn: “KICK”, “SNR”, “VOX LEAD”, “VERB HALL”.',
        'Lưu routing này thành template để mỗi bài mới không phải làm lại.',
      ]),
      Warn(
        'Vòng lặp feedback: nếu kênh A gửi sang B và B lại gửi về A, âm thanh sẽ tự khuếch đại vô hạn — cực kỳ nguy hiểm cho tai và loa. Luôn để âm lượng nhỏ khi thử routing mới.',
      ),
    ],
    practice: [
      PracticeTask(
        title: 'Dựng template routing',
        goal: 'Tạo project mẫu có bus và return dùng cho mọi bài sau.',
        steps: [
          'Trong DAW, tạo 4 bus: Drums, Bass, Music, Vocal.',
          'Tạo 2 return: Reverb (plate, decay 1.8 s) và Delay (1/8 chấm).',
          'Cắt trầm dưới 250 Hz trên cả hai return.',
          'Tô màu, đặt tên, lưu thành template.',
        ],
        checkpoint: 'Mở template là có sẵn bus và return, chỉ việc làm nhạc.',
      ),
      PracticeTask(
        title: 'Một reverb cho cả beat',
        goal: 'So sánh insert reverb và send reverb.',
        toolId: 'sequencer',
        steps: [
          'Mở Beat Studio, mở bảng FX.',
          'Chỉnh Reverb lead và Reverb hợp âm — đây chính là lượng send tới một reverb chung.',
          'Thử để hợp âm nhiều reverb, lead ít: lead nghe gần, hợp âm lùi ra sau.',
        ],
        checkpoint: 'Bạn tạo được chiều sâu: lead ở trước, hợp âm ở sau.',
      ),
    ],
    quiz: [
      QuizQuestion(
        'Lợi ích chính của Drum Bus?',
        ['Tăng tempo', 'Điều khiển và xử lý chung cả bộ trống', 'Tự viết pattern', 'Tắt hi-hat'],
        1,
        'Bus gộp kênh để chỉnh âm lượng và xử lý chung.',
      ),
      QuizQuestion(
        'Reverb trên kênh return nên để Mix bao nhiêu?',
        ['0% wet', '50%', '100% wet', 'Tùy, luôn 30%'],
        2,
        'Lượng reverb được điều khiển bằng send, nên return để 100% wet.',
      ),
      QuizQuestion(
        'Send pre-fader khác post-fader thế nào?',
        ['Pre-fader không phụ thuộc vị trí fader kênh', 'Pre-fader to hơn', 'Post-fader là mono', 'Không khác'],
        0,
        'Pre-fader gửi trước fader, nên kéo fader không ảnh hưởng lượng gửi.',
      ),
      QuizQuestion(
        'Vì sao nên cắt trầm trên kênh reverb?',
        ['Để reverb không làm đục phần trầm', 'Để reverb to hơn', 'Vì reverb không có trầm', 'Để tiết kiệm CPU'],
        0,
        'Reverb ở vùng trầm làm mix ù, đục.',
      ),
      QuizQuestion(
        'Kênh A gửi sang B, B gửi lại A gây ra gì?',
        ['Âm thanh rõ hơn', 'Vòng lặp feedback nguy hiểm', 'Stereo rộng hơn', 'Không có gì'],
        1,
        'Feedback tự khuếch đại, có thể hại tai và loa.',
      ),
    ],
  ),
  // ================================================================
  Lesson(
    id: 'a8',
    title: 'Saturation & Distortion',
    summary: 'Hài âm, các kiểu saturation (tape, tube, transistor, bitcrush) và cách dùng để âm thanh ấm, dày, nổi bật.',
    minutes: 22,
    objectives: [
      'Hiểu saturation tạo hài âm thế nào',
      'Phân biệt saturation mềm và distortion cứng',
      'Dùng saturation để bass nghe rõ trên loa nhỏ và vocal nổi bật',
    ],
    theory: [
      H('Saturation là gì?'),
      P(
        'Khi bạn đẩy tín hiệu quá mức một thiết bị analog (băng từ, đèn điện tử, transistor), đỉnh sóng bị “bo tròn” lại. Việc bẻ cong đó tạo thêm các tần số mới — hài âm — làm âm thanh ấm, dày và nghe to hơn mà đỉnh không tăng.',
      ),
      Fig(
        ShaperFig(drive: 3),
        'Trái: đường truyền vào→ra. Nét đứt là “sạch”; đường cong mềm (tape/tube) bo dần; đường cứng cắt phẳng. Phải: sóng sine sau khi đi qua mỗi kiểu.',
      ),
      H('Hài âm chẵn và lẻ'),
      Fig(
        HarmonicsFig([1, 0.35, 0.05, 0.18, 0.03, 0.09, 0.02, 0.05], title: 'Tube: nhiều hài âm chẵn (2f, 4f…)'),
        'Hài âm chẵn cách nốt gốc quãng 8 và quãng 8+5 → nghe ấm, “ngọt”, hòa hợp.',
      ),
      Fig(
        HarmonicsFig([1, 0.03, 0.33, 0.02, 0.2, 0.02, 0.14, 0.01], title: 'Clip cứng / transistor: chủ yếu hài âm lẻ'),
        'Hài âm lẻ nghe gắt, “có cạnh”, hung hăng hơn — hợp guitar rock, bass dubstep.',
      ),
      H('Các kiểu saturation'),
      TableBlock([
        ['Kiểu', 'Âm sắc', 'Dùng cho'],
        ['Tape (băng từ)', 'Ấm, mượt, bo tròn transient, hơi giảm cao', 'Mix bus, trống, toàn bài “vintage”'],
        ['Tube (đèn)', 'Ấm, dày, hài âm chẵn', 'Vocal, bass, synth'],
        ['Transistor / Console', 'Rõ, có lực, hơi gắt', 'Trống, guitar'],
        ['Distortion / Fuzz', 'Méo nặng, rất nhiều hài âm', 'Guitar rock, bass dữ dội'],
        ['Bitcrusher', 'Giảm bit/sample rate → tiếng “game”, rè số', 'Hiệu ứng lo-fi, chiptune'],
      ]),
      H('Ứng dụng thực tế'),
      Bullets([
        'Bass 808/sub nghe được trên điện thoại: saturation tạo hài âm ở 100–400 Hz, não “tự suy ra” nốt gốc (hiện tượng missing fundamental).',
        'Vocal nổi bật trong mix dày: một chút saturation thay vì tăng EQ cao.',
        'Trống mạnh mẽ hơn: tape saturation trên Drum Bus bo bớt đỉnh, làm âm lượng trung bình cao hơn.',
        'Synth pad quá “sạch số”: thêm tape để có chút ấm và chuyển động.',
      ]),
      Fig(
        SpectrumFig([('Sub gốc (điện thoại không phát được)', 30, 60), ('Hài âm tạo bởi saturation', 90, 400)], bands: true),
        'Saturation thêm hài âm phía trên sub → loa nhỏ vẫn “nghe thấy” bass.',
      ),
      H('Các núm quen thuộc'),
      Bullets([
        'Drive: lượng đẩy vào — càng cao càng méo.',
        'Mix (dry/wet): trộn tín hiệu gốc với tín hiệu méo — cách an toàn để saturation “kín đáo”.',
        'Output: bù lại âm lượng (saturation làm tiếng to hơn → dễ tưởng là hay hơn).',
        'Tone/Filter: lọc bớt phần cao gắt sau khi méo.',
      ]),
      Warn('Luôn so sánh khi cân bằng âm lượng (bypass với output đã bù). Tai người luôn thích tiếng to hơn — đừng để bị đánh lừa.'),
      Tip(
        'Parallel saturation: gửi bass sang kênh méo thật nặng, cắt trầm dưới 200 Hz ở kênh đó, rồi trộn nhỏ vào. Sub vẫn sạch, phía trên có “răng”.',
      ),
    ],
    practice: [
      PracticeTask(
        title: 'Nghe hài âm',
        goal: 'Phân biệt âm sắc của các dạng sóng do khác hài âm.',
        toolId: 'synth',
        steps: [
          'Trong Synth Lab chơi một nốt bằng sóng Sine (không có hài âm).',
          'Đổi sang Triangle, Square, Saw — lần lượt nhiều hài âm hơn.',
          'Mô tả bằng lời: tròn, mềm, rỗng, sáng…',
        ],
        checkpoint: 'Bạn liên hệ được “nhiều hài âm” với “sáng/gắt”.',
      ),
      PracticeTask(
        title: 'Làm 808 nghe được trên điện thoại',
        goal: 'Dùng saturation cho bass.',
        steps: [
          'Trong DAW, tạo một 808/sub sine ở nốt F1.',
          'Nghe bằng loa điện thoại hoặc laptop: gần như không nghe thấy.',
          'Thêm saturation (tube/tape), tăng drive tới khi nghe rõ trên loa nhỏ.',
          'Bù output, so sánh bypass ở cùng âm lượng.',
        ],
        checkpoint: '808 nghe được trên loa nhỏ mà sub vẫn đầy trên tai nghe.',
      ),
    ],
    quiz: [
      QuizQuestion(
        'Saturation làm gì với âm thanh?',
        ['Xóa hài âm', 'Thêm hài âm bằng cách bẻ cong đỉnh sóng', 'Đổi tempo', 'Tăng sample rate'],
        1,
        'Bẻ cong đường truyền tạo tần số mới.',
      ),
      QuizQuestion(
        'Hài âm chẵn thường nghe?',
        ['Gắt, chói', 'Ấm, hòa hợp', 'Không nghe được', 'Như tiếng ồn'],
        1,
        'Hài âm chẵn là quãng 8 và các quãng thuận.',
      ),
      QuizQuestion(
        'Vì sao saturation giúp 808 nghe được trên loa nhỏ?',
        ['Vì tăng sub', 'Vì tạo hài âm ở tần số cao hơn mà loa nhỏ phát được', 'Vì đổi giọng 808', 'Vì làm 808 stereo'],
        1,
        'Não tự suy ra nốt gốc từ các hài âm (missing fundamental).',
      ),
      QuizQuestion(
        'Bitcrusher tạo âm thanh kiểu gì?',
        ['Ấm áp vintage', 'Rè số, kiểu game cũ', 'Reverb dài', 'Stereo rộng'],
        1,
        'Giảm bit depth/sample rate → tiếng lo-fi số.',
      ),
      QuizQuestion(
        'Khi so sánh bật/tắt saturation cần lưu ý?',
        ['Bản bật luôn hay hơn', 'Cân bằng âm lượng hai bản', 'Tắt tai nghe', 'Nghe ở âm lượng tối đa'],
        1,
        'Tiếng to hơn luôn có vẻ hay hơn — phải bù output.',
      ),
    ],
  ),
  // ================================================================
  Lesson(
    id: 'a9',
    title: 'Automation & Chuyển đoạn',
    summary: 'Vẽ automation cho âm lượng, filter, hiệu ứng; build-up, riser, drop, fill và các kỹ thuật chuyển đoạn chuyên nghiệp.',
    minutes: 24,
    objectives: [
      'Vẽ và chỉnh automation cho mọi tham số',
      'Dựng build-up hiệu quả bằng filter, riser, trống dồn',
      'Dùng 5 kỹ thuật chuyển đoạn để bài không bị “gãy”',
    ],
    theory: [
      H('Automation là gì?'),
      P(
        'Automation là ghi lại sự thay đổi của một núm theo thời gian. Thay vì ngồi vặn núm mỗi lần phát, bạn “vẽ” đường đi của núm và DAW tự vặn giúp. Gần như mọi tham số đều automation được: âm lượng, pan, cutoff, reverb, thậm chí tempo.',
      ),
      Fig(
        AutoFig([(0, 0.15), (0.5, 0.15), (0.95, 0.95), (1, 0.95)], param: 'Low-pass cutoff', sections: ['Verse', 'Build-up', 'Drop']),
        'Kinh điển nhất: filter mở dần trong build-up, để tới drop thì âm thanh “bung” sáng hoàn toàn.',
      ),
      H('Các kiểu automation thường dùng'),
      TableBlock([
        ['Tham số', 'Tác dụng', 'Ví dụ'],
        ['Âm lượng', 'Làm nổi/lùi một phần', 'Volume ride vocal, fade in/out'],
        ['Filter cutoff', 'Mở/đóng độ sáng', 'Build-up, intro “nghe qua tường”'],
        ['Send reverb/delay', 'Tạo đuôi vang ở cuối câu', 'Delay throw ở từ cuối câu hát'],
        ['Pan', 'Chuyển động trái–phải', 'Hiệu ứng lia, percussion bay quanh'],
        ['Pitch', 'Tiếng trượt lên/xuống', 'Riser, “tape stop”'],
        ['Tham số synth', 'Âm sắc chuyển động', 'Wavetable position, resonance'],
      ]),
      H('Build-up: tích tụ năng lượng'),
      Fig(
        EnergyFig([('Breakdown', 8, 2), ('Build-up', 8, 4), ('Drop', 16, 5), ('Verse', 16, 3)]),
        'Build-up thường 4–8 ô nhịp, năng lượng tăng dần, rồi “xả” ở drop.',
      ),
      Bullets([
        'Filter mở dần (low-pass) hoặc high-pass kéo lên làm mất dần bass → tạo cảm giác hẫng.',
        'Riser/white noise sweep tăng âm lượng và cao độ.',
        'Trống dồn: snare 1/4 → 1/8 → 1/16 → 1/32 (snare roll).',
        'Ô nhịp cuối: cắt hết trống và bass (khoảng lặng 1 phách) ngay trước drop — sự im lặng làm drop mạnh hơn.',
      ]),
      Fig(
        GridFig([
          GridRow('Ô 1', 'x...x...x...x...'),
          GridRow('Ô 2', 'x.x.x.x.x.x.x.x.'),
          GridRow('Ô 3', 'xxxxxxxxxxxxxxxx'),
          GridRow('Ô 4', 'xxxxxxxxxxxx....'),
        ]),
        'Snare roll qua 4 ô nhịp: mật độ tăng gấp đôi mỗi ô, ô cuối dừng sớm tạo khoảng lặng trước drop.',
      ),
      H('5 kỹ thuật chuyển đoạn'),
      Bullets([
        'Drum fill: một đoạn trống dồn ở ô nhịp cuối, báo hiệu đoạn mới.',
        'Riser & Downlifter: riser trước đoạn mạnh, downlifter (tiếng trượt xuống) sau đoạn mạnh.',
        'Reverse cymbal/reverse reverb: âm thanh “hút vào” ngay trước phách 1.',
        'Impact/Crash ở phách 1 của đoạn mới: đánh dấu rõ ràng.',
        'Khoảng lặng (stop/break): cắt mọi thứ trong nửa phách đến 1 phách.',
      ], numbered: true),
      H('Delay throw: automation tinh tế'),
      P(
        'Chỉ bật send delay ở từ cuối của câu hát (tăng send lên trong 1 phách rồi trả về 0). Từ đó vang lặp lại lấp chỗ trống giữa hai câu mà không làm rối các câu khác.',
      ),
      Fig(
        AutoFig([(0, 0), (0.7, 0), (0.72, 0.85), (0.85, 0.85), (0.87, 0), (1, 0)], param: 'Send → Delay'),
        'Send delay chỉ mở ở từ cuối câu (“…em ơi”) rồi đóng lại.',
      ),
      Tip(
        'Vẽ automation theo dạng đường cong (curve) thay vì đường thẳng: tai người cảm nhận âm lượng theo logarit, nên fade cong nghe tự nhiên hơn.',
      ),
      Warn('Nhớ đặt lại giá trị ở đầu đoạn sau. Lỗi phổ biến: filter đóng ở build-up nhưng quên mở lại, khiến cả drop bị tối.'),
    ],
    practice: [
      PracticeTask(
        title: 'Build-up trong Beat Studio',
        goal: 'Dựng một build-up hoàn chỉnh với automation.',
        toolId: 'sequencer',
        steps: [
          'Chuyển sang chế độ Bài hát, thêm các đoạn: Verse – Build-up – Drop.',
          'Đoạn Build-up: chọn automation “Mở filter”, bật Riser.',
          'Đoạn Drop: dùng pattern B dày hơn, automation “Không”.',
          'Nghe cả bài và chỉnh số ô nhịp build-up (4 hoặc 8).',
        ],
        checkpoint: 'Drop nghe “bung” rõ ràng sau build-up.',
      ),
      PracticeTask(
        title: 'Lập kế hoạch chuyển đoạn',
        goal: 'Chọn kỹ thuật chuyển đoạn cho từng chỗ nối.',
        toolId: 'arrange',
        steps: [
          'Mở công cụ Bố cục bài hát, chọn một mẫu bố cục.',
          'Với mỗi chỗ nối giữa hai đoạn, ghi một kỹ thuật (fill, riser, stop, impact…).',
          'Đảm bảo không lặp lại một kỹ thuật quá 2 lần liên tiếp.',
        ],
        checkpoint: 'Bố cục có kế hoạch chuyển đoạn đa dạng.',
      ),
    ],
    quiz: [
      QuizQuestion(
        'Automation là gì?',
        ['Tự động viết hợp âm', 'Ghi lại sự thay đổi của tham số theo thời gian', 'Tự mix bài', 'Đổi tempo'],
        1,
        'Automation “vẽ” đường đi của núm.',
      ),
      QuizQuestion(
        'Kỹ thuật kinh điển trong build-up?',
        ['Filter mở dần + snare roll', 'Tắt mọi âm thanh 8 ô nhịp', 'Giảm tempo', 'Pan hết sang trái'],
        0,
        'Filter mở, riser, trống dồn tích tụ năng lượng.',
      ),
      QuizQuestion(
        'Delay throw là?',
        ['Delay bật suốt bài', 'Chỉ mở send delay ở từ cuối câu hát', 'Ném micro', 'Delay ngược'],
        1,
        'Chỉ một từ được vang lặp lại.',
      ),
      QuizQuestion(
        'Vì sao khoảng lặng ngay trước drop hiệu quả?',
        ['Tiết kiệm CPU', 'Tạo tương phản khiến drop mạnh hơn', 'Để ca sĩ thở', 'Bắt buộc theo luật'],
        1,
        'Im lặng tạo kỳ vọng và tương phản.',
      ),
      QuizQuestion(
        'Lỗi phổ biến khi automation filter?',
        ['Mở filter quá nhanh', 'Quên mở lại filter ở đoạn sau', 'Dùng low-pass', 'Vẽ đường cong'],
        1,
        'Phải trả tham số về giá trị đúng ở đoạn tiếp theo.',
      ),
    ],
  ),
  // ================================================================
  Lesson(
    id: 'a10',
    title: 'Mix trống chuyên sâu',
    summary: 'EQ, nén, transient, bus trống và parallel compression cho kick, snare, hi-hat.',
    minutes: 25,
    objectives: [
      'Biết vùng tần số quan trọng của kick, snare, hi-hat',
      'Dùng compressor và transient shaper để trống có lực',
      'Xây dựng drum bus với glue compression và parallel compression',
    ],
    theory: [
      H('Bản đồ tần số của trống'),
      Fig(
        SpectrumFig([
          ('Kick: sub & thân', 40, 120),
          ('Kick: “click”', 2500, 5000),
          ('Snare: thân', 150, 250),
          ('Snare: “crack”', 2000, 5000),
          ('Snare: dây', 5000, 10000),
          ('Hi-hat', 6000, 16000),
        ]),
        'Mỗi tiếng trống có hai “mặt”: phần trầm (thân, sức nặng) và phần cao (độ rõ, điểm nhấn).',
      ),
      TableBlock([
        ['Tiếng', 'Tăng để', 'Cắt để'],
        ['Kick', '50–80 Hz: sức nặng; 2–5 kHz: click rõ', '250–500 Hz: tiếng “bìa cát-tông”'],
        ['Snare', '150–250 Hz: thân dày; 3–5 kHz: crack', '400–800 Hz: tiếng “hộp”, ring khó chịu'],
        ['Hi-hat', '8–12 kHz: sáng', 'Dưới 300–500 Hz (high-pass)'],
        ['Tom', '80–200 Hz: thân', '300–600 Hz: đục'],
      ]),
      Fig(
        EqFig([
          EqBand(EqType.highPass, 30, q: 0.7, label: 'HPF 30'),
          EqBand(EqType.bell, 60, gain: 3, q: 1.2, label: 'Sức nặng'),
          EqBand(EqType.bell, 350, gain: -5, q: 1.5, label: 'Bớt “bìa”'),
          EqBand(EqType.bell, 3500, gain: 3, q: 1.2, label: 'Click'),
        ]),
        'EQ kick điển hình: hai “núi” (trầm và click) và một “thung lũng” ở giữa.',
      ),
      H('Transient – cú đánh đầu tiên'),
      P(
        'Transient là phần rất ngắn ngay đầu tiếng trống — “cú đập”. Phía sau là phần thân/đuôi (sustain). Điều khiển tỉ lệ hai phần này quyết định trống “đấm” hay “mềm”.',
      ),
      Bullets([
        'Transient shaper: núm Attack (tăng/giảm cú đập), núm Sustain (tăng/giảm đuôi).',
        'Compressor attack chậm (10–30 ms): để transient lọt qua rồi mới nén → trống “đấm” hơn.',
        'Compressor attack nhanh (< 1 ms): cắt transient → trống mềm, lùi lại.',
      ]),
      Fig(
        AdsrFig(attack: 0.002, decay: 0.12, sustain: 0.15, release: 0.15),
        'Hình dáng một tiếng trống: transient đột ngột, phần thân ngắn. Compressor attack chậm giữ phần nhọn này.',
      ),
      H('Nén từng tiếng'),
      Fig(
        CompFig(threshold: -18, ratio: 4),
        'Snare: ratio 3–5:1, attack 10–20 ms, release theo nhịp (100–200 ms), giảm 3–6 dB. Kick: tương tự nhưng thường nhẹ hơn.',
      ),
      H('Drum Bus: glue & parallel'),
      Fig(
        BusFig(['Kick', 'Snare', 'Hats', 'Perc'], bus: 'Drum Bus (glue)', send: 'Parallel: nén mạnh'),
        'Drum bus nén nhẹ (ratio 2:1, giảm 1–3 dB) để các tiếng “dính” nhau. Thêm kênh parallel nén thật mạnh (giảm 10–15 dB), trộn nhỏ → dày và có lực.',
      ),
      Bullets([
        'Glue compressor: attack 10–30 ms, release auto hoặc theo tempo, ratio 2:1.',
        'Parallel: attack nhanh, release nhanh, ratio 8:1+, có thể thêm saturation, rồi trộn 10–30%.',
        'Thường gửi kick, snare, tom sang parallel; ít gửi hi-hat (dễ chói).',
      ]),
      H('Sắp xếp không gian trống'),
      Fig(
        PanFig([
          ('Kick', 0, 0.15),
          ('Snare', 0, 0.25),
          ('Hi-hat', 0.35, 0.4),
          ('Tom cao', 0.45, 0.45),
          ('Tom thấp', -0.45, 0.45),
          ('Overhead/Crash', -0.6, 0.7),
        ]),
        'Kick và snare ở giữa; hi-hat, tom, cymbal chia hai bên như khi đứng trước bộ trống thật (góc nhìn khán giả hoặc tay trống — chọn một và giữ nhất quán).',
      ),
      Warn(
        'Reverb trên kick hầu như luôn làm đục low-end. Nếu muốn kick có không gian, dùng reverb rất ngắn và cắt trầm trên kênh reverb.',
      ),
    ],
    practice: [
      PracticeTask(
        title: 'Luyện tai vùng tần số trống',
        goal: 'Nhận ra các vùng tần số quan trọng.',
        toolId: 'eq_trainer',
        steps: ['Mở Luyện tai EQ.', 'Tập trung vào các dải thấp (60–250 Hz) và cao (2–8 kHz).', 'Làm 10 câu, ghi lại vùng bạn hay nhầm.'],
        checkpoint: 'Đạt ít nhất 6/10 câu đúng.',
      ),
      PracticeTask(
        title: 'Nghe tác dụng của compressor',
        goal: 'Hiểu attack chậm và nhanh ảnh hưởng transient thế nào.',
        toolId: 'compressor',
        steps: [
          'Mở Compressor Lab, chọn tín hiệu trống.',
          'Đặt attack nhanh nhất, nghe trước/sau.',
          'Đặt attack chậm (20–30 ms), nghe lại.',
          'Ghi lại: kiểu nào trống “đấm” hơn?',
        ],
        checkpoint: 'Bạn giải thích được vì sao attack chậm giữ được cú đập.',
      ),
    ],
    quiz: [
      QuizQuestion(
        'Tiếng “bìa cát-tông” của kick thường nằm ở?',
        ['20–40 Hz', '250–500 Hz', '8–12 kHz', '15 kHz'],
        1,
        'Cắt nhẹ vùng 250–500 Hz để kick sạch hơn.',
      ),
      QuizQuestion(
        'Compressor attack chậm làm trống?',
        ['Mềm hơn', 'Đấm hơn vì transient lọt qua', 'Mất hết bass', 'Lệch pha'],
        1,
        'Attack chậm để cú đập đi qua trước khi nén.',
      ),
      QuizQuestion(
        'Mục đích glue compression trên drum bus?',
        ['Làm trống thật to', 'Giúp các tiếng trống gắn kết', 'Đổi tempo', 'Thêm reverb'],
        1,
        'Nén nhẹ toàn bus tạo cảm giác một khối.',
      ),
      QuizQuestion(
        'Hi-hat thường được xử lý thế nào?',
        ['Tăng 60 Hz', 'High-pass phần trầm', 'Nén parallel thật nặng', 'Pan mono giữa và reverb dài'],
        1,
        'Hi-hat không cần trầm, cắt đi để mix sạch.',
      ),
      QuizQuestion(
        'Parallel compression thường trộn bao nhiêu?',
        ['100%', 'Khoảng 10–30%', '0%', 'Đúng 50%'],
        1,
        'Trộn nhỏ để thêm dày mà giữ tự nhiên.',
      ),
    ],
  ),
  // ================================================================
  Lesson(
    id: 'a11',
    title: 'Mix vocal chuyên sâu',
    summary: 'Chuỗi xử lý vocal từng bước: EQ, compressor nối tiếp, de-esser, không gian, double/harmony và automation.',
    minutes: 28,
    objectives: [
      'Xây dựng chuỗi xử lý vocal theo đúng thứ tự',
      'Dùng hai compressor nối tiếp và de-esser đúng cách',
      'Đặt vocal vào không gian và xử lý bè, adlib',
    ],
    theory: [
      H('Vocal là “ngôi sao” của bài'),
      P(
        'Người nghe phổ thông nghe vocal trước tiên. Mục tiêu: lời rõ ràng, âm lượng ổn định, nằm “trên” beat nhưng vẫn hòa vào nó. Mọi xử lý đều phục vụ mục tiêu đó.',
      ),
      Fig(
        FlowFig(['Clean-up', 'EQ cắt', 'Comp 1', 'De-esser', 'Comp 2', 'EQ màu', 'Saturation', 'Send: Verb/Delay']),
        'Chuỗi vocal điển hình. Sửa lỗi trước, kiểm soát động, rồi mới tô màu và đặt vào không gian.',
      ),
      H('1. Clean-up'),
      Bullets([
        'Cắt khoảng lặng, tiếng thở quá to (giảm 6–10 dB thay vì xóa hẳn để tự nhiên).',
        'Sửa cao độ nhẹ nhàng (tuning) nếu cần.',
        'Gain staging: đưa các đoạn hát về mức tương đối đều bằng clip gain trước khi nén.',
      ]),
      H('2. EQ cắt'),
      Fig(
        EqFig([
          EqBand(EqType.highPass, 90, q: 0.7, label: 'HPF 80–100'),
          EqBand(EqType.bell, 300, gain: -3, q: 1.4, label: 'Bớt đục'),
          EqBand(EqType.bell, 3000, gain: 2.5, q: 1, label: 'Rõ lời'),
          EqBand(EqType.highShelf, 10000, gain: 3, q: 0.7, label: 'Air'),
        ]),
        'Tổng hợp EQ vocal: high-pass bỏ ù, cắt nhẹ vùng đục, tăng nhẹ vùng rõ lời và “air”. Các con số chỉ là điểm bắt đầu — hãy nghe.',
      ),
      H('3. Hai compressor nối tiếp'),
      P('Thay vì một compressor nén 10 dB (dễ “bóp nghẹt”), dùng hai compressor mỗi cái nén 3–5 dB với vai trò khác nhau.'),
      TableBlock([
        ['', 'Compressor 1', 'Compressor 2'],
        ['Vai trò', 'Bắt các đỉnh to bất thường', 'Làm đều, tạo màu'],
        ['Kiểu', 'Nhanh (FET, kiểu 1176)', 'Mượt (Opto, kiểu LA-2A)'],
        ['Attack', 'Nhanh', 'Trung bình/chậm'],
        ['Giảm', '3–5 dB ở đỉnh', '2–4 dB liên tục'],
      ]),
      Fig(DynFig(threshold: 0.45, ratio: 4), 'Kết quả: câu hát nhỏ vẫn rõ, câu hát to không bị “gào” vào tai.'),
      H('4. De-esser'),
      P('Âm “s”, “x”, “ch” rất chói ở 5–9 kHz, càng nổi sau khi nén và tăng air. De-esser là compressor chỉ phản ứng ở vùng đó.'),
      Fig(
        EqFig([EqBand(EqType.bell, 7000, gain: -6, q: 2, label: 'De-ess ~7 kHz (chỉ khi có “s”)')]),
        'De-esser chỉ giảm vùng 5–9 kHz trong khoảnh khắc có âm xì, phần còn lại giữ nguyên.',
      ),
      H('5. Không gian'),
      Bullets([
        'Reverb plate ngắn–vừa (1–1.8 s), pre-delay 20–40 ms để lời không bị nhòe.',
        'Delay 1/4 hoặc 1/8 chấm, trộn rất nhỏ — vocal nghe “sang” mà không thấy rõ delay.',
        'EQ trên kênh reverb: cắt dưới 300 Hz, trên 8 kHz.',
        'Sidechain reverb bằng chính vocal (ducking): reverb nhỏ đi khi đang hát, nở ra khi nghỉ.',
      ]),
      Fig(EchoFig(reverb: true), 'Pre-delay tách lời hát khỏi phần vang → rõ lời mà vẫn có không gian.'),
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
        'Lead ở giữa, gần nhất. Double nhỏ hơn và pan nhẹ; harmony rộng hơn, xa hơn; adlib lùi sâu với nhiều reverb/delay.',
      ),
      Bullets([
        'Double: hát lại y hệt, đặt nhỏ hơn lead 6–10 dB, high-pass cao hơn.',
        'Harmony: hát bè quãng 3/quãng 5, nén mạnh và de-ess kỹ hơn lead.',
        'Adlib: tiếng phụ (“yeah”, “oh”), pan hai bên, nhiều hiệu ứng.',
      ]),
      H('7. Automation'),
      P(
        'Bước cuối và quan trọng nhất: vẽ automation âm lượng từng câu, từng từ để vocal luôn đứng đúng chỗ trên beat. Đây là thứ phân biệt mix vocal nghiệp dư và chuyên nghiệp.',
      ),
      Tip('Mix vocal ở âm lượng nhỏ: nếu ở mức thì thầm bạn vẫn nghe rõ từng chữ, vocal đã đủ to.'),
    ],
    practice: [
      PracticeTask(
        title: 'Chuỗi vocal 7 bước',
        goal: 'Thực hành toàn bộ quy trình trên một bản thu.',
        steps: [
          'Chọn một bản vocal (tự thu hoặc acapella miễn phí).',
          'Làm lần lượt: clean-up → EQ cắt → comp 1 → de-esser → comp 2 → EQ màu → send reverb/delay.',
          'Sau mỗi bước, bypass để nghe khác biệt (cân bằng âm lượng).',
          'Vẽ automation âm lượng cho ít nhất 8 câu.',
        ],
        checkpoint: 'Vocal rõ lời, đều, không chói “s”, có không gian.',
      ),
      PracticeTask(
        title: 'Kiểm tra checklist mix',
        goal: 'Đánh giá bản mix vocal theo danh sách.',
        toolId: 'checklist',
        steps: ['Mở Checklist trước phát hành.', 'Đánh dấu các mục liên quan tới vocal.', 'Sửa các mục chưa đạt.'],
        checkpoint: 'Mọi mục vocal trong checklist đều đạt.',
      ),
    ],
    quiz: [
      QuizQuestion(
        'Vì sao dùng hai compressor nối tiếp?',
        ['Để to gấp đôi', 'Mỗi cái nén ít, vai trò khác nhau → tự nhiên hơn', 'Bắt buộc theo chuẩn', 'Để tiết kiệm CPU'],
        1,
        'Chia việc nén giúp tránh bóp nghẹt.',
      ),
      QuizQuestion('De-esser xử lý vùng nào?', ['50–100 Hz', '300–500 Hz', '5–9 kHz', '15–20 kHz'], 2, 'Âm xì “s”, “ch” nằm ở 5–9 kHz.'),
      QuizQuestion(
        'Pre-delay của reverb vocal giúp gì?',
        ['Tăng bass', 'Tách lời khỏi phần vang để rõ lời', 'Tạo stereo', 'Giảm tempo'],
        1,
        'Khoảng trễ ngắn giữ cho chữ rõ ràng.',
      ),
      QuizQuestion(
        'Double vocal thường được đặt?',
        ['To hơn lead', 'Nhỏ hơn lead, pan nhẹ hai bên', 'Mono giữa, to bằng lead', 'Chỉ ở outro'],
        1,
        'Double hỗ trợ lead, không lấn át.',
      ),
      QuizQuestion(
        'Bước nào phân biệt mix vocal chuyên nghiệp?',
        ['Dùng nhiều plugin', 'Automation âm lượng chi tiết từng câu', 'Reverb thật dài', 'Không EQ'],
        1,
        'Volume automation giữ vocal luôn đúng chỗ.',
      ),
    ],
  ),
  // ================================================================
  Lesson(
    id: 'a12',
    title: 'Stereo, Panning & Độ rộng',
    summary: 'Hình ảnh stereo, luật pan, kiểm tra mono, kỹ thuật làm rộng (double, Haas, chorus) và những cái bẫy pha.',
    minutes: 22,
    objectives: ['Xây dựng hình ảnh stereo cân bằng', 'Làm rộng âm thanh mà vẫn an toàn khi nghe mono', 'Phát hiện và sửa vấn đề pha'],
    theory: [
      H('Hình ảnh stereo'),
      P(
        'Với hai loa (hoặc tai nghe), não tạo ra một “sân khấu ảo” trải từ trái sang phải. Âm thanh to bằng nhau ở hai bên → nghe ở giữa (phantom center). Lệch âm lượng hoặc thời gian → nghe lệch về một bên.',
      ),
      Fig(
        PanFig([
          ('Kick + Bass', 0, 0.2),
          ('Vocal', 0, 0.05),
          ('Guitar 1', -0.9, 0.35),
          ('Guitar 2', 0.9, 0.35),
          ('Hat', 0.3, 0.5),
          ('Shaker', -0.35, 0.55),
          ('Pad (rộng)', 0, 0.95),
        ]),
        'Mix cân bằng: phần trầm và chính ở giữa, các cặp nhạc cụ chia đối xứng hai bên.',
      ),
      H('Quy tắc LCR'),
      P(
        'Nhiều kỹ sư dùng “LCR”: chỉ pan Trái hẳn – Giữa – Phải hẳn. Nghe có vẻ cực đoan nhưng tạo mix rõ ràng, rộng. Phiên bản mềm hơn: dùng thêm vị trí 30% và 60%.',
      ),
      H('Vì sao trầm phải ở giữa?'),
      Bullets([
        'Năng lượng trầm lớn: chia đều hai loa giúp mix cân bằng, không bị “nghiêng”.',
        'Đĩa vinyl, loa club, loa Bluetooth đơn… thường gộp trầm về mono.',
        'Tai người khó định vị tần số thấp, nên pan trầm cũng không có ích.',
      ]),
      Tip('Trên Bass Bus: dùng công cụ “mono below 120 Hz” (hoặc Mid/Side EQ cắt Side dưới 120 Hz).'),
      H('Làm rộng âm thanh'),
      TableBlock([
        ['Kỹ thuật', 'Cách làm', 'An toàn mono?'],
        ['Double tracking', 'Thu 2 lần, pan L/R', 'Rất tốt'],
        ['Hai synth khác nhau', 'Hai preset gần giống, pan L/R', 'Tốt'],
        ['Chorus / Unison detune', 'Nhiều bản lệch cao độ nhẹ', 'Khá (kiểm tra)'],
        ['Haas (delay 10–30 ms một bên)', 'Copy, delay một kênh', 'Kém — dễ “lược” khi mono'],
        ['Stereo widener', 'Tăng phần Side', 'Tùy, dễ quá đà'],
      ]),
      H('Bẫy pha: comb filtering'),
      P(
        'Khi cộng một âm thanh với bản sao trễ vài mili giây của chính nó (điều xảy ra khi nghe mono một hiệu ứng Haas), một số tần số triệt tiêu, một số cộng dồn — phổ có hình răng lược. Tiếng nghe mỏng, “ống”, kim loại.',
      ),
      Fig(
        SinesFig([('Kênh trái', 3, 0.8, 0), ('Kênh phải trễ', 3, 0.8, 0.5)], sum: true),
        'Trường hợp xấu nhất: ở một tần số nào đó, bản trễ vừa đúng ngược pha → mono cộng lại thành 0.',
      ),
      Fig(
        EqFig([
          EqBand(EqType.notch, 500, q: 3),
          EqBand(EqType.notch, 1500, q: 3),
          EqBand(EqType.notch, 2500, q: 3),
          EqBand(EqType.notch, 3500, q: 3),
          EqBand(EqType.notch, 4500, q: 3),
        ]),
        'Phổ “răng lược” (comb filter) khi cộng tín hiệu với bản trễ 1 ms: các khe khoét đều đặn.',
      ),
      H('Kiểm tra mono'),
      Bullets([
        'Bật nút Mono trên master (hoặc plugin utility) vài lần trong lúc mix.',
        'Nếu một nhạc cụ biến mất hoặc nhỏ hẳn khi mono → có vấn đề pha.',
        'Correlation meter: +1 = mono hoàn toàn, 0 = rất rộng, âm = nguy hiểm (ngược pha).',
      ], numbered: true),
      Warn(
        'Một mix nghe “siêu rộng” trên tai nghe có thể mất vocal hoặc bass khi phát trên loa điện thoại mono. Luôn kiểm tra mono trước khi xuất.',
      ),
    ],
    practice: [
      PracticeTask(
        title: 'Dựng sân khấu stereo',
        goal: 'Sắp xếp vị trí cho mọi nhạc cụ.',
        steps: [
          'Mở một project có ít nhất 8 kênh.',
          'Vẽ “sân khấu” ra giấy: ai ở trái, phải, giữa, gần, xa.',
          'Pan theo bản vẽ, dùng reverb để đẩy nhạc cụ ra xa.',
          'Bật mono, kiểm tra không có kênh nào biến mất.',
        ],
        checkpoint: 'Mix rộng nhưng vẫn đầy đủ khi nghe mono.',
      ),
      PracticeTask(
        title: 'Nghe phase',
        goal: 'Cảm nhận hiện tượng triệt tiêu pha.',
        steps: [
          'Trong DAW, copy một track bass sang track mới.',
          'Đảo phase (phase invert) track copy — âm thanh biến mất.',
          'Dịch track copy trễ 1–5 ms (không đảo phase) — nghe tiếng “ống”.',
        ],
        checkpoint: 'Bạn nhận ra âm sắc “lược” khi có vấn đề pha.',
      ),
    ],
    quiz: [
      QuizQuestion(
        'Vì sao phần trầm thường để mono/giữa?',
        [
          'Vì trầm không quan trọng',
          'Năng lượng lớn, hệ thống phát thường gộp mono, tai khó định vị',
          'Vì DAW bắt buộc',
          'Để tiết kiệm CPU',
        ],
        1,
        'Trầm ở giữa giúp cân bằng và an toàn.',
      ),
      QuizQuestion(
        'Kỹ thuật làm rộng an toàn mono nhất?',
        ['Haas 20 ms', 'Double tracking thật, pan L/R', 'Đảo phase một kênh', 'Widener tối đa'],
        1,
        'Hai bản thu khác nhau không triệt tiêu nhau khi mono.',
      ),
      QuizQuestion(
        'Correlation meter chỉ số âm nghĩa là?',
        ['Mono hoàn hảo', 'Có nguy cơ ngược pha, mất tiếng khi mono', 'Âm lượng nhỏ', 'Tempo chậm'],
        1,
        'Giá trị âm báo hiệu vấn đề pha.',
      ),
      QuizQuestion(
        'Comb filtering xảy ra khi?',
        ['Dùng EQ cắt', 'Cộng tín hiệu với bản trễ vài ms của chính nó', 'Pan sang trái', 'Tăng sample rate'],
        1,
        'Cộng với bản trễ tạo các khe triệt tiêu đều đặn.',
      ),
      QuizQuestion(
        'LCR panning là?',
        ['Chỉ dùng trái hẳn, giữa, phải hẳn', 'Pan tự động bằng LFO', 'Một loại reverb', 'Kỹ thuật thu micro'],
        0,
        'Left – Center – Right.',
      ),
    ],
  ),
];
