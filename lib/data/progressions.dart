import '../l10n/lang.dart';
import '../models/progression.dart';
import 'en/progressions.dart' as en;
import 'vi/progressions.dart' as vi;

export '../models/progression.dart';

List<ProgressionIdea> get majorProgressions => isEn ? en.majorProgressions : vi.majorProgressions;

List<ProgressionIdea> get minorProgressions => isEn ? en.minorProgressions : vi.minorProgressions;

/// Nhịp đánh hợp âm mẫu (16 bước).
List<(String, String)> get chordRhythms => isEn ? en.chordRhythms : vi.chordRhythms;
