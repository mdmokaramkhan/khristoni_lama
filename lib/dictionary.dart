import 'package:cloud_firestore/cloud_firestore.dart';

import 'song.dart';

class Entry {
  Entry({required this.word, required this.meaning, this.partOfSpeech, this.example})
      : _word = fold(word),
        _meaning = fold(meaning);

  factory Entry.fromMap(Map<String, dynamic> m) => Entry(
        word: m['word'] as String,
        meaning: m['meaning'] as String,
        partOfSpeech: m['partOfSpeech'] as String?,
        example: m['example'] as String?,
      );

  final String word;
  final String meaning;
  final String? partOfSpeech;
  final String? example;
  final String _word;
  final String _meaning;

  bool matches(String q) => _word.contains(q) || _meaning.contains(q);
  bool startsWith(String q) => _word.startsWith(q) || _meaning.startsWith(q);
}

/// Words matching [query] in Kokborok or English, ignoring accents; words that start with it come first.
List<Entry> searchDictionary(List<Entry> all, String query) {
  final q = fold(query.trim());
  if (q.isEmpty) return all;
  final hits = all.where((e) => e.matches(q)).toList();
  final starts = hits.where((e) => e.startsWith(q)).toList();
  return [...starts, ...hits.where((e) => !e.startsWith(q))];
}

/// dictionary/{letter} documents each hold { entries: [...] }, written by tool/import_content.mjs.
Stream<List<Entry>> watchDictionary() async* {
  if (!firebaseReady) {
    yield [];
    return;
  }
  yield* FirebaseFirestore.instance.collection('dictionary').snapshots().map((snap) {
    final all = [
      for (final doc in snap.docs)
        for (final m in (doc.data()['entries'] as List? ?? const []))
          Entry.fromMap(Map<String, dynamic>.from(m as Map)),
    ];
    return all..sort((a, b) => fold(a.word).compareTo(fold(b.word)));
  });
}
