import 'package:material_ui/material_ui.dart';

import '../data/course_data.dart';
import '../theme/app_style.dart';
import '../widgets/styled.dart';
import '../l10n/lang.dart';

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
    final items =
        fullGlossary.where((g) => q.isEmpty || g.term.toLowerCase().contains(q) || g.definition.toLowerCase().contains(q)).toList()
          ..sort((a, b) => a.term.toLowerCase().compareTo(b.term.toLowerCase()));
    return SafeArea(
      bottom: false,
      child: MaxWidth(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(tr('Từ điển thuật ngữ'), style: tt.headlineSmall),
                  Text(
                    tr('{0} thuật ngữ thường gặp', [fullGlossary.length]),
                    style: tt.bodyMedium?.copyWith(color: context.style.textMuted),
                  ),
                  const SizedBox(height: 12),
                  SearchBar(
                    hintText: tr('Tìm thuật ngữ (vd: sidechain, LUFS…)'),
                    leading: const Icon(Icons.search),
                    onChanged: (v) => setState(() => q = v.trim().toLowerCase()),
                  ),
                ],
              ),
            ),
            Expanded(
              child: items.isEmpty
                  ? Center(child: Text(tr('Không tìm thấy thuật ngữ.')))
                  : ListView.builder(
                      padding: EdgeInsets.fromLTRB(20, 8, 20, 24 + MediaQuery.paddingOf(context).bottom),
                      itemCount: items.length,
                      itemBuilder: (context, i) => StyledCard(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              items[i].term,
                              style: TextStyle(
                                fontFamily: context.style.headingFont,
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                                color: cs.primary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(items[i].definition, style: tt.bodyMedium?.copyWith(height: 1.45)),
                          ],
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
