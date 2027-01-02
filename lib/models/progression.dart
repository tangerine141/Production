/// Một vòng hợp âm gợi ý. Bậc tính từ 0 (= I hoặc i).
class ProgressionIdea {
  final String name;
  final String mood;
  final List<int> degrees;
  final bool sevenths;
  const ProgressionIdea(this.name, this.mood, this.degrees, {this.sevenths = false});
}
