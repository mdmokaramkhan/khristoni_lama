import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:khristoni_lama/main.dart';
import 'package:khristoni_lama/song.dart';

void main() {
  final song = Song(number: 120, title: 'Jisu le Thoi hâ', lyrics: 'Kcha:- Jisu le Thoi hâ,\nKalbari Kross saohga wo');

  test('fold drops accents and case', () {
    expect(fold('Âni Tháng hâ'), 'ani thang ha');
  });

  test('search matches number prefix, title and lyrics without accents', () {
    expect(song.matches('12'), isTrue);
    expect(song.matches('13'), isFalse);
    expect(song.matches('thoi ha'), isTrue);
    expect(song.matches('kalbari'), isTrue);
    expect(song.matches('bethlehem'), isFalse);
    expect(song.lineMatching('kalbari'), 'Kalbari Kross saohga wo');
    expect(song.lineMatching('jisu'), isNull); // already visible in the title
  });

  test('bundled songs.json has songs 1-231 in order', () {
    final list = jsonDecode(File('assets/songs.json').readAsStringSync()) as List;
    expect(list.length, 231);
    for (var i = 0; i < list.length; i++) {
      expect(Song.fromMap(list[i] as Map<String, dynamic>).number, i + 1);
    }
  });

  testWidgets('home shows the four sections', (tester) async {
    await tester.pumpWidget(const KhristoniLamaApp());
    await tester.pump();
    expect(find.text('Khristoni Lama'), findsOneWidget);
    for (final t in ['1. Song Book', '2. Dictionary', '3. Bible Quiz', '4. New Testament']) {
      expect(find.text(t), findsOneWidget);
    }
  });
}
