import 'package:material_ui/material_ui.dart';

import '../../models/course.dart';
import 'lessons_projects.dart';
import 'lessons_basic_more.dart';

const basicLevel = Level(
  id: 'basic',
  title: 'Cơ bản',
  subtitle: 'Từ con số 0 đến bản beat đầu tiên',
  description: 'Đi từng bước: âm thanh và phần mềm, nhịp trống, nốt nhạc và hợp âm, rồi ghép thành một bài hát hoàn chỉnh.',
  icon: Icons.school_rounded,
  color: Color(0xFF26C6DA),
  lessons: [
    // ================================================================
    Lesson(
      id: 'b1',
      title: 'Nhập môn Music Production',
      summary: 'Producer làm gì, một bài hát ra đời qua những bước nào, cần sắm gì.',
      minutes: 15,
      objectives: ['Nói được producer làm gì', 'Kể được 5 chặng làm một bài nhạc', 'Biết cần mua gì và chưa cần mua gì'],
      theory: [
        H('Producer làm gì?'),
        P(
          'Làm một bài hát giống làm một bộ phim. Ca sĩ và nhạc công là diễn viên. Producer là đạo diễn: quyết định bài nghe ra sao, từ tiếng trống đầu tiên đến bản cuối cùng.',
        ),
        P('Ngày nay, với pop, hip-hop hay nhạc điện tử, một người có máy tính và tai nghe có thể tự làm gần hết các khâu.'),
        H('5 chặng làm một bài nhạc'),
        P('Hãy nhớ theo thứ tự này. Cả khóa học cũng đi theo đúng thứ tự đó.'),
        TableBlock([
          ['Chặng', 'Bạn làm gì', 'Giống như khi nấu ăn'],
          ['1. Ý tưởng', 'Tìm một nhịp, vài hợp âm hoặc một câu hát', 'Nghĩ xem nấu món gì'],
          ['2. Sáng tác', 'Viết trống, hợp âm, bass, giai điệu; chọn tiếng (sound design)', 'Chuẩn bị nguyên liệu'],
          ['3. Sắp xếp (arrangement)', 'Xếp thành mở đầu, đoạn chính, điệp khúc, kết', 'Lên thứ tự các món'],
          ['4. Mixing', 'Chỉnh cho các tiếng rõ và cân nhau', 'Nêm nếm cho vừa'],
          ['5. Mastering', 'Làm cả bài đủ to và nghe ổn trên mọi loa', 'Bày ra đĩa'],
        ]),
        Fig(
          FlowFig(['Ý tưởng', 'Sáng tác', 'Phối khí', 'Sound design', 'Thu âm', 'Mixing', 'Mastering']),
          'Bảy bước từ ý tưởng tới bản phát hành. Thực tế bạn sẽ quay lại bước trước nhiều lần — đó là chuyện bình thường.',
        ),
        Tip('Đừng làm 5 chặng cùng lúc. Khi còn đang viết nhạc thì chưa cần lo chỉnh âm thanh cho hoàn hảo.'),
        H('Cần sắm gì?'),
        TableBlock([
          ['Món', 'Để làm gì', 'Có cần ngay không?'],
          ['Máy tính (RAM từ 8 GB)', 'Chạy phần mềm làm nhạc', 'Cần'],
          ['DAW', 'Phần mềm làm nhạc (FL Studio, Ableton, Logic, Reaper…)', 'Cần'],
          ['Tai nghe tốt', 'Nghe rõ từng tiếng', 'Nên có'],
          ['Bàn phím MIDI', 'Bấm nốt nhanh hơn dùng chuột', 'Mua sau cũng được'],
          ['Loa kiểm âm, micro, sound card ngoài', 'Nghe trung thực, thu giọng và nhạc cụ', 'Khi thật sự cần'],
        ]),
        Warn(
          'Đừng mua đồ đắt trước khi biết dùng phần mềm. Laptop và một tai nghe tốt là đủ để làm bài đầu tiên. Ngay trong app này bạn đã có Beat Studio để tập.',
        ),
        H('Ai làm việc gì?'),
        Bullets([
          'Beatmaker: làm phần nhạc nền (beat).',
          'Songwriter / Topliner: viết lời và giai điệu hát.',
          'Kỹ sư thu âm: thu giọng và nhạc cụ.',
          'Kỹ sư mixing / mastering: chỉnh âm thanh ở hai chặng cuối.',
        ]),
        H('Giữ đôi tai'),
        Warn('Tai hỏng thì không chữa lại được. Nghe ở mức vừa đủ, nghỉ 10 phút sau mỗi giờ, và đeo nút tai khi ở chỗ có nhạc rất to.'),
        P('Một người có thể kiêm nhiều vai. Khi mới học, bạn đang kiêm tất cả, và như vậy hoàn toàn ổn.'),
      ],
      practice: [
        PracticeTask(
          title: 'Phân tích một bài hát bạn thích',
          goal: 'Rèn khả năng nghe “như producer” thay vì nghe như người nghe thông thường.',
          steps: [
            'Chọn một bài hát yêu thích, nghe bằng tai nghe.',
            'Lần nghe 1: chỉ tập trung vào trống — kick, snare, hi-hat nằm ở đâu?',
            'Lần nghe 2: chỉ nghe bass. Bass đi theo kick hay đi riêng?',
            'Lần nghe 3: liệt kê tất cả nhạc cụ bạn nghe được.',
            'Lần nghe 4: ghi lại thời điểm (phút:giây) các phần intro, verse, chorus bắt đầu.',
          ],
          checkpoint: 'Bạn có danh sách nhạc cụ và sơ đồ cấu trúc của bài.',
        ),
        PracticeTask(
          title: 'Thiết lập góc làm nhạc',
          goal: 'Chuẩn bị môi trường làm việc gọn gàng, sẵn sàng sáng tạo.',
          steps: [
            'Cài một DAW (có thể dùng bản dùng thử hoặc Reaper/Cakewalk miễn phí).',
            'Kết nối tai nghe, kiểm tra âm thanh phát ra từ DAW.',
            'Tạo thư mục “Projects” và “Samples” riêng, đặt tên rõ ràng.',
            'Tắt thông báo không cần thiết khi làm nhạc.',
          ],
          checkpoint: 'DAW mở được và phát ra âm thanh qua tai nghe.',
        ),
      ],
      quiz: [
        QuizQuestion(
          'Bước nào thường là bước CUỐI CÙNG trước khi phát hành?',
          ['Mixing', 'Mastering', 'Arrangement', 'Sound design'],
          1,
          'Mastering là khâu hoàn thiện cuối cùng sau khi mix xong.',
        ),
        QuizQuestion(
          'Thiết bị nào là bắt buộc để bắt đầu làm nhạc?',
          ['Loa kiểm âm đắt tiền', 'Micro condenser', 'Máy tính + DAW', 'Bàn mixer analog'],
          2,
          'Chỉ cần máy tính có DAW (và tai nghe) là đủ bắt đầu.',
        ),
        QuizQuestion(
          'Arrangement là gì?',
          ['Chỉnh âm lượng cuối cùng', 'Quyết định phần nào, nhạc cụ nào xuất hiện khi nào', 'Thu âm vocal', 'Xuất file MP3'],
          1,
          'Arrangement = sắp xếp cấu trúc & lớp nhạc cụ theo thời gian.',
        ),
        QuizQuestion(
          'Mixing nhằm mục đích chính là gì?',
          ['Viết lời bài hát', 'Cân bằng và làm rõ các thành phần để chúng hòa quyện', 'Tạo giai điệu', 'Đăng ký bản quyền'],
          1,
          'Mixing là cân bằng âm lượng, tần số, động và không gian.',
        ),
      ],
    ),
    // ================================================================
    Lesson(
      id: 'b2',
      title: 'Âm thanh: cao thấp, to nhỏ, âm sắc',
      summary: 'Ba điều tai nghe được ở mọi âm thanh: tần số, biên độ và hài âm.',
      minutes: 20,
      objectives: [
        'Biết tần số quyết định cao độ',
        'Hiểu dB, dBFS và vì sao không được vượt 0',
        'Giải thích vì sao piano và violin nghe khác nhau',
      ],
      theory: [
        H('Âm thanh là rung động'),
        P(
          'Gảy một sợi dây đàn, dây rung qua rung lại. Nó đẩy không khí thành từng đợt, như gợn sóng khi ném đá xuống nước. Sóng đó chạm vào tai, ta nghe thấy tiếng.',
        ),
        P(
          'Máy tính vẽ sóng này thành đường ngoằn ngoèo gọi là waveform: đi ngang là thời gian, lên xuống là độ mạnh. Mọi âm thanh có ba điều để nhận ra: cao hay thấp, to hay nhỏ, và “màu” gì.',
        ),
        H('1. Cao hay thấp: tần số'),
        P(
          'Tần số là số lần rung trong một giây, đơn vị Hertz (Hz). Rung càng nhanh, tiếng càng cao. Tai người nghe được khoảng 20 Hz đến 20.000 Hz (20 kHz).',
        ),
        Fig(
          SinesFig([('110 Hz', 2, 0.85, 0), ('220 Hz', 4, 0.85, 0), ('880 Hz', 16, 0.85, 0)]),
          'Cùng một khoảng thời gian: sóng càng dày (nhiều chu kỳ/giây) thì nốt càng cao. 220 Hz gấp đôi 110 Hz = cao hơn đúng một quãng tám.',
        ),
        Formula('Tần số gấp đôi = cao hơn 1 quãng tám', caption: '220 Hz → 440 Hz → 880 Hz: đều là nốt La'),
        P('Khi làm nhạc, người ta hay chia dải tần thành mấy vùng. Chưa cần thuộc, chỉ cần biết để tra:'),
        TableBlock([
          ['Vùng', 'Khoảng', 'Nghe như thế nào'],
          ['Sub bass', '20–60 Hz', 'Rung ở ngực hơn là nghe'],
          ['Bass', '60–250 Hz', 'Sức nặng của trống kick và bass'],
          ['Trung trầm', '250–500 Hz', 'Ấm; nhiều quá thì đục'],
          ['Trung', '500 Hz–2 kHz', 'Phần thân của giọng và nhạc cụ'],
          ['Trung cao', '2–6 kHz', 'Rõ; nhiều quá thì chói'],
          ['Cao', '6–20 kHz', 'Sáng, thoáng, tiếng “s” xì'],
        ]),
        H('2. To hay nhỏ: biên độ và dB'),
        P('Biên độ là độ mạnh của rung động. Gảy dây mạnh thì sóng cao hơn, tiếng to hơn. Cao độ không đổi.'),
        Fig(SinesFig([('To', 3, 0.95, 0), ('Nhỏ', 3, 0.3, 0)]), 'Cùng tần số (cùng cao độ), khác biên độ: sóng “cao” hơn thì nghe to hơn.'),
        P(
          'Độ to đo bằng decibel (dB). Chỉ cần nhớ hai mốc: thêm 6 dB thì sóng cao gấp đôi; thêm khoảng 10 dB thì tai mới thấy “to gấp đôi”.',
        ),
        P(
          'Trong phần mềm làm nhạc, đơn vị là dBFS. Hãy coi 0 dBFS là trần nhà: không gì được vượt qua. Vì vậy các mức bình thường đều là số âm, ví dụ −6 hay −18.',
        ),
        Fig(ClipFig(), 'Vượt 0 dBFS, đỉnh sóng bị cắt phẳng → tiếng rè, vỡ. Luôn chừa khoảng trống (headroom) trên đồng hồ.'),
        Warn('Vượt 0 dBFS thì đỉnh sóng bị cắt cụt, gọi là clipping, nghe rè và vỡ. Xuất file rồi thì không sửa được.'),
        P('Hai âm khác nhau cùng độ to, phát cùng lúc, chỉ to thêm khoảng 3 dB chứ không gấp đôi.'),
        H('3. Màu âm thanh: hài âm'),
        P(
          'Cùng một nốt La, piano và violin vẫn nghe khác nhau. Lý do: ngoài tần số chính, mỗi nhạc cụ còn phát thêm nhiều tần số phụ cao hơn (gấp 2, 3, 4… lần). Đó là hài âm. Công thức pha trộn hài âm tạo ra “màu” riêng, gọi là âm sắc.',
        ),
        Fig(WaveFig(), 'Cùng nốt A (220 Hz) nhưng bốn dạng sóng cho bốn âm sắc khác nhau — bấm từng ô để nghe.'),
        P('Bốn dạng sóng cơ bản này bạn sẽ gặp lại khi học synth: sine mềm và trơn, saw sáng và gắt, square rỗng, triangle nhẹ.'),
        Fig(
          HarmonicsFig([1, 0.5, 0.33, 0.25, 0.2, 0.17, 0.14, 0.12], title: 'Hài âm của sóng Saw'),
          'Sóng Saw chứa mọi bội số của tần số gốc (2f, 3f, 4f…) nhỏ dần → tiếng sáng, “gắt”. Sóng Sine chỉ có đúng cột đầu tiên.',
        ),
      ],
      practice: [
        PracticeTask(
          title: 'Nghe các tần số và quãng tám',
          goal: 'Cảm nhận mối liên hệ giữa Hz và cao độ.',
          toolId: 'piano',
          steps: [
            'Mở công cụ Piano & Tần số.',
            'Bấm A4 (440 Hz), rồi A5 (880 Hz), rồi A3 (220 Hz). Nhận xét: cùng tên nốt, khác độ cao.',
            'So sánh tần số giữa C4 và C5 — tỉ lệ đúng bằng 2.',
            'Đổi sóng sang Saw rồi Sine: cùng nốt nhưng âm sắc khác do hài âm.',
          ],
          checkpoint: 'Bạn giải thích được vì sao A5 = 2 × A4.',
        ),
        PracticeTask(
          title: 'Bản đồ tần số nhạc cụ',
          goal: 'Biết mỗi nhạc cụ chiếm dải tần nào.',
          toolId: 'freq_chart',
          steps: [
            'Mở Bản đồ tần số.',
            'Tìm nhạc cụ có dải tần thấp nhất và cao nhất.',
            'Ghi lại những nhạc cụ có khả năng “tranh chấp” vùng 100–300 Hz.',
          ],
        ),
        PracticeTask(
          title: 'Tính toán decibel',
          goal: 'Làm quen thang logarit.',
          toolId: 'loudness',
          steps: [
            'Mở Máy tính dB & Loudness.',
            'Nhập +6 dB và xem hệ số biên độ (≈ 2.0).',
            'Nhập -20 dB: biên độ còn bao nhiêu phần trăm?',
            'Thử cộng hai tín hiệu -6 dBFS không tương quan: kết quả ≈ -3 dBFS.',
          ],
        ),
      ],
      quiz: [
        QuizQuestion(
          'Nốt A4 = 440 Hz. Nốt A3 có tần số bao nhiêu?',
          ['880 Hz', '220 Hz', '330 Hz', '110 Hz'],
          1,
          'Xuống một quãng tám = chia đôi tần số.',
        ),
        QuizQuestion(
          'Mức 0 dBFS có nghĩa là gì?',
          ['Im lặng', 'Mức tối đa trước khi clipping', 'Mức trung bình chuẩn', 'Âm lượng radio'],
          1,
          'Trong âm thanh số, 0 dBFS là trần tuyệt đối.',
        ),
        QuizQuestion(
          'Vùng 250–500 Hz quá nhiều thường gây cảm giác gì?',
          ['Chói tai', 'Đục, bùn (muddy)', 'Thiếu bass', 'Thoáng'],
          1,
          'Low-mid tích tụ gây đục.',
        ),
        QuizQuestion(
          'Tăng 6 dB tương ứng với?',
          ['Gấp đôi biên độ', 'Gấp 10 lần biên độ', 'Giảm một nửa', 'Không đổi'],
          0,
          '20·log10(2) ≈ 6.02 dB.',
        ),
      ],
    ),
    Lesson(
      id: 'b13',
      title: 'Âm thanh trong máy tính',
      summary: 'Sample rate, bit depth, mono/stereo, lệch pha và độ trễ.',
      minutes: 15,
      objectives: [
        'Chọn đúng sample rate, bit depth cho project',
        'Phân biệt mono, stereo và pan',
        'Nhận ra lệch pha và biết chỉnh buffer khi bị trễ tiếng',
      ],
      theory: [
        H('Máy tính ghi âm thanh thế nào?'),
        P(
          'Máy tính không lưu được một đường cong liền mạch. Nó “chụp ảnh” sóng âm rất nhiều lần mỗi giây, giống máy quay phim ghép nhiều khung hình thành chuyển động.',
        ),
        Fig(
          SampleFig(),
          'Máy tính “chụp” sóng âm hàng chục nghìn lần mỗi giây (sample rate) và làm tròn mỗi lần chụp về một mức (bit depth). Càng nhiều lần chụp và càng nhiều mức → càng sát sóng gốc.',
        ),
        TableBlock([
          ['Thông số', 'Hiểu đơn giản', 'Nên chọn'],
          ['Sample rate', 'Số lần chụp mỗi giây', '48 kHz (48.000 lần)'],
          ['Bit depth', 'Mỗi lần chụp chi tiết đến đâu', '24-bit'],
          ['WAV', 'File giữ nguyên chất lượng', 'Dùng khi làm nhạc'],
          ['MP3', 'File nén cho nhẹ, mất một ít chi tiết', 'Dùng khi gửi nghe thử'],
        ]),
        Tip('Mới bắt đầu cứ đặt project 48 kHz / 24-bit rồi quên nó đi.'),
        H('Mono và stereo'),
        P(
          'Mono là một đường tiếng: hai tai nghe giống hệt nhau. Stereo là hai đường, trái và phải, nên ta cảm thấy tiếng nằm ở đâu đó trước mặt. Đẩy một tiếng sang trái hay phải gọi là pan.',
        ),
        Fig(
          PanFig([('Vocal', 0, 0.1), ('Kick', 0.0, 0.35), ('Guitar', -0.75, 0.4), ('Keys', 0.7, 0.45), ('Pad', 0.0, 0.9)]),
          'Pan đặt nhạc cụ sang trái/phải; âm lượng và reverb tạo cảm giác gần/xa. Kick, bass, vocal thường ở giữa.',
        ),
        H('Lệch pha: hai tiếng triệt tiêu nhau'),
        P(
          'Hai người đẩy một cái xích đu: đẩy cùng lúc thì xích đu bay cao; người này đẩy, người kia kéo thì xích đu đứng yên. Sóng âm cũng vậy. Hai sóng giống nhau mà ngược chiều sẽ xóa lẫn nhau.',
        ),
        Fig(
          SinesFig([('Sóng A', 2, 0.8, 0), ('Sóng B (ngược pha)', 2, 0.8, 0.5)], sum: true),
          'Hai sóng giống hệt nhưng lệch nửa chu kỳ: chỗ này dương thì chỗ kia âm → cộng lại bằng 0, âm thanh biến mất. Đó là lý do tiếng bị “mỏng” khi lệch pha.',
        ),
        P(
          'Bạn sẽ gặp chuyện này khi chồng hai tiếng kick, hoặc thu một nhạc cụ bằng hai micro. Nếu gộp lại mà tiếng mỏng đi, hãy nghi ngờ lệch pha.',
        ),
        H('Độ trễ và buffer'),
        P(
          'Máy tính xử lý âm thanh theo từng mẻ, kích thước mẻ gọi là buffer. Mẻ nhỏ thì bấm phím nghe ngay nhưng máy vất vả. Mẻ lớn thì máy nhẹ nhưng tiếng ra chậm.',
        ),
        Fig(
          FlowFig(
            ['Bấm phím', 'Buffer vào', 'DAW xử lý', 'Buffer ra', 'Tai nghe'],
            notes: ['', 'chờ đủ mẫu', 'plugin, synth', 'chờ đủ mẫu', ''],
          ),
          'Mỗi buffer là một “thùng chờ”. Thùng nhỏ → trễ ít nhưng CPU vất vả; thùng lớn → nhẹ máy nhưng bấm phím nghe tiếng chậm.',
        ),
        Tip('Đang thu âm hoặc bấm đàn: buffer 64–128. Đang chỉnh bài với nhiều hiệu ứng: 512–1024.'),
      ],
      practice: [
        PracticeTask(
          title: 'Cài đặt project chuẩn',
          goal: 'Thiết lập DAW đúng ngay từ đầu.',
          steps: [
            'Vào Audio Settings của DAW, chọn sample rate 48 kHz.',
            'Đặt buffer size 256 khi làm beat; giảm xuống 64–128 khi thu âm.',
            'Kiểm tra bit depth khi thu âm: 24-bit.',
          ],
        ),
        PracticeTask(
          title: 'Tự tạo lệch pha',
          goal: 'Nghe tận tai hai tiếng xóa nhau.',
          steps: [
            'Trong DAW, nhân đôi một track (kick hoặc giọng).',
            'Bấm nút đảo pha (Ø) trên bản sao: tiếng gần như biến mất.',
            'Đảo lại, rồi dịch bản sao trễ vài mili giây: tiếng mỏng và lạ đi.',
          ],
        ),
      ],
      quiz: [
        QuizQuestion(
          'Sample rate 48 kHz tái tạo được tần số tối đa là?',
          ['48 kHz', '96 kHz', '24 kHz', '20 Hz'],
          2,
          'Định lý Nyquist: tần số tối đa = sample rate / 2.',
        ),
        QuizQuestion(
          'Khi nào nên dùng buffer size nhỏ?',
          ['Khi mix nhiều plugin', 'Khi thu âm hoặc chơi MIDI trực tiếp', 'Khi xuất file', 'Không bao giờ'],
          1,
          'Buffer nhỏ = độ trễ thấp, cần thiết khi biểu diễn/thu âm.',
        ),
        QuizQuestion(
          'Mono khác stereo ở điểm nào?',
          ['Mono to hơn', 'Mono chỉ có một đường tiếng, hai tai nghe giống nhau', 'Mono là file nén', 'Mono chỉ có tiếng trầm'],
          1,
          'Stereo mới có trái và phải khác nhau.',
        ),
        QuizQuestion(
          'Hai sóng giống hệt nhau nhưng ngược pha, cộng lại thì sao?',
          ['To gấp đôi', 'Triệt tiêu nhau', 'Cao hơn một quãng tám', 'Không đổi'],
          1,
          'Chỗ này dương thì chỗ kia âm, cộng lại bằng 0.',
        ),
      ],
    ),
    // ================================================================
    Lesson(
      id: 'b3',
      title: 'Làm quen DAW',
      summary: 'Phần mềm làm nhạc: các khu vực chính, MIDI và audio, quantize, lưu và xuất bài.',
      minutes: 25,
      objectives: ['Biết 5 khu vực chính của một DAW', 'Phân biệt MIDI và audio', 'Lưu và xuất bài đúng cách'],
      theory: [
        H('DAW là gì?'),
        P(
          'DAW là phần mềm làm nhạc, viết tắt của Digital Audio Workstation. Hãy coi nó là cả một phòng thu nằm trong máy tính: chơi nhạc cụ, thu giọng, sắp xếp, chỉnh âm và xuất bài.',
        ),
        TableBlock([
          ['DAW', 'Mạnh ở', 'Hợp với'],
          ['FL Studio', 'Làm beat nhanh, vẽ nốt dễ', 'Hip-hop, trap, EDM'],
          ['Ableton Live', 'Thử ý tưởng nhanh, diễn live', 'Nhạc điện tử'],
          ['Logic Pro (chỉ máy Mac)', 'Sẵn nhiều nhạc cụ và loop', 'Pop, hát và đàn'],
          ['Reaper', 'Nhẹ, rẻ', 'Thu âm, ngân sách thấp'],
        ]),
        Tip('Không có DAW tốt nhất. Chọn một cái và dùng ít nhất 6 tháng. Kiến thức trong app dùng được cho mọi DAW.'),
        H('5 khu vực bạn sẽ thấy'),
        Bullets([
          'Browser: tủ đồ, nơi chọn tiếng và nhạc cụ.',
          'Playlist / Arrangement: cuộn phim của bài hát, chạy từ trái sang phải.',
          'Piano roll: bảng ô vuông để vẽ nốt. Càng lên cao nốt càng cao, càng sang phải càng muộn.',
          'Mixer: mỗi nhạc cụ một thanh chỉnh âm lượng.',
          'Transport: nút phát, dừng, thu và tốc độ bài (BPM).',
        ], numbered: true),
        H('MIDI và audio'),
        P(
          'Đây là chỗ người mới hay nhầm nhất. MIDI giống bản nhạc trên giấy: chỉ ghi “chơi nốt nào, lúc nào, mạnh bao nhiêu”, tự nó không kêu. Audio giống băng ghi âm: là tiếng thật đã thu.',
        ),
        TableBlock([
          ['', 'MIDI', 'Audio'],
          ['Chứa gì', 'Lệnh chơi nốt', 'Tiếng đã thu'],
          ['Muốn nghe được', 'Phải có nhạc cụ ảo chơi nó', 'Nghe ngay'],
          ['Sửa sai một nốt', 'Kéo nốt đi là xong', 'Khó hơn nhiều'],
          ['Đổi sang nhạc cụ khác', 'Được', 'Không'],
        ]),
        Fig(
          RollFig([(0, 2, 60), (2, 2, 64), (4, 2, 67), (6, 2, 72), (8, 4, 71), (12, 4, 67)], bpm: 96),
          'MIDI chỉ là “bản nhạc”: nốt nào, lúc nào, dài bao lâu, mạnh hay nhẹ. Cùng dữ liệu này có thể phát bằng piano, synth hay violin.',
        ),
        P('Mỗi nốt MIDI có cao độ (số 60 là nốt Đô giữa, C4), độ mạnh (velocity, từ 0 đến 127), lúc bắt đầu và độ dài.'),
        H('Nhạc cụ và hiệu ứng'),
        P(
          'Phần mềm cắm thêm vào DAW gọi là plugin. Có hai loại. Nhạc cụ ảo (instrument) tạo ra tiếng. Hiệu ứng (effect) sửa tiếng đã có, ví dụ chỉnh trầm bổng (EQ), làm đều to nhỏ (compressor) hay thêm tiếng vang (reverb). Cấp Nâng cao sẽ dạy kỹ từng loại.',
        ),
        Fig(
          FlowFig(
            ['Nốt MIDI', 'Instrument', 'EQ', 'Compressor', 'Reverb', 'Master'],
            notes: ['', 'tạo âm thanh', 'effect', 'effect', 'effect', ''],
          ),
          'Một kênh nhạc cụ: Instrument biến MIDI thành âm thanh, các Effect phía sau lần lượt chỉnh sửa âm thanh đó.',
        ),
        H('Quantize: nắn nốt vào đúng nhịp'),
        P('Bấm đàn bằng tay thì nốt hay sớm hoặc muộn một chút. Quantize kéo các nốt về đúng vạch lưới, như thước kẻ nắn lại nét vẽ.'),
        H('Lưu và xuất bài'),
        Bullets([
          'Bấm Ctrl/Cmd + S thường xuyên và bật tự động lưu.',
          'Đặt tên theo phiên bản: TenBai_v01, TenBai_v02.',
          'Đặt tên và tô màu cho từng track, đừng để “Track 1, Track 2”.',
          'Xuất WAV 24-bit để phát hành; MP3 320 kbps để gửi nghe thử.',
          'Stems là xuất riêng từng nhóm (trống, bass, giọng) để người khác mix tiếp.',
        ]),
      ],
      practice: [
        PracticeTask(
          title: 'Vẽ nốt đầu tiên trong piano roll',
          goal: 'Làm quen cao độ và độ dài nốt.',
          steps: [
            'Tạo một track nhạc cụ (piano hoặc synth bất kỳ).',
            'Mở piano roll, đặt grid = 1/4.',
            'Vẽ 4 nốt C4 – E4 – G4 – C5, mỗi nốt dài 1 phách.',
            'Bật loop 1 ô nhịp, nghe thử. Đổi velocity của nốt thứ 2 thành 60 và so sánh.',
          ],
          checkpoint: 'Bạn nghe được một hợp âm rải C trưởng.',
        ),
        PracticeTask(
          title: 'Hiểu MIDI: một nốt, nhiều âm thanh',
          goal: 'Thấy rõ MIDI chỉ là “lệnh”.',
          steps: [
            'Copy đoạn MIDI vừa vẽ sang 3 nhạc cụ khác nhau: piano, synth bass, pad.',
            'Nghe cùng một giai điệu với 3 âm sắc khác nhau.',
            'Chuyển (transpose) đoạn MIDI lên 12 bán cung — lên đúng một quãng tám.',
          ],
        ),
        PracticeTask(
          title: 'Xuất bài thử',
          goal: 'Biết cách xuất WAV và MP3.',
          steps: ['Chọn vùng 4 ô nhịp.', 'Export dạng WAV 24-bit, 48 kHz.', 'Export dạng MP3 320 kbps.', 'So sánh dung lượng hai file.'],
        ),
      ],
      quiz: [
        QuizQuestion(
          'Dữ liệu MIDI chứa gì?',
          ['Âm thanh đã ghi', 'Lệnh nốt: cao độ, thời điểm, velocity', 'Hiệu ứng reverb', 'File MP3'],
          1,
          'MIDI là dữ liệu điều khiển, không phải âm thanh.',
        ),
        QuizQuestion(
          'Velocity trong MIDI biểu thị điều gì?',
          ['Tốc độ bài', 'Độ mạnh của nốt', 'Độ dài nốt', 'Cao độ'],
          1,
          'Velocity 0–127 = lực đánh.',
        ),
        QuizQuestion(
          'Quantize làm gì?',
          ['Tăng âm lượng', 'Đưa nốt về đúng lưới nhịp', 'Đổi cao độ', 'Thêm reverb'],
          1,
          'Quantize căn nốt theo grid.',
        ),
        QuizQuestion(
          'Định dạng nào phù hợp để gửi cho kỹ sư mastering?',
          ['MP3 128 kbps', 'WAV 24-bit', 'MIDI', 'File project của DAW'],
          1,
          'Dùng file không nén, độ phân giải cao.',
        ),
        QuizQuestion('Nốt MIDI số 60 là nốt nào?', ['A4', 'C4 (Middle C)', 'C3', 'G4'], 1, 'Theo quy ước phổ biến, MIDI 60 = C4.'),
      ],
    ),
    // ================================================================
    Lesson(
      id: 'b4',
      title: 'Nhịp điệu & lập trình trống',
      summary: 'Đếm phách, lưới 16 ô, ba tiếng trống chính và các nhịp phổ biến.',
      minutes: 25,
      objectives: ['Đếm được phách trong nhịp 4/4', 'Đặt kick, snare, hi-hat lên lưới 16 ô', 'Làm được nhịp House, Boom-bap và Trap'],
      theory: [
        H('Phách, nhịp và BPM'),
        P(
          'Bật một bài nhạc và gõ chân theo. Mỗi lần gõ là một phách. BPM là số phách trong một phút: 60 BPM là mỗi giây một phách, 120 BPM là nhanh gấp đôi.',
        ),
        P('Cứ 4 phách gộp thành một ô nhịp. Đếm “1, 2, 3, 4” rồi quay lại 1. Gần như mọi nhạc pop, hip-hop, EDM đếm như vậy (nhịp 4/4).'),
        H('Lưới 16 ô'),
        P(
          'Chia mỗi phách làm 4 phần bằng nhau, một ô nhịp thành 16 ô. Bật ô nào thì tiếng trống kêu ở đó. Phách 1, 2, 3, 4 nằm ở ô 1, 5, 9, 13.',
        ),
        Fig(
          GridFig([GridRow('Phách', 'x...x...x...x...'), GridRow('Nốt 1/8', 'x.o.x.o.x.o.x.o.'), GridRow('Nốt 1/16', 'xooooooooooooooo')]),
          'Một ô nhịp 4/4 = 4 phách. Mỗi phách chia 4 ô nhỏ (1/16) → lưới 16 bước quen thuộc của step sequencer.',
        ),
        H('Ba tiếng trống chính'),
        TableBlock([
          ['Tiếng', 'Nghe như', 'Vai trò', 'Hay đặt ở'],
          ['Kick', '“Bùm” trầm', 'Nhịp chân, nền móng', 'Phách 1 và các chỗ cần đẩy'],
          ['Snare / Clap', '“Chát”', 'Tiếng vỗ tay theo', 'Phách 2 và 4 (ô 5, 13)'],
          ['Hi-hat', '“Tích tích”', 'Giữ nhịp đều, tạo độ nhanh', 'Đều khắp các ô'],
        ]),
        Tip('Viết theo thứ tự: kick trước, rồi snare, cuối cùng mới hi-hat. Nghe lại sau mỗi bước.'),
        H('Ba nhịp nên thuộc'),
        P('House: kick đạp đều cả 4 phách.'),
        Fig(
          GridFig([
            GridRow('Kick', 'x...x...x...x...', sound: DrumSound.kick),
            GridRow('Clap', '....x.......x...', sound: DrumSound.clap),
            GridRow('Hi-hat', '..x...x...x...x.', sound: DrumSound.closedHat),
            GridRow('Open hat', '..............o.', sound: DrumSound.openHat),
          ], bpm: 124),
          'House / four-on-the-floor: kick mọi phách, clap phách 2 và 4, hi-hat ở nhịp lẻ (offbeat).',
        ),
        P('Boom-bap (hip-hop kiểu cũ): kick rơi lệch, snare giữ chắc phách 2 và 4.'),
        Fig(
          GridFig(
            [
              GridRow('Kick', 'x.........x.x...', sound: DrumSound.kick),
              GridRow('Snare', '....x.......x...', sound: DrumSound.snare),
              GridRow('Hi-hat', 'x.x.x.x.x.x.x.xo', sound: DrumSound.closedHat),
            ],
            bpm: 90,
            swing: 0.3,
          ),
          'Boom-bap: kick “lệch” tự do, snare chắc ở 2 và 4, hi-hat 1/8 có swing → cảm giác “nhún”.',
        ),
        P('Trap: snare chỉ còn ở phách 3 nên người nghe thấy chậm bằng một nửa (half-time), dù hi-hat chạy rất nhanh.'),
        Fig(
          GridFig([
            GridRow('Kick', 'x......x..x.....', sound: DrumSound.kick),
            GridRow('Snare', '........x.......', sound: DrumSound.snare),
            GridRow('Hi-hat', 'xoxoxoxoxxxxxoxo', sound: DrumSound.closedHat),
          ], bpm: 140),
          'Trap half-time: snare chỉ ở phách 3 nên nghe chậm một nửa, hi-hat dày với các cú “roll”.',
        ),
        H('Tốc độ thường gặp'),
        TableBlock([
          ['Thể loại', 'BPM'],
          ['Lo-fi', '70–90'],
          ['Boom-bap', '80–95'],
          ['Pop / Ballad', '70–120'],
          ['House', '118–128'],
          ['Techno', '125–140'],
          ['Trap', '130–160 (nghe như 65–80)'],
          ['Drum & Bass', '170–176'],
        ]),
        H('Cho trống có “hồn”'),
        P('Nếu mọi tiếng đánh mạnh như nhau và đều tăm tắp, trống nghe như máy. Có ba cách chữa, bài Groove ngay sau đây dạy kỹ hơn:'),
        Bullets([
          'Velocity: độ mạnh của từng nốt. Cho vài tiếng hi-hat nhẹ đi.',
          'Ghost note: tiếng snare thật nhỏ chen giữa các phách.',
          'Swing: đẩy các nốt xen giữa (ô 2, 4, 6…) trễ một chút để nhịp đung đưa. Trong app này 0% là thẳng.',
        ]),
        Fig(
          GridFig(
            [
              GridRow('Kick', 'x.....x...x.....', sound: DrumSound.kick),
              GridRow('Snare', '....x..o.o..x..o', sound: DrumSound.snare),
              GridRow('Hi-hat', 'xoxoxoxoxoxoxoxo', sound: DrumSound.closedHat),
            ],
            bpm: 92,
            swing: 0.2,
          ),
          'Ô đậm = đánh mạnh, ô nhạt = ghost note (rất nhẹ). Xen kẽ mạnh–nhẹ là bí quyết làm trống “sống”.',
        ),
      ],
      practice: [
        PracticeTask(
          title: 'Four-on-the-floor đầu tiên',
          goal: 'Lập trình pattern House chuẩn.',
          toolId: 'sequencer',
          steps: [
            'Mở Beat Studio, đặt BPM = 124.',
            'Kick: bật bước 1, 5, 9, 13.',
            'Clap: bật bước 5 và 13.',
            'Open hat: bật bước 3, 7, 11, 15.',
            'Hi-hat: bật tất cả các bước chẵn. Bấm Play và cảm nhận.',
          ],
          checkpoint: 'Bạn có một vòng House nghe “nảy” và muốn nhún theo.',
        ),
        PracticeTask(
          title: 'Boom-bap với swing',
          goal: 'Cảm nhận tác dụng của swing.',
          toolId: 'sequencer',
          steps: [
            'Đặt BPM = 90, tải preset “Boom bap” hoặc tự vẽ: kick 1, 8, 11; snare 5, 13; hat 1/8.',
            'Nghe với swing 0%.',
            'Tăng swing lên 30–50% trong app (≈ 58–62% ở DAW). So sánh cảm giác.',
          ],
        ),
        PracticeTask(
          title: 'Trap half-time',
          goal: 'Hiểu cảm giác half-time.',
          toolId: 'sequencer',
          steps: [
            'Đặt BPM = 140. Snare chỉ ở bước 9.',
            'Hi-hat bật 16/16 bước.',
            'Kick bước 1, 4, 11 (thử thay đổi).',
            'Nhận xét: dù BPM 140 nhưng cảm giác như 70.',
          ],
        ),
        PracticeTask(
          title: 'Thêm velocity & ghost note trong DAW',
          goal: 'Làm trống tự nhiên.',
          steps: [
            'Trong DAW, lập trình hi-hat 1/16 cho 1 ô nhịp.',
            'Đặt velocity theo mẫu: 110 – 60 – 85 – 60 lặp lại.',
            'Thêm 2 ghost snare (velocity 30) ở bước 8 và 15.',
            'So sánh với bản velocity đều 100.',
          ],
        ),
      ],
      quiz: [
        QuizQuestion(
          'Trong nhịp 4/4 với lưới 1/16, phách 2 rơi vào bước nào?',
          ['Bước 2', 'Bước 4', 'Bước 5', 'Bước 9'],
          2,
          'Phách 1 = bước 1, phách 2 = bước 5, phách 3 = 9, phách 4 = 13.',
        ),
        QuizQuestion(
          'Pattern “four-on-the-floor” có đặc điểm gì?',
          ['Snare ở mọi phách', 'Kick ở cả 4 phách', 'Không có hi-hat', 'Chỉ có kick ở phách 1'],
          1,
          'Kick đều đặn ở mỗi phách.',
        ),
        QuizQuestion(
          'Snare chỉ ở phách 3 mỗi ô nhịp tạo cảm giác gì?',
          ['Double-time', 'Half-time', 'Shuffle', 'Rubato'],
          1,
          'Backbeat bị giãn gấp đôi → half-time, rất phổ biến trong trap.',
        ),
        QuizQuestion(
          'Swing ảnh hưởng tới nốt nào?',
          ['Các nốt chính trên phách', 'Các nốt lẻ ở giữa (off-beat 1/16 hoặc 1/8)', 'Chỉ kick', 'Không nốt nào'],
          1,
          'Swing làm trễ các nốt chen giữa để tạo groove.',
        ),
        QuizQuestion(
          'Ghost note là gì?',
          ['Nốt bị xóa', 'Nốt rất nhỏ tạo chuyển động', 'Nốt bị lệch tông', 'Hiệu ứng reverb'],
          1,
          'Ghost note có velocity thấp.',
        ),
        QuizQuestion('BPM điển hình của House là?', ['70–80', '118–128', '170–176', '90–95'], 1, 'House thường quanh 120–128 BPM.'),
      ],
    ),
    // ================================================================
    Lesson(
      id: 'b5',
      title: 'Nốt nhạc, quãng & âm giai',
      summary: '12 nốt, khoảng cách giữa hai nốt, và chọn “bộ nốt” cho một bài.',
      minutes: 20,
      objectives: ['Gọi tên được 12 nốt trên bàn phím', 'Đếm được quãng bằng nửa cung', 'Lập được âm giai trưởng và thứ'],
      theory: [
        H('12 nốt'),
        P(
          'Nhìn bàn phím piano: các phím lặp lại theo từng nhóm. Mỗi nhóm có 12 nốt, gồm 7 phím trắng và 5 phím đen. Hết nhóm lại quay về nốt đầu nhưng cao hơn.',
        ),
        Formula('C = Đô · D = Rê · E = Mi · F = Fa\nG = Sol · A = La · B = Si', caption: 'Ký hiệu quốc tế và tên tiếng Việt'),
        P('Phím đen mang tên phím trắng bên trái thêm dấu thăng: C# là phím đen ngay bên phải C.'),
        Fig(
          KeysFig(
            [60, 61, 62, 63, 64, 65, 66, 67, 68, 69, 70, 71],
            labels: ['C', 'C#', 'D', 'D#', 'E', 'F', 'F#', 'G', 'G#', 'A', 'A#', 'B'],
          ),
          '12 nốt lặp lại theo từng quãng tám. Hai phím cạnh nhau (kể cả phím đen) cách nhau nửa cung. Bấm phím để nghe.',
        ),
        H('Nửa cung: cái thước đo'),
        P(
          'Từ một phím sang phím ngay cạnh (kể cả phím đen) là 1 nửa cung (còn gọi là bán cung). Hai nửa cung là 1 cung. Giữa E–F và B–C không có phím đen, nên chúng chỉ cách nhau nửa cung.',
        ),
        H('Quãng: khoảng cách giữa hai nốt'),
        P('Đếm xem từ nốt này đến nốt kia mấy nửa cung. Mỗi khoảng cách cho một cảm giác riêng. Ba quãng sau đáng nhớ nhất:'),
        TableBlock([
          ['Số nửa cung', 'Tên quãng', 'Cảm giác'],
          ['3', 'Quãng 3 thứ', 'Buồn'],
          ['4', 'Quãng 3 trưởng', 'Vui, sáng'],
          ['7', 'Quãng 5 đúng', 'Chắc, ổn định'],
          ['12', 'Quãng tám', 'Cùng tên nốt, cao hơn'],
        ]),
        Fig(KeysFig([60, 64], chord: true, labels: ['C', 'E — quãng 3 trưởng (4 nửa cung)']), 'Quãng 3 trưởng nghe sáng, vui.'),
        Fig(
          KeysFig([60, 67], chord: true, labels: ['C', 'G — quãng 5 đúng (7 nửa cung)']),
          'Quãng 5 đúng nghe “rỗng”, vững — chính là power chord của guitar rock.',
        ),
        H('Âm giai: bộ nốt của một bài'),
        P(
          'Một bài hát thường không dùng cả 12 nốt mà chỉ chọn 7. Bộ 7 nốt đó gọi là âm giai, giống hộp màu dành riêng cho một bức tranh. Chơi trong bộ này thì khó bị “phô”.',
        ),
        Formula('Trưởng: 2 – 2 – 1 – 2 – 2 – 2 – 1', caption: 'Số nửa cung giữa các nốt. Bắt đầu từ C: C D E F G A B'),
        Fig(
          KeysFig([60, 62, 64, 65, 67, 69, 71, 72], labels: ['C', 'D', 'E', 'F', 'G', 'A', 'B', 'C']),
          'Âm giai C trưởng: toàn phím trắng. Khoảng cách: cung – cung – nửa – cung – cung – cung – nửa.',
        ),
        Formula('Thứ: 2 – 1 – 2 – 2 – 1 – 2 – 2', caption: 'Bắt đầu từ A: A B C D E F G'),
        Fig(
          KeysFig([57, 59, 60, 62, 64, 65, 67, 69], start: 57, octaves: 1, labels: ['A', 'B', 'C', 'D', 'E', 'F', 'G', 'A']),
          'Âm giai A thứ: cùng các phím trắng nhưng bắt đầu từ A → nghe buồn hơn.',
        ),
        P('C trưởng và A thứ dùng chung các phím trắng, chỉ khác nốt làm “nhà”. Âm giai trưởng nghe tươi, âm giai thứ nghe buồn.'),
        Tip(
          'Chưa vững? Cứ viết nhạc bằng toàn phím trắng (C trưởng hoặc A thứ). Muốn đổi giọng thì dùng transpose để dịch cả bài lên xuống.',
        ),
      ],
      practice: [
        PracticeTask(
          title: 'Luyện quãng trên piano',
          goal: 'Nhận diện quãng 3 trưởng/thứ.',
          toolId: 'piano',
          steps: [
            'Bấm C rồi E (4 bán cung) — quãng 3 trưởng, nghe sáng.',
            'Bấm C rồi D# (3 bán cung) — quãng 3 thứ, nghe buồn.',
            'Lặp lại với nốt gốc khác (D, F, G).',
          ],
        ),
        PracticeTask(
          title: 'Trưởng và thứ',
          goal: 'Nghe ra hai màu của cùng một bộ phím trắng.',
          toolId: 'piano',
          steps: [
            'Chơi lần lượt C D E F G A B C.',
            'Chơi lần lượt A B C D E F G A.',
            'Tự bấm vài nốt trắng, lần đầu kết ở C, lần sau kết ở A. So sánh cảm giác.',
          ],
          checkpoint: 'Bạn nghe được kết ở C thì tươi, kết ở A thì trầm buồn.',
        ),
      ],
      quiz: [
        QuizQuestion(
          'Âm giai trưởng đi theo số nửa cung nào?',
          ['2-1-2-2-1-2-2', '2-2-1-2-2-2-1', '1-2-2-2-1-2-2', '2-2-2-1-2-2-1'],
          1,
          'Trưởng: 2 – 2 – 1 – 2 – 2 – 2 – 1.',
        ),
        QuizQuestion(
          'Cặp phím trắng nào chỉ cách nhau nửa cung?',
          ['C và D', 'E và F', 'F và G', 'A và B'],
          1,
          'Giữa E–F (và B–C) không có phím đen.',
        ),
        QuizQuestion(
          'Giọng song song (relative minor) của C trưởng là?',
          ['C thứ', 'A thứ', 'E thứ', 'G thứ'],
          1,
          'C trưởng và A thứ chung các nốt.',
        ),
        QuizQuestion('Quãng 5 đúng cách bao nhiêu nửa cung?', ['5', '6', '7', '8'], 2, 'Quãng 5 đúng = 7 nửa cung.'),
      ],
    ),
    Lesson(
      id: 'b14',
      title: 'Hợp âm & vòng hợp âm',
      summary: 'Dựng hợp âm 3 nốt, đánh số La Mã và dùng các vòng quen thuộc.',
      minutes: 20,
      objectives: ['Tự dựng được hợp âm trưởng và thứ', 'Đọc được số La Mã I, IV, V, vi', 'Ghép được một vòng 4 hợp âm'],
      theory: [
        H('Hợp âm là gì?'),
        P(
          'Bấm nhiều nốt cùng lúc là một hợp âm. Loại đơn giản nhất có 3 nốt. Nếu giai điệu là nhân vật chính thì hợp âm là phông nền tạo cảm xúc.',
        ),
        H('Cách dựng: bấm một, bỏ một'),
        P(
          'Chọn một nốt trong âm giai làm gốc. Bỏ nốt kế, lấy nốt sau nó. Bỏ tiếp một nốt, lấy nốt sau. Ví dụ từ C: C, (bỏ D), E, (bỏ F), G. Được hợp âm C trưởng: C – E – G.',
        ),
        Fig(
          KeysFig([60, 64, 67], chord: true, labels: ['C', 'E', 'G']),
          'Hợp âm C trưởng = nốt gốc + quãng 3 trưởng + quãng 5. Công thức: 4 + 3 nửa cung.',
        ),
        P('Làm y hệt từ A được A – C – E, là La thứ (viết Am). Khác nhau ở nốt giữa: cách gốc 4 nửa cung là trưởng, 3 nửa cung là thứ.'),
        Fig(
          KeysFig([57, 60, 64], start: 57, chord: true, labels: ['A', 'C', 'E']),
          'Hợp âm A thứ = gốc + quãng 3 thứ + quãng 5. Công thức: 3 + 4 nửa cung — chỉ đổi một nốt mà màu sắc khác hẳn.',
        ),
        H('Mỗi giọng có 7 hợp âm'),
        P(
          'Dựng hợp âm trên cả 7 nốt của C trưởng, ta có 7 hợp âm. Người ta đánh số La Mã để áp dụng cho mọi giọng: chữ HOA là trưởng, chữ thường là thứ.',
        ),
        TableBlock([
          ['Số', 'Ở C trưởng', 'Loại'],
          ['I', 'C', 'trưởng'],
          ['ii', 'Dm', 'thứ'],
          ['iii', 'Em', 'thứ'],
          ['IV', 'F', 'trưởng'],
          ['V', 'G', 'trưởng'],
          ['vi', 'Am', 'thứ'],
          ['vii°', 'Bdim', 'giảm'],
        ]),
        P('vii° là hợp âm giảm (dim), nghe căng, ít dùng khi mới học.'),
        H('Vòng hợp âm'),
        P('Một chuỗi hợp âm lặp đi lặp lại gọi là vòng hợp âm. Bạn không cần tự nghĩ: vài vòng dưới đây đã nằm trong vô số bài hát.'),
        TableBlock([
          ['Vòng', 'Ở C trưởng / A thứ', 'Cảm giác'],
          ['I – V – vi – IV', 'C – G – Am – F', 'Pop tươi sáng'],
          ['vi – IV – I – V', 'Am – F – C – G', 'Bâng khuâng'],
          ['I – vi – IV – V', 'C – Am – F – G', 'Hoài cổ, ballad'],
          ['ii – V – I', 'Dm – G – C', 'Jazz, R&B'],
          ['IV – V – iii – vi', 'F – G – Em – Am', 'Pop châu Á'],
        ]),
        Fig(
          RollFig([
            (0, 4, 60),
            (0, 4, 64),
            (0, 4, 67),
            (4, 4, 59),
            (4, 4, 62),
            (4, 4, 67),
            (8, 4, 57),
            (8, 4, 60),
            (8, 4, 64),
            (12, 4, 57),
            (12, 4, 60),
            (12, 4, 65),
          ], bpm: 60),
          'Vòng I–V–vi–IV ở giọng C: C – G – Am – F. Các nốt di chuyển rất ít giữa các hợp âm nên nghe mượt.',
        ),
        H('Hợp âm 4 nốt (đọc thêm)'),
        P(
          'Chồng thêm một nốt theo đúng cách “bỏ một, lấy một” sẽ có hợp âm 7, nghe mềm và sang hơn: Cmaj7 (C E G B), Am7 (A C E G). Lo-fi và R&B dùng rất nhiều.',
        ),
        Tip('Chưa nghĩ ra gì? Mở công cụ Hợp âm & Âm giai, chọn một vòng có sẵn và bấm nghe.'),
      ],
      practice: [
        PracticeTask(
          title: 'Khám phá âm giai và hợp âm',
          goal: 'Thấy và nghe hợp âm trong giọng.',
          toolId: 'chords',
          steps: [
            'Mở Hợp âm & Âm giai, chọn C – Major.',
            'Bấm lần lượt các hợp âm I đến vii°, chú ý cảm giác trưởng/thứ.',
            'Chuyển sang A – Natural minor: so sánh các nốt với C trưởng.',
            'Phát vòng I – V – vi – IV.',
          ],
          checkpoint: 'Bạn nhận ra vòng I–V–vi–IV trong ít nhất một bài hát quen thuộc.',
        ),
        PracticeTask(
          title: 'Vòng hợp âm đầu tiên',
          goal: 'Tự ghép hợp âm với nhịp trống đã làm.',
          toolId: 'sequencer',
          steps: [
            'Mở Beat Studio, chọn một mẫu trống.',
            'Ở phần Hợp âm, chọn giọng A thứ.',
            'Đặt 4 hợp âm: i – VI – III – VII (Am – F – C – G).',
            'Đổi thứ tự hai hợp âm và nghe cảm giác thay đổi.',
          ],
          checkpoint: 'Bạn có một vòng trống và hợp âm nghe trọn vẹn.',
        ),
      ],
      quiz: [
        QuizQuestion('Hợp âm C trưởng gồm những nốt nào?', ['C E G', 'C D# G', 'C F A', 'C E G#'], 0, 'Major triad: 0-4-7.'),
        QuizQuestion('Ở giọng C trưởng, hợp âm vi là?', ['F', 'Am', 'G', 'Dm'], 1, 'Bậc 6 của C là A → Am.'),
        QuizQuestion(
          'Hợp âm La thứ (Am) gồm những nốt nào?',
          ['A C E', 'A C# E', 'A D E', 'A C F'],
          0,
          'Gốc A, lên 3 nửa cung là C, rồi đến E.',
        ),
        QuizQuestion(
          'Vòng I – V – vi – IV ở giọng C trưởng là?',
          ['C – F – G – Am', 'C – G – Am – F', 'Am – F – C – G', 'C – Am – F – G'],
          1,
          'I = C, V = G, vi = Am, IV = F.',
        ),
      ],
    ),
    // ================================================================
    Lesson(
      id: 'b6',
      title: 'Arrangement: từ vòng lặp thành bài hát',
      summary: 'Cấu trúc bài, đường năng lượng, kỹ thuật thêm/bớt lớp và chuyển đoạn.',
      minutes: 30,
      objectives: [
        'Thoát khỏi “vòng lặp 8 ô nhịp”',
        'Nắm cấu trúc bài Pop và EDM',
        'Điều khiển năng lượng bằng thêm/bớt lớp',
        'Dùng hiệu ứng chuyển đoạn (transition)',
      ],
      theory: [
        H('Vấn đề “loop-itis”'),
        P(
          'Rất nhiều producer mới bị kẹt với một vòng lặp 8 ô nhịp nghe rất hay nhưng không bao giờ thành bài. Arrangement chính là kỹ năng kéo dài vòng lặp đó thành một hành trình 2–4 phút mà người nghe không chán.',
        ),
        H('Các phần của bài hát'),
        TableBlock([
          ['Phần', 'Chức năng', 'Độ dài thường gặp'],
          ['Intro', 'Giới thiệu, dẫn dắt', '4–16 ô nhịp'],
          ['Verse', 'Kể chuyện, năng lượng vừa', '8–16'],
          ['Pre-chorus', 'Tăng căng thẳng', '4–8'],
          ['Chorus / Drop', 'Cao trào, hook', '8–16'],
          ['Bridge / Breakdown', 'Tương phản, nghỉ ngơi', '8'],
          ['Outro', 'Kết thúc', '4–16'],
        ]),
        Example('Cấu trúc Pop phổ biến', 'Intro – Verse 1 – Pre – Chorus – Verse 2 – Pre – Chorus – Bridge – Chorus x2 – Outro.'),
        Example(
          'Cấu trúc EDM/House',
          'Intro (16) – Build-up (8) – Drop 1 (16) – Breakdown (16) – Build-up (8) – Drop 2 (16) – Outro (16). DJ cần intro/outro có trống để mix.',
        ),
        Tip('Số ô nhịp gần như luôn là bội số của 4 (4, 8, 16). Người nghe cảm nhận được “chu kỳ 8 ô nhịp” một cách vô thức.'),
        H('Đường năng lượng (Energy curve)'),
        P(
          'Hãy vẽ một đồ thị: trục ngang là thời gian, trục dọc là năng lượng. Một bài hay có sóng lên xuống: verse thấp, chorus cao, bridge giảm, chorus cuối cao nhất.',
        ),
        Bullets([
          'Tăng năng lượng: thêm lớp nhạc cụ, hi-hat dày hơn, mở filter, nâng cao độ, thêm phần đệm phụ, tăng độ rộng stereo.',
          'Giảm năng lượng: bỏ trống/kick, lọc bớt cao (low-pass), chỉ giữ pad + vocal.',
          'Tương phản là chìa khóa: drop chỉ ấn tượng khi phần trước đó yên hơn.',
        ]),
        Fig(
          EnergyFig([
            ('Intro', 8, 1),
            ('Verse', 16, 2),
            ('Pre-chorus', 8, 3),
            ('Chorus', 16, 5),
            ('Verse', 16, 2),
            ('Chorus', 16, 5),
            ('Bridge', 8, 2),
            ('Chorus', 16, 5),
            ('Outro', 8, 1),
          ]),
          'Bố cục pop điển hình: năng lượng lên xuống như sóng, cao nhất ở Chorus cuối. Số dưới mỗi đoạn = số ô nhịp.',
        ),
        H('Kỹ thuật “Subtractive arrangement”'),
        Bullets([
          'Bước 1: Làm phần “đầy nhất” (thường là chorus/drop) dài 8–16 ô nhịp với mọi lớp.',
          'Bước 2: Copy khối đó kéo dài suốt 3 phút.',
          'Bước 3: Xóa bớt lớp ở từng phần để tạo intro, verse, breakdown.',
          'Ưu điểm: nhanh, mọi phần luôn ăn khớp với nhau.',
        ], numbered: true),
        H('Chuyển đoạn (Transitions)'),
        Bullets([
          'Riser / Uplifter: tiếng noise hoặc synth tăng dần cao độ trước drop.',
          'Downlifter / Sweep down: sau điểm cao trào.',
          'Crash cymbal / Impact: ở phách 1 của phần mới.',
          'Reverse cymbal / reverse reverb: “hút” vào phần mới.',
          'Snare roll: dày dần từ 1/4 → 1/8 → 1/16 → 1/32.',
          'Drop-out: tắt mọi thứ 1 phách (hoặc nửa ô nhịp) ngay trước drop — cực kỳ hiệu quả.',
          'Filter sweep: mở dần high-pass hoặc low-pass trên master/bus nhạc cụ.',
        ]),
        Warn('Không lạm dụng riser cho mọi chuyển đoạn. Đôi khi sự im lặng là transition mạnh nhất.'),
        Fig(
          AutoFig([(0, 0.15), (0.5, 0.15), (0.97, 0.95), (1, 1)], param: 'Filter cutoff (mở dần)', sections: ['Verse', 'Build-up', 'Drop']),
          'Build-up: filter mở dần + riser khiến người nghe chờ đợi Drop.',
        ),
        H('Thêm sự biến hóa'),
        Bullets([
          'Mỗi lần lặp lại một phần, thay đổi ít nhất một thứ (thêm counter-melody, đổi pattern hi-hat, đổi voicing hợp âm).',
          'Call & response: hai nhạc cụ “hỏi đáp” nhau.',
          'Automation: âm lượng, filter, reverb thay đổi theo thời gian.',
        ]),
      ],
      practice: [
        PracticeTask(
          title: 'Vẽ bản đồ bài hát tham khảo',
          goal: 'Học arrangement từ bài chuyên nghiệp.',
          steps: [
            'Kéo một bài hát cùng thể loại (reference track) vào DAW.',
            'Đặt BPM DAW trùng BPM bài hát, căn phách 1.',
            'Đặt marker tại mỗi phần (Intro, Verse, Chorus…).',
            'Đếm số ô nhịp của từng phần và ghi lại nhạc cụ nào vào/ra.',
          ],
          checkpoint: 'Có bản đồ ô nhịp đầy đủ của bài tham khảo.',
        ),
        PracticeTask(
          title: 'Biến vòng 8 ô nhịp thành bài 2 phút',
          goal: 'Áp dụng subtractive arrangement.',
          steps: [
            'Dùng vòng nhạc 8 ô nhịp từ bài Lý thuyết âm nhạc.',
            'Copy kéo dài đến khoảng 2 phút.',
            'Tạo cấu trúc: Intro 8 – Verse 16 – Chorus 16 – Breakdown 8 – Chorus 16 – Outro 8.',
            'Xóa lớp để tạo intro (chỉ pad), verse (bỏ lead), breakdown (bỏ trống).',
            'Thêm ít nhất 3 transition: riser, crash, drop-out.',
          ],
        ),
        PracticeTask(
          title: 'Tính độ dài các phần',
          goal: 'Hiểu thời lượng theo BPM.',
          toolId: 'tempo',
          steps: [
            'Mở Máy tính Tempo, nhập BPM của bài.',
            'Xem độ dài 1 ô nhịp (giây). Nhân với 16 → độ dài một chorus.',
            'Ở 120 BPM, 1 ô nhịp = 2 giây; bài 64 ô nhịp dài bao lâu?',
          ],
        ),
      ],
      quiz: [
        QuizQuestion('Phần nào thường có năng lượng cao nhất?', ['Intro', 'Verse', 'Chorus/Drop', 'Outro'], 2, 'Chorus/drop là cao trào.'),
        QuizQuestion(
          'Subtractive arrangement là?',
          ['Bắt đầu từ phần đầy nhất rồi xóa bớt lớp', 'Chỉ dùng EQ cắt', 'Viết từng phần từ đầu', 'Xóa toàn bộ trống'],
          0,
          'Làm phần đầy nhất, nhân bản, rồi bớt lớp.',
        ),
        QuizQuestion(
          'Kỹ thuật nào tạo căng thẳng ngay trước drop?',
          ['Thêm sub bass liên tục', 'Drop-out (im lặng ngắn) và riser', 'Giảm BPM', 'Tắt master'],
          1,
          'Riser + khoảng lặng ngắn tạo tương phản trước drop.',
        ),
        QuizQuestion(
          'Ở 120 BPM nhịp 4/4, 8 ô nhịp dài bao lâu?',
          ['8 giây', '16 giây', '4 giây', '32 giây'],
          1,
          '1 ô = 4 phách × 0.5s = 2s → 8 ô = 16s.',
        ),
        QuizQuestion(
          'Vì sao bài EDM cho DJ thường có intro/outro chỉ có trống?',
          ['Để tiết kiệm CPU', 'Để DJ dễ mix chuyển bài', 'Vì luật bản quyền', 'Không có lý do'],
          1,
          'DJ beatmatch trên phần trống.',
        ),
      ],
    ),
    ...basicMoreLessons,
    ...basicProjectLessons,
  ],
);
