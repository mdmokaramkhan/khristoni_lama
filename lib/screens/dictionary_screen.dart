import 'package:material_ui/material_ui.dart';

import '../dictionary.dart';
import '../prefs.dart';
import '../theme.dart';

class DictionaryScreen extends StatefulWidget {
  const DictionaryScreen({super.key});

  @override
  State<DictionaryScreen> createState() => _DictionaryScreenState();
}

class _DictionaryScreenState extends State<DictionaryScreen> {
  final _entries = watchDictionary();
  String _query = '';
  bool _savedOnly = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dictionary'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(64),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    onChanged: (q) => setState(() => _query = q),
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'Kokborok or English word',
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: scheme.surfaceContainerHighest,
                      isDense: true,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Saved'),
                  selected: _savedOnly,
                  onSelected: (v) => setState(() => _savedOnly = v),
                ),
              ],
            ),
          ),
        ),
      ),
      body: StreamBuilder<List<Entry>>(
        stream: _entries,
        builder: (context, snap) {
          if (snap.hasError && !snap.hasData) return Center(child: Text('Could not load the dictionary: ${snap.error}'));
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          return ListenableBuilder(
            listenable: prefs,
            builder: (context, _) {
              final saved = prefs.savedWords.toSet();
              var list = searchDictionary(snap.data!, _query);
              if (_savedOnly) list = list.where((e) => saved.contains(e.word)).toList();
              if (list.isEmpty) {
                final msg = snap.data!.isEmpty
                    ? 'The dictionary has no words yet.'
                    : _savedOnly
                        ? 'No saved words. Open a word and tap the heart.'
                        : 'No words found';
                return Center(child: Padding(padding: const EdgeInsets.all(32), child: Text(msg, textAlign: TextAlign.center)));
              }
              return ListView.separated(
                itemCount: list.length,
                separatorBuilder: (_, _) => const Divider(height: 1, indent: 16),
                itemBuilder: (context, i) {
                  final e = list[i];
                  return ListTile(
                    title: Text(e.word, style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text(e.meaning, maxLines: 2, overflow: TextOverflow.ellipsis),
                    trailing: saved.contains(e.word) ? Icon(Icons.favorite, size: 18, color: Colors.red.shade400) : null,
                    onTap: () => _showEntry(context, e),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  void _showEntry(BuildContext context, Entry e) {
    FocusScope.of(context).unfocus();
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => ListenableBuilder(
        listenable: prefs,
        builder: (context, _) {
          final text = Theme.of(context).textTheme;
          final saved = prefs.savedWords.contains(e.word);
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(e.word,
                            style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700, color: accent(context, dictionaryColor))),
                      ),
                      IconButton(
                        tooltip: saved ? 'Remove from saved words' : 'Save word',
                        onPressed: () => prefs.toggleSavedWord(e.word),
                        icon: Icon(saved ? Icons.favorite : Icons.favorite_border, color: saved ? Colors.red.shade400 : null),
                      ),
                    ],
                  ),
                  if (e.partOfSpeech != null) Text(e.partOfSpeech!, style: text.bodyMedium?.copyWith(fontStyle: FontStyle.italic)),
                  const SizedBox(height: 12),
                  Text(e.meaning, style: text.titleMedium),
                  if (e.example != null) ...[
                    const SizedBox(height: 16),
                    Text('Example', style: text.labelLarge),
                    Text(e.example!, style: text.bodyLarge?.copyWith(fontStyle: FontStyle.italic)),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
