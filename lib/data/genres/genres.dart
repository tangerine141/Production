import '../../models/genre.dart';
import 'electronic.dart';
import 'hiphop.dart';
import 'indie.dart';
import 'pop.dart';
import 'rnb.dart';
import 'world.dart';

/// Tất cả hướng dẫn theo dòng nhạc, theo thứ tự các nhóm.
const allGenres = [...popGenres, ...indieGenres, ...rnbGenres, ...hiphopGenres, ...electronicGenres, ...worldGenres];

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
