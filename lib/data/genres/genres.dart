import '../../l10n/lang.dart';
import '../../models/genre.dart';
import '../en/genres/electronic.dart' as en_electronic;
import '../en/genres/hiphop.dart' as en_hiphop;
import '../en/genres/indie.dart' as en_indie;
import '../en/genres/pop.dart' as en_pop;
import '../en/genres/rnb.dart' as en_rnb;
import '../en/genres/world.dart' as en_world;
import '../vi/genres/electronic.dart' as vi_electronic;
import '../vi/genres/hiphop.dart' as vi_hiphop;
import '../vi/genres/indie.dart' as vi_indie;
import '../vi/genres/pop.dart' as vi_pop;
import '../vi/genres/rnb.dart' as vi_rnb;
import '../vi/genres/world.dart' as vi_world;

const _viGenres = [
  ...vi_pop.popGenres,
  ...vi_indie.indieGenres,
  ...vi_rnb.rnbGenres,
  ...vi_hiphop.hiphopGenres,
  ...vi_electronic.electronicGenres,
  ...vi_world.worldGenres,
];
const _enGenres = [
  ...en_pop.popGenres,
  ...en_indie.indieGenres,
  ...en_rnb.rnbGenres,
  ...en_hiphop.hiphopGenres,
  ...en_electronic.electronicGenres,
  ...en_world.worldGenres,
];

/// Tất cả hướng dẫn theo dòng nhạc, theo thứ tự các nhóm, theo ngôn ngữ đang chọn.
List<GenreGuide> get allGenres => isEn ? _enGenres : _viGenres;

GenreGuide? genreById(String id) => allGenres.where((g) => g.id == id).firstOrNull;

/// Tìm theo tên, nhóm, nghệ sĩ… (không phân biệt dấu, hoa/thường).
List<GenreGuide> searchGenres(String query, {GenreFamily? family}) {
  final words = foldVietnamese(query).split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
  final hits = [
    for (final g in allGenres)
      if ((family == null || g.family == family) && words.every(g.searchText.contains)) g,
  ];
  // Khớp ngay trong tên dòng nhạc thì xếp lên trước (giữ thứ tự gốc trong mỗi nhóm).
  bool byName(GenreGuide g) => words.every(foldVietnamese(g.name).contains);
  return [...hits.where(byName), ...hits.where((g) => !byName(g))];
}
