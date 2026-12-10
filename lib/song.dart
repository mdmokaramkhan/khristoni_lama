import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';

/// Set in main() once Firebase starts. While false the app runs on the bundled songs only.
bool firebaseReady = false;

class Song {
  Song({required this.number, required this.title, required this.lyrics})
      : _searchText = fold('$title\n$lyrics');

  factory Song.fromMap(Map<String, dynamic> m) =>
      Song(number: (m['number'] as num).toInt(), title: m['title'] as String, lyrics: m['lyrics'] as String);

  final int number;
  final String title;
  final String lyrics;
  final String _searchText;

  /// Digits match the song number ("12" finds 12, 120-129); words match title or lyrics, ignoring accents.
  bool matches(String query) {
    final q = fold(query.trim());
    if (q.isEmpty) return true;
    if (RegExp(r'^\d+$').hasMatch(q)) return '$number'.startsWith(q);
    return _searchText.contains(q);
  }

  /// First lyric line containing the query, to show why a song matched.
  String? lineMatching(String query) {
    final q = fold(query.trim());
    if (q.isEmpty || fold(title).contains(q)) return null;
    for (final line in lyrics.split('\n')) {
      if (fold(line).contains(q)) return line;
    }
    return null;
  }
}

const _accents = {
  'â': 'a', 'á': 'a', 'à': 'a', 'ê': 'e', 'é': 'e', 'è': 'e', 'î': 'i', 'í': 'i', 'ì': 'i',
  'ô': 'o', 'ó': 'o', 'ò': 'o', 'û': 'u', 'ú': 'u', 'ù': 'u', 'ẃ': 'w', 'ṅ': 'n', 'ṁ': 'm',
};

/// Lower-case and drop accents so "ha" finds "hâ". Dart has no Unicode normalisation, hence the table.
String fold(String s) => s
    .toLowerCase()
    .replaceAll(RegExp('[̀-ͯ]'), '')
    .split('')
    .map((c) => _accents[c] ?? c)
    .join();

/// Bundled songs first (works offline on first launch), then live Firestore data when it arrives.
Stream<List<Song>> watchSongs() async* {
  final seed = jsonDecode(await rootBundle.loadString('assets/songs.json')) as List;
  yield seed.map((m) => Song.fromMap(m as Map<String, dynamic>)).toList();
  if (!firebaseReady) return;
  yield* FirebaseFirestore.instance
      .collection('songs')
      .orderBy('number')
      .snapshots()
      .map((snap) => snap.docs.map((d) => Song.fromMap(d.data())).toList())
      .where((songs) => songs.isNotEmpty); // an empty first-launch cache must not hide the bundled songs
}

const defaultVerse = (
  text: 'Nnang kaiha bai kaiha bajumoni poto, dormoni poto, akhe Pholani rchahmung rchahlaidi, '
      'akhe mkha wo poto bânangye Isor sing rchahdi.',
  ref: 'Ephesians 5:19',
);

/// Home banner verse from config/home (fields verseText, verseRef), editable in the Firebase console.
Stream<({String text, String ref})> watchHomeVerse() async* {
  yield defaultVerse;
  if (!firebaseReady) return;
  yield* FirebaseFirestore.instance.doc('config/home').snapshots().map((d) {
    final m = d.data();
    final text = m?['verseText'];
    if (text is! String || text.isEmpty) return defaultVerse;
    return (text: text, ref: (m?['verseRef'] as String?) ?? '');
  });
}

/// Sections switched off in config/home (fields dictionary, quiz, bible set to false). A missing field means on.
Stream<Set<String>> watchHiddenSections() async* {
  yield const {};
  if (!firebaseReady) return;
  yield* FirebaseFirestore.instance.doc('config/home').snapshots().map((d) => {
        for (final key in const ['dictionary', 'quiz', 'bible'])
          if (d.data()?[key] == false) key,
      });
}
