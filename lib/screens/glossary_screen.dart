import 'package:material_ui/material_ui.dart';

import '../data/course_data.dart';

class GlossaryScreen extends StatefulWidget {
  const GlossaryScreen({super.key});

  @override
  State<GlossaryScreen> createState() => _GlossaryScreenState();
}

class _GlossaryScreenState extends State<GlossaryScreen> {
  String q = '';

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final items = glossary
        .where((g) => q.isEmpty || g.term.toLowerCase().contains(q) || g.definition.toLowerCase().contains(q))
        .toList()
      ..sort((a, b) => a.term.toLowerCase().compareTo(b.term.toLowerCase()));
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Từ điển thuật ngữ', style: tt.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    SearchBar(
                      hintText: 'Tìm thuật ngữ (vd: sidechain, LUFS…)',
                      leading: const Icon(Icons.search),
                      onChanged: (v) => setState(() => q = v.trim().toLowerCase()),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: items.isEmpty
                    ? const Center(child: Text('Không tìm thấy thuật ngữ.'))
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: items.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (context, i) => ListTile(
                          title: Text(items[i].term, style: TextStyle(fontWeight: FontWeight.bold, color: cs.primary)),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(items[i].definition, style: tt.bodyMedium),
                          ),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
