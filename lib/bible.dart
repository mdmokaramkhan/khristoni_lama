import 'package:cloud_firestore/cloud_firestore.dart';

import 'song.dart';

class Book {
  const Book({required this.code, required this.name, required this.chapters});

  factory Book.fromMap(Map<String, dynamic> m) =>
      Book(code: m['code'] as String, name: m['name'] as String, chapters: (m['chapters'] as num).toInt());

  final String code; // USFM code, e.g. MAT
  final String name;
  final int chapters;
}

class Verse {
  const Verse(this.v, this.t);

  final String v; // "1" or a range like "3-4"
  final String t;
}

typedef ChapterRef = ({Book book, int chapter});

/// Every chapter in reading order, so the reader can swipe from Matthew 28 into Mark 1.
List<ChapterRef> allChapters(List<Book> books) => [
      for (final b in books)
        for (var c = 1; c <= b.chapters; c++) (book: b, chapter: c),
    ];

/// Saved form of a chapter position, e.g. "MAT_5"; also the Firestore document id.
String chapterId(String code, int chapter) => '${code}_$chapter';

/// bible/_index holds the book list, written by tool/import_content.mjs.
Stream<List<Book>> watchBooks() async* {
  if (!firebaseReady) {
    yield [];
    return;
  }
  yield* FirebaseFirestore.instance.doc('bible/_index').snapshots().map((d) => [
        for (final m in (d.data()?['books'] as List? ?? const [])) Book.fromMap(Map<String, dynamic>.from(m as Map)),
      ]);
}

/// One chapter's verses. Firestore keeps chapters already read on the phone for offline use.
Stream<List<Verse>> watchChapter(String code, int chapter) => FirebaseFirestore.instance
    .doc('bible/${chapterId(code, chapter)}')
    .snapshots()
    .map((d) => [
          for (final m in (d.data()?['verses'] as List? ?? const []))
            Verse((m as Map)['v'] as String, m['t'] as String),
        ]);

/// Fetches every chapter once so the whole New Testament can be read offline. Returns the chapter count.
Future<int> downloadBible() async =>
    (await FirebaseFirestore.instance.collection('bible').get()).docs.length - 1; // minus _index
