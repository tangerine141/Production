import '../../models/course.dart';

/// Bài 7–12 của cấp Cơ bản.
const basicMoreLessons = <Lesson>[
  // ================================================================
  Lesson(
    id: 'b7',
    title: 'Mixer, Gain & Đồng hồ mức',
    summary: 'Fader, gain, pan, mute/solo và cách đọc đồng hồ mức để bài không bị vỡ tiếng.',
    minutes: 20,
    objectives: [
      'Phân biệt Gain (đầu vào) và Fader (đầu ra) của một kênh',
      'Đọc được đồng hồ mức dBFS, biết thế nào là “quá to”',
      'Cân bằng âm lượng một beat đơn giản chỉ bằng fader và pan',
    ],
    theory: [
      H('Mixer là gì?'),
      P(
        'Mixer (bàn trộn) là nơi mọi âm thanh trong bài gặp nhau. Mỗi nhạc cụ có một “kênh” (channel) giống một làn đường; cuối cùng mọi làn đổ về một đường cao tốc chung gọi là Master.',
      ),
      P(
        'Hãy tưởng tượng mixer như bảng điều khiển âm lượng trên tivi nhưng có hàng chục núm riêng: núm cho trống, núm cho bass, núm cho giọng hát… Việc của bạn là chỉnh để không ai “nói át” ai.',
      ),
      Fig(
        BusFig(['Kick', 'Snare', 'Bass', 'Piano'], bus: 'Kênh riêng', send: 'Reverb'),
        'Mỗi nhạc cụ có kênh riêng, tất cả đổ về Master. Một số kênh gửi thêm (send) sang kênh hiệu ứng dùng chung như reverb.',
      ),
      H('Các nút trên một kênh'),
      TableBlock([
        ['Nút', 'Làm gì', 'Ví von'],
        ['Gain / Trim', 'Mức tín hiệu đi VÀO kênh', 'Vặn vòi nước ở đầu ống'],
        ['Insert (FX)', 'Hiệu ứng xử lý trực tiếp: EQ, compressor…', 'Bộ lọc gắn trên ống'],
        ['Fader', 'Âm lượng đi RA khỏi kênh', 'Vòi nước ở cuối ống'],
        ['Pan', 'Đặt âm thanh sang trái/phải', 'Chỗ ngồi trên sân khấu'],
        ['Mute (M)', 'Tắt tiếng kênh', 'Bịt miệng'],
        ['Solo (S)', 'Chỉ nghe riêng kênh này', 'Đèn sân khấu chiếu một người'],
        ['Send', 'Gửi một phần tín hiệu sang kênh hiệu ứng', 'Rẽ nhánh ống nước'],
      ]),
      Tip(
        'Thứ tự trong kênh: Gain → Insert FX → Fader → Pan → Master. Vì vậy kéo fader xuống KHÔNG làm compressor bớt nén — muốn bớt nén phải giảm gain trước plugin.',
      ),
      H('Decibel trên đồng hồ: dBFS'),
      P(
        'Đồng hồ mức trong DAW dùng thang dBFS. Số 0 nằm ở TRÊN CÙNG — đó là trần tối đa. Mọi mức khác là số âm: −6, −12, −18… Càng âm thì càng nhỏ.',
      ),
      Fig(
        MeterFig([('Kick', -8), ('Bass', -11), ('Piano', -16), ('Master', -4), ('Quá to', 2)], target: -6),
        'Xanh: an toàn. Vàng: gần trần. Đỏ: vượt 0 dBFS → clipping (rè, vỡ). Master nên có đỉnh khoảng −6 đến −3 dBFS khi đang làm bài.',
      ),
      Bullets([
        'Giảm 6 dB ≈ âm lượng còn một nửa về biên độ.',
        'Tăng 10 dB ≈ tai cảm nhận “to gấp đôi”.',
        'Thay đổi 1 dB: tai người tập luyện mới nghe ra; 3 dB: ai cũng nghe ra.',
      ]),
      Warn(
        'Đèn đỏ trên Master = có clipping. Đừng giải quyết bằng cách để limiter “đè” lên — hãy kéo các fader xuống cho tới khi Master hết đỏ.',
      ),
      H('Peak và RMS'),
      P(
        'Peak (đỉnh) là điểm cao nhất tức thời — quan trọng để tránh clipping. RMS/LUFS là độ to trung bình — gần với cảm nhận của tai hơn. Một tiếng kick có peak rất cao nhưng RMS thấp vì nó rất ngắn; một tiếng pad có peak thấp nhưng nghe “đầy”.',
      ),
      H('Cân bằng âm lượng: quy trình 5 phút'),
      Bullets([
        'Kéo tất cả fader về 0 (hoặc thấp hẳn).',
        'Đưa kick lên trước, để đỉnh khoảng −10 dBFS trên kênh.',
        'Thêm bass, chỉnh tới khi kick và bass “ôm” nhau, không ai lấn ai.',
        'Thêm snare/clap, rồi hi-hat — hi-hat thường nhỏ hơn bạn nghĩ.',
        'Thêm nhạc cụ hòa âm (piano, pad) và giai điệu. Vocal/lead luôn phải rõ nhất.',
        'Pan nhạc cụ phụ sang hai bên, giữ kick, bass, snare, vocal ở giữa.',
      ], numbered: true),
      Example(
        'Mẹo “nghe nhỏ”',
        'Giảm âm lượng tai nghe/loa xuống mức nói chuyện thì thầm. Ở mức này, chỉ những nhạc cụ to nhất mới còn nghe rõ — nếu hi-hat vẫn chói tai thì nó đang quá to.',
      ),
    ],
    practice: [
      PracticeTask(
        title: 'Cân beat chỉ bằng fader',
        goal: 'Tập tai cân bằng âm lượng trước khi dùng bất kỳ plugin nào.',
        toolId: 'sequencer',
        steps: [
          'Mở Beat Studio, chọn một preset có trống + bass + hợp âm.',
          'Mở Mixer, kéo tất cả kênh về khoảng 50%.',
          'Làm theo quy trình 5 phút: kick → bass → snare → hat → hợp âm → lead.',
          'Thử mute (M) từng kênh để nghe kênh đó đóng góp gì.',
          'Lưu beat với tên “Cân bằng 1”.',
        ],
        checkpoint: 'Kick và giai điệu nghe rõ, không có kênh nào lấn át hẳn.',
      ),
      PracticeTask(
        title: 'Đọc đồng hồ mức',
        goal: 'Hiểu mối liên hệ giữa dB và độ to nghe được.',
        toolId: 'loudness',
        steps: [
          'Mở công cụ Loudness.',
          'Nghe tín hiệu ở −18 dBFS, rồi tăng lên −12, −6.',
          'Quan sát đồng hồ và ghi lại: tăng bao nhiêu dB thì bạn bắt đầu nghe thấy to hơn rõ?',
        ],
        checkpoint: 'Bạn nói được: “+6 dB nghe to hơn rõ, +1 dB gần như không nhận ra”.',
      ),
    ],
    quiz: [
      QuizQuestion(
        'Trên đồng hồ dBFS, mức nào là trần tối đa?',
        ['+12 dBFS', '0 dBFS', '−18 dBFS', '−60 dBFS'],
        1,
        '0 dBFS là trần; vượt qua sẽ bị clipping.',
      ),
      QuizQuestion(
        'Muốn compressor trên kênh bớt nén, nên chỉnh gì?',
        ['Kéo fader xuống', 'Giảm gain trước compressor', 'Pan sang trái', 'Bấm Solo'],
        1,
        'Fader nằm SAU plugin nên không ảnh hưởng mức vào compressor.',
      ),
      QuizQuestion(
        'Nút Solo dùng để làm gì?',
        ['Tắt tiếng kênh', 'Chỉ nghe riêng kênh đó', 'Gửi kênh sang reverb', 'Đảo pha'],
        1,
        'Solo cho phép nghe riêng một kênh; Mute mới là tắt tiếng.',
      ),
      QuizQuestion(
        'Master bị đỏ (clipping). Cách xử lý đúng là?',
        ['Thêm limiter thật mạnh', 'Kéo các fader kênh xuống', 'Tăng gain master', 'Bỏ qua, xuất file luôn'],
        1,
        'Giảm mức các kênh để Master có headroom; limiter là việc của mastering.',
      ),
      QuizQuestion(
        'Nhạc cụ nào thường được pan ở giữa?',
        ['Kick, bass, vocal chính', 'Hi-hat và shaker', 'Guitar đệm', 'Pad nền'],
        0,
        'Trầm và nhạc cụ chính ở giữa để cân bằng và chắc chắn khi nghe mono.',
      ),
    ],
  ),
  // ================================================================
  Lesson(
    id: 'b8',
    title: 'Sample, Loop & Thư viện âm thanh',
    summary: 'One-shot, loop, khớp tempo/giọng, sắp xếp thư viện và bản quyền sample.',
    minutes: 20,
    objectives: [
      'Phân biệt one-shot và loop, biết khi nào dùng loại nào',
      'Khớp tempo và giọng (key) của loop với bài',
      'Tổ chức thư viện sample để tìm âm thanh trong vài giây',
    ],
    theory: [
      H('Sample là gì?'),
      P(
        'Sample là một đoạn âm thanh thu sẵn mà bạn đưa vào bài: một tiếng kick, một câu guitar, một tiếng mưa. Gần như mọi producer hiện đại đều dùng sample — không ai thu lại tiếng kick mỗi lần làm bài.',
      ),
      TableBlock([
        ['Loại', 'Là gì', 'Ví dụ', 'Dùng khi'],
        ['One-shot', 'Một tiếng đơn lẻ', 'Kick, snare, tiếng “hey”', 'Tự lập trình nhịp/giai điệu'],
        ['Loop', 'Đoạn lặp có nhịp', 'Loop trống 4 ô nhịp, loop guitar', 'Dựng ý tưởng nhanh, làm nền'],
        ['Stem', 'Một phần tách riêng của bài', 'Vocal acapella, stem trống', 'Remix'],
        ['Texture/FX', 'Âm thanh không nhịp', 'Riser, mưa, vinyl crackle', 'Chuyển đoạn, tạo không khí'],
      ]),
      H('Đọc tên file sample'),
      P('Sample pack chuyên nghiệp ghi thông tin ngay trong tên file. Học đọc tên giúp bạn chọn đúng loop mà không cần nghe hết.'),
      Formula('PK_Guitar_Loop_Chill_90_Am.wav', caption: 'Pack _ Nhạc cụ _ Loại _ Mô tả _ Tempo 90 BPM _ Giọng La thứ'),
      H('Khớp tempo (time-stretch)'),
      P(
        'Loop 90 BPM đặt vào bài 100 BPM sẽ lệch nhịp. DAW có chức năng time-stretch (Warp trong Ableton, Stretch trong FL) kéo giãn/nén loop cho khớp mà không đổi cao độ.',
      ),
      Bullets([
        'Thay đổi trong khoảng ±10% tempo: thường vẫn nghe tự nhiên.',
        'Thay đổi nhiều hơn: dễ nghe “méo”, nhất là với trống và vocal.',
        'Mẹo: chọn loop có tempo gần với bài, hoặc chỉnh tempo bài theo loop yêu thích.',
      ]),
      H('Khớp giọng (key)'),
      P('Loop có hợp âm/giai điệu phải cùng giọng với bài, nếu không sẽ nghe “phô”. Loop trống không có cao độ nên không cần khớp giọng.'),
      Fig(
        KeysFig([57, 60, 64], start: 57, chord: true, labels: ['A', 'C', 'E']),
        'Loop ghi “Am” nghĩa là xoay quanh hợp âm La thứ. Bài của bạn ở giọng C trưởng hoặc A thứ (cùng các phím trắng) sẽ hợp ngay.',
      ),
      Tip(
        'Dịch giọng (transpose) bao nhiêu nửa cung thì tempo không đổi nhưng âm sắc đổi: dịch quá ±3 nửa cung thì vocal nghe như “chipmunk” hoặc “quái vật”.',
      ),
      H('Tổ chức thư viện'),
      Fig(
        FlowFig(['Samples', 'Drums', 'Kicks', 'Kick_Punchy_01.wav'], notes: ['thư mục gốc', 'nhóm lớn', 'loại', 'đặt tên rõ ràng']),
        'Cấu trúc thư mục theo cây: nhóm lớn → loại → file. Đổi tên sample hay dùng để tìm nhanh hơn.',
      ),
      Bullets([
        'Tạo thư mục “Favorites” chứa 20–30 kick/snare/hat bạn hay dùng nhất.',
        'Gắn sao/tag trong trình duyệt của DAW.',
        'Xóa bớt pack không dùng — thư viện quá lớn khiến bạn mất thời gian chọn hơn là làm nhạc.',
      ]),
      H('Bản quyền sample'),
      Warn(
        'Sample trong pack “royalty-free” được phép dùng trong bài phát hành (đọc kỹ giấy phép). Sample cắt từ bài hát của nghệ sĩ khác thì PHẢI xin phép (clear sample), nếu không bài có thể bị gỡ hoặc mất doanh thu.',
      ),
      Example(
        'Kiểm tra nhanh',
        'Trước khi phát hành, liệt kê mọi sample trong bài và nguồn gốc của chúng. Giữ hóa đơn/giấy phép của sample pack đã mua.',
      ),
    ],
    practice: [
      PracticeTask(
        title: 'Dựng beat từ one-shot',
        goal: 'Hiểu sự khác nhau giữa lập trình one-shot và dùng loop.',
        toolId: 'sequencer',
        steps: [
          'Mở Beat Studio, xóa trống (pattern trống rỗng).',
          'Chỉ dùng các tiếng kick, snare, hat (đều là one-shot) để tự dựng nhịp.',
          'So sánh với một preset có sẵn: bạn thích phần nào hơn?',
        ],
        checkpoint: 'Bạn tự dựng được một nhịp 1 ô nhịp từ các one-shot.',
      ),
      PracticeTask(
        title: 'Sắp xếp thư viện 30 phút',
        goal: 'Tạo thói quen tổ chức giúp làm nhạc nhanh hơn.',
        steps: [
          'Tạo cây thư mục: Drums (Kicks, Snares, Hats, Percs), Loops, FX, Vocals.',
          'Chọn ra 10 kick, 10 snare, 10 hat bạn thích nhất vào “Favorites”.',
          'Đổi tên theo mẫu: Loại_Tính chất_Số (vd. Kick_Punchy_01).',
        ],
        checkpoint: 'Bạn tìm được một tiếng kick ưng ý trong dưới 10 giây.',
      ),
    ],
    quiz: [
      QuizQuestion(
        'Một tiếng snare đơn lẻ được gọi là?',
        ['Loop', 'One-shot', 'Stem', 'Bus'],
        1,
        'One-shot là một tiếng đơn, bạn tự lập trình nhịp cho nó.',
      ),
      QuizQuestion(
        'File “Keys_Loop_120_Fm.wav” cho biết điều gì?',
        ['Loop phím 120 BPM, giọng Fa thứ', 'Kick 120 Hz', 'Loop trống 120 ô nhịp', 'Vocal ở F trưởng'],
        0,
        'Tên file thường ghi nhạc cụ, loại, tempo và giọng.',
      ),
      QuizQuestion(
        'Loop trống có cần khớp giọng (key) với bài không?',
        ['Có, luôn luôn', 'Không, vì trống thường không có cao độ rõ', 'Chỉ khi ở giọng thứ', 'Chỉ khi tempo trên 120'],
        1,
        'Loop trống chủ yếu cần khớp tempo; loop có hợp âm/giai điệu mới cần khớp giọng.',
      ),
      QuizQuestion(
        'Time-stretch dùng để làm gì?',
        ['Đổi cao độ', 'Kéo giãn/nén loop cho khớp tempo mà không đổi cao độ', 'Tăng âm lượng', 'Thêm reverb'],
        1,
        'Warp/stretch khớp tempo loop với bài.',
      ),
      QuizQuestion(
        'Cắt một câu hát từ bài của ca sĩ nổi tiếng để dùng, cần làm gì?',
        ['Không cần gì nếu dưới 10 giây', 'Xin phép (clear sample)', 'Đổi giọng là đủ', 'Ghi tên ca sĩ trong mô tả'],
        1,
        'Không có “quy tắc 10 giây”: mọi sample từ bản ghi có bản quyền đều cần xin phép.',
      ),
    ],
  ),
  // ================================================================
  Lesson(
    id: 'b9',
    title: 'Bass & Bassline cho người mới',
    summary: 'Vai trò của bass, viết bassline theo hợp âm, nhịp với kick và chọn âm sắc bass.',
    minutes: 22,
    objectives: [
      'Hiểu bass vừa là nhịp vừa là hòa âm',
      'Viết bassline theo nốt gốc rồi biến tấu bằng quãng 5, quãng tám',
      'Sắp xếp bass và kick để không đánh nhau',
    ],
    theory: [
      H('Bass làm gì trong bài?'),
      P(
        'Bass là “cây cầu” nối trống và hợp âm. Nó vừa cho cảm giác nhịp (giống trống), vừa cho biết hợp âm đang là gì (giống piano). Bỏ bass đi, bài sẽ nghe trống rỗng như căn nhà không có sàn.',
      ),
      Fig(
        SpectrumFig([('Sub bass', 30, 70), ('Bass (thân)', 60, 300), ('Kick', 45, 120), ('Piano', 100, 4000)]),
        'Bass chiếm vùng tần số thấp nhất. Kick cũng ở đó — vì vậy bass và kick phải “chia phiên”.',
      ),
      H('Bước 1: Chơi nốt gốc'),
      P(
        'Cách an toàn nhất: mỗi hợp âm chơi nốt gốc của nó. Vòng C – G – Am – F thì bass chơi C – G – A – F ở quãng tám thấp. Chỉ vậy thôi đã nghe rất “chuẩn”.',
      ),
      Fig(
        RollFig([(0, 16, 36), (16, 16, 43), (32, 16, 45), (48, 16, 41)], steps: 64, bpm: 100),
        'Bassline nốt gốc, mỗi hợp âm một nốt dài 1 ô nhịp: C – G – A – F. Bấm Nghe.',
      ),
      H('Bước 2: Thêm nhịp'),
      P('Giữ nguyên các nốt nhưng chia nhỏ ra theo nhịp. Bass thường nhịp cùng kick, hoặc chen vào giữa các cú kick.'),
      Fig(
        RollFig([(0, 3, 36), (3, 1, 36), (6, 2, 36), (8, 3, 43), (11, 1, 43), (14, 2, 43)], bpm: 100),
        'Cùng nốt gốc nhưng có nhịp: nốt dài ở phách mạnh, nốt ngắn “đẩy” sang phách sau.',
      ),
      Fig(
        RollFig([(0, 3, 36), (3, 1, 36), (4, 3, 43), (7, 1, 43), (8, 3, 45), (11, 1, 45), (12, 3, 41), (15, 1, 41)], bpm: 100),
        'Bassline đơn giản cho vòng C–G–Am–F: chơi nốt gốc của từng hợp âm, thêm một nốt ngắn để tạo nhịp.',
      ),
      H('Bước 3: Quãng 8 và quãng 5'),
      Bullets([
        'Nhảy lên quãng 8 (cùng tên nốt, cao hơn 12 nửa cung): tạo cảm giác “nảy”, rất hay trong disco, house.',
        'Thêm quãng 5 (cao hơn 7 nửa cung): luôn hợp với hợp âm trưởng lẫn thứ — an toàn tuyệt đối.',
        'Nốt dẫn (passing note): một nốt ngắn đi từng bậc để nối sang hợp âm kế.',
      ]),
      Fig(
        RollFig([(0, 2, 36), (2, 2, 48), (4, 2, 36), (6, 2, 48), (8, 2, 43), (10, 2, 55), (12, 2, 43), (14, 2, 42)], bpm: 118),
        'Bass “octave” kiểu disco: nốt gốc – quãng 8 – nốt gốc… nốt cuối F# là nốt dẫn sang hợp âm kế tiếp.',
      ),
      H('Kick và bass: ai đánh lúc nào?'),
      Fig(
        GridFig([GridRow('Kick', 'x.....x...x.....', sound: DrumSound.kick), GridRow('Bass', '..x.x...x...x.x.')]),
        'Cách 1: bass chen vào khoảng trống giữa các cú kick → cả hai đều rõ. Cách 2: bass đánh cùng kick nhưng dùng sidechain (học ở cấp Nâng cao).',
      ),
      H('Chọn âm sắc bass'),
      TableBlock([
        ['Loại bass', 'Âm sắc', 'Thể loại'],
        ['Sub / 808', 'Gần như sóng sine, rất trầm, dài', 'Trap, hip-hop, R&B'],
        ['Synth bass (saw/square)', 'Có “răng”, nghe rõ trên loa nhỏ', 'House, synthwave, pop'],
        ['Bass điện', 'Ấm, có tiếng gảy dây', 'Funk, indie, neo-soul'],
        ['Reese bass', 'Hai sóng saw lệch nhau, cuồn cuộn', 'Drum & bass, dubstep'],
      ]),
      Warn(
        'Tai nghe/loa nhỏ không phát được sub dưới 60 Hz. Nếu bass chỉ có sub, người nghe bằng điện thoại sẽ không nghe thấy gì — hãy thêm một chút hài âm (saturation hoặc lớp synth phía trên).',
      ),
      Tip('Chơi bass ở quãng 1–2 (C1–C3). Viết bass quá cao sẽ đụng vùng của piano/guitar và mất cảm giác “nền”.'),
    ],
    practice: [
      PracticeTask(
        title: 'Viết 3 phiên bản bassline',
        goal: 'Cảm nhận ba mức độ phức tạp của bass.',
        toolId: 'sequencer',
        steps: [
          'Mở Beat Studio, chọn một vòng hợp âm (ví dụ i – VI – III – VII).',
          'Phiên bản 1: kênh Bass chỉ đánh bậc 0 (nốt gốc) ở bước 1 và 9.',
          'Phiên bản 2: thêm nốt ở bước 4, 7, 12 theo nhịp kick.',
          'Phiên bản 3: thêm bậc 4 (quãng 5) và bậc 7 (quãng 8) xen kẽ.',
          'Lưu cả ba bản và nghe so sánh.',
        ],
        checkpoint: 'Bạn nói được bản nào hợp “chill”, bản nào hợp “dance”.',
      ),
      PracticeTask(
        title: 'Tìm nốt bass trên phím đàn',
        goal: 'Nhận diện nốt gốc của hợp âm.',
        toolId: 'piano',
        steps: [
          'Mở Piano, chơi hợp âm C, G, Am, F ở tay phải.',
          'Tìm nốt gốc của từng hợp âm ở quãng tám thấp nhất và chơi kèm.',
          'Thử thay nốt gốc bằng quãng 5 của nó — nghe khác thế nào?',
        ],
        checkpoint: 'Bạn chơi được bassline nốt gốc cho vòng 4 hợp âm.',
      ),
    ],
    quiz: [
      QuizQuestion(
        'Cách an toàn nhất để viết bassline cho một vòng hợp âm?',
        ['Chơi nốt gốc của từng hợp âm', 'Chơi nốt cao nhất của hợp âm', 'Chơi ngẫu nhiên', 'Chơi cùng giai điệu vocal'],
        0,
        'Nốt gốc định hình hợp âm rõ ràng nhất.',
      ),
      QuizQuestion(
        'Quãng nào “an toàn tuyệt đối” để thêm vào bass?',
        ['Quãng 2 thứ', 'Quãng 5 đúng', 'Quãng 7 thứ', 'Quãng 4 tăng'],
        1,
        'Quãng 5 có trong cả hợp âm trưởng lẫn thứ.',
      ),
      QuizQuestion(
        'Vì sao bass chỉ có sub 808 có thể “biến mất” trên điện thoại?',
        ['Vì loa nhỏ không phát được tần số rất thấp', 'Vì 808 bị lỗi', 'Vì điện thoại tự tắt bass', 'Vì sai tempo'],
        0,
        'Loa nhỏ không tái tạo được dưới ~80 Hz; cần thêm hài âm.',
      ),
      QuizQuestion(
        'Một cách để kick và bass không đánh nhau?',
        ['Pan bass sang trái', 'Cho bass chen vào khoảng trống giữa các cú kick', 'Tăng âm lượng cả hai', 'Dùng reverb dài cho bass'],
        1,
        'Xếp nhịp so le hoặc dùng sidechain.',
      ),
      QuizQuestion(
        'Reese bass thường gặp trong thể loại nào?',
        ['Bossa nova', 'Drum & bass', 'Ballad piano', 'Country'],
        1,
        'Reese là bass đặc trưng của DnB.',
      ),
    ],
  ),
  // ================================================================
  Lesson(
    id: 'b10',
    title: 'Viết giai điệu & Hook',
    summary: 'Hình dáng giai điệu, bước đi và bước nhảy, lặp lại, hỏi–đáp và công thức viết hook dễ nhớ.',
    minutes: 25,
    objectives: [
      'Viết giai điệu dựa trên nốt của hợp âm và âm giai',
      'Dùng lặp lại và biến tấu để giai điệu dễ nhớ',
      'Áp dụng cấu trúc “hỏi – đáp” cho câu nhạc',
    ],
    theory: [
      H('Giai điệu là gì?'),
      P(
        'Giai điệu (melody) là chuỗi nốt nối tiếp mà người nghe có thể ngân nga theo. Hook là phần giai điệu “dính tai” nhất — thứ người ta vẫn hát sau khi tắt nhạc.',
      ),
      H('Hình dáng (contour)'),
      P(
        'Vẽ các nốt lên giấy rồi nối lại, bạn sẽ thấy giai điệu có “hình dáng”: đi lên, đi xuống, hình vòm, hình chữ V… Giai điệu hay thường có một điểm cao nhất rõ ràng (climax).',
      ),
      Fig(
        RollFig(
          [
            (0, 2, 64),
            (2, 2, 65),
            (4, 2, 67),
            (6, 2, 69),
            (8, 4, 72),
            (12, 2, 69),
            (14, 2, 67),
            (16, 2, 65),
            (18, 2, 64),
            (20, 4, 62),
            (24, 8, 60),
          ],
          steps: 32,
          bpm: 100,
        ),
        'Giai điệu hình vòm: đi lên từng bậc tới đỉnh (C cao) rồi đi xuống và kết ở nốt chủ C. Bấm Nghe.',
      ),
      H('Bước đi và bước nhảy'),
      Bullets([
        'Bước đi (step): sang nốt ngay cạnh trong âm giai → mượt, dễ hát.',
        'Bước nhảy (leap): cách từ quãng 3 trở lên → gây chú ý, tạo cảm xúc.',
        'Quy tắc vàng: sau một bước nhảy lớn, đi ngược chiều bằng các bước nhỏ.',
      ]),
      Fig(
        RollFig([(0, 4, 60), (4, 4, 69), (8, 2, 67), (10, 2, 65), (12, 4, 64)], bpm: 90),
        'Nhảy lên quãng 6 (C → A) tạo điểm nhấn, sau đó đi xuống từng bậc để “hạ cánh” nhẹ nhàng.',
      ),
      H('Dựa vào nốt của hợp âm'),
      P(
        'Cách dễ nhất để giai điệu “hợp” với hợp âm: đặt nốt của hợp âm vào phách mạnh (phách 1 và 3), còn các nốt khác của âm giai dùng để nối ở phách yếu.',
      ),
      Fig(
        KeysFig([60, 64, 67], chord: true, labels: ['C', 'E', 'G']),
        'Khi hợp âm là C, các nốt C – E – G đặt ở phách mạnh luôn nghe ổn. D, F, A, B dùng làm nốt nối.',
      ),
      H('Lặp lại và biến tấu'),
      P(
        'Não người thích nhận ra quy luật. Một motif (mẫu nhạc ngắn 2–5 nốt) lặp lại vài lần sẽ dễ nhớ; nhưng lặp y nguyên mãi thì nhàm. Bí quyết: lặp – lặp – đổi.',
      ),
      Formula('A  A  A′  B', caption: 'Câu 1 = motif, câu 2 lặp lại, câu 3 biến tấu nhẹ, câu 4 khác hẳn để kết'),
      H('Hỏi – đáp (Call & Response)'),
      P(
        'Chia giai điệu thành 2 câu: câu “hỏi” kết lửng (dừng ở nốt không phải nốt chủ), câu “đáp” kết trọn vẹn về nốt chủ. Giống một cuộc hội thoại.',
      ),
      Fig(
        RollFig(
          [(0, 2, 67), (2, 2, 69), (4, 2, 67), (6, 2, 64), (8, 8, 62), (16, 2, 67), (18, 2, 69), (20, 2, 67), (22, 2, 64), (24, 8, 60)],
          steps: 32,
          bpm: 100,
        ),
        'Câu hỏi kết ở D (lửng, chờ đợi) — câu đáp gần giống hệt nhưng kết ở C (trọn vẹn). Bấm Nghe để cảm nhận.',
      ),
      Fig(
        RollFig(
          [
            (0, 2, 67),
            (2, 2, 69),
            (4, 4, 72),
            (8, 2, 71),
            (10, 2, 69),
            (12, 4, 67),
            (16, 2, 64),
            (18, 2, 67),
            (20, 6, 69),
            (26, 2, 67),
            (28, 4, 64),
          ],
          steps: 32,
          bpm: 100,
        ),
        'Giai điệu tốt: phần lớn đi từng bậc, thỉnh thoảng nhảy quãng; câu đầu “hỏi”, câu sau “trả lời” và kết về nốt ổn định.',
      ),
      H('Nhịp điệu của giai điệu'),
      P(
        'Hook nổi tiếng thường có nhịp rất đặc trưng — đôi khi chỉ cần gõ nhịp là đã nhận ra bài. Thử viết nhịp trước (gõ tay lên bàn), rồi mới chọn nốt.',
      ),
      Bullets([
        'Bắt đầu câu hát lệch khỏi phách 1 (sau nửa phách) nghe hiện đại, “groove” hơn.',
        'Để khoảng nghỉ: giai điệu cần “thở”. Khoảng lặng làm phần hát sau nổi bật hơn.',
        'Một hook tốt thường nằm gọn trong 1 quãng tám, nhiều nốt lặp lại.',
      ]),
      Tip('Thu âm giọng hát “la la la” bằng điện thoại khi đi bộ hoặc tắm — rất nhiều hook nổi tiếng bắt đầu như vậy.'),
    ],
    practice: [
      PracticeTask(
        title: 'Hook 4 nốt',
        goal: 'Tạo một motif ngắn và phát triển nó theo A A A′ B.',
        toolId: 'sequencer',
        steps: [
          'Mở Beat Studio, chọn preset có hợp âm, mở kênh Giai điệu.',
          'Chỉ dùng 4 nốt trong 1 ô nhịp, đặt nốt của hợp âm ở bước 1 và 9.',
          'Tạo pattern B: copy giai điệu, đổi 1–2 nốt cuối (A′).',
          'Chuyển sang chế độ Bài hát, xếp A – A – B – A và nghe.',
        ],
        checkpoint: 'Bạn ngân nga lại được hook sau khi tắt nhạc.',
      ),
      PracticeTask(
        title: 'Hỏi – đáp trên piano',
        goal: 'Cảm nhận nốt kết lửng và kết trọn vẹn.',
        toolId: 'piano',
        steps: ['Chơi G – A – G – E – D (câu hỏi).', 'Chơi G – A – G – E – C (câu đáp).', 'Tự viết thêm một cặp hỏi–đáp với nốt kết khác.'],
        checkpoint: 'Bạn nghe ra câu nào “chưa xong”, câu nào “đã xong”.',
      ),
    ],
    quiz: [
      QuizQuestion(
        'Sau một bước nhảy lớn, giai điệu thường nên?',
        ['Nhảy tiếp cùng chiều', 'Đi ngược chiều bằng bước nhỏ', 'Dừng hẳn', 'Lặp lại nốt đó 8 lần'],
        1,
        'Bước nhỏ ngược chiều giúp giai điệu cân bằng, dễ hát.',
      ),
      QuizQuestion(
        'Đặt nốt nào ở phách mạnh để giai điệu hợp với hợp âm?',
        ['Nốt ngoài âm giai', 'Nốt thuộc hợp âm đang chơi', 'Nốt cao nhất có thể', 'Bất kỳ nốt nào'],
        1,
        'Nốt hợp âm ở phách mạnh tạo cảm giác hòa hợp.',
      ),
      QuizQuestion(
        'Cấu trúc A A A′ B nghĩa là?',
        ['4 câu khác nhau', 'Lặp, lặp, biến tấu, rồi câu khác để kết', 'Chỉ hát 2 câu', 'Đảo ngược giai điệu'],
        1,
        'Lặp tạo quen thuộc, biến tấu tạo bất ngờ.',
      ),
      QuizQuestion(
        'Câu “hỏi” trong hỏi–đáp thường kết ở đâu?',
        ['Nốt chủ', 'Một nốt chưa ổn định, tạo cảm giác lửng', 'Nốt thấp nhất của bài', 'Khoảng lặng dài'],
        1,
        'Câu hỏi kết lửng, câu đáp mới về nốt chủ.',
      ),
      QuizQuestion(
        'Hook dễ nhớ thường?',
        ['Trải rộng 3 quãng tám', 'Gọn trong khoảng 1 quãng tám, có lặp lại', 'Không có nhịp rõ', 'Dài 32 ô nhịp'],
        1,
        'Gọn, lặp lại, nhịp đặc trưng.',
      ),
    ],
  ),
  // ================================================================
  Lesson(
    id: 'b11',
    title: 'Nhạc cụ ảo & Synth cơ bản',
    summary: 'Sampler và synth, preset, các núm quan trọng nhất (oscillator, filter, envelope) và cách chọn âm sắc.',
    minutes: 22,
    objectives: [
      'Phân biệt sampler (phát âm thanh thu sẵn) và synth (tạo âm thanh từ sóng)',
      'Biết 3 khối chính của một synth: oscillator, filter, envelope',
      'Chỉnh nhanh một preset cho hợp bài',
    ],
    theory: [
      H('Nhạc cụ ảo (VST/AU instrument)'),
      P(
        'Nhạc cụ ảo là plugin nhận nốt MIDI và phát ra âm thanh. Có hai “họ” chính: sampler (phát lại bản thu của nhạc cụ thật — piano, violin, trống) và synth (tự tạo âm thanh từ dạng sóng điện tử).',
      ),
      TableBlock([
        ['', 'Sampler / ROMpler', 'Synthesizer'],
        ['Âm thanh', 'Bản thu nhạc cụ thật', 'Tạo từ dạng sóng'],
        ['Mạnh ở', 'Piano, dây, kèn, trống acoustic', 'Bass điện tử, lead, pad, hiệu ứng'],
        ['Chỉnh sửa', 'Hạn chế (âm lượng, attack…)', 'Gần như vô hạn'],
        ['Ví dụ', 'Kontakt, Sampler, Labs', 'Serum, Vital, Sylenth, synth có sẵn trong DAW'],
      ]),
      H('Synth hoạt động thế nào?'),
      Fig(
        FlowFig(
          ['Oscillator', 'Filter', 'Amp + Envelope', 'Hiệu ứng'],
          notes: ['tạo sóng', 'gọt tần số', 'to/nhỏ theo thời gian', 'reverb, chorus…'],
        ),
        'Đường đi của âm thanh trong một synth đơn giản. Học 3 khối đầu là chỉnh được 80% preset.',
      ),
      H('1. Oscillator – chọn dạng sóng'),
      Fig(WaveFig(), 'Bấm để nghe: Sine tròn và trầm ấm; Triangle mềm; Saw sáng, dày; Square rỗng, “game 8-bit”.'),
      Bullets([
        'Sine → sub bass, tiếng sáo đơn giản.',
        'Saw → lead, pad, supersaw EDM, brass.',
        'Square → bass “chiptune”, lead mềm khi lọc bớt.',
        'Nhiều oscillator lệch nhẹ (detune/unison) → âm thanh dày, rộng.',
      ]),
      H('2. Filter – gọt bớt độ sáng'),
      P(
        'Núm quan trọng nhất là Cutoff của low-pass filter: vặn xuống thì tiếng tối, mềm, xa; vặn lên thì sáng, gắt, gần. Resonance làm nhấn mạnh quanh điểm cắt.',
      ),
      Fig(
        EqFig([EqBand(EqType.lowPass, 900, q: 1.5, label: 'Cutoff 900 Hz')]),
        'Low-pass: giữ phần trầm, gọt phần cao. Quay cutoff từ thấp lên cao chính là tiếng “filter sweep” trong nhạc dance.',
      ),
      H('3. Envelope – âm thanh thay đổi theo thời gian'),
      P('Envelope ADSR quyết định tiếng nổ ra nhanh hay chậm, giữ bao lâu và tắt thế nào.'),
      Fig(AdsrFig(attack: 0.005, decay: 0.3, sustain: 0.2, release: 0.15), 'Tiếng “pluck”: bật lên tức thì rồi nhỏ dần nhanh. Bấm Nghe.'),
      Fig(AdsrFig(attack: 0.6, decay: 0.4, sustain: 0.85, release: 1.0), 'Tiếng “pad”: nở dần từ từ và tắt chậm sau khi thả phím.'),
      H('Chỉnh preset trong 1 phút'),
      Bullets([
        'Quá chói/chen vocal → giảm Cutoff.',
        'Quá “đục” trong mix → tăng Cutoff hoặc dùng EQ cắt bớt trầm.',
        'Muốn tiếng ngắn gọn, nhịp nhàng → giảm Decay/Release.',
        'Muốn tiếng mềm mại → tăng Attack.',
        'Tiếng quá rộng làm rối → giảm Unison/Detune hoặc độ rộng stereo.',
      ], numbered: true),
      Tip('Preset là điểm khởi đầu chứ không phải điểm kết thúc. Producer chuyên nghiệp hầu như luôn chỉnh lại preset cho hợp bài.'),
      Warn('Đừng mất 2 tiếng nghe hết 3.000 preset. Đặt giới hạn: nghe tối đa 20 preset, chọn cái gần nhất rồi tự chỉnh.'),
    ],
    practice: [
      PracticeTask(
        title: 'Khám phá Synth Lab',
        goal: 'Nghe tác dụng của từng khối oscillator, filter, envelope.',
        toolId: 'synth',
        steps: [
          'Mở Synth Lab, chọn sóng Saw, chơi vài nốt.',
          'Kéo Cutoff từ thấp lên cao trong khi giữ nốt.',
          'Đổi Attack lên cao — tiếng thay đổi thế nào?',
          'Thử tạo một tiếng pluck và một tiếng pad.',
        ],
        checkpoint: 'Bạn tạo được tiếng pluck (ngắn) và pad (dài, mềm).',
      ),
      PracticeTask(
        title: 'Đổi âm sắc trong Beat Studio',
        goal: 'Thấy cùng giai điệu nhưng khác nhạc cụ thì cảm xúc khác.',
        toolId: 'sequencer',
        steps: [
          'Mở một beat có giai điệu.',
          'Lần lượt đổi âm sắc Lead, Hợp âm và Bass.',
          'Ghi lại tổ hợp nào hợp “buồn”, tổ hợp nào hợp “sôi động”.',
        ],
        checkpoint: 'Bạn chọn được âm sắc phù hợp với cảm xúc của beat.',
      ),
    ],
    quiz: [
      QuizQuestion(
        'Muốn tiếng piano thật nhất, nên dùng?',
        ['Synth sóng square', 'Sampler với bản thu piano', 'Chỉ dùng EQ', 'LFO'],
        1,
        'Sampler phát lại bản thu nhạc cụ thật.',
      ),
      QuizQuestion(
        'Núm nào làm tiếng synth tối/sáng?',
        ['Attack', 'Cutoff của filter', 'Pan', 'Release'],
        1,
        'Cutoff quyết định phần cao được giữ lại bao nhiêu.',
      ),
      QuizQuestion(
        'Tiếng pad mềm, nở dần cần chỉnh gì?',
        ['Attack chậm, release dài', 'Attack 0, sustain 0', 'Cutoff tối đa', 'Bỏ envelope'],
        0,
        'Attack chậm tạo cảm giác “nở”, release dài tạo đuôi mềm.',
      ),
      QuizQuestion(
        'Dạng sóng nào thường dùng cho sub bass?',
        ['Saw', 'Sine', 'Noise', 'Square có unison 7'],
        1,
        'Sine chỉ có tần số gốc → sub sạch.',
      ),
      QuizQuestion(
        'Lead synth quá chói, đè lên vocal. Thử gì trước?',
        ['Tăng resonance', 'Giảm cutoff hoặc EQ cắt bớt cao', 'Tăng unison', 'Tăng âm lượng'],
        1,
        'Giảm phần cao giúp lead lùi lại phía sau vocal.',
      ),
    ],
  ),
  // ================================================================
  Lesson(
    id: 'b12',
    title: 'Groove: Quantize, Swing & Humanize',
    summary: 'Vì sao nhịp “đúng tuyệt đối” lại nghe cứng, và cách dùng quantize, swing, velocity để tạo groove.',
    minutes: 20,
    objectives: [
      'Hiểu quantize và khi nào nên/không nên dùng 100%',
      'Dùng swing để tạo cảm giác “nhún”',
      'Dùng velocity và lệch thời gian nhẹ để trống có hồn',
    ],
    theory: [
      H('Groove là gì?'),
      P(
        'Groove là cảm giác khiến người nghe muốn gật gù, nhún nhảy. Nó không đến từ việc chơi “đúng” mà đến từ những sai lệch nhỏ CÓ CHỦ Ý: nốt hơi sớm, hơi muộn, chỗ mạnh chỗ nhẹ.',
      ),
      H('Quantize – nắn về lưới'),
      P(
        'Khi bạn chơi bằng MIDI keyboard, các nốt không bao giờ rơi đúng vạch lưới. Quantize tự động kéo chúng về vạch gần nhất. Dùng 100% thì gọn gàng nhưng dễ “máy móc”.',
      ),
      Bullets([
        'Quantize 100%: nhạc điện tử, trap, EDM — sự chính xác là một phần của phong cách.',
        'Quantize 50–80% (strength): giữ một chút “tay người”, hợp pop, R&B, lo-fi.',
        'Không quantize: jazz, nhạc mộc, đoạn chơi có cảm xúc tự do.',
      ]),
      H('Swing – nhún nhịp'),
      P('Swing đẩy các nốt ở vị trí chẵn (nốt thứ 2, 4, 6… của mỗi cặp) đi muộn một chút. Kết quả: nhịp “đung đưa” thay vì đều tăm tắp.'),
      Fig(
        GridFig([
          GridRow('Kick', 'x.....x...x.....', sound: DrumSound.kick),
          GridRow('Snare', '....x.......x...', sound: DrumSound.snare),
          GridRow('Hi-hat', 'xoxoxoxoxoxoxoxo', sound: DrumSound.closedHat),
        ], bpm: 92),
        'Không swing: hi-hat đều như máy. Bấm Nghe rồi so với hình dưới.',
      ),
      Fig(
        GridFig(
          [
            GridRow('Kick', 'x.....x...x.....', sound: DrumSound.kick),
            GridRow('Snare', '....x.......x...', sound: DrumSound.snare),
            GridRow('Hi-hat', 'xoxoxoxoxoxoxoxo', sound: DrumSound.closedHat),
          ],
          bpm: 92,
          swing: 0.35,
        ),
        'Cùng pattern, swing 35%: các nốt hi-hat nhẹ đi muộn hơn → cảm giác boom-bap, lo-fi.',
      ),
      TableBlock([
        ['Swing', 'Cảm giác', 'Thể loại'],
        ['0%', 'Thẳng, máy móc', 'Techno, trap, EDM'],
        ['10–25%', 'Nhún nhẹ', 'House, pop, R&B'],
        ['30–50%', 'Đung đưa rõ', 'Hip-hop boom-bap, lo-fi, UK garage'],
        ['60%+', 'Gần nhịp 3 (shuffle)', 'Blues, shuffle, swing jazz'],
      ]),
      H('Velocity – mạnh và nhẹ'),
      P(
        'Velocity là lực bấm phím (0–127). Tay trống thật không bao giờ đánh mọi nốt mạnh như nhau: phách mạnh to hơn, ghost note rất nhẹ.',
      ),
      Fig(
        GridFig([
          GridRow('Hi-hat', 'xoooxoooxoooxooo', sound: DrumSound.closedHat),
          GridRow('Snare', '....x..o.o..x...', sound: DrumSound.snare),
          GridRow('Kick', 'x.......x.x.....', sound: DrumSound.kick),
        ], bpm: 96),
        'Ô đậm = velocity cao, ô nhạt = thấp. Hi-hat nhấn ở đầu mỗi phách và ghost note của snare tạo “hơi thở”.',
      ),
      H('Humanize – lệch thời gian'),
      Bullets([
        'Dịch snare muộn 5–15 ms: cảm giác “lười”, thư thái (laid-back) — đặc trưng neo-soul, lo-fi.',
        'Dịch hi-hat sớm vài ms: cảm giác hối hả, đẩy về trước.',
        'Ngẫu nhiên hóa velocity ±10%: bớt cảm giác “copy–paste”.',
      ]),
      Warn('Đừng humanize kick và bass quá nhiều — nền móng cần chắc. Lệch thời gian chủ yếu cho hi-hat, percussion, snare.'),
      Example(
        'Thử nghiệm nhanh',
        'Lấy một vòng hi-hat 16 nốt đều nhau, giảm velocity các nốt lẻ còn 60%. Chỉ một thay đổi nhỏ đó đã biến tiếng máy thành tiếng người chơi.',
      ),
    ],
    practice: [
      PracticeTask(
        title: 'Thí nghiệm swing',
        goal: 'Nghe sự khác biệt giữa các mức swing.',
        toolId: 'sequencer',
        steps: [
          'Mở Beat Studio, chọn preset Boom-bap hoặc Lo-fi.',
          'Đặt Swing 0%, nghe 2 vòng.',
          'Tăng lên 20%, 40%, 60% — mỗi mức nghe 2 vòng.',
          'Chọn mức bạn thấy “groove” nhất và lưu beat.',
        ],
        checkpoint: 'Bạn chọn được mức swing phù hợp và giải thích vì sao.',
      ),
      PracticeTask(
        title: 'Hi-hat có hồn',
        goal: 'Dùng velocity tạo groove cho hi-hat.',
        toolId: 'sequencer',
        steps: [
          'Bật hi-hat ở cả 16 bước.',
          'Đặt các bước 1, 5, 9, 13 mạnh; các bước còn lại nhẹ.',
          'Thêm 2 ghost note snare ở bước 8 và 10.',
          'So sánh với phiên bản tất cả mạnh như nhau.',
        ],
        checkpoint: 'Phiên bản có velocity nghe tự nhiên, ít “máy” hơn.',
      ),
    ],
    quiz: [
      QuizQuestion(
        'Swing làm gì với nhịp?',
        ['Tăng tempo', 'Đẩy các nốt chẵn đi muộn một chút', 'Tắt hi-hat', 'Đổi giọng'],
        1,
        'Swing làm lệch nhẹ các nốt ở vị trí chẵn.',
      ),
      QuizQuestion(
        'Thể loại nào thường dùng swing nhiều?',
        ['Techno', 'Hip-hop boom-bap / lo-fi', 'Trap hiện đại', 'Hardstyle'],
        1,
        'Boom-bap và lo-fi nổi tiếng với nhịp “nhún”.',
      ),
      QuizQuestion(
        'Velocity là gì?',
        ['Tốc độ bài', 'Lực đánh của nốt', 'Độ dài nốt', 'Cao độ'],
        1,
        'Velocity = lực bấm, ảnh hưởng âm lượng/âm sắc.',
      ),
      QuizQuestion(
        'Dịch snare muộn vài ms tạo cảm giác gì?',
        ['Hối hả', 'Thư thái, “laid-back”', 'Lệch tông', 'Không thay đổi gì'],
        1,
        'Snare muộn tạo cảm giác lười, thư thái.',
      ),
      QuizQuestion(
        'Phần nào nên giữ chắc, ít humanize?',
        ['Hi-hat', 'Shaker', 'Kick và bass', 'Percussion phụ'],
        2,
        'Kick và bass là nền móng nhịp, cần ổn định.',
      ),
    ],
  ),
];
