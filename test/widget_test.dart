import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:khristoni_lama/main.dart';
import 'package:khristoni_lama/prefs.dart';
import 'package:khristoni_lama/song.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await Prefs.load();
  });

  test('favourites toggle and keep newest first', () async {
    await prefs.toggleFavourite(5);
    await prefs.toggleFavourite(9);
    expect(prefs.favourites, [9, 5]);
    await prefs.toggleFavourite(5);
    expect(prefs.favourites, [9]);
    expect(prefs.isFavourite(5), isFalse);
  });

  test('history moves repeats to the front and keeps the last 50', () async {
    for (var n = 1; n <= 60; n++) {
      await prefs.addToHistory(n);
    }
    await prefs.addToHistory(30);
    expect(prefs.history.length, Prefs.historyLimit);
    expect(prefs.history.take(3), [30, 60, 59]);
    expect(prefs.history.where((n) => n == 30).length, 1);
    await prefs.clearHistory();
    expect(prefs.history, isEmpty);
  });

  test('text size stays within limits', () async {
    await prefs.setFontSize(100);
    expect(prefs.fontSize, Prefs.maxFontSize);
    await prefs.setFontSize(1);
    expect(prefs.fontSize, Prefs.minFontSize);
  });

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

  testWidgets('home shows the four sections and the bottom bar', (tester) async {
    await tester.pumpWidget(const KhristoniLamaApp());
    await tester.pump();
    expect(find.text('Khristoni Lama'), findsOneWidget);
    for (final t in ['1. Song Book', '2. Dictionary', '3. Bible Quiz', '4. New Testament']) {
      expect(find.text(t), findsOneWidget);
    }
    for (final t in ['Favourites', 'Home', 'History', 'Settings']) {
      expect(find.text(t), findsWidgets);
    }
  });
}
