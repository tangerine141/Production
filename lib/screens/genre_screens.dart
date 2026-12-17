import 'package:material_ui/material_ui.dart';

import '../data/genres/genres.dart';
import '../models/genre.dart';
import '../services/audio_service.dart';
import '../services/beat_engine.dart';
import '../services/progress_service.dart';
import '../theme/app_style.dart';
import '../tools/arrange_tool.dart' show sectionPalette, fmtTime;
import '../tools/sequencer_tool.dart';
import '../tools/tool_registry.dart';
import '../widgets/styled.dart';

String _learnedKey(String id) => 'genre:$id';

bool genreLearned(String id) => ProgressService.instance.awarded(_learnedKey(id));

void openGenre(BuildContext context, GenreGuide g) =>
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => GenreGuideScreen(guide: g)));

void openGenreLibrary(BuildContext context, {GenreFamily? family}) =>
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => GenreLibraryScreen(initialFamily: family)));

/// Thư viện hướng dẫn production theo dòng nhạc: tìm kiếm + lọc theo nhóm.
class GenreLibraryScreen extends StatefulWidget {
  final GenreFamily? initialFamily;
  const GenreLibraryScreen({super.key, this.initialFamily});

  @override
  State<GenreLibraryScreen> createState() => _GenreLibraryScreenState();
}

class _GenreLibraryScreenState extends State<GenreLibraryScreen> {
  final _search = TextEditingController();
  GenreFamily? family;

  @override
  void initState() {
    super.initState();
    family = widget.initialFamily;
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.style;
    final tt = Theme.of(context).textTheme;
    final query = _search.text.trim();
    final results = searchGenres(query, family: family);
    final grouped = query.isEmpty;
    return AppScaffold(
      appBar: AppBar(title: const Text('Dòng nhạc'), backgroundColor: Colors.transparent),
      body: ListenableBuilder(
        listenable: ProgressService.instance,
        builder: (context, _) {
          final learned = allGenres.where((g) => genreLearned(g.id)).length;
          return MaxWidth(
            child: ListView(
              padding: EdgeInsets.fromLTRB(20, 4, 20, 24 + MediaQuery.paddingOf(context).bottom),
              children: [
                Text(
                  'Cách làm nhạc theo từng dòng — từ Pop, Indie, Neo-soul tới Shoegaze, Drill, Amapiano. '
                  'Mỗi hướng dẫn có beat mẫu mở được trong Beat Studio.',
                  style: tt.bodyMedium?.copyWith(color: s.textMuted, height: 1.45),
                ),
                const SizedBox(height: 6),
                Text('Đã học $learned/${allGenres.length} dòng nhạc', style: tt.labelLarge?.copyWith(color: s.primary)),
                const SizedBox(height: 12),
                TextField(
                  key: const Key('genre-search'),
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Tìm: shoegaze, neo soul, lofi, Slowdive…',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: query.isEmpty
                        ? null
                        : IconButton(tooltip: 'Xóa', icon: const Icon(Icons.close_rounded), onPressed: () => setState(_search.clear)),
                    filled: true,
                    fillColor: s.card,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(s.radius),
                      borderSide: BorderSide(color: s.cardBorder),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(s.radius),
                      borderSide: BorderSide(color: s.cardBorder),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ChoiceChip(label: const Text('Tất cả'), selected: family == null, onSelected: (_) => setState(() => family = null)),
                    for (final f in GenreFamily.values)
                      ChoiceChip(
                        avatar: Icon(f.icon, size: 16, color: f.color),
                        label: Text(f.label),
                        selected: family == f,
                        onSelected: (_) => setState(() => family = family == f ? null : f),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                if (results.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    child: Text(
                      'Không tìm thấy dòng nhạc nào cho “$query”.',
                      textAlign: TextAlign.center,
                      style: tt.bodyMedium?.copyWith(color: s.textMuted),
                    ),
                  )
                else if (!grouped)
                  for (final g in results) GenreCard(guide: g)
                else
                  for (final f in GenreFamily.values)
                    if (results.any((g) => g.family == f)) ...[
                      SectionTitle(f.label),
                      for (final g in results.where((g) => g.family == f)) GenreCard(guide: g),
                    ],
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Thẻ một dòng nhạc trong danh sách.
class GenreCard extends StatelessWidget {
  final GenreGuide guide;
  const GenreCard({super.key, required this.guide});

  @override
  Widget build(BuildContext context) {
    final s = context.style;
    final tt = Theme.of(context).textTheme;
    final g = guide;
    final done = genreLearned(g.id);
    return StyledCard(
      key: Key('genre-card-${g.id}'),
      onTap: () => openGenre(context, g),
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          IconBadge(g.family.icon, g.family.color, size: 42),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(g.name, style: tt.titleMedium, overflow: TextOverflow.ellipsis),
                    ),
                    if (done) ...[const SizedBox(width: 6), Icon(Icons.check_circle_rounded, size: 18, color: s.secondary)],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  g.tagline,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: tt.bodySmall?.copyWith(color: s.textMuted),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    _Tag(text: g.bpmLabel, color: g.family.color),
                    const SizedBox(width: 8),
                    DifficultyDots(level: g.difficulty, color: g.family.color),
                  ],
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: s.textMuted),
        ],
      ),
    );
  }
}

class DifficultyDots extends StatelessWidget {
  final int level;
  final Color color;
  const DifficultyDots({super.key, required this.level, required this.color});

  static const labels = ['Dễ', 'Vừa', 'Khó'];

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Độ khó: ${labels[level - 1]}',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 1; i <= 3; i++)
            Container(
              width: 7,
              height: 7,
              margin: const EdgeInsets.only(right: 3),
              decoration: BoxDecoration(shape: BoxShape.circle, color: i <= level ? color : color.withValues(alpha: 0.2)),
            ),
          const SizedBox(width: 3),
          Text(labels[level - 1], style: Theme.of(context).textTheme.labelSmall?.copyWith(color: context.style.textMuted)),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final String text;
  final Color color;
  final IconData? icon;
  const _Tag({required this.text, required this.color, this.icon});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(color: color.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(20)),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[Icon(icon, size: 13, color: color), const SizedBox(width: 4)],
        Text(
          text,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(color: color, fontWeight: FontWeight.w700),
        ),
      ],
    ),
  );
}

/// Hướng dẫn chi tiết một dòng nhạc.
class GenreGuideScreen extends StatefulWidget {
  final GenreGuide guide;
  const GenreGuideScreen({super.key, required this.guide});

  @override
  State<GenreGuideScreen> createState() => _GenreGuideScreenState();
}

class _GenreGuideScreenState extends State<GenreGuideScreen> {
  bool playing = false;
  GenreGuide get g => widget.guide;

  @override
  void dispose() {
    if (playing) AudioService.instance.stopLoop();
    super.dispose();
  }

  Future<void> _togglePlay() async {
    if (playing) {
      setState(() => playing = false);
      await AudioService.instance.stopLoop();
      return;
    }
    setState(() => playing = true);
    final data = BeatEngine.renderLoop(g.toBeat());
    if (!mounted || !playing) return;
    await AudioService.instance.playLoop(data);
  }

  Future<void> _openStudio() async {
    if (playing) {
      setState(() => playing = false);
      await AudioService.instance.stopLoop();
    }
    if (!mounted) return;
    final tool = toolById('sequencer')!;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ToolScreen(
          tool: tool,
          child: SequencerTool(initialBeat: g.toBeat()),
        ),
      ),
    );
  }

  void _markLearned() {
    final xp = ProgressService.instance.addXp(Xp.genreGuide, onceKey: _learnedKey(g.id));
    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(xp > 0 ? 'Đã học ${g.name}! +$xp XP' : 'Bạn đã học ${g.name} rồi.')));
  }

  @override
  Widget build(BuildContext context) {
    final s = context.style;
    final tt = Theme.of(context).textTheme;
    final c = g.family.color;
    final r = g.recipe;
    return AppScaffold(
      appBar: AppBar(title: Text(g.name), backgroundColor: Colors.transparent),
      body: ListenableBuilder(
        listenable: ProgressService.instance,
        builder: (context, _) {
          final done = genreLearned(g.id);
          return MaxWidth(
            child: ListView(
              key: const Key('genre-detail'),
              padding: EdgeInsets.fromLTRB(20, 4, 20, 32 + MediaQuery.paddingOf(context).bottom),
              children: [
                // Hero
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(s.radius + 4),
                    gradient: LinearGradient(
                      colors: [c.withValues(alpha: 0.9), Color.lerp(c, s.primary, 0.45)!.withValues(alpha: 0.85)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [BoxShadow(color: c.withValues(alpha: 0.25), blurRadius: 18, offset: const Offset(0, 8))],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(g.family.icon, color: Colors.white, size: 18),
                          const SizedBox(width: 6),
                          Text(g.family.label, style: tt.labelLarge?.copyWith(color: Colors.white.withValues(alpha: 0.9))),
                          const Spacer(),
                          if (done) const Icon(Icons.verified_rounded, color: Colors.white, size: 20),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        g.name,
                        style: tt.headlineSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 6),
                      Text(g.tagline, style: tt.bodyMedium?.copyWith(color: Colors.white, height: 1.45)),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _HeroFact(icon: Icons.speed_rounded, text: g.bpmLabel),
                          _HeroFact(icon: Icons.signal_cellular_alt_rounded, text: 'Độ khó: ${DifficultyDots.labels[g.difficulty - 1]}'),
                          _HeroFact(icon: Icons.schedule_rounded, text: 'Bài mẫu ~${fmtTime(g.songSeconds)}'),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                StyledCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _Fact(icon: Icons.place_rounded, color: c, label: 'Nguồn gốc', text: g.origin),
                      const SizedBox(height: 10),
                      _Fact(icon: Icons.waves_rounded, color: c, label: 'Cảm giác', text: g.feel),
                    ],
                  ),
                ),
                // Beat mẫu
                StyledCard(
                  color: c.withValues(alpha: 0.08),
                  borderColor: c.withValues(alpha: 0.35),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          IconBadge(Icons.graphic_eq_rounded, c, size: 38),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Beat mẫu', style: tt.titleMedium),
                                Text(
                                  '${r.bpm} BPM · ${_keyName(r.key)} ${r.minor ? 'thứ' : 'trưởng'}'
                                  '${r.swing > 0 ? ' · swing ${(r.swing * 100).round()}%' : ''}'
                                  ' · 2 pattern A/B',
                                  style: tt.bodySmall?.copyWith(color: s.textMuted),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        children: [
                          FilledButton.icon(
                            key: const Key('genre-play'),
                            style: FilledButton.styleFrom(backgroundColor: c),
                            onPressed: _togglePlay,
                            icon: Icon(playing ? Icons.stop_rounded : Icons.play_arrow_rounded),
                            label: Text(playing ? 'Dừng' : 'Nghe thử beat mẫu'),
                          ),
                          OutlinedButton.icon(
                            key: const Key('genre-open-studio'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: c,
                              side: BorderSide(color: c.withValues(alpha: 0.5)),
                            ),
                            onPressed: _openStudio,
                            icon: const Icon(Icons.open_in_new_rounded),
                            label: const Text('Mở trong Beat Studio'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                _GuideSection(
                  title: 'Dấu hiệu nhận biết',
                  icon: Icons.fingerprint_rounded,
                  color: c,
                  items: g.signature,
                  initiallyExpanded: true,
                ),
                _GuideSection(title: 'Trống & nhịp', icon: Icons.album_rounded, color: c, items: g.drums),
                _GuideSection(title: 'Bass', icon: Icons.graphic_eq_rounded, color: c, items: g.bass),
                _GuideSection(title: 'Hòa âm', icon: Icons.piano_rounded, color: c, items: g.harmony),
                _GuideSection(title: 'Giai điệu & vocal', icon: Icons.mic_rounded, color: c, items: g.melody),
                _GuideSection(title: 'Âm sắc & nhạc cụ', icon: Icons.tune_rounded, color: c, items: g.sound),
                _GuideSection(title: 'Mix & hiệu ứng', icon: Icons.equalizer_rounded, color: c, items: g.mix),
                const SectionTitle('Bố cục bài'),
                StyledCard(child: _ArrangementTimeline(guide: g)),
                const SectionTitle('Làm thử từng bước'),
                StyledCard(
                  child: Column(
                    children: [
                      for (var i = 0; i < g.steps.length; i++)
                        Padding(
                          padding: EdgeInsets.only(bottom: i == g.steps.length - 1 ? 0 : 12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CircleAvatar(
                                radius: 12,
                                backgroundColor: c.withValues(alpha: 0.16),
                                child: Text(
                                  '${i + 1}',
                                  style: tt.labelMedium?.copyWith(color: c, fontWeight: FontWeight.w800),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(child: Text(g.steps[i], style: tt.bodyMedium?.copyWith(height: 1.45))),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                const SectionTitle('Lỗi thường gặp'),
                StyledCard(
                  color: s.tertiary.withValues(alpha: 0.07),
                  child: Column(
                    children: [
                      for (final m in g.mistakes)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(Icons.warning_amber_rounded, size: 18, color: s.tertiary),
                              const SizedBox(width: 8),
                              Expanded(child: Text(m, style: tt.bodyMedium?.copyWith(height: 1.45))),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                const SectionTitle('Nghe tham khảo'),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [for (final a in g.artists) _Tag(text: a, color: c, icon: Icons.headphones_rounded)],
                ),
                if (g.related.isNotEmpty) ...[
                  const SectionTitle('Dòng nhạc liên quan'),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final id in g.related)
                        if (genreById(id) case final rg?)
                          ActionChip(
                            avatar: Icon(rg.family.icon, size: 16, color: rg.family.color),
                            label: Text(rg.name),
                            onPressed: () =>
                                Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => GenreGuideScreen(guide: rg))),
                          ),
                    ],
                  ),
                ],
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    key: const Key('genre-learned'),
                    onPressed: done ? null : _markLearned,
                    icon: Icon(done ? Icons.check_circle_rounded : Icons.school_rounded),
                    label: Text(done ? 'Đã học dòng nhạc này' : 'Đánh dấu đã học (+${Xp.genreGuide} XP)'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

const _keyNames = ['C', 'C#', 'D', 'Eb', 'E', 'F', 'F#', 'G', 'Ab', 'A', 'Bb', 'B'];
String _keyName(int k) => _keyNames[k % 12];

class _HeroFact extends StatelessWidget {
  final IconData icon;
  final String text;
  const _HeroFact({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.22), borderRadius: BorderRadius.circular(20)),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: Colors.white),
        const SizedBox(width: 5),
        Text(
          text,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
        ),
      ],
    ),
  );
}

class _Fact extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String text;
  const _Fact({required this.icon, required this.color, required this.label, required this.text});

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '$label: ',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                TextSpan(text: text),
              ],
            ),
            style: tt.bodyMedium?.copyWith(height: 1.45),
          ),
        ),
      ],
    );
  }
}

class _GuideSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final List<String> items;
  final bool initiallyExpanded;
  const _GuideSection({required this.title, required this.icon, required this.color, required this.items, this.initiallyExpanded = false});

  @override
  Widget build(BuildContext context) {
    final s = context.style;
    final tt = Theme.of(context).textTheme;
    return StyledCard(
      padding: EdgeInsets.zero,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: initiallyExpanded,
          shape: const Border(),
          collapsedShape: const Border(),
          leading: IconBadge(icon, color, size: 34),
          title: Text(title, style: tt.titleMedium),
          subtitle: Text('${items.length} ý', style: tt.bodySmall?.copyWith(color: s.textMuted)),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
          children: [
            for (final it in items)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 7),
                      child: Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: Text(it, style: tt.bodyMedium?.copyWith(height: 1.45))),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Dải bố cục: độ rộng theo số ô nhịp, chiều cao theo năng lượng của đoạn.
class _ArrangementTimeline extends StatelessWidget {
  final GenreGuide guide;
  const _ArrangementTimeline({required this.guide});

  static int energy(String name) => sectionPalette.where((e) => e.$1 == name).firstOrNull?.$2 ?? 3;

  @override
  Widget build(BuildContext context) {
    final s = context.style;
    final tt = Theme.of(context).textTheme;
    final g = guide;
    final c = g.family.color;
    final barSec = 4 * 60 / g.recipe.bpm;
    var t = 0.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 64,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final (name, bars) in g.arrangement)
                Expanded(
                  flex: bars,
                  child: Tooltip(
                    message: '$name · $bars ô nhịp',
                    child: Container(
                      height: 14 + energy(name) * 10,
                      margin: const EdgeInsets.symmetric(horizontal: 1.5),
                      decoration: BoxDecoration(
                        color: c.withValues(alpha: 0.25 + energy(name) * 0.13),
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        for (final (name, bars) in g.arrangement)
          Builder(
            builder: (context) {
              final start = t;
              t += bars * barSec;
              return Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    SizedBox(
                      width: 44,
                      child: Text(
                        fmtTime(start),
                        style: tt.labelMedium?.copyWith(color: s.textMuted, fontFeatures: const [FontFeature.tabularFigures()]),
                      ),
                    ),
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: c.withValues(alpha: 0.25 + energy(name) * 0.13),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
                    ),
                    Text('$bars ô nhịp', style: tt.bodySmall?.copyWith(color: s.textMuted)),
                  ],
                ),
              );
            },
          ),
        const SizedBox(height: 4),
        Text(
          'Tổng ${g.songBars} ô nhịp ≈ ${fmtTime(g.songSeconds)} ở ${g.recipe.bpm} BPM. Mở trong Beat Studio để nghe cả bài theo bố cục này.',
          style: tt.bodySmall?.copyWith(color: s.textMuted, height: 1.4),
        ),
      ],
    );
  }
}

/// Mục trên trang chủ: các nhóm dòng nhạc + vài sub-genre nổi bật.
class GenreHomeSection extends StatelessWidget {
  const GenreHomeSection({super.key});

  static const featured = ['shoegaze', 'neo_soul', 'indie_pop', 'lofi_hiphop', 'deep_house', 'city_pop', 'dream_pop', 'amapiano'];

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(
          'Hướng dẫn theo dòng nhạc',
          trailing: TextButton(
            key: const Key('genre-see-all'),
            onPressed: () => openGenreLibrary(context),
            child: const Text('Xem tất cả'),
          ),
        ),
        SizedBox(
          height: 118,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: featured.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, i) {
              final g = genreById(featured[i])!;
              final c = g.family.color;
              return SizedBox(
                width: 168,
                child: StyledCard(
                  margin: EdgeInsets.zero,
                  padding: const EdgeInsets.all(12),
                  onTap: () => openGenre(context, g),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          IconBadge(g.family.icon, c, size: 30),
                          const Spacer(),
                          if (genreLearned(g.id)) Icon(Icons.check_circle_rounded, size: 18, color: context.style.secondary),
                        ],
                      ),
                      const Spacer(),
                      Text(g.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: tt.titleSmall),
                      Text(
                        g.bpmLabel,
                        style: tt.labelSmall?.copyWith(color: c, fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final f in GenreFamily.values)
              ActionChip(
                avatar: Icon(f.icon, size: 16, color: f.color),
                label: Text('${f.label} · ${allGenres.where((g) => g.family == f).length}'),
                onPressed: () => openGenreLibrary(context, family: f),
              ),
          ],
        ),
      ],
    );
  }
}
