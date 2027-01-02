import '../../models/course.dart';

/// Dẫn dắt cho từng bài: ví von trước, giải nghĩa từ mới, rồi tóm tắt.
const lessonGuides = <String, LessonGuide>{
  // ---------------- Cơ bản ----------------
  'b1': LessonGuide(
    'Producer giống đạo diễn phim: không nhất thiết tự diễn mọi vai, nhưng quyết định bộ phim nghe ra sao.',
    [('Beat', 'Phần nhạc nền có trống.'), ('DAW', 'Phần mềm làm nhạc.'), ('Plugin', 'Nhạc cụ hoặc hiệu ứng cắm thêm vào DAW.')],
    [
      '5 chặng: ý tưởng → sáng tác → sắp xếp → mixing → mastering.',
      'Máy tính, DAW và tai nghe là đủ để bắt đầu.',
      'Kỹ năng quan trọng hơn thiết bị.',
    ],
  ),
  'b2': LessonGuide(
    'Âm thanh giống gợn sóng trên mặt nước: sóng dày thì tiếng cao, sóng lớn thì tiếng to, hình dạng sóng cho ra “màu” tiếng.',
    [
      ('Hz', 'Số lần rung mỗi giây.'),
      ('dB', 'Đơn vị đo độ to.'),
      ('Clipping', 'Méo tiếng do vượt mức tối đa.'),
      ('Hài âm', 'Các tần số phụ tạo màu âm thanh.'),
    ],
    ['Tần số quyết định cao thấp, biên độ quyết định to nhỏ.', '0 dBFS là trần, không được vượt.', 'Hài âm làm piano khác violin.'],
  ),
  'b13': LessonGuide(
    'Máy tính ghi âm giống quay phim: chụp rất nhiều “khung hình” của sóng âm mỗi giây rồi phát lại liên tiếp.',
    [
      ('Sample rate', 'Số lần chụp mỗi giây.'),
      ('Stereo', 'Âm thanh có trái và phải.'),
      ('Phase (pha)', 'Sóng đang đi lên hay đi xuống tại một thời điểm.'),
      ('Latency', 'Độ trễ từ lúc bấm đến lúc nghe.'),
    ],
    ['Đặt project 48 kHz / 24-bit.', 'Hai sóng ngược pha sẽ xóa nhau.', 'Thu âm: buffer nhỏ. Mix: buffer lớn.'],
  ),
  'b3': LessonGuide(
    'DAW là một phòng thu thu nhỏ: có tủ nhạc cụ, cuộn phim để xếp bài, bảng vẽ nốt và bàn chỉnh âm lượng.',
    [
      ('Track', 'Một hàng dành cho một nhạc cụ hoặc một giọng.'),
      ('MIDI', 'Lệnh chơi nốt, tự nó không kêu.'),
      ('BPM', 'Số phách mỗi phút.'),
      ('Export', 'Xuất bài thành file.'),
    ],
    ['MIDI là bản nhạc, audio là băng ghi âm.', 'Nhạc cụ tạo tiếng, hiệu ứng sửa tiếng.', 'Lưu thường xuyên và đặt tên rõ ràng.'],
  ),
  'b4': LessonGuide(
    'Nhịp trống giống nhịp tim của bài: đều đặn, và mọi nhạc cụ khác dựa vào đó.',
    [
      ('Phách', 'Một lần gõ chân.'),
      ('Ô nhịp', 'Nhóm 4 phách.'),
      ('Kick / Snare / Hi-hat', 'Trống trầm / tiếng chát / tiếng tích.'),
      ('Half-time', 'Cảm giác chậm còn một nửa.'),
    ],
    ['Phách 1–4 nằm ở ô 1, 5, 9, 13.', 'Đặt kick trước, rồi snare, rồi hi-hat.', 'House đạp đều, Boom-bap lệch, Trap half-time.'],
  ),
  'b12': LessonGuide(
    'Người đánh trống thật không bao giờ đều như đồng hồ. Chính những chỗ lệch nhỏ ấy làm ta muốn gật đầu.',
    [
      ('Groove', 'Cảm giác muốn nhún theo nhạc.'),
      ('Quantize', 'Nắn nốt về đúng nhịp.'),
      ('Swing', 'Làm trễ các nốt xen giữa.'),
      ('Velocity', 'Độ mạnh của một nốt.'),
    ],
    [
      'Đổi mạnh nhẹ trước, rồi mới đến swing.',
      'Quantize 100% không phải lúc nào cũng tốt.',
      'Giữ kick và bass chắc, lệch nhẹ hi-hat và snare.',
    ],
  ),
  'b5': LessonGuide(
    '12 nốt là bảng màu đầy đủ. Âm giai là vài màu bạn chọn ra cho một bức tranh.',
    [
      ('Nửa cung', 'Khoảng cách giữa hai phím cạnh nhau.'),
      ('Quãng', 'Khoảng cách giữa hai nốt.'),
      ('Âm giai', 'Bộ 7 nốt dùng cho một bài.'),
      ('Giọng', 'Âm giai cộng với nốt làm “nhà”, ví dụ La thứ.'),
    ],
    ['Quãng 3 trưởng = 4 nửa cung, quãng 3 thứ = 3.', 'Trưởng nghe tươi, thứ nghe buồn.', 'Toàn phím trắng là C trưởng hoặc A thứ.'],
  ),
  'b14': LessonGuide(
    'Hợp âm là phông nền cảm xúc: cùng một câu hát, đổi phông là đổi tâm trạng.',
    [
      ('Hợp âm', 'Nhiều nốt vang cùng lúc.'),
      ('Nốt gốc', 'Nốt đặt tên cho hợp âm.'),
      ('Số La Mã', 'Vị trí hợp âm trong giọng.'),
      ('Vòng hợp âm', 'Chuỗi hợp âm lặp lại.'),
    ],
    ['Dựng hợp âm: lấy một nốt, bỏ một nốt.', '3 nửa cung dưới cùng là thứ, 4 là trưởng.', 'Bắt đầu bằng vòng có sẵn.'],
  ),
  'b9': LessonGuide(
    'Bass là cái sàn nhà: ít ai để ý, nhưng bỏ đi thì mọi thứ chênh vênh.',
    [
      ('Bassline', 'Đường nốt trầm của bài.'),
      ('808 / Sub', 'Bass rất trầm, gần như chỉ rung.'),
      ('Quãng 8', 'Cùng tên nốt, cao hoặc thấp hơn một bậc.'),
    ],
    ['Bắt đầu bằng nốt gốc của hợp âm.', 'Nhịp bass phải ăn khớp với kick.', 'Thử nghe trên loa nhỏ xem còn thấy bass không.'],
  ),
  'b10': LessonGuide(
    'Giai điệu giống một câu nói: có chỗ lên giọng, chỗ xuống giọng, và có chỗ ngừng để thở.',
    [('Melody', 'Giai điệu.'), ('Hook', 'Câu dễ nhớ nhất của bài.'), ('Motif', 'Mẫu nhạc ngắn 2–5 nốt.')],
    ['Đặt nốt của hợp âm vào phách mạnh.', 'Lặp, lặp, rồi đổi.', 'Ngân nga lại được thì mới là hook.'],
  ),
  'b8': LessonGuide(
    'Sample giống nguyên liệu làm sẵn: tiết kiệm thời gian, nhưng phải chọn cho hợp món và đúng nguồn gốc.',
    [
      ('One-shot', 'Một tiếng đơn lẻ.'),
      ('Loop', 'Đoạn lặp được.'),
      ('Time-stretch', 'Đổi tốc độ mà giữ cao độ.'),
      ('Royalty-free', 'Được dùng theo giấy phép, không trả thêm tiền bản quyền.'),
    ],
    ['Loop phải khớp tempo; loop có nốt còn phải khớp giọng.', 'Giữ thư viện nhỏ mà chất.', 'Lấy từ bài người khác thì phải xin phép.'],
  ),
  'b11': LessonGuide(
    'Sampler là máy phát lại bản thu. Synth là bộ đất nặn: bạn tự tạo hình âm thanh từ đầu.',
    [
      ('Synth', 'Nhạc cụ tự tạo âm bằng điện tử.'),
      ('Preset', 'Âm thanh cài sẵn.'),
      ('Filter', 'Núm làm tiếng tối hoặc sáng.'),
      ('Envelope', 'Cách tiếng to lên rồi tắt đi.'),
    ],
    ['Oscillator tạo tiếng, filter gọt, envelope định hình.', 'Cutoff là núm nên vặn đầu tiên.', 'Chọn preset gần đúng rồi chỉnh.'],
  ),
  'b6': LessonGuide(
    'Một bài hát giống một câu chuyện: mở đầu, dẫn dắt, cao trào, nghỉ, rồi kết.',
    [
      ('Arrangement', 'Xếp đoạn và nhạc cụ theo thời gian.'),
      ('Verse / Chorus', 'Đoạn kể / điệp khúc.'),
      ('Drop', 'Cao trào của nhạc điện tử.'),
      ('Transition', 'Đoạn nối giữa hai phần.'),
    ],
    ['Các đoạn thường dài 4, 8, 16 ô nhịp.', 'Làm đoạn đầy nhất trước, rồi bớt lớp.', 'Muốn cao trào mạnh thì đoạn trước phải yên.'],
  ),
  'b7': LessonGuide(
    'Mixer giống người chỉ huy dàn hợp xướng: bảo người này hát to lên, người kia nhỏ lại, đứng sang trái hay phải.',
    [
      ('Fader', 'Thanh trượt âm lượng.'),
      ('Gain', 'Mức tiếng đi vào kênh.'),
      ('Master', 'Kênh tổng của cả bài.'),
      ('Headroom', 'Khoảng trống còn lại trước 0 dB.'),
    ],
    ['Cân bằng bằng fader trước mọi hiệu ứng.', 'Master đỏ thì hạ các kênh.', 'Nghe nhỏ để biết tiếng nào đang quá to.'],
  ),
  'b15': LessonGuide(
    'Lời Việt giống xỏ giày vào chân: chữ phải vừa với nốt, cố nhét thì đau, người nghe cũng nghe nhầm.',
    [
      ('Thanh điệu', 'Sáu dấu của tiếng Việt.'),
      ('Âm tiết', 'Một tiếng phát ra, thường ứng với một nốt.'),
      ('Luyến', 'Hát trượt một chữ qua nhiều nốt.'),
    ],
    [
      'Sắc, ngã lên cao; huyền, nặng, hỏi xuống thấp.',
      'Ngân giai điệu trước, ghép chữ sau.',
      'Hát cho người khác nghe để bắt lỗi nghe nhầm.',
    ],
  ),
  'b16': LessonGuide(
    'Giống bài thi lái xe: từng thao tác bạn đã tập riêng, giờ chạy trọn một vòng.',
    [('Đồ án', 'Bài làm trọn một sản phẩm.'), ('Demo', 'Bản nháp nghe được trọn bài.'), ('Deadline', 'Hạn phải xong.')],
    ['Xong quan trọng hơn hoàn hảo.', 'Đi từ trống lên, xếp bài và cân sau cùng.', 'Ghi một điều để làm tốt hơn ở bài sau.'],
  ),
  // ---------------- Nâng cao ----------------
  'a4': LessonGuide(
    'Subtractive nghĩa là gọt bớt, giống tạc tượng: bắt đầu từ khối âm thanh dày rồi cắt đi phần không cần.',
    [
      ('Oscillator', 'Nguồn phát ra sóng âm.'),
      ('Cutoff', 'Điểm bộ lọc bắt đầu cắt.'),
      ('ADSR', 'Bốn giai đoạn: lên, giảm, giữ, tắt.'),
      ('LFO', 'Sóng rất chậm dùng để tự vặn núm.'),
    ],
    ['Thứ tự: oscillator → filter → envelope → LFO.', 'Pluck: tắt nhanh. Pad: lên chậm, ngân dài.', 'Mỗi lần chỉ đổi một núm rồi nghe.'],
  ),
  'a5': LessonGuide(
    'Thu âm giống chụp ảnh: nguồn sáng tốt ngay từ đầu thì chỉnh sửa sau rất nhẹ.',
    [
      ('Chop', 'Cắt sample thành miếng nhỏ.'),
      ('Comping', 'Ghép đoạn hay nhất từ nhiều lần thu.'),
      ('Tuning', 'Chỉnh cao độ giọng.'),
      ('De-esser', 'Công cụ giảm tiếng “s” chói.'),
    ],
    ['Phòng ít vang và đúng khoảng cách mic quan trọng hơn mic đắt.', 'Thu đỉnh khoảng −12 đến −6 dBFS.', 'Thu nhiều lần rồi comping.'],
  ),
  'a6': LessonGuide(
    'Mixing giống dọn một căn phòng: sắp xếp trước, chỉnh cái lớn trước, trang trí sau cùng.',
    [
      ('Session', 'Project đang làm.'),
      ('Gain staging', 'Giữ mức tiếng vừa phải ở mọi khâu.'),
      ('Reference track', 'Bài chuẩn để so sánh.'),
      ('Bus', 'Kênh gộp nhiều track.'),
    ],
    ['Dọn và đặt tên track trước khi mix.', 'Cân âm lượng và pan trước, hiệu ứng sau.', 'So với bài tham chiếu ở cùng độ to.'],
  ),
  'a1': LessonGuide(
    'EQ giống núm Bass – Treble trên loa, nhưng cho bạn chọn đúng vùng nào muốn to lên hay nhỏ đi.',
    [
      ('Filter', 'Bộ lọc cho qua hoặc chặn một vùng tần số.'),
      ('High-pass', 'Cắt phần trầm, cho phần cao đi qua.'),
      ('Q', 'Độ rộng của vùng bị chỉnh.'),
      ('Masking', 'Hai tiếng cùng vùng che lấp nhau.'),
    ],
    ['Cắt hẹp, tăng rộng.', 'Thử cắt cái đang che trước khi tăng cái bị che.', 'Chỉnh khi nghe cả bài, không chỉ solo.'],
  ),
  'a2': LessonGuide(
    'Compressor giống một người luôn tay vặn nhỏ volume mỗi khi tiếng to vọt lên.',
    [
      ('Threshold', 'Mức mà vượt qua thì bắt đầu nén.'),
      ('Ratio', 'Nén mạnh đến đâu.'),
      ('Attack / Release', 'Bắt đầu nén / thả ra nhanh hay chậm.'),
      ('Transient', 'Cú đánh sắc ở đầu một tiếng.'),
    ],
    ['Hạ threshold cho đến khi thấy kim giảm 3–6 dB.', 'Attack chậm giữ lại độ “đấm”.', 'Không nghe ra khác biệt thì bỏ compressor.'],
  ),
  'a8': LessonGuide(
    'Saturation giống nêm thêm gia vị: một chút làm âm thanh đậm đà, quá tay thì gắt.',
    [
      ('Saturation', 'Méo nhẹ có chủ ý để thêm hài âm.'),
      ('Distortion', 'Méo mạnh, nghe rõ.'),
      ('Drive', 'Núm đẩy tín hiệu vào để méo nhiều hơn.'),
      ('Tape / Tube', 'Kiểu méo mô phỏng băng từ / đèn điện tử.'),
    ],
    [
      'Hài âm thêm vào giúp bass nghe được trên loa nhỏ.',
      'So sánh trước và sau ở cùng độ to.',
      'Dùng ít trên nhiều track thay vì nhiều trên một track.',
    ],
  ),
  'a7': LessonGuide(
    'Routing là hệ thống đường ống: tiếng từ mỗi nhạc cụ chảy qua đâu trước khi ra loa.',
    [
      ('Bus / Group', 'Kênh gom nhiều track để chỉnh chung.'),
      ('Send', 'Gửi một bản sao tiếng sang kênh khác.'),
      ('Return', 'Kênh nhận bản sao đó, thường chứa reverb/delay.'),
      ('Pre / Post fader', 'Lấy tiếng trước hay sau thanh âm lượng.'),
    ],
    ['Bus để chỉnh cả nhóm một lần.', 'Send/return để nhiều track dùng chung một reverb.', 'Kênh return để hiệu ứng 100% wet.'],
  ),
  'a3': LessonGuide(
    'Reverb cho biết bạn đang đứng trong phòng nhỏ hay nhà thờ. Delay là tiếng vọng trong núi.',
    [
      ('Reverb', 'Tiếng vang của không gian.'),
      ('Delay', 'Tiếng lặp lại.'),
      ('Decay', 'Đuôi vang kéo dài bao lâu.'),
      ('Wet / Dry', 'Phần đã xử lý / phần gốc.'),
    ],
    ['Muốn xa: nhỏ hơn, tối hơn, nhiều vang hơn.', 'Cắt bớt trầm và cao của reverb cho đỡ đục.', 'Canh delay theo BPM.'],
  ),
  'a12': LessonGuide(
    'Stereo là sân khấu trước mặt bạn: ai đứng giữa, ai đứng hai bên, sân khấu rộng bao nhiêu.',
    [
      ('Pan', 'Vị trí trái – phải.'),
      ('LCR', 'Chỉ đặt hẳn trái, giữa hoặc hẳn phải.'),
      ('Haas', 'Làm trễ một bên vài mili giây để nghe rộng.'),
      ('Mono compatibility', 'Gộp mono vẫn nghe ổn.'),
    ],
    ['Trầm và giọng chính ở giữa.', 'Thu hai lần rồi pan hai bên nghe rộng và an toàn.', 'Luôn bấm mono để kiểm tra.'],
  ),
  'a10': LessonGuide(
    'Bộ trống là một đội: mỗi người một vùng âm và một vai, không ai giẫm chân ai.',
    [
      ('Transient', 'Cú đánh đầu tiên của tiếng trống.'),
      ('Drum bus', 'Kênh gom toàn bộ trống.'),
      ('Glue', 'Nén nhẹ cho các tiếng dính lại.'),
      ('Parallel', 'Trộn bản nén mạnh với bản gốc.'),
    ],
    ['Chọn tiếng hay trước khi chỉnh.', 'Chỉnh từng tiếng, rồi chỉnh cả bus.', 'Giữ cú đánh bằng attack chậm.'],
  ),
  'a11': LessonGuide(
    'Giọng hát là nhân vật chính: dọn sạch, giữ đều, làm rõ, rồi mới trang điểm thêm không gian.',
    [
      ('Clean-up', 'Xóa tiếng ồn, tiếng thở quá to.'),
      ('De-esser', 'Giảm tiếng “s”.'),
      ('Double', 'Hát lại lần hai chồng lên.'),
      ('Adlib', 'Câu hát chêm ngẫu hứng.'),
    ],
    [
      'Thứ tự: dọn → EQ cắt → nén → de-esser → vang.',
      'Hai lần nén nhẹ tự nhiên hơn một lần nén mạnh.',
      'Dùng automation để từng chữ đều rõ.',
    ],
  ),
  'a9': LessonGuide(
    'Automation giống nhờ một trợ lý vặn núm đúng lúc trong khi bài đang chạy.',
    [
      ('Automation', 'Đường vẽ để một núm tự thay đổi theo thời gian.'),
      ('Build-up', 'Đoạn dồn nén trước cao trào.'),
      ('Riser', 'Tiếng dâng cao dần.'),
      ('Fill', 'Vài nốt trống báo hiệu đoạn mới.'),
    ],
    ['Gần như núm nào cũng automate được.', 'Build-up tăng dần, drop bung ra.', 'Khoảng lặng ngắn trước drop rất hiệu quả.'],
  ),
  'a13': LessonGuide(
    'Giống đi khám bệnh: nói đúng triệu chứng, tìm đúng chỗ đau, rồi mới kê thuốc.',
    [('Muddy', 'Đục, bùn ở dải trầm giữa.'), ('Harsh', 'Chói, mệt tai.'), ('Clipper', 'Công cụ gọt đỉnh nhọn.')],
    ['Tìm thủ phạm bằng mute trước khi thêm plugin.', 'Đục: 200–500 Hz. Chói: 2–5 kHz.', 'Sửa bằng cách đơn giản nhất trước.'],
  ),
  'a14': LessonGuide(
    'Giống nấu trọn một bữa: biết từng món rồi, giờ phải lo thứ tự, thời gian và nếm lại trước khi dọn.',
    [
      ('Multitrack', 'Bộ file riêng của từng nhạc cụ.'),
      ('Headroom', 'Chỗ trống còn lại dưới 0 dBFS.'),
      ('Recall', 'Mở lại bản mix để sửa sau.'),
    ],
    ['Mỗi lượt mix một mục đích.', 'Luôn so trước – sau ở cùng độ to.', 'Giới hạn số lần sửa rồi chốt.'],
  ),
  // ---------------- Rất nâng cao ----------------
  'e5': LessonGuide(
    'Nếu 7 hợp âm trong giọng là bảng màu cơ bản, bài này dạy cách mượn thêm màu từ hộp khác đúng lúc.',
    [
      ('Mode', 'Âm giai tạo ra bằng cách đổi nốt làm “nhà”.'),
      ('Borrowed chord', 'Hợp âm mượn từ giọng cùng tên.'),
      ('Secondary dominant', 'Hợp âm dẫn tạm vào một hợp âm khác.'),
      ('Voice leading', 'Cách từng nốt đi sang hợp âm sau.'),
    ],
    ['Một hợp âm “lạ” là đủ gây chú ý.', 'Đảo hợp âm để các nốt di chuyển ít.', 'Căng rồi giải tỏa tạo ra cảm xúc.'],
  ),
  'e10': LessonGuide(
    'Nhịp 4/4 là đi bộ. Nhịp lẻ và polyrhythm là vừa đi vừa vỗ tay theo một chu kỳ khác.',
    [
      ('Odd meter', 'Nhịp có số phách lẻ, như 7/8.'),
      ('Polyrhythm', 'Hai cách chia nhịp chạy cùng lúc.'),
      ('Triplet', 'Chia một phách làm 3.'),
      ('Dotted', 'Nốt dài thêm một nửa.'),
    ],
    ['Đếm lớn thành nhóm 2 và 3.', '3 chọi 2 là polyrhythm dễ nhất.', 'Giữ một thứ đều đặn để người nghe bám vào.'],
  ),
  'e4': LessonGuide(
    'Ba cách tạo tiếng mới: cho sóng này lắc sóng kia (FM), lật qua các khung sóng (wavetable), hoặc xé âm thanh thành hạt (granular).',
    [
      ('Carrier / Modulator', 'Sóng được nghe / sóng làm nó biến dạng.'),
      ('Wavetable', 'Dãy dạng sóng để quét qua.'),
      ('Grain', 'Mẩu âm thanh vài chục mili giây.'),
      ('Resampling', 'Xuất tiếng ra rồi xử lý tiếp như sample.'),
    ],
    ['FM: chuông, kim loại, bass gắt.', 'Wavetable: tiếng chuyển động.', 'Layer mỗi lớp một nhiệm vụ.'],
  ),
  'e12': LessonGuide(
    'Bass hiện đại chia hai tầng: tầng dưới giữ yên cho chắc, tầng trên tha hồ biến hóa.',
    [
      ('Sub', 'Tầng trầm nhất, thường là sine.'),
      ('Reese', 'Hai sóng saw lệch nhau, cuồn cuộn.'),
      ('Wobble', 'Bass “oa oa” do LFO đóng mở filter.'),
      ('Formant', 'Vùng cộng hưởng làm tiếng như đang nói.'),
    ],
    ['Tách sub riêng và giữ mono.', 'Méo và làm rộng chỉ ở tầng trên.', 'Resample rồi cắt ghép để có nét riêng.'],
  ),
  'e9': LessonGuide(
    'Mix là làm giọng nghe hay. Vocal production là quyết định hát gì, mấy lớp, lớp nào vào lúc nào.',
    [
      ('Comping', 'Ghép take hay nhất.'),
      ('Harmony', 'Bè hát khác nốt đi cùng giai điệu.'),
      ('Stack', 'Nhiều lớp giọng chồng lên.'),
      ('Vocal chop', 'Cắt giọng thành nhạc cụ.'),
    ],
    ['Cảm xúc quan trọng hơn hoàn hảo.', 'Tuning nhẹ để còn tự nhiên, trừ khi muốn hiệu ứng.', 'Chorus dày hơn verse bằng thêm lớp.'],
  ),
  'e8': LessonGuide(
    'Remix giống cải tạo nhà: giữ lại phần khiến người ta nhận ra, xây mới phần còn lại.',
    [
      ('Stem', 'File riêng của một nhóm tiếng.'),
      ('Acapella', 'Giọng hát không nhạc.'),
      ('Warp', 'Kéo giãn để khớp tempo.'),
      ('Bootleg', 'Remix chưa được cấp phép.'),
    ],
    ['Tìm tempo và giọng trước tiên.', 'Dựng nhạc mới quanh giọng hát.', 'Phát hành thì phải có phép.'],
  ),
  'e11': LessonGuide(
    'Căn phòng giống một chiếc EQ vô hình: nó tự làm vài tiếng to lên, vài tiếng mất đi trước khi đến tai bạn.',
    [
      ('Monitor', 'Loa kiểm âm.'),
      ('Room mode', 'Tần số trầm bị phòng cộng dồn hoặc triệt tiêu.'),
      ('Phản xạ sớm', 'Tiếng dội tường đến ngay sau tiếng trực tiếp.'),
      ('Bass trap', 'Vật hút âm trầm đặt ở góc.'),
    ],
    ['Loa và đầu bạn tạo tam giác đều.', 'Xử lý phòng trước khi mua loa đắt.', 'Kiểm tra bằng tai nghe quen thuộc.'],
  ),
  'e2': LessonGuide(
    'Tai và não không đo âm thanh như máy. Hiểu chỗ chúng bị “đánh lừa” thì mix được hiệu quả hơn.',
    [
      ('Psychoacoustics', 'Cách não cảm nhận âm thanh.'),
      ('Fletcher–Munson', 'Nghe nhỏ thì trầm và cao có vẻ yếu đi.'),
      ('Mid / Side', 'Phần giữa / phần hai bên.'),
      ('Dynamic EQ', 'EQ chỉ chỉnh khi vùng đó vượt ngưỡng.'),
    ],
    [
      'Đổi âm lượng nghe để kiểm tra bản mix.',
      'Âm này có thể che âm kia dù vẫn đang phát.',
      'Chọn công cụ theo vấn đề: tĩnh hay lúc có lúc không.',
    ],
  ),
  'e3': LessonGuide(
    'Dải trầm là căn phòng chật: kick và bass phải thay phiên hoặc chia chỗ, không thể cùng chen.',
    [
      ('Low-end', 'Vùng trầm của bài.'),
      ('Tune', 'Chỉnh kick/808 cho đúng nốt.'),
      ('Sidechain', 'Tiếng này tự nhỏ đi khi tiếng kia đánh.'),
      ('Glide', 'Nốt 808 trượt sang nốt khác.'),
    ],
    ['Quyết định ai trầm hơn: kick hay bass.', 'Giữ sub ở mono.', 'Kiểm tra pha và nghe trên nhiều loa.'],
  ),
  'e7': LessonGuide(
    'Đồng hồ đo giống bảng điều khiển ô tô: không lái thay bạn, nhưng báo khi có gì đó sai.',
    [
      ('Spectrum analyzer', 'Biểu đồ các tần số.'),
      ('LUFS', 'Độ to theo cảm nhận của tai.'),
      ('True peak', 'Đỉnh thật khi phát ra loa.'),
      ('Correlation', 'Cho biết stereo có bị triệt tiêu khi gộp mono.'),
    ],
    ['Tai quyết định, đồng hồ xác nhận.', 'Integrated LUFS đo cả bài.', 'Correlation âm lâu là có vấn đề pha.'],
  ),
  'e1': LessonGuide(
    'Mastering là lượt đánh bóng cuối: không sửa được món nấu hỏng, chỉ làm món ngon trình bày đẹp hơn.',
    [
      ('Limiter', 'Chặn đỉnh để tăng được độ to.'),
      ('LUFS', 'Đơn vị độ to cảm nhận.'),
      ('True peak', 'Đỉnh thật khi phát ra loa.'),
      ('Dither', 'Nhiễu rất nhỏ thêm vào khi giảm bit depth.'),
    ],
    ['Mix chưa ổn thì quay lại mix.', 'To quá thì nền tảng phát nhạc cũng tự vặn nhỏ.', 'Chừa true peak khoảng −1 dBTP.'],
  ),
  'e6': LessonGuide(
    'Làm nhạc hay là một nửa. Nửa còn lại là làm xong, giữ quyền của mình và đưa bài đến người nghe.',
    [
      ('Split sheet', 'Giấy ghi tỉ lệ sở hữu bài.'),
      ('Master / Publishing', 'Quyền bản ghi / quyền sáng tác.'),
      ('Distributor', 'Dịch vụ đưa nhạc lên nền tảng.'),
      ('ISRC', 'Mã định danh bản ghi.'),
    ],
    ['Hoàn thành đều đặn quan trọng hơn hoàn hảo.', 'Thỏa thuận tỉ lệ sở hữu ngay khi làm chung.', 'Lưu stems và giấy phép sample.'],
  ),
  'e13': LessonGuide(
    'Phát hành giống khai trương quán: món ngon thôi chưa đủ, cần giấy phép, biển hiệu và người biết đến.',
    [
      ('Single', 'Một bài phát hành riêng.'),
      ('Distributor', 'Dịch vụ đưa nhạc lên nền tảng.'),
      ('Instrumental', 'Bản không lời.'),
      ('Pitch', 'Gửi đề xuất bài vào playlist.'),
    ],
    ['Quyền và giấy tờ xong trước khi tải lên.', 'Tải lên sớm 3–4 tuần.', 'Quảng bá cả trước và sau ngày ra.'],
  ),
};
