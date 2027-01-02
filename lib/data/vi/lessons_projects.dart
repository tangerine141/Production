import '../../models/course.dart';

/// Các bài "làm thật": viết lời, cấp cứu bản mix và đồ án cuối mỗi cấp.
const basicProjectLessons = [
  // ================================================================
  Lesson(
    id: 'b15',
    title: 'Viết lời tiếng Việt cho giai điệu',
    summary: 'Sáu thanh điệu, đặt chữ vào nốt cho khỏi “méo chữ”, vần và cách viết từng bước.',
    minutes: 20,
    objectives: [
      'Hiểu vì sao thanh điệu ràng buộc giai điệu',
      'Đặt được chữ vào nốt mà người nghe không hiểu lầm',
      'Viết được 4 câu hát có vần',
    ],
    theory: [
      H('Vì sao tiếng Việt đặc biệt?'),
      P(
        'Trong tiếng Việt, đổi cao độ là đổi nghĩa: ma, má, mà, mả, mã, mạ. Khi hát, giai điệu cũng là cao độ. Nếu chữ thanh thấp rơi vào nốt cao, người nghe sẽ nghe ra chữ khác.',
      ),
      Example('Méo chữ', 'Định hát “mà” nhưng đặt vào nốt cao vút, người nghe dễ nghe thành “má”.'),
      H('Ba tầng thanh điệu'),
      P('Không cần nhớ quy tắc phức tạp. Lúc mới viết, chia sáu thanh thành ba tầng:'),
      TableBlock([
        ['Tầng', 'Thanh', 'Nên đặt ở nốt'],
        ['Cao', 'Sắc, ngã', 'Cao hơn chữ bên cạnh'],
        ['Giữa', 'Ngang (không dấu)', 'Ở giữa'],
        ['Thấp', 'Huyền, nặng, hỏi', 'Thấp hơn chữ bên cạnh'],
      ]),
      Fig(
        KeysFig([60, 64, 67], labels: ['Thấp: mà', 'Giữa: ma', 'Cao: má']),
        'Ba tầng đơn giản: chữ thanh huyền ở nốt thấp, thanh ngang ở giữa, thanh sắc ở nốt cao. Bấm nghe để cảm nhận.',
      ),
      P(
        'Đây là kim chỉ nam chứ không phải luật cứng. Nhạc sĩ vẫn luyến (hát trượt qua hai nốt) để giữ đúng dấu. Điều cuối cùng cần kiểm tra là tai: hát lên có ai nghe nhầm không.',
      ),
      H('Quy trình 5 bước'),
      Fig(
        FlowFig(['Ngân “la la”', 'Đếm âm tiết', 'Chọn ý', 'Ghép chữ', 'Hát thử']),
        'Giai điệu có trước, chữ tìm theo sau: cách này dễ hơn viết thơ rồi mới phổ nhạc.',
      ),
      Bullets([
        'Ngân giai điệu bằng “la la” và thu âm lại.',
        'Đếm số âm tiết của mỗi câu. Đó là số chữ bạn được dùng.',
        'Chọn một ý duy nhất cho cả bài, ví dụ “nhớ nhà đêm mưa”.',
        'Ghép chữ: nốt đi lên thì tìm chữ có thanh cao, nốt đi xuống thì tìm thanh thấp.',
        'Hát to cho người khác nghe và hỏi họ nghe được chữ gì. Sửa chỗ bị nghe nhầm.',
      ], numbered: true),
      H('Vần và điệp khúc'),
      Bullets([
        'Vần cuối câu giúp dễ nhớ. Không cần vần chặt: “xa – nhà – qua” là đủ.',
        'Câu quan trọng nhất (thường là tên bài) đặt ở đầu hoặc cuối điệp khúc và lặp lại.',
        'Verse kể chi tiết cụ thể (con đường, ly cà phê); điệp khúc nói cảm xúc lớn.',
      ]),
      Tip('Bí chữ thì đổi nốt, đừng cố nhét một chữ gượng. Giai điệu và lời được phép nhường nhau.'),
    ],
    practice: [
      PracticeTask(
        title: 'Nghe ra ba tầng',
        goal: 'Cảm nhận thanh điệu bằng nốt nhạc.',
        toolId: 'piano',
        steps: [
          'Bấm nốt C và hát “mà”, nốt E hát “ma”, nốt G hát “má”.',
          'Đổi ngược lại: hát “má” ở nốt C, “mà” ở nốt G. Nghe xem gượng thế nào.',
          'Thử với tên của bạn: tìm 2–3 nốt làm tên nghe tự nhiên nhất.',
        ],
        checkpoint: 'Bạn nhận ra được khi nào một chữ bị “méo”.',
      ),
      PracticeTask(
        title: 'Viết 4 câu cho một hook',
        goal: 'Đi trọn quy trình 5 bước một lần.',
        toolId: 'sequencer',
        steps: [
          'Mở Beat Studio, làm hoặc mở một beat có giai điệu 1–2 ô nhịp.',
          'Cho chạy và ngân “la la” theo, đếm số âm tiết mỗi câu.',
          'Viết 4 câu cùng một ý, hai câu cuối có vần.',
          'Thu bằng điện thoại, hôm sau nghe lại và sửa chỗ nghe không rõ chữ.',
        ],
        checkpoint: 'Có 4 câu hát được, người khác nghe hiểu đúng chữ.',
      ),
    ],
    quiz: [
      QuizQuestion(
        'Vì sao viết lời tiếng Việt cần để ý cao độ?',
        ['Vì đổi cao độ có thể đổi nghĩa của chữ', 'Vì tiếng Việt ít vần', 'Vì chỉ hát được nốt thấp', 'Không cần để ý'],
        0,
        'Tiếng Việt là ngôn ngữ có thanh điệu.',
      ),
      QuizQuestion(
        'Chữ mang thanh huyền nên đặt ở đâu?',
        ['Nốt cao nhất câu', 'Nốt thấp hơn chữ bên cạnh', 'Chỉ ở điệp khúc', 'Nốt nào cũng được'],
        1,
        'Huyền thuộc tầng thấp.',
      ),
      QuizQuestion('Hai thanh nào thuộc tầng cao?', ['Huyền, nặng', 'Ngang, hỏi', 'Sắc, ngã', 'Nặng, sắc'], 2, 'Sắc và ngã đi lên cao.'),
      QuizQuestion(
        'Cách nào dễ nhất cho người mới?',
        [
          'Viết bài thơ dài rồi ép vào nhạc',
          'Ngân giai điệu trước, đếm âm tiết rồi ghép chữ',
          'Chỉ viết vần',
          'Dịch lời bài tiếng Anh từng chữ',
        ],
        1,
        'Giai điệu cho sẵn khung số chữ và hướng lên xuống.',
      ),
    ],
  ),
  // ================================================================
  Lesson(
    id: 'b16',
    title: 'Đồ án 1: Beat đầu tiên từ A đến Z',
    summary: 'Gom mọi thứ đã học để làm trọn một bài ngắn và xuất file.',
    minutes: 60,
    objectives: [
      'Đi trọn quy trình từ ý tưởng đến file nghe được',
      'Ghép trống, hợp âm, bass, giai điệu thành bài có cấu trúc',
      'Tự đánh giá sản phẩm của mình',
    ],
    theory: [
      H('Luật của đồ án'),
      P('Mục tiêu không phải bài hay nhất, mà là bài ĐÃ XONG. Đặt giới hạn: một bài dài khoảng 1–2 phút, làm trong một đến hai buổi.'),
      Warn('Đừng nghe đi nghe lại 4 ô nhịp suốt cả buổi. Mỗi bước có một thời hạn, hết giờ thì sang bước sau.'),
      H('6 bước'),
      Fig(
        FlowFig(
          ['Chọn kiểu', 'Trống', 'Hợp âm', 'Bass', 'Giai điệu', 'Xếp & cân'],
          notes: ['5 phút', '10 phút', '10 phút', '10 phút', '15 phút', '15 phút'],
        ),
        'Sáu bước theo đúng thứ tự các chương bạn vừa học, kèm thời gian gợi ý.',
      ),
      TableBlock([
        ['Bước', 'Làm gì', 'Xong khi'],
        ['Chọn kiểu', 'Một thể loại và BPM', 'Có một bài tham chiếu để nghe'],
        ['Trống', 'Kick, snare, hi-hat', 'Gật đầu theo được'],
        ['Hợp âm', 'Một vòng 4 hợp âm', 'Đúng cảm xúc muốn có'],
        ['Bass', 'Nốt gốc, khớp kick', 'Tắt đi thấy thiếu'],
        ['Giai điệu', 'Một hook ngắn', 'Ngân lại được'],
        ['Xếp & cân', 'Intro, chính, điệp khúc, kết', 'Master không đỏ'],
      ]),
      H('Xếp thành bài'),
      Fig(
        EnergyFig([('Intro', 4, 1), ('Verse', 8, 2), ('Chorus', 8, 4), ('Verse', 8, 2), ('Chorus', 8, 5), ('Outro', 4, 1)]),
        'Khung tối thiểu cho bài đầu tiên: 40 ô nhịp, ở 100 BPM là hơn 1 phút rưỡi.',
      ),
      P('Intro bỏ bớt trống. Verse chưa dùng giai điệu chính. Chorus bật đủ mọi lớp. Outro tắt dần.'),
      H('Tự chấm bài'),
      Bullets([
        'Nghe từ đầu đến cuối không bấm dừng: chỗ nào muốn bỏ qua?',
        'Vặn thật nhỏ: còn nghe rõ kick và giai điệu không?',
        'Gửi cho một người bạn, hỏi: “Đoạn nào bạn nhớ?”.',
        'Ghi lại 1 điều làm tốt và 1 điều sẽ sửa ở bài sau. Không sửa bài này mãi.',
      ]),
    ],
    practice: [
      PracticeTask(
        title: 'Mốc 1: nền nhịp và hòa âm',
        goal: 'Có một vòng trống và hợp âm chạy được.',
        toolId: 'sequencer',
        steps: ['Chọn BPM và giọng.', 'Làm trống cho pattern A.', 'Thêm vòng 4 hợp âm và bassline.', 'Lưu với tên “Đồ án 1”.'],
        checkpoint: 'Vòng lặp nghe ổn khi chạy 4 lần liền.',
      ),
      PracticeTask(
        title: 'Mốc 2: hook và điệp khúc',
        goal: 'Có pattern B làm cao trào.',
        toolId: 'sequencer',
        steps: ['Nhân bản A thành B.', 'Thêm giai điệu vào B.', 'Cho trống B dày hơn một chút.'],
        checkpoint: 'Chuyển từ A sang B thấy rõ “lên”.',
      ),
      PracticeTask(
        title: 'Mốc 3: thành bài và xuất file',
        goal: 'Xuất được file WAV hoàn chỉnh.',
        toolId: 'sequencer',
        steps: [
          'Mở chế độ Bài hát, xếp theo khung Intro – Verse – Chorus – Verse – Chorus – Outro.',
          'Cân mixer, để Master không quá tải.',
          'Xuất WAV cả bài và nghe trên điện thoại.',
          'Trả lời 4 câu hỏi tự chấm.',
        ],
        checkpoint: 'Bạn có bài đầu tiên của mình. Chúc mừng!',
      ),
    ],
    quiz: [
      QuizQuestion(
        'Mục tiêu chính của đồ án đầu tiên là?',
        ['Bài hoàn hảo', 'Một bài đã xong', 'Dùng thật nhiều plugin', 'Đủ to như nhạc thương mại'],
        1,
        'Làm xong nhiều bài giúp tiến bộ nhanh hơn sửa một bài mãi.',
      ),
      QuizQuestion(
        'Thứ tự nào hợp lý?',
        ['Master → trống → hợp âm', 'Trống → hợp âm → bass → giai điệu → xếp bài', 'Giai điệu → master → trống', 'Xếp bài → chọn BPM'],
        1,
        'Đi từ nền lên trên, xếp và cân sau cùng.',
      ),
      QuizQuestion(
        'Muốn điệp khúc nổi bật, nên?',
        ['Cho verse đầy hết mọi lớp', 'Để verse thưa hơn rồi điệp khúc bật đủ', 'Đổi BPM', 'Tắt kick ở điệp khúc'],
        1,
        'Tương phản tạo cao trào.',
      ),
      QuizQuestion(
        'Cách kiểm tra cân bằng nhanh?',
        ['Nghe thật to', 'Vặn nhỏ xem còn nghe rõ kick và giai điệu', 'Chỉ nhìn đồng hồ', 'Solo từng kênh'],
        1,
        'Nghe nhỏ lộ ra tiếng nào đang lấn át.',
      ),
    ],
  ),
];

const advancedProjectLessons = [
  // ================================================================
  Lesson(
    id: 'a13',
    title: 'Cấp cứu bản mix: đục, chói, nhỏ, phẳng',
    summary: 'Tra theo triệu chứng: nguyên nhân thường gặp và thứ tự nên thử.',
    minutes: 25,
    objectives: ['Gọi đúng tên vấn đề đang nghe', 'Tìm được thủ phạm trước khi thêm plugin', 'Sửa theo thứ tự từ đơn giản đến phức tạp'],
    theory: [
      H('Quy tắc khám bệnh'),
      P(
        'Trước khi gắn thêm bất kỳ plugin nào, làm ba việc: mute từng kênh để tìm thủ phạm, thử chỉnh fader, rồi thử đổi tiếng hoặc bớt lớp. Phần lớn lỗi nằm ở đó.',
      ),
      Fig(
        FlowFig(['Đặt tên lỗi', 'Mute tìm thủ phạm', 'Fader / đổi tiếng', 'EQ / nén', 'So sánh bypass']),
        'Đi từ cách đơn giản nhất. Chỉ sang bước sau khi bước trước không giải quyết được.',
      ),
      H('Đục, bùn (muddy)'),
      TableBlock([
        ['Nguyên nhân', 'Thử gì'],
        ['Nhiều nhạc cụ dồn ở 200–500 Hz', 'Cắt nhẹ 2–4 dB ở pad, keys, guitar'],
        ['Track không cần trầm vẫn còn trầm', 'High-pass các track không phải kick, bass'],
        ['Reverb tích ở dải trầm', 'High-pass kênh reverb khoảng 200–300 Hz'],
        ['Hợp âm đánh quá thấp', 'Đẩy hợp âm lên một quãng tám'],
      ]),
      Fig(
        EqFig([EqBand(EqType.highPass, 120), EqBand(EqType.bell, 320, gain: -4, q: 1.2, label: 'Vùng đục')], range: 12),
        'Đơn thuốc hay dùng cho nhạc cụ đệm: high-pass bỏ phần trầm thừa và cắt nhẹ quanh 300 Hz.',
      ),
      H('Chói, mệt tai'),
      TableBlock([
        ['Nguyên nhân', 'Thử gì'],
        ['Cộng hưởng ở 2–5 kHz', 'Sweep tìm điểm gắt, cắt 2–4 dB'],
        ['Hi-hat quá to', 'Hạ fader trước, EQ sau'],
        ['Giọng nhiều tiếng “s”', 'De-esser'],
        ['Saturation quá tay', 'Giảm drive'],
      ]),
      H('Nhỏ hơn nhạc người ta'),
      P(
        'Thường không phải do thiếu limiter mà do vài đỉnh nhọn hoặc quá nhiều sub chiếm hết chỗ. Dọn trầm, kiểm soát đỉnh trống bằng clipper hoặc saturation nhẹ, rồi mới dùng limiter.',
      ),
      Fig(
        MeterFig([('Có đỉnh nhọn', -3), ('Đã gọt đỉnh', -8)], target: -1),
        'Hai bản nghe to tương đương, nhưng bản đã gọt đỉnh có đỉnh thấp hơn 5 dB, nên còn chỗ để tăng âm lượng.',
      ),
      H('Phẳng, không có chiều sâu'),
      Bullets([
        'Mọi tiếng đều ở giữa: pan bớt nhạc cụ phụ sang hai bên.',
        'Mọi tiếng đều gần: cho vài lớp nền lùi xa bằng reverb và bớt cao.',
        'Từ đầu đến cuối giống nhau: bớt lớp ở verse, dùng automation.',
      ]),
      H('Kick và bass đánh nhau'),
      Bullets([
        'Chọn bên nào giữ phần trầm nhất, cắt nhẹ bên còn lại ở đó.',
        'Rút ngắn đuôi kick hoặc bass.',
        'Sidechain nhẹ để bass né kick.',
      ], numbered: true),
      Tip('Đã sửa 30 phút vẫn chưa ổn: nghỉ tai, hôm sau nghe lại cùng một bài tham chiếu.'),
    ],
    practice: [
      PracticeTask(
        title: 'Bắt mạch bằng tai',
        goal: 'Nhận ra vùng tần số gây lỗi.',
        toolId: 'eq_trainer',
        steps: ['Luyện 10 câu ở mức 4 dải.', 'Ghi lại cảm giác của từng dải: đục, hộp, chói, sáng.', 'Thử tiếp mức 8 dải.'],
        checkpoint: 'Đúng ít nhất 7/10 câu ở mức 4 dải.',
      ),
      PracticeTask(
        title: 'Cố tình làm hỏng rồi chữa',
        goal: 'Hiểu nguyên nhân của từng triệu chứng.',
        toolId: 'sequencer',
        steps: [
          'Mở một beat, kéo kênh hợp âm và bass lên tối đa: nghe đục.',
          'Chữa chỉ bằng fader và đổi tiếng.',
          'Làm tương tự với hi-hat quá to.',
        ],
        checkpoint: 'Bạn chữa được mà không cần thêm hiệu ứng.',
      ),
    ],
    quiz: [
      QuizQuestion(
        'Mix nghe đục, việc đầu tiên nên làm?',
        ['Thêm limiter', 'Mute từng kênh để tìm thủ phạm', 'Tăng 10 kHz trên master', 'Thêm reverb'],
        1,
        'Tìm đúng nguồn rồi mới chữa.',
      ),
      QuizQuestion('Dải nào thường gây đục?', ['200–500 Hz', '8–12 kHz', '20–30 Hz', '3–5 kHz'], 0, 'Low-mid tích tụ.'),
      QuizQuestion('Tiếng gắt, mệt tai thường nằm ở?', ['60–100 Hz', '2–5 kHz', '300 Hz', 'Dưới 40 Hz'], 1, 'Tai rất nhạy ở vùng này.'),
      QuizQuestion(
        'Bài nhỏ hơn nhạc thương mại, hướng xử lý đúng?',
        ['Kéo mọi fader lên đỏ', 'Dọn trầm thừa và kiểm soát đỉnh trước khi limit', 'Thêm thật nhiều reverb', 'Xuất MP3'],
        1,
        'Đỉnh và sub thừa chiếm headroom.',
      ),
    ],
  ),
  // ================================================================
  Lesson(
    id: 'a14',
    title: 'Đồ án 2: Mix một bài từ đầu đến cuối',
    summary: 'Áp dụng cả quy trình mix lên đồ án 1 hoặc một bộ stems, có bản trước và sau để so.',
    minutes: 90,
    objectives: [
      'Tự mix trọn một bài theo quy trình',
      'So sánh khách quan với bài tham chiếu',
      'Bàn giao bản mix đúng chuẩn cho mastering',
    ],
    theory: [
      H('Chuẩn bị'),
      Bullets([
        'Dùng Đồ án 1 (mix ngay trong Beat Studio, hoặc xuất MIDI sang DAW) hay một bộ multitrack miễn phí cho việc học.',
        'Xuất một bản “trước khi mix” để so sánh.',
        'Chọn 1–2 bài tham chiếu cùng thể loại.',
      ]),
      H('Bốn lượt mix'),
      Fig(
        FlowFig(['Cân & pan', 'Sửa lỗi (EQ, nén)', 'Không gian', 'Chuyển động'], notes: ['30 phút', '30 phút', '15 phút', '15 phút']),
        'Mỗi lượt một mục đích. Nghỉ tai vài phút giữa các lượt.',
      ),
      TableBlock([
        ['Lượt', 'Đích đến'],
        ['Cân & pan', 'Chỉ fader và pan mà bài đã nghe được'],
        ['Sửa lỗi', 'Hết đục, chói; kick và bass có chỗ riêng'],
        ['Không gian', 'Có gần, có xa; giọng ở phía trước'],
        ['Chuyển động', 'Điệp khúc mở ra hơn verse'],
      ]),
      H('Kiểm tra trước khi chốt'),
      Fig(
        MeterFig([('Kick', -10), ('Nhạc cụ', -14), ('Giọng', -9), ('Master', -6)], target: -6),
        'Mức tham khảo: Master đỉnh khoảng −6 dBFS để chừa chỗ cho mastering. Các kênh chỉ là điểm xuất phát.',
      ),
      Bullets([
        'Nghe mono: không nhạc cụ nào biến mất.',
        'Nghe trên điện thoại, tai nghe thường, loa ô tô nếu có.',
        'So với tham chiếu ở cùng độ to.',
        'Hôm sau nghe lại một lượt, ghi tối đa 5 điều cần sửa, sửa xong thì chốt.',
      ]),
    ],
    practice: [
      PracticeTask(
        title: 'Lượt 1: cân và pan',
        goal: 'Bài nghe được khi chưa có hiệu ứng.',
        toolId: 'sequencer',
        steps: ['Mở đồ án 1.', 'Cân lại mixer từ số 0 theo thứ tự kick, bass, snare, còn lại.', 'Xuất bản “sau lượt 1”.'],
      ),
      PracticeTask(
        title: 'Lượt 2–4 trong DAW',
        goal: 'Hoàn thành bản mix.',
        steps: [
          'Xử lý EQ và compressor cho những kênh thật sự cần.',
          'Dựng 1 reverb và 1 delay dùng chung.',
          'Automation cho điệp khúc.',
          'Xuất WAV 24-bit, đỉnh khoảng −6 dBFS.',
        ],
      ),
      PracticeTask(
        title: 'Soát theo checklist',
        goal: 'Không bỏ sót lỗi cơ bản.',
        toolId: 'checklist',
        steps: ['Mở Checklist Mix & Master.', 'Đi hết phần mix.', 'So bản trước và sau ở cùng độ to.'],
        checkpoint: 'Bạn nói được 3 điều đã cải thiện.',
      ),
    ],
    quiz: [
      QuizQuestion(
        'Lượt mix đầu tiên dùng công cụ gì?',
        ['Fader và pan', 'Multiband', 'Limiter', 'Reverb'],
        0,
        'Cân bằng là nền của cả bản mix.',
      ),
      QuizQuestion(
        'Vì sao xuất bản “trước khi mix”?',
        ['Để đăng mạng', 'Để so sánh và biết mình có cải thiện thật không', 'Để mastering', 'Không cần'],
        1,
        'So sánh ở cùng độ to tránh tự đánh lừa.',
      ),
      QuizQuestion(
        'Nên chừa headroom bao nhiêu cho mastering?',
        ['Đỉnh khoảng −6 dBFS', 'Đỉnh +3 dBFS', 'Đỉnh đúng 0', '−40 dBFS'],
        0,
        'Chừa chỗ để mastering làm việc.',
      ),
      QuizQuestion(
        'Nghe mono để làm gì?',
        ['Cho to hơn', 'Phát hiện lớp bị triệt tiêu do lệch pha', 'Đo tempo', 'Chỉnh giọng'],
        1,
        'Nhiều loa phát mono.',
      ),
    ],
  ),
];

const expertProjectLessons = [
  // ================================================================
  Lesson(
    id: 'e13',
    title: 'Đồ án 3: Phát hành một single',
    summary: 'Từ bản mix đã chốt đến bài hát trên nền tảng: master, giấy tờ, ảnh bìa và lịch ra mắt.',
    minutes: 90,
    objectives: [
      'Hoàn thiện master và các bản giao nộp',
      'Chuẩn bị đủ thông tin và quyền trước khi tải lên',
      'Lên lịch phát hành có quảng bá',
    ],
    theory: [
      H('Đường đi của một single'),
      Fig(
        FlowFig(['Chốt mix', 'Master', 'Giấy tờ & quyền', 'Distributor', 'Quảng bá', 'Phát hành']),
        'Giấy tờ và quyền cần xong trước khi tải lên, không phải sau khi bài đã ra.',
      ),
      H('Gói giao nộp'),
      TableBlock([
        ['Thứ cần có', 'Ghi chú'],
        ['Master WAV', '24-bit hoặc 16-bit theo yêu cầu của distributor'],
        ['Bản instrumental', 'Dùng cho hát live, quảng cáo, phim'],
        ['Ảnh bìa vuông', 'Thường 3000 × 3000 px, ảnh bạn có quyền dùng'],
        ['Thông tin bài', 'Tên bài, nghệ sĩ, người viết, producer, lời'],
        ['Tỉ lệ sở hữu', 'Split sheet có đủ chữ ký'],
      ]),
      H('Soát quyền'),
      Bullets([
        'Mọi sample và loop đều có giấy phép.',
        'Cover hoặc remix bài người khác đã được phép.',
        'Ca sĩ và người chơi nhạc cụ đồng ý bằng văn bản (kể cả tin nhắn rõ ràng).',
        'Ở Việt Nam, tác giả có thể ủy quyền tác phẩm cho VCPMC để thu tiền tác quyền.',
      ]),
      H('Lịch ra mắt'),
      Fig(
        EnergyFig([('−4 tuần', 1, 1), ('−2 tuần', 1, 2), ('−1 tuần', 1, 3), ('Ngày ra', 1, 5), ('+1 tuần', 1, 4), ('+3 tuần', 1, 2)]),
        'Độ sôi động của việc quảng bá: tăng dần trước ngày ra và đừng dừng ngay sau đó.',
      ),
      Bullets([
        'Tải lên distributor sớm 3–4 tuần để kịp duyệt và gửi đề xuất playlist.',
        'Cắt sẵn 3–5 đoạn ngắn có hook cho video dọc.',
        'Kể quá trình làm bài: beat lúc đầu, lớp giọng, bản trước và sau.',
        'Sau 1 tháng xem số liệu: người nghe bỏ ở giây nào, nguồn nghe từ đâu.',
      ]),
      Tip('Một single ra đều đặn mỗi 6–8 tuần thường giúp ích hơn một album làm ba năm mà chưa ai biết bạn.'),
    ],
    practice: [
      PracticeTask(
        title: 'Master và kiểm tra',
        goal: 'Có bản master đạt chuẩn.',
        toolId: 'checklist',
        steps: [
          'Master bản mix của đồ án 2.',
          'Đi hết phần master trong Checklist.',
          'Kiểm tra true peak và LUFS.',
          'Xuất thêm bản instrumental.',
        ],
      ),
      PracticeTask(
        title: 'Hồ sơ phát hành',
        goal: 'Đủ thông tin trước khi tải lên.',
        steps: ['Viết tên bài, người tham gia, tỉ lệ sở hữu.', 'Làm ảnh bìa vuông.', 'Liệt kê mọi sample và giấy phép.'],
        checkpoint: 'Một thư mục chứa đủ master, instrumental, ảnh bìa và file thông tin.',
      ),
      PracticeTask(
        title: 'Kế hoạch 6 tuần',
        goal: 'Biết tuần nào làm gì.',
        steps: [
          'Chọn ngày phát hành cách hôm nay ít nhất 4 tuần.',
          'Ghi việc cho từng tuần trước và sau ngày ra.',
          'Chuẩn bị 3 video ngắn.',
        ],
      ),
    ],
    quiz: [
      QuizQuestion(
        'Nên tải bài lên distributor khi nào?',
        ['Đúng ngày phát hành', 'Sớm khoảng 3–4 tuần', 'Sau khi quảng bá xong', 'Không cần'],
        1,
        'Cần thời gian duyệt và đề xuất playlist.',
      ),
      QuizQuestion(
        'Split sheet dùng để?',
        ['Chia stems', 'Ghi tỉ lệ sở hữu bài hát', 'Cắt sample', 'Đo độ to'],
        1,
        'Thỏa thuận sớm tránh tranh chấp.',
      ),
      QuizQuestion(
        'Remix bài người khác để phát hành cần gì?',
        ['Không cần gì', 'Được phép của chủ sở hữu', 'Đổi tempo là đủ', 'Ghi tên gốc là đủ'],
        1,
        'Ghi nguồn không thay cho giấy phép.',
      ),
      QuizQuestion(
        'Vì sao nên xuất bản instrumental?',
        ['Để file nhẹ', 'Dùng cho hát live, quảng cáo, phim', 'Để thay master', 'Bắt buộc để nghe mono'],
        1,
        'Mở thêm cơ hội sử dụng bài.',
      ),
    ],
  ),
];
