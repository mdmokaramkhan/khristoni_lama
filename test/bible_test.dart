import 'package:flutter_test/flutter_test.dart';
import 'package:khristoni_lama/bible.dart';

void main() {
  test('chapters run in reading order across books', () {
    final all = allChapters(const [
      Book(code: 'MAT', name: 'Matthew', chapters: 2),
      Book(code: 'PHM', name: 'Philemon', chapters: 1),
      Book(code: 'JUD', name: 'Jude', chapters: 1),
    ]);
    expect(all.map((r) => chapterId(r.book.code, r.chapter)), ['MAT_1', 'MAT_2', 'PHM_1', 'JUD_1']);
  });
}
